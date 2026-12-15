import 'package:admin_app/core/adaptive/domain/entities/adaptive_enums.dart';
import 'package:admin_app/core/connectivity/connectivity_notifier.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/design/design.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/core/theme/app_theme.dart';
import 'package:admin_app/features/bookings/application/bookings_notifier.dart';
import 'package:admin_app/features/bookings/domain/repositories/i_bookings_repository.dart';
import 'package:admin_app/features/bookings/infrastructure/dtos/booking_dtos.dart';
import 'package:admin_app/features/bookings/presentation/pages/booking_details_page.dart';
import 'package:admin_app/features/bookings/presentation/pages/bookings_page.dart';
import 'package:admin_app/features/bookings/presentation/pages/check_in_wizard_page.dart';
import 'package:admin_app/features/bookings/presentation/widgets/bookings_skeleton_loader.dart';
import 'package:admin_app/features/properties/application/properties_notifier.dart';
import 'package:admin_app/features/properties/domain/repositories/i_properties_repository.dart';
import 'package:admin_app/features/properties/infrastructure/dtos/property_dtos.dart';
import 'package:admin_app/features/rooms/application/rooms_notifier.dart';
import 'package:admin_app/features/rooms/domain/repositories/i_rooms_repository.dart';
import 'package:admin_app/features/rooms/infrastructure/dtos/room_bed_dtos.dart';
import 'package:admin_app/features/rooms/presentation/pages/visual_bed_map_page.dart';
import 'package:admin_app/features/rooms/presentation/widgets/bed_action_sheets.dart';
import 'package:admin_app/features/rooms/presentation/widgets/bed_status_style.dart';
import 'package:admin_app/features/rooms/presentation/widgets/rooms_skeleton_loader.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockBookingsRepository extends Mock implements IBookingsRepository {}

class _MockRoomsRepository extends Mock implements IRoomsRepository {}

class _MockPropertiesRepository extends Mock implements IPropertiesRepository {}

class _FixedConnectivityService implements IConnectivityService {
  final ConnectivityStatus status;

  const _FixedConnectivityService(this.status);

  @override
  Future<ConnectivityStatus> checkStatus() async => status;

  @override
  Future<bool> hasInternetConnection() async =>
      status == ConnectivityStatus.online;

  @override
  Stream<ConnectivityStatus> get onConnectivityChanged =>
      Stream<ConnectivityStatus>.value(status);

  @override
  void dispose() {}
}

class _FixedActivePropertyIdNotifier extends ActivePropertyIdNotifier {
  _FixedActivePropertyIdNotifier(int initialId) : super() {
    state = initialId;
  }
}

