import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:admin_app/core/adaptive/domain/entities/adaptive_enums.dart';
import 'package:admin_app/core/connectivity/connectivity_notifier.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/router/route_policy.dart';
import 'package:admin_app/core/router/shell_navigation.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/features/authentication/application/auth_notifier.dart';
import 'package:admin_app/features/authentication/application/auth_state.dart';
import 'package:admin_app/features/authentication/domain/entities/user_model.dart';
import 'package:admin_app/features/dashboard/application/dashboard_notifier.dart';
import 'package:admin_app/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/navigation/floating_bottom_nav.dart';
import 'package:admin_app/features/operations/application/operations_notifier.dart';
import 'package:admin_app/features/operations/presentation/pages/operations_hub_page.dart';
import 'package:admin_app/features/residents/application/residents_notifier.dart';
import 'package:admin_app/features/residents/application/residents_state.dart';
import 'package:admin_app/features/residents/presentation/pages/residents_hub_page.dart';
import 'package:admin_app/features/rooms/application/rooms_notifier.dart';
import 'package:admin_app/features/rooms/application/rooms_state.dart';
import 'package:admin_app/features/rooms/infrastructure/dtos/room_bed_dtos.dart';
import 'package:admin_app/features/rooms/presentation/widgets/bed_action_sheets.dart';

class _OnlineConnectivityService implements IConnectivityService {
  @override
  Future<ConnectivityStatus> checkStatus() async => ConnectivityStatus.online;

  @override
  void dispose() {}

  @override
  Future<bool> hasInternetConnection() async => true;

  @override
  Stream<ConnectivityStatus> get onConnectivityChanged => const Stream.empty();
}

class _FixedActivePropertyIdNotifier extends ActivePropertyIdNotifier {
  _FixedActivePropertyIdNotifier(int id) : super() {
    state = id;
  }
}

