import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:admin_app/core/adaptive/domain/entities/adaptive_enums.dart';
import 'package:admin_app/core/adaptive/domain/entities/property_feature_config.dart';
import 'package:admin_app/core/adaptive/domain/entities/workspace_context.dart';
import 'package:admin_app/core/connectivity/connectivity_notifier.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/design/design.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/core/security/subscription/property_subscription_provider.dart';
import 'package:admin_app/core/theme/app_theme.dart';
import 'package:admin_app/features/account/application/account_notifier.dart';
import 'package:admin_app/features/account/application/account_state.dart';
import 'package:admin_app/features/account/domain/entities/account_info.dart';
import 'package:admin_app/features/account/presentation/pages/account_page.dart';
import 'package:admin_app/features/account/presentation/pages/edit_profile_page.dart';
import 'package:admin_app/features/account/presentation/pages/settings_page.dart';
import 'package:admin_app/features/authentication/application/auth_notifier.dart';
import 'package:admin_app/features/authentication/application/auth_state.dart';
import 'package:admin_app/features/authentication/domain/entities/biometric_status.dart';
import 'package:admin_app/features/authentication/domain/entities/user_model.dart';
import 'package:admin_app/features/dashboard/application/dashboard_notifier.dart';
import 'package:admin_app/features/dashboard/application/dashboard_state.dart';
import 'package:admin_app/features/dashboard/domain/entities/dashboard_section_result.dart';
import 'package:admin_app/features/dashboard/infrastructure/dtos/dashboard_dtos.dart';
import 'package:admin_app/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/navigation/floating_bottom_nav.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/priority/dashboard_top_header.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/priority/property_isometric_hero.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/priority/property_setup_sheet.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/staff_my_today_view.dart';
import 'package:admin_app/features/rooms/application/rooms_notifier.dart';
import 'package:admin_app/features/rooms/application/rooms_state.dart';
import 'package:admin_app/features/rooms/infrastructure/dtos/room_bed_dtos.dart';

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

