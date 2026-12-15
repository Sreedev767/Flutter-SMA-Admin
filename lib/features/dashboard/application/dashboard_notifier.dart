import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../core/adaptive/domain/entities/workspace_context.dart';
import '../../../core/adaptive/domain/policies/permission_policy.dart';
import '../../../core/adaptive/domain/services/application_configuration_factory.dart';
import '../../../core/adaptive/domain/services/visibility_resolver.dart';
import '../../../core/security/permissions/permissions_provider.dart';
import '../../../core/security/permissions/user_permissions_model.dart';
import '../../authentication/application/auth_notifier.dart';
import '../../authentication/application/auth_state.dart';
import '../../authentication/domain/entities/user_model.dart';
import '../application/services/greeting_service.dart';
import '../domain/entities/attendance_info.dart';
import '../domain/entities/dashboard_section_result.dart';
import '../domain/entities/quick_action.dart';
import '../domain/policies/attendance_policy.dart';
import '../domain/repositories/i_dashboard_repository.dart';
import '../infrastructure/cache/dashboard_snapshot_cache.dart';
import '../infrastructure/datasources/dashboard_remote_data_source.dart';
import '../infrastructure/dtos/dashboard_dtos.dart';
import '../infrastructure/repositories/dashboard_repository_impl.dart';
import 'dashboard_state.dart';

final dashboardRemoteDataSourceProvider = Provider<IDashboardRemoteDataSource>((
  ref,
) {
  final dio = ref.watch(dioProvider);
  return DashboardRemoteDataSource(dio: dio);
});

final dashboardRepositoryProvider = Provider<IDashboardRepository>((ref) {
  final remote = ref.watch(dashboardRemoteDataSourceProvider);
  return DashboardRepositoryImpl(remoteDataSource: remote);
});

/// Production Live Dashboard State Notifier.
/// Fetches all 6 `.NET` Dashboard endpoints in parallel (`Future.wait`),
/// handles partial `403 Forbidden` responses per section without failing the
/// whole dashboard, and automatically reloads on property switch.
/// Zero hardcoded mock data.
class DashboardNotifier extends StateNotifier<DashboardState> {
  final IDashboardRepository? repository;
  final DashboardSnapshotCache? snapshotCache;
  final Duration serverWakeupThreshold;
  final ApplicationConfigurationFactory _configFactory;
  final GreetingService greetingService;
  final AttendancePolicy attendancePolicy;
  int _loadSequence = 0;
  int? _inFlightPropertyId;
  String? _inFlightPermSig;
  String? _lastLoadedPermSig;
  String? _lastPermissionsSignature;
  UserPermissionsSummary? _lastLoadedPermissions;
  Timer? _serverWakeupTimer;

  DashboardNotifier({
    this.repository,
    this.snapshotCache,
    this.serverWakeupThreshold = const Duration(seconds: 5),
    ApplicationConfigurationFactory? configFactory,
    this.greetingService = const GreetingService(),
    this.attendancePolicy = const AttendancePolicy(),
  }) : _configFactory =
           configFactory ??
           const ApplicationConfigurationFactory(
             visibilityResolver: VisibilityResolver(),
           ),
       super(DashboardState());

  @override
  void dispose() {
    _serverWakeupTimer?.cancel();
    super.dispose();
  }

  bool shouldLoadForProperty(
    int propertyId, {
    UserPermissionsSummary? permissions,
  }) {
    final permSig = _computePermissionsSignature(permissions);
    if (_inFlightPropertyId == propertyId && _inFlightPermSig == permSig) {
      return false;
    }
    return state.activePropertyId != propertyId ||
        !state.hasAnyLoadedData ||
        _lastLoadedPermSig != permSig;
  }

  String _computePermissionsSignature(UserPermissionsSummary? permissions) {
    if (permissions == null) return 'none';
    final menuSig = permissions.menuPermissions
        .map(
          (p) =>
              '${p.menuKey}:${p.canView ? 1 : 0}${p.canCreate ? 1 : 0}${p.canEdit ? 1 : 0}${p.canDelete ? 1 : 0}',
        )
        .join(',');
    return '${permissions.userId}|${permissions.isOwner}|$menuSig';
  }

