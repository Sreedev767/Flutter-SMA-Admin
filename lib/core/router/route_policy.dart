import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/authentication/application/auth_state.dart';
import '../../features/report/domain/entities/report_registry.dart';
import '../../features/staff/domain/entities/staff_member.dart';
import '../adaptive/domain/entities/adaptive_enums.dart';
import '../adaptive/domain/policies/permission_policy.dart';
import '../security/permissions/user_permissions_model.dart';

/// Authentication tier required by a route in [RoutePolicy].
enum RouteAuthRequirement {
  /// Always reachable (e.g., `/`, `/splash`).
  public,

  /// Pre-auth screens (`/login`, `/forgot-password`, `/reset-password`).
  /// Authenticated users are redirected away to their workspace root.
  publicUnauthOnly,

  /// Only reachable while the app is in [AuthStatus.maintenance].
  maintenance,

  /// Real session lock screen (`/lock`) shown when an authenticated session
  /// locks due to inactivity (`SEC-11`).
  sessionLock,

  /// Standalone Occupant portal (`/occupant`).
  /// Blocks biometric lock, maintenance, and startup states; unauthenticated
  /// visitors are restricted by a client-side OTP-verification stub guard.
  occupantPortal,

  /// Protected Admin / Staff workspace route requiring [AuthStatus.authenticated]
  /// with a non-occupant role.
  authenticated,
}

/// Optional query-parameter rule that enforces write/view permissions before a
/// deep-link action (e.g. `?action=admit`, `?action=checkout`, `?tab=tax`) can execute.
class RouteQueryActionRule {
  final String paramName;
  final Set<String> matchingValues;
  final bool ownerOnly;
  final List<String> requiredAnyMenuKeys;
  final PermissionActionType requiredAction;

  const RouteQueryActionRule({
    required this.paramName,
    required this.matchingValues,
    this.ownerOnly = false,
    this.requiredAnyMenuKeys = const [],
    this.requiredAction = PermissionActionType.view,
  });

  bool matches(Map<String, String> queryParams) {
    final raw = queryParams[paramName]?.trim().toLowerCase();
    if (raw == null || raw.isEmpty) return false;
    return matchingValues.contains(raw);
  }

  bool isAuthorized(UserPermissionsSummary permissions) {
    if (permissions.isOwner) return true;
    if (ownerOnly) return false;
    if (requiredAnyMenuKeys.isEmpty) return true;
    return requiredAnyMenuKeys.any(
      (key) => permissions.hasMenuPermission(key, action: requiredAction),
    );
  }
}

/// Declarative entry in the default-deny [RoutePolicy] table.
class RoutePolicyEntry {
  final String pattern;
  final RouteAuthRequirement authRequirement;
  final bool ownerOnly;
  final Set<RoleType> allowedRoles;
  final List<String> requiredAnyMenuKeys;
  final PermissionActionType requiredAction;
  final bool requiresLivePermissions;
  final bool isReportRoute;
  final String deniedRedirect;
  final List<RouteQueryActionRule> queryActionRules;

  const RoutePolicyEntry({
    required this.pattern,
    required this.authRequirement,
    this.ownerOnly = false,
    this.allowedRoles = const {},
    this.requiredAnyMenuKeys = const [],
    this.requiredAction = PermissionActionType.view,
    this.requiresLivePermissions = false,
    this.isReportRoute = false,
    this.deniedRedirect = '/dashboard',
    this.queryActionRules = const [],
  });

  /// Matches normalized paths (without query string), supporting `:param` segments.
  bool matchesPath(String path) {
    final normalized = _normalizePath(path);
    final patternNorm = _normalizePath(pattern);
    if (patternNorm == normalized) return true;

    final pSegs = patternNorm.split('/').where((s) => s.isNotEmpty).toList();
    final tSegs = normalized.split('/').where((s) => s.isNotEmpty).toList();
    if (pSegs.length != tSegs.length) return false;

    for (var i = 0; i < pSegs.length; i++) {
      if (pSegs[i].startsWith(':')) {
        if (tSegs[i].isEmpty) return false;
        continue;
      }
      if (pSegs[i] != tSegs[i]) return false;
    }
    return true;
  }

  static String _normalizePath(String path) {
    final withoutQuery = path.split('?').first.trim();
    if (withoutQuery.isEmpty || withoutQuery == '/') return '/';
    return withoutQuery.endsWith('/')
        ? withoutQuery.substring(0, withoutQuery.length - 1)
        : withoutQuery;
  }
}

enum RouteAccessKind {
  /// Route is authorized to render.
  allow,

  /// GoRouter should redirect immediately to [redirectTo].
  redirect,

  /// Live permissions are loading; preserve URL but render a neutral loading
  /// guard instead of protected content (fail-closed).
  checkingAccess,

  /// Live permissions failed to load or denied access; render a fail-closed
  /// access-denied view with optional retry instead of protected content.
  accessDenied,
}

