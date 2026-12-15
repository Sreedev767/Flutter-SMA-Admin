import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';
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
    if (pulledExtent < 8 && refreshState == RefreshIndicatorMode.inactive) {
      return const SizedBox.shrink();
    }
    return _GunReloadRefreshIndicator(
      refreshState: refreshState,
      pulledExtent: pulledExtent,
      refreshTriggerPullDistance: refreshTriggerPullDistance,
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

  Future<void> _openSetupHub({
    required AccessiblePropertyItem? activeProperty,
    required PropertySubType subType,
    required String fallbackName,
  }) async {
    final propertyId =
        activeProperty?.propertyId ?? ref.read(activePropertyIdProvider) ?? 0;
    final userId = ref.read(authNotifierProvider).user.userId;
    final initialRoomsState = ref.read(roomsNotifierProvider);
    final freshLookups =
        (propertyId > 0 &&
            (initialRoomsState.propertyId != propertyId ||
                !initialRoomsState.hasLoaded ||
                initialRoomsState.lookups.floors.isEmpty))
        ? await ref
              .read(roomsNotifierProvider.notifier)
              .ensureLookupsLoaded(propertyId: propertyId)
        : initialRoomsState.lookups;
    if (!mounted) return;
    final roomsState = ref.read(roomsNotifierProvider);
    final existingFloorNames = freshLookups.floors
        .map((f) => f.floorName)
        .where((n) => n.trim().isNotEmpty)
        .toList();
    final existingCategories = freshLookups.roomTypes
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
    // P1-4: Granular `.select(...)` watches at page root so per-section data
    // updates (e.g. revenueTrends, alerts, operations) NEVER rebuild the entire
    // DashboardPage — only the specific section ConsumerWidget rebuilds.
    final isOwner = ref.watch(
      permissionsProvider.select((a) => a.valueOrNull?.isOwner ?? false),
    );
    final permissionsLoading = ref.watch(
      permissionsProvider.select((a) => a.isLoading),
    );
    final authUser = ref.watch(authNotifierProvider.select((s) => s.user));
    final fallbackRole = ref.watch(
      dashboardNotifierProvider.select((s) => s.workspaceContext.role),
    );
    final hasAnyLoadedData = ref.watch(
      dashboardNotifierProvider.select((s) => s.hasAnyLoadedData),
    );

    final c = context.designColors;
    final activeRole = resolveUserRole(authUser, fallback: fallbackRole);
    final isOperationalStaff =
        !isOwner && PermissionPolicy.isOperationalStaffRole(activeRole);
    final isDesktopSidebar =
        MediaQuery.sizeOf(context).width >=
        CustomFloatingBottomNav.kDesktopSidebarBreakpoint;
    final bool showAllSkeletons =
        !isOperationalStaff && !hasAnyLoadedData && permissionsLoading;

    return ConnectivityGuard(
      child: Scaffold(
        backgroundColor: c.background,
        body: Column(
          children: [
            Container(
              color: c.surface,
              height: MediaQuery.paddingOf(context).top,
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

                      // 1. Seamless Top Header (scoped `.select(...)`)
                      SliverToBoxAdapter(
                        child: _DashboardHeaderSection(
                          isDesktopSidebar: isDesktopSidebar,
                          onNavigate: _navigateToRoute,
                        ),
                      ),

                      // 2. Operational Staff -> focused "My Today" home;
                      //    Owner / Admin / Manager -> approved KPI + Isometric Hero
                      if (isOperationalStaff)
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            hPad,
                            DesignSpacing.s16,
                            hPad,
                            28,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: _DashboardStaffTodaySection(
                              activeRole: activeRole,
                              onNavigate: _navigateToRoute,
                            ),
                          ),
                        )
                      else ...[
                        // Render cold-start awareness (5s+) scoped to waking state
                        SliverToBoxAdapter(
                          child: _DashboardServerWakingSection(
                            horizontalPadding: hPad,
                            onRetry: _handleRefresh,
                          ),
                        ),

                        // 2. Hero KPI + Static Isometric Property Showcase
                        if (!showAllSkeletons)
                          SliverToBoxAdapter(
                            child: _DashboardHeroSection(
                              horizontalPadding: hPad,
                              buildShowcase: _buildSplitKpiAnd3DShowcase,
                            ),
                          ),

                        // Main Grouped Canvas Body (section-scoped ConsumerWidgets)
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
                                _DashboardEmptyPropertySection(
                                  onAddProperty: () =>
                                      _navigateToRoute('/properties'),
                                ),

                                // 3. Clean 4-Card Quick Actions Grid
                                PriorityQuickActionsGrid(
                                      onNavigate: _navigateToRoute,
                                    )
                                    .animate()
                                    .fadeIn(
                                      duration: 340.ms,
                                      delay: 60.ms,
                                      curve: Curves.easeOut,
                                    )
                                    .slideY(
                                      begin: 0.04,
                                      end: 0,
                                      duration: 340.ms,
                                    ),

                                const SizedBox(height: 20),

                                // 5. Today's Activity Feed (scoped to operations + alerts)
                                _DashboardActivitySection(
                                  onNavigate: _navigateToRoute,
                                ),

                                const SizedBox(height: 20),

                                // 6. Bookings & Occupancy Pulse (scoped to overview + operations)
                                _DashboardPulseSection(
                                  onSeeAllTap: () =>
                                      _navigateToRoute('/bookings'),
                                ),

                                const SizedBox(height: 20),

                                // 7. Secondary Analytics (scoped to analytics results only)
                                _DashboardAnalyticsSection(
                                  onUpgradeTap: () =>
                                      _navigateToRoute('/account'),
                                ),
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

class _DashboardHeaderSection extends ConsumerWidget {
  final bool isDesktopSidebar;
  final ValueChanged<String> onNavigate;

  const _DashboardHeaderSection({
    required this.isDesktopSidebar,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeProperty = ref.watch(activePropertyProvider);
    final activeSubType = ref.watch(activePropertySubTypeProvider);
    final permissions = ref.watch(
      permissionsProvider.select((a) => a.valueOrNull),
    );
    final alertCount = ref.watch(
      dashboardNotifierProvider.select((s) => s.liveAlertCount),
    );
    final authRole = ref.watch(
      authNotifierProvider.select((s) => s.user.role),
    );
    final accessibleProperties =
        permissions?.accessibleProperties ?? const <AccessiblePropertyItem>[];
    final userRoleLabel = (permissions?.isOwner ?? false)
        ? 'Admin'
        : (authRole.trim().isNotEmpty ? authRole.trim() : 'Staff');

    return DashboardTopHeader(
      activeProperty: activeProperty,
      activeSubType: activeSubType,
      userRoleLabel: userRoleLabel,
      accessibleProperties: accessibleProperties,
      permissions: permissions,
      alertCount: alertCount,
      multiPropertyEnabled: accessibleProperties.length > 1,
      onAccountTap: isDesktopSidebar ? null : () => onNavigate('/account'),
      onPropertySelected: (prop) async {
        await ref
            .read(activePropertyIdProvider.notifier)
            .selectProperty(prop.propertyId);
      },
      onAlertsTap: () => onNavigate('/notifications'),
      onManageProperties: () => onNavigate('/properties'),
    );
  }
}

class _DashboardStaffTodaySection extends ConsumerWidget {
  final RoleType activeRole;
  final ValueChanged<String> onNavigate;

  const _DashboardStaffTodaySection({
    required this.activeRole,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final permissionsAsync = ref.watch(permissionsProvider);
    final activeProperty = ref.watch(activePropertyProvider);
    final activePropertyType = ref.watch(activePropertyTypeProvider);
    final fallbackPropName = ref.watch(
      dashboardNotifierProvider.select((s) => s.propertyName),
    );
    final resolvedPropertyName =
        (activeProperty?.propertyName.isNotEmpty ?? false)
        ? activeProperty!.propertyName
        : (fallbackPropName.isNotEmpty ? fallbackPropName : 'DormIn Workspace');

    return StaffMyTodayView(
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
      propertyType: activePropertyType,
      propertyName: resolvedPropertyName,
      onNavigate: onNavigate,
    );
  }
}

class _DashboardServerWakingSection extends ConsumerWidget {
  final double horizontalPadding;
  final VoidCallback onRetry;

  const _DashboardServerWakingSection({
    required this.horizontalPadding,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showBanner = ref.watch(
      dashboardNotifierProvider.select(
        (s) => s.isServerWakingUp && !s.hasAnyLoadedData,
      ),
    );
    if (!showBanner) return const SizedBox.shrink();

    final c = context.designColors;
    final t = context.designText;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        DesignSpacing.s12,
        horizontalPadding,
        0,
      ),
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
                    style: t.bodyStrong.copyWith(color: c.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Cloud server can take 30–60s on first load. Your data will appear automatically.',
                    style: t.caption.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: DesignSpacing.s8),
            AppButton(
              label: 'Retry',
              size: AppButtonSize.compact,
              variant: AppButtonVariant.secondary,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

typedef _HeroShowcaseBuilder =
    Widget Function({
      required BuildContext context,
      required DashboardOverviewDto? overview,
      required AccessiblePropertyItem? activeProperty,
      required PropertySubType subType,
      required String fallbackName,
      required int liveFloorCount,
      required bool multiPropertyEnabled,
      required double horizontalPadding,
      bool isRevalidating,
    });

class _DashboardHeroSection extends ConsumerWidget {
  final double horizontalPadding;
  final _HeroShowcaseBuilder buildShowcase;

  const _DashboardHeroSection({
    required this.horizontalPadding,
    required this.buildShowcase,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overviewResult = ref.watch(
      dashboardNotifierProvider.select((s) => s.liveData.overview),
    );
    final isLoading = ref.watch(
      dashboardNotifierProvider.select((s) => s.isLoading),
    );
    final isRevalidating = ref.watch(
      dashboardNotifierProvider.select((s) => s.isRevalidating),
    );
    final fallbackName = ref.watch(
      dashboardNotifierProvider.select((s) => s.propertyName),
    );
    final hasAnyLoadedData = ref.watch(
      dashboardNotifierProvider.select((s) => s.hasAnyLoadedData),
    );
    final activeProperty = ref.watch(activePropertyProvider);
    final activeSubType = ref.watch(activePropertySubTypeProvider);
    final permsLoading = ref.watch(
      permissionsProvider.select((a) => a.isLoading),
    );
    final multiPropertyEnabled = ref.watch(
      permissionsProvider.select(
        (a) => (a.valueOrNull?.accessibleProperties.length ?? 0) > 1,
      ),
    );

    final overviewFloorCount = overviewResult.data?.totalFloors ?? 0;
    final activePropId = activeProperty?.propertyId;
    final cachedFloorCount = activePropId != null
        ? ref.watch(
            propertyFloorCountCacheProvider.select(
              (cache) => cache[activePropId] ?? 0,
            ),
          )
        : 0;
    final liveFloorCount =
        overviewFloorCount > 0 ? overviewFloorCount : cachedFloorCount;

    final bool overviewLoading =
        !overviewResult.hasData &&
        (overviewResult.isLoading ||
            (isLoading && !overviewResult.hasError) ||
            (permsLoading && !hasAnyLoadedData));

    if (overviewLoading) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          DesignSpacing.s16,
          horizontalPadding,
          0,
        ),
        child: const SkeletonLoader(height: 220, radius: DesignRadii.sheet),
      );
    }

    if (overviewResult.hasError && !overviewResult.hasData) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          DesignSpacing.s16,
          horizontalPadding,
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
      );
    }

    return buildShowcase(
      context: context,
      overview: overviewResult.data,
      activeProperty: activeProperty,
      subType: activeSubType,
      fallbackName: fallbackName,
      liveFloorCount: liveFloorCount,
      multiPropertyEnabled: multiPropertyEnabled,
      horizontalPadding: horizontalPadding,
      isRevalidating: isRevalidating,
    ).animate().fadeIn(duration: 300.ms, curve: Curves.easeOut);
  }
}

class _DashboardEmptyPropertySection extends ConsumerWidget {
  final VoidCallback onAddProperty;

  const _DashboardEmptyPropertySection({required this.onAddProperty});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showEmpty = ref.watch(
      permissionsProvider.select(
        (a) =>
            !a.isLoading &&
            !a.hasError &&
            (a.valueOrNull?.accessibleProperties.isEmpty ?? true),
      ),
    );
    if (!showEmpty) return const SizedBox.shrink();

    final c = context.designColors;
    final t = context.designText;
    return Padding(
      padding: const EdgeInsets.only(bottom: DesignSpacing.s16),
      child: AppCard(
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Set up your first property',
                    style: t.bodyStrong.copyWith(color: c.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Add a Hostel, PG, Hotel or Stay to unlock live occupancy & rent tracking.',
                    style: t.caption.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: DesignSpacing.s8),
            AppButton(
              label: '+ Add',
              size: AppButtonSize.compact,
              onPressed: onAddProperty,
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardActivitySection extends ConsumerWidget {
  final ValueChanged<String> onNavigate;

  const _DashboardActivitySection({required this.onNavigate});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final operationsResult = ref.watch(
      dashboardNotifierProvider.select((s) => s.liveData.operations),
    );
    final alertsResult = ref.watch(
      dashboardNotifierProvider.select((s) => s.liveData.alerts),
    );

    final activityLoading =
        !operationsResult.hasData &&
        !alertsResult.hasData &&
        (operationsResult.isLoading || alertsResult.isLoading);
    final activityFailed =
        !operationsResult.hasData &&
        !alertsResult.hasData &&
        operationsResult.hasError &&
        alertsResult.hasError;

    if (activityLoading) {
      return const SkeletonLoader.card(lines: 3);
    }
    if (activityFailed) {
      return ErrorState(
        title: "Today's Activity Unavailable",
        message:
            operationsResult.errorMessage ??
            alertsResult.errorMessage ??
            'Could not load operational activity.',
        retryLabel: 'Retry Activity',
        onRetry: () {
          final notifier = ref.read(dashboardNotifierProvider.notifier);
          notifier.retrySection(DashboardSectionKey.operations);
          notifier.retrySection(DashboardSectionKey.alerts);
        },
      );
    }
    return TodaysActivityFeed(
          operations: operationsResult.data,
          alerts: alertsResult.data ?? const [],
          onNavigate: onNavigate,
        )
        .animate()
        .fadeIn(duration: 340.ms, delay: 110.ms, curve: Curves.easeOut)
        .slideY(begin: 0.04, end: 0, duration: 340.ms);
  }
}

class _DashboardPulseSection extends ConsumerWidget {
  final VoidCallback onSeeAllTap;

  const _DashboardPulseSection({required this.onSeeAllTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overviewResult = ref.watch(
      dashboardNotifierProvider.select((s) => s.liveData.overview),
    );
    final operationsResult = ref.watch(
      dashboardNotifierProvider.select((s) => s.liveData.operations),
    );

    final pulseLoading =
        !overviewResult.hasData &&
        !operationsResult.hasData &&
        (overviewResult.isLoading || operationsResult.isLoading);

    if (pulseLoading) {
      return const SkeletonLoader.card(lines: 2);
    }
    return BookingsOccupancyPulse(
          overview: overviewResult.data,
          operations: operationsResult.data,
          onSeeAllTap: onSeeAllTap,
        )
        .animate()
        .fadeIn(duration: 340.ms, delay: 150.ms, curve: Curves.easeOut)
        .slideY(begin: 0.04, end: 0, duration: 340.ms);
  }
}

class _DashboardAnalyticsSection extends ConsumerWidget {
  final VoidCallback onUpgradeTap;

  const _DashboardAnalyticsSection({required this.onUpgradeTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final revenueTrendsResult = ref.watch(
      dashboardNotifierProvider.select((s) => s.liveData.revenueTrends),
    );
    final occupancyResult = ref.watch(
      dashboardNotifierProvider.select((s) => s.liveData.occupancyAnalytics),
    );
    final guestResult = ref.watch(
      dashboardNotifierProvider.select((s) => s.liveData.guestAnalytics),
    );

    return SecondaryAnalyticsSection(
          revenueTrendsResult: revenueTrendsResult,
          occupancyResult: occupancyResult,
          guestResult: guestResult,
          onUpgradeTap: onUpgradeTap,
          onRetryRevenue: () => ref
              .read(dashboardNotifierProvider.notifier)
              .retrySection(DashboardSectionKey.revenueTrends),
          onRetryOccupancy: () => ref
              .read(dashboardNotifierProvider.notifier)
              .retrySection(DashboardSectionKey.occupancyAnalytics),
          onRetryGuest: () => ref
              .read(dashboardNotifierProvider.notifier)
              .retrySection(DashboardSectionKey.guestAnalytics),
        )
        .animate()
        .fadeIn(duration: 360.ms, delay: 190.ms, curve: Curves.easeOut)
        .slideY(begin: 0.04, end: 0, duration: 360.ms);
  }
}

/// Pull-to-refresh revolver pill backed by a real [AnimationController] that
/// ticks ONLY while [refreshState] is [RefreshIndicatorMode.refresh] (`P2`),
/// isolated inside a [RepaintBoundary] with cached [Paint]s (zero idle tickers
/// and zero `DateTime.now()` calls inside `build`).
class _GunReloadRefreshIndicator extends StatefulWidget {
  final RefreshIndicatorMode refreshState;
  final double pulledExtent;
  final double refreshTriggerPullDistance;

  const _GunReloadRefreshIndicator({
    required this.refreshState,
    required this.pulledExtent,
    required this.refreshTriggerPullDistance,
  });

  @override
  State<_GunReloadRefreshIndicator> createState() =>
      _GunReloadRefreshIndicatorState();
}

class _GunReloadRefreshIndicatorState extends State<_GunReloadRefreshIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 880),
    );
    _syncSpinState();
  }

  @override
  void didUpdateWidget(covariant _GunReloadRefreshIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshState != widget.refreshState) {
      _syncSpinState();
    }
  }

  void _syncSpinState() {
    final shouldSpin = widget.refreshState == RefreshIndicatorMode.refresh;
    if (shouldSpin && !_spinController.isAnimating) {
      _spinController.repeat();
    } else if (!shouldSpin && _spinController.isAnimating) {
      _spinController.stop();
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress =
        (widget.pulledExtent / widget.refreshTriggerPullDistance).clamp(
          0.0,
          1.4,
        );
    final loadedChambers = switch (widget.refreshState) {
      RefreshIndicatorMode.refresh => 6,
      RefreshIndicatorMode.done => 6,
      _ => (progress.clamp(0.0, 1.0) * 6).round().clamp(0, 6),
    };
    final statusLabel = switch (widget.refreshState) {
      RefreshIndicatorMode.drag => 'Swipe to Reload · $loadedChambers/6',
      RefreshIndicatorMode.armed => 'Release to Lock Chamber',
      RefreshIndicatorMode.refresh => 'Chambering Live Data...',
      RefreshIndicatorMode.done => 'Chamber Locked · Updated',
      RefreshIndicatorMode.inactive => '',
    };

    final c = context.designColors;
    final t = context.designText;
    final pillBg = c.isDark ? c.surfaceElevated : c.surfaceInverse;
    final pillFg = c.isDark ? c.textPrimary : c.textInverse;
    final bodyColor = Color.lerp(pillBg, pillFg, 0.08)!;
    final rimColor = pillFg.withValues(alpha: 0.24);
    final emptyColor = c.background.withValues(alpha: 0.55);
    final hubColor = pillFg.withValues(alpha: 0.70);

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
              RepaintBoundary(
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: AnimatedBuilder(
                    animation: _spinController,
                    builder: (_, _) {
                      final rotationAngle =
                          widget.refreshState == RefreshIndicatorMode.refresh
                          ? _spinController.value * math.pi * 2
                          : progress * math.pi * 1.35;
                      return CustomPaint(
                        painter: _RevolverCylinderPainter(
                          loadedChambers: loadedChambers,
                          rotationRadians: rotationAngle,
                          bodyColor: bodyColor,
                          rimColor: rimColor,
                          loadedColor: c.brandPrimary,
                          emptyColor: emptyColor,
                          primerColor: c.statusDue.accent,
                          hubColor: hubColor,
                        ),
                      );
                    },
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
                              ? (widget.refreshState ==
                                        RefreshIndicatorMode.done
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

  final Paint _bodyPaint;
  final Paint _rimPaint;
  final Paint _loadedPaint;
  final Paint _emptyPaint;
  final Paint _primerPaint;
  final Paint _hubPaint;

  _RevolverCylinderPainter({
    required this.loadedChambers,
    required this.rotationRadians,
    required this.bodyColor,
    required this.rimColor,
    required this.loadedColor,
    required this.emptyColor,
    required this.primerColor,
    required this.hubColor,
  }) : _bodyPaint = Paint()..color = bodyColor,
       _rimPaint = Paint()
         ..color = rimColor
         ..style = PaintingStyle.stroke
         ..strokeWidth = 1.4,
       _loadedPaint = Paint()..color = loadedColor,
       _emptyPaint = Paint()..color = emptyColor,
       _primerPaint = Paint()..color = primerColor,
       _hubPaint = Paint()..color = hubColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width * 0.46;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotationRadians);

    canvas.drawCircle(Offset.zero, outerRadius, _bodyPaint);
    canvas.drawCircle(Offset.zero, outerRadius, _rimPaint);

    final chamberOrbit = outerRadius * 0.56;
    final chamberRadius = outerRadius * 0.21;
    for (int i = 0; i < 6; i++) {
      final angle = (i * math.pi * 2) / 6 - math.pi / 2;
      final offset = Offset(
        math.cos(angle) * chamberOrbit,
        math.sin(angle) * chamberOrbit,
      );
      final isLoaded = i < loadedChambers;
      canvas.drawCircle(
        offset,
        chamberRadius,
        isLoaded ? _loadedPaint : _emptyPaint,
      );
      if (isLoaded) {
        canvas.drawCircle(offset, chamberRadius * 0.36, _primerPaint);
      }
    }

    canvas.drawCircle(Offset.zero, outerRadius * 0.16, _hubPaint);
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

