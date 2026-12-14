import 'package:admin_app/core/connectivity/connectivity_notifier.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/features/rooms/application/rooms_notifier.dart';
import 'package:admin_app/features/rooms/domain/repositories/i_rooms_repository.dart';
import 'package:admin_app/features/rooms/infrastructure/dtos/room_bed_dtos.dart';
import 'package:admin_app/features/rooms/presentation/pages/visual_bed_map_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRoomsRepository extends Mock implements IRoomsRepository {}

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

  const sampleBundle = RoomsBoardBundle(
    lookups: RoomMasterLookupsDto(
      floors: [
        FloorDto(floorId: 1, floorName: '1st Floor', floorNumber: 1),
        FloorDto(floorId: 2, floorName: '2nd Floor', floorNumber: 2),
      ],
    ),
    rooms: [
      RoomItemDto(
        roomId: 101,
        propertyId: 7,
        roomNumber: '101',
        floorId: 1,
        floorName: '1st Floor',
        roomTypeName: '2-Sharing AC',
        isAc: true,
        monthlyRent: 9500,
        capacity: 2,
        beds: [
          BedItemDto(
            bedId: 1,
            roomId: 101,
            propertyId: 7,
            bedNumber: '101-A',
            bedTypeName: 'Single Cot',
            monthlyRent: 9500,
            status: BedStatus.vacant,
          ),
          BedItemDto(
            bedId: 2,
            roomId: 101,
            propertyId: 7,
            bedNumber: '101-B',
            bedTypeName: 'Single Cot',
            monthlyRent: 9500,
            status: BedStatus.occupied,
            occupantName: 'Aarav Sharma',
            rentStatus: 'Paid',
          ),
        ],
      ),
      RoomItemDto(
        roomId: 201,
        propertyId: 7,
        roomNumber: '201',
        floorId: 2,
        floorName: '2nd Floor',
        roomTypeName: 'Single Non-AC',
        monthlyRent: 11000,
        capacity: 1,
        beds: [
          BedItemDto(
            bedId: 3,
            roomId: 201,
            propertyId: 7,
            bedNumber: '201-A',
            status: BedStatus.notice,
            occupantName: 'Meera Iyer',
            vacateDate: '15 Jul',
          ),
        ],
      ),
    ],
  );

  Widget buildTestApp(IRoomsRepository repo) {
    final notifier = RoomsNotifier(repository: repo);
    notifier.loadBoard(propertyId: 7);

    return ProviderScope(
      overrides: [
        connectivityServiceProvider.overrideWithValue(
          _OnlineConnectivityService(),
        ),
        activePropertyIdProvider.overrideWith(
          (ref) => _FixedActivePropertyIdNotifier(7),
        ),
        permissionsProvider.overrideWith((ref) async => ownerPermissions),
        roomsRepositoryProvider.overrideWithValue(repo),
        roomsNotifierProvider.overrideWith((ref) => notifier),
      ],
      child: const MaterialApp(home: VisualBedMapPage()),
    );
  }

  testWidgets(
    'renders VisualBedMapPage live Board with floors, occupancy strip, Owner Manage rooms link, and 1-tap Vacant bed sheet without management actions',
    (tester) async {
      final repo = _MockRoomsRepository();
      when(
        () => repo.loadRoomsBoard(propertyId: 7),
      ).thenAnswer((_) async => sampleBundle);

      await tester.pumpWidget(buildTestApp(repo));
      await tester.pumpAndSettle();

      expect(find.text('Live Beds Board'), findsOneWidget);
      expect(find.textContaining('DormIn Koramangala'), findsOneWidget);
      expect(find.byKey(const Key('board_manage_rooms_link')), findsOneWidget);
      expect(find.text('1st Floor'), findsOneWidget);
      expect(find.text('2nd Floor'), findsOneWidget);
      expect(find.text('Room 101'), findsOneWidget);
      expect(find.text('101-A'), findsOneWidget);
      expect(find.text('101-B'), findsOneWidget);

      // 1-tap on Vacant bed 101-A -> opens operational sheet with Check-In Tenant CTA
      // and NO Edit/Archive Bed management actions (moved to ManageRoomsBedsPage)
      await tester.tap(find.text('101-A'));
      await tester.pumpAndSettle();

      expect(find.text('Bed 101-A · Room 101'), findsOneWidget);
      expect(find.text('Check-In Tenant'), findsOneWidget);
      expect(find.text('Edit Bed'), findsNothing);
      expect(find.text('Archive Bed'), findsNothing);
    },
  );

  testWidgets(
    '1-tap on Occupied bed opens IosG2BottomSheet with occupant summary & quick actions',
    (tester) async {
      final repo = _MockRoomsRepository();
      when(
        () => repo.loadRoomsBoard(propertyId: 7),
      ).thenAnswer((_) async => sampleBundle);

      await tester.pumpWidget(buildTestApp(repo));
      await tester.pumpAndSettle();

      await tester.tap(find.text('101-B'));
      await tester.pumpAndSettle();

      expect(find.text('Bed 101-B · Room 101'), findsOneWidget);
      expect(find.text('Aarav Sharma'), findsWidgets);
      expect(find.text('Collect Rent'), findsOneWidget);
      expect(find.text('Check-Out'), findsOneWidget);
      expect(find.text('View Details'), findsOneWidget);
    },
  );
}