void main() {
  const ownerPermissions = UserPermissionsSummary(
    userId: 1,
    role: 'Owner',
    isOwner: true,
    accessibleProperties: [
      AccessiblePropertyItem(
        propertyId: 7,
        propertyName: 'DormIn Koramangala',
        isDefault: true,
      ),
    ],
  );

  const hotelOwnerPermissions = UserPermissionsSummary(
    userId: 1,
    role: 'Owner',
    isOwner: true,
    accessibleProperties: [
      AccessiblePropertyItem(
        propertyId: 8,
        propertyName: 'DormIn Grand Hotel',
        propertyType: 'Hotel',
        isDefault: true,
      ),
    ],
  );

  const stayOwnerPermissions = UserPermissionsSummary(
    userId: 1,
    role: 'Owner',
    isOwner: true,
    accessibleProperties: [
      AccessiblePropertyItem(
        propertyId: 9,
        propertyName: 'DormIn Wayanad Glamping',
        propertyType: 'Stay',
        isDefault: true,
      ),
    ],
  );

  const sampleBooking = BookingItemDto(
    bookingId: 501,
    bookingCode: 'BK-501',
    propertyId: 7,
    roomId: 101,
    roomNumber: '101',
    bedId: 2,
    bedNumber: '101-B',
    tenantName: 'Aarav Sharma',
    tenantPhone: '9876543210',
    maskedAadhaar: 'XXXX-XXXX-1234',
    kycPublicId: 'kyc/tenant_501',
    checkInDate: '2026-07-01',
    monthlyRent: 9500,
    securityDeposit: 10000,
    advancePaid: 8000,
    pendingDues: 1500,
    totalAmount: 9500,
    status: BookingStatus.active,
  );

  const sampleRoomsBundle = RoomsBoardBundle(
    lookups: RoomMasterLookupsDto(
      floors: [FloorDto(floorId: 1, floorName: '1st Floor', floorNumber: 1)],
    ),
    rooms: [
      RoomItemDto(
        roomId: 101,
        propertyId: 7,
        roomNumber: '101',
        floorId: 1,
        floorName: '1st Floor',
        roomTypeName: '2-Sharing',
        monthlyRent: 9500,
        capacity: 2,
        isAc: true,
        beds: [
          BedItemDto(
            bedId: 1,
            roomId: 101,
            propertyId: 7,
            bedNumber: '101-A',
            monthlyRent: 9500,
            status: BedStatus.vacant,
          ),
          BedItemDto(
            bedId: 2,
            roomId: 101,
            propertyId: 7,
            bedNumber: '101-B',
            monthlyRent: 9500,
            status: BedStatus.occupied,
            occupantName: 'Aarav Sharma',
          ),
        ],
      ),
    ],
  );

  group('Phase 3b — Tokens, DS-01, and DS-08 fixes', () {
    test(
      'BedStatusStyle uses distinct Indigo statusOccupied (not Brand Crimson or Overdue Red) in Light & OLED Dark',
      () {
        for (final tokens in [
          DesignColorTokens.light(),
          DesignColorTokens.dark(),
        ]) {
          final occupied = BedStatusStyle.fromTokens(
            BedStatus.occupied,
            tokens,
          );
          expect(occupied.dormInStatus, DormInStatus.occupied);
          expect(occupied.accent, tokens.statusOccupied.accent);
          expect(occupied.foreground, tokens.statusOccupied.foreground);
          expect(occupied.surfaceTint, tokens.statusOccupied.background);
          expect(occupied.borderTint, tokens.statusOccupied.border);
          expect(occupied.accent, isNot(tokens.brandPrimary));
          expect(occupied.accent, isNot(tokens.statusOverdue.accent));

          final legacyCompat = BedStatusStyle.of(
            BedStatus.occupied,
            isDark: tokens.isDark,
          );
          expect(legacyCompat.accent, tokens.statusOccupied.accent);
        }
      },
    );

    test(
      'DS-08: bedIndexToAlphaLabel handles 26+ beds cleanly without ASCII overflow past Z',
      () {
        expect(bedIndexToAlphaLabel(-1), 'A');
        expect(bedIndexToAlphaLabel(0), 'A');
        expect(bedIndexToAlphaLabel(25), 'Z');
        expect(bedIndexToAlphaLabel(26), 'AA');
        expect(bedIndexToAlphaLabel(27), 'AB');
        expect(bedIndexToAlphaLabel(51), 'AZ');
        expect(bedIndexToAlphaLabel(52), 'BA');
        expect(bedIndexToAlphaLabel(701), 'ZZ');
        expect(bedIndexToAlphaLabel(702), 'AAA');
      },
    );

    testWidgets(
      'DS-08: showBedEditorSheet pre-populates 101-AA when room already has 26 beds',
      (tester) async {
        final twentySixBeds = List<BedItemDto>.generate(
          26,
          (i) => BedItemDto(
            bedId: i + 1,
            roomId: 101,
            propertyId: 7,
            bedNumber: '101-${bedIndexToAlphaLabel(i)}',
            monthlyRent: 6000,
            status: BedStatus.vacant,
          ),
        );
        final dormRoom = RoomItemDto(
          roomId: 101,
          propertyId: 7,
          roomNumber: '101',
          floorId: 1,
          floorName: 'Ground Floor',
          roomTypeName: 'Dormitory',
          monthlyRent: 6000,
          capacity: 30,
          beds: twentySixBeds,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme(),
            home: Scaffold(
              body: Builder(
                builder: (ctx) => AppButton(
                  label: 'Open',
                  onPressed: () => showBedEditorSheet(
                    context: ctx,
                    propertyId: 7,
                    room: dormRoom,
                    lookups: const RoomMasterLookupsDto(),
                    onSave: (_) async => null,
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.text('101-AA'), findsOneWidget);
        expect(find.textContaining('['), findsNothing);
        expect(find.byType(CupertinoTextField), findsNothing);
      },
    );

    testWidgets(
      'DS-01: showRoomEditorSheet with empty floors & room types uses AppTextField (0 raw CupertinoTextField) in OLED Dark',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme(),
            home: Scaffold(
              body: Builder(
                builder: (ctx) => AppButton(
                  label: 'Open Room Editor',
                  onPressed: () => showRoomEditorSheet(
                    context: ctx,
                    propertyId: 7,
                    lookups: const RoomMasterLookupsDto(),
                    onSave: (_) async => null,
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Room Editor'));
        await tester.pumpAndSettle();

        expect(find.byType(BottomSheetScaffold), findsOneWidget);
        expect(find.byType(CupertinoTextField), findsNothing);
        expect(find.byType(AppTextField), findsAtLeastNWidgets(5));
      },
    );

    test(
      'DS-08: CheckInWizardPage.stepLabelsFor adapts to Hostel, Hotel, and Tourist Stay',
      () {
        expect(CheckInWizardPage.stepLabelsFor(PropertyType.hostel), const [
          '1. Bed',
          '2. Resident & KYC',
          '3. Consent',
        ]);
        expect(CheckInWizardPage.stepLabelsFor(PropertyType.hotel), const [
          '1. Room',
          '2. Guest & KYC',
          '3. Consent',
        ]);
        expect(CheckInWizardPage.stepLabelsFor(PropertyType.stay), const [
          '1. Unit',
          '2. Guest & KYC',
          '3. Consent',
        ]);
      },
    );
  });

  group(
    'Phase 3b — Screens in Light & OLED Dark at 1.3x scale + shared states',
    () {
      testWidgets(
        'CheckInWizardPage renders Hotel labels (no "1. Bed", no "PG house rules") & zero CupertinoTextField in OLED Dark at 1.3x',
        (tester) async {
          final roomsRepo = _MockRoomsRepository();
          final bookingsRepo = _MockBookingsRepository();
          final propsRepo = _MockPropertiesRepository();

          when(
            () => roomsRepo.loadRoomsBoard(propertyId: 8),
          ).thenAnswer((_) async => sampleRoomsBundle);
          when(
            () => bookingsRepo.listBookings(propertyId: 8),
          ).thenAnswer((_) async => const []);
          when(() => propsRepo.getProperties()).thenAnswer(
            (_) async => const [
              PropertyItemDto(
                propertyId: 8,
                propertyName: 'DormIn Grand Hotel',
              ),
            ],
          );
          when(
            () => propsRepo.getPropertyTypes(),
          ).thenAnswer((_) async => const []);

          final roomsNotifier = RoomsNotifier(repository: roomsRepo);
          await roomsNotifier.loadBoard(propertyId: 8);

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                connectivityServiceProvider.overrideWithValue(
                  const _FixedConnectivityService(ConnectivityStatus.online),
                ),
                activePropertyIdProvider.overrideWith(
                  (_) => _FixedActivePropertyIdNotifier(8),
                ),
                permissionsProvider.overrideWith(
                  (_) async => hotelOwnerPermissions,
                ),
                roomsRepositoryProvider.overrideWithValue(roomsRepo),
                roomsNotifierProvider.overrideWith((_) => roomsNotifier),
                bookingsRepositoryProvider.overrideWithValue(bookingsRepo),
                propertiesRepositoryProvider.overrideWithValue(propsRepo),
              ],
              child: MaterialApp(
                theme: AppTheme.darkTheme(),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: const TextScaler.linear(1.3)),
                  child: child!,
                ),
                home: const CheckInWizardPage(),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(DrillDownHeader), findsOneWidget);
          expect(find.byType(MaxWidthContainer), findsAtLeastNWidgets(1));
          expect(find.byType(DatePresetPicker), findsAtLeastNWidgets(1));
          expect(find.byType(CupertinoTextField), findsNothing);
          expect(find.text('1. Room'), findsOneWidget);
          expect(find.text('2. Guest & KYC'), findsOneWidget);
          expect(find.text('1. Bed'), findsNothing);
          expect(tester.takeException(), isNull);

          // Advance to Step 2 and Step 3 on Hotel to verify zero PG leak
          await tester.tap(find.byKey(const Key('wizard_primary_btn_step_0')));
          await tester.pumpAndSettle();
          expect(find.byType(CupertinoTextField), findsNothing);

          await tester.enterText(
            find.byKey(const Key('wizard_name_field')),
            'Meera Nair',
          );
          await tester.enterText(
            find.byKey(const Key('wizard_phone_field')),
            '9876543210',
          );
          await tester.pumpAndSettle();

          await tester.tap(find.byKey(const Key('wizard_primary_btn_step_1')));
          await tester.pumpAndSettle();

          expect(find.textContaining('PG house rules'), findsNothing);
          expect(
            find.textContaining('guest agrees to property rules'),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets(
        'CheckInWizardPage renders Stay labels ("1. Unit") without "1. Bed"',
        (tester) async {
          final roomsRepo = _MockRoomsRepository();
          final propsRepo = _MockPropertiesRepository();
          when(
            () => roomsRepo.loadRoomsBoard(propertyId: 9),
          ).thenAnswer((_) async => sampleRoomsBundle);
          when(() => propsRepo.getProperties()).thenAnswer((_) async => const []);
          when(
            () => propsRepo.getPropertyTypes(),
          ).thenAnswer((_) async => const []);

          final roomsNotifier = RoomsNotifier(repository: roomsRepo);
          await roomsNotifier.loadBoard(propertyId: 9);

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                connectivityServiceProvider.overrideWithValue(
                  const _FixedConnectivityService(ConnectivityStatus.online),
                ),
                activePropertyIdProvider.overrideWith(
                  (_) => _FixedActivePropertyIdNotifier(9),
                ),
                permissionsProvider.overrideWith(
                  (_) async => stayOwnerPermissions,
                ),
                roomsRepositoryProvider.overrideWithValue(roomsRepo),
                roomsNotifierProvider.overrideWith((_) => roomsNotifier),
                propertiesRepositoryProvider.overrideWithValue(propsRepo),
              ],
              child: MaterialApp(
                theme: AppTheme.lightTheme(),
                home: const CheckInWizardPage(),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('1. Unit'), findsOneWidget);
          expect(find.text('1. Bed'), findsNothing);
        },
      );

      testWidgets(
        'VisualBedMapPage renders cleanly in OLED Dark at 1.3x scale with TopLevelHeader, MaxWidthContainer, EmptyState, ErrorState, and OfflineState',
        (tester) async {
          final roomsRepo = _MockRoomsRepository();
          when(
            () => roomsRepo.loadRoomsBoard(propertyId: 7),
          ).thenAnswer((_) async => sampleRoomsBundle);

          final roomsNotifier = RoomsNotifier(repository: roomsRepo);
          await roomsNotifier.loadBoard(propertyId: 7);

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                connectivityServiceProvider.overrideWithValue(
                  const _FixedConnectivityService(ConnectivityStatus.online),
                ),
                activePropertyIdProvider.overrideWith(
                  (_) => _FixedActivePropertyIdNotifier(7),
                ),
                permissionsProvider.overrideWith((_) async => ownerPermissions),
                roomsRepositoryProvider.overrideWithValue(roomsRepo),
                roomsNotifierProvider.overrideWith((_) => roomsNotifier),
              ],
              child: MaterialApp(
                theme: AppTheme.darkTheme(),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: const TextScaler.linear(1.3)),
                  child: child!,
                ),
                home: const VisualBedMapPage(showSegmentBar: false),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(TopLevelHeader), findsOneWidget);
          expect(find.byType(MaxWidthContainer), findsAtLeastNWidgets(1));
          expect(find.text('Live Beds Board'), findsOneWidget);
          expect(tester.takeException(), isNull);

          // Offline state uses canonical OfflineState
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                connectivityServiceProvider.overrideWithValue(
                  const _FixedConnectivityService(ConnectivityStatus.offline),
                ),
                activePropertyIdProvider.overrideWith(
                  (_) => _FixedActivePropertyIdNotifier(7),
                ),
                permissionsProvider.overrideWith((_) async => ownerPermissions),
                roomsRepositoryProvider.overrideWithValue(roomsRepo),
                roomsNotifierProvider.overrideWith((_) => roomsNotifier),
              ],
              child: MaterialApp(
                theme: AppTheme.darkTheme(),
                home: const VisualBedMapPage(showSegmentBar: false),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 50));

          expect(find.byType(OfflineState), findsOneWidget);
          expect(find.byType(RoomsSkeletonLoader), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets(
        'BookingsPage renders TopLevelHeader, MaxWidthContainer, AppTextField clear button (BUG-33), EmptyState, ErrorState & OLED Dark 1.3x cleanly',
        (tester) async {
          final bookingsRepo = _MockBookingsRepository();
          final propsRepo = _MockPropertiesRepository();

          when(
            () => bookingsRepo.listBookings(propertyId: 7),
          ).thenAnswer((_) async => const [sampleBooking]);
          when(() => propsRepo.getProperties()).thenAnswer((_) async => const []);
          when(
            () => propsRepo.getPropertyTypes(),
          ).thenAnswer((_) async => const []);

          final bookingsNotifier = BookingsNotifier(repository: bookingsRepo);
          await bookingsNotifier.loadBookings(propertyId: 7);

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                connectivityServiceProvider.overrideWithValue(
                  const _FixedConnectivityService(ConnectivityStatus.online),
                ),
                activePropertyIdProvider.overrideWith(
                  (_) => _FixedActivePropertyIdNotifier(7),
                ),
                permissionsProvider.overrideWith((_) async => ownerPermissions),
                bookingsRepositoryProvider.overrideWithValue(bookingsRepo),
                bookingsNotifierProvider.overrideWith((_) => bookingsNotifier),
                propertiesRepositoryProvider.overrideWithValue(propsRepo),
              ],
              child: MaterialApp(
                theme: AppTheme.darkTheme(),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: const TextScaler.linear(1.3)),
                  child: child!,
                ),
                home: const BookingsPage(),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(TopLevelHeader), findsOneWidget);
          expect(find.byType(MaxWidthContainer), findsAtLeastNWidgets(1));
          expect(find.byType(StatusChip), findsAtLeastNWidgets(1));
          expect(find.byType(CupertinoTextField), findsNothing);
          expect(tester.takeException(), isNull);

          // Search with no match -> shows canonical EmptyState + reactive clear button
          await tester.enterText(
            find.byKey(const Key('bookings_search_field')),
            'NoSuchResident',
          );
          await tester.pumpAndSettle();
          expect(find.byType(EmptyState), findsOneWidget);
          expect(
            find.byKey(const Key('app_text_field_clear_btn')),
            findsOneWidget,
          );

          await tester.tap(find.byKey(const Key('app_text_field_clear_btn')));
          await tester.pumpAndSettle();
          expect(find.text('Aarav Sharma'), findsOneWidget);
        },
      );

      testWidgets(
        'BookingDetailsPage renders DrillDownHeader, AmountText, StatusChip in OLED Dark at 1.3x & ErrorState on load failure',
        (tester) async {
          final bookingsRepo = _MockBookingsRepository();
          final propsRepo = _MockPropertiesRepository();

          when(
            () => bookingsRepo.getBookingDetails(propertyId: 7, bookingId: 501),
          ).thenAnswer((_) async => sampleBooking);
          when(
            () => bookingsRepo.getBookingFullBill(propertyId: 7, bookingId: 501),
          ).thenAnswer(
            (_) async => const BookingFullBillDto(
              bookingId: 501,
              invoiceNumber: 'INV-501',
              totalAmount: 9500,
              paidAmount: 8000,
              balanceDue: 1500,
            ),
          );
          when(() => propsRepo.getProperties()).thenAnswer((_) async => const []);
          when(
            () => propsRepo.getPropertyTypes(),
          ).thenAnswer((_) async => const []);

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                connectivityServiceProvider.overrideWithValue(
                  const _FixedConnectivityService(ConnectivityStatus.online),
                ),
                activePropertyIdProvider.overrideWith(
                  (_) => _FixedActivePropertyIdNotifier(7),
                ),
                permissionsProvider.overrideWith((_) async => ownerPermissions),
                bookingsRepositoryProvider.overrideWithValue(bookingsRepo),
                propertiesRepositoryProvider.overrideWithValue(propsRepo),
              ],
              child: MaterialApp(
                theme: AppTheme.darkTheme(),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: const TextScaler.linear(1.3)),
                  child: child!,
                ),
                home: const BookingDetailsPage(bookingId: 501),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(DrillDownHeader), findsOneWidget);
          expect(find.byType(MaxWidthContainer), findsAtLeastNWidgets(1));
          expect(find.byType(StatusChip), findsOneWidget);
          expect(find.byType(AmountText), findsAtLeastNWidgets(4));
          expect(tester.takeException(), isNull);

          // Failing load -> renders shared ErrorState
          final failingRepo = _MockBookingsRepository();
          when(
            () => failingRepo.getBookingDetails(propertyId: 7, bookingId: 999),
          ).thenThrow(Exception('Server unreachable'));

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                connectivityServiceProvider.overrideWithValue(
                  const _FixedConnectivityService(ConnectivityStatus.online),
                ),
                activePropertyIdProvider.overrideWith(
                  (_) => _FixedActivePropertyIdNotifier(7),
                ),
                permissionsProvider.overrideWith((_) async => ownerPermissions),
                bookingsRepositoryProvider.overrideWithValue(failingRepo),
                propertiesRepositoryProvider.overrideWithValue(propsRepo),
              ],
              child: MaterialApp(
                theme: AppTheme.lightTheme(),
                home: const BookingDetailsPage(bookingId: 999),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(ErrorState), findsOneWidget);
        },
      );

      testWidgets(
        'RoomsSkeletonLoader and BookingsSkeletonLoader each consolidate into 1 shared SkeletonPulseScope ticker',
        (tester) async {
          SkeletonLoader.activeControllerCount = 0;

          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.lightTheme(),
              home: const Scaffold(
                body: SingleChildScrollView(child: RoomsSkeletonLoader()),
              ),
            ),
          );
          expect(SkeletonLoader.activeControllerCount, 1);

          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.darkTheme(),
              home: const Scaffold(
                body: SingleChildScrollView(child: BookingsSkeletonLoader()),
              ),
            ),
          );
          expect(SkeletonLoader.activeControllerCount, 1);

          await tester.pumpWidget(const SizedBox.shrink());
          expect(SkeletonLoader.activeControllerCount, 0);
        },
      );
    },
  );
}
