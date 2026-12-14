import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../../core/adaptive/domain/entities/property_feature_config.dart';
import '../../../../../core/adaptive/domain/policies/permission_policy.dart';
import '../../../../../core/design_system/design_system.dart';
import '../../../../../core/router/shell_navigation.dart';
import '../../../../../core/security/permissions/user_permissions_model.dart';
import '../../../../authentication/application/auth_state.dart';
import '../../../../authentication/domain/entities/user_model.dart';

/// Resolves [RoleType] directly from the authenticated [UserModel],
/// falling back to [fallback] only when the user model has not populated a role.
RoleType resolveUserRole(UserModel user, {RoleType fallback = RoleType.staff}) {
  return PermissionPolicy.resolveUserRole(user, fallback: fallback);
}

/// Checks whether [role] has permission to access Staff Directory administration routes.
bool canAccessStaffRoute(RoleType role) {
  return PermissionPolicy.canAccessStaffDirectory(role);
}

/// Phase 2 numeric route-to-tab mapper aligned with the 4-tab Owner/Manager bar
/// (`0: Home`, `1: Bookings/Stays + Board/Residents`, `2: Finance + Reports`,
/// `3: Ops`, `4: Account + Staff + Settings`). `_AdminPersistentShell` and
/// [CustomFloatingBottomNav] use route-based matching via
/// [ShellNavigation.resolveActiveItemId].
int calculateSelectedTabIndex(String matchedLocation) {
  if (matchedLocation.startsWith('/bookings') ||
      matchedLocation.startsWith('/rooms') ||
      matchedLocation.startsWith('/residents') ||
      matchedLocation.startsWith('/calendar')) {
    return 1;
  }
  if (matchedLocation.startsWith('/finance') ||
      matchedLocation.startsWith('/reports')) {
    return 2;
  }
  if (matchedLocation.startsWith('/operations')) {
    return 3;
  }
  if (matchedLocation.startsWith('/account') ||
      matchedLocation.startsWith('/settings') ||
      matchedLocation.startsWith('/edit-profile') ||
      matchedLocation.startsWith('/staff') ||
      matchedLocation.startsWith('/properties')) {
    return 4;
  }
  return 0;
}

/// Legacy tab spec retained for pre-Phase 2 test compatibility (scheduled for
/// cleanup in Group 2C).
class IosNavTabSpec {
  final int tabIndex;
  final String label;
  final String route;
  final IconData icon;
  final IconData activeIcon;
  final List<String> requiredMenuKeys;

  const IosNavTabSpec({
    required this.tabIndex,
    required this.label,
    required this.route,
    required this.icon,
    required this.activeIcon,
    this.requiredMenuKeys = const [],
  });

  bool isVisibleFor(UserPermissionsSummary? permissions) {
    if (requiredMenuKeys.isEmpty) return true;
    if (permissions == null) return false;
    if (permissions.isOwner) return true;
    for (final key in requiredMenuKeys) {
      if (permissions.hasMenuPermission(key)) return true;
    }
    return false;
  }
}

List<IosNavTabSpec> buildAdaptivePrimaryTabs(PropertyType propertyType) {
  final bookingsLabel = ShellNavigation.bookingsTabLabel(propertyType);
  return [
    const IosNavTabSpec(
      tabIndex: 0,
      label: 'Home',
      route: '/dashboard',
      icon: CupertinoIcons.square_grid_2x2,
      activeIcon: CupertinoIcons.square_grid_2x2_fill,
    ),
    IosNavTabSpec(
      tabIndex: 1,
      label: bookingsLabel,
      route: '/bookings',
      icon: CupertinoIcons.calendar,
      activeIcon: CupertinoIcons.calendar_today,
      requiredMenuKeys: const ['booking', 'assets.rooms', 'assets.occupants'],
    ),
    const IosNavTabSpec(
      tabIndex: 2,
      label: 'Finance',
      route: '/finance',
      icon: CupertinoIcons.creditcard,
      activeIcon: CupertinoIcons.creditcard_fill,
      requiredMenuKeys: ['assets.payments', 'reports'],
    ),
    const IosNavTabSpec(
      tabIndex: 3,
      label: 'Ops',
      route: '/operations',
      icon: CupertinoIcons.doc_checkmark,
      activeIcon: CupertinoIcons.doc_checkmark_fill,
      requiredMenuKeys: [
        'assets.rooms',
        'assets.meals',
        'booking',
        'assets.occupants',
        'settings.taxes',
      ],
    ),
  ];
}

