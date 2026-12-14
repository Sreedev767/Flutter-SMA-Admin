import 'package:admin_app/core/connectivity/connectivity_notifier.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/features/bookings/application/bookings_notifier.dart';
import 'package:admin_app/features/bookings/domain/exceptions/booking_exceptions.dart';
import 'package:admin_app/features/bookings/domain/repositories/i_bookings_repository.dart';
import 'package:admin_app/features/bookings/infrastructure/dtos/booking_dtos.dart';
import 'package:admin_app/features/bookings/presentation/pages/booking_details_page.dart';
import 'package:admin_app/features/bookings/presentation/pages/bookings_page.dart';
import 'package:admin_app/features/bookings/presentation/pages/check_in_wizard_page.dart';
import 'package:admin_app/features/properties/application/properties_notifier.dart';
import 'package:admin_app/features/properties/domain/repositories/i_properties_repository.dart';
import 'package:admin_app/features/properties/infrastructure/dtos/property_dtos.dart';
import 'package:admin_app/features/rooms/application/rooms_notifier.dart';
import 'package:admin_app/features/rooms/domain/repositories/i_rooms_repository.dart';
import 'package:admin_app/features/rooms/infrastructure/dtos/room_bed_dtos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _MockBookingsRepository extends Mock implements IBookingsRepository {}

class _MockRoomsRepository extends Mock implements IRoomsRepository {}

class _MockPropertiesRepository extends Mock implements IPropertiesRepository {}

class _OnlineConnectivityService implements IConnectivityService {
  @override
  Future<ConnectivityStatus> checkStatus() async => ConnectivityStatus.online;

  @override
  Future<bool> hasInternetConnection() async => true;

  @override
  Stream<ConnectivityStatus> get onConnectivityChanged =>
      Stream<ConnectivityStatus>.value(ConnectivityStatus.online);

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
        monthlyRent: 9500,
        capacity: 2,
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

  testWidgets(
    'BookingsPage renders active stays and 1-tap Check-Out live-updates deposit settlement math',
    (tester) async {
      final bookingsRepo = _MockBookingsRepository();
      final roomsRepo = _MockRoomsRepository();
      final propsRepo = _MockPropertiesRepository();

      when(
        () => bookingsRepo.listBookings(propertyId: 7),
      ).thenAnswer((_) async => const [sampleBooking]);
      when(
        () => roomsRepo.loadRoomsBoard(propertyId: 7),
      ).thenAnswer((_) async => sampleRoomsBundle);
      when(() => propsRepo.getProperties()).thenAnswer(
        (_) async => const [
          PropertyItemDto(propertyId: 7, propertyName: 'DormIn Koramangala'),
        ],
      );
      when(
        () => propsRepo.getPropertyTypes(),
      ).thenAnswer((_) async => const []);

      final bookingsNotifier = BookingsNotifier(repository: bookingsRepo);
      await bookingsNotifier.loadBookings(propertyId: 7);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            connectivityServiceProvider.overrideWithValue(
              _OnlineConnectivityService(),
            ),
            activePropertyIdProvider.overrideWith(
              (ref) => _FixedActivePropertyIdNotifier(7),
            ),
            permissionsProvider.overrideWith((ref) async => ownerPermissions),
            bookingsRepositoryProvider.overrideWithValue(bookingsRepo),
            bookingsNotifierProvider.overrideWith((ref) => bookingsNotifier),
            roomsRepositoryProvider.overrideWithValue(roomsRepo),
            propertiesRepositoryProvider.overrideWithValue(propsRepo),
          ],
          child: const MaterialApp(home: BookingsPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bookings'), findsOneWidget);
      expect(find.text('Aarav Sharma'), findsOneWidget);
      expect(find.text('Room 101 · Bed 101-B'), findsOneWidget);

      await tester.tap(find.byKey(const Key('booking_checkout_501')));
      await tester.pumpAndSettle();

      expect(find.text('Check-Out Settlement'), findsOneWidget);
      expect(find.text('₹8,500'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('checkout_electricity_field')),
        '500',
      );
      await tester.enterText(
        find.byKey(const Key('checkout_damages_field')),
        '1000',
      );
      await tester.pumpAndSettle();

      expect(find.text('₹7,000'), findsOneWidget);
    },
  );

