import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:admin_app/core/adaptive/domain/entities/adaptive_enums.dart';
import 'package:admin_app/core/adaptive/domain/entities/workspace_context.dart';
import 'package:admin_app/core/adaptive/domain/policies/permission_policy.dart';
import 'package:admin_app/core/connectivity/connectivity_notifier.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/router/app_router.dart';
import 'package:admin_app/core/router/route_policy.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/features/authentication/application/auth_notifier.dart';
import 'package:admin_app/features/authentication/application/auth_state.dart';
import 'package:admin_app/features/authentication/domain/entities/user_model.dart';
import 'package:admin_app/features/dashboard/application/dashboard_notifier.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/navigation/floating_bottom_nav.dart';
import 'package:admin_app/features/finance/application/finance_notifier.dart';
import 'package:admin_app/features/finance/application/finance_state.dart';
import 'package:admin_app/features/finance/infrastructure/dtos/finance_dtos.dart';
import 'package:admin_app/features/finance/presentation/pages/unified_finance_hub_page.dart';
import 'package:admin_app/features/finance/presentation/widgets/expenses_section.dart';
import 'package:admin_app/features/finance/presentation/widgets/payment_detail_sheet.dart';
import 'package:admin_app/features/finance/presentation/widgets/rent_dues_section.dart';
import 'package:admin_app/features/occupant_portal/presentation/pages/occupant_pwa_portal_page.dart';
import 'package:admin_app/features/operations/application/operations_notifier.dart';
import 'package:admin_app/features/operations/presentation/pages/priority_notifications_page.dart';
import 'package:admin_app/features/report/domain/entities/report_registry.dart';
import 'package:admin_app/features/residents/application/residents_notifier.dart';
import 'package:admin_app/features/residents/application/residents_state.dart';
import 'package:admin_app/features/residents/presentation/pages/residents_hub_page.dart';
import 'package:admin_app/features/rooms/application/rooms_notifier.dart';
import 'package:admin_app/features/rooms/application/rooms_state.dart';