const List<IosNavTabSpec> kIosPrimaryTabs = [
  IosNavTabSpec(
    tabIndex: 0,
    label: 'Home',
    route: '/dashboard',
    icon: CupertinoIcons.square_grid_2x2,
    activeIcon: CupertinoIcons.square_grid_2x2_fill,
  ),
  IosNavTabSpec(
    tabIndex: 1,
    label: 'Bookings',
    route: '/bookings',
    icon: CupertinoIcons.calendar,
    activeIcon: CupertinoIcons.calendar_today,
    requiredMenuKeys: ['booking', 'assets.rooms', 'assets.occupants'],
  ),
  IosNavTabSpec(
    tabIndex: 2,
    label: 'Finance',
    route: '/finance',
    icon: CupertinoIcons.creditcard,
    activeIcon: CupertinoIcons.creditcard_fill,
    requiredMenuKeys: ['assets.payments', 'reports'],
  ),
  IosNavTabSpec(
    tabIndex: 3,
    label: 'Ops',
    route: '/operations',
    icon: CupertinoIcons.doc_checkmark,
    activeIcon: CupertinoIcons.doc_checkmark_fill,
    requiredMenuKeys: [
      'assets.rooms',
      'assets.meals',
      'booking',
      'assets.occupants',
      'settings.taxes',
    ],
  ),
];

/// Responsive DormIn Phase 2 Persistent Navigation Shell:
/// - **Mobile (`width < 840`):** RoutePolicy-driven bottom bar:
///   - Owner/Manager: `Home | Bookings(Stays) | (+) | Finance | Ops` (clean pruning)
///   - Housekeeping: `My Today | Ops` (`+ Tasks` only when `staffId != null`)
///   - Front Desk: `My Today | Bookings(Stays) | Dues`
///   - Center `(+)` Quick-Action sheet hidden when `< 2` create permissions.
///   - Re-tapping active tab pops to tab root or scrolls to top (`BUG-19`).
/// - **Web / Desktop (`width >= 840`):** Left persistent sidebar with
///   longest-prefix query-aware active state (`BUG-20`), Workspace + Owner Suite
///   sections, and bottom Account card.
class CustomFloatingBottomNav extends StatelessWidget {
  final Uri? currentUri;
  final AuthState? authState;
  final AsyncValue<UserPermissionsSummary?>? permissionsAsync;
  final int selectedIndex;
  final ValueChanged<int>? onTabSelected;
  final ValueChanged<String>? onNavigateRoute;
  final ValueChanged<String>? onReselectActiveTab;
  final Widget body;
  final RoleType role;
  final PropertyType propertyType;
  final UserPermissionsSummary? permissions;
  final AccessiblePropertyItem? activeProperty;
  final String? userRoleLabel;

  const CustomFloatingBottomNav({
    super.key,
    this.currentUri,
    this.authState,
    this.permissionsAsync,
    this.selectedIndex = 0,
    this.onTabSelected,
    this.onNavigateRoute,
    this.onReselectActiveTab,
    required this.body,
    this.role = RoleType.staff,
    this.propertyType = PropertyType.hotel,
    this.permissions,
    this.activeProperty,
    this.userRoleLabel,
  });

  static const double kDesktopSidebarBreakpoint = 840.0;

  AuthState _effectiveAuthState() {
    if (authState != null) return authState!;
    final isOwner = permissions?.isOwner ?? false;
    final roleName =
        (permissions?.role.trim().isNotEmpty ?? false)
            ? permissions!.role.trim()
            : (isOwner ? 'Owner' : role.name);
    return AuthState.authenticated(
      user: UserModel(
        userId: permissions?.userId ?? 1,
        staffId: permissions?.staffId,
        fullName: roleName,
        email: '',
        role: roleName,
        propertyType: propertyType.name,
        propertyId: activeProperty?.propertyId ?? 0,
        isAdmin: isOwner,
        isStaff: !isOwner,
        isSuperSuperAdmin: false,
        isSuperAdmin: false,
        subscriptionStatus: true,
        subscriptionExpiry: false,
      ),
      accessToken: 'shell-preview',
    );
  }

  AsyncValue<UserPermissionsSummary?> _effectivePermissionsAsync() {
    if (permissionsAsync != null) return permissionsAsync!;
    return AsyncData(permissions);
  }

  RoleType _effectiveRole() {
    if (authState != null) return role;
    if (permissions?.isOwner ?? false) return RoleType.owner;
    if (permissions != null && permissions!.role.trim().isNotEmpty) {
      return RoleType.fromString(permissions!.role);
    }
    return role;
  }

