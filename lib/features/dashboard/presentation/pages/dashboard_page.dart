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
import '../../../../core/design_system/design_system.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../../rooms/application/rooms_notifier.dart';
import '../../application/dashboard_notifier.dart';
import '../../domain/entities/plan_entitlement_model.dart';
import '../../infrastructure/dtos/dashboard_dtos.dart';
import '../widgets/navigation/floating_bottom_nav.dart';
import '../widgets/priority/bookings_occupancy_pulse.dart';
import '../widgets/priority/dashboard_skeleton_loader.dart';
import '../widgets/priority/dashboard_top_header.dart';
import '../widgets/priority/isometric_3d_building.dart';
import '../widgets/priority/priority_quick_actions_grid.dart';
import '../widgets/priority/property_setup_sheet.dart';
import '../widgets/priority/secondary_analytics_section.dart';
import '../widgets/priority/todays_activity_feed.dart';
import '../widgets/staff_my_today_view.dart';

/// Interactive Apple HIG Priority Dashboard.
/// Ordered strictly by Owner/Staff daily workflow:
/// 1. Minimal iOS Top Header (Active Property Switcher + Single Notifications Bell -> `/notifications`)
/// 2. Pull-to-Refresh with Tactical 6-Chamber Revolver Cylinder Reload Animation
/// 3. Owner/Manager: Split KPI + 3D Property Hero, Quick Actions, Activity Feed & Analytics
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

    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Opacity(
        opacity: (progress * 1.4).clamp(0.0, 1.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.16),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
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
                    style: const TextStyle(
                      color: Colors.white,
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
                                    ? AppColors.appleGreen
                                    : AppColors.brandRose)
                              : Colors.white24,
                          borderRadius: BorderRadius.circular(4),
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
        if (!overviewHasRooms &&
            (!liveRoomsState.hasLoaded ||
                liveRoomsState.propertyId != propertyId ||
                liveRoomsState.errorMessage != null)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Could not verify existing rooms right now. Floors were not modified to protect room-floor links.',
              ),
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppColors.appleRed,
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              err ?? '${floors.length} floors saved for your property.',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor:
                err != null ? AppColors.appleRed : AppColors.appleGreen,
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              res.error ?? 'Room category "${cat.name}" saved.',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor:
                res.error != null ? AppColors.appleRed : AppColors.appleGreen,
          ),
        );
        return res.error == null;
      },
    );
  }

  Widget _buildSplitKpiAnd3DShowcase({
    required DashboardOverviewDto? overview,
    required AccessiblePropertyItem? activeProperty,
    required PropertySubType subType,
    required String fallbackName,
    required bool isDark,
    required bool multiPropertyEnabled,
    required double horizontalPadding,
  }) {
    final surface = isDark ? AppColors.darkSurface : Colors.white;
    final dividerColor = isDark
        ? AppColors.darkSeparator
        : const Color(0xFFF1F5F9);
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final revenue = overview?.monthlyRevenue ?? 0.0;
    final expenses = overview?.totalExpenses ?? 0.0;
    final occPct = (overview?.computedOccupancyPercent ?? 0.0).round();
    final occupied = overview?.occupiedBeds ?? 0;
    final totalBeds = overview?.totalBeds ?? 0;
    final isSoldOut = totalBeds > 0 && occupied >= totalBeds;
    final archetypeSubtitle = switch (subType) {
      PropertySubType.hostel => '${subType.displayLabel} · 4F',
      PropertySubType.hotel => '${subType.displayLabel} · Tower',
      PropertySubType.pg => '${subType.displayLabel} · 7F',
      PropertySubType.stay => '${subType.displayLabel} · Glamp',
    };

    return Container(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        16,
        horizontalPadding,
        14,
      ),
      decoration: BoxDecoration(
        color: surface,
        border: Border(
          top: BorderSide(color: dividerColor, width: 1),
          bottom: BorderSide(color: dividerColor, width: 1),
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
                          Text(
                            'Net Collection',
                            style: TextStyle(
                              color: secondaryText,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatCompactInr(revenue),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: primaryText,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.9,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_formatCompactInr(revenue - expenses)} net cash',
                            style: const TextStyle(
                              color: Color(0xFF059669),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Divider(height: 1, thickness: 1, color: dividerColor),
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
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w500,
                                    color: secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$occPct%',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: primaryText,
                                  ),
                                ),
                                Text(
                                  '$occupied/$totalBeds beds',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Container(width: 1, height: 38, color: dividerColor),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _navigateToRoute('/finance'),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Expenses',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w500,
                                    color: secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _formatCompactInr(expenses),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: primaryText,
                                  ),
                                ),
                                Text(
                                  '${overview?.pendingTasks ?? 0} tasks',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: secondaryText,
                                  ),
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

              const SizedBox(width: 8),

              // RIGHT HALF: Seamless Blended Live 360° Rotating 3D Building Model
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InteractiveIsometric3DBuilding(
                      subType: subType,
                      height: 184,
                      onTap: () => _openSetupHub(
                        activeProperty: activeProperty,
                        subType: subType,
                        fallbackName: fallbackName,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '360° live · Drag to orbit',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          Divider(height: 1, thickness: 1, color: dividerColor),
          const SizedBox(height: 12),

          // Single clean inline footer bar inside the same seamless white canvas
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
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: primaryText,
                        ),
                      ),
                    ),
                    Text(
                      ' · ${overview?.totalRooms ?? 0} rooms',
                      style: TextStyle(fontSize: 12.5, color: secondaryText),
                    ),
                    if (isSoldOut) ...[
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: _handleRefresh,
                        child: const Text(
                          '· Sold Out',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandRose,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              GestureDetector(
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
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkElevatedSurface
                        : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkSeparator
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        CupertinoIcons.layers_alt,
                        size: 14,
                        color: AppColors.brandRose,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Floors & Setup',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: primaryText,
                        ),
                      ),
                    ],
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

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canvasColor = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    final userRoleLabel = (permissions?.isOwner ?? false)
        ? 'Admin'
        : (authState.user.role.trim().isNotEmpty
              ? authState.user.role.trim()
              : 'Staff');

    final bool showInitialSkeleton =
        !isOperationalStaff &&
        ((dashboardState.isLoading && !dashboardState.hasAnyLoadedData) ||
            (permissionsAsync.isLoading && !dashboardState.hasAnyLoadedData));

    final headerSurface = isDark ? AppColors.darkSurface : Colors.white;
    final resolvedPropertyName =
        (activeProperty?.propertyName.isNotEmpty ?? false)
        ? activeProperty!.propertyName
        : (dashboardState.propertyName.isNotEmpty
              ? dashboardState.propertyName
              : 'DormIn Workspace');

    return ConnectivityGuard(
      child: Scaffold(
        backgroundColor: canvasColor,
        body: Column(
          children: [
            Container(
              color: headerSurface,
              height: MediaQuery.of(context).padding.top,
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double hPad = constraints.maxWidth > 860
                      ? (constraints.maxWidth - 828) / 2
                      : 16.0;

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

                      // 1. Seamless White Top Header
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
                      padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 28),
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
                  if (!showInitialSkeleton)
                    SliverToBoxAdapter(
                      child: _buildSplitKpiAnd3DShowcase(
                        overview: dashboardState.overview,
                        activeProperty: activeProperty,
                        subType: activeSubType,
                        fallbackName: dashboardState.propertyName,
                        isDark: isDark,
                        multiPropertyEnabled: accessibleProperties.length > 1,
                        horizontalPadding: hPad,
                      )
                          .animate()
                          .fadeIn(duration: 300.ms, curve: Curves.easeOut),
                    ),

                  // Main Grouped Canvas Body (#F2F2F7)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 28),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        if (showInitialSkeleton)
                          const DashboardSkeletonLoader()
                        else ...[
                          if (accessibleProperties.isEmpty &&
                              !permissionsAsync.isLoading &&
                              !permissionsAsync.hasError) ...[
                            IosG2Card(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: AppColors.brandRose.withValues(
                                        alpha: isDark ? 0.22 : 0.10,
                                      ),
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: const Icon(
                                      CupertinoIcons.building_2_fill,
                                      color: AppColors.brandRose,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Set up your first property',
                                          style: TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                            color: isDark
                                                ? AppColors.darkTextPrimary
                                                : AppColors.lightTextPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Add a Hostel, PG, Hotel or Stay to unlock live occupancy & rent tracking.',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: isDark
                                                ? AppColors.darkTextSecondary
                                                : AppColors.lightTextSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () =>
                                        _navigateToRoute('/properties'),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.brandRose,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        '+ Add',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ] else if (dashboardState.errorMessage != null &&
                              !dashboardState.hasAnyLoadedData) ...[
                            IosG2Card(
                              padding: const EdgeInsets.all(16),
                              backgroundColor: AppColors.appleRed.withValues(
                                alpha: isDark ? 0.16 : 0.08,
                              ),
                              borderColor: AppColors.appleRed.withValues(
                                alpha: 0.35,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        CupertinoIcons
                                            .exclamationmark_triangle_fill,
                                        color: AppColors.appleRed,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          dashboardState.errorMessage!,
                                          style: const TextStyle(
                                            color: AppColors.appleRed,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  IosG2Button(
                                    label: 'Retry Loading',
                                    height: 42,
                                    variant: IosG2ButtonVariant.secondary,
                                    onPressed: _handleRefresh,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // 3. Clean 4-Card Quick Actions Grid (Crimson New Booking + 3 white vertical cards)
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

                      // 5. Today's Activity Feed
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

                      // 6. Bookings & Occupancy Pulse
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

                      // 7. Interactive Secondary Analytics (Permission-gated)
                      SecondaryAnalyticsSection(
                            revenueTrendsResult:
                                dashboardState.liveData.revenueTrends,
                            occupancyResult:
                                dashboardState.liveData.occupancyAnalytics,
                            guestResult: dashboardState.liveData.guestAnalytics,
                            onUpgradeTap: () => _navigateToRoute('/account'),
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

  const _RevolverCylinderPainter({
    required this.loadedChambers,
    required this.rotationRadians,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width * 0.46;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotationRadians);

    final bodyPaint = Paint()..color = const Color(0xFF1E293B);
    final rimPaint = Paint()
      ..color = Colors.white24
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
        ..color = isLoaded
            ? const Color(0xFFF43F5E)
            : const Color(0xFF090D16);
      canvas.drawCircle(offset, chamberRadius, chamberPaint);
      if (isLoaded) {
        final primerPaint = Paint()..color = const Color(0xFFFDE68A);
        canvas.drawCircle(offset, chamberRadius * 0.36, primerPaint);
      }
    }

    canvas.drawCircle(
      Offset.zero,
      outerRadius * 0.16,
      Paint()..color = Colors.white70,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RevolverCylinderPainter oldDelegate) {
    return oldDelegate.loadedChambers != loadedChambers ||
        (oldDelegate.rotationRadians - rotationRadians).abs() > 0.01;
  }
}