  void syncWithUser(
    UserModel user, {
    String? activePropertyName,
    PropertyType? activePropertyType,
    UserPermissionsSummary? permissions,
  }) {
    final RoleType resolvedRole = PermissionPolicy.resolveUserRole(user);
    final PropertyType resolvedPropertyType =
        activePropertyType ?? PropertyType.fromString(user.propertyType);
    final String resolvedName = user.fullName.isNotEmpty
        ? user.fullName
        : user.email;
    final int resolvedUserId = user.userId;
    final resolvedPropName = (activePropertyName?.trim().isNotEmpty ?? false)
        ? activePropertyName!.trim()
        : state.propertyName;
    final permSig = _computePermissionsSignature(permissions);

    if (state.workspaceContext.role != resolvedRole ||
        state.workspaceContext.propertyType != resolvedPropertyType ||
        state.workspaceContext.userFullName != resolvedName ||
        state.workspaceContext.userId != resolvedUserId ||
        state.propertyName != resolvedPropName ||
        _lastPermissionsSignature != permSig) {
      _lastPermissionsSignature = permSig;
      initDashboardData(
        role: resolvedRole,
        propertyType: resolvedPropertyType,
        userName: resolvedName,
        userId: resolvedUserId,
        propertyName: resolvedPropName,
        permissions: permissions,
      );
    }
  }

  /// Configures workspace RBAC context and archetype-adaptive navigation actions
  /// without populating any hardcoded mock metrics or fake numbers.
  void initDashboardData({
    RoleType role = RoleType.staff,
    PropertyType propertyType = PropertyType.hostel,
    String userName = '',
    int userId = 0,
    String propertyName = '',
    UserPermissionsSummary? permissions,
  }) {
    final workspaceContext = WorkspaceContext(
      userId: userId,
      userFullName: userName,
      propertyName: propertyName,
      propertyType: propertyType,
      role: role,
      permissions: PermissionPolicy.defaultPermissionsForRole(role),
      featureFlags: const {'attendance_card': true, 'adaptive_dashboard': true},
      currentDateTime: DateTime.now(),
    );

    final config = _configFactory.buildConfiguration(workspaceContext);
    final greeting = greetingService.getGreetingWithUser(
      DateTime.now(),
      userName.isNotEmpty ? userName : 'Admin',
    );

    final checkinTitle = switch (propertyType) {
      PropertyType.hostel => 'Admit Resident',
      PropertyType.hotel => 'New Booking',
      PropertyType.stay => 'New Stay',
    };
    final collectTitle = propertyType.usesMonthlyRentFlow
        ? 'Collect Rent'
        : 'Collect Payment';
    final inventoryTitle = switch (propertyType) {
      PropertyType.hostel => 'Bed Map',
      PropertyType.hotel => 'Room Board',
      PropertyType.stay => 'Stay Units',
    };
    final inventoryIcon = switch (propertyType) {
      PropertyType.hostel => CupertinoIcons.bed_double,
      PropertyType.hotel => CupertinoIcons.building_2_fill,
      PropertyType.stay => CupertinoIcons.house_alt,
    };

    final allQuickActions = [
      QuickActionItem(
        id: 'qa_checkin',
        title: checkinTitle,
        icon: CupertinoIcons.person_badge_plus,
        routeName: '/bookings/check-in',
        allowedRoles: const [
          RoleType.admin,
          RoleType.manager,
          RoleType.owner,
          RoleType.superAdmin,
          RoleType.receptionist,
          RoleType.staff,
        ],
      ),
      QuickActionItem(
        id: 'qa_collect_rent',
        title: collectTitle,
        icon: CupertinoIcons.creditcard,
        routeName: '/finance?tab=dues',
        allowedRoles: const [
          RoleType.admin,
          RoleType.manager,
          RoleType.owner,
          RoleType.superAdmin,
          RoleType.accountant,
          RoleType.receptionist,
        ],
      ),
      QuickActionItem(
        id: 'qa_bed_map',
        title: inventoryTitle,
        icon: inventoryIcon,
        routeName: '/bookings?view=board',
        allowedRoles: const [
          RoleType.admin,
          RoleType.manager,
          RoleType.owner,
          RoleType.superAdmin,
          RoleType.receptionist,
          RoleType.staff,
        ],
      ),
      const QuickActionItem(
        id: 'qa_add_expense',
        title: 'Add Expense',
        icon: CupertinoIcons.doc_text,
        routeName: '/finance?tab=expenses',
        allowedRoles: [
          RoleType.admin,
          RoleType.manager,
          RoleType.owner,
          RoleType.superAdmin,
          RoleType.accountant,
        ],
      ),
    ];

    final filteredActions = allQuickActions.where((action) {
      if (permissions != null) {
        if (permissions.isOwner) return true;
        return switch (action.id) {
          'qa_checkin' => permissions.hasMenuPermission(
            'booking',
            action: PermissionActionType.create,
          ) ||
              permissions.hasMenuPermission('booking') ||
              permissions.hasMenuPermission(
                'occupants',
                action: PermissionActionType.create,
              ),
          'qa_collect_rent' => permissions.hasMenuPermission(
            'assets.payments',
            action: PermissionActionType.create,
          ) || permissions.hasMenuPermission('assets.payments'),
          'qa_bed_map' => permissions.hasMenuPermission('assets.rooms'),
          'qa_add_expense' => permissions.hasMenuPermission(
            'assets.payments',
            action: PermissionActionType.create,
          ),
          _ => action.allowedRoles.isEmpty || action.allowedRoles.contains(role),
        };
      }
      return action.allowedRoles.isEmpty || action.allowedRoles.contains(role);
    }).toList();

    state = state.copyWith(
      workspaceContext: workspaceContext,
      configuration: config,
      greeting: greeting,
      propertyName: propertyName,
      heroQuickActions: filteredActions,
      gridQuickActions: filteredActions,
      quickActions: filteredActions,
    );
  }

