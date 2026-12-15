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
  final ApplicationConfigurationFactory _configFactory;
  final GreetingService greetingService;
  final AttendancePolicy attendancePolicy;
  int _loadSequence = 0;
  int? _inFlightPropertyId;
  String? _inFlightPermSig;
  String? _lastLoadedPermSig;
  String? _lastPermissionsSignature;

  DashboardNotifier({
    this.repository,
    ApplicationConfigurationFactory? configFactory,
    this.greetingService = const GreetingService(),
    this.attendancePolicy = const AttendancePolicy(),
  }) : _configFactory =
           configFactory ??
           const ApplicationConfigurationFactory(
             visibilityResolver: VisibilityResolver(),
           ),
       super(DashboardState());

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

  /// Fetches all permitted live `.NET` dashboard endpoints in parallel via
  /// `Future.wait` for [propertyId]. Partial `403 Forbidden` responses mark
  /// only the restricted section without failing permitted operational sections.
  Future<void> loadDashboard({
    required int propertyId,
    UserPermissionsSummary? permissions,
    String? propertyName,
    bool isRefresh = false,
  }) async {
    if (propertyId <= 0) {
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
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
    final bool propertyChanged = state.activePropertyId != propertyId;

    state = state.copyWith(
      isLoading: !isRefresh && (propertyChanged || !state.hasAnyLoadedData),
      isRefreshing: isRefresh,
      activePropertyId: propertyId,
      propertyName: propertyName ?? state.propertyName,
      clearError: true,
      liveData: propertyChanged ? const DashboardLiveData() : state.liveData,
    );

    final LockedCapabilityItem? ownerAnalyticsLock =
        (permissions != null && !permissions.isOwner)
        ? permissions.findLockForCapability('OWNER_ANALYTICS')
        : null;

    Future<DashboardSectionResult<T>> guardOwnerAnalytics<T>(
      Future<DashboardSectionResult<T>> Function() loader,
    ) {
      if (ownerAnalyticsLock != null) {
        return Future.value(
          DashboardSectionResult<T>.restricted(
            errorCode: ownerAnalyticsLock.errorCode,
            message: ownerAnalyticsLock.reason.isNotEmpty
                ? ownerAnalyticsLock.reason
                : 'Owner analytics requires owner role or Premium delegation.',
            requiredFeature:
                ownerAnalyticsLock.requiredFeature ?? 'OWNER_ANALYTICS',
          ),
        );
      }
      return loader();
    }

    late final List<Object> results;
    try {
      results = await Future.wait<Object>([
        repo.getOverview(propertyId: propertyId),
        guardOwnerAnalytics(() => repo.getRevenueTrends(propertyId: propertyId)),
        guardOwnerAnalytics(
          () => repo.getOccupancyAnalytics(propertyId: propertyId),
        ),
        guardOwnerAnalytics(() => repo.getGuestAnalytics(propertyId: propertyId)),
        repo.getOperations(propertyId: propertyId),
        repo.getAlerts(propertyId: propertyId),
      ]);
    } finally {
      if (requestId == _loadSequence) {
        _inFlightPropertyId = null;
        _inFlightPermSig = null;
      }
    }

    // Guard against stale async responses after rapid property switches
    if (!mounted || requestId != _loadSequence) return;
    _lastLoadedPermSig = permSig;

    final overview =
        results[0] as DashboardSectionResult<DashboardOverviewDto>;
    final revenueTrends =
        results[1] as DashboardSectionResult<List<RevenueTrendPointDto>>;
    final occupancyAnalytics =
        results[2] as DashboardSectionResult<OccupancyAnalyticsDto>;
    final guestAnalytics =
        results[3] as DashboardSectionResult<GuestAnalyticsDto>;
    final operations =
        results[4] as DashboardSectionResult<DashboardOperationsDto>;
    final alerts =
        results[5] as DashboardSectionResult<List<DashboardAlertItemDto>>;

    final liveData = DashboardLiveData(
      overview: overview,
      revenueTrends: revenueTrends,
      occupancyAnalytics: occupancyAnalytics,
      guestAnalytics: guestAnalytics,
      operations: operations,
      alerts: alerts,
    );

    final allCoreFailed =
        overview.hasError && operations.hasError && alerts.hasError;

    final alertCount = (alerts.data ?? const <DashboardAlertItemDto>[]).fold(
      0,
      (sum, item) => sum + (item.count > 0 ? item.count : 1),
    );

    state = state.copyWith(
      isLoading: false,
      isRefreshing: false,
      activePropertyId: propertyId,
      lastUpdatedAt: DateTime.now(),
      liveData: liveData,
      notificationCount: alertCount,
      errorMessage: allCoreFailed
          ? (overview.errorMessage ?? 'Unable to load dashboard data.')
          : null,
      clearError: !allCoreFailed,
    );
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
      final notifier = DashboardNotifier(repository: repository);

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
      ref.listen<AuthState>(authNotifierProvider, (_, _) {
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
