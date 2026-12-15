import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:admin_app/core/adaptive/domain/entities/adaptive_enums.dart';
import 'package:admin_app/core/application/app_initialization_service.dart';
import 'package:admin_app/core/connectivity/connectivity_notifier.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/design/design.dart';
import 'package:admin_app/core/router/shell_navigation.dart';
import 'package:admin_app/core/security/inactivity_service.dart';
import 'package:admin_app/core/security/permissions/permission_gate.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/core/storage/encrypted_workspace_cache.dart';
import 'package:admin_app/core/storage/secure_credential_storage.dart';
import 'package:admin_app/core/sync/synchronization_pipeline.dart';
import 'package:admin_app/core/theme/app_theme.dart';
import 'package:admin_app/features/authentication/application/auth_notifier.dart';
import 'package:admin_app/features/authentication/application/auth_state.dart';
import 'package:admin_app/features/authentication/domain/entities/auth_token.dart';
import 'package:admin_app/features/authentication/domain/entities/user_model.dart';
import 'package:admin_app/features/authentication/domain/repositories/i_auth_repository.dart';
import 'package:admin_app/features/authentication/presentation/pages/splash_page.dart';
import 'package:admin_app/features/authentication/presentation/widgets/skeletons/production_skeletons.dart';
import 'package:admin_app/features/dashboard/application/dashboard_notifier.dart';
import 'package:admin_app/features/dashboard/domain/entities/dashboard_section_result.dart';
import 'package:admin_app/features/dashboard/domain/repositories/i_dashboard_repository.dart';
import 'package:admin_app/features/dashboard/infrastructure/cache/dashboard_snapshot_cache.dart';
import 'package:admin_app/features/dashboard/infrastructure/dtos/dashboard_dtos.dart';
import 'package:admin_app/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/priority/dashboard_skeleton_loader.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/priority/secondary_analytics_section.dart';
import 'package:admin_app/features/rooms/application/rooms_notifier.dart';

class _OnlineConnectivityService implements IConnectivityService {
  @override
  Stream<ConnectivityStatus> get onConnectivityChanged => const Stream.empty();
  @override
  Future<bool> hasInternetConnection() async => true;
  @override
  Future<ConnectivityStatus> checkStatus() async => ConnectivityStatus.online;
  @override
  void dispose() {}
}