class RouteAccessDecision {
  final RouteAccessKind kind;
  final String? redirectTo;
  final String? reason;
  final bool canRetry;

  const RouteAccessDecision._({
    required this.kind,
    this.redirectTo,
    this.reason,
    this.canRetry = false,
  });

  const RouteAccessDecision.allow() : this._(kind: RouteAccessKind.allow);

  const RouteAccessDecision.redirect(String target, {String? reason})
    : this._(kind: RouteAccessKind.redirect, redirectTo: target, reason: reason);

  const RouteAccessDecision.checkingAccess({String? reason})
    : this._(
        kind: RouteAccessKind.checkingAccess,
        reason: reason ?? 'Checking access permissions...',
      );

  const RouteAccessDecision.accessDenied({
    required String reason,
    bool canRetry = false,
  }) : this._(
         kind: RouteAccessKind.accessDenied,
         reason: reason,
         canRetry: canRetry,
       );
}

/// Centralized, DEFAULT-DENY route security policy for DormIn (`SEC-04`, `SEC-05`, `SEC-03`).
///
/// Every route registered in `app_router.dart` MUST have an entry in [entries].
/// Any unknown route is denied by default.
class RoutePolicy {
  RoutePolicy._();

  static const Set<RoleType> _managementRoles = {
    RoleType.superAdmin,
    RoleType.owner,
    RoleType.admin,
    RoleType.manager,
  };

  static const Set<RoleType> _salaryViewRoles = {
    RoleType.superAdmin,
    RoleType.owner,
    RoleType.admin,
    RoleType.manager,
    RoleType.accountant,
  };