  /// Fetches all permitted live `.NET` dashboard endpoints concurrently and
  /// streams EACH section into [state] as soon as its own response resolves
  /// (`P0-2`), so a slow analytics query never blocks KPIs or Quick Actions.
  ///
  /// Also supports non-PII stale-while-revalidate caching via [snapshotCache]
  /// and surfaces a `"Server is waking up…"` state after [serverWakeupThreshold]
  /// (default 5s) when a Render cold start delays initial responses.
  Future<void> loadDashboard({
    required int propertyId,
    UserPermissionsSummary? permissions,
    String? propertyName,
    bool isRefresh = false,
  }) async {
    if (propertyId <= 0) {
      _serverWakeupTimer?.cancel();
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        isRevalidating: false,
        isServerWakingUp: false,
        clearActivePropertyId: true,
        errorMessage: 'Select an accessible property to load live dashboard.',
      );
      return;
    }

    final repo = repository;
    if (repo == null) return;

    final permSig = _computePermissionsSignature(permissions);
    // P0-1: Deduplicate identical concurrent non-refresh dashboard loads so
    // boot & property switches never fire duplicate 6-call bursts.
    if (!isRefresh &&
        _inFlightPropertyId == propertyId &&
        _inFlightPermSig == permSig) {
      return;
    }

    final int requestId = ++_loadSequence;
    _inFlightPropertyId = propertyId;
    _inFlightPermSig = permSig;
    _lastLoadedPermissions = permissions;
    final bool propertyChanged = state.activePropertyId != propertyId;

    // P0-2: Non-PII stale-while-revalidate cache lookup (aggregates only).
    DashboardLiveData seedData = propertyChanged
        ? const DashboardLiveData()
        : state.liveData;
    bool hydratedFromCache = false;
    final cache = snapshotCache;
    final cacheUserId = permissions?.userId ?? state.workspaceContext.userId;
    if (cache != null && !seedData.hasAnyData && cacheUserId > 0) {
      final cached = await cache.readSnapshot(
        userId: cacheUserId,
        propertyId: propertyId,
      );
      if (!mounted || requestId != _loadSequence) return;
      if (cached != null && cached.hasAnyData) {
        seedData = cached;
        hydratedFromCache = true;
      }
    }

    final LockedCapabilityItem? ownerAnalyticsLock =
        (permissions != null && !permissions.isOwner)
        ? permissions.findLockForCapability('OWNER_ANALYTICS')
        : null;

