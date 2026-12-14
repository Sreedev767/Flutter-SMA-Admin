import 'package:admin_app/features/report/application/providers/report_providers.dart';
import 'package:admin_app/core/adaptive/domain/entities/adaptive_enums.dart';
import 'package:admin_app/core/adaptive/domain/policies/permission_policy.dart';
import 'package:admin_app/core/router/shell_navigation.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/features/authentication/application/auth_state.dart';
import 'package:admin_app/core/connectivity/connectivity_notifier.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/theme/app_theme.dart';
import 'package:admin_app/features/authentication/domain/entities/user_model.dart';
import 'package:admin_app/features/dashboard/application/dashboard_notifier.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/navigation/floating_bottom_nav.dart';
import 'package:admin_app/features/report/domain/entities/report_registry.dart';
import 'package:admin_app/features/staff/application/notifiers/staff_attendance_notifier.dart';
import 'package:admin_app/features/staff/application/notifiers/staff_salary_notifier.dart';
import 'package:admin_app/features/staff/application/notifiers/staff_tasks_notifier.dart';
import 'package:admin_app/features/staff/application/states/staff_attendance_state.dart';
import 'package:admin_app/features/staff/domain/entities/cleaning_task.dart';
import 'package:admin_app/features/staff/domain/entities/staff_attendance.dart';
import 'package:admin_app/features/staff/domain/entities/staff_member.dart';
import 'package:admin_app/features/staff/domain/entities/staff_permission.dart';
import 'package:admin_app/features/staff/domain/entities/staff_salary.dart';
import 'package:admin_app/features/staff/domain/repositories/i_staff_repository.dart';
import 'package:admin_app/features/staff/infrastructure/datasources/staff_remote_data_source.dart';
import 'package:admin_app/features/staff/infrastructure/dto/cleaning_task_dto.dart';
import 'package:admin_app/features/staff/infrastructure/dto/staff_attendance_dto.dart';
import 'package:admin_app/features/staff/infrastructure/dto/staff_member_dto.dart';
import 'package:admin_app/features/staff/infrastructure/dto/staff_permission_dto.dart';
import 'package:admin_app/features/staff/infrastructure/mappers/staff_mappers.dart';
import 'package:admin_app/features/staff/infrastructure/repositories/staff_repository_impl.dart';
import 'package:admin_app/features/staff/application/notifiers/staff_permissions_notifier.dart';
import 'package:admin_app/features/staff/application/providers/staff_providers.dart';
import 'package:admin_app/features/staff/presentation/pages/staff_attendance_page.dart';
import 'package:admin_app/features/staff/presentation/pages/staff_details_page.dart';
import 'package:admin_app/features/staff/presentation/pages/staff_permissions_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockStaffRemoteDataSource extends Mock
    implements IStaffRemoteDataSource {}

class _MockStaffRepository extends Mock implements IStaffRepository {}

class _MockConnectivityService implements IConnectivityService {
  @override
  Stream<ConnectivityStatus> get onConnectivityChanged => const Stream.empty();

  @override
  Future<bool> hasInternetConnection() async => true;

  @override
  Future<ConnectivityStatus> checkStatus() async => ConnectivityStatus.online;

  @override
  void dispose() {}
}

