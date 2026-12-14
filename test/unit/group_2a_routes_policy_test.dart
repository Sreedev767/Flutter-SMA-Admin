import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:admin_app/core/adaptive/domain/entities/adaptive_enums.dart';
import 'package:admin_app/core/connectivity/connectivity_notifier.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/router/app_router.dart';
import 'package:admin_app/core/router/route_policy.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/security/permissions/permissions_repository.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/features/authentication/application/auth_notifier.dart';
import 'package:admin_app/features/authentication/application/auth_state.dart';
import 'package:admin_app/features/authentication/domain/entities/user_model.dart';
import 'package:admin_app/features/authentication/infrastructure/dtos/user_dto.dart';
import 'package:admin_app/features/bookings/application/bookings_notifier.dart';
import 'package:admin_app/features/bookings/application/bookings_state.dart';
import 'package:admin_app/features/bookings/infrastructure/dtos/booking_dtos.dart';
import 'package:admin_app/features/bookings/presentation/pages/bookings_page.dart';
import 'package:admin_app/features/dashboard/application/dashboard_notifier.dart';
import 'package:admin_app/features/finance/application/finance_notifier.dart';
import 'package:admin_app/features/finance/application/finance_state.dart';
import 'package:admin_app/features/finance/presentation/pages/unified_finance_hub_page.dart';
import 'package:admin_app/features/operations/application/operations_notifier.dart';
import 'package:admin_app/features/operations/presentation/pages/operations_hub_page.dart';
import 'package:admin_app/features/properties/application/properties_notifier.dart';
import 'package:admin_app/features/properties/application/properties_state.dart';
import 'package:admin_app/features/report/application/providers/report_providers.dart';
import 'package:admin_app/features/residents/application/residents_notifier.dart';
import 'package:admin_app/features/residents/application/residents_state.dart';
import 'package:admin_app/features/rooms/application/rooms_notifier.dart';
import 'package:admin_app/features/rooms/application/rooms_state.dart';
import 'package:admin_app/features/staff/application/notifiers/staff_directory_notifier.dart';
import 'package:admin_app/features/staff/application/providers/staff_providers.dart';
import 'package:admin_app/features/staff/application/states/staff_directory_state.dart';
import 'package:admin_app/features/staff/domain/entities/staff_member.dart';
import 'package:admin_app/features/staff/domain/repositories/i_staff_repository.dart';
import 'package:admin_app/features/staff/presentation/widgets/staff_route_loader.dart';

class _MockDio extends Mock implements Dio {}

class _MockStaffRepository extends Mock implements IStaffRepository {}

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

class _MutableActivePropertyIdNotifier extends ActivePropertyIdNotifier {
  _MutableActivePropertyIdNotifier(int? initial) : super() {
    state = initial;
  }

  void setPropertyId(int? id) => state = id;
}

