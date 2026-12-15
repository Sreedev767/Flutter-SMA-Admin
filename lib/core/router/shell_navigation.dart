import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/authentication/application/auth_state.dart';
import '../../features/authentication/domain/entities/user_model.dart';
import '../adaptive/domain/entities/adaptive_enums.dart';
import '../adaptive/domain/policies/permission_policy.dart';
import '../design_system/design_system.dart';
import '../security/permissions/user_permissions_model.dart';
import 'route_policy.dart';

/// Declarative shell navigation item whose visibility is guaranteed by
/// [RoutePolicy.evaluate] (`Group 2B`).
class ShellNavItem {
  final String id;
  final String label;
  final String route;
  final IconData icon;
  final IconData activeIcon;
  final List<String> extraMatchPrefixes;

  const ShellNavItem({
    required this.id,
    required this.label,
    required this.route,
    required this.icon,
    required this.activeIcon,
    this.extraMatchPrefixes = const [],
  });

  Uri get uri => Uri.parse(route);
}

/// Permission-filtered quick action displayed in the center `(+)` sheet.
class ShellQuickAction {
  final String id;
  final String label;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final String route;

  const ShellQuickAction({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.route,
  });
}

/// Complete Web/Desktop sidebar specification (`width >= 840px`).
class ShellSidebarSpec {
  final List<ShellNavItem> workspaceItems;
  final List<ShellNavItem> ownerSuiteItems;
  final ShellNavItem? accountItem;

  const ShellSidebarSpec({
    required this.workspaceItems,
    required this.ownerSuiteItems,
    required this.accountItem,
  });

  List<ShellNavItem> get allItems => [
    ...workspaceItems,
    ...ownerSuiteItems,
    ?accountItem,
  ];
}

@immutable
class _ShellNavCacheKey {
  final AuthStatus authStatus;
  final UserModel user;
  final bool permsLoading;
  final bool permsHasError;
  final UserPermissionsSummary? perms;
  final RoleType activeRole;
  final PropertyType? propertyType;

  const _ShellNavCacheKey({
    required this.authStatus,
    required this.user,
    required this.permsLoading,
    required this.permsHasError,
    required this.perms,
    required this.activeRole,
    this.propertyType,
  });

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is _ShellNavCacheKey &&
            other.authStatus == authStatus &&
            other.user == user &&
            other.permsLoading == permsLoading &&
            other.permsHasError == permsHasError &&
            other.perms == perms &&
            other.activeRole == activeRole &&
            other.propertyType == propertyType);
  }

  @override
  int get hashCode => Object.hash(
    authStatus,
    user,
    permsLoading,
    permsHasError,
    perms,
    activeRole,
    propertyType,
  );
}

/// Single source of truth for Mobile Bottom Bar, Center `(+)` Quick-Action Sheet,
/// Web Desktop Sidebar, and Staff `"My Today"` shortcuts.
///
/// Every item returned by this class is filtered directly through
/// [RoutePolicy.evaluate] so no visible entry point can ever lead to a denied
/// route or dead tab, and memoized per `(auth, permissions, role, propertyType,
/// uri)` tuple (`P1-4`) to avoid ~17–20 synchronous `RoutePolicy` scans per build.
class ShellNavigation {
  ShellNavigation._();

  static const int maxStaffBottomTabs = 4;

  static int _routePolicyEvalCount = 0;

  @visibleForTesting
  static int get routePolicyEvaluationCount => _routePolicyEvalCount;

  static _ShellNavCacheKey? _bottomTabsKey;
  static List<ShellNavItem>? _bottomTabsCache;

  static _ShellNavCacheKey? _quickActionsKey;
  static List<ShellQuickAction>? _quickActionsCache;

  static _ShellNavCacheKey? _sidebarKey;
  static ShellSidebarSpec? _sidebarCache;

  static _ShellNavCacheKey? _staffPropertyShortcutsKey;
  static List<ShellQuickAction>? _staffPropertyShortcutsCache;

  static _ShellNavCacheKey? _staffSelfShortcutsKey;
  static List<ShellQuickAction>? _staffSelfShortcutsCache;

  static String? _lastActiveUriKey;
  static List<ShellNavItem>? _lastActiveItemsRef;
  static String? _lastActiveItemId;

  @visibleForTesting
  static void resetCacheForTesting() {
    _routePolicyEvalCount = 0;
    _bottomTabsKey = null;
    _bottomTabsCache = null;
    _quickActionsKey = null;
    _quickActionsCache = null;
    _sidebarKey = null;
    _sidebarCache = null;
    _staffPropertyShortcutsKey = null;
    _staffPropertyShortcutsCache = null;
    _staffSelfShortcutsKey = null;
    _staffSelfShortcutsCache = null;
    _lastActiveUriKey = null;
    _lastActiveItemsRef = null;
    _lastActiveItemId = null;
  }

  static _ShellNavCacheKey _cacheKey({
    required AuthState authState,
    required AsyncValue<UserPermissionsSummary?> permissionsAsync,
    required RoleType activeRole,
    PropertyType? propertyType,
  }) {
    return _ShellNavCacheKey(
      authStatus: authState.status,
      user: authState.user,
      permsLoading: permissionsAsync.isLoading,
      permsHasError: permissionsAsync.hasError,
      perms: permissionsAsync.valueOrNull,
      activeRole: activeRole,
      propertyType: propertyType,
    );
  }

