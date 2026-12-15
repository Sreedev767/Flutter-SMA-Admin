import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:admin_app/core/adaptive/domain/entities/property_feature_config.dart';
import 'package:admin_app/core/design/design.dart';
import 'package:admin_app/core/design_system/design_system.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/security/permissions/permissions_repository.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/core/theme/app_theme.dart';
import 'package:admin_app/features/dashboard/domain/entities/dashboard_section_result.dart';
import 'package:admin_app/features/dashboard/infrastructure/dtos/dashboard_dtos.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/priority/dashboard_top_header.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/priority/priority_quick_actions_grid.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/priority/property_isometric_hero.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/priority/property_setup_sheet.dart';
import 'package:admin_app/features/dashboard/presentation/widgets/priority/secondary_analytics_section.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  group('Static Isometric Property Hero & Property3DThumb (STEP 3a-2)', () {
    testWidgets(
      'PropertyIsometricHero renders transparent PNG per archetype, settles with zero tickers, preserves 200dp slot height, and handles tap',
      (tester) async {
        final expectedAssets = <PropertySubType, String>{
          PropertySubType.hostel: 'assets/images/property/hostel_3d.png',
          PropertySubType.pg: 'assets/images/property/pg_3d.png',
          PropertySubType.hotel: 'assets/images/property/hotel_3d.png',
          PropertySubType.stay: 'assets/images/property/stay_3d.png',
        };

        for (final subType in PropertySubType.values) {
          var tapped = false;
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.lightTheme(),
              home: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: 200,
                    child: PropertyIsometricHero(
                      subType: subType,
                      onTap: () => tapped = true,
                    ),
                  ),
                ),
              ),
            ),
          );

          // Must settle immediately — proves zero infinite Tickers / AnimationControllers.
          await tester.pumpAndSettle();

          final heroFinder = find.byType(PropertyIsometricHero);
          expect(heroFinder, findsOneWidget, reason: subType.name);
          expect(
            tester.getSize(heroFinder).height,
            PropertyIsometricHero.kDefaultSlotHeight,
            reason: 'Slot height must stay 200dp (no layout shift)',
          );

          final imgFinder = find.byKey(
            Key('property_isometric_hero_img_${subType.name}'),
          );
          expect(imgFinder, findsOneWidget, reason: subType.name);
          final imageWidget = tester.widget<Image>(imgFinder);
          expect(imageWidget.gaplessPlayback, isTrue);
          expect(imageWidget.image, isA<ResizeImage>());
          final resized = imageWidget.image as ResizeImage;
          expect(resized.imageProvider, isA<AssetImage>());
          expect(
            (resized.imageProvider as AssetImage).assetName,
            expectedAssets[subType],
          );

          // Caption removed in STEP 3a-2
          expect(find.text('360° live · Drag to orbit'), findsNothing);

          // Tap opens setup hub callback
          await tester.tap(find.byKey(const Key('property_isometric_hero_tap')));
          await tester.pump();
          expect(tapped, isTrue, reason: 'tap failed for ${subType.name}');
        }
      },
    );

    testWidgets(
      'PropertyIsometricHero renders graceful tokenized fallback when asset fails to load',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme(),
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 200,
                  child: PropertyIsometricHero(
                    subType: PropertySubType.hotel,
                    assetPathOverride:
                        'assets/images/property/missing_test_asset.png',
                    onTap: () {},
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('property_isometric_hero_fallback')),
          findsOneWidget,
        );
        expect(find.text('Hotel'), findsOneWidget);
      },
    );

    testWidgets(
      'Property3DThumb uses tokenized light & dark surfaces instead of hardcoded white (DS-02)',
      (tester) async {
        // Light unselected & selected
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme(),
            home: Scaffold(
              body: Row(
                children: [
                  Property3DThumb.forSubType(
                    PropertySubType.hostel,
                    key: const Key('thumb_light_unselected'),
                  ),
                  Property3DThumb.forSubType(
                    PropertySubType.pg,
                    key: const Key('thumb_light_selected'),
                    isSelected: true,
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        Container containerOf(Key key) => tester.widget<Container>(
          find.descendant(of: find.byKey(key), matching: find.byType(Container)),
        );

        final lightTokens = DesignColorTokens.light();
        final lightUnselectedDeco =
            containerOf(const Key('thumb_light_unselected')).decoration
                as ShapeDecoration;
        expect(lightUnselectedDeco.color, lightTokens.surfaceSecondary);
        expect(lightUnselectedDeco.color, isNot(Colors.white));

        final lightSelectedDeco =
            containerOf(const Key('thumb_light_selected')).decoration
                as ShapeDecoration;
        expect(lightSelectedDeco.color, lightTokens.brandContainer);

        // Pure OLED Dark unselected & selected (must NEVER be white!)
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme(),
            home: Scaffold(
              body: Row(
                children: [
                  Property3DThumb.forSubType(
                    PropertySubType.hotel,
                    key: const Key('thumb_dark_unselected'),
                  ),
                  Property3DThumb.forSubType(
                    PropertySubType.stay,
                    key: const Key('thumb_dark_selected'),
                    isSelected: true,
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final darkTokens = DesignColorTokens.dark();
        final darkUnselectedDeco =
            containerOf(const Key('thumb_dark_unselected')).decoration
                as ShapeDecoration;
        expect(darkUnselectedDeco.color, darkTokens.surfaceSecondary);
        expect(darkUnselectedDeco.color, isNot(Colors.white));

        final darkSelectedDeco =
            containerOf(const Key('thumb_dark_selected')).decoration
                as ShapeDecoration;
        expect(darkSelectedDeco.color, darkTokens.brandContainer);
        expect(darkSelectedDeco.color, isNot(Colors.white));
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

        final sheetSize = tester.getSize(find.byType(BottomSheetScaffold));
        expect(sheetSize.height, greaterThanOrEqualTo(900 * 0.85));
      },
    );
  });
}