class _StubAuthNotifier extends StateNotifier<AuthState>
    implements AuthNotifier {
  _StubAuthNotifier(super.state);

  void setAuthState(AuthState next) => state = next;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubFinanceNotifier extends StateNotifier<FinanceState>
    implements FinanceNotifier {
  _StubFinanceNotifier(super.state);

  @override
  void selectSegment(FinanceHubSegment segment) {
    state = state.copyWith(activeSegment: segment);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubOperationsNotifier extends StateNotifier<OperationsState>
    implements OperationsNotifier {
  _StubOperationsNotifier(super.state);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubBookingsNotifier extends StateNotifier<BookingsState>
    implements BookingsNotifier {
  _StubBookingsNotifier(super.state);

  void setBookingsState(BookingsState next) => state = next;

  @override
  void selectStatus(BookingStatus status) {
    state = state.copyWith(selectedStatus: status);
  }

  @override
  Future<void> loadBookings({
    required int propertyId,
    bool isRefresh = false,
  }) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubPropertiesNotifier extends StateNotifier<PropertiesState>
    implements PropertiesNotifier {
  _StubPropertiesNotifier(super.state);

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

class _StubStaffDirectoryNotifier extends StateNotifier<StaffDirectoryState>
    implements StaffDirectoryNotifier {
  _StubStaffDirectoryNotifier(super.state);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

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

const _housekeepingLinkedUser = UserModel(
  userId: 30,
  staffId: 42,
  fullName: 'Kiran Housekeeping',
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

const _housekeepingUnlinkedUser = UserModel(
  userId: 31,
  fullName: 'Unlinked HK',
  email: 'hk2@dormin.app',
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

const _occupantUser = UserModel(
  userId: 88,
  fullName: 'Meera Resident',
  email: 'meera@dormin.app',
  role: 'Occupant',
  propertyType: 'Hostel',
  propertyId: 7,
  isAdmin: false,
  isStaff: false,
  isSuperSuperAdmin: false,
  isSuperAdmin: false,
  subscriptionStatus: true,
  subscriptionExpiry: false,
);

const _ownerPermissions = UserPermissionsSummary(
  userId: 1,
  role: 'Owner',
  isOwner: true,
  accessibleProperties: [
    AccessiblePropertyItem(
      propertyId: 7,
      propertyName: 'Emerald Hostel',
      propertyType: 'Hostel',
      isDefault: true,
    ),
  ],
);

const _managerPermissions = UserPermissionsSummary(
  userId: 10,
  staffId: 15,
  role: 'Manager',
  isOwner: false,
  menuPermissions: [
    MenuPermissionItem(
      menuKey: 'assets.staffs',
      canView: true,
      canCreate: true,
      canEdit: true,
    ),
    MenuPermissionItem(menuKey: 'assets.rooms', canView: true, canEdit: false),
    MenuPermissionItem(
      menuKey: 'booking',
      canView: true,
      canCreate: true,
      canEdit: true,
    ),
    MenuPermissionItem(menuKey: 'assets.payments', canView: true),
    MenuPermissionItem(menuKey: 'reports', canView: true),
  ],
);

const _managerWithRoomEditPermissions = UserPermissionsSummary(
  userId: 10,
  staffId: 15,
  role: 'Manager',
  isOwner: false,
  menuPermissions: [
    MenuPermissionItem(menuKey: 'assets.rooms', canView: true, canEdit: true),
    MenuPermissionItem(menuKey: 'assets.staffs', canView: true),
  ],
);

const _frontDeskPermissions = UserPermissionsSummary(
  userId: 20,
  staffId: 25,
  role: 'Receptionist',
  isOwner: false,
  menuPermissions: [
    MenuPermissionItem(
      menuKey: 'booking',
      canView: true,
      canCreate: true,
      canEdit: true,
    ),
    MenuPermissionItem(menuKey: 'assets.rooms', canView: true, canEdit: false),
    MenuPermissionItem(menuKey: 'assets.occupants', canView: true),
    MenuPermissionItem(menuKey: 'assets.payments', canView: true),
  ],
);

const _readOnlyFrontDeskPermissions = UserPermissionsSummary(
  userId: 20,
  staffId: 25,
  role: 'Receptionist',
  isOwner: false,
  menuPermissions: [
    MenuPermissionItem(menuKey: 'booking', canView: true),
    MenuPermissionItem(menuKey: 'assets.occupants', canView: true),
    MenuPermissionItem(menuKey: 'assets.rooms', canView: true),
  ],
);

const _housekeepingLinkedPermissions = UserPermissionsSummary(
  userId: 30,
  staffId: 42,
  role: 'Housekeeping',
  isOwner: false,
  menuPermissions: [
    MenuPermissionItem(menuKey: 'assets.rooms', canView: true, canEdit: false),
  ],
);

const _housekeepingUnlinkedPermissions = UserPermissionsSummary(
  userId: 31,
  role: 'Housekeeping',
  isOwner: false,
  menuPermissions: [
    MenuPermissionItem(menuKey: 'assets.rooms', canView: true, canEdit: false),
  ],
);

const _accountantPermissions = UserPermissionsSummary(
  userId: 40,
  role: 'Accountant',
  isOwner: false,
  menuPermissions: [
    MenuPermissionItem(menuKey: 'assets.payments', canView: true),
    MenuPermissionItem(menuKey: 'reports', canView: true),
  ],
);

const _sampleStaff42 = StaffMember(
  staffId: 42,
  fullName: 'Kiran Housekeeping',
  mobile: '9876543210',
  email: 'hk@dormin.app',
  role: 'Housekeeping',
  staffDeptId: 2,
  propertyId: 7,
);

const _sampleStaff99 = StaffMember(
  staffId: 99,
  fullName: 'Other Staff',
  mobile: '9998887776',
  email: 'other@dormin.app',
  role: 'Security',
  staffDeptId: 5,
  propertyId: 7,
);

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
  });

  group('Group 2A — RoutePolicy matrix (route x role x auth state)', () {
    test('/onboarding is removed and default-denied for all auth states', () {
      expect(RoutePolicy.match('/onboarding'), isNull);

      final unauth = RoutePolicy.evaluate(
        uri: Uri.parse('/onboarding'),
        authState: AuthState.unauthenticated(),
        permissionsAsync: const AsyncData(null),
        activeRole: RoleType.staff,
      );
      expect(unauth.kind, RouteAccessKind.redirect);
      expect(unauth.redirectTo, '/login');

      final authed = RoutePolicy.evaluate(
        uri: Uri.parse('/onboarding'),
        authState: AuthState.authenticated(
          user: _ownerUser,
          accessToken: 'tok',
        ),
        permissionsAsync: const AsyncData(_ownerPermissions),
        activeRole: RoleType.owner,
      );
      expect(authed.kind, RouteAccessKind.redirect);
      expect(authed.redirectTo, '/dashboard');
    });

    test('non-authenticated states block every new/changed Group 2A route', () {
      const routes = [
        '/properties/7/rooms',
        '/bookings?view=board',
        '/bookings?view=list',
        '/bookings?view=residents',
        '/reports',
        '/staff/new',
        '/staff/42',
        '/staff/42/edit',
        '/staff/42/attendance',
        '/staff/42/permissions',
        '/staff/42/salary',
        '/staff/42/tasks',
        '/staff/tasks',
        '/staff/salary',
      ];

      final statesAndTargets = <(AuthState, String)>[
        (AuthState.unauthenticated(), '/login'),
        (AuthState.sessionExpired(), '/login'),
        (AuthState.awaitingBiometric(isBiometricEnabled: true), '/login'),
        (AuthState.sessionLocked(), '/lock'),
        (AuthState.maintenance(), '/maintenance'),
        (AuthState.initial(), '/splash'),
      ];

      for (final (authState, expectedTarget) in statesAndTargets) {
        for (final route in routes) {
          final decision = RoutePolicy.evaluate(
            uri: Uri.parse(route),
            authState: authState,
            permissionsAsync: const AsyncData(_ownerPermissions),
            activeRole: RoleType.owner,
          );
          expect(
            decision.kind,
            RouteAccessKind.redirect,
            reason: '${authState.status} must block $route',
          );
          expect(
            decision.redirectTo,
            expectedTarget,
            reason: '${authState.status} on $route -> $expectedTarget',
          );
        }
      }
    });

    test('new protected routes fail CLOSED on loading, error, and null permissions', () {
      final ownerAuth = AuthState.authenticated(
        user: _ownerUser,
        accessToken: 'tok',
      );
      for (final route in [
        '/properties/7/rooms',
        '/staff/new',
        '/staff/42',
        '/staff/42/attendance',
        '/staff/42/tasks',
        '/staff/42/salary',
        '/reports',
      ]) {
        expect(
          RoutePolicy.evaluate(
            uri: Uri.parse(route),
            authState: ownerAuth,
            permissionsAsync: const AsyncLoading(),
            activeRole: RoleType.owner,
          ).kind,
          RouteAccessKind.checkingAccess,
          reason: '$route must wait while permissions load',
        );

        expect(
          RoutePolicy.evaluate(
            uri: Uri.parse(route),
            authState: ownerAuth,
            permissionsAsync: AsyncError(Exception('500'), StackTrace.empty),
            activeRole: RoleType.owner,
          ).kind,
          RouteAccessKind.accessDenied,
          reason: '$route must fail closed on error',
        );

        expect(
          RoutePolicy.evaluate(
            uri: Uri.parse(route),
            authState: ownerAuth,
            permissionsAsync: const AsyncData(null),
            activeRole: RoleType.owner,
          ).kind,
          RouteAccessKind.accessDenied,
          reason: '$route must fail closed when permissions are null',
        );
      }
    });

    test('Manager gains full staff management routes while staying blocked on Owner-only & room-setup without edit', () {
      final auth = AuthState.authenticated(
        user: _managerUser,
        accessToken: 'tok',
      );

      for (final allowedRoute in [
        '/staff',
        '/staff/new',
        '/staff/42',
        '/staff/42/edit',
        '/staff/42/attendance',
        '/staff/42/permissions',
        '/staff/42/salary',
        '/staff/42/tasks',
        '/staff/tasks',
        '/staff/salary',
        '/reports',
        '/finance?tab=reports',
        '/bookings?view=board',
        '/bookings?view=list',
      ]) {
        expect(
          RoutePolicy.evaluate(
            uri: Uri.parse(allowedRoute),
            authState: auth,
            permissionsAsync: const AsyncData(_managerPermissions),
            activeRole: RoleType.manager,
          ).kind,
          RouteAccessKind.allow,
          reason: 'Manager should be allowed on $allowedRoute',
        );
      }

      // Manager with only assets.staffs view still views /staff/42/permissions
      // (page renders read-only banner) but cannot open /staff/42/edit.
      expect(
        RoutePolicy.evaluate(
          uri: Uri.parse('/staff/42/permissions'),
          authState: auth,
          permissionsAsync: const AsyncData(_managerWithRoomEditPermissions),
          activeRole: RoleType.manager,
        ).kind,
        RouteAccessKind.allow,
      );
      expect(
        RoutePolicy.evaluate(
          uri: Uri.parse('/staff/42/edit'),
          authState: auth,
          permissionsAsync: const AsyncData(_managerWithRoomEditPermissions),
          activeRole: RoleType.manager,
        ).kind,
        RouteAccessKind.redirect,
      );

      // Owner-only routes remain denied to Manager.
      for (final ownerOnly in ['/operations/portfolio', '/operations/payouts']) {
        expect(
          RoutePolicy.evaluate(
            uri: Uri.parse(ownerOnly),
            authState: auth,
            permissionsAsync: const AsyncData(_managerPermissions),
            activeRole: RoleType.manager,
          ).kind,
          RouteAccessKind.redirect,
          reason: 'Manager must remain denied on $ownerOnly',
        );
      }

      // Room setup management `/properties/:propertyId/rooms` requires Owner OR assets.rooms edit.
      expect(
        RoutePolicy.evaluate(
          uri: Uri.parse('/properties/7/rooms'),
          authState: auth,
          permissionsAsync: const AsyncData(_managerPermissions),
          activeRole: RoleType.manager,
        ).kind,
        RouteAccessKind.redirect,
        reason: 'Manager without assets.rooms.edit must be denied /properties/7/rooms',
      );
      expect(
        RoutePolicy.evaluate(
          uri: Uri.parse('/properties/7/rooms'),
          authState: auth,
          permissionsAsync: const AsyncData(_managerWithRoomEditPermissions),
          activeRole: RoleType.manager,
        ).kind,
        RouteAccessKind.allow,
        reason: 'Manager WITH assets.rooms.edit is allowed /properties/7/rooms',
      );
    });

    test('Owner passes /properties/7/rooms and invalid propertyId/staffId segments redirect safely', () {
      final auth = AuthState.authenticated(
        user: _ownerUser,
        accessToken: 'tok',
      );

      expect(
        RoutePolicy.evaluate(
          uri: Uri.parse('/properties/7/rooms'),
          authState: auth,
          permissionsAsync: const AsyncData(_ownerPermissions),
          activeRole: RoleType.owner,
        ).kind,
        RouteAccessKind.allow,
      );

      final badProp = RoutePolicy.evaluate(
        uri: Uri.parse('/properties/abc/rooms'),
        authState: auth,
        permissionsAsync: const AsyncData(_ownerPermissions),
        activeRole: RoleType.owner,
      );
      expect(badProp.kind, RouteAccessKind.redirect);
      expect(badProp.redirectTo, '/properties');

      final badStaffSalary = RoutePolicy.evaluate(
        uri: Uri.parse('/staff/0/salary'),
        authState: auth,
        permissionsAsync: const AsyncData(_ownerPermissions),
        activeRole: RoleType.owner,
      );
      expect(badStaffSalary.kind, RouteAccessKind.redirect);
      expect(badStaffSalary.redirectTo, '/staff');
    });

    test('Front Desk accesses Bookings/Board/Residents/Dues but is denied Room Setup, Reports, and Staff', () {
      final auth = AuthState.authenticated(
        user: _frontDeskUser,
        accessToken: 'tok',
      );

      for (final allowed in [
        '/bookings',
        '/bookings?view=board',
        '/bookings?view=list',
        '/bookings?view=residents',
        '/bookings?action=new',
        '/bookings?action=checkout&roomId=101',
        '/residents?action=admit',
        '/finance?tab=dues',
      ]) {
        expect(
          RoutePolicy.evaluate(
            uri: Uri.parse(allowed),
            authState: auth,
            permissionsAsync: const AsyncData(_frontDeskPermissions),
            activeRole: RoleType.receptionist,
          ).kind,
          RouteAccessKind.allow,
          reason: 'Front desk should be allowed on $allowed',
        );
      }

      // Denied Room Setup (lacks assets.rooms.edit)
      expect(
        RoutePolicy.evaluate(
          uri: Uri.parse('/properties/7/rooms'),
          authState: auth,
          permissionsAsync: const AsyncData(_frontDeskPermissions),
          activeRole: RoleType.receptionist,
        ).kind,
        RouteAccessKind.redirect,
      );

      // Denied ?tab=reports -> stripped to /finance; /reports -> bounced to /finance
      final reportsTab = RoutePolicy.evaluate(
        uri: Uri.parse('/finance?tab=reports'),
        authState: auth,
        permissionsAsync: const AsyncData(_frontDeskPermissions),
        activeRole: RoleType.receptionist,
      );
      expect(reportsTab.kind, RouteAccessKind.redirect);
      expect(reportsTab.redirectTo, '/finance');

      final legacyReports = RoutePolicy.evaluate(
        uri: Uri.parse('/reports'),
        authState: auth,
        permissionsAsync: const AsyncData(_frontDeskPermissions),
        activeRole: RoleType.receptionist,
      );
      expect(legacyReports.kind, RouteAccessKind.redirect);
      expect(legacyReports.redirectTo, '/finance');

      // Denied staff directory & payroll
      for (final denied in ['/staff', '/staff/42', '/staff/salary', '/staff/tasks']) {
        expect(
          RoutePolicy.evaluate(
            uri: Uri.parse(denied),
            authState: auth,
            permissionsAsync: const AsyncData(_frontDeskPermissions),
            activeRole: RoleType.receptionist,
          ).kind,
          RouteAccessKind.redirect,
          reason: 'Front desk must be denied on $denied',
        );
      }
    });

    test('Housekeeping is scoped strictly to Board + own linked staffId tasks/attendance; unlinked stays blocked', () {
      final linkedAuth = AuthState.authenticated(
        user: _housekeepingLinkedUser,
        accessToken: 'tok',
      );

      // Board allowed; bare /bookings, ?view=list, ?view=residents, ?filter=arrivals
      // all redirect strictly to /bookings?view=board.
      expect(
        RoutePolicy.evaluate(
          uri: Uri.parse('/bookings?view=board'),
          authState: linkedAuth,
          permissionsAsync: const AsyncData(_housekeepingLinkedPermissions),
          activeRole: RoleType.housekeeping,
        ).kind,
        RouteAccessKind.allow,
      );
      for (final scopedToBoard in [
        '/bookings',
        '/bookings?view=list',
        '/bookings?view=residents',
        '/bookings?filter=arrivals',
      ]) {
        final d = RoutePolicy.evaluate(
          uri: Uri.parse(scopedToBoard),
          authState: linkedAuth,
          permissionsAsync: const AsyncData(_housekeepingLinkedPermissions),
          activeRole: RoleType.housekeeping,
        );
        expect(d.kind, RouteAccessKind.redirect, reason: scopedToBoard);
        expect(d.redirectTo, '/bookings?view=board', reason: scopedToBoard);
      }

      // Self tasks & attendance allowed; /staff/tasks redirects to /staff/42/tasks.
      final tasksRedirect = RoutePolicy.evaluate(
        uri: Uri.parse('/staff/tasks'),
        authState: linkedAuth,
        permissionsAsync: const AsyncData(_housekeepingLinkedPermissions),
        activeRole: RoleType.housekeeping,
      );
      expect(tasksRedirect.kind, RouteAccessKind.redirect);
      expect(tasksRedirect.redirectTo, '/staff/42/tasks');

      expect(
        RoutePolicy.evaluate(
          uri: Uri.parse('/staff/42/tasks'),
          authState: linkedAuth,
          permissionsAsync: const AsyncData(_housekeepingLinkedPermissions),
          activeRole: RoleType.housekeeping,
        ).kind,
        RouteAccessKind.allow,
      );
      expect(
        RoutePolicy.evaluate(
          uri: Uri.parse('/staff/42/attendance'),
          authState: linkedAuth,
          permissionsAsync: const AsyncData(_housekeepingLinkedPermissions),
          activeRole: RoleType.housekeeping,
        ).kind,
        RouteAccessKind.allow,
      );

      // Cross-staff isolation: another staff member #99 is strictly DENIED.
      for (final otherStaff in ['/staff/99/tasks', '/staff/99/attendance']) {
        expect(
          RoutePolicy.evaluate(
            uri: Uri.parse(otherStaff),
            authState: linkedAuth,
            permissionsAsync: const AsyncData(_housekeepingLinkedPermissions),
            activeRole: RoleType.housekeeping,
          ).kind,
          RouteAccessKind.redirect,
          reason: 'Housekeeping #42 must be denied $otherStaff',
        );
      }

      // Unlinked Housekeeping (`staffId == null`) is DENIED on all task & attendance paths.
      final unlinkedAuth = AuthState.authenticated(
        user: _housekeepingUnlinkedUser,
        accessToken: 'tok',
      );
      for (final unlinkedDenied in [
        '/staff/tasks',
        '/staff/42/tasks',
        '/staff/42/attendance',
      ]) {
        expect(
          RoutePolicy.evaluate(
            uri: Uri.parse(unlinkedDenied),
            authState: unlinkedAuth,
            permissionsAsync: const AsyncData(_housekeepingUnlinkedPermissions),
            activeRole: RoleType.housekeeping,
          ).kind,
          RouteAccessKind.redirect,
          reason: 'Unlinked housekeeping must be denied $unlinkedDenied',
        );
      }
    });

    test('Accountant accesses payroll & reports, Occupant stays isolated to /occupant', () {
      final acctAuth = AuthState.authenticated(
        user: _accountantUser,
        accessToken: 'tok',
      );
      expect(
        RoutePolicy.evaluate(
          uri: Uri.parse('/staff/salary'),
          authState: acctAuth,
          permissionsAsync: const AsyncData(_accountantPermissions),
          activeRole: RoleType.accountant,
        ).kind,
        RouteAccessKind.allow,
      );
      expect(
        RoutePolicy.evaluate(
          uri: Uri.parse('/staff/42/salary'),
          authState: acctAuth,
          permissionsAsync: const AsyncData(_accountantPermissions),
          activeRole: RoleType.accountant,
        ).kind,
        RouteAccessKind.allow,
      );
      expect(
        RoutePolicy.evaluate(
          uri: Uri.parse('/staff/0/salary'),
          authState: acctAuth,
          permissionsAsync: const AsyncData(_accountantPermissions),
          activeRole: RoleType.accountant,
        ).redirectTo,
        '/dashboard',
      );
      expect(
        RoutePolicy.evaluate(
          uri: Uri.parse('/staff'),
          authState: acctAuth,
          permissionsAsync: const AsyncData(_accountantPermissions),
          activeRole: RoleType.accountant,
        ).kind,
        RouteAccessKind.redirect,
      );

      final occupantAuth = AuthState.authenticated(
        user: _occupantUser,
        accessToken: 'tok',
      );
      for (final blocked in ['/properties/7/rooms', '/staff/42', '/bookings?view=board']) {
        final d = RoutePolicy.evaluate(
          uri: Uri.parse(blocked),
          authState: occupantAuth,
          permissionsAsync: const AsyncData(null),
          activeRole: RoleType.staff,
        );
        expect(d.kind, RouteAccessKind.redirect);
        expect(d.redirectTo, '/occupant');
      }
    });
  });

  group('Group 2A — BookingsRouteView.resolve & GoRouter redirects', () {
    test('BookingsRouteView defaults to board for Hostel/PG and list for Hotel/Stay', () {
      expect(
        BookingsRouteView.resolve(propertyType: PropertyType.hostel),
        BookingsRouteView.board,
      );
      expect(
        BookingsRouteView.resolve(
          propertyType: PropertyType.fromString('PG'),
        ),
        BookingsRouteView.board,
      );
      expect(
        BookingsRouteView.resolve(propertyType: PropertyType.hotel),
        BookingsRouteView.list,
      );
      expect(
        BookingsRouteView.resolve(propertyType: PropertyType.stay),
        BookingsRouteView.list,
      );

      // Explicit ?view= always wins
      expect(
        BookingsRouteView.resolve(
          rawView: 'list',
          propertyType: PropertyType.hostel,
        ),
        BookingsRouteView.list,
      );
      expect(
        BookingsRouteView.resolve(
          rawView: 'board',
          propertyType: PropertyType.hotel,
        ),
        BookingsRouteView.board,
      );
      expect(
        BookingsRouteView.resolve(
          rawView: 'residents',
          propertyType: PropertyType.hostel,
        ),
        BookingsRouteView.residents,
      );

      // Action/filter/unit target without explicit view forces list
      expect(
        BookingsRouteView.resolve(
          propertyType: PropertyType.hostel,
          action: 'checkout',
          roomId: 101,
        ),
        BookingsRouteView.list,
      );
      expect(
        BookingsRouteView.resolve(
          propertyType: PropertyType.hostel,
          filter: 'arrivals',
        ),
        BookingsRouteView.list,
      );
    });

    testWidgets('GoRouter executes canonical redirects for /rooms, /reports, ?action=admit/new, and legacy /staff/*', (
      tester,
    ) async {
      final container = ProviderContainer(
        overrides: [
          connectivityServiceProvider.overrideWithValue(
            _OnlineConnectivityService(),
          ),
          authNotifierProvider.overrideWith(
            (_) => _StubAuthNotifier(
              AuthState.authenticated(user: _ownerUser, accessToken: 'tok'),
            ),
          ),
          activePropertyIdProvider.overrideWith(
            (_) => _MutableActivePropertyIdNotifier(7),
          ),
          permissionsProvider.overrideWith((_) async => _ownerPermissions),
          dashboardNotifierProvider.overrideWith((_) => DashboardNotifier()),
          financeNotifierProvider.overrideWith(
            (_) => _StubFinanceNotifier(const FinanceState(propertyId: 7)),
          ),
          bookingsNotifierProvider.overrideWith(
            (_) => _StubBookingsNotifier(const BookingsState(propertyId: 7)),
          ),
          residentsNotifierProvider.overrideWith(
            (_) => _StubResidentsNotifier(const ResidentsState(activePropertyId: 7)),
          ),
          roomsNotifierProvider.overrideWith(
            (_) => _StubRoomsNotifier(const RoomsState(propertyId: 7)),
          ),
          operationsNotifierProvider.overrideWith(
            (_) => _StubOperationsNotifier(const OperationsState()),
          ),
          propertiesNotifierProvider.overrideWith(
            (_) => _StubPropertiesNotifier(const PropertiesState()),
          ),
        ],
      );
      addTearDown(container.dispose);

      // Prime permissionsProvider so RoutePolicy evaluates immediately.
      await container.read(permissionsProvider.future);
      final router = container.read(routerProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump();

      // 1. /rooms?floor=2 -> /bookings?floor=2&view=board
      router.go('/rooms?floor=2');
      await tester.pump();
      expect(router.routerDelegate.currentConfiguration.uri.path, '/bookings');
      expect(
        router.routerDelegate.currentConfiguration.uri.queryParameters['view'],
        'board',
      );
      expect(
        router.routerDelegate.currentConfiguration.uri.queryParameters['floor'],
        '2',
      );

      // 2. /reports -> /finance?tab=reports
      router.go('/reports');
      await tester.pump();
      expect(router.routerDelegate.currentConfiguration.uri.path, '/finance');
      expect(
        router.routerDelegate.currentConfiguration.uri.queryParameters['tab'],
        'reports',
      );

      // 3. /residents?action=admit&roomId=5&bedId=2 -> /bookings/check-in?roomId=5&bedId=2
      router.go('/residents?action=admit&roomId=5&bedId=2');
      await tester.pump();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/bookings/check-in',
      );
      expect(
        router.routerDelegate.currentConfiguration.uri.queryParameters['roomId'],
        '5',
      );
      expect(
        router.routerDelegate.currentConfiguration.uri.queryParameters['bedId'],
        '2',
      );

      // 4. /bookings?action=new&roomId=9 -> /bookings/check-in?roomId=9
      router.go('/bookings?action=new&roomId=9');
      await tester.pump();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/bookings/check-in',
      );
      expect(
        router.routerDelegate.currentConfiguration.uri.queryParameters['roomId'],
        '9',
      );

      // 5. Legacy /staff/add -> /staff/new (without extra), /staff/42/edit (with extra)
      router.go('/staff/add');
      await tester.pump();
      expect(router.routerDelegate.currentConfiguration.uri.path, '/staff/new');

      router.go('/staff/add', extra: _sampleStaff42);
      await tester.pump();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/staff/42/edit',
      );

      // 6. Legacy /staff/details|attendance|permissions redirect to canonical path-param routes
      router.go('/staff/details', extra: _sampleStaff42);
      await tester.pump();
      expect(router.routerDelegate.currentConfiguration.uri.path, '/staff/42');

      router.go('/staff/attendance', extra: _sampleStaff42);
      await tester.pump();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/staff/42/attendance',
      );

      router.go('/staff/permissions', extra: _sampleStaff42);
      await tester.pump();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/staff/42/permissions',
      );

      router.go('/staff/details');
      await tester.pump();
      expect(router.routerDelegate.currentConfiguration.uri.path, '/staff');

      // Dispose mounted pages cleanly so flutter_animate timers do not linger.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('read-only staff hitting /residents?action=admit or /bookings?action=new is NOT redirected to check-in', (
      tester,
    ) async {
      final container = ProviderContainer(
        overrides: [
          connectivityServiceProvider.overrideWithValue(
            _OnlineConnectivityService(),
          ),
          authNotifierProvider.overrideWith(
            (_) => _StubAuthNotifier(
              AuthState.authenticated(user: _frontDeskUser, accessToken: 'tok'),
            ),
          ),
          activePropertyIdProvider.overrideWith(
            (_) => _MutableActivePropertyIdNotifier(7),
          ),
          permissionsProvider.overrideWith(
            (_) async => _readOnlyFrontDeskPermissions,
          ),
          dashboardNotifierProvider.overrideWith((_) => DashboardNotifier()),
          bookingsNotifierProvider.overrideWith(
            (_) => _StubBookingsNotifier(const BookingsState(propertyId: 7)),
          ),
          residentsNotifierProvider.overrideWith(
            (_) => _StubResidentsNotifier(const ResidentsState(activePropertyId: 7)),
          ),
          roomsNotifierProvider.overrideWith(
            (_) => _StubRoomsNotifier(const RoomsState(propertyId: 7)),
          ),
          propertiesNotifierProvider.overrideWith(
            (_) => _StubPropertiesNotifier(const PropertiesState()),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(permissionsProvider.future);
      final router = container.read(routerProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pump();

      router.go('/residents?action=admit&roomId=5');
      await tester.pump();
      expect(router.routerDelegate.currentConfiguration.uri.path, '/residents');
      expect(
        router.routerDelegate.currentConfiguration.uri.queryParameters,
        isEmpty,
      );

      router.go('/bookings?action=new&roomId=5');
      await tester.pump();
      expect(router.routerDelegate.currentConfiguration.uri.path, '/bookings');
      expect(
        router.routerDelegate.currentConfiguration.uri.queryParameters,
        isEmpty,
      );

      // Dispose mounted pages cleanly so flutter_animate timers do not linger.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
    });
  });

  group('Group 2A — staffByIdProvider & StaffRouteLoader (BUG-22)', () {
    test('staffByIdProvider returns cached member from directory with zero extra getStaff calls', () async {
      final repo = _MockStaffRepository();
      final container = ProviderContainer(
        overrides: [
          currentPropertyIdProvider.overrideWithValue(7),
          staffRepositoryProvider.overrideWithValue(repo),
          staffDirectoryNotifierProvider.overrideWith(
            (_) => _StubStaffDirectoryNotifier(
              const StaffDirectoryState(staffMembers: [_sampleStaff42]),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      // Keep directory provider active so ref.exists() sees it.
      final sub = container.listen(staffDirectoryNotifierProvider, (_, _) {});
      addTearDown(sub.close);

      final result = await container.read(staffByIdProvider(42).future);
      expect(result, equals(_sampleStaff42));
      verifyNever(
        () => repo.getStaff(
          propertyId: any(named: 'propertyId'),
          staffId: any(named: 'staffId'),
        ),
      );
    });

    test('staffByIdProvider fetches from GetStaff on cold reload and returns null when staffId does not match', () async {
      final repo = _MockStaffRepository();
      when(
        () => repo.getStaff(propertyId: 7, staffId: 42),
      ).thenAnswer((_) async => const [_sampleStaff42]);
      when(
        () => repo.getStaff(propertyId: 7, staffId: 777),
      ).thenAnswer((_) async => const [_sampleStaff99]);

      final container = ProviderContainer(
        overrides: [
          currentPropertyIdProvider.overrideWithValue(7),
          staffRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      final found = await container.read(staffByIdProvider(42).future);
      expect(found, equals(_sampleStaff42));

      // Even if backend returns another staff record, staffByIdProvider must NOT substitute it.
      final missing = await container.read(staffByIdProvider(777).future);
      expect(missing, isNull);
    });

    testWidgets('StaffRouteLoader renders resolved member on cold load and shows not-found instead of dummy staff', (
      tester,
    ) async {
      final repo = _MockStaffRepository();
      when(
        () => repo.getStaff(propertyId: 7, staffId: 42),
      ).thenAnswer((_) async => const [_sampleStaff42]);
      when(
        () => repo.getStaff(propertyId: 7, staffId: 999),
      ).thenAnswer((_) async => const []);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentPropertyIdProvider.overrideWithValue(7),
            staffRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            home: StaffRouteLoader(
              staffId: 42,
              builder: (staff) => Scaffold(body: Text('Loaded: ${staff.fullName}')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Loaded: Kiran Housekeeping'), findsOneWidget);

      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            currentPropertyIdProvider.overrideWithValue(7),
            staffRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            home: StaffRouteLoader(
              staffId: 999,
              builder: (staff) => Scaffold(body: Text('Mobile: ${staff.mobile}')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('staff_route_not_found')), findsOneWidget);
      expect(find.textContaining('0000000000'), findsNothing);
    });
  });

  group('Group 2A — Nullable staffId parsing (Decision #7)', () {
    test('UserDto, UserModel, and PermissionsRepository parse positive staffId and return null when missing/<=0', () async {
      final withStaffId = UserDto.fromJson({
        'userId': 30,
        'staffId': 42,
        'fullName': 'Kiran',
        'email': 'hk@dormin.app',
        'role': 'Housekeeping',
      }).toDomain();
      expect(withStaffId.staffId, 42);

      final withoutStaffId = UserDto.fromJson({
        'userId': 31,
        'fullName': 'Unlinked',
        'email': 'hk2@dormin.app',
        'role': 'Housekeeping',
      }).toDomain();
      expect(withoutStaffId.staffId, isNull);

      final zeroStaffId = UserDto.fromJson({
        'userId': 32,
        'StaffId': 0,
        'fullName': 'Zero',
        'email': 'z@dormin.app',
        'role': 'Staff',
      }).toDomain();
      expect(zeroStaffId.staffId, isNull);

      final mockDio = _MockDio();
      when(
        () => mockDio.get(
          '/api/Auth/me/permissions',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/api/Auth/me/permissions'),
          data: {
            'data': {
              'userId': 30,
              'staffId': 42,
              'role': 'Housekeeping',
              'isOwner': false,
              'menuPermissions': [],
            },
          },
        ),
      );

      final repo = PermissionsRepository(mockDio);
      final parsed = await repo.fetchPermissions(propertyId: 7);
      expect(parsed.staffId, 42);

      when(
        () => mockDio.get(
          '/api/Auth/me/permissions',
          queryParameters: any(named: 'queryParameters'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/api/Auth/me/permissions'),
          data: {
            'data': {
              'userId': 31,
              'role': 'Housekeeping',
              'isOwner': false,
              'menuPermissions': [],
            },
          },
        ),
      );
      final unlinked = await repo.fetchPermissions(propertyId: 7);
      expect(unlinked.staffId, isNull);
    });

    test('resolvedStaffIdProvider prefers permissions.staffId, falls back to user.staffId, else null', () async {
      final container = ProviderContainer(
        overrides: [
          authNotifierProvider.overrideWith(
            (_) => _StubAuthNotifier(
              AuthState.authenticated(
                user: _housekeepingUnlinkedUser,
                accessToken: 'tok',
              ),
            ),
          ),
          permissionsProvider.overrideWith(
            (_) async => _housekeepingUnlinkedPermissions,
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(permissionsProvider.future);
      expect(container.read(resolvedStaffIdProvider), isNull);

      final linkedContainer = ProviderContainer(
        overrides: [
          authNotifierProvider.overrideWith(
            (_) => _StubAuthNotifier(
              AuthState.authenticated(
                user: _housekeepingUnlinkedUser,
                accessToken: 'tok',
              ),
            ),
          ),
          permissionsProvider.overrideWith(
            (_) async => _housekeepingLinkedPermissions,
          ),
        ],
      );
      addTearDown(linkedContainer.dispose);
      await linkedContainer.read(permissionsProvider.future);
      expect(linkedContainer.read(resolvedStaffIdProvider), 42);
    });
  });

  group('Group 2A — didUpdateWidget & Bookings handled-key timing (BUG-21)', () {
    testWidgets('UnifiedFinanceHubPage switches segment on repeated ?tab= deep links', (
      tester,
    ) async {
      final financeNotifier = _StubFinanceNotifier(
        const FinanceState(propertyId: 7),
      );
      final tabNotifier = ValueNotifier<String?>('overview');
      addTearDown(tabNotifier.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            connectivityServiceProvider.overrideWithValue(
              _OnlineConnectivityService(),
            ),
            activePropertyIdProvider.overrideWith(
              (_) => _MutableActivePropertyIdNotifier(7),
            ),
            permissionsProvider.overrideWith((_) async => _ownerPermissions),
            financeNotifierProvider.overrideWith((_) => financeNotifier),
          ],
          child: MaterialApp(
            home: ValueListenableBuilder<String?>(
              valueListenable: tabNotifier,
              builder: (_, tab, _) => UnifiedFinanceHubPage(initialTab: tab),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(financeNotifier.state.activeSegment, FinanceHubSegment.overview);

      tabNotifier.value = 'reports';
      await tester.pumpAndSettle();
      expect(financeNotifier.state.activeSegment, FinanceHubSegment.reports);

      tabNotifier.value = 'dues';
      await tester.pumpAndSettle();
      expect(financeNotifier.state.activeSegment, FinanceHubSegment.rentAndDues);
    });

    testWidgets('OperationsHubPage switches tab on repeated ?tab= deep links', (
      tester,
    ) async {
      final tabNotifier = ValueNotifier<String?>('housekeeping');
      addTearDown(tabNotifier.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            activePropertyIdProvider.overrideWith(
              (_) => _MutableActivePropertyIdNotifier(7),
            ),
            permissionsProvider.overrideWith((_) async => _ownerPermissions),
            operationsNotifierProvider.overrideWith(
              (_) => _StubOperationsNotifier(const OperationsState()),
            ),
            residentsNotifierProvider.overrideWith(
              (_) => _StubResidentsNotifier(const ResidentsState(activePropertyId: 7)),
            ),
          ],
          child: MaterialApp(
            home: ValueListenableBuilder<String?>(
              valueListenable: tabNotifier,
              builder: (_, tab, _) => OperationsHubPage(initialTab: tab),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<CupertinoSlidingSegmentedControl<int>>(
              find.byType(CupertinoSlidingSegmentedControl<int>),
            )
            .groupValue,
        0,
      );

      tabNotifier.value = 'maintenance';
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<CupertinoSlidingSegmentedControl<int>>(
              find.byType(CupertinoSlidingSegmentedControl<int>),
            )
            .groupValue,
        1,
      );

      tabNotifier.value = 'kitchen';
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<CupertinoSlidingSegmentedControl<int>>(
              find.byType(CupertinoSlidingSegmentedControl<int>),
            )
            .groupValue,
        2,
      );

      tabNotifier.value = 'tax';
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<CupertinoSlidingSegmentedControl<int>>(
              find.byType(CupertinoSlidingSegmentedControl<int>),
            )
            .groupValue,
        3,
      );
    });

    testWidgets('BookingsPage waits until propertyId & bookings hydrate before consuming ?action=checkout, and applies repeated ?filter=', (
      tester,
    ) async {
      final propertyIdNotifier = _MutableActivePropertyIdNotifier(null);
      final bookingsNotifier = _StubBookingsNotifier(
        const BookingsState(propertyId: null, isLoading: true, hasLoaded: false),
      );
      final filterNotifier = ValueNotifier<String?>('active');
      addTearDown(filterNotifier.dispose);

      const liveBooking = BookingItemDto(
        bookingId: 501,
        bookingCode: 'BK-501',
        propertyId: 7,
        roomId: 101,
        roomNumber: '101',
        bedId: 2,
        bedNumber: 'B2',
        tenantName: 'Arjun Menon',
        tenantPhone: '9876543210',
        status: BookingStatus.active,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            connectivityServiceProvider.overrideWithValue(
              _OnlineConnectivityService(),
            ),
            activePropertyIdProvider.overrideWith((_) => propertyIdNotifier),
            permissionsProvider.overrideWith((_) async => _ownerPermissions),
            bookingsNotifierProvider.overrideWith((_) => bookingsNotifier),
            propertiesNotifierProvider.overrideWith(
              (_) => _StubPropertiesNotifier(const PropertiesState()),
            ),
          ],
          child: MaterialApp(
            home: ValueListenableBuilder<String?>(
              valueListenable: filterNotifier,
              builder: (_, filter, _) => BookingsPage(
                initialAction: 'checkout',
                preselectedRoomId: 101,
                preselectedBedId: 2,
                initialFilter: filter,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      // Still loading with null propertyId: checkout sheet must NOT have fired or been dropped.
      expect(find.text('Check-Out Settlement'), findsNothing);
      expect(find.text('No active booking found for the selected bed.'), findsNothing);

      // Hydrate propertyId and bookings -> checkout sheet opens now!
      propertyIdNotifier.setPropertyId(7);
      bookingsNotifier.setBookingsState(
        const BookingsState(
          propertyId: 7,
          bookings: [liveBooking],
          isLoading: false,
          hasLoaded: true,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Arjun Menon'), findsWidgets);

      // Dismiss checkout modal if open, then test repeated ?filter=arrivals via didUpdateWidget.
      if (Navigator.of(tester.element(find.byType(BookingsPage))).canPop()) {
        Navigator.of(tester.element(find.byType(BookingsPage))).pop();
        await tester.pumpAndSettle();
      }

      filterNotifier.value = 'arrivals';
      await tester.pumpAndSettle();
      expect(bookingsNotifier.state.selectedStatus, BookingStatus.upcoming);
    });
  });
}
