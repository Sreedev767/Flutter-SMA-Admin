import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design/design.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../../properties/application/properties_notifier.dart';
import '../../../rooms/presentation/widgets/bed_status_style.dart';
import '../../application/bookings_notifier.dart';
import '../../application/bookings_state.dart';
import '../../infrastructure/dtos/booking_dtos.dart';
import '../../infrastructure/services/booking_pdf_service.dart';
import '../widgets/booking_status_style.dart';
import '../widgets/bookings_segment_bar.dart';
import '../widgets/bookings_skeleton_loader.dart';
import '../widgets/checkout_settlement_sheet.dart';
import '../widgets/extend_stay_sheet.dart';

/// Canonical sub-views housed under `/bookings?view=board|list|residents`
/// (Decision #2: Board = live bed/room occupancy map; List = chronological
/// bookings; Residents = Hostel/PG active roster, leaves & rent reminders).
enum BookingsRouteView {
  board,
  list,
  residents;

  /// Resolves the canonical view for `/bookings`:
  /// - Explicit `?view=board|list|residents` always wins.
  /// - When `?action=` or `?filter=` or a room/bed target is present without an
  ///   explicit `?view=`, uses `list` so checkout/filter handlers run cleanly.
  /// - Otherwise defaults to `board` for Hostel/PG (`usesBedLevelOccupancy`)
  ///   and `list` for Hotel & Tourist Stay.
  static BookingsRouteView resolve({
    String? rawView,
    required PropertyType propertyType,
    String? action,
    String? filter,
    int? roomId,
    int? bedId,
  }) {
    final normalized = (rawView ?? '').trim().toLowerCase();
    if (normalized == 'board') return BookingsRouteView.board;
    if (normalized == 'list') return BookingsRouteView.list;
    if (normalized == 'residents') return BookingsRouteView.residents;

    final hasListDeepLink =
        (action != null && action.trim().isNotEmpty) ||
        (filter != null && filter.trim().isNotEmpty) ||
        (roomId != null && roomId > 0) ||
        (bedId != null && bedId > 0);
    if (hasListDeepLink) return BookingsRouteView.list;

    return propertyType.usesBedLevelOccupancy
        ? BookingsRouteView.board
        : BookingsRouteView.list;
  }
}

/// Canonical Bookings Hub (`/bookings`).
/// Live-wired to `.NET C#` Booking endpoints scoped strictly to
/// `activePropertyIdProvider`.
class BookingsPage extends ConsumerStatefulWidget {
  final int? preselectedRoomId;
  final int? preselectedBedId;
  final String? initialAction;
  final String? initialView;
  final String? initialFilter;
  final bool showSegmentBar;

  const BookingsPage({
    super.key,
    this.preselectedRoomId,
    this.preselectedBedId,
    this.initialAction,
    this.initialView,
    this.initialFilter,
    this.showSegmentBar = false,
  });

  @override
  ConsumerState<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends ConsumerState<BookingsPage> {
  final TextEditingController _searchController = TextEditingController();
  String? _handledDeepLinkKey;
  bool _showingConflictDialog = false;

  static BookingStatus? _parseFilterStatus(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    return switch (normalized) {
      'arrivals' || 'upcoming' || 'confirmed' => BookingStatus.upcoming,
      'active' || 'checkedin' || 'inhouse' => BookingStatus.active,
      'notice' || 'onnotice' => BookingStatus.notice,
      'checkedout' || 'past' || 'completed' => BookingStatus.checkedOut,
      'cancelled' || 'canceled' => BookingStatus.cancelled,
      _ => null,
    };
  }

  void _applyFilterFromRoute(String? rawFilter) {
    final status = _parseFilterStatus(rawFilter);
    if (status == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(bookingsNotifierProvider.notifier).selectStatus(status);
    });
  }

  @override
  void initState() {
    super.initState();
    _applyFilterFromRoute(widget.initialFilter);
  }