    DashboardSectionResult<T> lockedResult<T>() {
      final lock = ownerAnalyticsLock!;
      return DashboardSectionResult<T>.restricted(
        errorCode: lock.errorCode,
        message: lock.reason.isNotEmpty
            ? lock.reason
            : 'Owner analytics requires owner role or Premium delegation.',
        requiredFeature: lock.requiredFeature ?? 'OWNER_ANALYTICS',
      );
    }

    final initialLiveData = DashboardLiveData(
      overview: DashboardSectionResult.loading(
        staleData: seedData.overview.data,
      ),
      revenueTrends: ownerAnalyticsLock != null
          ? lockedResult<List<RevenueTrendPointDto>>()
          : DashboardSectionResult.loading(
              staleData: seedData.revenueTrends.data,
            ),
      occupancyAnalytics: ownerAnalyticsLock != null
          ? lockedResult<OccupancyAnalyticsDto>()
          : DashboardSectionResult.loading(
              staleData: seedData.occupancyAnalytics.data,
            ),
      guestAnalytics: ownerAnalyticsLock != null
          ? lockedResult<GuestAnalyticsDto>()
          : DashboardSectionResult.loading(
              staleData: seedData.guestAnalytics.data,
            ),
      operations: DashboardSectionResult.loading(
        staleData: seedData.operations.data,
      ),
      alerts: DashboardSectionResult.loading(staleData: seedData.alerts.data),
    );

    final hasSeedData = seedData.hasAnyData;
    state = state.copyWith(
      isLoading: !isRefresh && !hasSeedData,
      isRefreshing: isRefresh,
      isRevalidating: hasSeedData,
      isShowingCachedData: hydratedFromCache,
      isServerWakingUp: false,
      activePropertyId: propertyId,
      propertyName: propertyName ?? state.propertyName,
      clearError: true,
      liveData: initialLiveData,
    );

    // Render cold-start awareness: if no live endpoint replies within 5s,
    // surface a clear "Server is waking up…" banner instead of a frozen skeleton.
    bool anyLiveResponseReceived = false;
    _serverWakeupTimer?.cancel();
    _serverWakeupTimer = Timer(serverWakeupThreshold, () {
      if (!mounted || requestId != _loadSequence || anyLiveResponseReceived) {
        return;
      }
      state = state.copyWith(isServerWakingUp: true);
    });

    void applySection(
      DashboardLiveData Function(DashboardLiveData current) updater, {
      int? alertCountOverride,
    }) {
      if (!mounted || requestId != _loadSequence) return;
      anyLiveResponseReceived = true;
      _serverWakeupTimer?.cancel();

      final updatedLive = updater(state.liveData);
      final stillLoadingAny = updatedLive.isAnySectionLoading;
      final allCoreFailed =
          updatedLive.overview.hasError &&
          updatedLive.operations.hasError &&
          updatedLive.alerts.hasError;

      state = state.copyWith(
        isLoading: !updatedLive.hasAnyData && stillLoadingAny,
        isRefreshing: isRefresh && stillLoadingAny,
        isRevalidating: updatedLive.hasAnyData && stillLoadingAny,
        isShowingCachedData: hydratedFromCache && stillLoadingAny,
        isServerWakingUp: false,
        activePropertyId: propertyId,
        lastUpdatedAt: DateTime.now(),
        liveData: updatedLive,
        notificationCount: alertCountOverride ?? state.notificationCount,
        errorMessage: allCoreFailed
            ? (updatedLive.overview.errorMessage ??
                  'Unable to load dashboard data.')
            : null,
        clearError: !allCoreFailed,
      );
    }

    Future<void> runOverview() async {
      final res = await repo.getOverview(propertyId: propertyId);
      applySection((cur) => cur.copyWith(overview: res));
    }

    Future<void> runOperations() async {
      final res = await repo.getOperations(propertyId: propertyId);
      applySection((cur) => cur.copyWith(operations: res));
    }

    Future<void> runAlerts() async {
      final res = await repo.getAlerts(propertyId: propertyId);
      final alertCount = (res.data ?? const <DashboardAlertItemDto>[]).fold(
        0,
        (sum, item) => sum + (item.count > 0 ? item.count : 1),
      );
      applySection(
        (cur) => cur.copyWith(alerts: res),
        alertCountOverride: alertCount,
      );
    }

