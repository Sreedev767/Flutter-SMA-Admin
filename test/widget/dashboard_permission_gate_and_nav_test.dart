import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:admin_app/core/security/permissions/permission_gate.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/adaptive/domain/entities/adaptive_enums.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/features/dashboard/domain/entities/dashboard_section_result.dart';
import 'package:admin_app/features/dashboard/infrastructure/dtos/dashboard_dtos.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/navigation/floating_bottom_nav.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/priority/priority_quick_actions_grid.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/priority/secondary_analytics_section.dart';

void main() {
  const sampleTrends = [
    RevenueTrendPointDto(label: 'Jan', revenue: 120000),
    RevenueTrendPointDto(label: 'Feb', revenue: 145000),
  ];

  const ownerPermissions = UserPermissionsSummary(
    userId: 1,
    role: 'Owner',
    isOwner: true,
    subscription: SubscriptionStatusInfo(
      planName: 'Premium',
      planTier: 'PREMIUM',
      isPremium: true,
    ),
  );

  const restrictedStaffPermissions = UserPermissionsSummary(
    userId: 9,
    role: 'Receptionist',
    isOwner: false,
    menuPermissions: [
      MenuPermissionItem(
        menuKey: 'booking',
        menuName: 'Bookings',
        canView: true,
      ),
      MenuPermissionItem(
        menuKey: 'assets.rooms',
        menuName: 'Rooms',
        canView: true,
      ),
    ],
    lockedCapabilities: [
      LockedCapabilityItem(
        capability: 'OWNER_ANALYTICS',
        errorCode: 'PREMIUM_PLAN_REQUIRED',
        reason: 'Upgrade to Premium to delegate Owner Analytics.',
        requiredFeature: 'OWNER_ANALYTICS',
      ),
    ],
  );

  group('PermissionGate Dashboard Visibility & Persistent iOS Bottom Nav', () {
    testWidgets('Owner sees financial KPIs, all 4 quick actions, and live Revenue Trends', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            permissionsProvider.overrideWith((ref) async => ownerPermissions),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    const PermissionGate(
                      menuKey: 'assets.payments',
                      lockedFallback: Text('Active Residents'),
                      child: Column(
                        children: [
                          Text("Today's Collection"),
                          Text('Pending Dues'),
                        ],
                      ),
                    ),
                    PriorityQuickActionsGrid(onNavigate: (_) {}),
                    const SecondaryAnalyticsSection(
                      revenueTrendsResult:
                          DashboardSectionResult.loaded(sampleTrends),
                      occupancyResult: DashboardSectionResult.loaded(
                        OccupancyAnalyticsDto(overallOccupancyRate: 80),
                      ),
                      guestResult: DashboardSectionResult.loaded(
                        GuestAnalyticsDto(totalGuests: 48),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 900));

      expect(find.text("Today's Collection"), findsOneWidget);
      expect(find.text('Pending Dues'), findsOneWidget);
      expect(find.text('New Booking'), findsOneWidget);
      expect(find.text('Housekeeping'), findsOneWidget);
      expect(find.text('Collect Rent'), findsOneWidget);
      expect(find.text('Residents'), findsOneWidget);
      expect(find.text('Revenue Trends'), findsOneWidget);
      expect(find.text('Premium Plan Required'), findsNothing);
    });

    testWidgets(
      'Staff without OWNER_ANALYTICS or payment permission sees operational fallback, filtered quick actions, and Premium lock banner',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              permissionsProvider.overrideWith(
                (ref) async => restrictedStaffPermissions,
              ),
            ],
            child: MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      const PermissionGate(
                        menuKey: 'assets.payments',
                        lockedFallback: Text('Active Residents'),
                        child: Column(
                          children: [
                            Text("Today's Collection"),
                            Text('Pending Dues'),
                          ],
                        ),
                      ),
                      PriorityQuickActionsGrid(onNavigate: (_) {}),
                      const SecondaryAnalyticsSection(
                        revenueTrendsResult:
                            DashboardSectionResult.loaded(sampleTrends),
                        occupancyResult: DashboardSectionResult.idle(),
                        guestResult: DashboardSectionResult.idle(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 900));

        // Financial metrics hidden; operational fallback shown
        expect(find.text("Today's Collection"), findsNothing);
        expect(find.text('Pending Dues'), findsNothing);
        expect(find.text('Active Residents'), findsOneWidget);

        // Permitted quick actions visible; payment/resident actions hidden
        expect(find.text('New Booking'), findsOneWidget);
        expect(find.text('Housekeeping'), findsOneWidget);
        expect(find.text('Collect Rent'), findsNothing);
        expect(find.text('Residents'), findsNothing);

        // Owner analytics chart locked behind IosPremiumLockBanner
        expect(find.text('Revenue Trends'), findsNothing);
        expect(find.text('Premium Plan Required'), findsOneWidget);
      },
    );

    testWidgets(
      'Persistent DormIn Phase 2 Bottom Nav renders Owner bar (Home | Bookings | + | Finance | Ops), prunes Staff bar, and switches to Left Sidebar on desktop web',
      (tester) async {
        // 1. Mobile viewport (< 840px): Owner bar has Home | Bookings | (+) | Finance | Ops (zero Rooms / Account tab)
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: CustomFloatingBottomNav(
              selectedIndex: 0,
              propertyType: PropertyType.hostel,
              permissions: ownerPermissions,
              onTabSelected: (_) {},
              body: const SizedBox.shrink(),
            ),
          ),
        );

        expect(find.text('Home'), findsOneWidget);
        expect(find.text('Bookings'), findsOneWidget);
        expect(find.text('Finance'), findsOneWidget);
        expect(find.text('Ops'), findsOneWidget);
        expect(find.text('Rooms'), findsNothing);
        expect(find.text('Account'), findsNothing);
        expect(find.text('Reports'), findsNothing);
        expect(find.text('WORKSPACE'), findsNothing);

        // 2. Front-desk / restricted Staff on Hotel sees My Today + Stays (no Finance/Account)
        await tester.pumpWidget(
          MaterialApp(
            home: CustomFloatingBottomNav(
              selectedIndex: 0,
              propertyType: PropertyType.hotel,
              permissions: restrictedStaffPermissions,
              onTabSelected: (_) {},
              body: const SizedBox.shrink(),
            ),
          ),
        );

        expect(find.text('My Today'), findsOneWidget);
        expect(find.text('Stays'), findsOneWidget);
        expect(find.text('Finance'), findsNothing);
        expect(find.text('Account'), findsNothing);

        // 3. Desktop Web viewport (>= 840px): switches to left Navigation Sidebar
        tester.view.physicalSize = const Size(1280, 800);
        String? navigatedRoute;
        await tester.pumpWidget(
          MaterialApp(
            home: CustomFloatingBottomNav(
              selectedIndex: 0,
              permissions: ownerPermissions,
              userRoleLabel: 'Admin',
              onTabSelected: (_) {},
              onNavigateRoute: (route) => navigatedRoute = route,
              body: const Center(child: Text('Desktop Body')),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('WORKSPACE'), findsOneWidget);
        expect(find.text('OWNER SUITE'), findsOneWidget);
        expect(find.text('Desktop Body'), findsOneWidget);
        expect(find.text('Admin'), findsOneWidget);

        // Clicking sidebar bottom profile/property card opens Account (/account)
        await tester.tap(find.text('Admin'));
        await tester.pump();
        expect(navigatedRoute, '/account');
      },
    );
  });
}