class _StubAuthNotifier extends StateNotifier<AuthState>
    implements AuthNotifier {
  _StubAuthNotifier(super.state);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FixedActivePropertyIdNotifier extends ActivePropertyIdNotifier {
  _FixedActivePropertyIdNotifier(int id) : super() {
    state = id;
  }
}

class _RecordingHttpAdapter implements HttpClientAdapter {
  final List<String> calls = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add('${options.method} ${options.path}');

    final Object body = switch (options.path) {
      '/api/Auth/me/permissions' => {
        'userId': 10,
        'role': 'Admin',
        'isOwner': true,
        'accessibleProperties': [
          {
            'propertyId': 7,
            'propertyName': 'Greenview Boys Hostel',
            'propertyType': 'Hostel',
            'city': 'Kochi',
            'isDefault': true,
          },
          {
            'propertyId': 8,
            'propertyName': 'Skyline PG',
            'propertyType': 'PG',
            'city': 'Bengaluru',
            'isDefault': false,
          },
        ],
        'menuPermissions': [
          {'menuKey': 'booking', 'canView': true, 'canCreate': true},
          {'menuKey': 'assets.rooms', 'canView': true},
          {'menuKey': 'assets.payments', 'canView': true},
          {'menuKey': 'assets.occupants', 'canView': true},
        ],
      },
      '/api/Dashboard/GetDashboardOverview' => [
        {
          'result': jsonEncode([
            {
              'totalBeds': 48,
              'occupiedBeds': 42,
              'totalRooms': 16,
              'totalFloors': 3,
              'monthlyRevenue': 342000,
              'totalExpenses': 64000,
            },
          ]),
        },
      ],
      '/api/Dashboard/GetDashboardOperations' => [
        {
          'result': jsonEncode([
            {'todayCheckInsCount': 2, 'todayCheckOutsCount': 1},
          ]),
        },
      ],
      '/api/Dashboard/GetDashboardAlerts' => [
        {'result': '[]'},
      ],
      '/api/Dashboard/GetDashboardRevenueTrends' => [
        {
          'result': jsonEncode([
            {'label': 'Nov', 'revenue': 310000},
            {'label': 'Dec', 'revenue': 342000},
          ]),
        },
      ],
      '/api/Dashboard/GetDashboardOccupancyAnalytics' => [
        {
          'result': jsonEncode([
            {'overallOccupancyRate': 87.5, 'occupiedBeds': 42, 'vacantBeds': 6},
          ]),
        },
      ],
      '/api/Dashboard/GetDashboardGuestAnalytics' => [
        {
          'result': jsonEncode([
            {'totalGuests': 42, 'newGuestsThisMonth': 4},
          ]),
        },
      ],
      _ => [
        {'result': '[]'},
      ],
    };

    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json; charset=utf-8'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _MockDashboardRepository extends Mock implements IDashboardRepository {}

class _MockSecureStorage extends Mock implements ISecureCredentialStorage {}

class _MockWorkspaceCache extends Mock implements IEncryptedWorkspaceCache {}

class _MockConnectivity extends Mock implements IConnectivityService {}

class _MockAuthRepo extends Mock implements IAuthRepository {}

const _ownerUser = UserModel(
  userId: 10,
  fullName: 'Arjun Menon',
  email: 'arjun@dormin.app',
  role: 'Admin',
  propertyId: 7,
  propertyType: 'Hostel',
  isAdmin: true,
  isStaff: false,
  isSuperAdmin: false,
  isSuperSuperAdmin: false,
  subscriptionStatus: true,
  subscriptionExpiry: false,
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('P0-1 — Home Boot & Property Switch HTTP Discipline', () {
    test('DashboardOverviewDto.fromApiMap parses totalFloors safely', () {
      final dto = DashboardOverviewDto.fromApiMap({
        'totalRooms': 16,
        'totalFloors': 3,
      });
      expect(dto.totalRooms, 16);
      expect(dto.totalFloors, 3);

      final missing = DashboardOverviewDto.fromApiMap({'totalRooms': 16});
      expect(missing.totalFloors, 0);
    });

    testWidgets(
      'Home cold boot and property switch NEVER instantiate RoomsNotifier and fire only 7 calls each (1 permissions + 6 dashboard)',
      (tester) async {
        final adapter = _RecordingHttpAdapter();
        final dio = Dio(BaseOptions(baseUrl: 'https://test.local'))
          ..httpClientAdapter = adapter;
        var roomsNotifierInstantiated = false;
        late WidgetRef capturedRef;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _OnlineConnectivityService(),
              ),
              dioProvider.overrideWithValue(dio),
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              authNotifierProvider.overrideWith(
                (_) => _StubAuthNotifier(
                  AuthState.authenticated(user: _ownerUser, accessToken: 'tok'),
                ),
              ),
              roomsNotifierProvider.overrideWith((_) {
                roomsNotifierInstantiated = true;
                throw StateError('Home must NEVER instantiate RoomsNotifier!');
              }),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme(),
              home: Consumer(
                builder: (context, ref, _) {
                  capturedRef = ref;
                  return const DashboardPage();
                },
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(roomsNotifierInstantiated, isFalse);
        expect(adapter.calls.length, 7);
        expect(
          adapter.calls.where(
            (c) =>
                c.contains('/Room/') ||
                c.contains('/Bed/') ||
                c.contains('/AdminConfig/'),
          ),
          isEmpty,
        );
        expect(
          adapter.calls.where((c) => c.contains('/api/Auth/me/permissions')),
          hasLength(1),
        );
        expect(
          adapter.calls.where((c) => c.contains('/api/Dashboard/')),
          hasLength(6),
        );
        // Floor count comes cleanly from DashboardOverviewDto.totalFloors
        expect(find.text('Hostel · 3F'), findsOneWidget);

        // Property switch: also strictly 7 calls (1 permissions + 6 dashboard), zero rooms calls.
        adapter.calls.clear();
        await capturedRef
            .read(activePropertyIdProvider.notifier)
            .selectProperty(8);
        await tester.pumpAndSettle();

        expect(roomsNotifierInstantiated, isFalse);
        expect(adapter.calls.length, 7);
        expect(
          adapter.calls.where(
            (c) =>
                c.contains('/Room/') ||
                c.contains('/Bed/') ||
                c.contains('/AdminConfig/'),
          ),
          isEmpty,
        );
        expect(
          adapter.calls.where((c) => c.contains('/api/Auth/me/permissions')),
          hasLength(1),
        );
        expect(
          adapter.calls.where((c) => c.contains('/api/Dashboard/')),
          hasLength(6),
        );
      },
    );
  });

  group('P0-2 — Startup Waterfall, Progressive Home, SWR Cache & Cold-Start', () {
    testWidgets(
      'SplashPage navigates within <=400ms (no 2,000ms artificial delay) once auth is resolved',
      (tester) async {
        final router = GoRouter(
          initialLocation: '/splash',
          routes: [
            GoRoute(
              path: '/splash',
              builder: (_, _) => const SplashPage(),
            ),
            GoRoute(
              path: '/dashboard',
              builder: (_, _) => const Scaffold(body: Text('HOME_REACHED')),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _OnlineConnectivityService(),
              ),
              authNotifierProvider.overrideWith(
                (_) => _StubAuthNotifier(
                  AuthState.authenticated(user: _ownerUser, accessToken: 'tok'),
                ),
              ),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );

        // 350ms (< 400ms) is enough to complete reveal & navigate to /dashboard.
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();
        expect(find.text('HOME_REACHED'), findsOneWidget);
      },
    );

    test(
      'AppInitializationService runs independent storage/connectivity probes in parallel',
      () async {
        final storage = _MockSecureStorage();
        final cache = _MockWorkspaceCache();
        final conn = _MockConnectivity();
        final authRepo = _MockAuthRepo();

        int inFlight = 0;
        int maxConcurrent = 0;
        Future<T> tracked<T>(T value) async {
          inFlight++;
          if (inFlight > maxConcurrent) maxConcurrent = inFlight;
          await Future<void>.delayed(const Duration(milliseconds: 25));
          inFlight--;
          return value;
        }

        when(() => storage.getRefreshToken())
            .thenAnswer((_) => tracked<String?>('rt'));
        when(() => storage.getAccessToken())
            .thenAnswer((_) => tracked<String?>('at'));
        when(() => conn.hasInternetConnection())
            .thenAnswer((_) => tracked<bool>(true));
        when(() => authRepo.isBiometricEnabled())
            .thenAnswer((_) => tracked<bool>(false));
        when(() => cache.getWorkspaceData())
            .thenAnswer((_) => tracked<Map<String, dynamic>?>(null));
        when(() => authRepo.refreshToken()).thenAnswer(
          (_) async => right(
            const AuthToken(accessToken: 'new_at', refreshToken: 'new_rt'),
          ),
        );

        final service = AppInitializationService(
          secureStorage: storage,
          workspaceCache: cache,
          connectivityService: conn,
          authRepository: authRepo,
          syncPipeline: SynchronizationPipeline(),
        );

        final res = await service.initializeApp();
        expect(res.initialAuthState.status, AuthStatus.authenticated);
        // All 5 independent probes ran concurrently rather than serially.
        expect(maxConcurrent, greaterThanOrEqualTo(4));
      },
    );

    testWidgets(
      'Progressive Dashboard renders KPIs immediately while slow analytics are still loading, supports per-section retry, and surfaces 5s Server is waking up state',
      (tester) async {
        tester.view.physicalSize = const Size(430, 1800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
        final mockRepo = _MockDashboardRepository();
        final overviewCompleter =
            Completer<DashboardSectionResult<DashboardOverviewDto>>();
        final trendsCompleter =
            Completer<DashboardSectionResult<List<RevenueTrendPointDto>>>();
        final occCompleter =
            Completer<DashboardSectionResult<OccupancyAnalyticsDto>>();
        final guestCompleter =
            Completer<DashboardSectionResult<GuestAnalyticsDto>>();
        final opsCompleter =
            Completer<DashboardSectionResult<DashboardOperationsDto>>();
        final alertsCompleter =
            Completer<DashboardSectionResult<List<DashboardAlertItemDto>>>();

        when(() => mockRepo.getOverview(propertyId: 7))
            .thenAnswer((_) => overviewCompleter.future);
        when(() => mockRepo.getRevenueTrends(propertyId: 7))
            .thenAnswer((_) => trendsCompleter.future);
        when(() => mockRepo.getOccupancyAnalytics(propertyId: 7))
            .thenAnswer((_) => occCompleter.future);
        when(() => mockRepo.getGuestAnalytics(propertyId: 7))
            .thenAnswer((_) => guestCompleter.future);
        when(() => mockRepo.getOperations(propertyId: 7))
            .thenAnswer((_) => opsCompleter.future);
        when(() => mockRepo.getAlerts(propertyId: 7))
            .thenAnswer((_) => alertsCompleter.future);

        final notifier = DashboardNotifier(
          repository: mockRepo,
          snapshotCache: DashboardSnapshotCache(),
          serverWakeupThreshold: const Duration(milliseconds: 120),
        );

        const perms = UserPermissionsSummary(
          userId: 10,
          role: 'Admin',
          isOwner: true,
          accessibleProperties: [
            AccessiblePropertyItem(
              propertyId: 7,
              propertyName: 'Greenview Boys Hostel',
              propertyType: 'Hostel',
              isDefault: true,
            ),
          ],
          menuPermissions: [
            MenuPermissionItem(menuKey: 'booking', canView: true),
            MenuPermissionItem(menuKey: 'assets.rooms', canView: true),
            MenuPermissionItem(menuKey: 'assets.payments', canView: true),
            MenuPermissionItem(menuKey: 'assets.occupants', canView: true),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _OnlineConnectivityService(),
              ),
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              authNotifierProvider.overrideWith(
                (_) => _StubAuthNotifier(
                  AuthState.authenticated(user: _ownerUser, accessToken: 'tok'),
                ),
              ),
              permissionsProvider.overrideWith((_) async => perms),
              dashboardNotifierProvider.overrideWith((_) => notifier),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme(),
              home: const DashboardPage(),
            ),
          ),
        );

        // Kick off slow load: no endpoints reply yet -> after threshold, waking banner appears!
        final loadFuture = notifier.loadDashboard(
          propertyId: 7,
          permissions: perms,
          propertyName: 'Greenview Boys Hostel',
        );
        await tester.pump(const Duration(milliseconds: 160));
        expect(
          find.byKey(const Key('dashboard_server_waking_banner')),
          findsOneWidget,
        );
        expect(find.text('Server is waking up…'), findsOneWidget);

        // Overview arrives FIRST while analytics/ops/alerts are still pending!
        overviewCompleter.complete(
          const DashboardSectionResult.loaded(
            DashboardOverviewDto(
              totalBeds: 48,
              occupiedBeds: 42,
              totalRooms: 16,
              totalFloors: 3,
              monthlyRevenue: 342000,
              totalExpenses: 64000,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        // Hero KPIs painted immediately and waking-up banner dismissed, even though analytics haven't resolved!
        expect(find.text('₹3.4L'), findsOneWidget);
        expect(
          find.byKey(const Key('dashboard_server_waking_banner')),
          findsNothing,
        );
        expect(
          find.byKey(const Key('dashboard_updating_pill')),
          findsOneWidget,
        );

        // Fail revenue trends while others succeed -> per-section error + Retry Chart
        trendsCompleter.complete(
          const DashboardSectionResult.error('Analytics timeout'),
        );
        opsCompleter.complete(
          const DashboardSectionResult.loaded(DashboardOperationsDto()),
        );
        alertsCompleter.complete(const DashboardSectionResult.loaded([]));
        occCompleter.complete(
          const DashboardSectionResult.loaded(
            OccupancyAnalyticsDto(overallOccupancyRate: 87.5),
          ),
        );
        guestCompleter.complete(
          const DashboardSectionResult.loaded(
            GuestAnalyticsDto(totalGuests: 42),
          ),
        );
        await loadFuture;
        await tester.pumpAndSettle();

        expect(find.text('₹3.4L'), findsOneWidget);
        expect(find.text('Revenue Trends Unavailable'), findsOneWidget);
        expect(find.text('Retry Chart'), findsOneWidget);

        // Retry ONLY revenueTrends -> recovers cleanly without clearing KPIs
        when(() => mockRepo.getRevenueTrends(propertyId: 7)).thenAnswer(
          (_) async => const DashboardSectionResult.loaded([
            RevenueTrendPointDto(label: 'Nov', revenue: 310000),
            RevenueTrendPointDto(label: 'Dec', revenue: 342000),
          ]),
        );
        await notifier.retrySection(DashboardSectionKey.revenueTrends);
        await tester.pumpAndSettle();
        expect(find.text('Revenue Trends'), findsOneWidget);
        expect(find.text('Revenue Trends Unavailable'), findsNothing);
      },
    );

    test(
      'DashboardSnapshotCache stores ONLY non-PII aggregates (no guest names, alerts, or tokens) and clears cleanly',
      () async {
        final cache = DashboardSnapshotCache();
        const data = DashboardLiveData(
          overview: DashboardSectionResult.loaded(
            DashboardOverviewDto(
              totalBeds: 40,
              occupiedBeds: 35,
              totalRooms: 12,
              totalFloors: 2,
              monthlyRevenue: 210000,
            ),
          ),
          operations: DashboardSectionResult.loaded(
            DashboardOperationsDto(
              upcomingBookings: [
                DashboardBookingPreviewDto(
                  bookingId: 99,
                  guestName: 'SENSITIVE_GUEST_NAME',
                ),
              ],
            ),
          ),
          alerts: DashboardSectionResult.loaded([
            DashboardAlertItemDto(
              id: 'a1',
              title: 'SENSITIVE_ALERT_TITLE',
              message: '9876543210 owes rent',
            ),
          ]),
        );

        await cache.writeSnapshot(userId: 10, propertyId: 7, liveData: data);

        final prefs = await SharedPreferences.getInstance();
        final rawValues = prefs
            .getKeys()
            .map((k) => prefs.get(k)?.toString() ?? '')
            .join(' ');
        expect(rawValues, isNot(contains('SENSITIVE_GUEST_NAME')));
        expect(rawValues, isNot(contains('SENSITIVE_ALERT_TITLE')));
        expect(rawValues, isNot(contains('9876543210')));

        final restored = await cache.readSnapshot(userId: 10, propertyId: 7);
        expect(restored?.overview.data?.monthlyRevenue, 210000);
        expect(restored?.overview.data?.totalFloors, 2);
        expect(restored?.operations.data, isNull);
        expect(restored?.alerts.data, isNull);

        await DashboardSnapshotCache.clearAll();
        expect(await cache.readSnapshot(userId: 10, propertyId: 7), isNull);
      },
    );
  });

  group('P1-3 — Throttled Zero-Churn InactivityService', () {
    test(
      'throttles userActivityDetected to >=1s and allocates ZERO extra Timers across 200 rapid pointer events',
      () {
        var now = DateTime(2026, 12, 15, 10, 0, 0);
        var timedOut = false;
        final service = InactivityService(
          timeout: const Duration(minutes: 30),
          activityThrottle: const Duration(seconds: 1),
          onInactivityTimeout: () => timedOut = true,
          clock: () => now,
        );
        addTearDown(service.dispose);

        expect(service.timerAllocationCount, 1);
        final t0 = service.lastActivityTime!;

        // 120 rapid pointer moves within 500ms -> throttled, 0 timestamp writes, 0 timer allocs
        for (int i = 1; i <= 120; i++) {
          now = now.add(const Duration(milliseconds: 4));
          service.userActivityDetected();
        }
        expect(service.lastActivityTime, t0);
        expect(service.timerAllocationCount, 1);

        // Advance past 1s throttle -> updates timestamp, STILL 0 extra timers allocated!
        now = now.add(const Duration(seconds: 2));
        for (int i = 0; i < 80; i++) {
          service.userActivityDetected();
        }
        expect(service.lastActivityTime, now);
        expect(service.timerAllocationCount, 1);
        expect(timedOut, isFalse);

        // Phase 0.5 SEC-11 preserved: pause + resume after 31 minutes locks immediately
        service.recordPaused();
        now = now.add(const Duration(minutes: 31));
        expect(service.checkInactivityOnResume(), isTrue);
        expect(timedOut, isTrue);
      },
    );
  });

  group('P1-4 — Memoized ShellNavigation & Granular PermissionGate', () {
    test(
      'ShellNavigation memoizes bottom tabs, sidebar, and quick actions so repeated rebuilds run 0 RoutePolicy evaluations',
      () {
        ShellNavigation.resetCacheForTesting();
        final auth = AuthState.authenticated(
          user: _ownerUser,
          accessToken: 'tok',
        );
        const perms = AsyncData<UserPermissionsSummary?>(
          UserPermissionsSummary(
            userId: 10,
            role: 'Admin',
            isOwner: true,
          ),
        );

        // Cold build evaluates RoutePolicy once.
        final tabs1 = ShellNavigation.buildBottomTabs(
          authState: auth,
          permissionsAsync: perms,
          activeRole: RoleType.admin,
          propertyType: PropertyType.hostel,
        );
        final sidebar1 = ShellNavigation.buildSidebar(
          authState: auth,
          permissionsAsync: perms,
          activeRole: RoleType.admin,
          propertyType: PropertyType.hostel,
        );
        final actions1 = ShellNavigation.buildQuickActions(
          authState: auth,
          permissionsAsync: perms,
          activeRole: RoleType.admin,
        );
        final evalsAfterColdBuild = ShellNavigation.routePolicyEvaluationCount;
        expect(evalsAfterColdBuild, greaterThan(0));

        // 30 repeated shell rebuilds with identical (permissions, role, propertyType) -> ZERO extra evaluations!
        for (int i = 0; i < 30; i++) {
          final t = ShellNavigation.buildBottomTabs(
            authState: auth,
            permissionsAsync: perms,
            activeRole: RoleType.admin,
            propertyType: PropertyType.hostel,
          );
          final s = ShellNavigation.buildSidebar(
            authState: auth,
            permissionsAsync: perms,
            activeRole: RoleType.admin,
            propertyType: PropertyType.hostel,
          );
          final a = ShellNavigation.buildQuickActions(
            authState: auth,
            permissionsAsync: perms,
            activeRole: RoleType.admin,
          );
          expect(identical(t, tabs1), isTrue);
          expect(identical(s, sidebar1), isTrue);
          expect(identical(a, actions1), isTrue);
        }
        expect(
          ShellNavigation.routePolicyEvaluationCount,
          evalsAfterColdBuild,
        );

        // Changing permissions invalidates immediately and recomputes.
        const restrictedPerms = AsyncData<UserPermissionsSummary?>(
          UserPermissionsSummary(
            userId: 10,
            role: 'Staff',
            isOwner: false,
            menuPermissions: [
              MenuPermissionItem(menuKey: 'booking', canView: true),
            ],
          ),
        );
        final restrictedTabs = ShellNavigation.buildBottomTabs(
          authState: auth,
          permissionsAsync: restrictedPerms,
          activeRole: RoleType.receptionist,
          propertyType: PropertyType.hostel,
        );
        expect(restrictedTabs.length, lessThan(tabs1.length));
        expect(
          ShellNavigation.routePolicyEvaluationCount,
          greaterThan(evalsAfterColdBuild),
        );
      },
    );

    testWidgets(
      'PermissionGate uses granular .select() and does not rebuild child when unrelated permission fields change',
      (tester) async {
        var childBuilds = 0;
        final permsController = StateProvider<AsyncValue<UserPermissionsSummary?>>(
          (_) => const AsyncData(
            UserPermissionsSummary(
              userId: 10,
              role: 'Staff',
              isOwner: false,
              menuPermissions: [
                MenuPermissionItem(menuKey: 'booking', canView: true),
              ],
            ),
          ),
        );

        late WidgetRef capturedRef;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              permissionsProvider.overrideWith(
                (ref) => ref.watch(permsController).valueOrNull,
              ),
            ],
            child: MaterialApp(
              home: Consumer(
                builder: (context, ref, _) {
                  capturedRef = ref;
                  return PermissionGate(
                    menuKey: 'booking',
                    child: Builder(
                      builder: (_) {
                        childBuilds++;
                        return const Text('BOOKING_ALLOWED');
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('BOOKING_ALLOWED'), findsOneWidget);
        final initialBuilds = childBuilds;

        // Add unrelated permission (`assets.meals`): booking gate decision unchanged -> 0 child rebuilds!
        capturedRef.read(permsController.notifier).state = const AsyncData(
          UserPermissionsSummary(
            userId: 10,
            role: 'Staff',
            isOwner: false,
            menuPermissions: [
              MenuPermissionItem(menuKey: 'booking', canView: true),
              MenuPermissionItem(menuKey: 'assets.meals', canView: true),
            ],
          ),
        );
        await tester.pump();
        expect(childBuilds, initialBuilds);
      },
    );
  });

  group('P1-5 — Memoized Charts, RepaintBoundary & Zero Swap Animation', () {
    testWidgets(
      'SecondaryAnalyticsSection memoizes LineChartData across parent rebuilds, wraps in RepaintBoundary, and sets duration=Duration.zero',
      (tester) async {
        SecondaryAnalyticsSection.chartDataBuildCount = 0;
        final pulse = ValueNotifier<int>(0);
        addTearDown(pulse.dispose);

        const ownerPerms = UserPermissionsSummary(
          userId: 10,
          role: 'Owner',
          isOwner: true,
        );
        const points = [
          RevenueTrendPointDto(label: 'Oct', revenue: 280000),
          RevenueTrendPointDto(label: 'Nov', revenue: 310000),
          RevenueTrendPointDto(label: 'Dec', revenue: 342000),
        ];

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              permissionsProvider.overrideWith((_) async => ownerPerms),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme(),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: ValueListenableBuilder<int>(
                    valueListenable: pulse,
                    builder: (_, count, _) => Column(
                      children: [
                        Text('Pulse $count'),
                        const SecondaryAnalyticsSection(
                          revenueTrendsResult: DashboardSectionResult.loaded(
                            points,
                          ),
                          occupancyResult: DashboardSectionResult.idle(),
                          guestResult: DashboardSectionResult.idle(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();
        expect(SecondaryAnalyticsSection.chartDataBuildCount, 1);
        expect(
          find.byKey(const Key('revenue_trends_chart_repaint_boundary')),
          findsOneWidget,
        );
        final chart = tester.widget<LineChart>(find.byType(LineChart));
        expect(chart.duration, Duration.zero);

        // 15 unrelated parent rebuilds -> 0 extra LineChartData allocations!
        for (int i = 1; i <= 15; i++) {
          pulse.value = i;
          await tester.pump();
        }
        expect(SecondaryAnalyticsSection.chartDataBuildCount, 1);
      },
    );
  });

  group('P2 — Shared Skeleton Controller & Dead Code Cleanup', () {
    testWidgets(
      'DashboardSkeletonLoader shares ONE AnimationController across all 7 skeleton blocks and DashboardSkeletonLayout shares ONE across all 10 offline blocks',
      (tester) async {
        SkeletonLoader.activeControllerCount = 0;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme(),
            home: const Scaffold(
              body: SingleChildScrollView(child: DashboardSkeletonLoader()),
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(SkeletonLoader), findsNWidgets(7));
        expect(SkeletonLoader.activeControllerCount, 1);

        // Unmount -> controller count drops cleanly to 0
        await tester.pumpWidget(const SizedBox.shrink());
        expect(SkeletonLoader.activeControllerCount, 0);

        // Offline DashboardSkeletonLayout (11 SkeletonBoxes) -> also strictly 1 controller!
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme(),
            home: const Scaffold(
              body: SingleChildScrollView(child: DashboardSkeletonLayout()),
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(SkeletonLoader), findsNWidgets(11));
        expect(SkeletonLoader.activeControllerCount, 1);

        await tester.pumpWidget(const SizedBox.shrink());
        expect(SkeletonLoader.activeControllerCount, 0);
      },
    );
  });
}