class _StubAuthNotifier extends StateNotifier<AuthState>
    implements AuthNotifier {
  _StubAuthNotifier(super.state);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubOperationsNotifier extends StateNotifier<OperationsState>
    implements OperationsNotifier {
  _StubOperationsNotifier(super.state);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubResidentsNotifier extends StateNotifier<ResidentsState>
    implements ResidentsNotifier {
  _StubResidentsNotifier(super.state);

  @override
  Future<void> loadResidents({
    required int propertyId,
    bool isRefresh = false,
  }) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubRoomsNotifier extends StateNotifier<RoomsState>
    implements RoomsNotifier {
  _StubRoomsNotifier(super.state);

  @override
  Future<void> loadBoard({
    required int propertyId,
    bool isRefresh = false,
    bool reloadLookups = true,
  }) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _hostelProp = AccessiblePropertyItem(
  propertyId: 7,
  propertyName: 'Emerald Hostel',
  propertyType: 'Hostel',
  isDefault: true,
);

const _ownerUser = UserModel(
  userId: 1,
  fullName: 'Owner One',
  email: 'owner@dormin.app',
  role: 'Owner',
  propertyType: 'Hostel',
  propertyId: 7,
  isAdmin: true,
  isStaff: false,
  isSuperSuperAdmin: false,
  isSuperAdmin: false,
  subscriptionStatus: true,
  subscriptionExpiry: false,
);

const _managerUser = UserModel(
  userId: 10,
  staffId: 15,
  fullName: 'Priya Manager',
  email: 'manager@dormin.app',
  role: 'Manager',
  propertyType: 'Hostel',
  propertyId: 7,
  isAdmin: false,
  isStaff: true,
  isSuperSuperAdmin: false,
  isSuperAdmin: false,
  subscriptionStatus: true,
  subscriptionExpiry: false,
);

const _housekeepingUnlinkedUser = UserModel(
  userId: 31,
  fullName: 'Kiran HK',
  email: 'hk@dormin.app',
  role: 'Housekeeping',
  propertyType: 'Hostel',
  propertyId: 7,
  isAdmin: false,
  isStaff: true,
  isSuperSuperAdmin: false,
  isSuperAdmin: false,
  subscriptionStatus: true,
  subscriptionExpiry: false,
);

const _housekeepingLinkedUser = UserModel(
  userId: 30,
  staffId: 42,
  fullName: 'Kiran HK Linked',
  email: 'hk42@dormin.app',
  role: 'Housekeeping',
  propertyType: 'Hostel',
  propertyId: 7,
  isAdmin: false,
  isStaff: true,
  isSuperSuperAdmin: false,
  isSuperAdmin: false,
  subscriptionStatus: true,
  subscriptionExpiry: false,
);

const _frontDeskUser = UserModel(
  userId: 20,
  staffId: 25,
  fullName: 'Rahul FrontDesk',
  email: 'desk@dormin.app',
  role: 'Receptionist',
  propertyType: 'Hostel',
  propertyId: 7,
  isAdmin: false,
  isStaff: true,
  isSuperSuperAdmin: false,
  isSuperAdmin: false,
  subscriptionStatus: true,
  subscriptionExpiry: false,
);

const _accountantUser = UserModel(
  userId: 40,
  fullName: 'Anita Accountant',
  email: 'acct@dormin.app',
  role: 'Accountant',
  propertyType: 'Hostel',
  propertyId: 7,
  isAdmin: false,
  isStaff: true,
  isSuperSuperAdmin: false,
  isSuperAdmin: false,
  subscriptionStatus: true,
  subscriptionExpiry: false,
);

const _foodManagerUser = UserModel(
  userId: 50,
  fullName: 'Chef Dev',
  email: 'chef@dormin.app',
  role: 'FoodManager',
  propertyType: 'Hostel',
  propertyId: 7,
  isAdmin: false,
  isStaff: true,
  isSuperSuperAdmin: false,
  isSuperAdmin: false,
  subscriptionStatus: true,
  subscriptionExpiry: false,
);

const _emptyStaffUser = UserModel(
  userId: 60,
  fullName: 'New Hire',
  email: 'new@dormin.app',
  role: 'Staff',
  propertyType: 'Hostel',
  propertyId: 7,
  isAdmin: false,
  isStaff: true,
  isSuperSuperAdmin: false,
  isSuperAdmin: false,
  subscriptionStatus: true,
  subscriptionExpiry: false,
);

const _ownerPerms = UserPermissionsSummary(
  userId: 1,
  role: 'Owner',
  isOwner: true,
  accessibleProperties: [_hostelProp],
);

const _fullManagerPerms = UserPermissionsSummary(
  userId: 10,
  staffId: 15,
  role: 'Manager',
  isOwner: false,
  accessibleProperties: [_hostelProp],
  menuPermissions: [
    MenuPermissionItem(
      menuKey: 'booking',
      canView: true,
      canCreate: true,
      canEdit: true,
    ),
    MenuPermissionItem(menuKey: 'assets.rooms', canView: true, canEdit: true),
    MenuPermissionItem(
      menuKey: 'assets.payments',
      canView: true,
      canCreate: true,
    ),
    MenuPermissionItem(menuKey: 'reports', canView: true),
    MenuPermissionItem(
      menuKey: 'assets.staffs',
      canView: true,
      canCreate: true,
      canEdit: true,
    ),
  ],
);

const _managerWithoutFinancePerms = UserPermissionsSummary(
  userId: 10,
  staffId: 15,
  role: 'Manager',
  isOwner: false,
  accessibleProperties: [_hostelProp],
  menuPermissions: [
    MenuPermissionItem(
      menuKey: 'booking',
      canView: true,
      canCreate: true,
      canEdit: true,
    ),
    MenuPermissionItem(menuKey: 'assets.rooms', canView: true, canEdit: true),
    MenuPermissionItem(
      menuKey: 'assets.staffs',
      canView: true,
      canCreate: true,
      canEdit: true,
    ),
  ],
);

const _housekeepingUnlinkedPerms = UserPermissionsSummary(
  userId: 31,
  role: 'Housekeeping',
  isOwner: false,
  accessibleProperties: [_hostelProp],
  menuPermissions: [
    MenuPermissionItem(menuKey: 'assets.rooms', canView: true),
  ],
);

const _housekeepingLinkedPerms = UserPermissionsSummary(
  userId: 30,
  staffId: 42,
  role: 'Housekeeping',
  isOwner: false,
  accessibleProperties: [_hostelProp],
  menuPermissions: [
    MenuPermissionItem(menuKey: 'assets.rooms', canView: true),
  ],
);

const _frontDeskCreatePerms = UserPermissionsSummary(
  userId: 20,
  staffId: 25,
  role: 'Receptionist',
  isOwner: false,
  accessibleProperties: [_hostelProp],
  menuPermissions: [
    MenuPermissionItem(
      menuKey: 'booking',
      canView: true,
      canCreate: true,
      canEdit: true,
    ),
    MenuPermissionItem(menuKey: 'assets.rooms', canView: true),
    MenuPermissionItem(menuKey: 'assets.occupants', canView: true),
    MenuPermissionItem(
      menuKey: 'assets.payments',
      canView: true,
      canCreate: true,
    ),
  ],
);

const _frontDeskReadOnlyPerms = UserPermissionsSummary(
  userId: 20,
  staffId: 25,
  role: 'Receptionist',
  isOwner: false,
  accessibleProperties: [_hostelProp],
  menuPermissions: [
    MenuPermissionItem(menuKey: 'booking', canView: true),
    MenuPermissionItem(menuKey: 'assets.rooms', canView: true),
    MenuPermissionItem(menuKey: 'assets.payments', canView: true),
  ],
);

const _frontDeskSingleCreatePerms = UserPermissionsSummary(
  userId: 20,
  staffId: 25,
  role: 'Receptionist',
  isOwner: false,
  accessibleProperties: [_hostelProp],
  menuPermissions: [
    MenuPermissionItem(menuKey: 'booking', canView: true, canCreate: false),
    MenuPermissionItem(
      menuKey: 'assets.payments',
      canView: true,
      canCreate: false,
    ),
    MenuPermissionItem(menuKey: 'assets.rooms', canView: true, canCreate: true),
  ],
);

const _frontDeskBookingOnlyPerms = UserPermissionsSummary(
  userId: 20,
  staffId: 25,
  role: 'Receptionist',
  isOwner: false,
  accessibleProperties: [_hostelProp],
  menuPermissions: [
    MenuPermissionItem(
      menuKey: 'booking',
      canView: true,
      canCreate: true,
      canEdit: true,
    ),
    MenuPermissionItem(menuKey: 'assets.rooms', canView: true),
  ],
);

const _accountantPerms = UserPermissionsSummary(
  userId: 40,
  role: 'Accountant',
  isOwner: false,
  accessibleProperties: [_hostelProp],
  menuPermissions: [
    MenuPermissionItem(menuKey: 'assets.payments', canView: true),
    MenuPermissionItem(menuKey: 'reports', canView: true),
  ],
);

const _foodManagerPerms = UserPermissionsSummary(
  userId: 50,
  role: 'FoodManager',
  isOwner: false,
  accessibleProperties: [_hostelProp],
  menuPermissions: [
    MenuPermissionItem(menuKey: 'assets.meals', canView: true),
  ],
);

const _emptyStaffPerms = UserPermissionsSummary(
  userId: 60,
  role: 'Staff',
  isOwner: false,
  accessibleProperties: [_hostelProp],
  menuPermissions: [],
);

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
  });

  group('Group 2B — RoutePolicy Invariant across ALL roles & navigation surfaces', () {
    test(
      'every visible bottom tab, sidebar item, + quick action, and Staff shortcut is allowed by RoutePolicy, and no denied route has a visible entry point',
      () {
        final roleProfiles = <({
          String name,
          UserModel user,
          RoleType role,
          UserPermissionsSummary perms,
        })>[
          (name: 'Owner', user: _ownerUser, role: RoleType.owner, perms: _ownerPerms),
          (
            name: 'Full Manager',
            user: _managerUser,
            role: RoleType.manager,
            perms: _fullManagerPerms,
          ),
          (
            name: 'Manager (no Finance)',
            user: _managerUser,
            role: RoleType.manager,
            perms: _managerWithoutFinancePerms,
          ),
          (
            name: 'Housekeeping (unlinked)',
            user: _housekeepingUnlinkedUser,
            role: RoleType.housekeeping,
            perms: _housekeepingUnlinkedPerms,
          ),
          (
            name: 'Housekeeping (linked #42)',
            user: _housekeepingLinkedUser,
            role: RoleType.housekeeping,
            perms: _housekeepingLinkedPerms,
          ),
          (
            name: 'Front Desk (create)',
            user: _frontDeskUser,
            role: RoleType.receptionist,
            perms: _frontDeskCreatePerms,
          ),
          (
            name: 'Front Desk (read-only)',
            user: _frontDeskUser,
            role: RoleType.receptionist,
            perms: _frontDeskReadOnlyPerms,
          ),
          (
            name: 'Accountant',
            user: _accountantUser,
            role: RoleType.accountant,
            perms: _accountantPerms,
          ),
          (
            name: 'Food Manager',
            user: _foodManagerUser,
            role: RoleType.foodManager,
            perms: _foodManagerPerms,
          ),
          (
            name: 'Empty Staff',
            user: _emptyStaffUser,
            role: RoleType.staff,
            perms: _emptyStaffPerms,
          ),
        ];

        const probedRoutes = <String>[
          '/dashboard',
          '/bookings',
          '/bookings?view=board',
          '/bookings?view=list',
          '/bookings?view=residents',
          '/bookings/check-in',
          '/bookings?filter=arrivals',
          '/finance',
          '/finance?tab=dues',
          '/finance?tab=expenses',
          '/finance?tab=reports',
          '/operations',
          '/operations?tab=housekeeping',
          '/operations?tab=maintenance',
          '/operations?tab=kitchen',
          '/operations/portfolio',
          '/operations/payouts',
          '/operations/ai-insights',
          '/properties',
          '/properties/7/rooms',
          '/staff',
          '/staff/tasks',
          '/staff/42/tasks',
          '/staff/42/attendance',
          '/staff/salary',
          '/notifications',
          '/account',
        ];

        for (final profile in roleProfiles) {
          final auth = AuthState.authenticated(
            user: profile.user,
            accessToken: 'tok',
          );
          final permsAsync = AsyncData<UserPermissionsSummary?>(profile.perms);

          for (final propType in [PropertyType.hostel, PropertyType.hotel]) {
            final bottomTabs = ShellNavigation.buildBottomTabs(
              authState: auth,
              permissionsAsync: permsAsync,
              activeRole: profile.role,
              propertyType: propType,
            );
            final quickActions = ShellNavigation.buildQuickActions(
              authState: auth,
              permissionsAsync: permsAsync,
              activeRole: profile.role,
            );
            final sidebar = ShellNavigation.buildSidebar(
              authState: auth,
              permissionsAsync: permsAsync,
              activeRole: profile.role,
              propertyType: propType,
            );
            final staffSelf = ShellNavigation.buildStaffTodaySelfShortcuts(
              authState: auth,
              permissionsAsync: permsAsync,
              activeRole: profile.role,
            );
            final staffProperty =
                ShellNavigation.buildStaffTodayPropertyShortcuts(
                  authState: auth,
                  permissionsAsync: permsAsync,
                  activeRole: profile.role,
                  propertyType: propType,
                );

            // Invariant 1: Room Management is NEVER in the bottom bar for any role.
            for (final tab in bottomTabs) {
              expect(
                tab.route.startsWith('/rooms') ||
                    tab.route.contains('/properties/'),
                isFalse,
                reason:
                    '${profile.name} (${propType.name}) must not have Room Management in bottom bar: ${tab.route}',
              );
            }

            // Invariant 2: Staff bars never exceed 4 tabs.
            if (!profile.perms.isOwner &&
                profile.role != RoleType.manager &&
                profile.role != RoleType.admin &&
                profile.role != RoleType.superAdmin) {
              expect(
                bottomTabs.length,
                lessThanOrEqualTo(ShellNavigation.maxStaffBottomTabs),
                reason: '${profile.name} bottom bar exceeded 4 tabs',
              );
            }

            final allVisibleRoutes = <String>{
              ...bottomTabs.map((e) => e.route),
              ...sidebar.allItems.map((e) => e.route),
              ...quickActions.map((e) => e.route),
              ...staffSelf.map((e) => e.route),
              ...staffProperty.map((e) => e.route),
            };

            // Invariant 3: EVERY visible entry point MUST evaluate to RouteAccessKind.allow.
            for (final route in allVisibleRoutes) {
              final decision = RoutePolicy.evaluate(
                uri: Uri.parse(route),
                authState: auth,
                permissionsAsync: permsAsync,
                activeRole: profile.role,
              );
              expect(
                decision.kind,
                RouteAccessKind.allow,
                reason:
                    'Visible entry "$route" for ${profile.name} (${propType.name}) was NOT allowed by RoutePolicy (${decision.kind}: ${decision.reason})',
              );
            }

            // Invariant 4: EVERY route denied by RoutePolicy MUST NOT appear as any visible entry point.
            for (final route in probedRoutes) {
              final decision = RoutePolicy.evaluate(
                uri: Uri.parse(route),
                authState: auth,
                permissionsAsync: permsAsync,
                activeRole: profile.role,
              );
              if (decision.kind != RouteAccessKind.allow) {
                expect(
                  allVisibleRoutes.contains(route),
                  isFalse,
                  reason:
                      'Denied route "$route" had a visible entry point for ${profile.name} (${propType.name})',
                );
              }
            }
          }
        }
      },
    );
  });

  group('Group 2B — Role-specific Bottom Bars, Center (+) Sheet, and Longest-Prefix Sidebar', () {
    test('exact bottom-bar tab structure matches Decisions #1, #4, and Housekeeping unlinked constraint', () {
      List<String> tabLabels(
        UserModel user,
        RoleType role,
        UserPermissionsSummary perms, {
        PropertyType propType = PropertyType.hostel,
      }) {
        return ShellNavigation.buildBottomTabs(
          authState: AuthState.authenticated(user: user, accessToken: 'tok'),
          permissionsAsync: AsyncData(perms),
          activeRole: role,
          propertyType: propType,
        ).map((t) => t.label).toList();
      }

      // Owner: Home | Bookings (Stays for Hotel/Stay) | Finance | Ops
      expect(
        tabLabels(_ownerUser, RoleType.owner, _ownerPerms),
        ['Home', 'Bookings', 'Finance', 'Ops'],
      );
      expect(
        tabLabels(
          _ownerUser,
          RoleType.owner,
          _ownerPerms,
          propType: PropertyType.hotel,
        ),
        ['Home', 'Stays', 'Finance', 'Ops'],
      );

      // Manager without payments+reports: Finance pruned cleanly
      expect(
        tabLabels(
          _managerUser,
          RoleType.manager,
          _managerWithoutFinancePerms,
        ),
        ['Home', 'Bookings', 'Ops'],
      );

      // Housekeeping unlinked (staffId == null): My Today | Ops (NO Tasks tab!)
      expect(
        tabLabels(
          _housekeepingUnlinkedUser,
          RoleType.housekeeping,
          _housekeepingUnlinkedPerms,
        ),
        ['My Today', 'Ops'],
      );

      // Housekeeping linked (staffId == 42): My Today | Tasks | Ops
      expect(
        tabLabels(
          _housekeepingLinkedUser,
          RoleType.housekeeping,
          _housekeepingLinkedPerms,
        ),
        ['My Today', 'Tasks', 'Ops'],
      );

      // Front Desk: My Today | Bookings (Stays) | Dues
      expect(
        tabLabels(_frontDeskUser, RoleType.receptionist, _frontDeskCreatePerms),
        ['My Today', 'Bookings', 'Dues'],
      );
      expect(
        tabLabels(
          _frontDeskUser,
          RoleType.receptionist,
          _frontDeskCreatePerms,
          propType: PropertyType.stay,
        ),
        ['My Today', 'Stays', 'Dues'],
      );
    });

    test('Web sidebar longest-prefix & query-aware active state resolves every route cleanly (BUG-20)', () {
      final ownerSidebar = ShellNavigation.buildSidebar(
        authState: AuthState.authenticated(user: _ownerUser, accessToken: 'tok'),
        permissionsAsync: const AsyncData(_ownerPerms),
        activeRole: RoleType.owner,
        propertyType: PropertyType.hostel,
      );
      final items = ownerSidebar.allItems;

      expect(
        ShellNavigation.resolveActiveItemId(Uri.parse('/dashboard'), items),
        'home',
      );
      expect(
        ShellNavigation.resolveActiveItemId(Uri.parse('/bookings?view=board'), items),
        'bookings',
      );
      expect(
        ShellNavigation.resolveActiveItemId(Uri.parse('/bookings/55'), items),
        'bookings',
      );
      expect(
        ShellNavigation.resolveActiveItemId(Uri.parse('/finance'), items),
        'finance',
      );
      expect(
        ShellNavigation.resolveActiveItemId(Uri.parse('/finance?tab=dues'), items),
        'finance',
      );
      expect(
        ShellNavigation.resolveActiveItemId(Uri.parse('/finance?tab=reports'), items),
        'reports',
      );
      expect(
        ShellNavigation.resolveActiveItemId(Uri.parse('/reports/revenue'), items),
        'reports',
      );
      expect(
        ShellNavigation.resolveActiveItemId(Uri.parse('/operations'), items),
        'ops',
      );
      expect(
        ShellNavigation.resolveActiveItemId(Uri.parse('/operations/portfolio'), items),
        'portfolio',
      );
      expect(
        ShellNavigation.resolveActiveItemId(Uri.parse('/operations/payouts'), items),
        'payouts',
      );
      expect(
        ShellNavigation.resolveActiveItemId(Uri.parse('/operations/ai-insights'), items),
        'ai_insights',
      );
      expect(
        ShellNavigation.resolveActiveItemId(Uri.parse('/properties'), items),
        'properties',
      );
      expect(
        ShellNavigation.resolveActiveItemId(Uri.parse('/properties/7/rooms'), items),
        'properties',
      );
      expect(
        ShellNavigation.resolveActiveItemId(Uri.parse('/staff/42/tasks'), items),
        'team',
      );
      expect(
        ShellNavigation.resolveActiveItemId(Uri.parse('/notifications'), items),
        'notifications',
      );
      expect(
        ShellNavigation.resolveActiveItemId(Uri.parse('/account'), items),
        'account',
      );
      expect(
        ShellNavigation.resolveActiveItemId(Uri.parse('/settings'), items),
        'account',
      );
    });

    testWidgets(
      'Center (+) quick-action button opens permission-filtered sheet for Owner and hides when <2 create permissions',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final navigated = <String>[];
        await tester.pumpWidget(
          MaterialApp(
            home: CustomFloatingBottomNav(
              currentUri: Uri.parse('/dashboard'),
              authState: AuthState.authenticated(
                user: _ownerUser,
                accessToken: 'tok',
              ),
              permissionsAsync: const AsyncData(_ownerPerms),
              role: RoleType.owner,
              propertyType: PropertyType.hostel,
              permissions: _ownerPerms,
              onNavigateRoute: navigated.add,
              body: const SizedBox.shrink(),
            ),
          ),
        );

        expect(find.byKey(const Key('bottom_nav_quick_action_button')), findsOneWidget);
        await tester.tap(find.byKey(const Key('bottom_nav_quick_action_button')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('quick_actions_sheet')), findsOneWidget);
        expect(find.text('New Check-In'), findsOneWidget);
        expect(find.text('Collect Payment'), findsOneWidget);
        expect(find.text('Log Expense'), findsOneWidget);
        expect(find.text('Raise Ticket'), findsOneWidget);
        expect(find.text('Assign Cleaning Task'), findsOneWidget);
        expect(find.text('Mark Attendance'), findsOneWidget);

        await tester.tap(find.text('New Check-In'));
        await tester.pumpAndSettle();
        expect(navigated, ['/bookings/check-in']);

        // Staff with only 1 create permission (assets.rooms.create only -> 1 action) hides (+)
        await tester.pumpWidget(
          MaterialApp(
            home: CustomFloatingBottomNav(
              currentUri: Uri.parse('/dashboard'),
              authState: AuthState.authenticated(
                user: _frontDeskUser,
                accessToken: 'tok',
              ),
              permissionsAsync: const AsyncData(_frontDeskSingleCreatePerms),
              role: RoleType.receptionist,
              propertyType: PropertyType.hostel,
              permissions: _frontDeskSingleCreatePerms,
              onNavigateRoute: navigated.add,
              body: const SizedBox.shrink(),
            ),
          ),
        );
        expect(find.byKey(const Key('bottom_nav_quick_action_button')), findsNothing);
      },
    );

    testWidgets(
      'Re-tapping active tab pops back to tab root when deeper and scrolls PrimaryScrollController to top at root (BUG-19)',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final navigated = <String>[];
        // Case 1: Deep child route `/bookings/55` -> re-tap Bookings navigates to `/bookings`
        await tester.pumpWidget(
          MaterialApp(
            home: CustomFloatingBottomNav(
              currentUri: Uri.parse('/bookings/55'),
              authState: AuthState.authenticated(
                user: _ownerUser,
                accessToken: 'tok',
              ),
              permissionsAsync: const AsyncData(_ownerPerms),
              role: RoleType.owner,
              propertyType: PropertyType.hostel,
              permissions: _ownerPerms,
              onNavigateRoute: navigated.add,
              body: const SizedBox.shrink(),
            ),
          ),
        );

        await tester.tap(find.byKey(const Key('bottom_nav_tab_bookings')));
        await tester.pump();
        expect(navigated, ['/bookings']);

        // Case 2: Already at `/dashboard` root -> re-tap Home animates scroll controller back to 0
        final scrollCtrl = ScrollController(initialScrollOffset: 300);
        addTearDown(scrollCtrl.dispose);
        var reselectedRoute = '';

        await tester.pumpWidget(
          MaterialApp(
            home: PrimaryScrollController(
              controller: scrollCtrl,
              child: CustomFloatingBottomNav(
                currentUri: Uri.parse('/dashboard'),
                authState: AuthState.authenticated(
                  user: _ownerUser,
                  accessToken: 'tok',
                ),
                permissionsAsync: const AsyncData(_ownerPerms),
                role: RoleType.owner,
                propertyType: PropertyType.hostel,
                permissions: _ownerPerms,
                onNavigateRoute: navigated.add,
                onReselectActiveTab: (r) => reselectedRoute = r,
                body: ListView.builder(
                  primary: true,
                  itemCount: 40,
                  itemBuilder: (_, i) => SizedBox(height: 60, child: Text('Row $i')),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(scrollCtrl.offset, greaterThan(0));

        await tester.tap(find.byKey(const Key('bottom_nav_tab_home')));
        await tester.pumpAndSettle();
        expect(reselectedRoute, '/dashboard');
        expect(scrollCtrl.offset, 0.0);
      },
    );

    testWidgets('ResidentsHubPage renders back button standalone and hides it when embedded', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            connectivityServiceProvider.overrideWithValue(
              _OnlineConnectivityService(),
            ),
            activePropertyIdProvider.overrideWith(
              (_) => _FixedActivePropertyIdNotifier(7),
            ),
            permissionsProvider.overrideWith((_) async => _ownerPerms),
            residentsNotifierProvider.overrideWith(
              (_) => _StubResidentsNotifier(
                const ResidentsState(activePropertyId: 7, hasLoaded: true),
              ),
            ),
            roomsNotifierProvider.overrideWith(
              (_) => _StubRoomsNotifier(const RoomsState(propertyId: 7)),
            ),
          ],
          child: const MaterialApp(home: ResidentsHubPage(showBackButton: true)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('residents_back_button')), findsOneWidget);

      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            connectivityServiceProvider.overrideWithValue(
              _OnlineConnectivityService(),
            ),
            activePropertyIdProvider.overrideWith(
              (_) => _FixedActivePropertyIdNotifier(7),
            ),
            permissionsProvider.overrideWith((_) async => _ownerPerms),
            residentsNotifierProvider.overrideWith(
              (_) => _StubResidentsNotifier(
                const ResidentsState(activePropertyId: 7, hasLoaded: true),
              ),
            ),
            roomsNotifierProvider.overrideWith(
              (_) => _StubRoomsNotifier(const RoomsState(propertyId: 7)),
            ),
          ],
          child: const MaterialApp(home: ResidentsHubPage(showBackButton: false)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('residents_back_button')), findsNothing);
    });
  });

  group('Group 2B — Staff My Today, Single Bell, Desktop Header, & Zero Voice UI', () {
    testWidgets(
      'Unlinked Housekeeping sees "Staff profile not linked — contact your admin" + room/ticket shortcuts, single bell -> /notifications, and zero voice UI',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final router = GoRouter(
          initialLocation: '/dashboard',
          routes: [
            GoRoute(
              path: '/dashboard',
              builder: (_, _) => const DashboardPage(),
            ),
            GoRoute(
              path: '/notifications',
              builder: (_, _) =>
                  const Scaffold(body: Text('Notifications Destination')),
            ),
            GoRoute(
              path: '/account',
              builder: (_, _) => const Scaffold(body: Text('Account Destination')),
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _OnlineConnectivityService(),
              ),
              authNotifierProvider.overrideWith(
                (_) => _StubAuthNotifier(
                  AuthState.authenticated(
                    user: _housekeepingUnlinkedUser,
                    accessToken: 'tok',
                  ),
                ),
              ),
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              permissionsProvider.overrideWith(
                (_) async => _housekeepingUnlinkedPerms,
              ),
              dashboardNotifierProvider.overrideWith((_) => DashboardNotifier()),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pumpAndSettle();

        // Mobile shows top-left Account tap
        expect(
          find.byKey(const Key('dashboard_header_account_tap')),
          findsOneWidget,
        );

        // Staff My Today shows unlinked profile card AND productive property shortcuts
        expect(find.byKey(const Key('staff_my_today_view')), findsOneWidget);
        expect(
          find.text('Staff profile not linked — contact your admin'),
          findsOneWidget,
        );
        expect(find.text('Housekeeping Board'), findsOneWidget);
        expect(find.text('Maintenance Tickets'), findsOneWidget);
        expect(find.text('Beds Board'), findsOneWidget);
        expect(find.text('New Check-In'), findsNothing);
        expect(find.text('Rent & Dues'), findsNothing);

        // Zero voice UI anywhere
        expect(find.text('Hands-Free Voice'), findsNothing);
        expect(find.byIcon(CupertinoIcons.mic), findsNothing);
        expect(find.byIcon(CupertinoIcons.mic_fill), findsNothing);

        // Single notification bell navigates directly to /notifications (no alerts sheet!)
        await tester.tap(find.byKey(const Key('dashboard_notifications_bell')));
        await tester.pumpAndSettle();
        expect(find.text('Notifications Destination'), findsOneWidget);
        expect(find.text('Live Property Alerts'), findsNothing);
      },
    );

    testWidgets(
      'Desktop (>= 840px) hides Home top-left Account tap and OperationsHubPage has zero voice command bar',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _OnlineConnectivityService(),
              ),
              authNotifierProvider.overrideWith(
                (_) => _StubAuthNotifier(
                  AuthState.authenticated(
                    user: _housekeepingLinkedUser,
                    accessToken: 'tok',
                  ),
                ),
              ),
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              permissionsProvider.overrideWith(
                (_) async => _housekeepingLinkedPerms,
              ),
              dashboardNotifierProvider.overrideWith((_) => DashboardNotifier()),
            ],
            child: const MaterialApp(home: DashboardPage()),
          ),
        );
        await tester.pumpAndSettle();

        // Desktop hides top-left Account tap (sidebar owns Account card)
        expect(
          find.byKey(const Key('dashboard_header_account_tap')),
          findsNothing,
        );
        expect(
          find.byKey(const Key('dashboard_header_static_identity')),
          findsOneWidget,
        );

        // Linked staff #42 sees My Cleaning Tasks & My Attendance, NOT unlinked warning
        expect(
          find.text('Staff profile not linked — contact your admin'),
          findsNothing,
        );
        expect(find.text('My Cleaning Tasks'), findsOneWidget);
        expect(find.text('My Attendance'), findsOneWidget);

        // OperationsHubPage has zero Voice Command Bar
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              permissionsProvider.overrideWith((_) async => _ownerPerms),
              operationsNotifierProvider.overrideWith(
                (_) => _StubOperationsNotifier(const OperationsState()),
              ),
              residentsNotifierProvider.overrideWith(
                (_) => _StubResidentsNotifier(
                  const ResidentsState(activePropertyId: 7),
                ),
              ),
            ],
            child: const MaterialApp(home: OperationsHubPage()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Quick Voice / Command Action'), findsNothing);
        expect(find.byIcon(CupertinoIcons.mic_fill), findsNothing);
      },
    );
  });

  group('Group 2B — Board Bed Action Permission Gating', () {
    const sampleRoom = RoomItemDto(
      roomId: 101,
      propertyId: 7,
      roomNumber: '101',
      floorId: 1,
      floorName: '1st Floor',
      monthlyRent: 8500,
    );
    const vacantBed = BedItemDto(
      bedId: 1,
      roomId: 101,
      propertyId: 7,
      bedNumber: '101-A',
      status: BedStatus.vacant,
      monthlyRent: 8500,
    );
    const occupiedBed = BedItemDto(
      bedId: 2,
      roomId: 101,
      propertyId: 7,
      bedNumber: '101-B',
      status: BedStatus.occupied,
      occupantName: 'Arjun Menon',
      monthlyRent: 8500,
    );

    Future<void> openSheet(
      WidgetTester tester, {
      required UserPermissionsSummary perms,
      required BedItemDto bed,
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            permissionsProvider.overrideWith((_) async => perms),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (ctx) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => showBedActionSheet(
                    context: ctx,
                    room: sampleRoom,
                    bed: bed,
                    onCheckIn: () {},
                    onViewRoomDetails: () {},
                    onCollectRent: () {},
                    onCheckOut: () {},
                    onEditBed: () {},
                    onArchiveBed: () async {},
                  ),
                  child: const Text('Open Bed Sheet'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open Bed Sheet'));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'Housekeeping (no booking/payment perms) sees ZERO Check-In, Collect Rent, Check-Out, Edit, or Archive bed actions',
      (tester) async {
        // Vacant bed -> Check-In hidden; View Room Details shown
        await openSheet(
          tester,
          perms: _housekeepingUnlinkedPerms,
          bed: vacantBed,
        );
        expect(find.text('Check-In Tenant'), findsNothing);
        expect(find.text('Edit Bed'), findsNothing);
        expect(find.text('Archive Bed'), findsNothing);
        expect(find.text('View Room Details'), findsOneWidget);

        // Occupied bed -> Collect Rent & Check-Out hidden; View Details shown
        await openSheet(
          tester,
          perms: _housekeepingUnlinkedPerms,
          bed: occupiedBed,
        );
        expect(find.text('Collect Rent'), findsNothing);
        expect(find.text('Check-Out'), findsNothing);
        expect(find.text('Edit Bed'), findsNothing);
        expect(find.text('View Details'), findsOneWidget);
      },
    );

    testWidgets(
      'Front Desk with booking perms but NO payment create sees Check-Out and Check-In, but hides Collect Rent',
      (tester) async {
        await openSheet(
          tester,
          perms: _frontDeskBookingOnlyPerms,
          bed: occupiedBed,
        );
        expect(find.text('Check-Out'), findsOneWidget);
        expect(find.text('Collect Rent'), findsNothing);
        expect(find.text('View Details'), findsOneWidget);

        await openSheet(
          tester,
          perms: _frontDeskBookingOnlyPerms,
          bed: vacantBed,
        );
        expect(find.text('Check-In Tenant'), findsOneWidget);
      },
    );

    testWidgets('Owner sees Check-In, Collect Rent, Check-Out, Edit Bed, and Archive Bed', (
      tester,
    ) async {
      await openSheet(tester, perms: _ownerPerms, bed: vacantBed);
      expect(find.text('Check-In Tenant'), findsOneWidget);
      expect(find.text('Edit Bed'), findsOneWidget);
      expect(find.text('Archive Bed'), findsOneWidget);

      await openSheet(tester, perms: _ownerPerms, bed: occupiedBed);
      expect(find.text('Collect Rent'), findsOneWidget);
      expect(find.text('Check-Out'), findsOneWidget);
      expect(find.text('View Details'), findsOneWidget);
      expect(find.text('Edit Bed'), findsOneWidget);
    });
  });
}