  static String bookingsTabLabel(PropertyType propertyType) {
    return propertyType.usesBedLevelOccupancy ? 'Bookings' : 'Stays';
  }

  static String boardArchetypeLabel(PropertyType propertyType) {
    return switch (propertyType) {
      PropertyType.hostel => 'Beds Board',
      PropertyType.hotel => 'Rooms Board',
      PropertyType.stay => 'Units Board',
    };
  }

  /// Resolves the verified nullable `staffId` from live permissions or auth user.
  /// Strictly `null` when unlinked — never falls back to `userId`.
  static int? resolveStaffId({
    required AuthState authState,
    required AsyncValue<UserPermissionsSummary?> permissionsAsync,
  }) {
    final permsStaffId = permissionsAsync.valueOrNull?.staffId;
    if (permsStaffId != null && permsStaffId > 0) return permsStaffId;
    final userStaffId = authState.user.staffId;
    if (userStaffId != null && userStaffId > 0) return userStaffId;
    return null;
  }

  /// Authoritative check delegating directly to [RoutePolicy.evaluate].
  static bool isRouteAllowed({
    required String route,
    required AuthState authState,
    required AsyncValue<UserPermissionsSummary?> permissionsAsync,
    required RoleType activeRole,
  }) {
    _routePolicyEvalCount++;
    final decision = RoutePolicy.evaluate(
      uri: Uri.parse(route),
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
    );
    return decision.kind == RouteAccessKind.allow;
  }

  static String? _resolveCanonicalBookingsRoute({
    required AuthState authState,
    required AsyncValue<UserPermissionsSummary?> permissionsAsync,
    required RoleType activeRole,
  }) {
    for (final candidate in const [
      '/bookings',
      '/bookings?view=board',
      '/bookings?view=residents',
    ]) {
      if (isRouteAllowed(
        route: candidate,
        authState: authState,
        permissionsAsync: permissionsAsync,
        activeRole: activeRole,
      )) {
        return candidate;
      }
    }
    return null;
  }

  static List<ShellNavItem> _filterAllowed({
    required List<ShellNavItem> candidates,
    required AuthState authState,
    required AsyncValue<UserPermissionsSummary?> permissionsAsync,
    required RoleType activeRole,
  }) {
    return candidates
        .where(
          (item) => isRouteAllowed(
            route: item.route,
            authState: authState,
            permissionsAsync: permissionsAsync,
            activeRole: activeRole,
          ),
        )
        .toList(growable: false);
  }

  /// Builds the role-adapted Mobile Bottom Bar tabs (excluding the center `+` button).
  ///
  /// - **Owner / Admin / Manager (`Decision #1`):**
  ///   `Home | Bookings (Stays) | (+) | Finance | Ops`
  ///   (Room Management is NEVER in the bottom bar; `Finance` prunes cleanly
  ///   if a Manager lacks both `assets.payments` and `reports`).
  /// - **Housekeeping (`Decision #4` + unlinked-staff constraint):**
  ///   `My Today | Ops` when `resolvedStaffId == null`;
  ///   `My Today | Tasks | Ops` when `resolvedStaffId != null`.
  /// - **Front Desk (`Decision #4`):**
  ///   `My Today | Bookings (Stays) | Dues`.
  /// - **Other Staff roles:** dynamically pruned from `RoutePolicy`, max 4 tabs.
  static List<ShellNavItem> buildBottomTabs({
    required AuthState authState,
    required AsyncValue<UserPermissionsSummary?> permissionsAsync,
    required RoleType activeRole,
    required PropertyType propertyType,
  }) {
    final key = _cacheKey(
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
      propertyType: propertyType,
    );
    if (_bottomTabsKey == key && _bottomTabsCache != null) {
      return _bottomTabsCache!;
    }
    final computed = List<ShellNavItem>.unmodifiable(
      _computeBottomTabs(
        authState: authState,
        permissionsAsync: permissionsAsync,
        activeRole: activeRole,
        propertyType: propertyType,
      ),
    );
    _bottomTabsKey = key;
    _bottomTabsCache = computed;
    return computed;
  }