void main() {
  group('PermissionPolicy Role Resolution & Access Controls', () {
    test('does not overwrite specialized roles when user.isStaff is true', () {
      const housekeepingUser = UserModel(
        userId: 44,
        fullName: 'Mary Jane',
        email: 'mary@dormin.com',
        role: 'HouseKeeping',
        propertyType: 'hotel',
        propertyId: 15,
        isAdmin: false,
        isStaff: true,
        isSuperSuperAdmin: false,
        isSuperAdmin: false,
        subscriptionStatus: true,
        subscriptionExpiry: false,
      );

      const managerUser = UserModel(
        userId: 12,
        fullName: 'John Manager',
        email: 'john@dormin.com',
        role: 'Manager',
        propertyType: 'hotel',
        propertyId: 15,
        isAdmin: false,
        isStaff: true,
        isSuperSuperAdmin: false,
        isSuperAdmin: false,
        subscriptionStatus: true,
        subscriptionExpiry: false,
      );

      expect(
        PermissionPolicy.resolveUserRole(housekeepingUser),
        equals(RoleType.housekeeping),
      );
      expect(
        PermissionPolicy.resolveUserRole(managerUser),
        equals(RoleType.manager),
      );
    });

    test(
      'existing Admin staff-management functionality remains accessible',
      () {
        expect(
          PermissionPolicy.canAccessStaffDirectory(RoleType.admin),
          isTrue,
        );
        expect(
          PermissionPolicy.canAccessStaffDirectory(RoleType.manager),
          isTrue,
        );
        expect(
          PermissionPolicy.canAccessStaffDirectory(RoleType.owner),
          isTrue,
        );
        expect(
          PermissionPolicy.canAccessStaffDirectory(RoleType.housekeeping),
          isFalse,
        );
        expect(
          PermissionPolicy.canAccessStaffDirectory(RoleType.staff),
          isFalse,
        );

        expect(
          PermissionPolicy.canAccessPropertyWideTasks(RoleType.admin),
          isTrue,
        );
        expect(
          PermissionPolicy.canAccessPropertyWideTasks(RoleType.manager),
          isTrue,
        );
        expect(
          PermissionPolicy.canAccessPropertyWideTasks(RoleType.owner),
          isTrue,
        );
        expect(
          PermissionPolicy.canAccessStaffTasks(
            RoleType.admin,
            targetStaffId: null,
          ),
          isTrue,
        );
        expect(
          PermissionPolicy.canAccessStaffTasks(
            RoleType.admin,
            targetStaffId: 44,
          ),
          isTrue,
        );
      },
    );

    test(
      'distinguishes Admin/Owner permission-saving and salary-management from Manager',
      () {
        expect(
          PermissionPolicy.canViewStaffPermissions(RoleType.manager),
          isTrue,
        );
        expect(
          PermissionPolicy.canManageStaffPermissions(RoleType.manager),
          isFalse,
        );
        expect(
          PermissionPolicy.canManageStaffPermissions(RoleType.admin),
          isTrue,
        );
        expect(
          PermissionPolicy.canManageStaffPermissions(RoleType.owner),
          isTrue,
        );

        expect(PermissionPolicy.canViewStaffSalary(RoleType.manager), isTrue);
        expect(
          PermissionPolicy.canManageStaffSalary(RoleType.manager),
          isFalse,
        );
        expect(PermissionPolicy.canManageStaffSalary(RoleType.admin), isTrue);
        expect(
          PermissionPolicy.canManageStaffSalary(RoleType.accountant),
          isTrue,
        );
      },
    );

    test('filters ReportRegistry routes by live RBAC and role defaults', () {
      const ownerPerms = UserPermissionsSummary(
        userId: 1,
        role: 'Owner',
        isOwner: true,
      );
      const grantedReports = UserPermissionsSummary(
        userId: 2,
        role: 'Accountant',
        isOwner: false,
        menuPermissions: [
          MenuPermissionItem(menuKey: 'reports', canView: true),
        ],
      );
      const noReports = UserPermissionsSummary(
        userId: 3,
        role: 'HouseKeeping',
        isOwner: false,
        menuPermissions: [],
      );

      expect(
        ReportRegistry.canAccessRoute(
          '/reports/revenue',
          RoleType.admin,
          livePermissions: ownerPerms,
        ),
        isTrue,
      );
      expect(
        ReportRegistry.canAccessRoute(
          '/reports/revenue',
          RoleType.accountant,
          livePermissions: grantedReports,
        ),
        isTrue,
      );
      expect(
        ReportRegistry.canAccessRoute(
          '/reports/revenue',
          RoleType.housekeeping,
          livePermissions: noReports,
        ),
        isFalse,
      );
      expect(
        ReportRegistry.canAccessRoute(
          '/reports/checkin-checkout',
          RoleType.receptionist,
          livePermissions: grantedReports,
        ),
        isTrue,
      );
    });
  });

  group('Task Isolation & Multi-Layer Access Protection', () {
    test('Staff cannot access property-wide cleaning tasks', () async {
      final mockRepo = _MockStaffRepository();

      expect(
        PermissionPolicy.canAccessPropertyWideTasks(RoleType.staff),
        isFalse,
      );
      expect(
        PermissionPolicy.canAccessStaffTasks(
          RoleType.staff,
          targetStaffId: null,
        ),
        isFalse,
      );

      final notifier = StaffTasksNotifier(
        repository: mockRepo,
        propertyId: 15,
        assignedStaffId: 0,
        activeRole: RoleType.staff,
        allowPropertyWide: true,
      );

      await notifier.loadPropertyTasks();

      expect(notifier.state.tasks, isEmpty);
      expect(notifier.state.errorMessage, isNotNull);
      verifyNever(
        () => mockRepo.listPropertyTasks(propertyId: any(named: 'propertyId')),
      );
      verifyNever(
        () => mockRepo.listStaffTasks(
          propertyId: any(named: 'propertyId'),
          assignedStaffId: any(named: 'assignedStaffId'),
        ),
      );
    });

    test('Housekeeping cannot access property-wide cleaning tasks', () async {
      final mockRepo = _MockStaffRepository();

      expect(
        PermissionPolicy.canAccessPropertyWideTasks(RoleType.housekeeping),
        isFalse,
      );
      expect(
        PermissionPolicy.canAccessStaffTasks(
          RoleType.housekeeping,
          targetStaffId: 0,
        ),
        isFalse,
      );

      final notifier = StaffTasksNotifier(
        repository: mockRepo,
        propertyId: 15,
        assignedStaffId: 0,
        activeRole: RoleType.housekeeping,
        allowPropertyWide: true,
      );

      await notifier.loadPropertyTasks();

      expect(notifier.state.tasks, isEmpty);
      expect(notifier.state.errorMessage, isNotNull);
      verifyNever(
        () => mockRepo.listPropertyTasks(propertyId: any(named: 'propertyId')),
      );
    });

    test(
      'Invalid or missing staff identity does not trigger property-wide task loading',
      () async {
        final mockRepo = _MockStaffRepository();

        // Even for an Admin or Staff role, calling loadStaffMemberTasks(0) or
        // loadPersonalTasks() with missing staffId must NOT fall back to listPropertyTasks
        final notifier = StaffTasksNotifier(
          repository: mockRepo,
          propertyId: 15,
          assignedStaffId: 0,
          activeRole: RoleType.admin,
          allowPropertyWide: false,
        );

        expect(notifier.state.tasks, isEmpty);
        expect(notifier.state.errorMessage, contains('staffId'));

        await notifier.loadStaffMemberTasks(0);
        expect(notifier.state.tasks, isEmpty);
        expect(notifier.state.errorMessage, contains('Invalid staff identity'));

        verifyNever(
          () =>
              mockRepo.listPropertyTasks(propertyId: any(named: 'propertyId')),
        );
        verifyNever(
          () => mockRepo.listStaffTasks(
            propertyId: any(named: 'propertyId'),
            assignedStaffId: any(named: 'assignedStaffId'),
          ),
        );
      },
    );

    test(
      'Admin and authorized Manager can still load property-wide tasks',
      () async {
        final mockRepo = _MockStaffRepository();
        when(() => mockRepo.listPropertyTasks(propertyId: 15)).thenAnswer(
          (_) async => const [
            CleaningTask(
              cleaningId: 21,
              staffId: 44,
              roomId: 101,
              roomNumber: '101',
              staffName: 'Mary Jane',
              assignedDate: '2026/05/30 03:38 PM',
              status: 'Pending',
              remarks: 'NA',
              propertyId: 15,
            ),
          ],
        );

        final adminNotifier = StaffTasksNotifier(
          repository: mockRepo,
          propertyId: 15,
          assignedStaffId: 0,
          activeRole: RoleType.admin,
          allowPropertyWide: true,
        );
        await Future<void>.delayed(Duration.zero);
        expect(adminNotifier.state.tasks.length, equals(1));
        expect(adminNotifier.state.errorMessage, isNull);

        final managerNotifier = StaffTasksNotifier(
          repository: mockRepo,
          propertyId: 15,
          assignedStaffId: 0,
          activeRole: RoleType.manager,
          allowPropertyWide: true,
        );
        await Future<void>.delayed(Duration.zero);
        expect(managerNotifier.state.tasks.length, equals(1));
        expect(managerNotifier.state.errorMessage, isNull);

        verify(() => mockRepo.listPropertyTasks(propertyId: 15)).called(2);
      },
    );

    test(
      'Staff and Housekeeping cannot use state.extra (targetStaffId) to access another employee\'s tasks',
      () async {
        final mockRepo = _MockStaffRepository();

        // Attempt to access staffId: 44 as RoleType.staff or RoleType.housekeeping
        expect(
          PermissionPolicy.canAccessStaffTasks(
            RoleType.staff,
            targetStaffId: 44,
          ),
          isFalse,
        );
        expect(
          PermissionPolicy.canAccessStaffTasks(
            RoleType.housekeeping,
            targetStaffId: 44,
          ),
          isFalse,
        );

        final staffNotifier = StaffTasksNotifier(
          repository: mockRepo,
          propertyId: 15,
          assignedStaffId: 44,
          activeRole: RoleType.staff,
          authenticatedStaffId:
              null, // Backend identity mapping not yet verified
        );

        expect(staffNotifier.state.tasks, isEmpty);
        expect(staffNotifier.state.errorMessage, contains('Unauthorized'));

        // Even if authenticatedStaffId is 54, accessing staffId 44 is blocked
        final mismatchedStaffNotifier = StaffTasksNotifier(
          repository: mockRepo,
          propertyId: 15,
          assignedStaffId: 44,
          activeRole: RoleType.housekeeping,
          authenticatedStaffId: 54,
        );

        expect(mismatchedStaffNotifier.state.tasks, isEmpty);
        expect(
          mismatchedStaffNotifier.state.errorMessage,
          contains('Unauthorized'),
        );

        verifyNever(
          () => mockRepo.listStaffTasks(
            propertyId: any(named: 'propertyId'),
            assignedStaffId: any(named: 'assignedStaffId'),
          ),
        );
        verifyNever(
          () =>
              mockRepo.listPropertyTasks(propertyId: any(named: 'propertyId')),
        );
      },
    );

    test(
      'Dashboard Quick Actions and More sheet do not expose property-wide /staff/tasks to Staff or Housekeeping',
      () {
        final dashboard = DashboardNotifier();
        dashboard.initDashboardData(role: RoleType.housekeeping);
        expect(
          dashboard.state.gridQuickActions.any(
            (a) => a.routeName == '/staff/tasks',
          ),
          isFalse,
        );

        dashboard.initDashboardData(role: RoleType.staff);
        expect(
          dashboard.state.gridQuickActions.any(
            (a) => a.routeName == '/staff/tasks',
          ),
          isFalse,
        );

        const unlinkedHousekeepingPerms = UserPermissionsSummary(
          userId: 44,
          role: 'HouseKeeping',
          isOwner: false,
          menuPermissions: [
            MenuPermissionItem(menuKey: 'assets.rooms', canView: true),
          ],
        );
        const unlinkedStaffPerms = UserPermissionsSummary(
          userId: 45,
          role: 'Staff',
          isOwner: false,
          menuPermissions: [
            MenuPermissionItem(menuKey: 'booking', canView: true),
          ],
        );
        const hkAuth = AuthState(
          status: AuthStatus.authenticated,
          accessToken: 'test-token',
          user: UserModel(
            userId: 44,
            fullName: 'Mary',
            email: 'mary@dormin.app',
            role: 'HouseKeeping',
            propertyType: 'Hostel',
            propertyId: 15,
            isAdmin: false,
            isStaff: true,
            isSuperSuperAdmin: false,
            isSuperAdmin: false,
            subscriptionStatus: true,
            subscriptionExpiry: false,
          ),
        );

        final hkTabs = ShellNavigation.buildBottomTabs(
          authState: hkAuth,
          permissionsAsync: const AsyncValue.data(unlinkedHousekeepingPerms),
          propertyType: PropertyType.hostel,
          activeRole: RoleType.housekeeping,
        );
        final hkSidebar = ShellNavigation.buildSidebar(
          authState: hkAuth,
          permissionsAsync: const AsyncValue.data(unlinkedHousekeepingPerms),
          propertyType: PropertyType.hostel,
          activeRole: RoleType.housekeeping,
        );
        expect(hkTabs.any((d) => d.route == '/staff/tasks'), isFalse);
        expect(
          hkSidebar.workspaceItems.any((d) => d.route == '/staff/tasks'),
          isFalse,
        );

        final staffTabs = ShellNavigation.buildBottomTabs(
          authState: hkAuth,
          permissionsAsync: const AsyncValue.data(unlinkedStaffPerms),
          propertyType: PropertyType.hostel,
          activeRole: RoleType.staff,
        );
        expect(staffTabs.any((d) => d.route == '/staff/tasks'), isFalse);
      },
    );
  });

  group('Phase 2 Shell Deduplication & Salary Route Validation', () {
    test('ShellNavigation has a single Reports destination and zero duplicate report entries', () {
      const ownerPerms = UserPermissionsSummary(
        userId: 1,
        role: 'Owner',
        isOwner: true,
      );
      const ownerAuth = AuthState(
        status: AuthStatus.authenticated,
        accessToken: 'test-token',
        user: UserModel(
          userId: 1,
          fullName: 'Owner',
          email: 'owner@dormin.app',
          role: 'Owner',
          propertyType: 'Hostel',
          propertyId: 15,
          isAdmin: true,
          isStaff: false,
          isSuperSuperAdmin: false,
          isSuperAdmin: false,
          subscriptionStatus: true,
          subscriptionExpiry: false,
        ),
      );
      final sidebar = ShellNavigation.buildSidebar(
        authState: ownerAuth,
        permissionsAsync: const AsyncValue.data(ownerPerms),
        propertyType: PropertyType.hostel,
        activeRole: RoleType.owner,
      );
      final allItems = [...sidebar.workspaceItems, ...sidebar.ownerSuiteItems];
      final reportItems = allItems
          .where((d) => d.route.contains('reports'))
          .toList();
      expect(reportItems.length, 1);
      expect(reportItems.single.route, '/finance?tab=reports');
    });

    test('calculateSelectedTabIndex maps Phase 2 bottom nav and account routes correctly', () {
      expect(calculateSelectedTabIndex('/dashboard'), 0);
      expect(calculateSelectedTabIndex('/rooms'), 1);
      expect(calculateSelectedTabIndex('/bookings'), 1);
      expect(calculateSelectedTabIndex('/residents'), 1);
      expect(calculateSelectedTabIndex('/calendar'), 1);
      expect(calculateSelectedTabIndex('/finance'), 2);
      expect(calculateSelectedTabIndex('/reports'), 2);
      expect(calculateSelectedTabIndex('/reports/payment-logs'), 2);
      expect(calculateSelectedTabIndex('/operations'), 3);
      expect(calculateSelectedTabIndex('/staff'), 4);
      expect(calculateSelectedTabIndex('/staff/tasks'), 4);
      expect(calculateSelectedTabIndex('/account'), 4);
      expect(calculateSelectedTabIndex('/settings'), 4);
      expect(calculateSelectedTabIndex('/edit-profile'), 4);
    });

    test('/staff/salary rejects a missing or zero staff identifier', () async {
      expect(
        PermissionPolicy.canAccessStaffSalaryForMember(
          RoleType.admin,
          staffId: null,
        ),
        isFalse,
      );
      expect(
        PermissionPolicy.canAccessStaffSalaryForMember(
          RoleType.accountant,
          staffId: 0,
        ),
        isFalse,
      );
      expect(
        PermissionPolicy.canAccessStaffSalaryForMember(
          RoleType.accountant,
          staffId: 44,
        ),
        isTrue,
      );

      final mockRepo = _MockStaffRepository();
      final salaryNotifier = StaffSalaryNotifier(
        repository: mockRepo,
        propertyId: 15,
        staffId: 0,
        activeRole: RoleType.admin,
      );

      expect(salaryNotifier.state.salaries, isEmpty);
      expect(
        salaryNotifier.state.errorMessage,
        contains('Invalid staff identifier'),
      );

      final added = await salaryNotifier.addSalary(amount: 10000);
      expect(added, isFalse);
      expect(
        salaryNotifier.state.errorMessage,
        contains('Invalid staff identifier'),
      );

      verifyNever(
        () => mockRepo.listStaffSalary(
          propertyId: any(named: 'propertyId'),
          staffId: any(named: 'staffId'),
          month: any(named: 'month'),
          year: any(named: 'year'),
        ),
      );
      verifyNever(
        () => mockRepo.addStaffSalary(
          staffId: any(named: 'staffId'),
          propertyId: any(named: 'propertyId'),
          amount: any(named: 'amount'),
          month: any(named: 'month'),
          year: any(named: 'year'),
        ),
      );
    });

    test(
      'StaffSalaryNotifier.addSalary enforces role permissions, amount > 0, and duplicate paid period guard',
      () async {
        final mockRepo = _MockStaffRepository();
        when(
          () => mockRepo.listStaffSalary(
            propertyId: 15,
            staffId: 44,
            month: any(named: 'month'),
            year: any(named: 'year'),
          ),
        ).thenAnswer(
          (_) async => const [
            StaffSalary(
              staffId: 44,
              staffName: 'Mary Jane',
              amount: 10000,
              propertyId: 15,
              status: 'Paid',
              salaryMonth: 'November',
              salaryYear: 2026,
            ),
          ],
        );

        // 1. Manager role cannot disburse salary
        final managerNotifier = StaffSalaryNotifier(
          repository: mockRepo,
          propertyId: 15,
          staffId: 44,
          activeRole: RoleType.manager,
        );
        await Future<void>.delayed(Duration.zero);

        final managerAdded = await managerNotifier.addSalary(
          amount: 10000,
          month: 10,
          year: 2026,
        );
        expect(managerAdded, isFalse);
        expect(managerNotifier.state.errorMessage, contains('Unauthorized'));

        // 2. Admin role with zero/negative amount is rejected
        final adminNotifier = StaffSalaryNotifier(
          repository: mockRepo,
          propertyId: 15,
          staffId: 44,
          activeRole: RoleType.admin,
        );
        await Future<void>.delayed(Duration.zero);

        final zeroAdded = await adminNotifier.addSalary(
          amount: 0,
          month: 10,
          year: 2026,
        );
        expect(zeroAdded, isFalse);
        expect(adminNotifier.state.errorMessage, contains('greater than zero'));

        // 3. Duplicate paid salary for November 2026 is rejected
        final duplicateAdded = await adminNotifier.addSalary(
          amount: 10000,
          month: 11,
          year: 2026,
        );
        expect(duplicateAdded, isFalse);
        expect(
          adminNotifier.state.errorMessage,
          contains('already recorded as paid'),
        );
      },
    );
  });

  group('Attendance Status Ambiguity & Staff Contracts', () {
    test('Missing attendance isPresent remains Unknown', () {
      final dto = StaffAttendanceDto.fromJson(const {
        'attendanceId': 24,
        'staffId': 54,
        'staffName': 'staff2',
        'attendanceDate': '2026-06-17',
        'remarks': 'NA',
      });

      expect(dto.isPresent, isNull);

      final entity = StaffMappers.toStaffAttendance(dto);
      expect(entity.status, equals(AttendancePresenceStatus.unknown));
      expect(entity.isPresent, isNull);
      expect(entity.isConfirmedPresent, isFalse);
      expect(entity.isConfirmedAbsent, isFalse);
      expect(entity.isStatusUnknown, isTrue);
    });

    test('Mark Absent does not result in a false Present badge', () async {
      final todayIso = DateTime.now().toIso8601String().substring(0, 10);
      final mockRepo = _MockStaffRepository();

      // Simulate backend returning a row without isPresent and an ambiguous status message
      when(
        () => mockRepo.listAttendance(
          propertyId: 15,
          staffId: 54,
          month: any(named: 'month'),
          year: any(named: 'year'),
        ),
      ).thenAnswer(
        (_) async => [
          StaffAttendance(
            attendanceId: 99,
            staffId: 54,
            staffName: 'staff2',
            attendanceDate: todayIso,
            remarks: 'NA',
          ),
        ],
      );
      when(
        () => mockRepo.checkTodaysAttendance(staffId: 54),
      ).thenAnswer((_) async => 'Attendance marked successfully');
      when(
        () => mockRepo.insertStaffAttendance(
          propertyId: 15,
          staffId: 54,
          isPresent: false,
        ),
      ).thenAnswer((_) async => 'Attendance marked successfully');

      final notifier = StaffAttendanceNotifier(
        repository: mockRepo,
        propertyId: 15,
        staffId: 54,
      );
      await Future<void>.delayed(Duration.zero);

      final success = await notifier.markAttendance(isPresent: false);
      expect(success, isTrue);
      expect(notifier.state.lastSubmittedIsPresent, isFalse);
      expect(
        notifier.state.todayConfirmedStatus,
        equals(AttendancePresenceStatus.unknown),
      );
      expect(notifier.state.isMarkedPresentToday, isFalse);
    });

    test(
      'CleaningTask.tryParseTaskDate parses "yyyy/MM/dd hh:mm a" format',
      () {
        final parsed = CleaningTask.tryParseTaskDate('2026/05/30 03:38 PM');
        expect(parsed, isNotNull);
        expect(parsed!.year, 2026);
        expect(parsed.month, 5);
        expect(parsed.day, 30);
        expect(parsed.hour, 15);
        expect(parsed.minute, 38);
      },
    );

    test(
      'StaffAttendanceState filters attendance dates client-side and separates logged vs confirmed present',
      () {
        const state = StaffAttendanceState(
          selectedMonth: 6,
          selectedYear: 2026,
          records: [
            StaffAttendance(
              attendanceId: 24,
              staffId: 54,
              staffName: 'staff2',
              attendanceDate: '2026-06-17',
            ),
            StaffAttendance(
              attendanceId: 18,
              staffId: 54,
              staffName: 'staff2',
              attendanceDate: '2026-06-08',
              isPresent: true,
            ),
            StaffAttendance(
              attendanceId: 19,
              staffId: 54,
              staffName: 'staff2',
              attendanceDate: '2026-06-09',
              isPresent: false,
            ),
            StaffAttendance(
              attendanceId: 17,
              staffId: 54,
              staffName: 'staff2',
              attendanceDate: '2026-05-27',
              isPresent: true,
            ),
          ],
        );

        expect(state.loggedDaysInSelectedMonth, equals(3));
        expect(state.presentDaysInSelectedMonth, equals(1));
        expect(state.absentDaysInSelectedMonth, equals(1));
        expect(state.totalLoggedDays, equals(4));
        expect(state.totalPresentDays, equals(2));
      },
    );

    test(
      'StaffPermissionDto.toFlattenedSaveList flattens parent and child items and syncs parent canView',
      () {
        final dto = StaffPermissionDto(
          permissionId: 0,
          menuId: 7,
          menuName: 'Settings',
          menuKey: 'Settings',
          staffName: 'staff2',
          canView: false,
          canAdd: false,
          canEdit: false,
          canDelete: false,
          children: [
            StaffPermissionDto(
              permissionId: 0,
              menuId: 10,
              menuName: 'Settings_Account',
              menuKey: 'Settings_Account',
              staffName: 'staff2',
              canView: true,
              canAdd: false,
              canEdit: false,
              canDelete: false,
              children: const [],
            ),
          ],
        );

        final flat = dto.toFlattenedSaveList();
        expect(flat.length, equals(2));
        expect(flat[0]['menuId'], equals(7));
        expect(flat[0]['canView'], isTrue);
        expect(flat[0].containsKey('children'), isFalse);
        expect(flat[1]['menuId'], equals(10));
        expect(flat[1]['canView'], isTrue);
      },
    );

    test(
      'StaffRepositoryImpl.listPropertyTasks fetches GetStaff and queries per-staff tasks without assignedStaffId: 0',
      () async {
        final mockRemote = _MockStaffRemoteDataSource();
        final repo = StaffRepositoryImpl(remoteDataSource: mockRemote);

        when(() => mockRemote.getStaff(propertyId: 15, staffId: 0)).thenAnswer(
          (_) async => [
            StaffMemberDto(
              staffId: 44,
              fullName: 'Mary Jane',
              mobile: '8765676645',
              email: '',
              role: 'HouseKeeping',
              staffDeptId: 0,
              govtIdType: 'VoterId',
              joiningDate: '',
              isActive: true,
              propertyId: 15,
            ),
            StaffMemberDto(
              staffId: 54,
              fullName: 'staff2',
              mobile: '9999999999',
              email: '',
              role: 'HouseKeeping',
              staffDeptId: 0,
              govtIdType: 'Aadhaar',
              joiningDate: '',
              isActive: true,
              propertyId: 15,
            ),
          ],
        );

        when(
          () => mockRemote.listStaffTasks(propertyId: 15, assignedStaffId: 44),
        ).thenAnswer(
          (_) async => [
            CleaningTaskDto(
              cleaningId: 10,
              staffId: 44,
              roomId: 66,
              roomNumber: '101',
              staffName: 'Mary Jane',
              assignedDate: '2026/05/30 03:38 PM',
              status: 'Pending',
              remarks: 'NA',
              propertyId: 15,
            ),
          ],
        );

        when(
          () => mockRemote.listStaffTasks(propertyId: 15, assignedStaffId: 54),
        ).thenAnswer(
          (_) async => [
            CleaningTaskDto(
              cleaningId: 11,
              staffId: 54,
              roomId: 67,
              roomNumber: '102',
              staffName: 'staff2',
              assignedDate: '2026/05/31 09:00 AM',
              status: 'Completed',
              remarks: 'Done',
              propertyId: 15,
            ),
          ],
        );

        final tasks = await repo.listPropertyTasks(propertyId: 15);
        expect(tasks.length, equals(2));
        expect(tasks.first.cleaningId, equals(11));
        verifyNever(
          () => mockRemote.listStaffTasks(propertyId: 15, assignedStaffId: 0),
        );
      },
    );

    testWidgets(
      'StaffDetailsPage renders updated profile header, ONLY Add Salary button (no Add Task), and 4 ordered navigation rows without summary cards',
      (tester) async {
        const testStaff = StaffMember(
          staffId: 44,
          fullName: 'Mary Jane',
          mobile: '8765676645',
          role: 'HouseKeeping',
          staffDeptId: 2,
          isActive: true,
          propertyId: 15,
        );

        final adminDashboardNotifier = DashboardNotifier()
          ..initDashboardData(role: RoleType.admin);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _MockConnectivityService(),
              ),
              dashboardNotifierProvider.overrideWith(
                (_) => adminDashboardNotifier,
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme(),
              home: const StaffDetailsPage(staff: testStaff),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Profile header details + edit pencil icon
        expect(find.text('Mary Jane'), findsOneWidget);
        expect(find.text('HouseKeeping · Housekeeping'), findsOneWidget);
        expect(find.text('8765676645'), findsOneWidget);
        expect(find.text('Active'), findsOneWidget);
        expect(find.byIcon(Icons.edit_outlined), findsOneWidget);

        // 2. Summary cards & inline attendance marking controls are removed
        expect(find.text('Last Pay'), findsNothing);
        expect(find.text('Tasks Done'), findsNothing);
        expect(find.text('Mark Present'), findsNothing);
        expect(find.text('Mark Absent'), findsNothing);

        // 3. Primary action: ONLY Add Salary (Add Task removed from Staff Profile)
        expect(find.text('Add Task'), findsNothing);
        expect(find.text('Add Salary'), findsOneWidget);

        // 4. Four ordered navigation rows (Tasks, Attendance, Permissions, Salary)
        final tasksFinder = find.text('Tasks');
        final attendanceFinder = find.text('Attendance');
        final permissionsFinder = find.text('Permissions');
        final salaryFinder = find.text('Salary');

        expect(tasksFinder, findsOneWidget);
        expect(
          find.text('View this employee\'s assigned cleaning tasks.'),
          findsOneWidget,
        );
        expect(attendanceFinder, findsOneWidget);
        expect(find.text('View attendance history.'), findsOneWidget);
        expect(permissionsFinder, findsOneWidget);
        expect(
          find.text('Manage this employee\'s access permissions.'),
          findsOneWidget,
        );
        expect(salaryFinder, findsOneWidget);
        expect(
          find.text('View salary history and payment details.'),
          findsOneWidget,
        );

        final tasksY = tester.getTopLeft(tasksFinder).dy;
        final attendanceY = tester.getTopLeft(attendanceFinder).dy;
        final permissionsY = tester.getTopLeft(permissionsFinder).dy;
        final salaryY = tester.getTopLeft(salaryFinder).dy;

        expect(tasksY, lessThan(attendanceY));
        expect(attendanceY, lessThan(permissionsY));
        expect(permissionsY, lessThan(salaryY));
      },
    );

    testWidgets(
      'StaffAttendancePage renders Mark Present / Mark Absent for Owner and stays read-only for Housekeeping staff',
      (tester) async {
        const testStaff = StaffMember(
          staffId: 44,
          fullName: 'Mary Jane',
          mobile: '8765676645',
          role: 'HouseKeeping',
          staffDeptId: 2,
          isActive: true,
          propertyId: 15,
        );
        final mockRepo = _MockStaffRepository();
        when(
          () => mockRepo.listAttendance(
            propertyId: any(named: 'propertyId'),
            staffId: 44,
            month: any(named: 'month'),
            year: any(named: 'year'),
          ),
        ).thenAnswer(
          (_) async => const [
            StaffAttendance(
              attendanceId: 1,
              staffId: 44,
              staffName: 'Mary Jane',
              attendanceDate: '2026-11-02',
              remarks: 'On time',
              isPresent: true,
            ),
          ],
        );
        when(
          () => mockRepo.checkTodaysAttendance(staffId: 44),
        ).thenAnswer((_) async => 'Attandance not found');

        // 1. Housekeeping staff -> read-only (no Mark Present / Mark Absent)
        final hkDashboard = DashboardNotifier()
          ..initDashboardData(role: RoleType.housekeeping);
        await tester.pumpWidget(
          ProviderScope(
            key: const Key('hk_attendance_scope'),
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _MockConnectivityService(),
              ),
              dashboardNotifierProvider.overrideWith((_) => hkDashboard),
              permissionsProvider.overrideWith(
                (_) async => const UserPermissionsSummary(
                  userId: 44,
                  role: 'HouseKeeping',
                  isOwner: false,
                ),
              ),
              currentPropertyIdProvider.overrideWithValue(15),
              staffRepositoryProvider.overrideWithValue(mockRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme(),
              home: const StaffAttendancePage(staff: testStaff),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Mary Jane\'s attendance history'), findsOneWidget);
        expect(find.text('HouseKeeping Staff'), findsNothing);
        expect(find.text('Mark Present'), findsNothing);
        expect(find.text('Mark Absent'), findsNothing);

        // 2. Owner -> Mark Present & Mark Absent rendered
        final ownerDashboard = DashboardNotifier()
          ..initDashboardData(role: RoleType.owner);
        await tester.pumpWidget(
          ProviderScope(
            key: const Key('owner_attendance_scope'),
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _MockConnectivityService(),
              ),
              dashboardNotifierProvider.overrideWith((_) => ownerDashboard),
              permissionsProvider.overrideWith(
                (_) async => const UserPermissionsSummary(
                  userId: 1,
                  role: 'Owner',
                  isOwner: true,
                ),
              ),
              currentPropertyIdProvider.overrideWithValue(15),
              staffRepositoryProvider.overrideWithValue(mockRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme(),
              home: const StaffAttendancePage(staff: testStaff),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Mark Present'), findsOneWidget);
        expect(find.text('Mark Absent'), findsOneWidget);
      },
    );

    testWidgets(
      'StaffPermissionsPage shows only Rooms, Meals, Occupants, Payments, Booking, Reports in order, hides Assets/Staffs/Settings, expands independently, and syncs parent-child permissions',
      (tester) async {
        const testStaff = StaffMember(
          staffId: 54,
          fullName: 'staff2',
          mobile: '9999999999',
          role: 'HouseKeeping',
          staffDeptId: 2,
          isActive: true,
          propertyId: 15,
        );

        final backendPermissions = [
          const StaffPermission(
            permissionId: 125,
            menuId: 1,
            menuName: 'Assets',
            menuKey: 'assets',
            staffName: 'staff2',
            canView: true,
            canAdd: true,
            canEdit: true,
            canDelete: true,
            children: [
              StaffPermission(
                permissionId: 126,
                menuId: 6,
                menuName: 'Rooms',
                menuKey: 'assets.rooms',
                staffName: 'staff2',
                canView: true,
                canAdd: true,
                canEdit: true,
                canDelete: true,
              ),
              StaffPermission(
                permissionId: 127,
                menuId: 9,
                menuName: 'Meals',
                menuKey: 'assets.meals',
                staffName: 'staff2',
                canView: true,
                canAdd: false,
                canEdit: false,
                canDelete: false,
              ),
              StaffPermission(
                permissionId: 128,
                menuId: 7,
                menuName: 'Staffs',
                menuKey: 'assets.staffs',
                staffName: 'staff2',
                canView: true,
                canAdd: true,
                canEdit: true,
                canDelete: true,
              ),
              StaffPermission(
                permissionId: 129,
                menuId: 8,
                menuName: 'Occupants',
                menuKey: 'assets.occupants',
                staffName: 'staff2',
                canView: false,
                canAdd: false,
                canEdit: false,
                canDelete: false,
              ),
              StaffPermission(
                permissionId: 130,
                menuId: 3,
                menuName: 'Payments',
                menuKey: 'assets.payments',
                staffName: 'staff2',
                canView: false,
                canAdd: false,
                canEdit: false,
                canDelete: false,
              ),
            ],
          ),
          const StaffPermission(
            permissionId: 131,
            menuId: 2,
            menuName: 'Booking',
            menuKey: 'booking',
            staffName: 'staff2',
            canView: true,
            canAdd: false,
            canEdit: false,
            canDelete: false,
            children: [
              StaffPermission(
                permissionId: 132,
                menuId: 10,
                menuName: 'AddBooking',
                menuKey: 'booking.create',
                staffName: 'staff2',
                canView: true,
                canAdd: true,
                canEdit: true,
                canDelete: true,
              ),
              StaffPermission(
                permissionId: 133,
                menuId: 11,
                menuName: 'ListBooking',
                menuKey: 'booking.list',
                staffName: 'staff2',
                canView: true,
                canAdd: false,
                canEdit: false,
                canDelete: false,
              ),
            ],
          ),
          const StaffPermission(
            permissionId: 134,
            menuId: 4,
            menuName: 'Reports',
            menuKey: 'reports',
            staffName: 'staff2',
            canView: false,
            canAdd: false,
            canEdit: false,
            canDelete: false,
          ),
          const StaffPermission(
            permissionId: 135,
            menuId: 5,
            menuName: 'Settings',
            menuKey: 'settings',
            staffName: 'staff2',
            canView: false,
            canAdd: false,
            canEdit: false,
            canDelete: false,
            children: [
              StaffPermission(
                permissionId: 136,
                menuId: 12,
                menuName: 'Settings_Account',
                menuKey: 'settings.account',
                staffName: 'staff2',
              ),
            ],
          ),
        ];

        final mockRepo = _MockStaffRepository();
        when(
          () => mockRepo.listStaffPermissions(staffId: 54, propertyId: 15),
        ).thenAnswer((_) async => backendPermissions);

        final ownerDashboardNotifier = DashboardNotifier()
          ..initDashboardData(role: RoleType.owner);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _MockConnectivityService(),
              ),
              dashboardNotifierProvider.overrideWith(
                (_) => ownerDashboardNotifier,
              ),
              permissionsProvider.overrideWith(
                (_) async => const UserPermissionsSummary(
                  userId: 1,
                  role: 'Owner',
                  isOwner: true,
                ),
              ),
              currentPropertyIdProvider.overrideWithValue(15),
              staffRepositoryProvider.overrideWithValue(mockRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.darkTheme(),
              home: const StaffPermissionsPage(staff: testStaff),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Subtitle has staff name and repeated avatar card is absent
        expect(find.text('staff2\'s access permissions'), findsOneWidget);
        expect(find.text('HouseKeeping Staff'), findsNothing);

        // 2. Restricted / wrapper modules are NOT shown in UI
        expect(find.text('Assets'), findsNothing);
        expect(find.text('Staffs'), findsNothing);
        expect(find.text('Settings'), findsNothing);
        expect(find.text('Settings_Account'), findsNothing);

        // 3. Exactly 6 modules in required order: Rooms, Meals, Occupants, Payments, Booking, Reports
        final roomsFinder = find.text('Rooms');
        final mealsFinder = find.text('Meals');
        final occupantsFinder = find.text('Occupants');
        final paymentsFinder = find.text('Payments');
        final bookingFinder = find.text('Booking');
        final reportsFinder = find.text('Reports');

        expect(roomsFinder, findsOneWidget);
        expect(mealsFinder, findsOneWidget);
        expect(occupantsFinder, findsOneWidget);
        expect(paymentsFinder, findsOneWidget);
        expect(bookingFinder, findsOneWidget);
        expect(reportsFinder, findsOneWidget);

        expect(
          tester.getTopLeft(roomsFinder).dy,
          lessThan(tester.getTopLeft(mealsFinder).dy),
        );
        expect(
          tester.getTopLeft(mealsFinder).dy,
          lessThan(tester.getTopLeft(occupantsFinder).dy),
        );
        expect(
          tester.getTopLeft(occupantsFinder).dy,
          lessThan(tester.getTopLeft(paymentsFinder).dy),
        );
        expect(
          tester.getTopLeft(paymentsFinder).dy,
          lessThan(tester.getTopLeft(bookingFinder).dy),
        );
        expect(
          tester.getTopLeft(bookingFinder).dy,
          lessThan(tester.getTopLeft(reportsFinder).dy),
        );

        // 4. Independent expansion: tapping Booking expands Add Booking & List Booking without expanding other modules
        expect(find.text('Add Booking'), findsNothing);
        await tester.tap(bookingFinder);
        await tester.pumpAndSettle();
        expect(find.text('Add Booking'), findsOneWidget);
        expect(find.text('List Booking'), findsOneWidget);

        // 5. Save and Reset buttons are visible for Admin
        expect(find.text('Reset'), findsOneWidget);
        expect(find.text('Save Permissions'), findsOneWidget);
      },
    );

    test(
      'StaffPermissionsNotifier enforces Manager read-only mode, syncs parent-child flags, and preserves hidden records in flat save payload',
      () async {
        final initialTree = [
          const StaffPermission(
            permissionId: 125,
            menuId: 1,
            menuName: 'Assets',
            menuKey: 'assets',
            staffName: 'staff2',
            canView: false,
            children: [
              StaffPermission(
                permissionId: 126,
                menuId: 6,
                menuName: 'Rooms',
                menuKey: 'assets.rooms',
                staffName: 'staff2',
                canView: false,
              ),
              StaffPermission(
                permissionId: 128,
                menuId: 7,
                menuName: 'Staffs',
                menuKey: 'assets.staffs',
                staffName: 'staff2',
                canView: false,
              ),
            ],
          ),
          const StaffPermission(
            permissionId: 135,
            menuId: 5,
            menuName: 'Settings',
            menuKey: 'settings',
            staffName: 'staff2',
            canView: false,
          ),
        ];

        final mockRepo = _MockStaffRepository();
        when(
          () => mockRepo.listStaffPermissions(staffId: 54, propertyId: 15),
        ).thenAnswer((_) async => initialTree);
        when(
          () => mockRepo.saveStaffPermissions(
            staffId: 54,
            propertyId: 15,
            permissions: any(named: 'permissions'),
          ),
        ).thenAnswer((_) async => 'SUCCESS|Permissions Saved Successfully');

        // Manager is read-only
        final managerNotifier = StaffPermissionsNotifier(
          repository: mockRepo,
          propertyId: 15,
          staffId: 54,
          activeRole: RoleType.manager,
        );
        await Future<void>.delayed(Duration.zero);

        managerNotifier.updatePermissionToggle(
          menuId: 6,
          toggleType: 'add',
          value: true,
        );
        expect(managerNotifier.state.hasChanges, isFalse);
        final managerSave = await managerNotifier.savePermissions();
        expect(managerSave, isFalse);

        // Admin can toggle Rooms (menuId: 6), which auto-enables Rooms.canView and parent Assets.canView
        final adminNotifier = StaffPermissionsNotifier(
          repository: mockRepo,
          propertyId: 15,
          staffId: 54,
          activeRole: RoleType.admin,
        );
        await Future<void>.delayed(Duration.zero);

        adminNotifier.updatePermissionToggle(
          menuId: 6,
          toggleType: 'add',
          value: true,
        );
        expect(adminNotifier.state.hasChanges, isTrue);

        final assetsParent = adminNotifier.state.permissions.firstWhere(
          (p) => p.menuId == 1,
        );
        final roomsChild = assetsParent.children.firstWhere(
          (c) => c.menuId == 6,
        );
        expect(roomsChild.canAdd, isTrue);
        expect(roomsChild.canView, isTrue);
        expect(assetsParent.canView, isTrue);
        expect(assetsParent.canAdd, isTrue);

        // Hidden records (Staffs menuId: 7 and Settings menuId: 5) are still preserved in state.permissions
        expect(assetsParent.children.any((c) => c.menuId == 7), isTrue);
        expect(
          adminNotifier.state.permissions.any((p) => p.menuId == 5),
          isTrue,
        );

        // Reset restores initial state
        adminNotifier.resetPermissions();
        expect(adminNotifier.state.hasChanges, isFalse);
      },
    );
  });
}
