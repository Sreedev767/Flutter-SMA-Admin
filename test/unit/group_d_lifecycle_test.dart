import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:admin_app/core/adaptive/domain/entities/adaptive_enums.dart';
import 'package:admin_app/core/connectivity/connectivity_notifier.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/features/account/application/account_notifier.dart';
import 'package:admin_app/features/account/domain/entities/account_info.dart';
import 'package:admin_app/features/account/domain/repositories/i_account_repository.dart';
import 'package:admin_app/features/authentication/application/auth_notifier.dart';
import 'package:admin_app/features/authentication/application/auth_state.dart';
import 'package:admin_app/features/authentication/domain/entities/user_model.dart';
import 'package:admin_app/features/dashboard/application/dashboard_notifier.dart';
import 'package:admin_app/features/dashboard/domain/entities/dashboard_section_result.dart';
import 'package:admin_app/features/dashboard/domain/repositories/i_dashboard_repository.dart';
import 'package:admin_app/features/dashboard/infrastructure/dtos/dashboard_dtos.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/priority/property_setup_sheet.dart';
import 'package:admin_app/features/operations/application/operations_notifier.dart';
import 'package:admin_app/features/operations/domain/operations_models.dart';
import 'package:admin_app/features/operations/infrastructure/operations_repository.dart';
import 'package:admin_app/features/report/application/notifier/report_notifier.dart';
import 'package:admin_app/features/report/application/usecases/export_report_usecase.dart';
import 'package:admin_app/features/report/application/usecases/get_report_usecase.dart';
import 'package:admin_app/features/report/domain/entities/misc_expense.dart';
import 'package:admin_app/features/report/domain/entities/report_paginated_result.dart';
import 'package:admin_app/features/report/domain/entities/report_registry.dart';
import 'package:admin_app/features/report/domain/failures/report_failure.dart';
import 'package:admin_app/features/report/domain/filters/report_filter.dart';
import 'package:admin_app/features/residents/application/residents_notifier.dart';
import 'package:admin_app/features/residents/domain/repositories/i_residents_repository.dart';
import 'package:admin_app/features/residents/infrastructure/dtos/resident_dtos.dart';
import 'package:admin_app/features/rooms/infrastructure/dtos/room_bed_dtos.dart';
import 'package:admin_app/features/rooms/presentation/widgets/bed_action_sheets.dart';
import 'package:admin_app/features/staff/application/notifiers/staff_attendance_notifier.dart';
import 'package:admin_app/features/staff/application/notifiers/staff_directory_notifier.dart';
import 'package:admin_app/features/staff/application/notifiers/staff_form_notifier.dart';
import 'package:admin_app/features/staff/application/notifiers/staff_permissions_notifier.dart';
import 'package:admin_app/features/staff/application/notifiers/staff_salary_notifier.dart';
import 'package:admin_app/features/staff/application/notifiers/staff_tasks_notifier.dart';
import 'package:admin_app/features/staff/domain/entities/cleaning_task.dart';
import 'package:admin_app/features/staff/domain/entities/staff_attendance.dart';
import 'package:admin_app/features/staff/domain/entities/staff_member.dart';
import 'package:admin_app/features/staff/domain/entities/staff_permission.dart';
import 'package:admin_app/features/staff/domain/entities/staff_salary.dart';
import 'package:admin_app/features/staff/domain/repositories/i_staff_repository.dart';

class _MockStaffRepository extends Mock implements IStaffRepository {}

class _MockResidentsRepository extends Mock implements IResidentsRepository {}

class _MockAccountRepository extends Mock implements IAccountRepository {}

class _MockOperationsRepository extends Mock implements OperationsRepository {}

class _MockGetReportUseCase extends Mock implements GetReportUseCase {}

class _MockExportReportUseCase extends Mock implements ExportReportUseCase {}

class _MockDashboardRepository extends Mock implements IDashboardRepository {}