  testWidgets(
    'Deep-link from Visual Bed Map launches 3-Step Check-In Wizard pre-selected and masks Aadhaar on Step 3',
    (tester) async {
      final bookingsRepo = _MockBookingsRepository();
      final roomsRepo = _MockRoomsRepository();
      final propsRepo = _MockPropertiesRepository();

      when(
        () => bookingsRepo.listBookings(propertyId: 7),
      ).thenAnswer((_) async => const []);
      when(
        () => roomsRepo.loadRoomsBoard(propertyId: 7),
      ).thenAnswer((_) async => sampleRoomsBundle);
      when(() => propsRepo.getProperties()).thenAnswer(
        (_) async => const [
          PropertyItemDto(propertyId: 7, propertyName: 'DormIn Koramangala'),
        ],
      );
      when(
        () => propsRepo.getPropertyTypes(),
      ).thenAnswer((_) async => const []);

      final roomsNotifier = RoomsNotifier(repository: roomsRepo);
      await roomsNotifier.loadBoard(propertyId: 7);

      final router = GoRouter(
        initialLocation: '/bookings?roomId=101&bedId=1',
        routes: [
          GoRoute(
            path: '/bookings',
            builder: (context, state) => BookingsPage(
              preselectedRoomId: int.tryParse(
                state.uri.queryParameters['roomId'] ?? '',
              ),
              preselectedBedId: int.tryParse(
                state.uri.queryParameters['bedId'] ?? '',
              ),
            ),
          ),
          GoRoute(
            path: '/bookings/check-in',
            builder: (context, state) => CheckInWizardPage(
              preselectedRoomId: int.tryParse(
                state.uri.queryParameters['roomId'] ?? '',
              ),
              preselectedBedId: int.tryParse(
                state.uri.queryParameters['bedId'] ?? '',
              ),
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            connectivityServiceProvider.overrideWithValue(
              _OnlineConnectivityService(),
            ),
            activePropertyIdProvider.overrideWith(
              (ref) => _FixedActivePropertyIdNotifier(7),
            ),
            permissionsProvider.overrideWith((ref) async => ownerPermissions),
            bookingsRepositoryProvider.overrideWithValue(bookingsRepo),
            roomsRepositoryProvider.overrideWithValue(roomsRepo),
            roomsNotifierProvider.overrideWith((ref) => roomsNotifier),
            propertiesRepositoryProvider.overrideWithValue(propsRepo),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Resident Check-In'), findsOneWidget);
      expect(find.text('Bed 101-A'), findsOneWidget);

      await tester.tap(find.byKey(const Key('wizard_primary_btn_step_0')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('wizard_name_field')),
        'Diya Menon',
      );
      await tester.enterText(
        find.byKey(const Key('wizard_phone_field')),
        '9876501234',
      );
      await tester.enterText(
        find.byKey(const Key('wizard_aadhaar_field')),
        '234567001234',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('wizard_primary_btn_step_1')));
      await tester.pumpAndSettle();

      expect(find.text('XXXX-XXXX-1234'), findsOneWidget);
      expect(find.text('234567001234'), findsNothing);
      expect(find.text('Room 101 · Bed 101-A'), findsOneWidget);
    },
  );

  testWidgets(
    'BookingDetailsPage displays Access Restricted card cleanly on 403 KYC_ACCESS_DENIED',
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
      when(
        () => bookingsRepo.getSignedKycUrl(
          publicId: 'kyc/tenant_501',
          propertyId: 7,
        ),
      ).thenThrow(
        const KycAccessRestrictedException(
          'Accountant role cannot view private tenant KYC documents.',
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
              _OnlineConnectivityService(),
            ),
            activePropertyIdProvider.overrideWith(
              (ref) => _FixedActivePropertyIdNotifier(7),
            ),
            permissionsProvider.overrideWith((ref) async => ownerPermissions),
            bookingsRepositoryProvider.overrideWithValue(bookingsRepo),
            propertiesRepositoryProvider.overrideWithValue(propsRepo),
          ],
          child: const MaterialApp(home: BookingDetailsPage(bookingId: 501)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Aarav Sharma'), findsOneWidget);
      expect(find.text('XXXX-XXXX-1234'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('view_kyc_document_button')),
        200,
      );
      await tester.tap(find.byKey(const Key('view_kyc_document_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('kyc_access_restricted_card')), findsOneWidget);
      expect(find.text('KYC Access Restricted'), findsOneWidget);
    },
  );
}
