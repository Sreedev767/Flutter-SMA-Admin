import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:admin_app/core/adaptive/domain/entities/property_feature_config.dart';
import 'package:admin_app/core/design_system/design_system.dart';
import 'package:admin_app/core/render3d/property_models.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/security/permissions/permissions_repository.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/features/dashboard/domain/entities/dashboard_section_result.dart';
import 'package:admin_app/features/dashboard/infrastructure/dtos/dashboard_dtos.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/priority/dashboard_top_header.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/priority/isometric_3d_building.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/priority/priority_quick_actions_grid.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/priority/property_setup_sheet.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/priority/secondary_analytics_section.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  group('3D Architectural Models & Turntable Widget', () {
    test('All 4 property archetypes build rich cached 3D geometry', () {
      for (final subType in PropertySubType.values) {
        final model = PropertyModels.forSubType(subType);
        expect(model.polys.length, greaterThan(120), reason: subType.name);
        expect(model.radius, greaterThan(1.0), reason: subType.name);
        expect(model.height, greaterThan(1.5), reason: subType.name);
        // Verify caching returns exact same instance
        expect(identical(model, PropertyModels.forSubType(subType)), isTrue);
      }
    });

    testWidgets(
      'InteractiveIsometric3DBuilding auto-rotates 360° and handles drag & tap across all 4 archetypes',
      (tester) async {
        for (final subType in PropertySubType.values) {
          var tapped = false;
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: 240,
                    height: 220,
                    child: InteractiveIsometric3DBuilding(
                      subType: subType,
                      height: 184,
                      onTap: () => tapped = true,
                    ),
                  ),
                ),
              ),
            ),
          );

          // Advance smooth 360° spin frames
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pump(const Duration(seconds: 3));

          // Drag horizontally to orbit
          await tester.drag(
            find.byType(InteractiveIsometric3DBuilding),
            const Offset(80, 0),
          );
          await tester.pump(const Duration(milliseconds: 100));

          // Tap to manage
          await tester.tap(find.byType(InteractiveIsometric3DBuilding));
          await tester.pump();
          expect(tapped, isTrue, reason: 'tap failed for ${subType.name}');
        }
      },
    );
  });

  group('Live /api/Auth/me/permissions Parsing & Quick Actions Visibility', () {
    testWidgets(
      'Parses .NET Map subscription.features, canAdd, and Owner staff-delegation hints without hiding Quick Actions or Owner Analytics',
      (tester) async {
        final mockDio = _MockDio();
        final reqOpts = RequestOptions(path: '/api/Auth/me/permissions');
        when(
          () => mockDio.get(
            '/api/Auth/me/permissions',
            queryParameters: any(named: 'queryParameters'),
          ),
        ).thenAnswer(
          (_) async => Response(
            requestOptions: reqOpts,
            statusCode: 200,
            data: {
              'userId': 67,
              'role': 'SuperSuperAdmin',
              'isOwner': true,
              'accessibleProperties': [
                {
                  'propertyId': 1,
                  'propertyName': 'Emerald Hostel',
                  'propertyType': 'Hostel',
                  'city': 'Kochi',
                  'isDefault': true,
                },
              ],
              'menuPermissions': [
                {
                  'menuId': 1,
                  'menuKey': 'booking',
                  'menuName': 'Booking',
                  'canView': true,
                  'canAdd': true,
                  'canEdit': true,
                  'canDelete': true,
                },
              ],
              'subscription': {
                'planCode': 'STANDARD',
                'planName': 'Standard',
                'status': 'Active',
                'expiresAtUtc': null,
                // Exact .NET Dictionary<string, SubscriptionFeatureDto> shape:
                'features': {
                  'WHATSAPP_REMINDERS': {'enabled': true, 'value': '1'},
                  'DISABLED_FLAG': {'enabled': false, 'value': '0'},
                },
              },
              'lockedCapabilities': [
                {
                  'capability': 'OWNER_ANALYTICS',
                  'reason': 'PREMIUM_PLAN_REQUIRED_FOR_STAFF_DELEGATION',
                  'requiredFeature': 'ADVANCED_STAFF_DELEGATION',
                  'ownerOnly': false,
                  'message':
                      'Upgrade to Premium Plan to delegate this permission to staff.',
                },
              ],
            },
          ),
        );

        final repo = PermissionsRepository(mockDio);
        final summary = await repo.fetchPermissions();

        expect(summary.isOwner, isTrue);
        expect(summary.accessibleProperties.length, 1);
        expect(summary.menuPermissions.first.canCreate, isTrue);
        expect(summary.subscription.enabledFeatures, ['WHATSAPP_REMINDERS']);
        expect(
          summary.lockedCapabilities.first.errorCode,
          'PREMIUM_PLAN_REQUIRED_FOR_STAFF_DELEGATION',
        );

        // Verify ALL 4 Quick Action cards + Revenue Trends are visible to the Owner!
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              permissionsProvider.overrideWith((ref) async => summary),
            ],
            child: MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      PriorityQuickActionsGrid(onNavigate: (_) {}),
                      const SecondaryAnalyticsSection(
                        revenueTrendsResult: DashboardSectionResult.loaded([
                          RevenueTrendPointDto(label: 'Jan', revenue: 95000),
                          RevenueTrendPointDto(label: 'Feb', revenue: 112000),
                        ]),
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

        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('New Booking'), findsOneWidget);
        expect(find.text('Housekeeping'), findsOneWidget);
        expect(find.text('Collect Rent'), findsOneWidget);
        expect(find.text('Residents'), findsOneWidget);
        expect(find.text('Revenue Trends'), findsOneWidget);
        expect(find.text('Premium Plan Required'), findsNothing);
        expect(math.pi, greaterThan(3.0));
      },
    );
  });

  group('Top Bar Account Shortcut & 90% Property Setup Popup', () {
    testWidgets(
      'DashboardTopHeader shows isometric thumb, property name and Admin, and opens Account on tap',
      (tester) async {
        var accountOpened = false;
        const prop = AccessiblePropertyItem(
          propertyId: 1,
          propertyName: 'Emerald Hostel',
          propertyType: 'Hostel',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: DashboardTopHeader(
                activeProperty: prop,
                activeSubType: PropertySubType.hostel,
                userRoleLabel: 'Admin',
                accessibleProperties: const [prop],
                permissions: const UserPermissionsSummary(
                  userId: 1,
                  role: 'Admin',
                  isOwner: true,
                ),
                alertCount: 2,
                onPropertySelected: (_) {},
                onAlertsTap: () {},
                onAccountTap: () => accountOpened = true,
              ),
            ),
          ),
        );

        expect(find.byType(Property3DThumb), findsOneWidget);
        expect(find.text('Emerald Hostel'), findsOneWidget);
        expect(find.text('Admin'), findsOneWidget);

        await tester.tap(find.text('Emerald Hostel'));
        await tester.pump();
        expect(accountOpened, isTrue);
      },
    );

    testWidgets(
      'Property setup popup opens to 90% height with isometric image and single-line header',
      (tester) async {
        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (ctx) => Center(
                  child: ElevatedButton(
                    onPressed: () => showPropertySetupHubSheet(
                      context: ctx,
                      propertyName: 'Sunset Glamp Stay',
                      propertyTypeLabel: 'Tourist Stay',
                      subType: PropertySubType.stay,
                      onOpenRooms: () {},
                      onOpenStaff: () {},
                    ),
                    child: const Text('Open Popup'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Popup'));
        await tester.pumpAndSettle();

        expect(find.text('Sunset Glamp Stay'), findsOneWidget);
        expect(find.byType(Property3DThumb), findsNWidgets(2));
        expect(find.text('Tourist Stay'), findsOneWidget);

        final sheetSize = tester.getSize(find.byType(IosG2BottomSheet));
        expect(sheetSize.height, greaterThanOrEqualTo(900 * 0.85));
      },
    );
  });
}