class _MutableAuthNotifier extends StateNotifier<AuthState>
    implements AuthNotifier {
  _MutableAuthNotifier(super.state);

  void setAuth(AuthState next) => state = next;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _DelayedConnectivityService implements IConnectivityService {
  final Completer<ConnectivityStatus> checkCompleter;
  final StreamController<ConnectivityStatus> controller =
      StreamController<ConnectivityStatus>.broadcast();

  _DelayedConnectivityService(this.checkCompleter);

  @override
  Future<ConnectivityStatus> checkStatus() => checkCompleter.future;

  @override
  Future<bool> hasInternetConnection() async => true;

  @override
  Stream<ConnectivityStatus> get onConnectivityChanged => controller.stream;

  @override
  void dispose() {
    controller.close();
  }
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    registerFallbackValue(ReportType.expenseReport);
    registerFallbackValue(const ReportFilter(propertyId: 7));
  });

  group('BUG-15: Mounted Guards & Timer Cleanup Across Notifiers', () {
    test(
      'Disposing all 6 Staff notifiers mid-flight never throws StateError when requests resolve',
      () async {
        final repo = _MockStaffRepository();
        final staffCompleter = Completer<List<StaffMember>>();
        final attendanceCompleter = Completer<List<StaffAttendance>>();
        final todayCompleter = Completer<String>();
        final permsCompleter = Completer<List<StaffPermission>>();
        final salaryCompleter = Completer<List<StaffSalary>>();
        final tasksCompleter = Completer<List<CleaningTask>>();
        final insertCompleter = Completer<String>();

        when(() => repo.getStaff(propertyId: 7, staffId: 0))
            .thenAnswer((_) => staffCompleter.future);
        when(
          () => repo.listAttendance(
            propertyId: 7,
            staffId: 10,
            month: any(named: 'month'),
            year: any(named: 'year'),
          ),
        ).thenAnswer((_) => attendanceCompleter.future);
        when(() => repo.checkTodaysAttendance(staffId: 10))
            .thenAnswer((_) => todayCompleter.future);
        when(() => repo.listStaffPermissions(staffId: 10, propertyId: 7))
            .thenAnswer((_) => permsCompleter.future);
        when(
          () => repo.listStaffSalary(
            propertyId: 7,
            staffId: 10,
            month: any(named: 'month'),
            year: any(named: 'year'),
          ),
        ).thenAnswer((_) => salaryCompleter.future);
        when(() => repo.listStaffTasks(propertyId: 7, assignedStaffId: 10))
            .thenAnswer((_) => tasksCompleter.future);
        when(
          () => repo.insertStaff(
            fullName: any(named: 'fullName'),
            mobile: any(named: 'mobile'),
            email: any(named: 'email'),
            role: any(named: 'role'),
            staffDeptId: any(named: 'staffDeptId'),
            govtIdType: any(named: 'govtIdType'),
            joiningDate: any(named: 'joiningDate'),
            isActive: any(named: 'isActive'),
            propertyId: any(named: 'propertyId'),
            filePath: any(named: 'filePath'),
            fileBytes: any(named: 'fileBytes'),
            fileName: any(named: 'fileName'),
          ),
        ).thenAnswer((_) => insertCompleter.future);

        final dirNotifier = StaffDirectoryNotifier(
          repository: repo,
          propertyId: 7,
        );
        final attNotifier = StaffAttendanceNotifier(
          repository: repo,
          propertyId: 7,
          staffId: 10,
        );
        final permNotifier = StaffPermissionsNotifier(
          repository: repo,
          propertyId: 7,
          staffId: 10,
          activeRole: RoleType.admin,
        );
        final salNotifier = StaffSalaryNotifier(
          repository: repo,
          propertyId: 7,
          staffId: 10,
          activeRole: RoleType.admin,
        );
        final taskNotifier = StaffTasksNotifier(
          repository: repo,
          propertyId: 7,
          assignedStaffId: 10,
          activeRole: RoleType.admin,
        );
        final formNotifier = StaffFormNotifier(repository: repo, propertyId: 7);

        final submitFuture = formNotifier.submitStaff(
          fullName: 'Arun',
          mobile: '9876543210',
          email: 'a@b.com',
          role: 'Staff',
          govtIdType: 'Aadhaar',
          joiningDate: '2026-04-01',
          isActive: true,
        );

        // Dispose all 6 notifiers while every async call is still in flight
        dirNotifier.dispose();
        attNotifier.dispose();
        permNotifier.dispose();
        salNotifier.dispose();
        taskNotifier.dispose();
        formNotifier.dispose();

        // Now resolve all pending futures — none may throw StateError
        staffCompleter.complete(const []);
        attendanceCompleter.complete(const []);
        todayCompleter.complete('Present');
        permsCompleter.complete(const []);
        salaryCompleter.complete(const []);
        tasksCompleter.complete(const []);
        insertCompleter.complete('Staff Added Successfully');

        expect(await submitFuture, isTrue);
        await Future<void>.delayed(Duration.zero);
      },
    );

    test(
      'Disposing ReportNotifier mid-flight and during debounce timer never throws StateError',
      () async {
        final getUseCase = _MockGetReportUseCase();
        final exportUseCase = _MockExportReportUseCase();
        final reportCompleter =
            Completer<Either<ReportFailure, dynamic>>();

        when(
          () => getUseCase.execute(any(), any()),
        ).thenAnswer((_) => reportCompleter.future);

        final notifier = ReportNotifier<MiscExpense>(
          reportType: ReportType.expenseReport,
          getReportUseCase: getUseCase,
          exportReportUseCase: exportUseCase,
          propertyId: 7,
        );

        // Trigger debounced search, then immediately dispose before 350ms elapses
        notifier.setSearch('water');
        notifier.dispose();

        // Complete pending initial fetch and wait past debounce duration
        reportCompleter.complete(
          right(
            const ReportPaginatedResult<MiscExpense>(
              items: [],
              totalCount: 0,
              page: 1,
              pageSize: 20,
              hasMore: false,
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 420));

        // Search debounce timer was cancelled, so execute was only called once (initial fetch)
        verify(() => getUseCase.execute(any(), any())).called(1);
      },
    );

    test(
      'Disposing ResidentsNotifier, AccountNotifier, OperationsNotifier, and ConnectivityNotifier mid-flight never throws StateError',
      () async {
        final resRepo = _MockResidentsRepository();
        final residentsCompleter = Completer<List<ResidentItemDto>>();
        final leavesCompleter = Completer<List<ActiveLeaveDto>>();
        when(() => resRepo.getResidents(propertyId: 7))
            .thenAnswer((_) => residentsCompleter.future);
        when(() => resRepo.getActiveLeaves(propertyId: 7))
            .thenAnswer((_) => leavesCompleter.future);
        final resNotifier = ResidentsNotifier(repository: resRepo);
        final resLoad = resNotifier.loadResidents(propertyId: 7);
        resNotifier.dispose();
        residentsCompleter.complete(const []);
        leavesCompleter.complete(const []);
        await resLoad;

        final accRepo = _MockAccountRepository();
        final accCompleter = Completer<Either<String, AccountInfo>>();
        when(() => accRepo.getAccountInfo(5))
            .thenAnswer((_) => accCompleter.future);
        final accNotifier = AccountNotifier(accRepo, authenticatedUserId: 5);
        final accLoad = accNotifier.fetchAccountInfo(5);
        accNotifier.dispose();
        accCompleter.complete(right(const AccountInfo.empty()));
        await accLoad;

        final opsRepo = _MockOperationsRepository();
        final portfolioCompleter = Completer<MasterPortfolioSummary>();
        when(() => opsRepo.fetchMasterPortfolio())
            .thenAnswer((_) => portfolioCompleter.future);
        final opsNotifier = OperationsNotifier(repository: opsRepo);
        final opsLoad = opsNotifier.loadMasterPortfolio();
        opsNotifier.dispose();
        portfolioCompleter.complete(const MasterPortfolioSummary());
        await opsLoad;

        final connCompleter = Completer<ConnectivityStatus>();
        final connService = _DelayedConnectivityService(connCompleter);
        final connNotifier = ConnectivityNotifier(connService);
        connNotifier.dispose();
        connCompleter.complete(ConnectivityStatus.online);
        await Future<void>.delayed(Duration.zero);
        connService.dispose();
      },
    );
  });

  group('BUG-29: Reactive ref.listen Dashboard Sync (No postFrameCallback Storm)', () {
    test(
      'dashboardNotifierProvider syncs workspaceContext reactively via ref.listen on auth & property updates',
      () async {
        final mockRepo = _MockDashboardRepository();
        when(() => mockRepo.getOverview(propertyId: any(named: 'propertyId')))
            .thenAnswer(
              (_) async => const DashboardSectionResult.loaded(
                DashboardOverviewDto(),
              ),
            );
        when(() => mockRepo.getRevenueTrends(propertyId: any(named: 'propertyId')))
            .thenAnswer((_) async => const DashboardSectionResult.loaded([]));
        when(() => mockRepo.getOccupancyAnalytics(propertyId: any(named: 'propertyId')))
            .thenAnswer(
              (_) async => const DashboardSectionResult.loaded(
                OccupancyAnalyticsDto(),
              ),
            );
        when(() => mockRepo.getGuestAnalytics(propertyId: any(named: 'propertyId')))
            .thenAnswer(
              (_) async => const DashboardSectionResult.loaded(
                GuestAnalyticsDto(),
              ),
            );
        when(() => mockRepo.getOperations(propertyId: any(named: 'propertyId')))
            .thenAnswer(
              (_) async => const DashboardSectionResult.loaded(
                DashboardOperationsDto(),
              ),
            );
        when(() => mockRepo.getAlerts(propertyId: any(named: 'propertyId')))
            .thenAnswer((_) async => const DashboardSectionResult.loaded([]));

        final authStub = _MutableAuthNotifier(
          AuthState(
            status: AuthStatus.authenticated,
            accessToken: 'jwt',
            user: const UserModel(
              userId: 11,
              fullName: 'Sreedev Nair',
              email: 'owner@dormin.app',
              role: 'Admin',
              isAdmin: true,
              isStaff: false,
              isSuperAdmin: false,
              isSuperSuperAdmin: false,
              subscriptionStatus: true,
              subscriptionExpiry: false,
              propertyId: 1,
              propertyType: 'Hostel',
            ),
          ),
        );

        final container = ProviderContainer(
          overrides: [
            dashboardRepositoryProvider.overrideWithValue(mockRepo),
            authNotifierProvider.overrideWith((_) => authStub),
            permissionsProvider.overrideWith(
              (_) async => const UserPermissionsSummary(
                userId: 11,
                role: 'Owner',
                isOwner: true,
                accessibleProperties: [
                  AccessiblePropertyItem(
                    propertyId: 1,
                    propertyName: 'DormIn Hostel A',
                    propertyType: 'Hostel',
                    isDefault: true,
                  ),
                  AccessiblePropertyItem(
                    propertyId: 2,
                    propertyName: 'DormIn Resort B',
                    propertyType: 'Hotel',
                  ),
                ],
              ),
            ),
          ],
        );
        addTearDown(container.dispose);

        // Wait for permissionsProvider to resolve, then select property 1
        await container.read(permissionsProvider.future);
        container.read(activePropertyIdProvider.notifier).selectProperty(1);

        final initialState = container.read(dashboardNotifierProvider);
        expect(initialState.workspaceContext.userFullName, 'Sreedev Nair');
        expect(initialState.workspaceContext.role, RoleType.admin);
        expect(initialState.propertyName, 'DormIn Hostel A');
        expect(initialState.workspaceContext.propertyType, PropertyType.hostel);

        // Switch property -> reactive ref.listen updates propertyName & archetype immediately
        container.read(activePropertyIdProvider.notifier).selectProperty(2);
        final switchedState = container.read(dashboardNotifierProvider);
        expect(switchedState.propertyName, 'DormIn Resort B');
        expect(switchedState.workspaceContext.propertyType, PropertyType.hotel);
      },
    );
  });

  group('BUG-30: StatefulWidget Sheets Dispose Controllers Cleanly on Dismiss', () {
    testWidgets(
      'PropertySetupHub, RoomEditor, and BedEditor sheets open, edit, and dismiss cleanly',
      (tester) async {
        const lookups = RoomMasterLookupsDto(
          floors: [FloorDto(floorId: 1, floorName: 'Ground Floor', propertyId: 7)],
          roomTypes: [
            RoomTypeDto(roomTypeId: 2, roomTypeName: '2-Sharing', capacity: 2),
          ],
          bedTypes: [BedTypeDto(bedTypeId: 3, bedTypeName: 'Single')],
        );
        const room = RoomItemDto(
          roomId: 10,
          propertyId: 7,
          roomNumber: '101',
          floorId: 1,
          roomTypeId: 2,
          monthlyRent: 8000,
          securityDeposit: 5000,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (ctx) => Scaffold(
                body: Column(
                  children: [
                    ElevatedButton(
                      onPressed: () => showPropertySetupHubSheet(
                        context: ctx,
                        propertyName: 'DormIn Alpha',
                        propertyTypeLabel: 'Hostel',
                        onOpenRooms: () {},
                        onOpenStaff: () {},
                      ),
                      child: const Text('Open Setup'),
                    ),
                    ElevatedButton(
                      onPressed: () => showRoomEditorSheet(
                        context: ctx,
                        propertyId: 7,
                        lookups: lookups,
                        existingRoom: room,
                        onSave: (_) async => null,
                      ),
                      child: const Text('Open Room'),
                    ),
                    ElevatedButton(
                      onPressed: () => showBedEditorSheet(
                        context: ctx,
                        propertyId: 7,
                        room: room,
                        lookups: lookups,
                        onSave: (_) async => null,
                      ),
                      child: const Text('Open Bed'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        // 1. Property Setup Hub Sheet -> switch to Categories, type, dismiss
        await tester.tap(find.text('Open Setup'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Categories'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(EditableText).first, 'Deluxe AC');
        Navigator.of(tester.element(find.text('Categories'))).pop();
        await tester.pumpAndSettle();

        // 2. Room Editor Sheet -> open & dismiss cleanly
        await tester.tap(find.text('Open Room'));
        await tester.pumpAndSettle();
        expect(find.text('Edit Room 101'), findsOneWidget);
        Navigator.of(tester.element(find.text('Edit Room 101'))).pop();
        await tester.pumpAndSettle();

        // 3. Bed Editor Sheet -> open & dismiss cleanly
        await tester.tap(find.text('Open Bed'));
        await tester.pumpAndSettle();
        expect(find.text('Add Bed to Room 101'), findsOneWidget);
        Navigator.of(tester.element(find.text('Add Bed to Room 101'))).pop();
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      },
    );
  });
}
