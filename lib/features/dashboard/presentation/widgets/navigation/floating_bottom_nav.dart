import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../../core/adaptive/domain/entities/property_feature_config.dart';
import '../../../../../core/adaptive/domain/policies/permission_policy.dart';
import '../../../../../core/design/design.dart';
import '../../../../../core/design_system/typography/app_page_layout.dart';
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

    showDesignBottomSheet<void>(
      context: context,
      title: 'Quick Actions',
      subtitle: 'Direct shortcuts based on your property permissions',
      bodyBuilder: (sheetCtx) {
        return Column(
          key: const Key('quick_actions_sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int i = 0; i < quickActions.length; i++) ...[
              _QuickActionRow(
                action: quickActions[i],
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.of(sheetCtx).pop();
                  _navigateToRoute(quickActions[i].route);
                },
              ),
              if (i < quickActions.length - 1)
                const SizedBox(height: DesignSpacing.s12),
            ],
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final barBg = c.surface;
    final hairline = c.divider;
    final unselectedColor = c.textSecondary;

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
        backgroundColor: c.background,
        body: Row(
          children: [
            _WebNavigationSidebar(
              key: const Key('web_navigation_sidebar'),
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
      final activeColor = c.brandText;
      return Expanded(
        child: Semantics(
          button: true,
          selected: isSelected,
          label: tab.label,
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
                  color: isSelected ? activeColor : unselectedColor,
                ),
                const SizedBox(height: 3),
                Text(
                  tab.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.caption.copyWith(
                    fontSize: 10.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    letterSpacing: -0.1,
                    color: isSelected ? activeColor : unselectedColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: c.background,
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
                                child: SizedBox(
                                  width: DesignSpacing.minTouchTarget,
                                  height: DesignSpacing.minTouchTarget,
                                  child: Center(
                                    child: Container(
                                      width: 44,
                                      height: 44,
                                      decoration: DesignRadii.decoration(
                                        gradient: c.brandGradient,
                                        radius: DesignRadii.tile,
                                        shadows: DesignElevation.brandGlow(
                                          isDark: c.isDark,
                                        ),
                                      ),
                                      child: Icon(
                                        CupertinoIcons.plus,
                                        color: c.onBrand,
                                        size: 22,
                                      ),
                                    ),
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
  final VoidCallback onTap;

  const _QuickActionRow({
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return AppCard(
      key: Key('quick_action_${action.id}'),
      radius: DesignRadii.tile,
      padding: const EdgeInsets.symmetric(
        horizontal: DesignSpacing.s16,
        vertical: DesignSpacing.s12,
      ),
      onTap: onTap,
      semanticsLabel: '${action.label}, ${action.subtitle}',
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: DesignRadii.decoration(
              color: action.accent.withValues(alpha: c.isDark ? 0.22 : 0.12),
              radius: DesignRadii.chip,
            ),
            child: Icon(action.icon, color: action.accent, size: 20),
          ),
          const SizedBox(width: DesignSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  action.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodyStrong.copyWith(
                    fontSize: 15,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  action.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.caption.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: DesignSpacing.s8),
          Icon(
            CupertinoIcons.chevron_right,
            size: 14,
            color: c.textSecondary,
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

  const _WebNavigationSidebar({
    super.key,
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
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final primaryText = c.textPrimary;
    final unselectedColor = c.textSecondary;
    final hairline = c.divider;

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
        color: c.surface,
        border: Border(right: BorderSide(color: hairline, width: 1.0)),
      ),
      child: SafeArea(
        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Brand header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                DesignSpacing.s16,
                DesignSpacing.s16,
                DesignSpacing.s16,
                DesignSpacing.s12,
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: DesignRadii.decoration(
                      gradient: c.brandGradient,
                      radius: DesignRadii.chip,
                    ),
                    child: Icon(
                      CupertinoIcons.building_2_fill,
                      color: c.onBrand,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: DesignSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DormIn',
                          style: t.title.copyWith(
                            fontSize: 17,
                            color: primaryText,
                            height: 1.1,
                          ),
                        ),
                        Text(
                          'Property Ops',
                          style: t.caption.copyWith(color: unselectedColor),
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
                padding: const EdgeInsets.fromLTRB(
                  DesignSpacing.s12,
                  DesignSpacing.s12,
                  DesignSpacing.s12,
                  DesignSpacing.s4,
                ),
                child: AppButton(
                  key: const Key('sidebar_quick_action_button'),
                  label: 'Quick Action',
                  leadingIcon: CupertinoIcons.plus,
                  size: AppButtonSize.compact,
                  expand: true,
                  onPressed: onOpenQuickActions,
                ),
              ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(DesignSpacing.s12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        DesignSpacing.s8,
                        0,
                        DesignSpacing.s8,
                        DesignSpacing.s8,
                      ),
                      child: Text(
                        'WORKSPACE',
                        style: t.caption.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: unselectedColor,
                        ),
                      ),
                    ),
                    ...sidebarSpec.workspaceItems.map((item) {
                      final isSelected = activeItemId == item.id;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: DesignSpacing.s4),
                        child: _SidebarNavTile(
                          key: Key('sidebar_item_${item.id}'),
                          icon: isSelected ? item.activeIcon : item.icon,
                          label: item.label,
                          isSelected: isSelected,
                          onTap: () => onItemTap(item, isSelected),
                        ),
                      );
                    }),

                    if (sidebarSpec.ownerSuiteItems.isNotEmpty) ...[
                      const SizedBox(height: DesignSpacing.s16),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          DesignSpacing.s8,
                          0,
                          DesignSpacing.s8,
                          DesignSpacing.s8,
                        ),
                        child: Text(
                          secondarySectionTitle,
                          style: t.caption.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.7,
                            color: unselectedColor,
                          ),
                        ),
                      ),
                      ...sidebarSpec.ownerSuiteItems.map((item) {
                        final isSelected = activeItemId == item.id;
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: DesignSpacing.s4,
                          ),
                          child: _SidebarNavTile(
                            key: Key('sidebar_item_${item.id}'),
                            icon: isSelected ? item.activeIcon : item.icon,
                            label: item.label,
                            isSelected: isSelected,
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
                padding: const EdgeInsets.all(DesignSpacing.s12),
                child: AppCard(
                  key: const Key('sidebar_item_account'),
                  radius: DesignRadii.tile,
                  padding: const EdgeInsets.all(DesignSpacing.s12),
                  backgroundColor: isAccountSelected
                      ? c.brandContainer
                      : c.surfaceSecondary,
                  borderColor: isAccountSelected ? c.brandBorder : hairline,
                  onTap: () => onItemTap(accountItem, isAccountSelected),
                  semanticsLabel: '$propName, $roleText, Account',
                  child: Row(
                    children: [
                      Property3DThumb.forSubType(
                        subType,
                        size: 38,
                        radius: 10,
                        isSelected: isAccountSelected,
                      ),
                      const SizedBox(width: DesignSpacing.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              propName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.labelCompact.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isAccountSelected
                                    ? c.brandText
                                    : primaryText,
                              ),
                            ),
                            Text(
                              roleText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.caption.copyWith(color: unselectedColor),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        CupertinoIcons.chevron_right,
                        size: 14,
                        color: isAccountSelected ? c.brandText : unselectedColor,
                      ),
                    ],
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
  final VoidCallback onTap;

  const _SidebarNavTile({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final shape = DesignRadii.chipShape();

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: DecoratedBox(
        decoration: DesignRadii.decoration(
          color: isSelected ? c.brandContainer : null,
          radius: DesignRadii.chip,
        ),
        child: Material(
          type: MaterialType.transparency,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: shape,
            hoverColor: c.interactiveHover,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: DesignSpacing.minTouchTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DesignSpacing.s12,
                  vertical: DesignSpacing.s8,
                ),
                child: Row(
                  children: [
                    Icon(
                      icon,
                      size: 19,
                      color: isSelected ? c.brandText : c.textSecondary,
                    ),
                    const SizedBox(width: DesignSpacing.s12),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.labelCompact.copyWith(
                          fontSize: 13.5,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: isSelected ? c.brandText : c.textPrimary,
                        ),
                      ),
                    ),
                    if (isSelected)
                      Container(
                        key: const Key('sidebar_active_dot'),
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: c.brandPrimary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
