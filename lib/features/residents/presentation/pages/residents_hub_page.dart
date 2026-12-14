import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/router/safe_navigation.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../bookings/infrastructure/services/booking_pdf_service.dart';
import '../../../bookings/presentation/pages/bookings_page.dart';
import '../../../bookings/presentation/widgets/bookings_segment_bar.dart';
import '../../../rooms/presentation/widgets/bed_status_style.dart';
import '../../application/residents_notifier.dart';
import '../../infrastructure/dtos/resident_dtos.dart';
import '../widgets/leave_management_sheet.dart';
import '../widgets/resident_card.dart';

/// Hostel / PG Active Residents Roster, Leave Management & Rent Reminders Hub
/// (`/bookings?view=residents` or `/residents`, `IA-04`).
///
/// Check-In lives strictly at `/bookings/check-in`; Rent Collection lives at
/// `/finance?tab=dues`; Checkout lives at `/bookings/:bookingId`.
class ResidentsHubPage extends ConsumerStatefulWidget {
  final String? initialAction;
  final String? initialFilter;
  final int? preselectedRoomId;
  final int? preselectedBedId;
  final bool showBackButton;
  final bool showSegmentBar;

  const ResidentsHubPage({
    super.key,
    this.initialAction,
    this.initialFilter,
    this.preselectedRoomId,
    this.preselectedBedId,
    this.showBackButton = true,
    this.showSegmentBar = false,
  });

  @override
  ConsumerState<ResidentsHubPage> createState() => _ResidentsHubPageState();
}

class _ResidentsHubPageState extends ConsumerState<ResidentsHubPage> {
  final TextEditingController _searchController = TextEditingController();

  static ResidentFilter? _parseFilter(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    return switch (normalized) {
      'all' => ResidentFilter.all,
      'dues' || 'due' || 'rentdue' => ResidentFilter.rentDue,
      'leave' || 'onleave' => ResidentFilter.onLeave,
      'paid' => ResidentFilter.paid,
      _ => null,
    };
  }