class _MockDio extends Mock implements Dio {}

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

  void setAuthState(AuthState next) => state = next;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubFinanceNotifier extends StateNotifier<FinanceState>
    implements FinanceNotifier {
  _StubFinanceNotifier(super.state);

  @override
  Future<PaymentLedgerItemDto?> loadPaymentDetails(int paymentId) async => null;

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

const _staffUser = UserModel(
  userId: 22,
  fullName: 'Front Desk Staff',
  email: 'staff@dormin.app',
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
);

const _readOnlyStaffPermissions = UserPermissionsSummary(
  userId: 22,
  role: 'Staff',
  isOwner: false,
  menuPermissions: [
    MenuPermissionItem(
      menuKey: 'assets.payments',
      menuName: 'Payments',
      canView: true,
      canCreate: false,
      canEdit: false,
      canDelete: false,
    ),
    MenuPermissionItem(
      menuKey: 'assets.occupants',
      menuName: 'Occupants',
      canView: true,
      canCreate: false,
      canEdit: false,
      canDelete: false,
    ),
    MenuPermissionItem(
      menuKey: 'booking',
      menuName: 'Booking',
      canView: true,
      canCreate: false,
      canEdit: false,
      canDelete: false,
    ),
  ],
);

const _emptyStaffPermissions = UserPermissionsSummary(
  userId: 22,
  role: 'Staff',
  isOwner: false,
  menuPermissions: [],
);

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
  });

  group('SEC-04: Default-Deny RoutePolicy & Biometric Lock Enforcement', () {
    test('awaitingBiometric & sessionLocked block every protected route and /occupant', () {
      const protectedPaths = [
        '/dashboard',
        '/rooms',
        '/rooms/101',
        '/properties',
        '/residents',
        '/residents?action=admit',
        '/bookings',
        '/bookings?action=new',
        '/bookings/check-in',
        '/bookings/55',
        '/operations',
        '/operations?tab=tax',
        '/operations/portfolio',
        '/operations/payouts',
        '/operations/ai-insights',
        '/notifications',
        '/finance',
        '/reports/revenue',
        '/reports/occupants',
        '/staff',
        '/staff/salary',
        '/account',
        '/settings',
        '/occupant',
      ];

      for (final status in [
        AuthStatus.awaitingBiometric,
        AuthStatus.sessionLocked,
      ]) {
        final expectedRedirect = status == AuthStatus.sessionLocked
            ? '/lock'
            : '/login';
        final auth = AuthState(
          status: status,
          user: _ownerUser,
          accessToken: 'stale-jwt',
          isBiometricEnabled: true,
        );
        for (final raw in protectedPaths) {
          final decision = RoutePolicy.evaluate(
            uri: Uri.parse(raw),
            authState: auth,
            permissionsAsync: const AsyncData(_ownerPermissions),
            activeRole: RoleType.owner,
          );
          expect(
            decision.kind,
            RouteAccessKind.redirect,
            reason: '$status must block $raw',
          );
          expect(
            decision.redirectTo,
            expectedRedirect,
            reason: '$status on $raw must redirect to $expectedRedirect',
          );
        }
      }

      // `/login` and `/splash` remain reachable for biometric unlock
      final bioAuth = AuthState.awaitingBiometric(isBiometricEnabled: true);
      expect(
        RoutePolicy.evaluate(
          uri: Uri.parse('/login'),
          authState: bioAuth,
          permissionsAsync: const AsyncData(null),
          activeRole: RoleType.staff,
        ).kind,
        RouteAccessKind.allow,
      );
    });

    test('unknown routes are denied by default for both unauthenticated and authenticated users', () {
      final unauthDecision = RoutePolicy.evaluate(
        uri: Uri.parse('/admin/secret-debug'),
        authState: AuthState.unauthenticated(),
        permissionsAsync: const AsyncData(null),
        activeRole: RoleType.staff,
      );
      expect(unauthDecision.kind, RouteAccessKind.redirect);
      expect(unauthDecision.redirectTo, '/login');

      final authedDecision = RoutePolicy.evaluate(
        uri: Uri.parse('/admin/secret-debug'),
        authState: AuthState.authenticated(
          user: _ownerUser,
          accessToken: 'tok',
        ),
        permissionsAsync: const AsyncData(_ownerPermissions),
        activeRole: RoleType.owner,
      );
      expect(authedDecision.kind, RouteAccessKind.redirect);
      expect(authedDecision.redirectTo, '/dashboard');
    });

    test('previously unguarded routes deny unauthorized staff under live RBAC', () {
      final staffAuth = AuthState.authenticated(
        user: _staffUser,
        accessToken: 'tok',
      );
      const deniedForEmptyStaff = [
        '/properties',
        '/operations/portfolio',
        '/operations/payouts',
        '/operations/ai-insights',
        '/operations',
        '/operations?tab=tax',
        '/rooms',
        '/rooms/12',
        '/bookings',
        '/bookings/check-in',
        '/bookings/42',
        '/residents',
        '/finance',
        '/reports/revenue',
        '/reports/occupants',
        '/reports/payment-logs',
        '/staff',
        '/staff/add',
      ];

      for (final raw in deniedForEmptyStaff) {
        final decision = RoutePolicy.evaluate(
          uri: Uri.parse(raw),
          authState: staffAuth,
          permissionsAsync: const AsyncData(_emptyStaffPermissions),
          activeRole: RoleType.staff,
        );
        expect(
          decision.kind,
          RouteAccessKind.redirect,
          reason: 'Empty-permission staff must be redirected away from $raw',
        );
      }
    });

    test('query-param write deep links strip unauthorized actions back to base route', () {
      final staffAuth = AuthState.authenticated(
        user: _staffUser,
        accessToken: 'tok',
      );

      // Staff has view-only on occupants/booking, NO create/edit
      final admitDecision = RoutePolicy.evaluate(
        uri: Uri.parse('/residents?action=admit&roomId=1&bedId=2'),
        authState: staffAuth,
        permissionsAsync: const AsyncData(_readOnlyStaffPermissions),
        activeRole: RoleType.staff,
      );
      expect(admitDecision.kind, RouteAccessKind.redirect);
      expect(admitDecision.redirectTo, '/residents');

      final newBookingDecision = RoutePolicy.evaluate(
        uri: Uri.parse('/bookings?action=new'),
        authState: staffAuth,
        permissionsAsync: const AsyncData(_readOnlyStaffPermissions),
        activeRole: RoleType.staff,
      );
      expect(newBookingDecision.kind, RouteAccessKind.redirect);
      expect(newBookingDecision.redirectTo, '/bookings');

      final implicitCheckinDecision = RoutePolicy.evaluate(
        uri: Uri.parse('/bookings?roomId=5&bedId=1'),
        authState: staffAuth,
        permissionsAsync: const AsyncData(_readOnlyStaffPermissions),
        activeRole: RoleType.staff,
      );
      expect(implicitCheckinDecision.kind, RouteAccessKind.redirect);
      expect(implicitCheckinDecision.redirectTo, '/bookings');

      final checkoutDecision = RoutePolicy.evaluate(
        uri: Uri.parse('/bookings?action=checkout&roomId=5'),
        authState: staffAuth,
        permissionsAsync: const AsyncData(_readOnlyStaffPermissions),
        activeRole: RoleType.staff,
      );
      expect(checkoutDecision.kind, RouteAccessKind.redirect);
      expect(checkoutDecision.redirectTo, '/bookings');

      final taxTabDecision = RoutePolicy.evaluate(
        uri: Uri.parse('/operations?tab=tax'),
        authState: staffAuth,
        permissionsAsync: const AsyncData(_readOnlyStaffPermissions),
        activeRole: RoleType.staff,
      );
      expect(taxTabDecision.kind, RouteAccessKind.redirect);
      expect(taxTabDecision.redirectTo, '/operations');

      // Owner passes all query-param write actions
      final ownerAuth = AuthState.authenticated(
        user: _ownerUser,
        accessToken: 'tok',
      );
      expect(
        RoutePolicy.evaluate(
          uri: Uri.parse('/residents?action=admit'),
          authState: ownerAuth,
          permissionsAsync: const AsyncData(_ownerPermissions),
          activeRole: RoleType.owner,
        ).kind,
        RouteAccessKind.allow,
      );
    });
  });

  group('SEC-05: Fail-Closed RBAC, Least-Privilege Defaults & PermissionGates', () {
    test('default fallback roles use least-privilege RoleType.staff everywhere', () {
      expect(WorkspaceContext.empty().role, RoleType.staff);
      expect(
        PermissionPolicy.resolveUserRole(const UserModel.empty()),
        RoleType.staff,
      );
      expect(resolveUserRole(const UserModel.empty()), RoleType.staff);
      expect(RoleType.fromString(''), RoleType.staff);
      expect(RoleType.fromString('unknown_role'), RoleType.staff);
    });

    test('protected routes fail CLOSED when permissionsAsync is loading, error, or null', () {
      final ownerAuth = AuthState.authenticated(
        user: _ownerUser,
        accessToken: 'tok',
      );
      for (final path in ['/operations/payouts', '/finance', '/reports/occupants', '/properties']) {
        final loadingDecision = RoutePolicy.evaluate(
          uri: Uri.parse(path),
          authState: ownerAuth,
          permissionsAsync: const AsyncLoading(),
          activeRole: RoleType.owner,
        );
        expect(loadingDecision.kind, RouteAccessKind.checkingAccess, reason: path);

        final errorDecision = RoutePolicy.evaluate(
          uri: Uri.parse(path),
          authState: ownerAuth,
          permissionsAsync: AsyncError(Exception('500'), StackTrace.empty),
          activeRole: RoleType.owner,
        );
        expect(errorDecision.kind, RouteAccessKind.accessDenied, reason: path);
        expect(errorDecision.canRetry, isTrue);

        final nullDecision = RoutePolicy.evaluate(
          uri: Uri.parse(path),
          authState: ownerAuth,
          permissionsAsync: const AsyncData(null),
          activeRole: RoleType.owner,
        );
        expect(nullDecision.kind, RouteAccessKind.accessDenied, reason: path);
      }
    });

    test('ReportRegistry never allows revoked live permission to be overridden by defaults', () {
      const revoked = UserPermissionsSummary(
        userId: 22,
        role: 'Staff',
        isOwner: false,
        menuPermissions: [
          MenuPermissionItem(menuKey: 'reports', canView: false),
          MenuPermissionItem(menuKey: 'assets.occupants', canView: true),
        ],
      );
      expect(
        ReportRegistry.canAccessRoute(
          '/reports/occupants',
          RoleType.staff,
          livePermissions: revoked,
        ),
        isFalse,
      );
      expect(
        ReportRegistry.canAccessRoute(
          '/reports/payment-logs',
          RoleType.receptionist,
          livePermissions: revoked,
        ),
        isFalse,
      );
      expect(
        ReportRegistry.canAccessRoute(
          '/reports/unknown-report',
          RoleType.owner,
          livePermissions: _ownerPermissions,
        ),
        isFalse,
      );
    });

    test('RouterNotifier notifies listeners when permissionsProvider resolves', () async {
      final completer = Completer<UserPermissionsSummary?>();
      final container = ProviderContainer(
        overrides: [
          authNotifierProvider.overrideWith(
            (_) => _StubAuthNotifier(
              AuthState.authenticated(user: _staffUser, accessToken: 'tok'),
            ),
          ),
          activePropertyIdProvider.overrideWith(
            (_) => _FixedActivePropertyIdNotifier(7),
          ),
          permissionsProvider.overrideWith((_) => completer.future),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(routerNotifierProvider);
      var notifications = 0;
      notifier.addListener(() => notifications++);

      completer.complete(_emptyStaffPermissions);
      await Future<void>.delayed(Duration.zero);

      expect(notifications, greaterThanOrEqualTo(1));
    });

    testWidgets(
      'Shell fails CLOSED on /operations/payouts while loading and on error (never mounts OwnerPayoutsPage)',
      (tester) async {
        final completer = Completer<UserPermissionsSummary?>();
        final container = ProviderContainer(
          overrides: [
            authNotifierProvider.overrideWith(
              (_) => _StubAuthNotifier(
                AuthState.authenticated(user: _staffUser, accessToken: 'tok'),
              ),
            ),
            activePropertyIdProvider.overrideWith(
              (_) => _FixedActivePropertyIdNotifier(7),
            ),
            dashboardNotifierProvider.overrideWith((_) => DashboardNotifier()),
            permissionsProvider.overrideWith((_) => completer.future),
          ],
        );
        addTearDown(container.dispose);

        final router = container.read(routerProvider);
        router.go('/operations/payouts');

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pump();

        // Neutral loading state shown; OwnerPayoutsPage must NOT mount
        expect(find.byKey(const Key('route_checking_access_text')), findsOneWidget);
        expect(find.text('Razorpay Route Linked Account'), findsNothing);

        // Complete with error -> fail CLOSED Access Denied with Retry button
        completer.completeError(Exception('Network error'));
        await tester.pump();
        await tester.pump();

        expect(find.byKey(const Key('route_access_denied_title')), findsOneWidget);
        expect(find.byKey(const Key('route_access_retry_button')), findsOneWidget);
        expect(find.text('Razorpay Route Linked Account'), findsNothing);
      },
    );

    testWidgets(
      'Finance write actions (+ Expense, Mark Paid, Reverse Payment) and Notifications Broadcast are hidden for read-only staff',
      (tester) async {
        final sampleFinanceState = FinanceState(
          propertyId: 7,
          propertyName: 'Emerald Hostel',
          pendingRents: [
            PendingRentItemDto(
              paymentId: 201,
              bookingId: 55,
              propertyId: 7,
              tenantName: 'Ananya Iyer',
              tenantPhone: '9876543210',
              roomNumber: '204',
              bedNumber: 'B',
              dueAmount: 8500,
              daysOverdue: 3,
              billingPeriod: 'April 2026',
              dueDate: DateTime(2026, 4, 5),
            ),
          ],
        );

        final samplePayment = PaymentLedgerItemDto(
          paymentId: 101,
          receiptNumber: 'RCP-101',
          propertyId: 7,
          tenantName: 'Karthik Rao',
          amount: 9000,
          paymentMode: 'UPI',
          paymentType: 'Income',
          category: 'Rent',
          status: 'Paid',
          paymentDate: DateTime(2026, 4, 8),
        );

        final financeRouter = GoRouter(
          initialLocation: '/finance',
          routes: [
            GoRoute(
              path: '/finance',
              builder: (_, _) => const UnifiedFinanceHubPage(),
            ),
            GoRoute(
              path: '/notifications',
              builder: (_, _) => const PriorityNotificationsPage(),
            ),
          ],
        );
        addTearDown(financeRouter.dispose);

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
              permissionsProvider.overrideWith(
                (_) async => _readOnlyStaffPermissions,
              ),
              financeNotifierProvider.overrideWith(
                (_) => _StubFinanceNotifier(sampleFinanceState),
              ),
              operationsNotifierProvider.overrideWith(
                (_) => _StubOperationsNotifier(const OperationsState()),
              ),
            ],
            child: MaterialApp.router(routerConfig: financeRouter),
          ),
        );
        await tester.pumpAndSettle();

        // Header `+ Expense` hidden for read-only staff
        expect(find.text('Expense'), findsNothing);

        // Verify ExpensesSection & RentDuesSection hide `Add Expense` and `Mark Paid`
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              permissionsProvider.overrideWith(
                (_) async => _readOnlyStaffPermissions,
              ),
              financeNotifierProvider.overrideWith(
                (_) => _StubFinanceNotifier(sampleFinanceState),
              ),
            ],
            child: MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      ExpensesSection(
                        state: sampleFinanceState,
                        onCategorySelected: (_) {},
                      ),
                      RentDuesSection(state: sampleFinanceState),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Add Expense'), findsNothing);
        expect(find.text('Mark Paid'), findsNothing);
        expect(find.text('Remind'), findsOneWidget);

        // Verify PaymentDetailSheet hides `Reverse Payment (Credit Note)` for read-only staff
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              permissionsProvider.overrideWith(
                (_) async => _readOnlyStaffPermissions,
              ),
              financeNotifierProvider.overrideWith(
                (_) => _StubFinanceNotifier(sampleFinanceState),
              ),
            ],
            child: MaterialApp(
              home: Builder(
                builder: (ctx) => Scaffold(
                  body: ElevatedButton(
                    onPressed: () => showPaymentDetailSheet(
                      context: ctx,
                      payment: samplePayment,
                      propertyName: 'Emerald Hostel',
                    ),
                    child: const Text('Open Receipt'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open Receipt'));
        await tester.pumpAndSettle();
        expect(find.text('PDF Receipt'), findsOneWidget);
        expect(find.text('Reverse Payment (Credit Note)'), findsNothing);

        // Verify PriorityNotificationsPage hides `Broadcast` for read-only staff
        final notifRouter = GoRouter(
          initialLocation: '/notifications',
          routes: [
            GoRoute(
              path: '/notifications',
              builder: (_, _) => const PriorityNotificationsPage(),
            ),
          ],
        );
        addTearDown(notifRouter.dispose);
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              permissionsProvider.overrideWith(
                (_) async => _readOnlyStaffPermissions,
              ),
              operationsNotifierProvider.overrideWith(
                (_) => _StubOperationsNotifier(const OperationsState()),
              ),
            ],
            child: MaterialApp.router(routerConfig: notifRouter),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('notifications_broadcast_button')),
          findsNothing,
        );

        // Positive check: Owner sees Broadcast, Add Expense, Mark Paid, and Reverse Payment
        final ownerNotifRouter = GoRouter(
          initialLocation: '/notifications',
          routes: [
            GoRoute(
              path: '/notifications',
              builder: (_, _) => const PriorityNotificationsPage(),
            ),
          ],
        );
        addTearDown(ownerNotifRouter.dispose);
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              permissionsProvider.overrideWith((_) async => _ownerPermissions),
              operationsNotifierProvider.overrideWith(
                (_) => _StubOperationsNotifier(const OperationsState()),
              ),
            ],
            child: MaterialApp.router(routerConfig: ownerNotifRouter),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('notifications_broadcast_button')),
          findsOneWidget,
        );

        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              permissionsProvider.overrideWith((_) async => _ownerPermissions),
              financeNotifierProvider.overrideWith(
                (_) => _StubFinanceNotifier(sampleFinanceState),
              ),
            ],
            child: MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      ExpensesSection(
                        state: sampleFinanceState,
                        onCategorySelected: (_) {},
                      ),
                      RentDuesSection(state: sampleFinanceState),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Add Expense'), findsOneWidget);
        expect(find.text('Mark Paid'), findsOneWidget);
      },
    );

    testWidgets(
      'In-page ResidentsHubPage ?action=admit guard blocks admit modal for read-only staff',
      (tester) async {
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
              permissionsProvider.overrideWith(
                (_) async => _readOnlyStaffPermissions,
              ),
              residentsNotifierProvider.overrideWith(
                (_) => _StubResidentsNotifier(const ResidentsState(hasLoaded: true)),
              ),
              roomsNotifierProvider.overrideWith(
                (_) => _StubRoomsNotifier(const RoomsState(hasLoaded: true)),
              ),
            ],
            child: const MaterialApp(
              home: ResidentsHubPage(initialAction: 'admit'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Admit Resident'), findsNothing);
        expect(find.byKey(const Key('residents_admit_button')), findsNothing);
      },
    );
  });

  group('SEC-03: Unauthenticated /occupant Client-Side OTP Guard', () {
    test('isVerifiedOccupantSession requires authenticated occupant with valid userId', () {
      expect(
        OccupantPwaPortalPage.isVerifiedOccupantSession(
          AuthState.unauthenticated(),
        ),
        isFalse,
      );
      expect(
        OccupantPwaPortalPage.isVerifiedOccupantSession(
          AuthState.awaitingBiometric(isBiometricEnabled: true),
        ),
        isFalse,
      );
      expect(
        OccupantPwaPortalPage.isVerifiedOccupantSession(
          AuthState.authenticated(user: _ownerUser, accessToken: 'tok'),
        ),
        isFalse,
      );
      expect(
        OccupantPwaPortalPage.isVerifiedOccupantSession(
          AuthState.authenticated(user: _occupantUser, accessToken: 'tok'),
        ),
        isTrue,
      );
    });

    testWidgets(
      'Unauthenticated /occupant NEVER calls stays/lookup and displays OTP stub guard',
      (tester) async {
        final mockDio = _MockDio();
        when(
          () => mockDio.get(
            '/api/v1/Occupant/properties',
            queryParameters: any(named: 'queryParameters'),
          ),
        ).thenAnswer(
          (_) async => Response(
            requestOptions: RequestOptions(path: '/api/v1/Occupant/properties'),
            statusCode: 200,
            data: {
              'properties': [
                {
                  'propertyId': 7,
                  'propertyName': 'Emerald Hostel',
                  'propertyTypeName': 'Hostel',
                  'city': 'Kochi',
                  'rooms': [
                    {
                      'roomId': 10,
                      'roomNumber': '101',
                      'roomType': '2-Sharing',
                      'baseRateInr': 8500,
                      'availableBeds': 2,
                    },
                  ],
                },
              ],
            },
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              dioProvider.overrideWithValue(mockDio),
              authNotifierProvider.overrideWith(
                (_) => _StubAuthNotifier(AuthState.unauthenticated()),
              ),
            ],
            child: const MaterialApp(
              home: OccupantPwaPortalPage(initialLookupQuery: '9876543210'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Must NOT call `/api/v1/Occupant/stays/lookup` even with initialLookupQuery!
        verifyNever(
          () => mockDio.get(
            '/api/v1/Occupant/stays/lookup',
            queryParameters: any(named: 'queryParameters'),
          ),
        );

        // My Stay tab shows OTP verification required card & disabled OTP stub button
        expect(find.byKey(const Key('occupant_otp_guard_card')), findsOneWidget);
        expect(find.byKey(const Key('occupant_otp_stub_button')), findsOneWidget);
        expect(find.text('Look Up Stay'), findsNothing);

        // Switch to Explore tab -> read-only banner shown and Book is disabled
        await tester.tap(find.text('Explore'));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('occupant_explore_readonly_banner')),
          findsOneWidget,
        );
        expect(find.text('Verify to Book'), findsOneWidget);
        verifyNever(
          () => mockDio.post(
            '/api/v1/Occupant/bookings',
            data: any(named: 'data'),
          ),
        );
      },
    );
  });
}