  static List<ShellNavItem> _computeBottomTabs({
    required AuthState authState,
    required AsyncValue<UserPermissionsSummary?> permissionsAsync,
    required RoleType activeRole,
    required PropertyType propertyType,
  }) {
    final perms = permissionsAsync.valueOrNull;
    final isOwnerOrManagement =
        (perms?.isOwner ?? false) || PermissionPolicy.isManagementRole(activeRole);
    final staffId = resolveStaffId(
      authState: authState,
      permissionsAsync: permissionsAsync,
    );
    final bookingsRoute = _resolveCanonicalBookingsRoute(
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
    );
    final bookingsLabel = bookingsTabLabel(propertyType);

    if (isOwnerOrManagement) {
      final candidates = <ShellNavItem>[
        const ShellNavItem(
          id: 'home',
          label: 'Home',
          route: '/dashboard',
          icon: CupertinoIcons.square_grid_2x2,
          activeIcon: CupertinoIcons.square_grid_2x2_fill,
        ),
        if (bookingsRoute != null)
          ShellNavItem(
            id: 'bookings',
            label: bookingsLabel,
            route: bookingsRoute,
            icon: CupertinoIcons.calendar,
            activeIcon: CupertinoIcons.calendar_today,
            extraMatchPrefixes: const [
              '/bookings',
              '/residents',
              '/rooms',
              '/calendar',
            ],
          ),
        const ShellNavItem(
          id: 'finance',
          label: 'Finance',
          route: '/finance',
          icon: CupertinoIcons.creditcard,
          activeIcon: CupertinoIcons.creditcard_fill,
          extraMatchPrefixes: ['/reports'],
        ),
        const ShellNavItem(
          id: 'ops',
          label: 'Ops',
          route: '/operations',
          icon: CupertinoIcons.doc_checkmark,
          activeIcon: CupertinoIcons.doc_checkmark_fill,
          extraMatchPrefixes: ['/notifications'],
        ),
      ];
      return _filterAllowed(
        candidates: candidates,
        authState: authState,
        permissionsAsync: permissionsAsync,
        activeRole: activeRole,
      );
    }

    // Operational Staff bars (max 4 tabs, zero dead tabs).
    const myTodayTab = ShellNavItem(
      id: 'home',
      label: 'My Today',
      route: '/dashboard',
      icon: CupertinoIcons.sun_max,
      activeIcon: CupertinoIcons.sun_max_fill,
    );

    if (activeRole == RoleType.housekeeping) {
      final candidates = <ShellNavItem>[
        myTodayTab,
        if (staffId != null)
          ShellNavItem(
            id: 'tasks',
            label: 'Tasks',
            route: '/staff/$staffId/tasks',
            icon: CupertinoIcons.checkmark_circle,
            activeIcon: CupertinoIcons.checkmark_circle_fill,
            extraMatchPrefixes: const ['/staff'],
          ),
        const ShellNavItem(
          id: 'ops',
          label: 'Ops',
          route: '/operations?tab=housekeeping',
          icon: CupertinoIcons.sparkles,
          activeIcon: CupertinoIcons.sparkles,
          extraMatchPrefixes: ['/operations', '/notifications'],
        ),
      ];
      return _filterAllowed(
        candidates: candidates,
        authState: authState,
        permissionsAsync: permissionsAsync,
        activeRole: activeRole,
      ).take(maxStaffBottomTabs).toList(growable: false);
    }

    if (activeRole == RoleType.receptionist) {
      final candidates = <ShellNavItem>[
        myTodayTab,
        if (bookingsRoute != null)
          ShellNavItem(
            id: 'bookings',
            label: bookingsLabel,
            route: bookingsRoute,
            icon: CupertinoIcons.calendar,
            activeIcon: CupertinoIcons.calendar_today,
            extraMatchPrefixes: const [
              '/bookings',
              '/residents',
              '/rooms',
              '/calendar',
            ],
          ),
        const ShellNavItem(
          id: 'dues',
          label: 'Dues',
          route: '/finance?tab=dues',
          icon: CupertinoIcons.money_dollar_circle,
          activeIcon: CupertinoIcons.money_dollar_circle_fill,
          extraMatchPrefixes: ['/finance', '/reports'],
        ),
      ];
      return _filterAllowed(
        candidates: candidates,
        authState: authState,
        permissionsAsync: permissionsAsync,
        activeRole: activeRole,
      ).take(maxStaffBottomTabs).toList(growable: false);
    }

    if (activeRole == RoleType.accountant) {
      final candidates = <ShellNavItem>[
        myTodayTab,
        const ShellNavItem(
          id: 'finance',
          label: 'Finance',
          route: '/finance',
          icon: CupertinoIcons.creditcard,
          activeIcon: CupertinoIcons.creditcard_fill,
        ),
        const ShellNavItem(
          id: 'reports',
          label: 'Reports',
          route: '/finance?tab=reports',
          icon: CupertinoIcons.chart_bar,
          activeIcon: CupertinoIcons.chart_bar_fill,
          extraMatchPrefixes: ['/reports'],
        ),
        const ShellNavItem(
          id: 'payroll',
          label: 'Payroll',
          route: '/staff/salary',
          icon: CupertinoIcons.person_2,
          activeIcon: CupertinoIcons.person_2_fill,
          extraMatchPrefixes: ['/staff'],
        ),
      ];
      return _filterAllowed(
        candidates: candidates,
        authState: authState,
        permissionsAsync: permissionsAsync,
        activeRole: activeRole,
      ).take(maxStaffBottomTabs).toList(growable: false);
    }

    if (activeRole == RoleType.foodManager) {
      final candidates = <ShellNavItem>[
        myTodayTab,
        const ShellNavItem(
          id: 'ops',
          label: 'Kitchen',
          route: '/operations?tab=kitchen',
          icon: CupertinoIcons.cart,
          activeIcon: CupertinoIcons.cart_fill,
          extraMatchPrefixes: ['/operations'],
        ),
        if (bookingsRoute != null)
          ShellNavItem(
            id: 'bookings',
            label: bookingsLabel,
            route: bookingsRoute,
            icon: CupertinoIcons.calendar,
            activeIcon: CupertinoIcons.calendar_today,
            extraMatchPrefixes: const ['/bookings', '/residents', '/rooms'],
          ),
      ];
      return _filterAllowed(
        candidates: candidates,
        authState: authState,
        permissionsAsync: permissionsAsync,
        activeRole: activeRole,
      ).take(maxStaffBottomTabs).toList(growable: false);
    }

    // Generic Staff / Security dynamic bar (max 4 tabs).
    final genericCandidates = <ShellNavItem>[
      myTodayTab,
      if (bookingsRoute != null)
        ShellNavItem(
          id: 'bookings',
          label: bookingsRoute == '/bookings?view=board'
              ? boardArchetypeLabel(propertyType)
              : bookingsLabel,
          route: bookingsRoute,
          icon: CupertinoIcons.calendar,
          activeIcon: CupertinoIcons.calendar_today,
          extraMatchPrefixes: const ['/bookings', '/residents', '/rooms'],
        ),
      if (staffId != null)
        ShellNavItem(
          id: 'tasks',
          label: 'Tasks',
          route: '/staff/$staffId/tasks',
          icon: CupertinoIcons.checkmark_circle,
          activeIcon: CupertinoIcons.checkmark_circle_fill,
          extraMatchPrefixes: const ['/staff'],
        ),
      const ShellNavItem(
        id: 'dues',
        label: 'Dues',
        route: '/finance?tab=dues',
        icon: CupertinoIcons.money_dollar_circle,
        activeIcon: CupertinoIcons.money_dollar_circle_fill,
        extraMatchPrefixes: ['/finance'],
      ),
      const ShellNavItem(
        id: 'ops',
        label: 'Ops',
        route: '/operations',
        icon: CupertinoIcons.doc_checkmark,
        activeIcon: CupertinoIcons.doc_checkmark_fill,
        extraMatchPrefixes: ['/notifications'],
      ),
    ];

    return _filterAllowed(
      candidates: genericCandidates,
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
    ).take(maxStaffBottomTabs).toList(growable: false);
  }