  /// Complete ordered policy table covering every route in `app_router.dart`.
  /// Specific static sub-routes MUST appear before parameterized siblings
  /// (e.g. `/bookings/check-in` before `/bookings/:bookingId`).
  static const List<RoutePolicyEntry> entries = [
    // Public & pre-auth routes (`/onboarding` removed in Phase 2 Group 2A -> default-deny)
    RoutePolicyEntry(pattern: '/', authRequirement: RouteAuthRequirement.public),
    RoutePolicyEntry(
      pattern: '/splash',
      authRequirement: RouteAuthRequirement.public,
    ),
    RoutePolicyEntry(
      pattern: '/login',
      authRequirement: RouteAuthRequirement.publicUnauthOnly,
    ),
    RoutePolicyEntry(
      pattern: '/forgot-password',
      authRequirement: RouteAuthRequirement.publicUnauthOnly,
    ),
    RoutePolicyEntry(
      pattern: '/reset-password',
      authRequirement: RouteAuthRequirement.publicUnauthOnly,
    ),
    RoutePolicyEntry(
      pattern: '/maintenance',
      authRequirement: RouteAuthRequirement.maintenance,
    ),
    RoutePolicyEntry(
      pattern: '/lock',
      authRequirement: RouteAuthRequirement.sessionLock,
    ),

    // Standalone Occupant portal (client-side OTP guard inside page)
    RoutePolicyEntry(
      pattern: '/occupant',
      authRequirement: RouteAuthRequirement.occupantPortal,
    ),

    // Core authenticated ShellRoute destinations always available for
    // authenticated non-occupant users (so dashboard & logout remain reachable
    // even if live permissions fail to load; sensitive widgets inside remain gated).
    RoutePolicyEntry(
      pattern: '/dashboard',
      authRequirement: RouteAuthRequirement.authenticated,
    ),
    RoutePolicyEntry(
      pattern: '/account',
      authRequirement: RouteAuthRequirement.authenticated,
    ),
    RoutePolicyEntry(
      pattern: '/settings',
      authRequirement: RouteAuthRequirement.authenticated,
    ),
    RoutePolicyEntry(
      pattern: '/edit-profile',
      authRequirement: RouteAuthRequirement.authenticated,
    ),

    // Property & Room Management (fail-closed)
    RoutePolicyEntry(
      pattern: '/properties',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: ['settings.properties'],
      requiresLivePermissions: true,
    ),
    // Room/Bed/Floor Setup Management (`Decision #3`): Owner OR `assets.rooms` edit.
    RoutePolicyEntry(
      pattern: '/properties/:propertyId/rooms',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: ['assets.rooms'],
      requiredAction: PermissionActionType.edit,
      requiresLivePermissions: true,
    ),
    // Legacy `/rooms` redirect -> `/bookings?view=board` (permission-checked first).
    RoutePolicyEntry(
      pattern: '/rooms',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: ['assets.rooms'],
      requiresLivePermissions: true,
    ),
    RoutePolicyEntry(
      pattern: '/rooms/:roomId',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: ['assets.rooms'],
      requiresLivePermissions: true,
    ),

    // Residents & Bookings (fail-closed + query-param view/write-action gates)
    RoutePolicyEntry(
      pattern: '/residents',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: ['assets.occupants'],
      requiresLivePermissions: true,
      queryActionRules: [
        // `/residents?action=admit` redirects to `/bookings/check-in` -> requires `booking.create`.
        RouteQueryActionRule(
          paramName: 'action',
          matchingValues: {'admit'},
          requiredAnyMenuKeys: ['booking'],
          requiredAction: PermissionActionType.create,
        ),
      ],
    ),
    RoutePolicyEntry(
      pattern: '/bookings',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: ['booking', 'assets.rooms', 'assets.occupants'],
      requiresLivePermissions: true,
      queryActionRules: [
        RouteQueryActionRule(
          paramName: 'view',
          matchingValues: {'board'},
          requiredAnyMenuKeys: ['assets.rooms', 'booking'],
          requiredAction: PermissionActionType.view,
        ),
        RouteQueryActionRule(
          paramName: 'view',
          matchingValues: {'list'},
          requiredAnyMenuKeys: ['booking'],
          requiredAction: PermissionActionType.view,
        ),
        RouteQueryActionRule(
          paramName: 'view',
          matchingValues: {'residents'},
          requiredAnyMenuKeys: ['assets.occupants'],
          requiredAction: PermissionActionType.view,
        ),
        RouteQueryActionRule(
          paramName: 'action',
          matchingValues: {'new', 'checkin'},
          requiredAnyMenuKeys: ['booking'],
          requiredAction: PermissionActionType.create,
        ),
        RouteQueryActionRule(
          paramName: 'action',
          matchingValues: {'checkout'},
          requiredAnyMenuKeys: ['booking'],
          requiredAction: PermissionActionType.edit,
        ),
      ],
    ),
    RoutePolicyEntry(
      pattern: '/bookings/check-in',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: ['booking'],
      requiredAction: PermissionActionType.create,
      requiresLivePermissions: true,
      deniedRedirect: '/bookings',
    ),
    RoutePolicyEntry(
      pattern: '/bookings/:bookingId',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: ['booking'],
      requiresLivePermissions: true,
    ),
    RoutePolicyEntry(
      pattern: '/calendar',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: ['booking'],
      requiresLivePermissions: true,
    ),

    // Operations & Notifications (fail-closed)
    RoutePolicyEntry(
      pattern: '/operations',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: [
        'assets.rooms',
        'assets.meals',
        'booking',
        'assets.occupants',
        'settings.taxes',
      ],
      requiresLivePermissions: true,
      queryActionRules: [
        RouteQueryActionRule(
          paramName: 'tab',
          matchingValues: {'tax'},
          requiredAnyMenuKeys: ['settings.taxes'],
          requiredAction: PermissionActionType.view,
        ),
      ],
    ),
    RoutePolicyEntry(
      pattern: '/operations/portfolio',
      authRequirement: RouteAuthRequirement.authenticated,
      ownerOnly: true,
      requiresLivePermissions: true,
    ),
    RoutePolicyEntry(
      pattern: '/operations/payouts',
      authRequirement: RouteAuthRequirement.authenticated,
      ownerOnly: true,
      requiresLivePermissions: true,
    ),
    RoutePolicyEntry(
      pattern: '/operations/ai-insights',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: ['reports'],
      requiresLivePermissions: true,
    ),
    RoutePolicyEntry(
      pattern: '/notifications',
      authRequirement: RouteAuthRequirement.authenticated,
      requiresLivePermissions: true,
    ),

    // Finance & Reports (fail-closed; live RBAC authoritative over ReportRegistry)
    RoutePolicyEntry(
      pattern: '/finance',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: ['assets.payments', 'reports'],
      requiresLivePermissions: true,
      queryActionRules: [
        RouteQueryActionRule(
          paramName: 'tab',
          matchingValues: {'reports'},
          requiredAnyMenuKeys: ['reports'],
          requiredAction: PermissionActionType.view,
        ),
        RouteQueryActionRule(
          paramName: 'tab',
          matchingValues: {'dues', 'expenses'},
          requiredAnyMenuKeys: ['assets.payments'],
          requiredAction: PermissionActionType.view,
        ),
      ],
    ),
    RoutePolicyEntry(
      pattern: '/reports',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: ['reports'],
      requiresLivePermissions: true,
    ),
    RoutePolicyEntry(
      pattern: '/reports/payment-logs',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: ['reports'],
      requiresLivePermissions: true,
      isReportRoute: true,
      deniedRedirect: '/finance',
    ),
    RoutePolicyEntry(
      pattern: '/reports/revenue',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: ['reports'],
      requiresLivePermissions: true,
      isReportRoute: true,
      deniedRedirect: '/finance',
    ),
    RoutePolicyEntry(
      pattern: '/reports/misc-expenses',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: ['reports'],
      requiresLivePermissions: true,
      isReportRoute: true,
      deniedRedirect: '/finance',
    ),
    RoutePolicyEntry(
      pattern: '/reports/outstanding-advance',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: ['reports'],
      requiresLivePermissions: true,
      isReportRoute: true,
      deniedRedirect: '/finance',
    ),
    RoutePolicyEntry(
      pattern: '/reports/active-bookings',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: ['reports'],
      requiresLivePermissions: true,
      isReportRoute: true,
      deniedRedirect: '/finance',
    ),
    RoutePolicyEntry(
      pattern: '/reports/checkin-checkout',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: ['reports'],
      requiresLivePermissions: true,
      isReportRoute: true,
      deniedRedirect: '/finance',
    ),
    RoutePolicyEntry(
      pattern: '/reports/occupants',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: ['reports'],
      requiresLivePermissions: true,
      isReportRoute: true,
      deniedRedirect: '/finance',
    ),
    RoutePolicyEntry(
      pattern: '/reports/security-deposit',
      authRequirement: RouteAuthRequirement.authenticated,
      requiredAnyMenuKeys: ['reports'],
      requiresLivePermissions: true,
      isReportRoute: true,
      deniedRedirect: '/finance',
    ),

    // Staff Management (fail-closed + role + live RBAC checks)
    // Static sub-routes MUST appear before parameterized `/staff/:staffId` siblings.
    RoutePolicyEntry(
      pattern: '/staff',
      authRequirement: RouteAuthRequirement.authenticated,
      allowedRoles: _managementRoles,
      requiredAnyMenuKeys: ['assets.staffs'],
      requiresLivePermissions: true,
    ),
    RoutePolicyEntry(
      pattern: '/staff/new',
      authRequirement: RouteAuthRequirement.authenticated,
      allowedRoles: _managementRoles,
      requiredAnyMenuKeys: ['assets.staffs'],
      requiredAction: PermissionActionType.create,
      requiresLivePermissions: true,
    ),
    RoutePolicyEntry(
      pattern: '/staff/add',
      authRequirement: RouteAuthRequirement.authenticated,
      allowedRoles: _managementRoles,
      requiredAnyMenuKeys: ['assets.staffs'],
      requiredAction: PermissionActionType.create,
      requiresLivePermissions: true,
    ),
    RoutePolicyEntry(
      pattern: '/staff/tasks',
      authRequirement: RouteAuthRequirement.authenticated,
      requiresLivePermissions: true,
    ),
    RoutePolicyEntry(
      pattern: '/staff/salary',
      authRequirement: RouteAuthRequirement.authenticated,
      allowedRoles: _salaryViewRoles,
      requiredAnyMenuKeys: ['assets.staffs', 'assets.payments'],
      requiresLivePermissions: true,
    ),
    // Legacy non-parameterized staff routes (redirected in app_router.dart)
    RoutePolicyEntry(
      pattern: '/staff/details',
      authRequirement: RouteAuthRequirement.authenticated,
      allowedRoles: _managementRoles,
      requiredAnyMenuKeys: ['assets.staffs'],
      requiresLivePermissions: true,
    ),
    RoutePolicyEntry(
      pattern: '/staff/attendance',
      authRequirement: RouteAuthRequirement.authenticated,
      allowedRoles: _managementRoles,
      requiredAnyMenuKeys: ['assets.staffs'],
      requiresLivePermissions: true,
    ),
    RoutePolicyEntry(
      pattern: '/staff/permissions',
      authRequirement: RouteAuthRequirement.authenticated,
      allowedRoles: _managementRoles,
      requiredAnyMenuKeys: ['assets.staffs'],
      requiresLivePermissions: true,
    ),
    // Canonical parameterized staff routes (`BUG-22`)
    RoutePolicyEntry(
      pattern: '/staff/:staffId',
      authRequirement: RouteAuthRequirement.authenticated,
      allowedRoles: _managementRoles,
      requiredAnyMenuKeys: ['assets.staffs'],
      requiresLivePermissions: true,
    ),
    RoutePolicyEntry(
      pattern: '/staff/:staffId/edit',
      authRequirement: RouteAuthRequirement.authenticated,
      allowedRoles: _managementRoles,
      requiredAnyMenuKeys: ['assets.staffs'],
      requiredAction: PermissionActionType.edit,
      requiresLivePermissions: true,
    ),
    RoutePolicyEntry(
      pattern: '/staff/:staffId/attendance',
      authRequirement: RouteAuthRequirement.authenticated,
      requiresLivePermissions: true,
    ),
    RoutePolicyEntry(
      pattern: '/staff/:staffId/permissions',
      authRequirement: RouteAuthRequirement.authenticated,
      allowedRoles: _managementRoles,
      requiredAnyMenuKeys: ['assets.staffs'],
      requiresLivePermissions: true,
    ),
    RoutePolicyEntry(
      pattern: '/staff/:staffId/salary',
      authRequirement: RouteAuthRequirement.authenticated,
      allowedRoles: _salaryViewRoles,
      requiredAnyMenuKeys: ['assets.staffs', 'assets.payments'],
      requiresLivePermissions: true,
    ),
    RoutePolicyEntry(
      pattern: '/staff/:staffId/tasks',
      authRequirement: RouteAuthRequirement.authenticated,
      requiresLivePermissions: true,
    ),
  ];