  void _applyFilterFromRoute(String? rawFilter) {
    final filter = _parseFilter(rawFilter);
    if (filter == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(residentsNotifierProvider.notifier).selectFilter(filter);
    });
  }

  @override
  void initState() {
    super.initState();
    _applyFilterFromRoute(widget.initialFilter);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final propertyId = ref.read(activePropertyIdProvider);
      if (propertyId != null && propertyId > 0) {
        final state = ref.read(residentsNotifierProvider);
        if (!state.hasLoaded && !state.isLoading) {
          ref
              .read(residentsNotifierProvider.notifier)
              .loadResidents(propertyId: propertyId);
        }
      }
    });
  }

  @override
  void didUpdateWidget(covariant ResidentsHubPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialFilter != widget.initialFilter) {
      _applyFilterFromRoute(widget.initialFilter);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFeedback(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? AppColors.appleRed : AppColors.appleGreen,
          content: Text(
            message,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
  }

  Future<void> _refresh() async {
    final propertyId = ref.read(activePropertyIdProvider);
    if (propertyId == null || propertyId <= 0) return;
    await ref
        .read(residentsNotifierProvider.notifier)
        .loadResidents(propertyId: propertyId, isRefresh: true);
  }

  Future<void> _openReminderSheet(
    int propertyId,
    ResidentItemDto resident,
    String propertyName,
  ) async {
    final due = resident.pendingFee > 0
        ? resident.pendingFee
        : resident.monthlyRent;
    final reminderMessage =
        'Hi ${resident.fullName}, gentle reminder from $propertyName: '
        'your monthly rent of ${formatInr(due)} (${resident.unitLabel}) is pending. '
        'Please settle at your earliest convenience. Thank you!';

    await showIosG2BottomSheet<void>(
      context: context,
      title: 'Send Rent Reminder',
      subtitle: '${resident.fullName} · Due ${formatInr(due)}',
      builder: (sheetCtx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IosG2Button(
            label: 'Send Official In-App / SMS Reminder',
            leadingIcon: CupertinoIcons.bell_fill,
            onPressed: () async {
              Navigator.of(sheetCtx).pop();
              final outcome = await ref
                  .read(residentsNotifierProvider.notifier)
                  .sendFeeReminder(
                    propertyId: propertyId,
                    occupantId: resident.occupantId,
                    dueAmount: due,
                  );
              _showFeedback(
                outcome.isSuccess
                    ? (outcome.message ?? 'Fee reminder sent.')
                    : (outcome.errorMessage ?? 'Reminder failed.'),
                isError: !outcome.isSuccess,
              );
            },
          ),
          const SizedBox(height: 10),
          IosG2Button(
            label: 'Send via WhatsApp',
            variant: IosG2ButtonVariant.secondary,
            leadingIcon: CupertinoIcons.paperplane_fill,
            onPressed: () async {
              Navigator.of(sheetCtx).pop();
              final apiOutcome = await ref
                  .read(residentsNotifierProvider.notifier)
                  .sendWhatsAppReminder(
                    mobile: resident.mobile,
                    message: reminderMessage,
                  );
              if (apiOutcome.isSuccess) {
                _showFeedback('WhatsApp reminder dispatched.');
              } else {
                await WhatsAppShareService.shareReceipt(
                  phone: resident.mobile,
                  message: reminderMessage,
                );
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canvas = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final propertyId = ref.watch(activePropertyIdProvider) ?? 0;
    final activeProperty = ref.watch(activePropertyProvider);
    final state = ref.watch(residentsNotifierProvider);
    final filtered = state.filteredResidents;

    return ConnectivityGuard(
      child: Scaffold(
        backgroundColor: canvas,
        body: SafeArea(
          bottom: false,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              CupertinoSliverRefreshControl(onRefresh: _refresh),

              if (widget.showSegmentBar)
                const SliverToBoxAdapter(
                  child: BookingsSegmentBar(
                    activeView: BookingsRouteView.residents,
                  ),
                ),

              // Minimal Apple HIG Header (roster, leaves, reminders — Check-In via /bookings/check-in)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (widget.showBackButton) ...[
                            GestureDetector(
                              key: const Key('residents_back_button'),
                              onTap: () {
                                HapticFeedback.lightImpact();
                                context.safePop(fallbackRoute: '/bookings');
                              },
                              child: Container(
                                width: 38,
                                height: 38,
                                margin: const EdgeInsets.only(right: 10),
                                decoration: AppShapes.decoration(
                                  color: isDark
                                      ? AppColors.darkSurface
                                      : Colors.white,
                                  radius: 12,
                                  borderColor: isDark
                                      ? AppColors.darkSeparator
                                      : AppColors.lightGroupedSeparator,
                                ),
                                child: Icon(
                                  CupertinoIcons.chevron_left,
                                  size: 18,
                                  color: primaryText,
                                ),
                              ),
                            ),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Residents Roster',
                                  style: TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.6,
                                    color: primaryText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  activeProperty != null
                                      ? '${activeProperty.propertyName} · ${state.totalCount} active'
                                      : '${state.totalCount} active residents',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: secondaryText,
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
                              key: const Key('residents_new_checkin_button'),
                              label: 'Check-In',
                              leadingIcon: CupertinoIcons.person_badge_plus,
                              expand: false,
                              height: 40,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              onPressed: () =>
                                  context.push('/bookings/check-in'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // KPI Strip
                      IosG2Card(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        cornerRadius: 16,
                        child: Row(
                          children: [
                            _KpiMetric(
                              label: 'Residents',
                              value: '${state.totalCount}',
                              color: primaryText,
                              selected:
                                  state.selectedFilter == ResidentFilter.all,
                              onTap: () => ref
                                  .read(residentsNotifierProvider.notifier)
                                  .selectFilter(ResidentFilter.all),
                            ),
                            _KpiMetric(
                              label: 'Rent Due',
                              value: '${state.dueCount}',
                              color: AppColors.appleRed,
                              selected:
                                  state.selectedFilter ==
                                  ResidentFilter.rentDue,
                              onTap: () => ref
                                  .read(residentsNotifierProvider.notifier)
                                  .selectFilter(ResidentFilter.rentDue),
                            ),
                            _KpiMetric(
                              label: 'On Leave',
                              value: '${state.onLeaveCount}',
                              color: const Color(0xFFFF9F0A),
                              selected:
                                  state.selectedFilter ==
                                  ResidentFilter.onLeave,
                              onTap: () => ref
                                  .read(residentsNotifierProvider.notifier)
                                  .selectFilter(ResidentFilter.onLeave),
                            ),
                            _KpiMetric(
                              label: 'Pending',
                              value: formatInr(state.totalPendingAmount),
                              color: AppColors.brandRose,
                              selected: false,
                              onTap: () => ref
                                  .read(residentsNotifierProvider.notifier)
                                  .selectFilter(ResidentFilter.rentDue),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Search Bar
                      IosG2TextField(
                        key: const Key('residents_search_field'),
                        controller: _searchController,
                        hintText: 'Search resident, phone, room, or bed...',
                        prefixIcon: CupertinoIcons.search,
                        suffixIcon: _searchController.text.isNotEmpty
                            ? CupertinoButton(
                                padding: EdgeInsets.zero,
                                onPressed: () {
                                  _searchController.clear();
                                  ref
                                      .read(residentsNotifierProvider.notifier)
                                      .setSearchQuery('');
                                  setState(() {});
                                },
                                child: Icon(
                                  CupertinoIcons.xmark_circle_fill,
                                  size: 18,
                                  color: secondaryText,
                                ),
                              )
                            : null,
                        onChanged: (q) {
                          ref
                              .read(residentsNotifierProvider.notifier)
                              .setSearchQuery(q);
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: 10),

                      // Filter Chips
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: ResidentFilter.values.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final filter = ResidentFilter.values[index];
                            final selected = state.selectedFilter == filter;
                            final count = state.countForFilter(filter);
                            return GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                ref
                                    .read(residentsNotifierProvider.notifier)
                                    .selectFilter(filter);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 7,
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
                                            ? AppColors.darkBorder
                                            : AppColors.lightBorder),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      filter.label,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? Colors.white
                                            : primaryText,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '$count',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? Colors.white.withValues(
                                                alpha: 0.9,
                                              )
                                            : secondaryText,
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

              // Error State
              if (state.errorMessage != null && state.residents.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
                  sliver: SliverToBoxAdapter(
                    child: IosG2Card(
                      child: Column(
                        children: [
                          const Icon(
                            CupertinoIcons.exclamationmark_triangle_fill,
                            color: AppColors.appleRed,
                            size: 36,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            state.errorMessage!,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: primaryText),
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
                  padding: EdgeInsets.symmetric(vertical: 48),
                  sliver: SliverToBoxAdapter(
                    child: Center(child: CupertinoActivityIndicator(radius: 14)),
                  ),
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
                            CupertinoIcons.person_2_fill,
                            size: 40,
                            color: secondaryText,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            state.residents.isEmpty
                                ? 'No Residents Yet'
                                : 'No Matching Residents',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: primaryText,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            state.residents.isEmpty
                                ? 'Admit hostel or PG residents to track monthly rent dues, reminders, and leaves.'
                                : 'Try clearing your filter or search query.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: secondaryText,
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (state.residents.isEmpty)
                            PermissionGate(
                              menuKey: 'booking',
                              action: PermissionActionType.create,
                              hideWhenLocked: true,
                              child: IosG2Button(
                                label: 'New Check-In',
                                leadingIcon: CupertinoIcons.person_badge_plus,
                                expand: false,
                                height: 44,
                                onPressed: () =>
                                    context.push('/bookings/check-in'),
                              ),
                            )
                          else
                            IosG2Button(
                              label: 'Clear Filters',
                              variant: IosG2ButtonVariant.secondary,
                              expand: false,
                              height: 42,
                              onPressed: () {
                                _searchController.clear();
                                final notifier = ref.read(
                                  residentsNotifierProvider.notifier,
                                );
                                notifier.selectFilter(ResidentFilter.all);
                                notifier.setSearchQuery('');
                              },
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
                      final resident = filtered[index];
                      return ResidentCard(
                        resident: resident,
                        onOpenDues: () => context.go('/finance?tab=dues'),
                        onRemind: () => _openReminderSheet(
                          propertyId,
                          resident,
                          activeProperty?.propertyName ?? 'DormIn Hostel',
                        ),
                        onLeaveAction: () async {
                          final updated = await showLeaveManagementSheet(
                            context: context,
                            propertyId: propertyId,
                            resident: resident,
                            onCreateLeave: (payload) => ref
                                .read(residentsNotifierProvider.notifier)
                                .createLeaveRequest(payload),
                            onMarkReturn:
                                ({
                                  required int propertyId,
                                  required int occupantId,
                                  int? leaveId,
                                }) => ref
                                    .read(residentsNotifierProvider.notifier)
                                    .markLeaveReturn(
                                      propertyId: propertyId,
                                      occupantId: occupantId,
                                      leaveId: leaveId,
                                    ),
                          );
                          if (updated == true) {
                            _showFeedback(
                              resident.isOnLeave
                                  ? '${resident.fullName} marked as returned.'
                                  : 'Leave recorded for ${resident.fullName}.',
                            );
                          }
                        },
                        onOpenBooking: () {
                          if (resident.bookingId > 0) {
                            context.push('/bookings/${resident.bookingId}');
                          } else {
                            context.go('/bookings?view=list');
                          }
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KpiMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _KpiMetric({
    required this.label,
    required this.value,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sub = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          decoration: selected
              ? AppShapes.decoration(
                  color: color.withValues(alpha: isDark ? 0.16 : 0.09),
                  radius: 10,
                )
              : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: sub,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
