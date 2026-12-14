import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/safe_navigation.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../residents/application/residents_notifier.dart';
import '../../../residents/infrastructure/dtos/resident_dtos.dart';
import '../../application/operations_notifier.dart';
import '../../domain/operations_models.dart';

/// Unified Operations Hub covering Housekeeping, Maintenance Tickets,
/// Attendance-Driven Kitchen Forecast, and Customizable Tax & Pricing.
class OperationsHubPage extends ConsumerStatefulWidget {
  final String? initialTab;

  const OperationsHubPage({super.key, this.initialTab});

  @override
  ConsumerState<OperationsHubPage> createState() => _OperationsHubPageState();
}

class _OperationsHubPageState extends ConsumerState<OperationsHubPage> {
  int _selectedTab = 0;

  int _tabIndexFor(String? tab) {
    return switch ((tab ?? '').trim().toLowerCase()) {
      'maintenance' || 'tickets' => 1,
      'kitchen' || 'meals' => 2,
      'tax' || 'pricing' => 3,
      _ => 0,
    };
  }

  @override
  void initState() {
    super.initState();
    _selectedTab = _tabIndexFor(widget.initialTab);
  }

  @override
  void didUpdateWidget(covariant OperationsHubPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      setState(() => _selectedTab = _tabIndexFor(widget.initialTab));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(operationsNotifierProvider);
    final activePropertyId = ref.watch(activePropertyIdProvider) ?? 0;
    final activeProperty = ref.watch(activePropertyProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkBackground : AppTheme.lightBackground;
    final surfaceColor =
        isDark ? AppTheme.cardDarkBackground : AppTheme.cardLightBackground;
    final textPrimary =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final textSecondary =
        isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight;
    final dividerColor =
        isDark ? AppTheme.hairlineDividerDark : AppTheme.hairlineDividerLight;

    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          Container(
            color: surfaceColor,
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: surfaceColor,
                border: Border(
                  bottom: BorderSide(color: dividerColor, width: 1),
                ),
              ),
              child: Row(
                children: [
                  if (context.safeCanPop()) ...[
                    GestureDetector(
                      onTap: () => context.safePop(fallbackRoute: '/dashboard'),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkElevatedSurface
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: dividerColor),
                        ),
                        child: Icon(
                          CupertinoIcons.chevron_back,
                          color: textPrimary,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Operations Hub',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          activeProperty?.propertyName ?? 'Active Property',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.push('/notifications'),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: dividerColor),
                      ),
                      child: const Icon(
                        CupertinoIcons.bell,
                        color: AppColors.brandRose,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppTheme.primaryColor,
              onRefresh: () async {
                if (activePropertyId > 0) {
                  await ref
                      .read(operationsNotifierProvider.notifier)
                      .loadForProperty(activePropertyId);
                }
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (ref.watch(permissionsProvider).valueOrNull != null &&
                            (ref.watch(permissionsProvider).valueOrNull!.isOwner ||
                                ref
                                    .watch(permissionsProvider)
                                    .valueOrNull!
                                    .hasMenuPermission('assets.payments') ||
                                ref
                                    .watch(permissionsProvider)
                                    .valueOrNull!
                                    .hasMenuPermission('reports')))
                          _ShortcutActionChip(
                            icon: CupertinoIcons.chart_bar_alt_fill,
                            label: 'Finance & Ledger',
                            surfaceColor: surfaceColor,
                            dividerColor: dividerColor,
                            textColor: textPrimary,
                            onTap: () => context.push('/finance'),
                          ),
                        if (ref.watch(permissionsProvider).valueOrNull?.isOwner ??
                            false)
                          _ShortcutActionChip(
                            icon: CupertinoIcons.money_dollar_circle,
                            label: 'Owner Payouts',
                            surfaceColor: surfaceColor,
                            dividerColor: dividerColor,
                            textColor: textPrimary,
                            onTap: () => context.push('/operations/payouts'),
                          ),
                        PermissionGate(
                          menuKey: 'reports',
                          action: PermissionActionType.view,
                          hideWhenLocked: true,
                          child: _ShortcutActionChip(
                            icon: CupertinoIcons.sparkles,
                            label: 'Premium AI Copilot',
                            surfaceColor: surfaceColor,
                            dividerColor: dividerColor,
                            textColor: textPrimary,
                            onTap: () =>
                                context.push('/operations/ai-insights'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Segmented Tab Bar
                    SizedBox(
                      width: double.infinity,
                      child: CupertinoSlidingSegmentedControl<int>(
                        groupValue: _selectedTab,
                        children: const {
                          0: Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Text('Housekeeping', style: TextStyle(fontSize: 12)),
                          ),
                          1: Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Text('Maintenance', style: TextStyle(fontSize: 12)),
                          ),
                          2: Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Text('Kitchen', style: TextStyle(fontSize: 12)),
                          ),
                          3: Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Text('Tax', style: TextStyle(fontSize: 12)),
                          ),
                        },
                        onValueChanged: (val) {
                          if (val != null) setState(() => _selectedTab = val);
                        },
                      ),
                    ),
                    const SizedBox(height: 20),

                    if (state.isLoading &&
                        state.housekeepingRooms.isEmpty &&
                        state.maintenanceTickets.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: Center(child: CupertinoActivityIndicator()),
                      )
                    else if (_selectedTab == 0)
                      _HousekeepingTab(
                        rooms: state.housekeepingRooms,
                        roomServiceRequests: state.roomServiceRequests,
                        propertyId: activePropertyId,
                        surfaceColor: surfaceColor,
                        dividerColor: dividerColor,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      )
                    else if (_selectedTab == 1)
                      _MaintenanceTab(
                        tickets: state.maintenanceTickets,
                        propertyId: activePropertyId,
                        surfaceColor: surfaceColor,
                        dividerColor: dividerColor,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      )
                    else if (_selectedTab == 2)
                      _KitchenTab(
                        propertyId: activePropertyId,
                        forecast: state.kitchenForecast,
                        surfaceColor: surfaceColor,
                        dividerColor: dividerColor,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      )
                    else
                      PermissionGate(
                        menuKey: 'settings.taxes',
                        action: PermissionActionType.view,
                        child: _TaxTab(
                          propertyId: activePropertyId,
                          settings: state.taxSettings,
                          annual: state.annualTax,
                          pricingRules: state.pricingRules,
                          surfaceColor: surfaceColor,
                          dividerColor: dividerColor,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                      ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HousekeepingTab extends ConsumerWidget {
  final List<HousekeepingRoomItem> rooms;
  final List<RoomServiceItem> roomServiceRequests;
  final int propertyId;
  final Color surfaceColor;
  final Color dividerColor;
  final Color textPrimary;
  final Color textSecondary;

  const _HousekeepingTab({
    required this.rooms,
    required this.roomServiceRequests,
    required this.propertyId,
    required this.surfaceColor,
    required this.dividerColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (rooms.isEmpty)
          _EmptyStateBox(
            icon: CupertinoIcons.sparkles,
            title: 'No rooms synced yet',
            subtitle:
                'Once rooms are configured and migration 006 is applied, live Clean / Dirty / Occupied / Under Inspection status appears here.',
            surfaceColor: surfaceColor,
            dividerColor: dividerColor,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
          )
        else
          ...rooms.map((room) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: dividerColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Room ${room.roomNo}',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                      Text(
                        room.floorName,
                        style: TextStyle(fontSize: 12.5, color: textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: HousekeepingStatus.values.map((st) {
                      final active = room.status == st;
                      return GestureDetector(
                        onTap: () {
                          ref
                              .read(operationsNotifierProvider.notifier)
                              .updateRoomHousekeeping(
                                propertyId: propertyId,
                                roomId: room.roomId,
                                status: st,
                              );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: active ? AppTheme.primaryColor : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: active ? AppTheme.primaryColor : dividerColor,
                            ),
                          ),
                          child: Text(
                            st.apiValue,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: active ? Colors.white : textSecondary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            );
          }),
        const SizedBox(height: 16),
        Text(
          'In-Stay Room Service Queue',
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        if (roomServiceRequests.isEmpty)
          _EmptyStateBox(
            icon: CupertinoIcons.bell_circle,
            title: 'No pending room service requests',
            subtitle: 'Guest linen, water, laundry, and in-stay requests route directly here.',
            surfaceColor: surfaceColor,
            dividerColor: dividerColor,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
          )
        else
          ...roomServiceRequests.map((req) {
            final done = req.status.toLowerCase() == 'completed';
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: dividerColor),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${req.category}${req.roomId != null ? ' · Room #${req.roomId}' : ''}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        if (req.description.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            req.description,
                            style: TextStyle(fontSize: 12.5, color: textSecondary),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Text(
                          '${req.priority} · ${req.status}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: done ? Colors.green : AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!done)
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      color: AppTheme.primaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      onPressed: () {
                        ref
                            .read(operationsNotifierProvider.notifier)
                            .updateRoomServiceStatus(
                              propertyId: propertyId,
                              requestId: req.requestId,
                              status: 'Completed',
                            );
                      },
                      child: const Text(
                        'Complete',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _MaintenanceTab extends ConsumerWidget {
  final List<MaintenanceTicketItem> tickets;
  final int propertyId;
  final Color surfaceColor;
  final Color dividerColor;
  final Color textPrimary;
  final Color textSecondary;

  const _MaintenanceTab({
    required this.tickets,
    required this.propertyId,
    required this.surfaceColor,
    required this.dividerColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  void _openCreateTicketDialog(BuildContext context, WidgetRef ref) {
    showCupertinoDialog<void>(
      context: context,
      builder: (_) => _CreateMaintenanceTicketDialog(
        onSubmit: (title, description, priority) => ref
            .read(operationsNotifierProvider.notifier)
            .createMaintenanceTicket(
              propertyId: propertyId,
              title: title,
              description: description,
              priority: priority,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: CupertinoButton(
            color: AppTheme.primaryColor,
            borderRadius: BorderRadius.circular(12),
            padding: const EdgeInsets.symmetric(vertical: 12),
            onPressed: () => _openCreateTicketDialog(context, ref),
            child: const Text(
              '+ Log Maintenance Ticket',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (tickets.isEmpty)
          _EmptyStateBox(
            icon: CupertinoIcons.wrench,
            title: 'No open maintenance tickets',
            subtitle: 'Log plumbing, electrical, or room repair issues directly for your staff queue.',
            surfaceColor: surfaceColor,
            dividerColor: dividerColor,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
          )
        else
          ...tickets.map((t) {
            final resolved = t.status.toLowerCase() == 'resolved';
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: dividerColor),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.title,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        if (t.description.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            t.description,
                            style: TextStyle(fontSize: 12.5, color: textSecondary),
                          ),
                        ],
                        const SizedBox(height: 6),
                        Text(
                          '${t.priority} · ${t.status}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: resolved ? Colors.green : AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!resolved)
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      color: AppTheme.primaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      onPressed: () {
                        ref
                            .read(operationsNotifierProvider.notifier)
                            .resolveMaintenanceTicket(
                              propertyId: propertyId,
                              ticketId: t.ticketId,
                            );
                      },
                      child: const Text(
                        'Resolve',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _KitchenTab extends ConsumerWidget {
  final int propertyId;
  final KitchenForecastSummary forecast;
  final Color surfaceColor;
  final Color dividerColor;
  final Color textPrimary;
  final Color textSecondary;

  const _KitchenTab({
    required this.propertyId,
    required this.forecast,
    required this.surfaceColor,
    required this.dividerColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Morning Kitchen Forecast',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Calculated from overnight resident attendance minus approved leaves.',
                style: TextStyle(fontSize: 12.5, color: textSecondary),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _MetricTile(
                    label: 'Active',
                    value: '${forecast.activeResidentsCount}',
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                  _MetricTile(
                    label: 'On Leave',
                    value: '${forecast.residentsOnLeaveCount}',
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                  _MetricTile(
                    label: 'Expected',
                    value: '${forecast.expectedHeadcount}',
                    textPrimary: AppTheme.primaryColor,
                    textSecondary: textSecondary,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Today Meal Check-Offs',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _MetricTile(
                    label: 'Breakfast',
                    value: '${forecast.breakfastCheckedOff}/${forecast.expectedHeadcount}',
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                  _MetricTile(
                    label: 'Lunch',
                    value: '${forecast.lunchCheckedOff}/${forecast.expectedHeadcount}',
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                  _MetricTile(
                    label: 'Dinner',
                    value: '${forecast.dinnerCheckedOff}/${forecast.expectedHeadcount}',
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final slot in const ['Breakfast', 'Lunch', 'Dinner'])
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      color: AppTheme.primaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      onPressed: propertyId > 0
                          ? () => _pickResidentAndCheckOffMeal(
                                context: context,
                                ref: ref,
                                propertyId: propertyId,
                                slot: slot,
                              )
                          : null,
                      child: Text(
                        '+ Check-Off $slot',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
  Future<void> _pickResidentAndCheckOffMeal({
    required BuildContext context,
    required WidgetRef ref,
    required int propertyId,
    required String slot,
  }) async {
    var residentsState = ref.read(residentsNotifierProvider);
    if (!residentsState.hasLoaded ||
        residentsState.activePropertyId != propertyId) {
      await ref
          .read(residentsNotifierProvider.notifier)
          .loadResidents(propertyId: propertyId);
      residentsState = ref.read(residentsNotifierProvider);
    }

    if (!context.mounted) return;
    final activeResidents = residentsState.residents
        .where((r) => r.occupantId > 0)
        .toList();

    if (activeResidents.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No active residents found to check off for this meal.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final selected = await showModalBottomSheet<ResidentItemDto>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                'Select Resident for $slot Check-Off',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: activeResidents.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, idx) {
                  final resident = activeResidents[idx];
                  return ListTile(
                    key: Key('meal_checkoff_resident_${resident.occupantId}'),
                    leading: const Icon(CupertinoIcons.person_crop_circle),
                    title: Text(resident.fullName),
                    subtitle: Text(resident.unitLabel),
                    onTap: () => Navigator.of(sheetCtx).pop(resident),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );

    if (selected == null || !context.mounted) return;
    try {
      await ref
          .read(operationsNotifierProvider.notifier)
          .quickCheckOffMeal(
            propertyId: propertyId,
            occupantId: selected.occupantId,
            mealSlot: slot,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$slot check-off logged for ${selected.fullName}.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not log $slot check-off: $e'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.appleRed,
          ),
        );
      }
    }
  }
}

class _TaxTab extends ConsumerWidget {
  final int propertyId;
  final PropertyTaxSettings settings;
  final AnnualTaxSummary annual;
  final List<DynamicPricingRuleItem> pricingRules;
  final Color surfaceColor;
  final Color dividerColor;
  final Color textPrimary;
  final Color textSecondary;

  const _TaxTab({
    required this.propertyId,
    required this.settings,
    required this.annual,
    required this.pricingRules,
    required this.surfaceColor,
    required this.dividerColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  void _openAddPricingRuleDialog(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (_) => _AddPricingRuleDialog(
        propertyId: propertyId,
        onSave: (ruleName, trigger, adjustmentValue) => ref
            .read(operationsNotifierProvider.notifier)
            .createPricingRule(
              propertyId: propertyId,
              ruleName: ruleName,
              triggerType: trigger,
              minOccupancyPercent: trigger == 'OCCUPANCY' ? 85 : null,
              minStayNights: trigger == 'STAY_LENGTH' ? 7 : null,
              adjustmentValue: adjustmentValue,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Property Tax Calculation',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Switch tax calculation on or off per property.',
                          style: TextStyle(fontSize: 12.5, color: textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Switch.adaptive(
                    value: settings.isTaxEnabled,
                    onChanged: (enabled) {
                      ref
                          .read(operationsNotifierProvider.notifier)
                          .saveTaxSettings(settings.copyWith(isTaxEnabled: enabled));
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Mode: ${settings.taxMode} · Rate: ${settings.taxRatePercent.toStringAsFixed(1)}% · Scope: ${settings.applyScope}',
                style: TextStyle(fontSize: 12.5, color: textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Annual Tax Report (${annual.fiscalYear})',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _MetricTile(
                    label: 'Taxable Revenue',
                    value: '₹${annual.totalTaxableRevenue.toStringAsFixed(0)}',
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                  _MetricTile(
                    label: 'Est. Tax Liability',
                    value: '₹${annual.estimatedTaxLiability.toStringAsFixed(0)}',
                    textPrimary: AppTheme.primaryColor,
                    textSecondary: textSecondary,
                  ),
                  _MetricTile(
                    label: 'Transactions',
                    value: '${annual.taxableTransactionCount}',
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Dynamic Pricing Rules',
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: textPrimary,
              ),
            ),
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              color: AppTheme.primaryColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              onPressed: () => _openAddPricingRuleDialog(context, ref),
              child: const Text(
                '+ Add Rule',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (pricingRules.isEmpty)
          _EmptyStateBox(
            icon: CupertinoIcons.graph_circle,
            title: 'No dynamic pricing rules yet',
            subtitle: 'Automate occupancy surge, seasonal demand, and extended-stay discounts.',
            surfaceColor: surfaceColor,
            dividerColor: dividerColor,
            textPrimary: textPrimary,
            textSecondary: textSecondary,
          )
        else
          ...pricingRules.map((rule) {
            final sign = rule.adjustmentValue >= 0 ? '+' : '';
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: dividerColor),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rule.ruleName,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${rule.triggerType} · ${rule.isActive ? 'Active' : 'Paused'}',
                          style: TextStyle(fontSize: 12, color: textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$sign${rule.adjustmentValue.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _ShortcutActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color surfaceColor;
  final Color dividerColor;
  final Color textColor;
  final VoidCallback onTap;

  const _ShortcutActionChip({
    required this.icon,
    required this.label,
    required this.surfaceColor,
    required this.dividerColor,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: dividerColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: AppTheme.primaryColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final Color textPrimary;
  final Color textSecondary;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 12, color: textSecondary)),
        ],
      ),
    );
  }
}

class _EmptyStateBox extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color surfaceColor;
  final Color dividerColor;
  final Color textPrimary;
  final Color textSecondary;

  const _EmptyStateBox({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.surfaceColor,
    required this.dividerColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: dividerColor),
      ),
      child: Column(
        children: [
          Icon(icon, size: 30, color: textSecondary),
          const SizedBox(height: 10),
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: textSecondary, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _CreateMaintenanceTicketDialog extends StatefulWidget {
  final Future<bool> Function(
    String title,
    String description,
    String priority,
  )
  onSubmit;

  const _CreateMaintenanceTicketDialog({required this.onSubmit});

  @override
  State<_CreateMaintenanceTicketDialog> createState() =>
      _CreateMaintenanceTicketDialogState();
}

class _CreateMaintenanceTicketDialogState
    extends State<_CreateMaintenanceTicketDialog> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();
  String _priority = 'High';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Log Maintenance Ticket'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(labelText: 'Issue Title'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _descCtrl,
            decoration: const InputDecoration(labelText: 'Details'),
            maxLines: 2,
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _priority,
            items: const [
              DropdownMenuItem(value: 'Low', child: Text('Low')),
              DropdownMenuItem(value: 'Normal', child: Text('Normal')),
              DropdownMenuItem(value: 'High', child: Text('High')),
              DropdownMenuItem(value: 'Critical', child: Text('Critical')),
            ],
            onChanged: (v) => setState(() => _priority = v ?? 'Normal'),
            decoration: const InputDecoration(labelText: 'Priority'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_titleCtrl.text.trim().isEmpty) return;
            await widget.onSubmit(
              _titleCtrl.text.trim(),
              _descCtrl.text.trim(),
              _priority,
            );
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('Create'),
        ),
      ],
    );
  }
}

class _AddPricingRuleDialog extends StatefulWidget {
  final int propertyId;
  final Future<bool> Function(
    String ruleName,
    String trigger,
    double adjustmentValue,
  )
  onSave;

  const _AddPricingRuleDialog({
    required this.propertyId,
    required this.onSave,
  });

  @override
  State<_AddPricingRuleDialog> createState() => _AddPricingRuleDialogState();
}

class _AddPricingRuleDialogState extends State<_AddPricingRuleDialog> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _adjustCtrl = TextEditingController(text: '10');
  String _trigger = 'OCCUPANCY';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _adjustCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      title: const Text('Add Dynamic Pricing Rule'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Rule Name',
              hintText: 'High Occupancy Surge',
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _trigger,
            items: const [
              DropdownMenuItem(
                value: 'OCCUPANCY',
                child: Text('High Occupancy (>= 85%)'),
              ),
              DropdownMenuItem(
                value: 'SEASONAL',
                child: Text('Seasonal Demand'),
              ),
              DropdownMenuItem(
                value: 'STAY_LENGTH',
                child: Text('Extended Stay (>= 7 nights)'),
              ),
            ],
            onChanged: (v) => setState(() => _trigger = v ?? 'OCCUPANCY'),
            decoration: const InputDecoration(labelText: 'Trigger'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _adjustCtrl,
            keyboardType: const TextInputType.numberWithOptions(
              signed: true,
              decimal: true,
            ),
            decoration: const InputDecoration(
              labelText: 'Rate Adjustment (%)',
              hintText: '15 or -8',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_nameCtrl.text.trim().isEmpty || widget.propertyId <= 0) return;
            final val = double.tryParse(_adjustCtrl.text.trim()) ?? 10.0;
            await widget.onSave(_nameCtrl.text.trim(), _trigger, val);
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('Save Rule'),
        ),
      ],
    );
  }
}
