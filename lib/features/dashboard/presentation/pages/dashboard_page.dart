import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/domain/entities/property_feature_config.dart';
import '../../../../core/adaptive/domain/policies/permission_policy.dart';
import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design/design.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../../rooms/application/rooms_notifier.dart';
import '../../application/dashboard_notifier.dart';
import '../../domain/entities/dashboard_section_result.dart';
import '../../domain/entities/plan_entitlement_model.dart';
import '../../infrastructure/dtos/dashboard_dtos.dart';
import '../widgets/navigation/floating_bottom_nav.dart';
import '../widgets/priority/bookings_occupancy_pulse.dart';
import '../widgets/priority/dashboard_skeleton_loader.dart';
import '../widgets/priority/dashboard_top_header.dart';
import '../widgets/priority/property_isometric_hero.dart';
import '../widgets/priority/priority_quick_actions_grid.dart';
import '../widgets/priority/property_setup_sheet.dart';
import '../widgets/priority/secondary_analytics_section.dart';
import '../widgets/priority/todays_activity_feed.dart';
import '../widgets/staff_my_today_view.dart';

/// Interactive Apple HIG Priority Dashboard.
/// Ordered strictly by Owner/Staff daily workflow:
/// 1. Minimal iOS Top Header (Active Property Switcher + Single Notifications Bell -> `/notifications`)
/// 2. Pull-to-Refresh with Tactical 6-Chamber Revolver Cylinder Reload Animation
/// 3. Owner/Manager: Split KPI + Isometric Property Hero, Quick Actions, Activity Feed & Analytics
///    Operational Staff: Focused "My Today" workspace with linked/unlinked staff profile handling
class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  Future<void> _handleRefresh() async {
    HapticFeedback.mediumImpact();
    final perms = await ref.refresh(permissionsProvider.future);
    final propId =
        ref.read(activePropertyIdProvider) ??
        ((perms?.accessibleProperties.isNotEmpty ?? false)
            ? perms!.accessibleProperties.first.propertyId
            : null);