class _FakeAuthNotifier extends StateNotifier<AuthState>
    implements AuthNotifier {
  _FakeAuthNotifier(super.state);

  @override
  Future<bool> enableBiometrics() async {
    state = state.copyWith(isBiometricEnabled: true);
    return true;
  }

  @override
  Future<void> disableBiometrics() async {
    state = state.copyWith(isBiometricEnabled: false);
  }

  @override
  Future<void> logout({bool revokeServer = true}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FixedActivePropertyIdNotifier extends ActivePropertyIdNotifier {
  _FixedActivePropertyIdNotifier(int initial) : super() {
    state = initial;
  }
}

class _FakeDashboardNotifier extends DashboardNotifier {
  _FakeDashboardNotifier(DashboardState initial) {
    state = initial;
  }
}

class _FakeRoomsNotifier extends StateNotifier<RoomsState>
    implements RoomsNotifier {
  _FakeRoomsNotifier(super.state);

  @override
  Future<void> loadBoard({
    required int propertyId,
    bool isRefresh = false,
    bool reloadLookups = true,
  }) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAccountNotifier extends StateNotifier<AccountState>
    implements AccountNotifier {
  _FakeAccountNotifier(super.state);

  @override
  Future<void> fetchAccountInfo(int userId) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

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

final _ownerProperty = const AccessiblePropertyItem(
  propertyId: 7,
  propertyName: 'Greenview Boys Hostel',
  propertyType: 'Hostel',
  city: 'Kochi',
);

final _ownerPerms = UserPermissionsSummary(
  userId: 10,
  isOwner: true,
  accessibleProperties: [_ownerProperty],
  menuPermissions: const [
    MenuPermissionItem(
      menuKey: 'booking',
      canView: true,
      canCreate: true,
      canEdit: true,
    ),
    MenuPermissionItem(
      menuKey: 'assets.rooms',
      canView: true,
      canCreate: true,
      canEdit: true,
    ),
    MenuPermissionItem(
      menuKey: 'assets.payments',
      canView: true,
      canCreate: true,
      canEdit: true,
    ),
    MenuPermissionItem(
      menuKey: 'assets.occupants',
      canView: true,
      canCreate: true,
      canEdit: true,
    ),
    MenuPermissionItem(
      menuKey: 'assets.staffs',
      canView: true,
      canCreate: true,
      canEdit: true,
    ),
    MenuPermissionItem(
      menuKey: 'settings.properties',
      canView: true,
      canCreate: true,
      canEdit: true,
    ),
  ],
  subscription: const SubscriptionStatusInfo(
    planName: 'Growth Plan',
    isActive: true,
  ),
);

DashboardState _sampleOwnerDashboardState({int totalFloors = 2}) {
  return DashboardState(
    activePropertyId: 7,
    propertyName: 'Greenview Boys Hostel',
    workspaceContext: WorkspaceContext(
      role: RoleType.admin,
      propertyType: PropertyType.hostel,
      propertyName: 'Greenview Boys Hostel',
      userFullName: 'Arjun Menon',
      userId: 10,
      permissions: const <String>{},
      featureFlags: const <String, bool>{},
      currentDateTime: DateTime(2026, 12, 15, 10, 0),
    ),
    liveData: DashboardLiveData(
      overview: DashboardSectionResult.loaded(
        DashboardOverviewDto(
          totalBeds: 48,
          occupiedBeds: 42,
          vacantBeds: 4,
          noticeBeds: 2,
          occupancyPercentage: 87.5,
          totalRooms: 16,
          totalFloors: totalFloors,
          activeBookings: 42,
          activeGuests: 42,
          todayRevenue: 24500,
          monthlyRevenue: 342000,
          pendingDues: 18500,
          totalExpenses: 64000,
          todayCheckIns: 3,
          todayCheckOuts: 1,
          pendingTasks: 4,
        ),
      ),
      operations: DashboardSectionResult.loaded(
        const DashboardOperationsDto(
          todayCheckInsCount: 3,
          todayCheckOutsCount: 1,
          pendingCleaningTasks: 4,
          openMaintenanceTickets: 1,
        ),
      ),
      alerts: DashboardSectionResult.loaded(const [
        DashboardAlertItemDto(
          id: '1',
          title: 'Rent Dues Follow-Up',
          message: '3 residents have dues pending this week',
          severity: 'high',
          category: 'rent',
          count: 3,
        ),
      ]),
      revenueTrends: DashboardSectionResult.loaded(const [
        RevenueTrendPointDto(label: 'Oct', revenue: 280000),
        RevenueTrendPointDto(label: 'Nov', revenue: 310000),
        RevenueTrendPointDto(label: 'Dec', revenue: 342000),
      ]),
      occupancyAnalytics: DashboardSectionResult.loaded(
        const OccupancyAnalyticsDto(
          overallOccupancyRate: 87.5,
          occupiedBeds: 42,
          vacantBeds: 4,
          maintenanceBeds: 2,
        ),
      ),
      guestAnalytics: DashboardSectionResult.loaded(
        const GuestAnalyticsDto(
          totalGuests: 42,
          newGuestsThisMonth: 6,
          averageStayDays: 120,
          noticePeriodGuests: 2,
        ),
      ),
    ),
  );
}

AccountInfo _sampleAccountInfo({String fullName = 'Arjun Menon'}) {
  return AccountInfo(
    userId: 10,
    username: 'arjun_menon',
    role: 'Admin',
    fullName: fullName,
    email: 'arjun@dormin.app',
    mobile: '+91 9847012345',
    propertyId: 7,
    isAdmin: true,
    isStaff: false,
    isSuperAdmin: false,
    isActive: true,
    propertyName: 'Greenview Boys Hostel',
    address: 'MG Road',
    city: 'Kochi',
  );
}

RoomsState _sampleRoomsState({int floorCount = 2}) {
  return RoomsState(
    propertyId: 7,
    hasLoaded: true,
    lookups: RoomMasterLookupsDto(
      floors: List.generate(
        floorCount,
        (i) => FloorDto(floorId: i + 1, floorName: 'Floor ${i + 1}'),
      ),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Phase 3 Step 3a — Shell + Home + Account/Settings Parity & Snapshots', () {
    testWidgets(
      'Home (Owner) renders static PropertyIsometricHero, DS-08 real floor count, zero layout shift, and Light/Dark regression snapshots',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        Widget buildHome(ThemeData theme) {
          return ProviderScope(
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _OnlineConnectivityService(),
              ),
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              authNotifierProvider.overrideWith(
                (_) => _FakeAuthNotifier(
                  AuthState.authenticated(user: _ownerUser, accessToken: 'tok'),
                ),
              ),
              permissionsProvider.overrideWith((_) async => _ownerPerms),
              dashboardNotifierProvider.overrideWith(
                (_) => _FakeDashboardNotifier(_sampleOwnerDashboardState()),
              ),
              roomsNotifierProvider.overrideWith(
                (_) => _FakeRoomsNotifier(_sampleRoomsState(floorCount: 2)),
              ),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              home: MediaQuery(
                data: const MediaQueryData(
                  size: Size(412, 915),
                  disableAnimations: true,
                ),
                child: const DashboardPage(),
              ),
            ),
          );
        }

        // Light mode — precache isometric PNG + settle cleanly (zero infinite tickers!)
        await tester.pumpWidget(buildHome(AppTheme.lightTheme()));
        await tester.runAsync(() async {
          final ctx = tester.element(find.byType(DashboardPage));
          await precacheImage(
            const AssetImage('assets/images/property/hostel_3d.png'),
            ctx,
          );
          await precacheImage(
            ResizeImage.resizeIfNeeded(
              null,
              184,
              const AssetImage('assets/images/property/hostel_3d.png'),
            ),
            ctx,
          );
          await precacheImage(
            ResizeImage.resizeIfNeeded(
              null,
              40,
              const AssetImage('assets/images/property/hostel_3d.png'),
            ),
            ctx,
          );
        });
        await tester.pumpAndSettle();

        expect(find.byType(DashboardTopHeader), findsOneWidget);
        expect(find.byType(PropertyIsometricHero), findsOneWidget);
        expect(find.text('360° live · Drag to orbit'), findsNothing);
        // Zero layout shift: right-half hero preserves exact 200dp slot height
        expect(
          tester.getSize(find.byType(PropertyIsometricHero)).height,
          PropertyIsometricHero.kDefaultSlotHeight,
        );
        final lightShowcaseHeight = tester
            .getSize(find.byKey(const Key('home_hero_showcase')))
            .height;
        expect(lightShowcaseHeight, inInclusiveRange(280.0, 305.0));
        // DS-08: real 2 floors shown, never hardcoded 'Hostel · 4F'
        expect(find.text('Hostel · 2F'), findsOneWidget);
        expect(find.text('Hostel · 4F'), findsNothing);
        expect(find.text('Quick Actions'), findsOneWidget);
        expect(find.text("Today's Activity"), findsOneWidget);

        await expectLater(
          find.byType(DashboardPage),
          matchesGoldenFile('../goldens/phase_3a_home_light.png'),
        );

        // Pure OLED Dark mode
        await tester.pumpWidget(buildHome(AppTheme.darkTheme()));
        await tester.pumpAndSettle();
        expect(find.byType(PropertyIsometricHero), findsOneWidget);
        expect(find.text('360° live · Drag to orbit'), findsNothing);
        expect(
          tester.getSize(find.byKey(const Key('home_hero_showcase'))).height,
          lightShowcaseHeight,
        );

        await expectLater(
          find.byType(DashboardPage),
          matchesGoldenFile('../goldens/phase_3a_home_dark.png'),
        );
      },
    );

    testWidgets(
      'Home STEP 3a-2: tapping PropertyIsometricHero opens Property Setup Hub and settles with zero tickers',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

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
                (_) => _FakeAuthNotifier(
                  AuthState.authenticated(user: _ownerUser, accessToken: 'tok'),
                ),
              ),
              permissionsProvider.overrideWith((_) async => _ownerPerms),
              dashboardNotifierProvider.overrideWith(
                (_) => _FakeDashboardNotifier(_sampleOwnerDashboardState()),
              ),
              roomsNotifierProvider.overrideWith(
                (_) => _FakeRoomsNotifier(_sampleRoomsState(floorCount: 2)),
              ),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme(),
              home: const DashboardPage(),
            ),
          ),
        );

        // Must complete without hanging — confirms zero continuous tickers on Home.
        await tester.pumpAndSettle();
        expect(find.byType(PropertyIsometricHero), findsOneWidget);
        expect(find.text('360° live · Drag to orbit'), findsNothing);

        // Tapping the isometric hero image opens Property Setup Hub sheet.
        await tester.tap(find.byKey(const Key('property_isometric_hero_tap')));
        await tester.pumpAndSettle();

        expect(find.byType(BottomSheetScaffold), findsOneWidget);
        expect(find.text('2 Floors'), findsOneWidget);
      },
    );

    testWidgets(
      'Home DS-08: omits floor suffix when no floors are loaded yet (never fake 4F/7F)',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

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
                (_) => _FakeAuthNotifier(
                  AuthState.authenticated(user: _ownerUser, accessToken: 'tok'),
                ),
              ),
              permissionsProvider.overrideWith((_) async => _ownerPerms),
              dashboardNotifierProvider.overrideWith(
                (_) => _FakeDashboardNotifier(
                  _sampleOwnerDashboardState(totalFloors: 0),
                ),
              ),
              roomsNotifierProvider.overrideWith(
                (_) => _FakeRoomsNotifier(_sampleRoomsState(floorCount: 0)),
              ),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme(),
              home: const DashboardPage(),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.text('Hostel'), findsOneWidget);
        expect(find.text('Hostel · 4F'), findsNothing);
      },
    );

    testWidgets(
      'Shell desktop sidebar (1280x800) & mobile quick actions BottomSheetScaffold render cleanly',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final authState = AuthState.authenticated(
          user: _ownerUser,
          accessToken: 'tok',
        );

        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme(),
            home: CustomFloatingBottomNav(
              currentUri: Uri.parse('/dashboard'),
              authState: authState,
              permissionsAsync: AsyncValue.data(_ownerPerms),
              role: RoleType.admin,
              propertyType: PropertyType.hostel,
              permissions: _ownerPerms,
              activeProperty: _ownerProperty,
              userRoleLabel: 'Admin',
              onNavigateRoute: (_) {},
              body: const Scaffold(
                body: Center(child: Text('Desktop Shell Body')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('web_navigation_sidebar')), findsOneWidget);
        expect(
          find.byKey(const Key('sidebar_quick_action_button')),
          findsOneWidget,
        );
        expect(find.byType(AppButton), findsOneWidget);

        await expectLater(
          find.byType(CustomFloatingBottomNav),
          matchesGoldenFile('../goldens/phase_3a_shell_desktop_light.png'),
        );

        // Tap desktop Quick Action -> opens canonical BottomSheetScaffold
        await tester.tap(find.byKey(const Key('sidebar_quick_action_button')));
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheetScaffold), findsOneWidget);
        expect(find.byKey(const Key('quick_actions_sheet')), findsOneWidget);
      },
    );

    testWidgets(
      'StaffMyTodayView renders tokenized AppCards cleanly in OLED Dark at 1.3x text scale',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        const hkUser = UserModel(
          userId: 99,
          fullName: 'Meera Nair',
          email: 'meera@dormin.app',
          role: 'HouseKeeping',
          propertyId: 7,
          propertyType: 'Hostel',
          isAdmin: false,
          isStaff: true,
          isSuperAdmin: false,
          isSuperSuperAdmin: false,
          subscriptionStatus: true,
          subscriptionExpiry: false,
        );
        final hkPerms = UserPermissionsSummary(
          userId: 99,
          isOwner: false,
          accessibleProperties: [_ownerProperty],
          menuPermissions: const [
            MenuPermissionItem(menuKey: 'assets.rooms', canView: true),
          ],
          subscription: const SubscriptionStatusInfo(
            planName: 'Growth Plan',
            isActive: true,
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme(),
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(390, 844),
                textScaler: TextScaler.linear(1.3),
              ),
              child: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: StaffMyTodayView(
                    authState: AuthState.authenticated(
                      user: hkUser,
                      accessToken: 'tok',
                    ),
                    permissionsAsync: AsyncValue.data(hkPerms),
                    activeRole: RoleType.housekeeping,
                    propertyType: PropertyType.hostel,
                    propertyName: 'Greenview Boys Hostel',
                    onNavigate: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('staff_my_today_view')), findsOneWidget);
        expect(
          find.byKey(const Key('staff_profile_unlinked_card')),
          findsOneWidget,
        );
        expect(find.byType(SectionHeader), findsNWidgets(2));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'AccountPage uses TopLevelHeader, MaxWidthContainer.form (640), guards whitespace names (DS-08), and passes Light/Dark snapshots',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        Widget buildAccount(
          ThemeData theme, {
          String fullName = 'Arjun Menon',
          double textScale = 1.0,
        }) {
          return ProviderScope(
            overrides: [
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              authNotifierProvider.overrideWith(
                (_) => _FakeAuthNotifier(
                  AuthState.authenticated(user: _ownerUser, accessToken: 'tok'),
                ),
              ),
              accountNotifierProvider.overrideWith(
                (_) => _FakeAccountNotifier(
                  AccountState(
                    status: AccountStatus.success,
                    accountInfo: _sampleAccountInfo(fullName: fullName),
                  ),
                ),
              ),
              permissionsProvider.overrideWith((_) async => _ownerPerms),
              dashboardNotifierProvider.overrideWith(
                (_) => _FakeDashboardNotifier(_sampleOwnerDashboardState()),
              ),
              propertySubscriptionProvider.overrideWith((_) async => null),
              roomsNotifierProvider.overrideWith(
                (_) => _FakeRoomsNotifier(_sampleRoomsState()),
              ),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              home: MediaQuery(
                data: MediaQueryData(
                  size: const Size(412, 915),
                  textScaler: TextScaler.linear(textScale),
                ),
                child: const AccountPage(),
              ),
            ),
          );
        }

        // Light snapshot
        await tester.pumpWidget(buildAccount(AppTheme.lightTheme()));
        await tester.pumpAndSettle();

        expect(find.byType(TopLevelHeader), findsOneWidget);
        final maxWidth = tester.widget<MaxWidthContainer>(
          find.byType(MaxWidthContainer),
        );
        expect(maxWidth.maxWidth, DesignSpacing.maxFormWidth);
        expect(
          find.byKey(const Key('account_sign_out_button')),
          findsOneWidget,
        );

        await expectLater(
          find.byType(AccountPage),
          matchesGoldenFile('../goldens/phase_3a_account_light.png'),
        );

        // Dark snapshot
        await tester.pumpWidget(buildAccount(AppTheme.darkTheme()));
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(AccountPage),
          matchesGoldenFile('../goldens/phase_3a_account_dark.png'),
        );

        // DS-08: Whitespace-only fullName + 1.3x text scale must not throw
        await tester.pumpWidget(
          buildAccount(
            AppTheme.lightTheme(),
            fullName: '   ',
            textScale: 1.3,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'SettingsPage uses DrillDownHeader, MaxWidthContainer.form (640), and passes OLED Dark snapshot + 1.3x scale',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _OnlineConnectivityService(),
              ),
              authNotifierProvider.overrideWith(
                (_) => _FakeAuthNotifier(
                  AuthState(
                    status: AuthStatus.authenticated,
                    user: _ownerUser,
                    accessToken: 'tok',
                    biometricAvailability: BiometricAvailability.available,
                    isBiometricEnabled: true,
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.darkTheme(),
              home: const SettingsPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final header = tester.widget<DrillDownHeader>(
          find.byType(DrillDownHeader),
        );
        expect(header.fallbackRoute, '/account');
        final maxWidth = tester.widget<MaxWidthContainer>(
          find.byType(MaxWidthContainer),
        );
        expect(maxWidth.maxWidth, DesignSpacing.maxFormWidth);
        expect(find.byType(CupertinoSwitch), findsWidgets);

        await expectLater(
          find.byType(SettingsPage),
          matchesGoldenFile('../goldens/phase_3a_settings_dark.png'),
        );
      },
    );

    testWidgets(
      'EditProfilePage fixes DS-01/BUG-33 with AppTextField clear button in OLED Dark + snapshot',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authNotifierProvider.overrideWith(
                (_) => _FakeAuthNotifier(
                  AuthState.authenticated(user: _ownerUser, accessToken: 'tok'),
                ),
              ),
              accountNotifierProvider.overrideWith(
                (_) => _FakeAccountNotifier(
                  AccountState(
                    status: AccountStatus.success,
                    accountInfo: _sampleAccountInfo(),
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.darkTheme(),
              home: const EditProfilePage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DrillDownHeader), findsOneWidget);
        expect(find.byType(AppTextField), findsNWidgets(4));
        expect(find.byType(CupertinoTextField), findsNothing);
        // Reactive clear buttons visible for pre-populated fields (BUG-33)
        expect(
          find.byKey(const Key('app_text_field_clear_btn')),
          findsNWidgets(4),
        );

        await expectLater(
          find.byType(EditProfilePage),
          matchesGoldenFile('../goldens/phase_3a_edit_profile_dark.png'),
        );
      },
    );

    testWidgets(
      'PropertySetupHubSheet uses BottomSheetScaffold, StepperField, and dark-safe AppTextField (no raw CupertinoTextField)',
      (tester) async {
        tester.view.physicalSize = const Size(412, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme(),
            home: Scaffold(
              body: Builder(
                builder: (ctx) => Center(
                  child: AppButton(
                    label: 'Open Hub',
                    onPressed: () => showPropertySetupHubSheet(
                      context: ctx,
                      propertyName: 'Greenview Boys Hostel',
                      propertyTypeLabel: 'Hostel',
                      subType: PropertySubType.hostel,
                      onOpenRooms: () {},
                      onOpenStaff: () {},
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Hub'));
        await tester.pumpAndSettle();

        expect(find.byType(BottomSheetScaffold), findsOneWidget);
        expect(find.byType(StepperField), findsOneWidget);
        expect(
          tester.getSize(find.byType(BottomSheetScaffold)).height,
          greaterThanOrEqualTo(900 * 0.85),
        );

        await tester.tap(find.text('Categories'));
        await tester.pumpAndSettle();
        expect(find.byType(AppTextField), findsOneWidget);
        expect(find.byType(CupertinoTextField), findsNothing);
      },
    );
  });
}
