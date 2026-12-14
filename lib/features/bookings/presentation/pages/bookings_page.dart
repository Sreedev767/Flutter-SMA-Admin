import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design_system/design_system.dart';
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

/// Ultra-Premium Apple HIG Bookings Hub (`/bookings`).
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? AppColors.appleRed : AppColors.appleGreen,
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
            'No active booking found for the selected bed.',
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
        title: const Text('Bed Already Occupied'),
        content: Padding(
          padding: const EdgeInsets.only(top: 6),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canvasBg = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final propertyId = ref.watch(activePropertyIdProvider);
    final propertyType = ref.watch(activePropertyTypeProvider);
    final permissionsAsync = ref.watch(permissionsProvider);
    final state = ref.watch(bookingsNotifierProvider);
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

    final headerSurface = isDark ? AppColors.darkSurface : Colors.white;
    final headerBorder = isDark
        ? AppColors.darkSeparator
        : const Color(0xFFE2E8F0);

    return ConnectivityGuard(
      child: Scaffold(
        backgroundColor: canvasBg,
        body: Column(
          children: [
            Container(
              color: headerSurface,
              height: MediaQuery.of(context).padding.top,
            ),
            Expanded(
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  CupertinoSliverRefreshControl(onRefresh: _refresh),
                  SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      decoration: BoxDecoration(
                        color: headerSurface,
                        border: Border(
                          bottom: BorderSide(color: headerBorder, width: 1),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pageTitle,
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.6,
                                    color: textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${state.bookings.length} total · ${state.countForStatus(BookingStatus.active)} active stays',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PermissionGate(
                            menuKey: 'booking',
                            action: PermissionActionType.create,
                            hideWhenLocked: true,
                            child: IosG2Button(
                              key: const Key('bookings_add_checkin_button'),
                              label: ctaLabel,
                              leadingIcon: CupertinoIcons.person_badge_plus,
                              expand: false,
                              height: 40,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                              ),
                              onPressed: () =>
                                  context.push('/bookings/check-in'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (widget.showSegmentBar)
                    const SliverToBoxAdapter(
                      child: BookingsSegmentBar(
                        activeView: BookingsRouteView.list,
                      ),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      IosG2TextField(
                        key: const Key('bookings_search_field'),
                        controller: _searchController,
                        hintText: searchHint,
                        prefixIcon: CupertinoIcons.search,
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: Icon(
                                  CupertinoIcons.xmark_circle_fill,
                                  size: 18,
                                  color: textSecondary,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  ref
                                      .read(bookingsNotifierProvider.notifier)
                                      .setSearchQuery('');
                                  setState(() {});
                                },
                              )
                            : null,
                        onChanged: (value) {
                          ref
                              .read(bookingsNotifierProvider.notifier)
                              .setSearchQuery(value);
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 40,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: BookingStatus.values.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final status = BookingStatus.values[index];
                            final selected = state.selectedStatus == status;
                            final count = state.countForStatus(status);
                            final style = BookingStatusStyle.of(
                              status,
                              isDark: isDark,
                            );

                            return GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                ref
                                    .read(bookingsNotifierProvider.notifier)
                                    .selectStatus(status);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: AppShapes.decoration(
                                  color: selected
                                      ? AppColors.brandRose
                                      : (isDark
                                            ? AppColors.darkSurface
                                            : AppColors.lightSurface),
                                  gradient: selected
                                      ? AppColors.brandRoseGradient
                                      : null,
                                  radius: AppShapes.chipRadius,
                                  borderColor: selected
                                      ? null
                                      : (isDark
                                            ? AppColors.darkSeparator
                                            : AppColors.lightGroupedSeparator),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      style.icon,
                                      size: 14,
                                      color: selected
                                          ? Colors.white
                                          : style.accent,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      status.label,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: selected
                                            ? Colors.white
                                            : textPrimary,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? Colors.white.withValues(
                                                alpha: 0.22,
                                              )
                                            : style.surfaceTint,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '$count',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: selected
                                              ? Colors.white
                                              : style.accent,
                                        ),
                                      ),
                                    ),
                                  ],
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
              if (state.errorMessage != null && state.bookings.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverToBoxAdapter(
                    child: IosG2Card(
                      child: Column(
                        children: [
                          const Icon(
                            CupertinoIcons.exclamationmark_circle,
                            color: AppColors.appleRed,
                            size: 36,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            state.errorMessage!,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: textPrimary),
                          ),
                          const SizedBox(height: 14),
                          IosG2Button(
                            label: 'Retry',
                            variant: IosG2ButtonVariant.secondary,
                            expand: false,
                            height: 40,
                            onPressed: _refresh,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (state.isLoading && !state.hasLoaded)
                const SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverToBoxAdapter(child: BookingsSkeletonLoader()),
                )
              else if (filtered.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
                  sliver: SliverToBoxAdapter(
                    child: IosG2Card(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 34,
                      ),
                      child: Column(
                        children: [
                          Icon(
                            CupertinoIcons.calendar_badge_minus,
                            size: 40,
                            color: textSecondary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No ${state.selectedStatus.label} Bookings',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            state.searchQuery.isNotEmpty
                                ? 'No bookings match "${state.searchQuery}".'
                                : 'Start a 3-step resident check-in to allocate a bed with digital KYC.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: textSecondary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          PermissionGate(
                            menuKey: 'booking',
                            action: PermissionActionType.create,
                            hideWhenLocked: true,
                            child: IosG2Button(
                              label: 'New Resident Check-In',
                              leadingIcon: CupertinoIcons.person_badge_plus,
                              expand: false,
                              height: 44,
                              onPressed: () =>
                                  context.push('/bookings/check-in'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                  sliver: SliverList.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final booking = filtered[index];
                      return _BookingCard(
                        booking: booking,
                        propertyType: propertyType,
                        onTap: () =>
                            context.push('/bookings/${booking.bookingId}'),
                        onCheckIn: propertyId != null && propertyId > 0
                            ? () => _quickCheckIn(booking, propertyId)
                            : null,
                        onCheckOut: propertyId != null && propertyId > 0
                            ? () => _openCheckoutSheet(booking, propertyId)
                            : null,
                        onExtend: propertyId != null && propertyId > 0
                            ? () => _openExtendSheet(booking, propertyId)
                            : null,
                        onInvoicePdf: propertyId != null && propertyId > 0
                            ? () => _generateInvoicePdf(booking, propertyId)
                            : null,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final style = BookingStatusStyle.of(booking.status, isDark: isDark);
    final isLiveStay =
        booking.status == BookingStatus.active ||
        booking.status == BookingStatus.notice;

    return IosG2Card(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: AppShapes.decoration(
                  color: style.surfaceTint,
                  radius: 12,
                  borderColor: style.borderTint,
                ),
                child: Icon(style.icon, color: style.accent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.tenantName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(
                          CupertinoIcons.bed_double_fill,
                          size: 13,
                          color: AppColors.brandRose,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            booking.roomBedLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: AppShapes.decoration(
                  color: style.surfaceTint,
                  radius: 10,
                  borderColor: style.borderTint,
                ),
                child: Text(
                  style.label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: style.accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: AppShapes.decoration(
              color: isDark
                  ? AppColors.darkElevatedSurface
                  : AppColors.lightBackground,
              radius: AppShapes.chipRadius,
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
                Container(
                  width: 1,
                  height: 26,
                  color: isDark
                      ? AppColors.darkSeparator
                      : AppColors.lightGroupedSeparator,
                ),
                const SizedBox(width: 10),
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
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _StatusTag(
                icon: CupertinoIcons.shield_lefthalf_fill,
                label: 'Deposit ${formatInr(booking.securityDeposit)}',
                accent: AppColors.appleBlue,
              ),
              _StatusTag(
                icon: booking.pendingDues > 0
                    ? CupertinoIcons.exclamationmark_circle_fill
                    : CupertinoIcons.checkmark_circle_fill,
                label: booking.pendingDues > 0
                    ? 'Due ${formatInr(booking.pendingDues)}'
                    : 'Dues Clear',
                accent: booking.pendingDues > 0
                    ? AppColors.appleRed
                    : AppColors.appleGreen,
              ),
              if (booking.maskedAadhaar != null &&
                  booking.maskedAadhaar!.isNotEmpty)
                _StatusTag(
                  icon: CupertinoIcons.doc_person_fill,
                  label: booking.maskedAadhaar!,
                  accent: AppColors.lightTextSecondary,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(
            height: 1,
            color: isDark
                ? AppColors.darkSeparator
                : AppColors.lightGroupedSeparator,
          ),
          const SizedBox(height: 10),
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
                      color: AppColors.appleGreen,
                      onTap: onCheckIn!,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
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
                      color: AppColors.brandRose,
                      onTap: onCheckOut!,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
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
                      color: AppColors.appleBlue,
                      onTap: onExtend!,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              if (onInvoicePdf != null)
                Expanded(
                  child: _QuickActionChip(
                    key: Key('booking_invoice_${booking.bookingId}'),
                    icon: CupertinoIcons.doc_text_fill,
                    label: 'Invoice PDF',
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: textSecondary),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontSize: 11, color: textSecondary)),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
        ),
      ],
    );
  }
}

class _StatusTag extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;

  const _StatusTag({
    required this.icon,
    required this.label,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: AppShapes.decoration(
        color: accent.withValues(alpha: isDark ? 0.16 : 0.09),
        radius: 9,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: accent),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionChip({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: AppShapes.decoration(
          color: color.withValues(alpha: isDark ? 0.16 : 0.09),
          radius: 10,
          borderColor: color.withValues(alpha: 0.25),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