    if (propId != null && propId > 0) {
      String? propName;
      if (perms != null) {
        for (final p in perms.accessibleProperties) {
          if (p.propertyId == propId) {
            propName = p.propertyName;
            break;
          }
        }
      }
      await ref
          .read(dashboardNotifierProvider.notifier)
          .loadDashboard(
            propertyId: propId,
            permissions: perms,
            propertyName: propName,
            isRefresh: true,
          );
    }
    HapticFeedback.heavyImpact();
  }

  Widget _buildGunReloadRefreshIndicator(
    BuildContext context,
    RefreshIndicatorMode refreshState,
    double pulledExtent,
    double refreshTriggerPullDistance,
    double refreshIndicatorExtent,
  ) {
    final progress = (pulledExtent / refreshTriggerPullDistance).clamp(
      0.0,
      1.4,
    );
    final loadedChambers = switch (refreshState) {
      RefreshIndicatorMode.refresh => 6,
      RefreshIndicatorMode.done => 6,
      _ => (progress.clamp(0.0, 1.0) * 6).round().clamp(0, 6),
    };
    final rotationAngle = refreshState == RefreshIndicatorMode.refresh
        ? (DateTime.now().millisecondsSinceEpoch / 140.0) % (math.pi * 2)
        : progress * math.pi * 1.35;
    final statusLabel = switch (refreshState) {
      RefreshIndicatorMode.drag => 'Swipe to Reload · $loadedChambers/6',
      RefreshIndicatorMode.armed => 'Release to Lock Chamber',
      RefreshIndicatorMode.refresh => 'Chambering Live Data...',
      RefreshIndicatorMode.done => 'Chamber Locked · Updated',
      RefreshIndicatorMode.inactive => '',
    };

    if (pulledExtent < 8 && refreshState == RefreshIndicatorMode.inactive) {
      return const SizedBox.shrink();
    }

    final c = context.designColors;
    final t = context.designText;
    final pillBg = c.isDark ? c.surfaceElevated : c.surfaceInverse;
    final pillFg = c.isDark ? c.textPrimary : c.textInverse;

    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: DesignSpacing.s16),
      child: Opacity(
        opacity: (progress * 1.4).clamp(0.0, 1.0),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: DesignSpacing.s8,
          ),
          decoration: BoxDecoration(
            color: pillBg,
            borderRadius: BorderRadius.circular(18),
            boxShadow: DesignElevation.md(isDark: c.isDark),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 28,
                height: 28,
                child: CustomPaint(
                  painter: _RevolverCylinderPainter(
                    loadedChambers: loadedChambers,
                    rotationRadians: rotationAngle,
                    bodyColor: Color.lerp(pillBg, pillFg, 0.08)!,
                    rimColor: pillFg.withValues(alpha: 0.24),
                    loadedColor: c.brandPrimary,
                    emptyColor: c.background.withValues(alpha: 0.55),
                    primerColor: c.statusDue.accent,
                    hubColor: pillFg.withValues(alpha: 0.70),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    statusLabel,
                    style: t.caption.copyWith(
                      color: pillFg,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.1,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(6, (idx) {
                      final loaded = idx < loadedChambers;
                      return Container(
                        width: 10,
                        height: 3.5,
                        margin: const EdgeInsets.only(right: 3),
                        decoration: BoxDecoration(
                          color: loaded
                              ? (refreshState == RefreshIndicatorMode.done
                                    ? c.success.accent
                                    : c.brandPrimary)
                              : pillFg.withValues(alpha: 0.24),
                          borderRadius: BorderRadius.circular(DesignSpacing.s4),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatCompactInr(double amount) {
    final abs = amount.abs();
    if (abs >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(1)}L';
    }
    if (abs >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)}k';
    }
    return '₹${amount.round()}';
  }

  void _openSetupHub({
    required AccessiblePropertyItem? activeProperty,
    required PropertySubType subType,
    required String fallbackName,
  }) {
    final propertyId =
        activeProperty?.propertyId ?? ref.read(activePropertyIdProvider) ?? 0;
    final userId = ref.read(authNotifierProvider).user.userId;
    final roomsState = ref.read(roomsNotifierProvider);
    final existingFloorNames = roomsState.lookups.floors
        .map((f) => f.floorName)
        .where((n) => n.trim().isNotEmpty)
        .toList();
    final existingCategories = roomsState.lookups.roomTypes
        .map(
          (rt) => PropertyRoomCategory(
            categoryId: '${rt.roomTypeId}',
            name: rt.roomTypeName,
            capacity: rt.capacity,
            baseRateInr: rt.defaultRent,
            isAc: rt.isAc,
          ),
        )
        .toList();

    final dashboardOverview = ref.read(dashboardNotifierProvider).overview;
    final hasExistingRooms =
        (dashboardOverview?.totalRooms ?? 0) > 0 ||
        (dashboardOverview?.totalBeds ?? 0) > 0 ||
        roomsState.rooms.isNotEmpty;

    showPropertySetupHubSheet(
      context: context,
      propertyName: (activeProperty?.propertyName.isNotEmpty ?? false)
          ? activeProperty!.propertyName
          : (fallbackName.isNotEmpty ? fallbackName : subType.displayLabel),
      propertyTypeLabel: subType.displayLabel,
      subType: subType,
      initialFloorCount: existingFloorNames.isNotEmpty
          ? existingFloorNames.length
          : 3,
      initialFloors: existingFloorNames,
      initialCategories: existingCategories,
      floorsLocked: hasExistingRooms,
      onOpenRooms: () => _navigateToRoute(
        propertyId > 0 ? '/properties/$propertyId/rooms' : '/properties',
      ),
      onOpenStaff: () => _navigateToRoute('/staff'),
      onFloorsSaved: (floors) async {
        if (propertyId <= 0) return;
        // App_SetFloor replaces Floors rows for this property; verify live room
        // state before allowing destructive floor replacement so existing rooms
        // can never be orphaned (`BUG-08`).
        final dashboardOverview = ref.read(dashboardNotifierProvider).overview;
        var liveRoomsState = ref.read(roomsNotifierProvider);
        final overviewHasRooms =
            (dashboardOverview?.totalRooms ?? 0) > 0 ||
            (dashboardOverview?.totalBeds ?? 0) > 0;

        if (!overviewHasRooms &&
            (!liveRoomsState.hasLoaded ||
                liveRoomsState.propertyId != propertyId)) {
          await ref
              .read(roomsNotifierProvider.notifier)
              .loadBoard(
                propertyId: propertyId,
                isRefresh: true,
                reloadLookups: false,
              );
          liveRoomsState = ref.read(roomsNotifierProvider);
        }

        if (!mounted) return;

        // Fail CLOSED if room inventory could not be verified.
        final c = context.designColors;
        if (!overviewHasRooms &&
            (!liveRoomsState.hasLoaded ||
                liveRoomsState.propertyId != propertyId ||
                liveRoomsState.errorMessage != null)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Could not verify existing rooms right now. Floors were not modified to protect room-floor links.',
              ),
              behavior: SnackBarBehavior.floating,
              backgroundColor: c.danger.accent,
            ),
          );
          return;
        }

        if (overviewHasRooms || liveRoomsState.rooms.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Floors are locked while rooms exist on this property to preserve room-floor links.',
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }
        final err = await ref
            .read(roomsNotifierProvider.notifier)
            .saveFloors(
              propertyId: propertyId,
              userId: userId,
              floorNames: floors,
            );
        if (!mounted) return;
        final snackColors = context.designColors;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              err ?? '${floors.length} floors saved for your property.',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: err != null
                ? snackColors.danger.accent
                : snackColors.success.accent,
          ),
        );
      },
      onCategoryAdded: (cat) async {
        if (propertyId <= 0) return false;
        final res = await ref
            .read(roomsNotifierProvider.notifier)
            .createRoomType(
              propertyId: propertyId,
              roomTypeName: cat.name,
              createdBy: userId,
            );
        if (!mounted) return res.error == null;
        final snackColors = context.designColors;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              res.error ?? 'Room category "${cat.name}" saved.',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: res.error != null
                ? snackColors.danger.accent
                : snackColors.success.accent,
          ),
        );
        return res.error == null;
      },
    );
  }

  Widget _buildSplitKpiAnd3DShowcase({
    required BuildContext context,
    required DashboardOverviewDto? overview,
    required AccessiblePropertyItem? activeProperty,
    required PropertySubType subType,
    required String fallbackName,
    required int liveFloorCount,
    required bool multiPropertyEnabled,
    required double horizontalPadding,
    bool isRevalidating = false,
  }) {
    final c = context.designColors;
    final t = context.designText;

    final revenue = overview?.monthlyRevenue ?? 0.0;
    final expenses = overview?.totalExpenses ?? 0.0;
    final occPct = (overview?.computedOccupancyPercent ?? 0.0).round();
    final occupied = overview?.occupiedBeds ?? 0;
    final totalBeds = overview?.totalBeds ?? 0;
    final isSoldOut = totalBeds > 0 && occupied >= totalBeds;
    // DS-08: never show hardcoded fake floor counts like 'Hostel · 4F' or 'PG · 7F'.
    final archetypeSubtitle = liveFloorCount > 0
        ? '${subType.displayLabel} · ${liveFloorCount}F'
        : subType.displayLabel;

    return Container(
      key: const Key('home_hero_showcase'),
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        DesignSpacing.s16,
        horizontalPadding,
        14,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(
          top: BorderSide(color: c.divider, width: 1),
          bottom: BorderSide(color: c.divider, width: 1),
        ),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // LEFT HALF: Pure Editorial Typographic KPIs (zero inner card boxes)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => _navigateToRoute('/finance'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  'Net Collection',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.caption.copyWith(
                                    color: c.textSecondary,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -0.1,
                                  ),
                                ),
                              ),
                              if (isRevalidating) ...[
                                const SizedBox(width: 6),
                                Container(
                                  key: const Key('dashboard_updating_pill'),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1.5,
                                  ),
                                  decoration: DesignRadii.decoration(
                                    color: c.surfaceSecondary,
                                    radius: DesignRadii.chip,
                                    borderColor: c.divider,
                                  ),
                                  child: Text(
                                    'Updating…',
                                    style: t.caption.copyWith(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: c.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: DesignSpacing.s4),
                          Text(
                            _formatCompactInr(revenue),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.moneyDisplay.copyWith(
                              color: c.textPrimary,
                              fontSize: 30,
                              letterSpacing: -0.9,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_formatCompactInr(revenue - expenses)} net cash',
                            style: t.moneyCaption.copyWith(
                              color: c.statusPaid.foreground,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: DesignSpacing.s12),
                    Divider(height: 1, thickness: 1, color: c.divider),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _navigateToRoute('/rooms'),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Occupied',
                                  style: t.caption.copyWith(
                                    fontSize: 10.5,
                                    color: c.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$occPct%',
                                  style: t.moneyTitle.copyWith(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: c.textPrimary,
                                  ),
                                ),
                                Text(
                                  '$occupied/$totalBeds beds',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.caption.copyWith(
                                    fontSize: 10.5,
                                    color: c.textSecondary,
                                  ).tabular,
                                ),
                              ],
                            ),
                          ),
                        ),
                        Container(width: 1, height: 38, color: c.divider),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _navigateToRoute('/finance'),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Expenses',
                                  style: t.caption.copyWith(
                                    fontSize: 10.5,
                                    color: c.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _formatCompactInr(expenses),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.moneyTitle.copyWith(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: c.textPrimary,
                                  ),
                                ),
                                Text(
                                  '${overview?.pendingTasks ?? 0} tasks',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.caption.copyWith(
                                    fontSize: 10.5,
                                    color: c.textSecondary,
                                  ).tabular,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: DesignSpacing.s8),

              // RIGHT HALF: Static Zero-Ticker Transparent Isometric Property Hero
              Expanded(
                child: PropertyIsometricHero(
                  subType: subType,
                  onTap: () => _openSetupHub(
                    activeProperty: activeProperty,
                    subType: subType,
                    fallbackName: fallbackName,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          Divider(height: 1, thickness: 1, color: c.divider),
          const SizedBox(height: DesignSpacing.s12),

          // Single clean inline footer bar inside the same seamless canvas
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        archetypeSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.caption.copyWith(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      ' · ${overview?.totalRooms ?? 0} rooms',
                      style: t.caption.copyWith(
                        fontSize: 12.5,
                        color: c.textSecondary,
                      ).tabular,
                    ),
                    if (isSoldOut) ...[
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: _handleRefresh,
                        child: Text(
                          '· Sold Out',
                          style: t.caption.copyWith(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: c.brandText,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Semantics(
                button: true,
                label: 'Floors and Setup',
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    _openSetupHub(
                      activeProperty: activeProperty,
                      subType: subType,
                      fallbackName: fallbackName,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: DesignSpacing.s8,
                    ),
                    decoration: BoxDecoration(
                      color: c.surfaceElevated,
                      borderRadius: DesignRadii.tileBorderRadius,
                      border: Border.all(color: c.divider),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          CupertinoIcons.layers_alt,
                          size: 14,
                          color: c.brandPrimary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Floors & Setup',
                          style: t.caption.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _navigateToRoute(String route) {
    final basePath = route.split('?').first;
    if (basePath == '/rooms' ||
        basePath == '/bookings' ||
        basePath == '/operations' ||
        basePath == '/finance' ||
        basePath == '/dashboard' ||
        basePath == '/account' ||
        basePath == '/notifications') {
      context.go(route);
    } else {
      context.push(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(dashboardNotifierProvider);
    final permissionsAsync = ref.watch(permissionsProvider);
    final activeProperty = ref.watch(activePropertyProvider);
    final activePropertyType = ref.watch(activePropertyTypeProvider);
    final activeSubType = ref.watch(activePropertySubTypeProvider);
    final authState = ref.watch(authNotifierProvider);
    // P0-1: NEVER watch `roomsNotifierProvider` on Home boot (would trigger 7
    // unnecessary room/lookup HTTP calls). Source floor count from the overview
    // payload or the tiny zero-HTTP floor-count cache; omit `· NF` if unknown.
    final overviewFloorCount = dashboardState.overview?.totalFloors ?? 0;
    final activePropIdForFloors = activeProperty?.propertyId;
    final cachedFloorCount = activePropIdForFloors != null
        ? ref.watch(
            propertyFloorCountCacheProvider.select(
              (cache) => cache[activePropIdForFloors] ?? 0,
            ),
          )
        : 0;
    final liveFloorCount =
        overviewFloorCount > 0 ? overviewFloorCount : cachedFloorCount;

    final c = context.designColors;
    final t = context.designText;
    final permissions = permissionsAsync.valueOrNull;
    final accessibleProperties =
        permissions?.accessibleProperties ?? const <AccessiblePropertyItem>[];
    final activeRole = resolveUserRole(
      authState.user,
      fallback: dashboardState.workspaceContext.role,
    );
    final isOperationalStaff =
        !(permissions?.isOwner ?? false) &&
        PermissionPolicy.isOperationalStaffRole(activeRole);
    final isDesktopSidebar =
        MediaQuery.of(context).size.width >=
        CustomFloatingBottomNav.kDesktopSidebarBreakpoint;

    final userRoleLabel = (permissions?.isOwner ?? false)
        ? 'Admin'
        : (authState.user.role.trim().isNotEmpty
              ? authState.user.role.trim()
              : 'Staff');

    final overviewResult = dashboardState.liveData.overview;
    final operationsResult = dashboardState.liveData.operations;
    final alertsResult = dashboardState.liveData.alerts;

    final bool overviewLoading =
        !isOperationalStaff &&
        !overviewResult.hasData &&
        (overviewResult.isLoading ||
            (dashboardState.isLoading && !overviewResult.hasError) ||
            (permissionsAsync.isLoading && !dashboardState.hasAnyLoadedData));
    final bool activityLoading =
        !operationsResult.hasData &&
        !alertsResult.hasData &&
        (operationsResult.isLoading || alertsResult.isLoading);
    final bool activityFailed =
        !operationsResult.hasData &&
        !alertsResult.hasData &&
        operationsResult.hasError &&
        alertsResult.hasError;
    final bool pulseLoading =
        !overviewResult.hasData &&
        !operationsResult.hasData &&
        (overviewResult.isLoading || operationsResult.isLoading);
    final bool showAllSkeletons =
        !isOperationalStaff &&
        !dashboardState.hasAnyLoadedData &&
        permissionsAsync.isLoading;

    final resolvedPropertyName =
        (activeProperty?.propertyName.isNotEmpty ?? false)
        ? activeProperty!.propertyName
        : (dashboardState.propertyName.isNotEmpty
              ? dashboardState.propertyName
              : 'DormIn Workspace');

    return ConnectivityGuard(
      child: Scaffold(
        backgroundColor: c.background,
        body: Column(
          children: [
            Container(
              color: c.surface,
              height: MediaQuery.of(context).padding.top,
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double hPad = constraints.maxWidth > 860
                      ? (constraints.maxWidth - 828) / 2
                      : DesignSpacing.s16;

                  return CustomScrollView(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    slivers: [
                      // Swiggy-style Tactical Gun-Reload Pull-to-Refresh Control
                      CupertinoSliverRefreshControl(
                        refreshTriggerPullDistance: 96,
                        refreshIndicatorExtent: 68,
                        builder: _buildGunReloadRefreshIndicator,
                        onRefresh: _handleRefresh,
                      ),

                      // 1. Seamless Top Header
                      // - Mobile (< 840px): left identity opens `/account`
                      // - Desktop (>= 840px): sidebar owns Account card, so top-left is static
                      // - Single notification bell -> `/notifications` (zero voice mic)
                      SliverToBoxAdapter(
                        child: DashboardTopHeader(
                          activeProperty: activeProperty,
                          activeSubType: activeSubType,
                          userRoleLabel: userRoleLabel,
                          accessibleProperties: accessibleProperties,
                          permissions: permissions,
                          alertCount: dashboardState.liveAlertCount,
                          multiPropertyEnabled: accessibleProperties.length > 1,
                          onAccountTap: isDesktopSidebar
                              ? null
                              : () => _navigateToRoute('/account'),
                          onPropertySelected: (prop) async {
                            await ref
                                .read(activePropertyIdProvider.notifier)
                                .selectProperty(prop.propertyId);
                          },
                          onAlertsTap: () =>
                              _navigateToRoute('/notifications'),
                          onManageProperties: () =>
                              _navigateToRoute('/properties'),
                        ),
                      ),

                  // 2. Operational Staff -> focused "My Today" home;
                  //    Owner / Admin / Manager -> approved KPI + 3D Hero band
                  if (isOperationalStaff)
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        hPad,
                        DesignSpacing.s16,
                        hPad,
                        28,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: StaffMyTodayView(
                          authState: authState,
                          permissionsAsync: permissionsAsync,
                          activeRole: activeRole,
                          propertyType: activePropertyType,
                          propertyName: resolvedPropertyName,
                          onNavigate: _navigateToRoute,
                        ),
                      ),
                    )
                  else ...[
                  // Render cold-start awareness (5s+) so slow servers never look frozen
                  if (dashboardState.isServerWakingUp &&
                      !dashboardState.hasAnyLoadedData)
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        hPad,
                        DesignSpacing.s12,
                        hPad,
                        0,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: AppCard(
                          key: const Key('dashboard_server_waking_banner'),
                          backgroundColor: c.warning.background,
                          borderColor: c.warning.border,
                          padding: const EdgeInsets.all(DesignSpacing.s16),
                          child: Row(
                            children: [
                              CupertinoActivityIndicator(
                                radius: 11,
                                color: c.warning.foreground,
                              ),
                              const SizedBox(width: DesignSpacing.s12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Server is waking up…',
                                      style: t.bodyStrong.copyWith(
                                        color: c.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Cloud server can take 30–60s on first load. Your data will appear automatically.',
                                      style: t.caption.copyWith(
                                        color: c.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: DesignSpacing.s8),
                              AppButton(
                                label: 'Retry',
                                size: AppButtonSize.compact,
                                variant: AppButtonVariant.secondary,
                                onPressed: _handleRefresh,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // 2. Hero KPI + Static Isometric Property Showcase (renders immediately when overview arrives)
                  if (!showAllSkeletons)
                    SliverToBoxAdapter(
                      child: overviewLoading
                          ? Padding(
                              padding: EdgeInsets.fromLTRB(
                                hPad,
                                DesignSpacing.s16,
                                hPad,
                                0,
                              ),
                              child: const SkeletonLoader(
                                height: 220,
                                radius: DesignRadii.sheet,
                              ),
                            )
                          : (overviewResult.hasError && !overviewResult.hasData)
                          ? Padding(
                              padding: EdgeInsets.fromLTRB(
                                hPad,
                                DesignSpacing.s16,
                                hPad,
                                0,
                              ),
                              child: ErrorState(
                                title: 'Overview Unavailable',
                                message:
                                    overviewResult.errorMessage ??
                                    'Could not load property KPIs right now.',
                                retryLabel: 'Retry KPIs',
                                onRetry: () => ref
                                    .read(dashboardNotifierProvider.notifier)
                                    .retrySection(DashboardSectionKey.overview),
                              ),
                            )
                          : _buildSplitKpiAnd3DShowcase(
                              context: context,
                              overview: dashboardState.overview,
                              activeProperty: activeProperty,
                              subType: activeSubType,
                              fallbackName: dashboardState.propertyName,
                              liveFloorCount: liveFloorCount,
                              multiPropertyEnabled:
                                  accessibleProperties.length > 1,
                              horizontalPadding: hPad,
                              isRevalidating: dashboardState.isRevalidating,
                            )
                                .animate()
                                .fadeIn(
                                  duration: 300.ms,
                                  curve: Curves.easeOut,
                                ),
                    ),

                  // Main Grouped Canvas Body (progressive per-section rendering)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      hPad,
                      DesignSpacing.s16,
                      hPad,
                      28,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        if (showAllSkeletons)
                          const DashboardSkeletonLoader()
                        else ...[
                          if (accessibleProperties.isEmpty &&
                              !permissionsAsync.isLoading &&
                              !permissionsAsync.hasError) ...[
                            AppCard(
                              padding: const EdgeInsets.all(DesignSpacing.s16),
                              child: Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: DesignRadii.decoration(
                                      color: c.brandContainer,
                                      radius: DesignRadii.chip,
                                    ),
                                    child: Icon(
                                      CupertinoIcons.building_2_fill,
                                      color: c.brandPrimary,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: DesignSpacing.s12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Set up your first property',
                                          style: t.bodyStrong.copyWith(
                                            color: c.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Add a Hostel, PG, Hotel or Stay to unlock live occupancy & rent tracking.',
                                          style: t.caption.copyWith(
                                            color: c.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: DesignSpacing.s8),
                                  AppButton(
                                    label: '+ Add',
                                    size: AppButtonSize.compact,
                                    onPressed: () =>
                                        _navigateToRoute('/properties'),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: DesignSpacing.s16),
                          ],

                          // 3. Clean 4-Card Quick Actions Grid (never blocked by slow analytics/KPI calls)
                          PriorityQuickActionsGrid(
                                onNavigate: _navigateToRoute,
                              )
                              .animate()
                              .fadeIn(
                                duration: 340.ms,
                                delay: 60.ms,
                                curve: Curves.easeOut,
                              )
                              .slideY(begin: 0.04, end: 0, duration: 340.ms),

                      const SizedBox(height: 20),

                      // 5. Today's Activity Feed (progressive per-section loading & error retry)
                      if (activityLoading)
                        const SkeletonLoader.card(lines: 3)
                      else if (activityFailed)
                        ErrorState(
                          title: "Today's Activity Unavailable",
                          message:
                              operationsResult.errorMessage ??
                              alertsResult.errorMessage ??
                              'Could not load operational activity.',
                          retryLabel: 'Retry Activity',
                          onRetry: () {
                            final notifier = ref.read(
                              dashboardNotifierProvider.notifier,
                            );
                            notifier.retrySection(
                              DashboardSectionKey.operations,
                            );
                            notifier.retrySection(DashboardSectionKey.alerts);
                          },
                        )
                      else
                        TodaysActivityFeed(
                              operations: dashboardState.operations,
                              alerts: dashboardState.alerts,
                              onNavigate: _navigateToRoute,
                            )
                            .animate()
                            .fadeIn(
                              duration: 340.ms,
                              delay: 110.ms,
                              curve: Curves.easeOut,
                            )
                            .slideY(begin: 0.04, end: 0, duration: 340.ms),

                      const SizedBox(height: 20),

                      // 6. Bookings & Occupancy Pulse (progressive)
                      if (pulseLoading)
                        const SkeletonLoader.card(lines: 2)
                      else
                        BookingsOccupancyPulse(
                              overview: dashboardState.overview,
                              operations: dashboardState.operations,
                              onSeeAllTap: () => _navigateToRoute('/bookings'),
                            )
                            .animate()
                            .fadeIn(
                              duration: 340.ms,
                              delay: 150.ms,
                              curve: Curves.easeOut,
                            )
                            .slideY(begin: 0.04, end: 0, duration: 340.ms),

                      const SizedBox(height: 20),

                      // 7. Interactive Secondary Analytics (independent per-card skeletons & retry)
                      SecondaryAnalyticsSection(
                            revenueTrendsResult:
                                dashboardState.liveData.revenueTrends,
                            occupancyResult:
                                dashboardState.liveData.occupancyAnalytics,
                            guestResult: dashboardState.liveData.guestAnalytics,
                            onUpgradeTap: () => _navigateToRoute('/account'),
                            onRetryRevenue: () => ref
                                .read(dashboardNotifierProvider.notifier)
                                .retrySection(
                                  DashboardSectionKey.revenueTrends,
                                ),
                            onRetryOccupancy: () => ref
                                .read(dashboardNotifierProvider.notifier)
                                .retrySection(
                                  DashboardSectionKey.occupancyAnalytics,
                                ),
                            onRetryGuest: () => ref
                                .read(dashboardNotifierProvider.notifier)
                                .retrySection(
                                  DashboardSectionKey.guestAnalytics,
                                ),
                          )
                          .animate()
                          .fadeIn(
                            duration: 360.ms,
                            delay: 190.ms,
                            curve: Curves.easeOut,
                          )
                          .slideY(begin: 0.04, end: 0, duration: 360.ms),
                    ],
                  ]),
                ),
              ),
                  ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RevolverCylinderPainter extends CustomPainter {
  final int loadedChambers;
  final double rotationRadians;
  final Color bodyColor;
  final Color rimColor;
  final Color loadedColor;
  final Color emptyColor;
  final Color primerColor;
  final Color hubColor;

  const _RevolverCylinderPainter({
    required this.loadedChambers,
    required this.rotationRadians,
    required this.bodyColor,
    required this.rimColor,
    required this.loadedColor,
    required this.emptyColor,
    required this.primerColor,
    required this.hubColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width * 0.46;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotationRadians);

    final bodyPaint = Paint()..color = bodyColor;
    final rimPaint = Paint()
      ..color = rimColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(Offset.zero, outerRadius, bodyPaint);
    canvas.drawCircle(Offset.zero, outerRadius, rimPaint);

    final chamberOrbit = outerRadius * 0.56;
    final chamberRadius = outerRadius * 0.21;
    for (int i = 0; i < 6; i++) {
      final angle = (i * math.pi * 2) / 6 - math.pi / 2;
      final offset = Offset(
        math.cos(angle) * chamberOrbit,
        math.sin(angle) * chamberOrbit,
      );
      final isLoaded = i < loadedChambers;
      final chamberPaint = Paint()
        ..color = isLoaded ? loadedColor : emptyColor;
      canvas.drawCircle(offset, chamberRadius, chamberPaint);
      if (isLoaded) {
        final primerPaint = Paint()..color = primerColor;
        canvas.drawCircle(offset, chamberRadius * 0.36, primerPaint);
      }
    }

    canvas.drawCircle(
      Offset.zero,
      outerRadius * 0.16,
      Paint()..color = hubColor,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RevolverCylinderPainter oldDelegate) {
    return oldDelegate.loadedChambers != loadedChambers ||
        (oldDelegate.rotationRadians - rotationRadians).abs() > 0.01 ||
        oldDelegate.loadedColor != loadedColor ||
        oldDelegate.bodyColor != bodyColor;
  }
}