  @override
  void didUpdateWidget(covariant BookingsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialFilter != widget.initialFilter) {
      _applyFilterFromRoute(widget.initialFilter);
    }
    if (oldWidget.initialAction != widget.initialAction ||
        oldWidget.preselectedRoomId != widget.preselectedRoomId ||
        oldWidget.preselectedBedId != widget.preselectedBedId) {
      _handledDeepLinkKey = null;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String? get _currentDeepLinkKey {
    final normalizedAction = (widget.initialAction ?? '').trim().toLowerCase();
    final hasAction =
        normalizedAction == 'new' ||
        normalizedAction == 'checkin' ||
        normalizedAction == 'checkout';
    if (!hasAction &&
        widget.preselectedRoomId == null &&
        widget.preselectedBedId == null) {
      return null;
    }
    return '${widget.preselectedRoomId ?? 0}:${widget.preselectedBedId ?? 0}:${normalizedAction.isEmpty ? 'checkin' : normalizedAction}';
  }

  String _activePropertyName(int propertyId) {
    final props = ref.read(propertiesNotifierProvider).properties;
    for (final p in props) {
      if (p.propertyId == propertyId) return p.propertyName;
    }
    return 'DormIn Property';
  }

  Future<void> _refresh() async {
    HapticFeedback.lightImpact();
    final propertyId = ref.read(activePropertyIdProvider);
    if (propertyId != null && propertyId > 0) {
      await ref
          .read(bookingsNotifierProvider.notifier)
          .loadBookings(propertyId: propertyId, isRefresh: true);
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    final c = context.designColors;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? c.danger.accent : c.success.accent,
      ),
    );
  }