    Future<void> runRevenueTrends() async {
      if (ownerAnalyticsLock != null) return;
      final res = await repo.getRevenueTrends(propertyId: propertyId);
      applySection((cur) => cur.copyWith(revenueTrends: res));
    }

    Future<void> runOccupancyAnalytics() async {
      if (ownerAnalyticsLock != null) return;
      final res = await repo.getOccupancyAnalytics(propertyId: propertyId);
      applySection((cur) => cur.copyWith(occupancyAnalytics: res));
    }

    Future<void> runGuestAnalytics() async {
      if (ownerAnalyticsLock != null) return;
      final res = await repo.getGuestAnalytics(propertyId: propertyId);
      applySection((cur) => cur.copyWith(guestAnalytics: res));
    }

    try {
      await Future.wait<void>([
        runOverview(),
        runOperations(),
        runAlerts(),
        runRevenueTrends(),
        runOccupancyAnalytics(),
        runGuestAnalytics(),
      ]);
    } finally {
      if (requestId == _loadSequence) {
        _serverWakeupTimer?.cancel();
        _inFlightPropertyId = null;
        _inFlightPermSig = null;
      }
    }

    if (!mounted || requestId != _loadSequence) return;
    _lastLoadedPermSig = permSig;

    // Persist strictly non-PII numeric aggregates for next launch SWR.
    if (cache != null && cacheUserId > 0 && state.liveData.hasAnyData) {
      unawaited(
        cache.writeSnapshot(
          userId: cacheUserId,
          propertyId: propertyId,
          liveData: state.liveData,
        ),
      );
    }
  }

  /// Retries a single failed dashboard section without clearing or blocking
  /// already-loaded sections (`P0-2`).
  Future<void> retrySection(DashboardSectionKey section) async {
    final repo = repository;
    final propertyId = state.activePropertyId;
    if (repo == null || propertyId == null || propertyId <= 0) return;

    final int requestId = _loadSequence;
    final cur = state.liveData;

    switch (section) {
      case DashboardSectionKey.overview:
        state = state.copyWith(
          liveData: cur.copyWith(
            overview: DashboardSectionResult.loading(
              staleData: cur.overview.data,
            ),
          ),
        );
        final res = await repo.getOverview(propertyId: propertyId);
        if (!mounted || requestId != _loadSequence) return;
        state = state.copyWith(
          liveData: state.liveData.copyWith(overview: res),
          isServerWakingUp: false,
          lastUpdatedAt: DateTime.now(),
        );
      case DashboardSectionKey.operations:
        state = state.copyWith(
          liveData: cur.copyWith(
            operations: DashboardSectionResult.loading(
              staleData: cur.operations.data,
            ),
          ),
        );
        final res = await repo.getOperations(propertyId: propertyId);
        if (!mounted || requestId != _loadSequence) return;
        state = state.copyWith(
          liveData: state.liveData.copyWith(operations: res),
          isServerWakingUp: false,
          lastUpdatedAt: DateTime.now(),
        );
      case DashboardSectionKey.alerts:
        state = state.copyWith(
          liveData: cur.copyWith(
            alerts: DashboardSectionResult.loading(staleData: cur.alerts.data),
          ),
        );
        final res = await repo.getAlerts(propertyId: propertyId);
        if (!mounted || requestId != _loadSequence) return;
        final alertCount = (res.data ?? const <DashboardAlertItemDto>[]).fold(
          0,
          (sum, item) => sum + (item.count > 0 ? item.count : 1),
        );
        state = state.copyWith(
          liveData: state.liveData.copyWith(alerts: res),
          notificationCount: alertCount,
          isServerWakingUp: false,
          lastUpdatedAt: DateTime.now(),
        );
      case DashboardSectionKey.revenueTrends:
        state = state.copyWith(
          liveData: cur.copyWith(
            revenueTrends: DashboardSectionResult.loading(
              staleData: cur.revenueTrends.data,
            ),
          ),
        );
        final res = await repo.getRevenueTrends(propertyId: propertyId);
        if (!mounted || requestId != _loadSequence) return;
        state = state.copyWith(
          liveData: state.liveData.copyWith(revenueTrends: res),
          isServerWakingUp: false,
          lastUpdatedAt: DateTime.now(),
        );
      case DashboardSectionKey.occupancyAnalytics:
        state = state.copyWith(
          liveData: cur.copyWith(
            occupancyAnalytics: DashboardSectionResult.loading(
              staleData: cur.occupancyAnalytics.data,
            ),
          ),
        );
        final res = await repo.getOccupancyAnalytics(propertyId: propertyId);
        if (!mounted || requestId != _loadSequence) return;
        state = state.copyWith(
          liveData: state.liveData.copyWith(occupancyAnalytics: res),
          isServerWakingUp: false,
          lastUpdatedAt: DateTime.now(),
        );
      case DashboardSectionKey.guestAnalytics:
        state = state.copyWith(
          liveData: cur.copyWith(
            guestAnalytics: DashboardSectionResult.loading(
              staleData: cur.guestAnalytics.data,
            ),
          ),
        );
        final res = await repo.getGuestAnalytics(propertyId: propertyId);
        if (!mounted || requestId != _loadSequence) return;
        state = state.copyWith(
          liveData: state.liveData.copyWith(guestAnalytics: res),
          isServerWakingUp: false,
          lastUpdatedAt: DateTime.now(),
        );
    }

    final cache = snapshotCache;
    final cacheUserId =
        _lastLoadedPermissions?.userId ?? state.workspaceContext.userId;
    if (cache != null && cacheUserId > 0 && state.liveData.hasAnyData) {
      unawaited(
        cache.writeSnapshot(
          userId: cacheUserId,
          propertyId: propertyId,
          liveData: state.liveData,
        ),
      );
    }
  }

  void switchRole(RoleType role) {
    initDashboardData(
      role: role,
      propertyType: state.workspaceContext.propertyType,
      userName: state.workspaceContext.userFullName,
      userId: state.workspaceContext.userId,
      propertyName: state.propertyName,
    );
  }

  void switchPropertyType(PropertyType propertyType) {
    initDashboardData(
      role: state.workspaceContext.role,
      propertyType: propertyType,
      userName: state.workspaceContext.userFullName,
      userId: state.workspaceContext.userId,
      propertyName: state.propertyName,
    );
  }

  void markAttendance() {
    final now = DateTime.now();
    AttendanceInfo updated = state.attendance;

    if (attendancePolicy.canCheckIn(state.attendance)) {
      updated = attendancePolicy.processCheckIn(state.attendance, now);
    } else if (attendancePolicy.canCheckOut(state.attendance)) {
      updated = attendancePolicy.processCheckOut(state.attendance, now);
    }

    state = state.copyWith(attendance: updated);
  }

  void setActiveKpiIndex(int index) {
    state = state.copyWith(activeKpiIndex: index);
  }
}

final dashboardNotifierProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
      final repository = ref.watch(dashboardRepositoryProvider);
      final notifier = DashboardNotifier(
        repository: repository,
        snapshotCache: DashboardSnapshotCache(),
      );

      void triggerLoad(int? propertyId, UserPermissionsSummary? perms) {
        if (propertyId != null && propertyId > 0) {
          String? propName;
          if (perms != null) {
            for (final p in perms.accessibleProperties) {
              if (p.propertyId == propertyId) {
                propName = p.propertyName;
                break;
              }
            }
          }
          notifier.loadDashboard(
            propertyId: propertyId,
            permissions: perms,
            propertyName: propName,
          );
        }
      }

      void syncWorkspaceContext({int? propertyIdOverride}) {
        if (!notifier.mounted) return;
        final authState = ref.read(authNotifierProvider);
        final user = authState.user;
        final hasUserIdentity =
            authState.isAuthenticated ||
            user.role.isNotEmpty ||
            user.isAdmin ||
            user.isStaff ||
            user.isSuperAdmin ||
            user.isSuperSuperAdmin;
        if (!hasUserIdentity) return;

        final perms = ref.read(permissionsProvider).valueOrNull;
        final effectivePropertyId =
            propertyIdOverride ?? ref.read(activePropertyIdProvider);

        AccessiblePropertyItem? activeProperty;
        if (perms != null && perms.accessibleProperties.isNotEmpty) {
          if (effectivePropertyId != null) {
            for (final p in perms.accessibleProperties) {
              if (p.propertyId == effectivePropertyId) {
                activeProperty = p;
                break;
              }
            }
          }
          activeProperty ??= perms.accessibleProperties.firstWhere(
            (p) => p.isDefault,
            orElse: () => perms.accessibleProperties.first,
          );
        } else {
          activeProperty = ref.read(activePropertyProvider);
        }

        final PropertyType activePropertyType =
            (activeProperty != null &&
                activeProperty.propertyType.trim().isNotEmpty)
            ? PropertyType.fromString(activeProperty.propertyType)
            : PropertyType.fromString(user.propertyType);

        notifier.syncWithUser(
          user,
          activePropertyName: activeProperty?.propertyName,
          activePropertyType: activePropertyType,
          permissions: perms,
        );
      }

      // Reactive context synchronization (`BUG-29`) replacing per-build
      // `addPostFrameCallback` sync storms in shell and dashboard widgets.
      ref.listen<AuthState>(authNotifierProvider, (_, next) {
        if (next.status == AuthStatus.unauthenticated ||
            next.status == AuthStatus.sessionExpired) {
          unawaited(DashboardSnapshotCache.clearAll());
          return;
        }
        syncWorkspaceContext();
      });

      ref.listen<AccessiblePropertyItem?>(activePropertyProvider, (_, _) {
        syncWorkspaceContext();
      });

      ref.listen<PropertyType>(activePropertyTypeProvider, (_, _) {
        syncWorkspaceContext();
      });

      // Auto-sync context on property switch. Do NOT fire a pre-permissions
      // dashboard burst while `permissionsProvider` is refreshing for `next`,
      // because `permissionsProvider` watches `activePropertyIdProvider` and
      // will trigger a single deduplicated load once permissions settle (`P0-1`).
      ref.listen<int?>(activePropertyIdProvider, (previous, next) {
        syncWorkspaceContext(propertyIdOverride: next);
        if (next != null && next > 0 && next != previous) {
          final permsAsync = ref.read(permissionsProvider);
          final perms = permsAsync.valueOrNull;
          if (!permsAsync.isLoading &&
              !permsAsync.hasError &&
              perms != null &&
              notifier.shouldLoadForProperty(next, permissions: perms)) {
            triggerLoad(next, perms);
          }
        }
      });

      // Hydrate when permissions resolve cleanly (ignore Riverpod's transient
      // `AsyncLoading(value: previousPerms)` emission during property switch so
      // Home never fires duplicate or stale-permission 6-call bursts).
      ref.listen<AsyncValue<UserPermissionsSummary?>>(permissionsProvider, (
        previous,
        next,
      ) {
        if (next.isLoading || next.hasError) return;
        syncWorkspaceContext();
        final perms = next.valueOrNull;
        if (perms != null) {
          final propId =
              ref.read(activePropertyIdProvider) ??
              (perms.accessibleProperties.isNotEmpty
                  ? perms.accessibleProperties.first.propertyId
                  : null);
          if (propId != null &&
              propId > 0 &&
              notifier.shouldLoadForProperty(propId, permissions: perms)) {
            triggerLoad(propId, perms);
          }
        }
      });

      // Perform initial synchronous workspace sync on provider creation.
      syncWorkspaceContext();

      // Kick off initial load ONLY if permissions are already resolved;
      // otherwise wait for the single settled `permissionsProvider` emission
      // above so cold boot fires 1x (not 2x) and respects `OWNER_ANALYTICS` locks.
      final initialPropertyId = ref.read(activePropertyIdProvider);
      final initialPermsAsync = ref.read(permissionsProvider);
      final initialPerms = initialPermsAsync.valueOrNull;
      if (initialPropertyId != null &&
          initialPropertyId > 0 &&
          !initialPermsAsync.isLoading &&
          !initialPermsAsync.hasError &&
          initialPerms != null) {
        Future.microtask(() {
          if (notifier.mounted &&
              notifier.shouldLoadForProperty(
                initialPropertyId,
                permissions: initialPerms,
              )) {
            triggerLoad(initialPropertyId, initialPerms);
          }
        });
      }

      return notifier;
    });