  /// Builds the center `(+)` Quick-Action sheet entries.
  ///
  /// Every entry requires BOTH `RoutePolicy.evaluate(route) == allow` AND the
  /// corresponding create/write permission. Callers hide the `(+)` button when
  /// fewer than 2 actions are returned.
  static List<ShellQuickAction> buildQuickActions({
    required AuthState authState,
    required AsyncValue<UserPermissionsSummary?> permissionsAsync,
    required RoleType activeRole,
  }) {
    final key = _cacheKey(
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
    );
    if (_quickActionsKey == key && _quickActionsCache != null) {
      return _quickActionsCache!;
    }
    final computed = _computeQuickActions(
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
    );
    _quickActionsKey = key;
    _quickActionsCache = computed;
    return computed;
  }

  static List<ShellQuickAction> _computeQuickActions({
    required AuthState authState,
    required AsyncValue<UserPermissionsSummary?> permissionsAsync,
    required RoleType activeRole,
  }) {
    final perms = permissionsAsync.valueOrNull;
    if (perms == null || permissionsAsync.isLoading || permissionsAsync.hasError) {
      return const [];
    }

    final staffId = resolveStaffId(
      authState: authState,
      permissionsAsync: permissionsAsync,
    );
    final actions = <ShellQuickAction>[];

    void addIfAllowed(ShellQuickAction action, bool hasWritePermission) {
      if (!hasWritePermission) return;
      if (isRouteAllowed(
        route: action.route,
        authState: authState,
        permissionsAsync: permissionsAsync,
        activeRole: activeRole,
      )) {
        actions.add(action);
      }
    }

    // 1. New Check-In (`/bookings/check-in` -> RoutePolicy enforces `booking.create`)
    addIfAllowed(
      const ShellQuickAction(
        id: 'new_check_in',
        label: 'New Check-In',
        subtitle: 'Admit guest or reserve a bed/unit',
        icon: CupertinoIcons.person_badge_plus_fill,
        accent: AppColors.brandRose,
        route: '/bookings/check-in',
      ),
      perms.isOwner ||
          perms.hasMenuPermission('booking', action: PermissionActionType.create),
    );

    // 2. Collect Payment (`/finance?tab=dues` + `assets.payments.create`)
    addIfAllowed(
      const ShellQuickAction(
        id: 'collect_payment',
        label: 'Collect Payment',
        subtitle: 'Record rent or pending booking dues',
        icon: CupertinoIcons.money_dollar_circle_fill,
        accent: AppColors.appleGreen,
        route: '/finance?tab=dues',
      ),
      perms.isOwner ||
          perms.hasMenuPermission(
            'assets.payments',
            action: PermissionActionType.create,
          ),
    );

    // 3. Log Expense (`/finance?tab=expenses` + `assets.payments.create`)
    addIfAllowed(
      const ShellQuickAction(
        id: 'log_expense',
        label: 'Log Expense',
        subtitle: 'Record utility, upkeep or staff spend',
        icon: CupertinoIcons.doc_text_fill,
        accent: AppColors.appleOrange,
        route: '/finance?tab=expenses',
      ),
      perms.isOwner ||
          perms.hasMenuPermission(
            'assets.payments',
            action: PermissionActionType.create,
          ),
    );

    // 4. Raise Ticket (`/operations?tab=maintenance` + create perm on rooms or booking)
    addIfAllowed(
      const ShellQuickAction(
        id: 'raise_ticket',
        label: 'Raise Ticket',
        subtitle: 'Report room repair or maintenance issue',
        icon: CupertinoIcons.wrench_fill,
        accent: AppColors.appleBlue,
        route: '/operations?tab=maintenance',
      ),
      perms.isOwner ||
          perms.hasMenuPermission(
            'assets.rooms',
            action: PermissionActionType.create,
          ) ||
          perms.hasMenuPermission('booking', action: PermissionActionType.create),
    );

    // 5. Assign Cleaning Task (`/staff/tasks` + management task assignment)
    addIfAllowed(
      const ShellQuickAction(
        id: 'assign_cleaning_task',
        label: 'Assign Cleaning Task',
        subtitle: 'Schedule room turnover for housekeeping',
        icon: CupertinoIcons.sparkles,
        accent: Color(0xFF7C3AED),
        route: '/staff/tasks',
      ),
      PermissionPolicy.canAssignCleaningTasks(activeRole) &&
          (perms.isOwner ||
              perms.hasMenuPermission(
                'assets.staffs',
                action: PermissionActionType.create,
              ) ||
              perms.hasMenuPermission(
                'assets.rooms',
                action: PermissionActionType.edit,
              )),
    );

    // 6. Mark Attendance (Management -> `/staff`; Linked Staff -> `/staff/:id/attendance`)
    if (PermissionPolicy.canManageStaffAttendance(activeRole)) {
      addIfAllowed(
        const ShellQuickAction(
          id: 'mark_attendance',
          label: 'Mark Attendance',
          subtitle: 'Record team shift presence',
          icon: CupertinoIcons.checkmark_seal_fill,
          accent: Color(0xFF0D9488),
          route: '/staff',
        ),
        perms.isOwner ||
            perms.hasMenuPermission(
              'assets.staffs',
              action: PermissionActionType.create,
            ) ||
            perms.hasMenuPermission(
              'assets.staffs',
              action: PermissionActionType.edit,
            ),
      );
    } else if (staffId != null) {
      addIfAllowed(
        ShellQuickAction(
          id: 'mark_attendance',
          label: 'Mark Attendance',
          subtitle: 'Log your shift attendance',
          icon: CupertinoIcons.checkmark_seal_fill,
          accent: const Color(0xFF0D9488),
          route: '/staff/$staffId/attendance',
        ),
        perms.hasMenuPermission(
          'assets.staffs',
          action: PermissionActionType.create,
        ),
      );
    }

    return List<ShellQuickAction>.unmodifiable(actions);
  }

