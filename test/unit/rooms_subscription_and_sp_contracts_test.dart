import 'dart:convert';

import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_app/core/network/sp_result_parser.dart';
import 'package:admin_app/core/security/subscription/property_subscription_model.dart';
import 'package:admin_app/core/security/subscription/property_subscription_provider.dart';
import 'package:admin_app/core/security/subscription/subscription_quota_card.dart';
import 'package:admin_app/features/account/domain/entities/account_info.dart';
import 'package:admin_app/features/bookings/infrastructure/dtos/booking_dtos.dart';
import 'package:admin_app/features/finance/infrastructure/dtos/finance_dtos.dart';
import 'package:admin_app/features/rooms/application/rooms_notifier.dart';
import 'package:admin_app/features/rooms/domain/repositories/i_rooms_repository.dart';
import 'package:admin_app/features/rooms/infrastructure/datasources/rooms_remote_data_source.dart';
import 'package:admin_app/features/rooms/infrastructure/dtos/room_bed_dtos.dart';
import 'package:admin_app/features/rooms/infrastructure/repositories/rooms_repository_impl.dart';

class _StubAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;

  _StubAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(Object payload, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(payload),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

class _CountingRoomsRepository implements IRoomsRepository {
  int loadBoardCalls = 0;

  @override
  Future<RoomsBoardBundle> loadRoomsBoard({
    required int propertyId,
    RoomMasterLookupsDto? cachedLookups,
  }) async {
    loadBoardCalls++;
    await Future<void>.delayed(const Duration(milliseconds: 25));
    return RoomsBoardBundle(
      rooms: const [
        RoomItemDto(
          roomId: 10,
          propertyId: 7,
          roomNumber: '101',
          floorId: 105,
          floorName: 'Ground Floor',
          roomTypeId: 1,
          roomTypeName: '2-Sharing',
          capacity: 2,
          monthlyRent: 8000,
        ),
      ],
      lookups:
          cachedLookups ??
          const RoomMasterLookupsDto(
            floors: [
              FloorDto(
                floorId: 105,
                floorName: 'Ground Floor',
                floorNumber: 0,
                propertyId: 7,
              ),
            ],
            roomTypes: [RoomTypeDto(roomTypeId: 1, roomTypeName: '2-Sharing')],
          ),
    );
  }

  @override
  Future<RoomMasterLookupsDto> getMasterLookups({
    required int propertyId,
  }) async => const RoomMasterLookupsDto();

  @override
  Future<void> setFloors({
    required int propertyId,
    required int userId,
    required List<String> floorNames,
  }) async {}

  @override
  Future<int?> insertRoomType({
    required int propertyId,
    required String roomTypeName,
    required int createdBy,
  }) async => 99;

  @override
  Future<List<RoomItemDto>> getAvailableRooms({
    required int propertyId,
  }) async => const [];

  @override
  Future<RoomItemDto?> getRoomDetails({
    required int propertyId,
    required int roomId,
  }) async => null;

  @override
  Future<List<BedItemDto>> getBedsForRoom({
    required int propertyId,
    required int roomId,
  }) async => const [];

  @override
  Future<void> insertRoom(UpsertRoomPayload payload) async {}

  @override
  Future<void> updateRoom(UpsertRoomPayload payload) async {}

  @override
  Future<void> deleteRoom({
    required int propertyId,
    required int roomId,
  }) async {}

  @override
  Future<void> insertBed(UpsertBedPayload payload) async {}

  @override
  Future<void> updateBed(UpsertBedPayload payload) async {}

  @override
  Future<void> deleteBed({
    required int propertyId,
    required int bedId,
  }) async {}

  @override
  Future<List<RoomImageDto>> listRoomImages({
    required int propertyId,
    required int roomId,
  }) async => const [];

  @override
  Future<void> uploadRoomImage({
    required int roomId,
    required Uint8List fileBytes,
    required String fileName,
    int? byteLength,
  }) async {}

  @override
  Future<void> deleteRoomImage({
    required int roomId,
    required String fileName,
  }) async {}

  @override
  Future<List<RoomCleaningLogDto>> getRoomCleaningHistory({
    required int propertyId,
    required int roomId,
  }) async => const [];
}

void main() {
  group('SpResultParser', () {
    test('throws clean FormatException on HTTP 200 SP ERROR| payloads', () {
      expect(
        () => SpResultParser.assertMutationSuccess([
          {
            'rowNo': 0,
            'result': 'ERROR|Missing required fields (propertyId / occupancy)',
          },
        ]),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'Missing required fields (propertyId / occupancy)',
          ),
        ),
      );
    });

    test('accepts success ResultEntity rows including legacy NewId rowNo=0', () {
      expect(
        () => SpResultParser.assertMutationSuccess([
          {'rowNo': 1, 'result': 'Room Created Successfully|RoomId=42'},
        ]),
        returnsNormally,
      );
      expect(
        () => SpResultParser.assertMutationSuccess([
          {'rowNo': 0, 'result': 'Bed Type Added Successfully'},
        ]),
        returnsNormally,
      );
      expect(
        SpResultParser.extractTaggedId(
          [
            {'rowNo': 1, 'result': 'Room Created Successfully|RoomId=42'},
          ],
          'RoomId',
        ),
        42,
      );
    });
  });

  group('SQL SP Payload Contracts', () {
    test('UpsertRoomPayload sends exact App_InsertRoom / App_UpdateRoom keys', () {
      final payload = UpsertRoomPayload(
        propertyId: 17,
        roomNumber: '101-A',
        floorId: 55,
        roomTypeId: 23,
        isAc: true,
        isAttachedBathroom: true,
        monthlyRent: 8000,
        securityDeposit: 2000,
        capacity: 4,
        createdBy: 35,
        monthlyFeeTypeId: 18,
      );

      final map = payload.toApiMap();
      expect(map['propertyId'], 17);
      expect(map['roomNumber'], '101-A');
      expect(map['floor'], '55');
      expect(map['roomType'], 23);
      expect(map['occupancy'], 4);
      expect(map['isAc'], true);
      expect(map['isAttachedBathroom'], true);
      expect(map['isAvailable'], true);
      expect(map['fees'], 8000);
      expect(map['securityDeposit'], 2000);
      expect(map['createdBy'], 35);
      expect(map['RoomPrice'], isA<List>());
      expect((map['RoomPrice'] as List).first['feeTypeId'], 18);
    });

    test('RoomsRemoteDataSource.insertRoom throws on SP ERROR| instead of silent pass', () async {
      final dio = Dio();
      dio.httpClientAdapter = _StubAdapter((_) async {
        return _jsonResponse([
          {
            'rowNo': 0,
            'result': 'ERROR|Room number "101" already exists for this property.',
          },
        ]);
      });
      final ds = RoomsRemoteDataSource(dio: dio);

      await expectLater(
        () => ds.insertRoom(
          const UpsertRoomPayload(
            propertyId: 17,
            roomNumber: '101',
            floorId: 55,
            roomTypeId: 23,
            monthlyRent: 6000,
            capacity: 2,
          ),
        ),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('already exists'),
          ),
        ),
      );
    });

    test('RoomsNotifier deduplicates concurrent loadBoard calls for same property', () async {
      final repo = _CountingRoomsRepository();
      final notifier = RoomsNotifier(repository: repo);

      await Future.wait([
        notifier.loadBoard(propertyId: 7),
        notifier.loadBoard(propertyId: 7),
        notifier.loadBoard(propertyId: 7),
      ]);

      expect(repo.loadBoardCalls, 1);
      expect(notifier.state.rooms.length, 1);
    });

    test('CreateCheckInBookingPayload includes items[] and occupant{} for App_InsertBooking', () {
      final payload = CreateCheckInBookingPayload(
        propertyId: 17,
        roomId: 66,
        bedId: 125,
        checkInDate: DateTime(2026, 8, 3),
        expectedCheckOutDate: DateTime(2026, 9, 2),
        monthlyRent: 6500,
        securityDeposit: 3000,
        advancePaid: 2000,
        tenantName: 'Arjun Nair',
        tenantPhone: '9876543210',
        tenantEmail: 'arjun@example.com',
      );
      final map = payload.toInsertBookingMap();
      expect(map['checkInDate'], '2026-08-03');
      expect(map['checkOutDate'], '2026-09-02');
      expect(map['items'], isA<List>());
      expect((map['items'] as List).first['roomId'], 66);
      expect((map['items'] as List).first['bedId'], 125);
      expect(map['occupant']['fullName'], 'Arjun Nair');
      expect(map['occupant']['mobile'], '9876543210');
    });

    test('Finance payloads emit camelCase SQL OPENJSON keys for App_AddPayment', () {
      final rent = RecordRentPaymentPayload(
        propertyId: 7,
        bookingId: 12,
        tenantName: 'Aarav',
        amount: 7500,
        paymentMode: 'UPI',
        paymentDate: DateTime(2026, 12, 13),
      ).toSpParameterMap();
      expect(rent['propertyId'], 7);
      expect(rent['bookingId'], 12);
      expect(rent['paymentType'], 'Revenue');
      expect(rent['category'], 'RoomRent');
      expect(rent['amount'], 7500);

      final expense = LogExpensePayload(
        propertyId: 7,
        category: 'EB/Electricity',
        amount: 1850,
        paymentMode: 'UPI',
        description: 'TNEB Bill',
        expenseDate: DateTime(2026, 12, 13),
      ).toSpParameterMap();
      expect(expense['propertyId'], 7);
      expect(expense['paymentType'], 'Expense');
      expect(expense['description'], 'TNEB Bill');
      expect(expense['amount'], 1850);
    });
  });

  group('PropertySubscriptionRepository & Quota UI', () {
    test('resolves active plan quotas and computes next upgrade tier limits', () async {
      final dio = Dio();
      dio.httpClientAdapter = _StubAdapter((options) async {
        final path = options.path;
        if (path.contains('GetPropertySubscriptionDetails')) {
          return _jsonResponse([
            {
              'rowNo': 1,
              'result': jsonEncode({
                'PropertyId': 19,
                'PropertyName': 'Skyline Hostel',
                'SubscriptionId': 9,
                'PlanId': 2,
                'PlanName': 'Basic',
                'MonthlyCost': 2000,
                'YearlyCost': 20000,
                'SubscriptionStatus': 'Active',
                'ExpiryStatus': 'Active',
                'DaysRemaining': 180,
                'PlanFeatures': [
                  {
                    'FeatureCode': 'MAX_ROOMS',
                    'FeatureName': 'Maximum Rooms',
                    'FeatureValue': '10',
                    'IsEnabled': true,
                  },
                  {
                    'FeatureCode': 'MAX_STAFFS',
                    'FeatureName': 'Maximum Staffs',
                    'FeatureValue': '4',
                    'IsEnabled': true,
                  },
                ],
                'CurrentUsage': [
                  {'FeatureCode': 'MAX_ROOMS', 'CurrentUsage': 7},
                ],
              }),
            },
          ]);
        }
        if (path.contains('ListSubscriptionPlans')) {
          return _jsonResponse([
            {
              'rowNo': 1,
              'result': jsonEncode([
                {
                  'PlanId': 2,
                  'PlanName': 'Basic',
                  'MonthlyCost': 2000,
                  'YearlyCost': 20000,
                  'IsActive': true,
                  'MaxBeds': 30,
                },
                {
                  'PlanId': 3,
                  'PlanName': 'Mid',
                  'MonthlyCost': 5000,
                  'YearlyCost': 50000,
                  'IsActive': true,
                  'MaxBeds': 300,
                },
              ]),
            },
          ]);
        }
        if (path.contains('GetSubscriptionPlanFeatures')) {
          final param = jsonDecode(options.data['Parameter'] as String);
          final planId = param['planId'];
          return _jsonResponse([
            {
              'rowNo': 1,
              'result': jsonEncode(
                planId == 3
                    ? [
                        {
                          'FeatureCode': 'MAX_ROOMS',
                          'FeatureName': 'Maximum Rooms',
                          'FeatureValue': '100',
                          'IsEnabled': true,
                        },
                        {
                          'FeatureCode': 'MAX_STAFFS',
                          'FeatureName': 'Maximum Staffs',
                          'FeatureValue': '25',
                          'IsEnabled': true,
                        },
                      ]
                    : [
                        {
                          'FeatureCode': 'MAX_ROOMS',
                          'FeatureName': 'Maximum Rooms',
                          'FeatureValue': '10',
                          'IsEnabled': true,
                        },
                        {
                          'FeatureCode': 'MAX_STAFFS',
                          'FeatureName': 'Maximum Staffs',
                          'FeatureValue': '4',
                          'IsEnabled': true,
                        },
                      ],
              ),
            },
          ]);
        }
        return _jsonResponse([]);
      });

      final repo = PropertySubscriptionRepository(dio);
      final snapshot = await repo.fetchPropertySubscription(propertyId: 19);

      expect(snapshot.hasActiveSubscription, isTrue);
      expect(snapshot.planName, 'Basic');
      expect(snapshot.maxRooms, 10);
      expect(snapshot.maxBeds, 30);
      expect(snapshot.maxStaff, 4);
      expect(snapshot.remainingRooms(7), 3);
      expect(snapshot.isAtRoomLimit(10), isTrue);
      expect(snapshot.nextUpgradePlan, isNotNull);
      expect(snapshot.nextUpgradePlan!.planName, 'Mid');
      expect(snapshot.nextUpgradePlan!.maxRooms, 100);
      expect(snapshot.nextUpgradePlan!.maxBeds, 300);
      expect(
        snapshot.nextUpgradeHeadline(),
        contains('Mid (up to 100 rooms · up to 300 beds)'),
      );
    });

    testWidgets('SubscriptionQuotaBanner displays plan, usage, and next plan hint', (
      tester,
    ) async {
      const snapshot = PropertySubscriptionSnapshot(
        propertyId: 19,
        propertyName: 'Skyline Hostel',
        planId: 2,
        planName: 'Basic',
        planTier: 'BASIC',
        subscriptionStatus: 'Active',
        expiryStatus: 'Active',
        hasActiveSubscription: true,
        maxRooms: 10,
        maxBeds: 30,
        allPlans: [
          SubscriptionPlanOption(
            planId: 2,
            planName: 'Basic',
            monthlyCost: 2000,
            maxRooms: 10,
            maxBeds: 30,
          ),
          SubscriptionPlanOption(
            planId: 3,
            planName: 'Mid',
            monthlyCost: 5000,
            maxRooms: 100,
            maxBeds: 300,
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SubscriptionQuotaBanner(
              snapshot: snapshot,
              liveRoomCount: 7,
              liveBedCount: 22,
              onComparePlans: () {},
            ),
          ),
        ),
      );

      expect(find.text('Basic Plan'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      expect(find.textContaining('7 / 10 rooms (3 left)'), findsOneWidget);
      expect(find.textContaining('22 / 30 beds'), findsOneWidget);
      expect(find.textContaining('Next plan: Mid'), findsOneWidget);
    });
  });

  group('Empty-Rooms SP Sentinel & Floor Lookup Regression', () {
    test(
      'SpResultParser treats read-SP empty sentinels as empty list while still throwing on real errors and fail-closed sentinels',
      () {
        for (final sentinel in const [
          'ERROR|No rooms found',
          'ERROR|No floors found',
          'ERROR|No beds found',
          'ERROR|No matching payments found',
          'ERROR|No check-ins/check-outs found for the date',
          'ERROR|No rooms pending for cleaning',
        ]) {
          expect(
            SpResultParser.extractMapList([
              {'rowNo': 0, 'result': sentinel},
            ]),
            isEmpty,
            reason: 'Expected read sentinel "$sentinel" to return []',
          );
          expect(
            () => SpResultParser.assertMutationSuccess([
              {'rowNo': 0, 'result': sentinel},
            ]),
            throwsA(isA<FormatException>()),
            reason: 'Mutations must still reject "$sentinel"',
          );
        }

        for (final realError in const [
          'ERROR|Stored procedure timeout',
          'ERROR|Unable to fetch rooms',
          'ERROR|Missing required fields (propertyId / occupancy)',
          'ERROR|No active subscription found',
          'ERROR|No permissions found',
          'ERROR|Room not found or already deleted',
        ]) {
          expect(
            () => SpResultParser.extractMapList([
              {'rowNo': 0, 'result': realError},
            ]),
            throwsA(isA<FormatException>()),
            reason: 'Expected real/fail-closed error "$realError" to throw',
          );
        }
      },
    );

    test(
      'loadRoomsBoard preserves configured floors & room types when GetRooms returns ERROR|No rooms found',
      () async {
        final dio = Dio();
        dio.httpClientAdapter = _StubAdapter((options) async {
          if (options.path.endsWith('/api/Room/GetRooms')) {
            return _jsonResponse([
              {'rowNo': 0, 'result': 'ERROR|No rooms found'},
            ]);
          }
          if (options.path.endsWith('/api/Bed/GetBeds')) {
            return _jsonResponse([
              {'rowNo': 0, 'result': 'ERROR|No beds found'},
            ]);
          }
          if (options.path.endsWith('/api/AdminConfig/ListFloors')) {
            return _jsonResponse([
              {
                'rowNo': 1,
                'result': jsonEncode([
                  {
                    'FloorId': 11,
                    'PropertyId': 7,
                    'FloorName': 'Ground Floor',
                    'IsActive': true,
                  },
                  {
                    'FloorId': 12,
                    'PropertyId': 7,
                    'FloorName': '1st Floor',
                    'IsActive': true,
                  },
                ]),
              },
            ]);
          }
          if (options.path.endsWith('/api/AdminConfig/ListRoomType')) {
            return _jsonResponse([
              {
                'rowNo': 1,
                'result': jsonEncode([
                  {'RoomTypeId': 5, 'RoomType': '2-Sharing AC'},
                ]),
              },
            ]);
          }
          return _jsonResponse([
            {'rowNo': 0, 'result': 'ERROR|No room prices found'},
          ]);
        });

        final remote = RoomsRemoteDataSource(dio: dio);
        final repo = RoomsRepositoryImpl(remoteDataSource: remote);
        final notifier = RoomsNotifier(repository: repo);

        await notifier.loadBoard(propertyId: 7);

        expect(notifier.state.errorMessage, isNull);
        expect(notifier.state.hasLoaded, isTrue);
        expect(notifier.state.rooms, isEmpty);
        expect(notifier.state.lookups.floors.length, 2);
        expect(
          notifier.state.lookups.floors.map((f) => f.floorName).toList(),
          ['Ground Floor', '1st Floor'],
        );
        expect(notifier.state.lookups.roomTypes.length, 1);

        final ensured = await notifier.ensureLookupsLoaded(propertyId: 7);
        expect(ensured.floors.length, 2);
        expect(ensured.floors.first.floorId, 11);
      },
    );

    test(
      'AccountInfo.fromJson safely coerces integer createdBy/updatedBy/mobile without TypeError',
      () {
        final info = AccountInfo.fromJson({
          'userId': 67,
          'username': 'owner1',
          'role': 'Admin',
          'fullName': 'Sreedev',
          'email': 'sreedev767@gmail.com',
          'mobile': 9876543210,
          'propertyId': 19,
          'isAdmin': 1,
          'isStaff': 0,
          'isSuperAdmin': 0,
          'isActive': 1,
          'createdBy': 1,
          'updatedBy': 67,
          'propertyName': 'Skyline Hostel',
          'address': 'MG Road',
          'city': 'Kochi',
        });

        expect(info.userId, 67);
        expect(info.createdBy, '1');
        expect(info.updatedBy, '67');
        expect(info.mobile, '9876543210');
        expect(info.isAdmin, isTrue);
        expect(info.propertyName, 'Skyline Hostel');
      },
    );

    test(
      'validateFeatureLimit allows unconfigured plan caps (Feature not available in plan) while blocking exceeded limits and expired subscriptions',
      () async {
        String serverResult = 'ERROR|Feature not available in plan';
        final dio = Dio();
        dio.httpClientAdapter = _StubAdapter((_) async {
          return _jsonResponse([
            {'rowNo': 0, 'result': serverResult},
          ]);
        });

        final repo = PropertySubscriptionRepository(dio);

        final unconfigured = await repo.validateFeatureLimit(
          propertyId: 19,
          featureCode: 'MAX_BEDS',
        );
        expect(unconfigured.allowed, isTrue);

        serverResult = 'ERROR|Limit exceeded for MAX_ROOMS';
        final exceeded = await repo.validateFeatureLimit(
          propertyId: 19,
          featureCode: 'MAX_ROOMS',
        );
        expect(exceeded.allowed, isFalse);
        expect(exceeded.message, 'Limit exceeded for MAX_ROOMS');

        serverResult = 'ERROR|Subscription not active or expired';
        final expired = await repo.validateFeatureLimit(
          propertyId: 19,
          featureCode: 'MAX_ROOMS',
        );
        expect(expired.allowed, isFalse);
        expect(expired.message, 'Subscription not active or expired');
      },
    );
  });
}
