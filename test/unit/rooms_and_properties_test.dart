import 'dart:convert';

import 'package:admin_app/features/properties/application/properties_notifier.dart';
import 'package:admin_app/features/properties/domain/repositories/i_properties_repository.dart';
import 'package:admin_app/features/properties/infrastructure/datasources/properties_remote_data_source.dart';
import 'package:admin_app/features/properties/infrastructure/dtos/property_dtos.dart';
import 'package:admin_app/features/rooms/application/rooms_notifier.dart';
import 'package:admin_app/features/rooms/domain/repositories/i_rooms_repository.dart';
import 'package:admin_app/features/rooms/infrastructure/datasources/rooms_remote_data_source.dart';
import 'package:admin_app/features/rooms/infrastructure/dtos/room_bed_dtos.dart';
import 'package:admin_app/features/rooms/infrastructure/repositories/rooms_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDio extends Mock implements Dio {}

class _MockRoomsRemoteDataSource extends Mock
    implements IRoomsRemoteDataSource {}

class _MockRoomsRepository extends Mock implements IRoomsRepository {}

class _MockPropertiesRepository extends Mock implements IPropertiesRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const UpsertRoomPayload(
        propertyId: 1,
        roomNumber: '101',
        monthlyRent: 8000,
      ),
    );
    registerFallbackValue(
      const UpsertBedPayload(
        propertyId: 1,
        roomId: 1,
        bedNumber: '101-A',
        monthlyRent: 8000,
      ),
    );
    registerFallbackValue(
      const UpdatePropertyPayload(propertyId: 1, propertyName: 'DormIn Alpha'),
    );
  });

  group('Room Image Upload Validation (5 MB & MIME Guard)', () {
    test('accepts valid JPEG, PNG, and WebP files under 5 MB', () {
      expect(
        validateRoomImageFile(fileName: 'room.jpg', byteLength: 1024 * 500)
            .isValid,
        isTrue,
      );
      expect(
        validateRoomImageFile(fileName: 'photo.PNG', byteLength: 2 * 1024 * 1024)
            .isValid,
        isTrue,
      );
      expect(
        validateRoomImageFile(
          fileName: 'suite.webp',
          byteLength: kMaxRoomImageBytes,
        ).isValid,
        isTrue,
      );
    });

    test('rejects files exceeding 5 MB or unsupported formats', () {
      final oversized = validateRoomImageFile(
        fileName: 'huge.jpg',
        byteLength: kMaxRoomImageBytes + 1,
      );
      expect(oversized.isValid, isFalse);
      expect(oversized.errorMessage, contains('5.0 MB'));

      final badExt = validateRoomImageFile(
        fileName: 'doc.pdf',
        byteLength: 2048,
      );
      expect(badExt.isValid, isFalse);
      expect(badExt.errorMessage, contains('JPEG, PNG, or WebP'));
    });
  });

  group('RoomsRepositoryImpl & ResultEntity Parsing', () {
    late _MockRoomsRemoteDataSource mockRemote;
    late RoomsRepositoryImpl repository;

    setUp(() {
      mockRemote = _MockRoomsRemoteDataSource();
      repository = RoomsRepositoryImpl(remoteDataSource: mockRemote);
    });

    test('extractMapList unwraps ASP.NET Core List<ResultEntity>', () {
      final raw = [
        {
          'rowNo': 1,
          'result': jsonEncode([
            {'roomId': 10, 'roomNumber': '101', 'floorId': 1},
            {'roomId': 11, 'roomNumber': '102', 'floorId': 2},
          ]),
        },
      ];
      final list = RoomsRemoteDataSource.extractMapList(raw);
      expect(list.length, 2);
      expect(list.first['roomNumber'], '101');
    });

    test('loadRoomsBoard merges rooms, flat beds, and master lookups cleanly',
        () async {
      when(() => mockRemote.getRooms(propertyId: 7)).thenAnswer(
        (_) async => const [
          RoomItemDto(
            roomId: 101,
            propertyId: 7,
            roomNumber: '101',
            floorId: 1,
            roomTypeId: 2,
          ),
        ],
      );
      when(() => mockRemote.getBeds(propertyId: 7)).thenAnswer(
        (_) async => const [
          BedItemDto(
            bedId: 1,
            roomId: 101,
            propertyId: 7,
            bedNumber: '101-A',
            bedTypeId: 3,
            status: BedStatus.vacant,
          ),
          BedItemDto(
            bedId: 2,
            roomId: 101,
            propertyId: 7,
            bedNumber: '101-B',
            bedTypeId: 3,
            status: BedStatus.occupied,
            occupantName: 'Aarav Sharma',
          ),
        ],
      );
      when(() => mockRemote.listFloors(propertyId: 7)).thenAnswer(
        (_) async => const [
          FloorDto(floorId: 1, floorName: '1st Floor', floorNumber: 1),
        ],
      );
      when(() => mockRemote.listRoomTypes(propertyId: 7)).thenAnswer(
        (_) async => const [
          RoomTypeDto(
            roomTypeId: 2,
            roomTypeName: '2-Sharing AC',
            capacity: 2,
            defaultRent: 9500,
            isAc: true,
          ),
        ],
      );
      when(() => mockRemote.listBedTypes(propertyId: 7)).thenAnswer(
        (_) async => const [
          BedTypeDto(bedTypeId: 3, bedTypeName: 'Single Cot'),
        ],
      );
      when(() => mockRemote.listRoomPrices(propertyId: 7)).thenAnswer(
        (_) async => const [
          RoomPriceDto(priceId: 1, roomTypeId: 2, monthlyRent: 9800),
        ],
      );

      final bundle = await repository.loadRoomsBoard(propertyId: 7);
      expect(bundle.rooms.length, 1);
      final room = bundle.rooms.first;
      expect(room.floorName, '1st Floor');
      expect(room.roomTypeName, '2-Sharing AC');
      expect(room.isAc, isTrue);
      expect(room.monthlyRent, 9800);
      expect(room.beds.length, 2);
      expect(room.beds.first.bedTypeName, 'Single Cot');
      expect(room.beds.first.monthlyRent, 9800);
    });
  });

  group('RoomsNotifier Filtering & Property Switch Reload', () {
    late _MockRoomsRepository mockRepo;
    late RoomsNotifier notifier;

    const sampleLookups = RoomMasterLookupsDto(
      floors: [
        FloorDto(floorId: 1, floorName: 'Floor 1', floorNumber: 1),
        FloorDto(floorId: 2, floorName: 'Floor 2', floorNumber: 2),
      ],
    );

    const prop1Rooms = [
      RoomItemDto(
        roomId: 10,
        propertyId: 1,
        roomNumber: '101',
        floorId: 1,
        floorName: 'Floor 1',
        beds: [
          BedItemDto(
            bedId: 100,
            roomId: 10,
            bedNumber: '101-A',
            status: BedStatus.vacant,
            monthlyRent: 8000,
          ),
          BedItemDto(
            bedId: 101,
            roomId: 10,
            bedNumber: '101-B',
            status: BedStatus.occupied,
            occupantName: 'Riya Verma',
            monthlyRent: 8000,
          ),
        ],
      ),
      RoomItemDto(
        roomId: 20,
        propertyId: 1,
        roomNumber: '201',
        floorId: 2,
        floorName: 'Floor 2',
        beds: [
          BedItemDto(
            bedId: 200,
            roomId: 20,
            bedNumber: '201-A',
            status: BedStatus.notice,
            occupantName: 'Kabir Nair',
            vacateDate: '30 Jun',
          ),
          BedItemDto(
            bedId: 201,
            roomId: 20,
            bedNumber: '201-B',
            status: BedStatus.maintenance,
          ),
        ],
      ),
    ];

    const prop2Rooms = [
      RoomItemDto(
        roomId: 30,
        propertyId: 2,
        roomNumber: '301',
        floorId: 3,
        floorName: 'Floor 3',
        beds: [
          BedItemDto(
            bedId: 300,
            roomId: 30,
            bedNumber: '301-A',
            status: BedStatus.vacant,
          ),
        ],
      ),
    ];

    setUp(() {
      mockRepo = _MockRoomsRepository();
      notifier = RoomsNotifier(repository: mockRepo);
    });

    test('computes occupancy counts and filters by floor, status, and search',
        () async {
      when(() => mockRepo.loadRoomsBoard(propertyId: 1)).thenAnswer(
        (_) async => const RoomsBoardBundle(
          rooms: prop1Rooms,
          lookups: sampleLookups,
        ),
      );

      await notifier.loadBoard(propertyId: 1);

      expect(notifier.state.totalBedsCount, 4);
      expect(notifier.state.vacantBedsCount, 1);
      expect(notifier.state.occupiedBedsCount, 1);
      expect(notifier.state.noticeBedsCount, 1);
      expect(notifier.state.maintenanceBedsCount, 1);

      // Floor filter
      notifier.selectFloor(sampleLookups.floors.last);
      expect(notifier.state.filteredRooms.length, 1);
      expect(notifier.state.filteredRooms.first.roomNumber, '201');

      // Status filter on Floor 2
      notifier.selectStatus(BedStatus.notice);
      expect(notifier.state.filteredRooms.length, 1);
      expect(notifier.state.filteredRooms.first.beds.length, 1);
      expect(
        notifier.state.filteredRooms.first.beds.first.bedNumber,
        '201-A',
      );

      // Clear floor & status, search by occupant name
      notifier.selectFloor(null);
      notifier.selectStatus(null);
      notifier.setSearchQuery('riya');
      expect(notifier.state.filteredRooms.length, 1);
      expect(notifier.state.filteredRooms.first.roomNumber, '101');
    });

    test('reloads and resets filters cleanly on property switch', () async {
      when(() => mockRepo.loadRoomsBoard(propertyId: 1)).thenAnswer(
        (_) async => const RoomsBoardBundle(
          rooms: prop1Rooms,
          lookups: sampleLookups,
        ),
      );
      when(() => mockRepo.loadRoomsBoard(propertyId: 2)).thenAnswer(
        (_) async => const RoomsBoardBundle(
          rooms: prop2Rooms,
          lookups: RoomMasterLookupsDto(),
        ),
      );

      await notifier.loadBoard(propertyId: 1);
      notifier.selectFloor(sampleLookups.floors.first);
      notifier.selectStatus(BedStatus.occupied);

      await notifier.loadBoard(propertyId: 2);
      expect(notifier.state.propertyId, 2);
      expect(notifier.state.selectedFloorId, isNull);
      expect(notifier.state.selectedStatus, isNull);
      expect(notifier.state.rooms.length, 1);
      expect(notifier.state.rooms.first.roomNumber, '301');
    });
  });

  group('PropertiesNotifier & PUT /api/Property/UpdateProperty', () {
    test('PropertiesRemoteDataSource sends direct JSON to PUT UpdateProperty',
        () async {
      final mockDio = _MockDio();
      when(
        () => mockDio.put(
          '/api/Property/UpdateProperty',
          data: any(named: 'data'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/api/Property/UpdateProperty'),
          statusCode: 200,
          data: {'success': true, 'propertyId': 12},
        ),
      );

      final ds = PropertiesRemoteDataSource(dio: mockDio);
      await ds.updateProperty(
        const UpdatePropertyPayload(
          propertyId: 12,
          propertyName: 'DormIn Indiranagar',
          propertyTypeId: 1,
          address: '100 Feet Road',
          houseRules: 'Quiet after 10 PM',
          defaultNoticePeriodDays: 30,
          gstin: '29abcde1234f1z5',
        ),
      );

      final captured =
          verify(
            () => mockDio.put(
              '/api/Property/UpdateProperty',
              data: captureAny(named: 'data'),
            ),
          ).captured.single as Map<String, dynamic>;
      expect(captured['propertyId'], 12);
      expect(captured['propertyName'], 'DormIn Indiranagar');
      expect(captured['defaultNoticePeriodDays'], 30);
      expect(captured['gstin'], '29ABCDE1234F1Z5');
    });

    test('PropertiesNotifier reloads properties and refreshes permissions',
        () async {
      final mockRepo = _MockPropertiesRepository();
      var permissionsRefreshed = 0;

      when(() => mockRepo.getProperties()).thenAnswer(
        (_) async => const [
          PropertyItemDto(
            propertyId: 12,
            propertyName: 'DormIn Indiranagar',
            propertyTypeId: 1,
          ),
        ],
      );
      when(() => mockRepo.getPropertyTypes()).thenAnswer(
        (_) async => const [
          PropertyTypeDto(propertyTypeId: 1, propertyTypeName: 'Co-Living'),
        ],
      );
      when(() => mockRepo.updateProperty(any())).thenAnswer((_) async {});

      final notifier = PropertiesNotifier(
        repository: mockRepo,
        onPermissionsRefresh: () async {
          permissionsRefreshed++;
        },
      );

      await notifier.loadAll();
      expect(notifier.state.properties.length, 1);
      expect(
        notifier.state.properties.first.propertyTypeName,
        'Co-Living',
      );

      final err = await notifier.updateProperty(
        const UpdatePropertyPayload(
          propertyId: 12,
          propertyName: 'DormIn Indiranagar Updated',
        ),
      );

      expect(err, isNull);
      expect(permissionsRefreshed, 1);
      verify(() => mockRepo.updateProperty(any())).called(1);
    });
  });
}