  /// Builds the Web Desktop Sidebar (`width >= 840px`):
  /// - Workspace: Home/My Today, Bookings/Stays (or Board), Finance, Reports,
  ///   Operations, Team & Tasks (or My Tasks/Payroll), Notifications
  /// - Owner Suite: Portfolio, Payouts, Properties, AI Insights
  /// - Bottom Account Card: `/account`
  ///
  /// Every item is verified via [RoutePolicy.evaluate] so no denied route has a
  /// visible sidebar link.
  static ShellSidebarSpec buildSidebar({
    required AuthState authState,
    required AsyncValue<UserPermissionsSummary?> permissionsAsync,
    required RoleType activeRole,
    required PropertyType propertyType,
  }) {
    final key = _cacheKey(
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
      propertyType: propertyType,
    );
    if (_sidebarKey == key && _sidebarCache != null) {
      return _sidebarCache!;
    }
    final computed = _computeSidebar(
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
      propertyType: propertyType,
    );
    _sidebarKey = key;
    _sidebarCache = computed;
    return computed;
  }

  static ShellSidebarSpec _computeSidebar({
    required AuthState authState,
    required AsyncValue<UserPermissionsSummary?> permissionsAsync,
    required RoleType activeRole,
    required PropertyType propertyType,
  }) {
    final perms = permissionsAsync.valueOrNull;
    final isOperationalStaff =
        !(perms?.isOwner ?? false) &&
        PermissionPolicy.isOperationalStaffRole(activeRole);
    final staffId = resolveStaffId(
      authState: authState,
      permissionsAsync: permissionsAsync,
    );
    final bookingsRoute = _resolveCanonicalBookingsRoute(
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
    );
    final bookingsLabel = switch (bookingsRoute) {
      '/bookings?view=board' => boardArchetypeLabel(propertyType),
      '/bookings?view=residents' => 'Residents',
      _ => bookingsTabLabel(propertyType),
    };

    // Determine the single canonical Team & Tasks entry allowed by RoutePolicy.
    ShellNavItem? teamEntry;
    if (isRouteAllowed(
      route: '/staff',
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
    )) {
      teamEntry = const ShellNavItem(
        id: 'team',
        label: 'Team & Tasks',
        route: '/staff',
        icon: CupertinoIcons.person_2,
        activeIcon: CupertinoIcons.person_2_fill,
      );
    } else if (staffId != null &&
        isRouteAllowed(
          route: '/staff/$staffId/tasks',
          authState: authState,
          permissionsAsync: permissionsAsync,
          activeRole: activeRole,
        )) {
      teamEntry = ShellNavItem(
        id: 'team',
        label: 'My Tasks',
        route: '/staff/$staffId/tasks',
        icon: CupertinoIcons.checkmark_circle,
        activeIcon: CupertinoIcons.checkmark_circle_fill,
        extraMatchPrefixes: const ['/staff'],
      );
    } else if (isRouteAllowed(
      route: '/staff/salary',
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
    )) {
      teamEntry = const ShellNavItem(
        id: 'team',
        label: 'Payroll',
        route: '/staff/salary',
        icon: CupertinoIcons.money_dollar_circle,
        activeIcon: CupertinoIcons.money_dollar_circle_fill,
        extraMatchPrefixes: ['/staff'],
      );
    }

    final opsRoute = activeRole == RoleType.housekeeping
        ? '/operations?tab=housekeeping'
        : (activeRole == RoleType.foodManager
              ? '/operations?tab=kitchen'
              : '/operations');

    final canViewFinanceCore =
        perms != null &&
        (perms.isOwner || perms.hasMenuPermission('assets.payments'));

    final workspaceCandidates = <ShellNavItem>[
      ShellNavItem(
        id: 'home',
        label: isOperationalStaff ? 'My Today' : 'Home',
        route: '/dashboard',
        icon: isOperationalStaff
            ? CupertinoIcons.sun_max
            : CupertinoIcons.square_grid_2x2,
        activeIcon: isOperationalStaff
            ? CupertinoIcons.sun_max_fill
            : CupertinoIcons.square_grid_2x2_fill,
      ),
      if (bookingsRoute != null)
        ShellNavItem(
          id: 'bookings',
          label: bookingsLabel,
          route: bookingsRoute,
          icon: CupertinoIcons.calendar,
          activeIcon: CupertinoIcons.calendar_today,
          extraMatchPrefixes: const [
            '/bookings',
            '/residents',
            '/rooms',
            '/calendar',
          ],
        ),
      if (canViewFinanceCore)
        const ShellNavItem(
          id: 'finance',
          label: 'Finance',
          route: '/finance',
          icon: CupertinoIcons.creditcard,
          activeIcon: CupertinoIcons.creditcard_fill,
        ),
      const ShellNavItem(
        id: 'reports',
        label: 'Reports',
        route: '/finance?tab=reports',
        icon: CupertinoIcons.chart_bar,
        activeIcon: CupertinoIcons.chart_bar_fill,
        extraMatchPrefixes: ['/reports'],
      ),
      ShellNavItem(
        id: 'ops',
        label: 'Operations',
        route: opsRoute,
        icon: CupertinoIcons.doc_checkmark,
        activeIcon: CupertinoIcons.doc_checkmark_fill,
        extraMatchPrefixes: opsRoute.contains('?') ? const ['/operations'] : const [],
      ),
      ?teamEntry,
      const ShellNavItem(
        id: 'notifications',
        label: 'Notifications',
        route: '/notifications',
        icon: CupertinoIcons.bell,
        activeIcon: CupertinoIcons.bell_fill,
      ),
    ];

    const ownerSuiteCandidates = <ShellNavItem>[
      ShellNavItem(
        id: 'portfolio',
        label: 'Portfolio',
        route: '/operations/portfolio',
        icon: CupertinoIcons.globe,
        activeIcon: CupertinoIcons.globe,
      ),
      ShellNavItem(
        id: 'payouts',
        label: 'Payouts',
        route: '/operations/payouts',
        icon: CupertinoIcons.money_dollar_circle,
        activeIcon: CupertinoIcons.money_dollar_circle_fill,
      ),
      ShellNavItem(
        id: 'properties',
        label: 'Properties',
        route: '/properties',
        icon: CupertinoIcons.building_2_fill,
        activeIcon: CupertinoIcons.building_2_fill,
      ),
      ShellNavItem(
        id: 'ai_insights',
        label: 'AI Insights',
        route: '/operations/ai-insights',
        icon: CupertinoIcons.sparkles,
        activeIcon: CupertinoIcons.sparkles,
      ),
    ];

    const accountCandidate = ShellNavItem(
      id: 'account',
      label: 'Account',
      route: '/account',
      icon: CupertinoIcons.person_crop_circle,
      activeIcon: CupertinoIcons.person_crop_circle_fill,
      extraMatchPrefixes: ['/settings', '/edit-profile'],
    );

    final workspaceItems = _filterAllowed(
      candidates: workspaceCandidates,
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
    );
    final ownerSuiteItems = _filterAllowed(
      candidates: ownerSuiteCandidates,
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
    );
    final accountItem = isRouteAllowed(
      route: accountCandidate.route,
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
    )
        ? accountCandidate
        : null;

    return ShellSidebarSpec(
      workspaceItems: List<ShellNavItem>.unmodifiable(workspaceItems),
      ownerSuiteItems: List<ShellNavItem>.unmodifiable(ownerSuiteItems),
      accountItem: accountItem,
    );
  }