  /// Finds the matching policy entry for [location], or `null` if unregistered.
  static RoutePolicyEntry? match(String location) {
    for (final entry in entries) {
      if (entry.matchesPath(location)) {
        return entry;
      }
    }
    return null;
  }

  /// Evaluates whether [uri] is allowed given [authState], [permissionsAsync],
  /// [activeRole], and optional route [extra].
  ///
  /// Strictly DEFAULT-DENY:
  /// - Any non-[AuthStatus.authenticated] state (including [AuthStatus.awaitingBiometric]
  ///   and [AuthStatus.sessionLocked]) is blocked from every protected route.
  /// - Unknown routes not listed in [entries] are denied.
  /// - Routes with [RoutePolicyEntry.requiresLivePermissions] fail CLOSED when
  ///   [permissionsAsync] is loading, errored, or resolved to `null`.
  static RouteAccessDecision evaluate({
    required Uri uri,
    required AuthState authState,
    required AsyncValue<UserPermissionsSummary?> permissionsAsync,
    required RoleType activeRole,
    Object? extra,
  }) {
    final path = RoutePolicyEntry._normalizePath(uri.path);
    final entry = match(path);

    // 1. Maintenance overrides everything except `/maintenance`.
    if (authState.status == AuthStatus.maintenance) {
      if (entry?.authRequirement == RouteAuthRequirement.maintenance) {
        return const RouteAccessDecision.allow();
      }
      return const RouteAccessDecision.redirect(
        '/maintenance',
        reason: 'Application is in maintenance mode.',
      );
    }

    // 2. Session lock (`SEC-11`) blocks EVERY route except `/lock`.
    if (authState.status == AuthStatus.sessionLocked) {
      if (path == '/lock') {
        return const RouteAccessDecision.allow();
      }
      return const RouteAccessDecision.redirect(
        '/lock',
        reason: 'Session locked due to inactivity.',
      );
    }

    // 2b. Cold-start biometric gate blocks every ShellRoute, standalone
    // protected route, and `/occupant`.
    if (authState.status == AuthStatus.awaitingBiometric) {
      if (path == '/login' || path == '/lock' || path == '/splash') {
        return const RouteAccessDecision.allow();
      }
      return const RouteAccessDecision.redirect(
        '/login',
        reason: 'Biometric unlock required.',
      );
    }

    // 3. Active login/biometric/logout submission state: stay on `/login`, `/lock`, or `/splash`.
    if (authState.status == AuthStatus.loading) {
      if (path == '/login' || path == '/lock' || path == '/splash') {
        return const RouteAccessDecision.allow();
      }
      return const RouteAccessDecision.redirect(
        '/login',
        reason: 'Authentication in progress.',
      );
    }

    // 4. Unauthenticated / expired session.
    if (authState.status == AuthStatus.unauthenticated ||
        authState.status == AuthStatus.sessionExpired) {
      if (entry == null) {
        return const RouteAccessDecision.redirect(
          '/login',
          reason: 'Unknown route denied for unauthenticated user.',
        );
      }
      if (entry.authRequirement == RouteAuthRequirement.public ||
          entry.authRequirement == RouteAuthRequirement.publicUnauthOnly ||
          entry.authRequirement == RouteAuthRequirement.occupantPortal) {
        return const RouteAccessDecision.allow();
      }
      return const RouteAccessDecision.redirect(
        '/login',
        reason: 'Authentication required.',
      );
    }

    // 5. All other non-authenticated startup/sync states (`initial`, `checkingStorage`,
    // `checkingWorkspace`, `checkingConnectivity`, `waitingForInternet`,
    // `checkingToken`, `refreshingToken`, `restoringWorkspace`, `synchronizing`).
    if (authState.status != AuthStatus.authenticated) {
      if (path == '/' || path == '/splash') {
        return const RouteAccessDecision.allow();
      }
      return const RouteAccessDecision.redirect(
        '/splash',
        reason: 'Session verification in progress.',
      );
    }

    // 6. Authenticated session.
    final isOccupantRole =
        authState.user.role.trim().toLowerCase() == 'occupant';

    if (isOccupantRole) {
      if (entry?.authRequirement == RouteAuthRequirement.occupantPortal) {
        return const RouteAccessDecision.allow();
      }
      return const RouteAccessDecision.redirect(
        '/occupant',
        reason: 'Occupant accounts are isolated to the Occupant portal.',
      );
    }

    // Unknown route -> DEFAULT DENY.
    if (entry == null) {
      return const RouteAccessDecision.redirect(
        '/dashboard',
        reason: 'Unknown route denied by default-deny route policy.',
      );
    }

    // Authenticated admin/staff should not stay on pre-auth/splash/maintenance/lock routes.
    if (entry.authRequirement == RouteAuthRequirement.public ||
        entry.authRequirement == RouteAuthRequirement.publicUnauthOnly ||
        entry.authRequirement == RouteAuthRequirement.maintenance ||
        entry.authRequirement == RouteAuthRequirement.sessionLock) {
      return const RouteAccessDecision.redirect('/dashboard');
    }

    // Non-occupant authenticated user hitting `/occupant` is allowed into the
    // read-only/OTP-guarded portal shell (mutations remain blocked without
    // verified occupant role).
    if (entry.authRequirement == RouteAuthRequirement.occupantPortal) {
      return const RouteAccessDecision.allow();
    }

    // 7. Authenticated Admin / Staff route permission enforcement.
    if (!entry.requiresLivePermissions) {
      if (entry.allowedRoles.isNotEmpty &&
          !entry.allowedRoles.contains(activeRole)) {
        return RouteAccessDecision.redirect(
          entry.deniedRedirect,
          reason: 'Role ${activeRole.name} is not allowed on $path.',
        );
      }
      return const RouteAccessDecision.allow();
    }

    // Fail CLOSED while permissions load (including during property switches)
    // or on error (`SEC-05`).
    if (permissionsAsync.isLoading) {
      return const RouteAccessDecision.checkingAccess();
    }
    if (permissionsAsync.hasError) {
      return const RouteAccessDecision.accessDenied(
        reason:
            'Unable to verify your access permissions right now. Please retry.',
        canRetry: true,
      );
    }

    final livePerms = permissionsAsync.valueOrNull;
    if (livePerms == null) {
      return const RouteAccessDecision.accessDenied(
        reason: 'Access permissions could not be verified.',
        canRetry: true,
      );
    }

    // Owner-only routes (e.g. `/operations/payouts`, `/operations/portfolio`).
    if (entry.ownerOnly && !livePerms.isOwner) {
      return RouteAccessDecision.redirect(
        entry.deniedRedirect,
        reason: 'Owner access is required for $path.',
      );
    }

    final int? authenticatedStaffId =
        (livePerms.staffId != null && livePerms.staffId! > 0)
        ? livePerms.staffId
        : ((authState.user.staffId != null && authState.user.staffId! > 0)
              ? authState.user.staffId
              : null);

    int? parsePositiveSegment(int index) {
      final segs = path.split('/').where((s) => s.isNotEmpty).toList();
      if (index >= segs.length) return null;
      final parsed = int.tryParse(segs[index]);
      return (parsed != null && parsed > 0) ? parsed : null;
    }

    // Validate `:propertyId` on Room Management route `/properties/:propertyId/rooms`.
    if (entry.pattern == '/properties/:propertyId/rooms') {
      final propId = parsePositiveSegment(1);
      if (propId == null) {
        return const RouteAccessDecision.redirect(
          '/properties',
          reason: 'Invalid property identifier in rooms management route.',
        );
      }
    }

    // Staff-specific route checks (path-param validation, self-access isolation,
    // salary & task scoping).
    if (entry.pattern == '/staff/tasks') {
      final extraStaff = extra as StaffMember?;
      final targetStaffId = (extraStaff != null && extraStaff.staffId > 0)
          ? extraStaff.staffId
          : null;
      final hasTaskPerm =
          livePerms.isOwner ||
          livePerms.hasMenuPermission('assets.staffs') ||
          livePerms.hasMenuPermission('assets.rooms');
      if (!hasTaskPerm) {
        return const RouteAccessDecision.redirect(
          '/dashboard',
          reason: 'Live RBAC lacks staff/rooms permission for tasks.',
        );
      }
      if (!PermissionPolicy.canAccessStaffTasks(
        activeRole,
        targetStaffId: targetStaffId,
        authenticatedStaffId: authenticatedStaffId,
      )) {
        // If a task-eligible staff user has a verified linked `staffId`,
        // redirect cleanly to their personal task path `/staff/:staffId/tasks`.
        if (PermissionPolicy.isPersonalTaskEligibleRole(activeRole) &&
            authenticatedStaffId != null) {
          return RouteAccessDecision.redirect(
            '/staff/$authenticatedStaffId/tasks',
            reason: 'Redirecting staff member to personal task list.',
          );
        }
        return const RouteAccessDecision.redirect(
          '/dashboard',
          reason: 'Staff task access denied for role.',
        );
      }
    } else if (entry.pattern == '/staff/:staffId/tasks') {
      final pathStaffId = parsePositiveSegment(1);
      final hasTaskPerm =
          livePerms.isOwner ||
          livePerms.hasMenuPermission('assets.staffs') ||
          livePerms.hasMenuPermission('assets.rooms');
      if (pathStaffId == null) {
        final fallbackTarget =
            hasTaskPerm && PermissionPolicy.isManagementRole(activeRole)
            ? '/staff/tasks'
            : '/dashboard';
        return RouteAccessDecision.redirect(
          fallbackTarget,
          reason: 'Invalid staff identifier in tasks route.',
        );
      }
      if (!hasTaskPerm ||
          !PermissionPolicy.canAccessStaffTasks(
            activeRole,
            targetStaffId: pathStaffId,
            authenticatedStaffId: authenticatedStaffId,
          )) {
        return RouteAccessDecision.redirect(
          '/dashboard',
          reason: 'Staff task access denied for target #$pathStaffId.',
        );
      }
    } else if (entry.pattern == '/staff/:staffId/attendance') {
      final pathStaffId = parsePositiveSegment(1);
      final isManagementAllowed =
          (livePerms.isOwner || _managementRoles.contains(activeRole)) &&
          (livePerms.isOwner || livePerms.hasMenuPermission('assets.staffs'));
      if (pathStaffId == null) {
        return RouteAccessDecision.redirect(
          isManagementAllowed ? '/staff' : '/dashboard',
          reason: 'Invalid staff identifier in attendance route.',
        );
      }
      final isSelfAllowed =
          authenticatedStaffId != null && authenticatedStaffId == pathStaffId;
      if (!isManagementAllowed && !isSelfAllowed) {
        return RouteAccessDecision.redirect(
          '/dashboard',
          reason: 'Staff attendance access denied for target #$pathStaffId.',
        );
      }
    } else if (entry.pattern == '/staff/salary') {
      final hasRole =
          livePerms.isOwner || PermissionPolicy.canViewStaffSalary(activeRole);
      final hasLivePerm =
          livePerms.isOwner ||
          livePerms.hasMenuPermission('assets.staffs') ||
          livePerms.hasMenuPermission('assets.payments');
      if (!hasRole || !hasLivePerm) {
        final canSeeDirectory =
            PermissionPolicy.canAccessStaffDirectory(activeRole) &&
            (livePerms.isOwner ||
                livePerms.hasMenuPermission('assets.staffs'));
        return RouteAccessDecision.redirect(
          canSeeDirectory ? '/staff' : '/dashboard',
          reason: 'Property payroll access denied.',
        );
      }
    } else if (entry.pattern == '/staff/:staffId/salary') {
      final pathStaffId = parsePositiveSegment(1);
      final hasRoleAndMember = PermissionPolicy.canAccessStaffSalaryForMember(
        activeRole,
        staffId: pathStaffId,
      );
      final hasLivePerm =
          livePerms.isOwner ||
          livePerms.hasMenuPermission('assets.staffs') ||
          livePerms.hasMenuPermission('assets.payments');
      if (!hasRoleAndMember || !hasLivePerm) {
        final canSeeDirectory =
            PermissionPolicy.canAccessStaffDirectory(activeRole) &&
            (livePerms.isOwner ||
                livePerms.hasMenuPermission('assets.staffs'));
        return RouteAccessDecision.redirect(
          canSeeDirectory ? '/staff' : '/dashboard',
          reason: 'Staff salary access denied.',
        );
      }
    } else if (entry.pattern == '/staff/:staffId' ||
        entry.pattern == '/staff/:staffId/edit' ||
        entry.pattern == '/staff/:staffId/permissions') {
      if (!livePerms.isOwner && !entry.allowedRoles.contains(activeRole)) {
        return RouteAccessDecision.redirect(
          entry.deniedRedirect,
          reason: 'Role ${activeRole.name} is not permitted on $path.',
        );
      }
      final pathStaffId = parsePositiveSegment(1);
      if (pathStaffId == null) {
        final canSeeDirectory =
            livePerms.isOwner || livePerms.hasMenuPermission('assets.staffs');
        return RouteAccessDecision.redirect(
          canSeeDirectory ? '/staff' : '/dashboard',
          reason: 'Invalid staff identifier in route.',
        );
      }
    } else if (entry.allowedRoles.isNotEmpty &&
        !livePerms.isOwner &&
        !entry.allowedRoles.contains(activeRole)) {
      return RouteAccessDecision.redirect(
        entry.deniedRedirect,
        reason: 'Role ${activeRole.name} is not permitted on $path.',
      );
    }

    // Authoritative report route enforcement (live RBAC cannot be overridden by defaults).
    if (entry.isReportRoute) {
      final allowedReport = ReportRegistry.canAccessRoute(
        path,
        activeRole,
        livePermissions: livePerms,
        requireLivePermissions: true,
      );
      if (!allowedReport) {
        // Redirect to `/finance` only if the user can actually access `/finance`;
        // otherwise bounce straight to `/dashboard` to avoid redirect loops.
        final canAccessFinance =
            livePerms.isOwner ||
            livePerms.hasMenuPermission('assets.payments') ||
            livePerms.hasMenuPermission('reports');
        return RouteAccessDecision.redirect(
          canAccessFinance ? '/finance' : '/dashboard',
          reason: 'Report route $path denied by live RBAC.',
        );
      }
    } else if (entry.pattern == '/reports' &&
        !livePerms.isOwner &&
        !livePerms.hasMenuPermission('reports')) {
      final canAccessFinance = livePerms.hasMenuPermission('assets.payments');
      return RouteAccessDecision.redirect(
        canAccessFinance ? '/finance' : '/dashboard',
        reason: 'Missing reports permission for /reports.',
      );
    } else if (entry.requiredAnyMenuKeys.isNotEmpty && !livePerms.isOwner) {
      final permitted = entry.requiredAnyMenuKeys.any(
        (key) => livePerms.hasMenuPermission(key, action: entry.requiredAction),
      );
      if (!permitted) {
        return RouteAccessDecision.redirect(
          entry.deniedRedirect,
          reason: 'Missing required permission for $path.',
        );
      }
    }

    // 8. Query-parameter deep-link view & action gating (e.g. `?view=board|list|residents`,
    // `?action=admit`, `?action=checkout`, `?action=new`, `?tab=tax|reports|dues`).
    if (uri.queryParameters.isNotEmpty) {
      if (entry.queryActionRules.isNotEmpty) {
        for (final rule in entry.queryActionRules) {
          if (rule.matches(uri.queryParameters) &&
              !rule.isAuthorized(livePerms)) {
            if (path == '/bookings' && rule.paramName == 'view') {
              if (livePerms.hasMenuPermission('booking')) {
                return const RouteAccessDecision.redirect(
                  '/bookings?view=list',
                  reason: 'Unauthorized /bookings view; falling back to list.',
                );
              }
              if (livePerms.hasMenuPermission('assets.rooms')) {
                return const RouteAccessDecision.redirect(
                  '/bookings?view=board',
                  reason: 'Unauthorized /bookings view; falling back to board.',
                );
              }
              if (livePerms.hasMenuPermission('assets.occupants')) {
                return const RouteAccessDecision.redirect(
                  '/bookings?view=residents',
                  reason:
                      'Unauthorized /bookings view; falling back to residents.',
                );
              }
              return const RouteAccessDecision.redirect(
                '/dashboard',
                reason: 'Unauthorized /bookings view.',
              );
            }
            return RouteAccessDecision.redirect(
              path,
              reason:
                  'Unauthorized query action "${rule.paramName}=${uri.queryParameters[rule.paramName]}" on $path.',
            );
          }
        }
      }
      // `/bookings?roomId=...` or `?bedId=...` without `action=checkout` and
      // without `view=board` triggers the check-in wizard; require `booking.create`.
      if (path == '/bookings') {
        final action = (uri.queryParameters['action'] ?? '').trim().toLowerCase();
        final view = (uri.queryParameters['view'] ?? '').trim().toLowerCase();
        final hasUnitTarget =
            (uri.queryParameters['roomId'] ?? '').trim().isNotEmpty ||
            (uri.queryParameters['bedId'] ?? '').trim().isNotEmpty;
        if (hasUnitTarget &&
            action != 'checkout' &&
            view != 'board' &&
            !livePerms.isOwner &&
            !livePerms.hasMenuPermission(
              'booking',
              action: PermissionActionType.create,
            )) {
          return const RouteAccessDecision.redirect(
            '/bookings',
            reason: 'Unauthorized implicit check-in deep link on /bookings.',
          );
        }
      }
    }

    // Staff without `booking` view (e.g. rooms-only Housekeeping or
    // occupants-only staff) must land strictly on their authorized `/bookings`
    // view segment — never fall through to the chronological Bookings List
    // even when query params like `?filter=arrivals` are supplied.
    if (path == '/bookings' &&
        !livePerms.isOwner &&
        !livePerms.hasMenuPermission('booking')) {
      final view = (uri.queryParameters['view'] ?? '').trim().toLowerCase();
      if (view == 'board' && livePerms.hasMenuPermission('assets.rooms')) {
        return const RouteAccessDecision.allow();
      }
      if (view == 'residents' &&
          livePerms.hasMenuPermission('assets.occupants')) {
        return const RouteAccessDecision.allow();
      }
      if (livePerms.hasMenuPermission('assets.rooms')) {
        return const RouteAccessDecision.redirect(
          '/bookings?view=board',
          reason: 'Scoping rooms-only staff to live Board segment.',
        );
      }
      if (livePerms.hasMenuPermission('assets.occupants')) {
        return const RouteAccessDecision.redirect(
          '/bookings?view=residents',
          reason: 'Scoping occupants-only staff to Residents segment.',
        );
      }
      return const RouteAccessDecision.redirect(
        '/dashboard',
        reason: 'Missing booking permission.',
      );
    }

    return const RouteAccessDecision.allow();
  }
}