  Uri _effectiveUri() {
    if (currentUri != null) return currentUri!;
    return switch (selectedIndex) {
      1 => Uri.parse('/bookings'),
      2 => Uri.parse('/finance'),
      3 => Uri.parse('/operations'),
      4 => Uri.parse('/account'),
      _ => Uri.parse('/dashboard'),
    };
  }

  void _navigateToRoute(String route) {
    if (onNavigateRoute != null) {
      onNavigateRoute!(route);
      return;
    }
    if (onTabSelected != null) {
      final path = route.split('?').first;
      final legacyIdx = switch (path) {
        '/dashboard' => 0,
        '/bookings' || '/residents' || '/rooms' => 2,
        '/finance' || '/operations' || '/reports' => 3,
        '/account' || '/settings' || '/edit-profile' => 4,
        _ => 0,
      };
      onTabSelected!(legacyIdx);
    }
  }

  void _scrollPrimaryToTop(BuildContext context) {
    final controller = PrimaryScrollController.maybeOf(context);
    if (controller != null && controller.hasClients && controller.offset > 0) {
      controller.animateTo(
        0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _handleItemTap(
    BuildContext context, {
    required ShellNavItem item,
    required bool isSelected,
    required Uri effectiveUri,
  }) {
    HapticFeedback.selectionClick();
    if (!isSelected) {
      _navigateToRoute(item.route);
      return;
    }

    // `BUG-19`: re-tapping an active tab pops back to that tab's root when on
    // a deeper child route, or scrolls smoothly to the top when already at root.
    if (!ShellNavigation.isAtItemRoot(effectiveUri, item)) {
      _navigateToRoute(item.route);
    } else {
      _scrollPrimaryToTop(context);
      onReselectActiveTab?.call(item.route);
    }
  }

  void _openQuickActionsSheet(
    BuildContext context,
    List<ShellQuickAction> quickActions,
  ) {
    if (quickActions.isEmpty) return;
    HapticFeedback.mediumImpact();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    showIosG2BottomSheet<void>(
      context: context,
      title: 'Quick Actions',
      subtitle: 'Direct shortcuts based on your property permissions',
      builder: (sheetCtx) {
        return SingleChildScrollView(
          key: const Key('quick_actions_sheet'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < quickActions.length; i++) ...[
                _QuickActionRow(
                  action: quickActions[i],
                  isDark: isDark,
                  primaryText: primaryText,
                  secondaryText: secondaryText,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.of(sheetCtx).pop();
                    _navigateToRoute(quickActions[i].route);
                  },
                ),
                if (i < quickActions.length - 1) const SizedBox(height: 10),
              ],
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barBg = isDark ? AppColors.darkSurface : Colors.white;
    final hairline = isDark ? AppColors.darkSeparator : const Color(0xFFE2E8F0);
    final unselectedColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final effectiveAuth = _effectiveAuthState();
    final effectivePermsAsync = _effectivePermissionsAsync();
    final effectivePerms = effectivePermsAsync.valueOrNull ?? permissions;
    final effectiveRole = _effectiveRole();
    final effectiveUri = _effectiveUri();

    final quickActions = ShellNavigation.buildQuickActions(
      authState: effectiveAuth,
      permissionsAsync: effectivePermsAsync,
      activeRole: effectiveRole,
    );
    final showQuickActionFab = quickActions.length >= 2;

    final isDesktopSidebar =
        MediaQuery.of(context).size.width >= kDesktopSidebarBreakpoint;

    if (isDesktopSidebar) {
      final sidebarSpec = ShellNavigation.buildSidebar(
        authState: effectiveAuth,
        permissionsAsync: effectivePermsAsync,
        activeRole: effectiveRole,
        propertyType: propertyType,
      );
      final activeSidebarId = ShellNavigation.resolveActiveItemId(
        effectiveUri,
        sidebarSpec.allItems,
      );

      return Scaffold(
        backgroundColor: isDark
            ? AppColors.darkBackground
            : AppColors.lightBackground,
        body: Row(
          children: [
            _WebNavigationSidebar(
              sidebarSpec: sidebarSpec,
              activeItemId: activeSidebarId,
              effectiveUri: effectiveUri,
              quickActions: quickActions,
              showQuickActionButton: showQuickActionFab,
              onOpenQuickActions: () =>
                  _openQuickActionsSheet(context, quickActions),
              onItemTap: (item, isSelected) => _handleItemTap(
                context,
                item: item,
                isSelected: isSelected,
                effectiveUri: effectiveUri,
              ),
              activeProperty: activeProperty,
              propertyType: propertyType,
              permissions: effectivePerms,
              userRoleLabel: userRoleLabel,
              isDark: isDark,
              barBg: barBg,
              hairline: hairline,
              unselectedColor: unselectedColor,
            ),
            Expanded(child: body),
          ],
        ),
      );
    }

    final visibleTabs = ShellNavigation.buildBottomTabs(
      authState: effectiveAuth,
      permissionsAsync: effectivePermsAsync,
      activeRole: effectiveRole,
      propertyType: propertyType,
    );
    final activeTabId = ShellNavigation.resolveActiveItemId(
      effectiveUri,
      visibleTabs,
    );

    final int splitIndex = showQuickActionFab
        ? (visibleTabs.length / 2).ceil()
        : visibleTabs.length;
    final leftTabs = visibleTabs.take(splitIndex).toList(growable: false);
    final rightTabs = showQuickActionFab
        ? visibleTabs.skip(splitIndex).toList(growable: false)
        : const <ShellNavItem>[];

    Widget buildTabSlot(ShellNavItem tab) {
      final isSelected = activeTabId == tab.id;
      return Expanded(
        child: GestureDetector(
          key: Key('bottom_nav_tab_${tab.id}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _handleItemTap(
            context,
            item: tab,
            isSelected: isSelected,
            effectiveUri: effectiveUri,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? tab.activeIcon : tab.icon,
                size: 21,
                color: isSelected ? AppColors.brandRose : unselectedColor,
              ),
              const SizedBox(height: 3),
              Text(
                tab.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  letterSpacing: -0.1,
                  color: isSelected ? AppColors.brandRose : unselectedColor,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      body: body,
      bottomNavigationBar: visibleTabs.isEmpty
          ? null
          : Container(
              decoration: BoxDecoration(
                color: barBg,
                border: Border(top: BorderSide(color: hairline, width: 1.0)),
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  height: 62,
                  child: Row(
                    children: [
                      ...leftTabs.map(buildTabSlot),
                      if (showQuickActionFab)
                        Expanded(
                          child: Center(
                            child: Semantics(
                              button: true,
                              label: 'Quick Actions',
                              child: GestureDetector(
                                key: const Key('bottom_nav_quick_action_button'),
                                behavior: HitTestBehavior.opaque,
                                onTap: () => _openQuickActionsSheet(
                                  context,
                                  quickActions,
                                ),
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFFE11D48),
                                        Color(0xFFBE123C),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.brandRose.withValues(
                                          alpha: 0.30,
                                        ),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    CupertinoIcons.plus,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ...rightTabs.map(buildTabSlot),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _QuickActionRow extends StatelessWidget {
  final ShellQuickAction action;
  final bool isDark;
  final Color primaryText;
  final Color secondaryText;
  final VoidCallback onTap;

  const _QuickActionRow({
    required this.action,
    required this.isDark,
    required this.primaryText,
    required this.secondaryText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IosG2Card(
      key: Key('quick_action_${action.id}'),
      cornerRadius: AppShapes.tileRadius,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: action.accent.withValues(alpha: isDark ? 0.22 : 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(action.icon, color: action.accent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  action.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  action.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: secondaryText),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            CupertinoIcons.chevron_right,
            size: 14,
            color: secondaryText,
          ),
        ],
      ),
    );
  }
}

class _WebNavigationSidebar extends StatelessWidget {
  final ShellSidebarSpec sidebarSpec;
  final String? activeItemId;
  final Uri effectiveUri;
  final List<ShellQuickAction> quickActions;
  final bool showQuickActionButton;
  final VoidCallback onOpenQuickActions;
  final void Function(ShellNavItem item, bool isSelected) onItemTap;
  final AccessiblePropertyItem? activeProperty;
  final PropertyType propertyType;
  final UserPermissionsSummary? permissions;
  final String? userRoleLabel;
  final bool isDark;
  final Color barBg;
  final Color hairline;
  final Color unselectedColor;

  const _WebNavigationSidebar({
    required this.sidebarSpec,
    required this.activeItemId,
    required this.effectiveUri,
    required this.quickActions,
    required this.showQuickActionButton,
    required this.onOpenQuickActions,
    required this.onItemTap,
    required this.activeProperty,
    required this.propertyType,
    required this.permissions,
    required this.userRoleLabel,
    required this.isDark,
    required this.barBg,
    required this.hairline,
    required this.unselectedColor,
  });

  @override
  Widget build(BuildContext context) {
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final subType = PropertySubType.fromString(
      activeProperty?.propertyType.isNotEmpty == true
          ? activeProperty!.propertyType
          : propertyType.name,
    );
    final propName = (activeProperty?.propertyName.isNotEmpty ?? false)
        ? activeProperty!.propertyName
        : 'DormIn Workspace';
    final roleText = (userRoleLabel?.trim().isNotEmpty ?? false)
        ? userRoleLabel!.trim()
        : ((permissions?.isOwner ?? false) ? 'Admin' : 'Staff');
    final accountItem = sidebarSpec.accountItem;
    final isAccountSelected =
        accountItem != null && activeItemId == accountItem.id;
    final secondarySectionTitle =
        (permissions?.isOwner ?? false) ? 'OWNER SUITE' : 'MANAGEMENT';

    return Container(
      width: 248,
      decoration: BoxDecoration(
        color: barBg,
        border: Border(right: BorderSide(color: hairline, width: 1.0)),
      ),
      child: SafeArea(
        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Brand header
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 16, 14),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFE11D48), Color(0xFFBE123C)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      CupertinoIcons.building_2_fill,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DormIn',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            color: primaryText,
                            height: 1.1,
                          ),
                        ),
                        Text(
                          'Property Ops',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: unselectedColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Divider(height: 1, thickness: 1, color: hairline),

            if (showQuickActionButton)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                child: Material(
                  color: AppColors.brandRose,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    key: const Key('sidebar_quick_action_button'),
                    borderRadius: BorderRadius.circular(12),
                    onTap: onOpenQuickActions,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            CupertinoIcons.plus,
                            size: 16,
                            color: Colors.white,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Quick Action',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                      child: Text(
                        'WORKSPACE',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: unselectedColor,
                        ),
                      ),
                    ),
                    ...sidebarSpec.workspaceItems.map((item) {
                      final isSelected = activeItemId == item.id;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: _SidebarNavTile(
                          key: Key('sidebar_item_${item.id}'),
                          icon: isSelected ? item.activeIcon : item.icon,
                          label: item.label,
                          isSelected: isSelected,
                          isDark: isDark,
                          primaryText: primaryText,
                          unselectedColor: unselectedColor,
                          onTap: () => onItemTap(item, isSelected),
                        ),
                      );
                    }),

                    if (sidebarSpec.ownerSuiteItems.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                        child: Text(
                          secondarySectionTitle,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.7,
                            color: unselectedColor,
                          ),
                        ),
                      ),
                      ...sidebarSpec.ownerSuiteItems.map((item) {
                        final isSelected = activeItemId == item.id;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: _SidebarNavTile(
                            key: Key('sidebar_item_${item.id}'),
                            icon: isSelected ? item.activeIcon : item.icon,
                            label: item.label,
                            isSelected: isSelected,
                            isDark: isDark,
                            primaryText: primaryText,
                            unselectedColor: unselectedColor,
                            onTap: () => onItemTap(item, isSelected),
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ),

            if (accountItem != null) ...[
              Divider(height: 1, thickness: 1, color: hairline),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Material(
                  color: isAccountSelected
                      ? AppColors.brandRose.withValues(
                          alpha: isDark ? 0.18 : 0.08,
                        )
                      : (isDark
                            ? AppColors.darkElevatedSurface
                            : const Color(0xFFF8FAFC)),
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    key: const Key('sidebar_item_account'),
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => onItemTap(accountItem, isAccountSelected),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isAccountSelected
                              ? AppColors.brandRose.withValues(alpha: 0.45)
                              : hairline,
                        ),
                      ),
                      child: Row(
                        children: [
                          Property3DThumb.forSubType(
                            subType,
                            size: 38,
                            radius: 10,
                            isSelected: isAccountSelected,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  propName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: isAccountSelected
                                        ? AppColors.brandRose
                                        : primaryText,
                                  ),
                                ),
                                Text(
                                  roleText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: unselectedColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            CupertinoIcons.chevron_right,
                            size: 14,
                            color: isAccountSelected
                                ? AppColors.brandRose
                                : unselectedColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SidebarNavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final bool isDark;
  final Color primaryText;
  final Color unselectedColor;
  final VoidCallback onTap;

  const _SidebarNavTile({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.primaryText,
    required this.unselectedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? AppColors.brandRose.withValues(alpha: isDark ? 0.18 : 0.09)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(
                icon,
                size: 19,
                color: isSelected ? AppColors.brandRose : unselectedColor,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    letterSpacing: -0.15,
                    color: isSelected ? AppColors.brandRose : primaryText,
                  ),
                ),
              ),
              if (isSelected)
                Container(
                  key: const Key('sidebar_active_dot'),
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.brandRose,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