  /// Builds property-wide shortcuts for Staff `"My Today"` home that do NOT
  /// depend on `staffId` (e.g., Housekeeping board, Maintenance tickets,
  /// Occupancy board, Arrivals, Check-In, Dues, Kitchen, Notifications).
  ///
  /// Every shortcut is strictly filtered through [RoutePolicy.evaluate].
  static List<ShellQuickAction> buildStaffTodayPropertyShortcuts({
    required AuthState authState,
    required AsyncValue<UserPermissionsSummary?> permissionsAsync,
    required RoleType activeRole,
    required PropertyType propertyType,
  }) {
    final key = _cacheKey(
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
      propertyType: propertyType,
    );
    if (_staffPropertyShortcutsKey == key &&
        _staffPropertyShortcutsCache != null) {
      return _staffPropertyShortcutsCache!;
    }
    final computed = _computeStaffTodayPropertyShortcuts(
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
      propertyType: propertyType,
    );
    _staffPropertyShortcutsKey = key;
    _staffPropertyShortcutsCache = computed;
    return computed;
  }

  static List<ShellQuickAction> _computeStaffTodayPropertyShortcuts({
    required AuthState authState,
    required AsyncValue<UserPermissionsSummary?> permissionsAsync,
    required RoleType activeRole,
    required PropertyType propertyType,
  }) {
    final perms = permissionsAsync.valueOrNull;
    if (perms == null || permissionsAsync.isLoading || permissionsAsync.hasError) {
      return const [];
    }

    final candidates = <ShellQuickAction>[
      // Housekeeping & room status (works for Housekeeping without staffId!)
      if (perms.isOwner || perms.hasMenuPermission('assets.rooms'))
        const ShellQuickAction(
          id: 'housekeeping_board',
          label: 'Housekeeping Board',
          subtitle: 'Update room cleaning & turnover status',
          icon: CupertinoIcons.sparkles,
          accent: Color(0xFFD97706),
          route: '/operations?tab=housekeeping',
        ),
      if (perms.isOwner ||
          perms.hasMenuPermission('assets.rooms') ||
          perms.hasMenuPermission('booking'))
        const ShellQuickAction(
          id: 'maintenance_tickets',
          label: 'Maintenance Tickets',
          subtitle: 'View and log room repair issues',
          icon: CupertinoIcons.wrench_fill,
          accent: AppColors.appleBlue,
          route: '/operations?tab=maintenance',
        ),
      if (perms.isOwner ||
          perms.hasMenuPermission('booking') ||
          perms.hasMenuPermission('assets.rooms'))
        ShellQuickAction(
          id: 'occupancy_board',
          label: boardArchetypeLabel(propertyType),
          subtitle: 'Live vacant, occupied & maintenance map',
          icon: CupertinoIcons.bed_double_fill,
          accent: AppColors.brandRose,
          route: '/bookings?view=board',
        ),
      const ShellQuickAction(
        id: 'new_check_in',
        label: 'New Check-In',
        subtitle: 'Admit guest or assign bed',
        icon: CupertinoIcons.person_badge_plus_fill,
        accent: AppColors.brandRose,
        route: '/bookings/check-in',
      ),
      if (perms.isOwner || perms.hasMenuPermission('booking'))
        const ShellQuickAction(
          id: 'todays_arrivals',
          label: "Today's Arrivals",
          subtitle: 'Upcoming check-ins & reservations',
          icon: CupertinoIcons.calendar_today,
          accent: Color(0xFF2563EB),
          route: '/bookings?filter=arrivals',
        ),
      const ShellQuickAction(
        id: 'rent_dues',
        label: 'Rent & Dues',
        subtitle: 'Pending balances & payment reminders',
        icon: CupertinoIcons.money_dollar_circle_fill,
        accent: AppColors.appleGreen,
        route: '/finance?tab=dues',
      ),
      if (perms.isOwner || perms.hasMenuPermission('assets.meals'))
        const ShellQuickAction(
          id: 'kitchen_forecast',
          label: 'Kitchen Forecast',
          subtitle: 'Meal headcount & daily check-offs',
          icon: CupertinoIcons.cart_fill,
          accent: Color(0xFFEA580C),
          route: '/operations?tab=kitchen',
        ),
      const ShellQuickAction(
        id: 'reports',
        label: 'Reports',
        subtitle: 'Authorized property summaries',
        icon: CupertinoIcons.chart_bar_fill,
        accent: Color(0xFF7C3AED),
        route: '/finance?tab=reports',
      ),
      const ShellQuickAction(
        id: 'notifications',
        label: 'Notifications',
        subtitle: 'Live property alerts & updates',
        icon: CupertinoIcons.bell_fill,
        accent: AppColors.appleRed,
        route: '/notifications',
      ),
    ];

    return candidates
        .where(
          (item) => isRouteAllowed(
            route: item.route,
            authState: authState,
            permissionsAsync: permissionsAsync,
            activeRole: activeRole,
          ),
        )
        .toList(growable: false);
  }