  void _maybeHandleDeepLink(
    BookingsState state,
    int? propertyId,
    AsyncValue<UserPermissionsSummary?> permissionsAsync,
  ) {
    final key = _currentDeepLinkKey;
    if (key == null || key == _handledDeepLinkKey) return;
    if (permissionsAsync.isLoading) return;
    // `BUG-21`: never mark a deep link handled before `activePropertyIdProvider`
    // has hydrated, otherwise `?action=checkout` is permanently dropped.
    if (propertyId == null || propertyId <= 0) return;

    final perms = permissionsAsync.valueOrNull;
    final action = (widget.initialAction ?? 'checkin').trim().toLowerCase();
    if (action == 'checkout') {
      // Wait until live bookings for THIS property have finished loading.
      if (state.isLoading ||
          state.propertyId != propertyId ||
          (!state.hasLoaded && state.bookings.isEmpty)) {
        return;
      }
      _handledDeepLinkKey = key;
      final canCheckout =
          perms != null &&
          (perms.isOwner ||
              perms.hasMenuPermission(
                'booking',
                action: PermissionActionType.edit,
              ));
      if (!canCheckout) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final match = state.findActiveBookingForBed(
          roomId: widget.preselectedRoomId,
          bedId: widget.preselectedBedId,
        );
        if (match != null) {
          _openCheckoutSheet(match, propertyId);
        } else {
          _showSnack(
            'No active booking found for the selected unit.',
            isError: true,
          );
        }
      });
    } else {
      _handledDeepLinkKey = key;
      final canCreateBooking =
          perms != null &&
          (perms.isOwner ||
              perms.hasMenuPermission(
                'booking',
                action: PermissionActionType.create,
              ));
      if (!canCreateBooking) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final params = <String>[
          if (widget.preselectedRoomId != null && widget.preselectedRoomId! > 0)
            'roomId=${widget.preselectedRoomId}',
          if (widget.preselectedBedId != null && widget.preselectedBedId! > 0)
            'bedId=${widget.preselectedBedId}',
        ];
        final query = params.isNotEmpty ? '?${params.join('&')}' : '';
        context.push('/bookings/check-in$query');
      });
    }
  }

  Future<void> _showBedConflictDialog(String message) async {
    if (_showingConflictDialog || !mounted) return;
    _showingConflictDialog = true;
    await showCupertinoDialog<void>(
      context: context,
      builder: (dialogCtx) => CupertinoAlertDialog(
        title: const Text('Unit Already Occupied'),
        content: Padding(
          padding: const EdgeInsets.only(top: DesignSpacing.s8),
          child: Text(message),
        ),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    _showingConflictDialog = false;
    if (mounted) {
      ref.read(bookingsNotifierProvider.notifier).dismissConflictAlert();
    }
  }

  Future<void> _openCheckoutSheet(
    BookingItemDto booking,
    int propertyId,
  ) async {
    HapticFeedback.lightImpact();
    await showCheckoutSettlementSheet(
      context: context,
      booking: booking,
      propertyId: propertyId,
      propertyName: _activePropertyName(propertyId),
      onConfirmCheckout: (payload) {
        return ref
            .read(bookingsNotifierProvider.notifier)
            .checkOutBooking(payload);
      },
    );
  }

  Future<void> _openExtendSheet(BookingItemDto booking, int propertyId) async {
    HapticFeedback.lightImpact();
    final extended = await showExtendStaySheet(
      context: context,
      booking: booking,
      propertyId: propertyId,
      onConfirmExtend: (payload) {
        return ref
            .read(bookingsNotifierProvider.notifier)
            .extendBooking(payload);
      },
    );
    if (extended == true) {
      _showSnack('Stay extended for ${booking.tenantName}.');
    }
  }

  Future<void> _generateInvoicePdf(
    BookingItemDto booking,
    int propertyId,
  ) async {
    HapticFeedback.lightImpact();
    try {
      final bill = await ref
          .read(bookingsNotifierProvider.notifier)
          .fetchInvoice(propertyId: propertyId, bookingId: booking.bookingId);
      final bytes = await BookingPdfService.buildBookingInvoicePdf(
        propertyName: _activePropertyName(propertyId),
        booking: booking,
        bill: bill,
      );
      await BookingPdfService.previewOrPrintPdf(
        bytes: bytes,
        name: 'DormIn_Invoice_BK${booking.bookingId}.pdf',
      );
    } catch (e) {
      _showSnack(extractBookingError(e), isError: true);
    }
  }

  Future<void> _quickCheckIn(BookingItemDto booking, int propertyId) async {
    HapticFeedback.mediumImpact();
    final outcome = await ref
        .read(bookingsNotifierProvider.notifier)
        .checkInExisting(
          propertyId: propertyId,
          bookingId: booking.bookingId,
          roomId: booking.roomId,
          bedId: booking.bedId,
        );
    if (outcome.isSuccess) {
      _showSnack('${booking.tenantName} checked in.');
    } else if (!outcome.isBedConflict && outcome.errorMessage != null) {
      _showSnack(outcome.errorMessage!, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    final propertyId = ref.watch(activePropertyIdProvider);
    final propertyType = ref.watch(activePropertyTypeProvider);
    final permissionsAsync = ref.watch(permissionsProvider);
    final state = ref.watch(bookingsNotifierProvider);
    final perms = permissionsAsync.valueOrNull;
    final canCreateBooking =
        perms != null &&
        (perms.isOwner ||
            perms.hasMenuPermission(
              'booking',
              action: PermissionActionType.create,
            ));

    final pageTitle = switch (propertyType) {
      PropertyType.hostel => 'Bookings',
      PropertyType.hotel => 'Hotel Bookings',
      PropertyType.stay => 'Stay Bookings',
    };
    final ctaLabel = switch (propertyType) {
      PropertyType.hostel => '+ Check-In',
      PropertyType.hotel => '+ Book Room',
      PropertyType.stay => '+ Book Stay',
    };
    final emptyActionLabel = switch (propertyType) {
      PropertyType.hostel => 'New Resident Check-In',
      PropertyType.hotel => 'New Room Booking',
      PropertyType.stay => 'New Stay Booking',
    };
    final emptyMessage = switch (propertyType) {
      PropertyType.hostel =>
        'Start a 3-step resident check-in to allocate a bed with digital KYC.',
      PropertyType.hotel =>
        'Start a 3-step room booking to assign a room with digital KYC.',
      PropertyType.stay =>
        'Start a 3-step stay booking to reserve a unit with digital KYC.',
    };
    final searchHint = switch (propertyType) {
      PropertyType.hostel => 'Search resident, phone, room, or bed...',
      PropertyType.hotel => 'Search guest, phone, or room number...',
      PropertyType.stay => 'Search guest, phone, tent, or cabin unit...',
    };

    _maybeHandleDeepLink(state, propertyId, permissionsAsync);

    ref.listen<BookingsState>(bookingsNotifierProvider, (previous, next) {
      if (next.conflictAlertMessage != null &&
          next.conflictAlertMessage != previous?.conflictAlertMessage) {
        _showBedConflictDialog(next.conflictAlertMessage!);
      }
    });

    final filtered = state.filteredBookings;

    return ConnectivityGuard(
      customSkeleton: SingleChildScrollView(
        child: MaxWidthContainer.data(
          padding: const EdgeInsets.all(DesignSpacing.s16),
          child: Column(
            children: [
              OfflineState(onRetry: _refresh),
              const SizedBox(height: DesignSpacing.s16),
              const BookingsSkeletonLoader(),
            ],
          ),
        ),
      ),
      child: Scaffold(
        backgroundColor: c.background,
        body: Column(
          children: [
            TopLevelHeader(
              title: pageTitle,
              subtitle:
                  '${state.bookings.length} total · ${state.countForStatus(BookingStatus.active)} active stays',
              actions: [
                PermissionGate(
                  menuKey: 'booking',
                  action: PermissionActionType.create,
                  hideWhenLocked: true,
                  child: AppButton(
                    key: const Key('bookings_add_checkin_button'),
                    label: ctaLabel,
                    leadingIcon: CupertinoIcons.person_badge_plus,
                    size: AppButtonSize.compact,
                    onPressed: () => context.push('/bookings/check-in'),
                  ),
                ),
              ],
            ),
            Expanded(
              child: permissionsAsync.hasError
                  ? MaxWidthContainer.data(
                      padding: const EdgeInsets.all(DesignSpacing.s16),
                      child: PermissionDeniedState(
                        title: 'Access Restricted',
                        message:
                            'Unable to verify your permissions for bookings. Please refresh and try again.',
                        onRetry: () => ref.invalidate(permissionsProvider),
                      ),
                    )
                  : CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      slivers: [
                        CupertinoSliverRefreshControl(onRefresh: _refresh),
                        if (widget.showSegmentBar)
                          const SliverToBoxAdapter(
                            child: BookingsSegmentBar(
                              activeView: BookingsRouteView.list,
                            ),
                          ),
                        SliverToBoxAdapter(
                          child: MaxWidthContainer.data(
                            padding: const EdgeInsets.fromLTRB(
                              DesignSpacing.s16,
                              DesignSpacing.s12,
                              DesignSpacing.s16,
                              DesignSpacing.s8,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppTextField(
                                  key: const Key('bookings_search_field'),
                                  controller: _searchController,
                                  hintText: searchHint,
                                  prefixIcon: CupertinoIcons.search,
                                  showClearButton: true,
                                  onChanged: (value) {
                                    ref
                                        .read(bookingsNotifierProvider.notifier)
                                        .setSearchQuery(value);
                                  },
                                  onCleared: () {
                                    ref
                                        .read(bookingsNotifierProvider.notifier)
                                        .setSearchQuery('');
                                  },
                                ),
                                const SizedBox(height: DesignSpacing.s12),
                                SizedBox(
                                  height: 50,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: BookingStatus.values.length,
                                    separatorBuilder: (_, _) => const SizedBox(
                                      width: DesignSpacing.s8,
                                    ),
                                    itemBuilder: (context, index) {
                                      final status =
                                          BookingStatus.values[index];
                                      final selected =
                                          state.selectedStatus == status;
                                      final count = state.countForStatus(
                                        status,
                                      );
                                      final style =
                                          BookingStatusStyle.fromTokens(
                                            status,
                                            c,
                                          );
                                      final shape = DesignRadii.chipShape(
                                        side: selected
                                            ? BorderSide.none
                                            : BorderSide(
                                                color: c.border,
                                                width: 1,
                                              ),
                                      );

                                      return Semantics(
                                        button: true,
                                        selected: selected,
                                        label:
                                            '${status.label} bookings, $count',
                                        child: Center(
                                          child: DecoratedBox(
                                            decoration: ShapeDecoration(
                                              color: selected
                                                  ? null
                                                  : c.surface,
                                              gradient: selected
                                                  ? c.brandGradient
                                                  : null,
                                              shape: shape,
                                            ),
                                            child: Material(
                                              type: MaterialType.transparency,
                                              shape: shape,
                                              clipBehavior: Clip.antiAlias,
                                              child: InkWell(
                                                customBorder: shape,
                                                hoverColor: selected
                                                    ? c.onBrand.withValues(
                                                        alpha: 0.12,
                                                      )
                                                    : c.interactiveHover,
                                                onTap: () {
                                                  HapticFeedback.selectionClick();
                                                  ref
                                                      .read(
                                                        bookingsNotifierProvider
                                                            .notifier,
                                                      )
                                                      .selectStatus(status);
                                                },
                                                child: ConstrainedBox(
                                                  constraints:
                                                      const BoxConstraints(
                                                        minHeight: DesignSpacing
                                                            .minTouchTarget,
                                                      ),
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal:
                                                              DesignSpacing.s12,
                                                          vertical:
                                                              DesignSpacing.s8,
                                                        ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                          style.icon,
                                                          size: 14,
                                                          color: selected
                                                              ? c.onBrand
                                                              : style
                                                                    .foreground,
                                                        ),
                                                        const SizedBox(
                                                          width:
                                                              DesignSpacing.s8,
                                                        ),
                                                        Text(
                                                          status.label,
                                                          style: t.labelCompact
                                                              .copyWith(
                                                                color: selected
                                                                    ? c.onBrand
                                                                    : c.textPrimary,
                                                              ),
                                                        ),
                                                        const SizedBox(
                                                          width:
                                                              DesignSpacing.s8,
                                                        ),
                                                        Container(
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 6,
                                                                vertical: 2,
                                                              ),
                                                          decoration:
                                                              BoxDecoration(
                                                                color: selected
                                                                    ? c.onBrand
                                                                          .withValues(
                                                                            alpha:
                                                                                0.22,
                                                                          )
                                                                    : style
                                                                          .surfaceTint,
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                      8,
                                                                    ),
                                                              ),
                                                          child: Text(
                                                            '$count',
                                                            style: t.caption
                                                                .copyWith(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w700,
                                                                  color:
                                                                      selected
                                                                      ? c.onBrand
                                                                      : style
                                                                            .foreground,
                                                                )
                                                                .tabular,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (state.errorMessage != null &&
                            state.bookings.isEmpty)
                          SliverToBoxAdapter(
                            child: MaxWidthContainer.data(
                              padding: const EdgeInsets.symmetric(
                                horizontal: DesignSpacing.s16,
                                vertical: DesignSpacing.s8,
                              ),
                              child: ErrorState(
                                title: 'Could not load bookings',
                                message: state.errorMessage!,
                                retryLabel: 'Retry',
                                onRetry: _refresh,
                              ),
                            ),
                          )
                        else if (state.isLoading && !state.hasLoaded)
                          const SliverToBoxAdapter(
                            child: MaxWidthContainer.data(
                              padding: EdgeInsets.symmetric(
                                horizontal: DesignSpacing.s16,
                              ),
                              child: BookingsSkeletonLoader(),
                            ),
                          )
                        else if (filtered.isEmpty)
                          SliverToBoxAdapter(
                            child: MaxWidthContainer.data(
                              padding: const EdgeInsets.fromLTRB(
                                DesignSpacing.s16,
                                DesignSpacing.s12,
                                DesignSpacing.s16,
                                120,
                              ),
                              child: EmptyState(
                                icon: CupertinoIcons.calendar_badge_minus,
                                title:
                                    'No ${state.selectedStatus.label} Bookings',
                                message: state.searchQuery.isNotEmpty
                                    ? 'No bookings match "${state.searchQuery}".'
                                    : emptyMessage,
                                actionLabel: canCreateBooking
                                    ? emptyActionLabel
                                    : null,
                                actionIcon: CupertinoIcons.person_badge_plus,
                                onAction: canCreateBooking
                                    ? () => context.push('/bookings/check-in')
                                    : null,
                              ),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.only(
                              top: DesignSpacing.s4,
                              bottom: 120,
                            ),
                            sliver: SliverList.separated(
                              itemCount: filtered.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: DesignSpacing.s12),
                              itemBuilder: (context, index) {
                                final booking = filtered[index];
                                return MaxWidthContainer.data(
                                  child: _BookingCard(
                                    booking: booking,
                                    propertyType: propertyType,
                                    onTap: () => context.push(
                                      '/bookings/${booking.bookingId}',
                                    ),
                                    onCheckIn:
                                        propertyId != null && propertyId > 0
                                        ? () =>
                                              _quickCheckIn(booking, propertyId)
                                        : null,
                                    onCheckOut:
                                        propertyId != null && propertyId > 0
                                        ? () => _openCheckoutSheet(
                                            booking,
                                            propertyId,
                                          )
                                        : null,
                                    onExtend:
                                        propertyId != null && propertyId > 0
                                        ? () => _openExtendSheet(
                                            booking,
                                            propertyId,
                                          )
                                        : null,
                                    onInvoicePdf:
                                        propertyId != null && propertyId > 0
                                        ? () => _generateInvoicePdf(
                                            booking,
                                            propertyId,
                                          )
                                        : null,
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BookingItemDto booking;
  final PropertyType propertyType;
  final VoidCallback onTap;
  final VoidCallback? onCheckIn;
  final VoidCallback? onCheckOut;
  final VoidCallback? onExtend;
  final VoidCallback? onInvoicePdf;

  const _BookingCard({
    required this.booking,
    this.propertyType = PropertyType.hostel,
    required this.onTap,
    this.onCheckIn,
    this.onCheckOut,
    this.onExtend,
    this.onInvoicePdf,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final style = BookingStatusStyle.fromTokens(booking.status, c);
    final isLiveStay =
        booking.status == BookingStatus.active ||
        booking.status == BookingStatus.notice;

    return AppCard(
      onTap: onTap,
      padding: DesignSpacing.insetCard,
      semanticsLabel:
          '${booking.tenantName}, ${booking.roomBedLabel}, ${style.label}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: DesignRadii.decoration(
                  color: style.surfaceTint,
                  radius: DesignRadii.chip,
                  borderColor: style.borderTint,
                ),
                child: Icon(style.icon, color: style.foreground, size: 20),
              ),
              const SizedBox(width: DesignSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.tenantName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleSmall.copyWith(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(
                          CupertinoIcons.bed_double_fill,
                          size: 13,
                          color: c.brandText,
                        ),
                        const SizedBox(width: DesignSpacing.s4),
                        Flexible(
                          child: Text(
                            booking.roomBedLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.labelCompact.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: DesignSpacing.s8),
              StatusChip(
                status: style.dormInStatus,
                label: style.label,
                compact: true,
                showDot: false,
              ),
            ],
          ),
          const SizedBox(height: DesignSpacing.s12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignSpacing.s12,
              vertical: DesignSpacing.s12,
            ),
            decoration: DesignRadii.decoration(
              color: c.surfaceSecondary,
              radius: DesignRadii.chip,
              borderColor: c.divider,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _MetricChip(
                    icon: CupertinoIcons.calendar,
                    label: 'Stay',
                    value:
                        '${booking.formattedCheckInDate} · ${booking.formattedCheckOutDate}',
                  ),
                ),
                Container(width: 1, height: 28, color: c.divider),
                const SizedBox(width: DesignSpacing.s12),
                _MetricChip(
                  icon: CupertinoIcons.money_dollar_circle,
                  label: propertyType.usesMonthlyRentFlow
                      ? 'Rent / mo'
                      : 'Rate / night',
                  value: formatInr(booking.monthlyRent),
                  alignEnd: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: DesignSpacing.s12),
          Wrap(
            spacing: DesignSpacing.s8,
            runSpacing: DesignSpacing.s8,
            children: [
              _StatusTag(
                icon: CupertinoIcons.shield_lefthalf_fill,
                label: 'Deposit ${formatInr(booking.securityDeposit)}',
                token: c.info,
              ),
              _StatusTag(
                icon: booking.pendingDues > 0
                    ? CupertinoIcons.exclamationmark_circle_fill
                    : CupertinoIcons.checkmark_circle_fill,
                label: booking.pendingDues > 0
                    ? 'Due ${formatInr(booking.pendingDues)}'
                    : 'Dues Clear',
                token: booking.pendingDues > 0 ? c.danger : c.success,
              ),
              if (booking.maskedAadhaar != null &&
                  booking.maskedAadhaar!.isNotEmpty)
                _StatusTag(
                  icon: CupertinoIcons.doc_person_fill,
                  label: booking.maskedAadhaar!,
                  token: c.statusMaintenance,
                ),
            ],
          ),
          const SizedBox(height: DesignSpacing.s12),
          Divider(height: 1, color: c.divider),
          const SizedBox(height: DesignSpacing.s8),
          Row(
            children: [
              if (booking.status == BookingStatus.upcoming &&
                  onCheckIn != null) ...[
                Expanded(
                  child: PermissionGate(
                    menuKey: 'booking',
                    action: PermissionActionType.edit,
                    hideWhenLocked: true,
                    child: _QuickActionChip(
                      key: Key('booking_checkin_${booking.bookingId}'),
                      icon: CupertinoIcons.checkmark_circle_fill,
                      label: 'Check-In',
                      background: c.success.background,
                      border: c.success.border,
                      foreground: c.success.foreground,
                      onTap: onCheckIn!,
                    ),
                  ),
                ),
                const SizedBox(width: DesignSpacing.s8),
              ],
              if (isLiveStay && onCheckOut != null) ...[
                Expanded(
                  child: PermissionGate(
                    menuKey: 'booking',
                    action: PermissionActionType.edit,
                    hideWhenLocked: true,
                    child: _QuickActionChip(
                      key: Key('booking_checkout_${booking.bookingId}'),
                      icon: CupertinoIcons.arrow_right_square_fill,
                      label: 'Check-Out',
                      background: c.brandContainer,
                      border: c.brandBorder,
                      foreground: c.brandText,
                      onTap: onCheckOut!,
                    ),
                  ),
                ),
                const SizedBox(width: DesignSpacing.s8),
              ],
              if (isLiveStay && onExtend != null) ...[
                Expanded(
                  child: PermissionGate(
                    menuKey: 'booking',
                    action: PermissionActionType.edit,
                    hideWhenLocked: true,
                    child: _QuickActionChip(
                      icon: CupertinoIcons.calendar_badge_plus,
                      label: 'Extend',
                      background: c.info.background,
                      border: c.info.border,
                      foreground: c.info.foreground,
                      onTap: onExtend!,
                    ),
                  ),
                ),
                const SizedBox(width: DesignSpacing.s8),
              ],
              if (onInvoicePdf != null)
                Expanded(
                  child: _QuickActionChip(
                    key: Key('booking_invoice_${booking.bookingId}'),
                    icon: CupertinoIcons.doc_text_fill,
                    label: 'Invoice PDF',
                    background: c.surfaceSecondary,
                    border: c.border,
                    foreground: c.textPrimary,
                    onTap: onInvoicePdf!,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool alignEnd;

  const _MetricChip({
    required this.icon,
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: c.textSecondary),
            const SizedBox(width: DesignSpacing.s4),
            Text(label, style: t.caption.copyWith(color: c.textSecondary)),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: t.labelCompact
              .copyWith(color: c.textPrimary, fontWeight: FontWeight.w700)
              .tabular,
        ),
      ],
    );
  }
}

class _StatusTag extends StatelessWidget {
  final IconData icon;
  final String label;
  final DesignStatusToken token;

  const _StatusTag({
    required this.icon,
    required this.label,
    required this.token,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.designText;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignSpacing.s8,
        vertical: DesignSpacing.s4,
      ),
      decoration: DesignRadii.decoration(
        color: token.background,
        radius: DesignRadii.chip,
        borderColor: token.border,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: token.foreground),
          const SizedBox(width: DesignSpacing.s4),
          Text(
            label,
            style: t.caption
                .copyWith(fontWeight: FontWeight.w600, color: token.foreground)
                .tabular,
          ),
        ],
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color border;
  final Color foreground;
  final VoidCallback onTap;

  const _QuickActionChip({
    super.key,
    required this.icon,
    required this.label,
    required this.background,
    required this.border,
    required this.foreground,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final shape = DesignRadii.chipShape(side: BorderSide(color: border));

    return Semantics(
      button: true,
      label: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: DesignSpacing.minTouchTarget,
        ),
        child: Center(
          child: DecoratedBox(
            decoration: ShapeDecoration(color: background, shape: shape),
            child: Material(
              type: MaterialType.transparency,
              shape: shape,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                customBorder: shape,
                hoverColor: c.interactiveHover,
                splashColor: c.interactivePressed,
                onTap: () {
                  HapticFeedback.lightImpact();
                  onTap();
                },
                child: SizedBox(
                  height: 40,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DesignSpacing.s8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, size: 14, color: foreground),
                        const SizedBox(width: DesignSpacing.s4),
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              color: foreground,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