  /// Builds self-scoped shortcuts for Staff `"My Today"` when `resolvedStaffId != null`.
  static List<ShellQuickAction> buildStaffTodaySelfShortcuts({
    required AuthState authState,
    required AsyncValue<UserPermissionsSummary?> permissionsAsync,
    required RoleType activeRole,
  }) {
    final key = _cacheKey(
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
    );
    if (_staffSelfShortcutsKey == key && _staffSelfShortcutsCache != null) {
      return _staffSelfShortcutsCache!;
    }
    final computed = _computeStaffTodaySelfShortcuts(
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
    );
    _staffSelfShortcutsKey = key;
    _staffSelfShortcutsCache = computed;
    return computed;
  }

  static List<ShellQuickAction> _computeStaffTodaySelfShortcuts({
    required AuthState authState,
    required AsyncValue<UserPermissionsSummary?> permissionsAsync,
    required RoleType activeRole,
  }) {
    final staffId = resolveStaffId(
      authState: authState,
      permissionsAsync: permissionsAsync,
    );
    if (staffId == null) return const [];

    final candidates = <ShellQuickAction>[
      ShellQuickAction(
        id: 'my_tasks',
        label: 'My Cleaning Tasks',
        subtitle: 'View and complete tasks assigned to you',
        icon: CupertinoIcons.checkmark_circle_fill,
        accent: AppColors.brandRose,
        route: '/staff/$staffId/tasks',
      ),
      ShellQuickAction(
        id: 'my_attendance',
        label: 'My Attendance',
        subtitle: 'Review your shift attendance log',
        icon: CupertinoIcons.clock_fill,
        accent: const Color(0xFF0D9488),
        route: '/staff/$staffId/attendance',
      ),
    ];

    return candidates
        .where(
          (item) => isRouteAllowed(
            route: item.route,
            authState: authState,
            permissionsAsync: permissionsAsync,
            activeRole: activeRole,
          ),
        )
        .toList(growable: false);
  }

  static String _normalizePath(String raw) {
    final clean = raw.split('?').first.trim();
    if (clean.isEmpty || clean == '/') return '/';
    return clean.endsWith('/') ? clean.substring(0, clean.length - 1) : clean;
  }

  /// Resolves which item in [items] is active for [currentUri] using
  /// query-aware longest-prefix matching (`BUG-20`).
  static String? resolveActiveItemId(
    Uri currentUri,
    List<ShellNavItem> items,
  ) {
    final uriKey = currentUri.toString();
    if (_lastActiveUriKey == uriKey && identical(_lastActiveItemsRef, items)) {
      return _lastActiveItemId;
    }

    final currentPath = _normalizePath(currentUri.path);
    String? bestId;
    var bestScore = -1;

    for (final item in items) {
      final score = _matchScore(currentUri, currentPath, item);
      if (score > bestScore) {
        bestScore = score;
        bestId = item.id;
      }
    }
    final resolved = bestScore >= 0 ? bestId : null;
    _lastActiveUriKey = uriKey;
    _lastActiveItemsRef = items;
    _lastActiveItemId = resolved;
    return resolved;
  }

  static int _matchScore(Uri currentUri, String currentPath, ShellNavItem item) {
    final itemUri = item.uri;
    final itemPath = _normalizePath(itemUri.path);
    var best = -1;

    void consider(int score) {
      if (score > best) best = score;
    }

    if (itemUri.queryParameters.isNotEmpty) {
      final queryMatches = itemUri.queryParameters.entries.every((entry) {
        final actual = (currentUri.queryParameters[entry.key] ?? '')
            .trim()
            .toLowerCase();
        return actual == entry.value.trim().toLowerCase();
      });
      if (currentPath == itemPath && queryMatches) {
        consider(10000 + itemPath.length + itemUri.queryParameters.length * 100);
      }
    } else {
      if (currentPath == itemPath) {
        consider(1000 + itemPath.length);
      } else if (itemPath != '/' && currentPath.startsWith('$itemPath/')) {
        consider(500 + itemPath.length);
      }
    }

    for (final rawPrefix in item.extraMatchPrefixes) {
      final prefix = _normalizePath(rawPrefix);
      if (currentPath == prefix) {
        consider(900 + prefix.length);
      } else if (prefix != '/' && currentPath.startsWith('$prefix/')) {
        consider(450 + prefix.length);
      }
    }

    return best;
  }

  /// Whether [currentUri] is already at the exact root destination of [item]
  /// (used for `BUG-19` re-tap: pop to tab root when deeper, scroll to top when
  /// already at root).
  static bool isAtItemRoot(Uri currentUri, ShellNavItem item) {
    final itemUri = item.uri;
    final currentPath = _normalizePath(currentUri.path);
    final itemPath = _normalizePath(itemUri.path);
    if (currentPath != itemPath) return false;
    if (itemUri.queryParameters.isEmpty) {
      return currentUri.queryParameters.isEmpty;
    }
    if (currentUri.queryParameters.length != itemUri.queryParameters.length) {
      return false;
    }
    return itemUri.queryParameters.entries.every(
      (e) =>
          (currentUri.queryParameters[e.key] ?? '').trim().toLowerCase() ==
          e.value.trim().toLowerCase(),
    );
  }
}
