import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:admin_app/core/application/app_initialization_service.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/network/request_queue/prioritized_offline_request_queue.dart';
import 'package:admin_app/core/network/sp_result_parser.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/core/security/subscription/property_subscription_model.dart';
import 'package:admin_app/core/security/subscription/property_subscription_provider.dart';
import 'package:admin_app/core/storage/encrypted_workspace_cache.dart';
import 'package:admin_app/core/storage/secure_credential_storage.dart';
import 'package:admin_app/core/sync/synchronization_pipeline.dart';
import 'package:admin_app/features/account/infrastructure/datasources/account_remote_data_source.dart';
import 'package:admin_app/features/authentication/application/auth_notifier.dart';
import 'package:admin_app/features/authentication/application/auth_state.dart';
import 'package:admin_app/features/authentication/domain/entities/auth_token.dart';
import 'package:admin_app/features/authentication/domain/entities/biometric_status.dart';
import 'package:admin_app/features/authentication/domain/entities/user_model.dart';
import 'package:admin_app/features/authentication/domain/repositories/i_auth_repository.dart';
import 'package:admin_app/features/bookings/domain/exceptions/booking_exceptions.dart';
import 'package:admin_app/features/bookings/infrastructure/datasources/bookings_remote_data_source.dart';
import 'package:admin_app/features/bookings/infrastructure/dtos/booking_dtos.dart';
import 'package:admin_app/features/bookings/infrastructure/repositories/bookings_repository_impl.dart';
import 'package:admin_app/features/dashboard/infrastructure/datasources/dashboard_remote_data_source.dart';
import 'package:admin_app/features/finance/infrastructure/datasources/finance_remote_data_source.dart';
import 'package:admin_app/features/finance/infrastructure/dtos/finance_dtos.dart';
import 'package:admin_app/features/operations/application/operations_notifier.dart';
import 'package:admin_app/features/operations/domain/operations_models.dart';
import 'package:admin_app/features/operations/infrastructure/operations_repository.dart';
import 'package:admin_app/features/operations/presentation/pages/operations_hub_page.dart';
import 'package:admin_app/features/report/infrastructure/datasources/report_remote_data_source.dart';
import 'package:admin_app/features/residents/application/residents_notifier.dart';
import 'package:admin_app/features/residents/application/residents_state.dart';
import 'package:admin_app/features/residents/domain/exceptions/residents_exceptions.dart';
import 'package:admin_app/features/residents/infrastructure/datasources/residents_remote_data_source.dart';
import 'package:admin_app/features/residents/infrastructure/dtos/resident_dtos.dart';
import 'package:admin_app/features/rooms/application/rooms_notifier.dart';
import 'package:admin_app/features/rooms/domain/repositories/i_rooms_repository.dart';
import 'package:admin_app/features/rooms/infrastructure/dtos/room_bed_dtos.dart';
import 'package:admin_app/features/rooms/presentation/widgets/bed_action_sheets.dart';
import 'package:admin_app/features/staff/infrastructure/datasources/staff_remote_data_source.dart';

class _MockDio extends Mock implements Dio {}

class _MockAuthRepository extends Mock implements IAuthRepository {}

class _MockSecureCredentialStorage extends Mock
    implements ISecureCredentialStorage {}

class _MockEncryptedWorkspaceCache extends Mock
    implements IEncryptedWorkspaceCache {}

class _MockConnectivityService extends Mock implements IConnectivityService {}

class _MockAppInitializationService extends Mock
    implements AppInitializationService {}

class _MockBookingsRemoteDataSource extends Mock
    implements IBookingsRemoteDataSource {}

class _MockRoomsRepository extends Mock implements IRoomsRepository {}

class _MockSubscriptionRepository extends Mock
    implements IPropertySubscriptionRepository {}

class _InMemorySecureStorage extends Fake implements FlutterSecureStorage {
  final Map<String, String> _store = {};

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _store[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      _store.remove(key);
    } else {
      _store[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _store.remove(key);
  }
}

class _FixedActivePropertyIdNotifier extends ActivePropertyIdNotifier {
  _FixedActivePropertyIdNotifier(int id) : super() {
    state = id;
  }
}

class _CapturingOperationsNotifier extends StateNotifier<OperationsState>
    implements OperationsNotifier {
  int? lastCheckedOffOccupantId;
  String? lastCheckedOffSlot;

  _CapturingOperationsNotifier(super.state);

  @override
  Future<void> quickCheckOffMeal({
    required int propertyId,
    required int occupantId,
    required String mealSlot,
  }) async {
    lastCheckedOffOccupantId = occupantId;
    lastCheckedOffSlot = mealSlot;
  }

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

Response<dynamic> _okResponse(String path, dynamic data) => Response<dynamic>(
  requestOptions: RequestOptions(path: path),
  statusCode: 200,
  data: data,
);

void main() {
  setUpAll(() {
    registerFallbackValue(
      CreateCheckInBookingPayload(
        propertyId: 1,
        roomId: 1,
        bedId: 1,
        checkInDate: DateTime(2026, 4, 1),
        monthlyRent: 8000,
        securityDeposit: 5000,
        advancePaid: 0,
        tenantName: 'Test',
        tenantPhone: '9876543210',
      ),
    );
    registerFallbackValue(
      const UpsertBedPayload(
        propertyId: 1,
        roomId: 1,
        bedNumber: 'B1',
        monthlyRent: 8000,
      ),
    );
  });

  group('BUG-04: Real Offline Queue Replay & Queue Consistency', () {
    test(
      'PrioritizedOfflineRequestQueue does NOT re-add succeeded req1 when req2 fails',
      () async {
        final queue = PrioritizedOfflineRequestQueue(_InMemorySecureStorage());
        await queue.enqueue(
          QueuedRequest(
            id: 'req-1',
            endpoint: '/api/payment/addexpense',
            method: 'POST',
            payload: {'amount': 500},
            priority: QueuePriority.high,
            idempotencyKey: 'idem-1',
            createdAt: DateTime(2026, 4, 1, 10, 0),
          ),
        );
        await queue.enqueue(
          QueuedRequest(
            id: 'req-2',
            endpoint: '/api/staff/insertstaffattendance',
            method: 'POST',
            payload: {'StaffId': 12},
            priority: QueuePriority.medium,
            idempotencyKey: 'idem-2',
            createdAt: DateTime(2026, 4, 1, 10, 1),
          ),
        );

        await queue.replayQueue((req) async => req.id == 'req-1');

        final remaining = await queue.getQueuedRequests();
        expect(remaining.map((r) => r.id).toList(), ['req-2']);
        expect(remaining.first.retryCount, 1);
      },
    );

    test(
      'AuthNotifier.runSynchronizationPipeline executes real offline requests preserving Idempotency-Key, method, and payload',
      () async {
        final mockRepo = _MockAuthRepository();
        final mockStorage = _MockSecureCredentialStorage();
        final mockCache = _MockEncryptedWorkspaceCache();
        final mockConn = _MockConnectivityService();
        final mockInit = _MockAppInitializationService();
        final queue = PrioritizedOfflineRequestQueue(_InMemorySecureStorage());

        when(() => mockConn.hasInternetConnection()).thenAnswer((_) async => true);
        when(
          () => mockConn.onConnectivityChanged,
        ).thenAnswer((_) => const Stream<ConnectivityStatus>.empty());
        when(() => mockRepo.isBiometricEnabled()).thenAnswer((_) async => false);
        when(
          () => mockRepo.checkBiometricAvailability(),
        ).thenAnswer((_) async => right(BiometricAvailability.unsupported));
        when(
          () => mockRepo.getAvailableBiometricTypes(),
        ).thenAnswer((_) async => right(const []));
        when(() => mockRepo.refreshToken()).thenAnswer(
          (_) async => right(
            const AuthToken(
              accessToken: 'new-jwt',
              refreshToken: 'new-rt',
            ),
          ),
        );
        when(() => mockInit.initializeApp()).thenAnswer(
          (_) async => const AppInitializationResult(
            initialAuthState: AuthState(
              status: AuthStatus.authenticated,
              user: UserModel.empty(),
              accessToken: 'old-jwt',
            ),
            isOnline: true,
          ),
        );

        await queue.enqueue(
          QueuedRequest(
            id: 'exp-1',
            endpoint: '/api/payment/addexpense',
            method: 'POST',
            payload: {'amount': 1250, 'category': 'Water'},
            priority: QueuePriority.high,
            idempotencyKey: 'idem-water-123',
            createdAt: DateTime(2026, 4, 1),
          ),
        );

        final executed = <QueuedRequest>[];
        final notifier = AuthNotifier(
          mockRepo,
          mockStorage,
          mockCache,
          mockConn,
          queue,
          SynchronizationPipeline(),
          mockInit,
          offlineRequestExecutor: (req) async {
            executed.add(req);
            return true;
          },
        );
        await Future<void>.delayed(Duration.zero);

        await notifier.runSynchronizationPipeline();

        expect(executed, hasLength(1));
        expect(executed.first.endpoint, '/api/payment/addexpense');
        expect(executed.first.method, 'POST');
        expect(executed.first.idempotencyKey, 'idem-water-123');
        expect(executed.first.payload['amount'], 1250);
        expect(await queue.getQueuedRequests(), isEmpty);
        expect(notifier.state.queueCount, 0);
      },
    );
  });

  group('BUG-05 & BUG-09: Shared SpResultParser & Account Update', () {
    test(
      'SpResultParser concatenates chunked SQL FOR JSON (>2033 chars), decodes multi-row ResultEntity, handles Result/result, and surfaces ERROR|',
      () {
        // 1. Chunked SQL Server FOR JSON across 3 rows (>2033 chars)
        final bigPayload = jsonEncode(
          List.generate(
            55,
            (i) => {'id': i + 1, 'name': 'Resident Number ${i + 1} - Long Text'},
          ),
        );
        expect(bigPayload.length, greaterThan(2033));
        final chunk1 = bigPayload.substring(0, 900);
        final chunk2 = bigPayload.substring(900, 1800);
        final chunk3 = bigPayload.substring(1800);

        final chunkedRows = SpResultParser.extractMapList([
          {'rowNo': 1, 'Result': chunk1},
          {'rowNo': 2, 'Result': chunk2},
          {'rowNo': 3, 'Result': chunk3},
        ]);
        expect(chunkedRows, hasLength(55));
        expect(chunkedRows.last['id'], 55);

        // 2. Multi-row independent ResultEntity items
        final multiRows = SpResultParser.extractMapList([
          {'rowNo': 1, 'result': '{"id":10,"label":"Row 1"}'},
          {'rowNo': 2, 'Result': '{"id":20,"label":"Row 2"}'},
        ]);
        expect(multiRows, hasLength(2));
        expect(multiRows[1]['id'], 20);

        // 3. Explicit ERROR| row throws FormatException instead of returning []
        expect(
          () => SpResultParser.extractMapList([
            {'rowNo': 0, 'Result': 'ERROR|Stored procedure timeout'},
          ]),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              'Stored procedure timeout',
            ),
          ),
        );
      },
    );

    test(
      'AccountRemoteDataSource.updateUserProfile succeeds cleanly on plain-text SP success without FormatException',
      () async {
        final dio = _MockDio();
        when(
          () => dio.post(
            '/api/AdminConfig/UpdateUserProfile',
            data: any(named: 'data'),
          ),
        ).thenAnswer(
          (_) async => _okResponse('/api/AdminConfig/UpdateUserProfile', [
            {'rowNo': 1, 'Result': 'User Updated Successfully'},
          ]),
        );

        final ds = AccountRemoteDataSource(dio: dio);
        final updated = await ds.updateUserProfile(
          userId: 5,
          fullName: 'Sreedev Nair',
          email: 'owner@dormin.app',
          mobile: '9876543210',
          username: 'sreedev',
        );

        expect(updated.userId, 5);
        expect(updated.fullName, 'Sreedev Nair');
      },
    );

    test(
      'ReportRemoteDataSource, StaffRemoteDataSource, and DashboardRemoteDataSource surface ERROR| rows and decode multi-row payloads',
      () async {
        final dio = _MockDio();

        when(
          () => dio.post('/api/Report/GetPaymentLogs', data: any(named: 'data')),
        ).thenAnswer(
          (_) async => _okResponse('/api/Report/GetPaymentLogs', [
            {'rowNo': 0, 'result': 'ERROR|Invalid property scope'},
          ]),
        );
        final reportDs = ReportRemoteDataSource(dio: dio);
        await expectLater(
          reportDs.getPaymentLogs(propertyId: 7),
          throwsA(isA<FormatException>()),
        );

        when(
          () => dio.post('/api/Staff/GetStaff', data: any(named: 'data')),
        ).thenAnswer(
          (_) async => _okResponse('/api/Staff/GetStaff', [
            {'rowNo': 1, 'Result': '{"staffId":1,"fullName":"A","mobile":"9999999991"}'},
            {'rowNo': 2, 'Result': '{"staffId":2,"fullName":"B","mobile":"9999999992"}'},
          ]),
        );
        final staffDs = StaffRemoteDataSource(dio: dio);
        final staff = await staffDs.getStaff(propertyId: 7);
        expect(staff, hasLength(2));
        expect(staff[1].staffId, 2);

        when(
          () => dio.post(
            '/api/Dashboard/GetDashboardOverview',
            data: any(named: 'data'),
          ),
        ).thenAnswer(
          (_) async => _okResponse('/api/Dashboard/GetDashboardOverview', [
            {'rowNo': 0, 'result': 'ERROR|Dashboard view offline'},
          ]),
        );
        final dashDs = DashboardRemoteDataSource(dio: dio);
        await expectLater(
          dashDs.getDashboardOverview(propertyId: 7),
          throwsA(isA<FormatException>()),
        );
      },
    );
  });

  group('BUG-06 & BUG-07: DigiLocker Fail-Closed & Kitchen Resident Picker', () {
    test(
      'OperationsRepository.completeDigiLockerVerification never returns isVerified:true on error',
      () async {
        final dio = _MockDio();
        when(
          () => dio.post(
            '/api/v1/DigiLocker/Callback',
            data: any(named: 'data'),
          ),
        ).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: '/api/v1/DigiLocker/Callback'),
            message: '502 Bad Gateway',
          ),
        );

        final repo = OperationsRepository(dio: dio);
        await expectLater(
          repo.completeDigiLockerVerification(
            propertyId: 7,
            userId: 12,
            verifiedFullName: 'Meera Das',
          ),
          throwsA(isA<DioException>()),
        );
      },
    );

    testWidgets(
      'Kitchen meal check-off opens resident picker and sends real selected occupantId (not hardcoded 1)',
      (tester) async {
        final opsNotifier = _CapturingOperationsNotifier(
          const OperationsState(
            kitchenForecast: KitchenForecastSummary(
              activeResidentsCount: 2,
              residentsOnLeaveCount: 0,
              expectedHeadcount: 2,
            ),
          ),
        );
        final residentsState = const ResidentsState(
          activePropertyId: 7,
          hasLoaded: true,
          residents: [
            ResidentItemDto(
              occupantId: 42,
              propertyId: 7,
              fullName: 'Meera Das',
              roomNumber: '204',
              bedNumber: 'B',
            ),
          ],
        );

        final router = GoRouter(
          initialLocation: '/operations',
          routes: [
            GoRoute(
              path: '/operations',
              builder: (_, _) => const OperationsHubPage(initialTab: 'kitchen'),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              activePropertyIdProvider.overrideWith(
                (_) => _FixedActivePropertyIdNotifier(7),
              ),
              permissionsProvider.overrideWith(
                (_) async => const UserPermissionsSummary(
                  userId: 1,
                  role: 'Owner',
                  isOwner: true,
                ),
              ),
              operationsNotifierProvider.overrideWith((_) => opsNotifier),
              residentsNotifierProvider.overrideWith(
                (_) => _StubResidentsNotifier(residentsState),
              ),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('+ Check-Off Breakfast'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('+ Check-Off Breakfast'));
        await tester.pumpAndSettle();

        expect(find.text('Select Resident for Breakfast Check-Off'), findsOneWidget);
        await tester.tap(find.byKey(const Key('meal_checkoff_resident_42')));
        await tester.pumpAndSettle();

        expect(opsNotifier.lastCheckedOffOccupantId, 42);
        expect(opsNotifier.lastCheckedOffSlot, 'Breakfast');
      },
    );
  });

  group('BUG-10 & BUG-11: Residents BusinessUnit/SP + Fail-Closed Reversal & Extension', () {
    test(
      'ResidentsRemoteDataSource uses DormIn BusinessUnit and accepts rowNo=0 Added Successfully while rejecting ERROR|',
      () async {
        final dio = _MockDio();
        Map<String, dynamic>? sentBody;
        when(
          () => dio.post(
            '/api/Occupant/CheckoutOccupant',
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        ).thenAnswer((inv) async {
          sentBody = inv.namedArguments[#data] as Map<String, dynamic>?;
          return _okResponse('/api/Occupant/CheckoutOccupant', [
            {'rowNo': 0, 'Result': 'Added Successfully'},
          ]);
        });

        final ds = ResidentsRemoteDataSource(dio: dio);
        final msg = await ds.checkoutOccupant(
          CheckoutResidentPayload(
            propertyId: 7,
            occupantId: 42,
            checkOutDate: DateTime(2026, 4, 15),
          ),
        );
        expect(sentBody?['BusinessUnit'], 'DormIn');
        expect(msg, 'Added Successfully');

        when(
          () => dio.delete('/api/Occupant/DeleteOccupant/42'),
        ).thenAnswer(
          (_) async => _okResponse('/api/Occupant/DeleteOccupant/42', [
            {'rowNo': 0, 'result': 'ERROR|Occupant has active dues'},
          ]),
        );
        await expectLater(
          ds.deleteOccupant(42),
          throwsA(isA<ResidentsValidationException>()),
        );
      },
    );

    test(
      'FinanceRemoteDataSource.reversePayment fails closed on ERROR| list or success:false',
      () async {
        final dio = _MockDio();
        when(
          () => dio.post<dynamic>(
            '/api/Payment/ReversePayment',
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => _okResponse('/api/Payment/ReversePayment', [
            {'rowNo': 0, 'result': 'ERROR|Payment already reversed'},
          ]),
        );

        final ds = FinanceRemoteDataSource(dio);
        await expectLater(
          ds.reversePayment(
            const ReversePaymentPayload(
              paymentId: 101,
              propertyId: 7,
              reason: 'Duplicate entry',
            ),
          ),
          throwsA(isA<FormatException>()),
        );
      },
    );

    test(
      'BookingsRemoteDataSource.checkExtensionAvailability fails closed on 0, "0", "false", ERROR|, and empty',
      () async {
        final dio = _MockDio();
        final ds = BookingsRemoteDataSource(dio: dio);
        final payload = ExtendBookingPayload(
          propertyId: 7,
          bookingId: 55,
          newCheckOutDate: DateTime(2026, 5, 1),
        );

        for (final body in <dynamic>[
          [
            {'rowNo': 1, 'result': '[{"isAvailable": 0}]'},
          ],
          [
            {'rowNo': 1, 'result': '[{"available": "0"}]'},
          ],
          [
            {'rowNo': 1, 'result': '[{"isAvailable": "false"}]'},
          ],
          [
            {'rowNo': 0, 'result': 'ERROR|Overlap detected'},
          ],
          <dynamic>[],
        ]) {
          when(
            () => dio.post(
              '/api/Booking/BookingExtensionCheck',
              data: any(named: 'data'),
            ),
          ).thenAnswer(
            (_) async => _okResponse('/api/Booking/BookingExtensionCheck', body),
          );
          expect(
            await ds.checkExtensionAvailability(payload),
            isFalse,
            reason: 'Must fail closed for $body',
          );
        }

        when(
          () => dio.post(
            '/api/Booking/BookingExtensionCheck',
            data: any(named: 'data'),
          ),
        ).thenAnswer(
          (_) async => _okResponse('/api/Booking/BookingExtensionCheck', [
            {'rowNo': 1, 'result': '[{"isAvailable": 1}]'},
          ]),
        );
        expect(await ds.checkExtensionAvailability(payload), isTrue);
      },
    );
  });

  group('BUG-12, BUG-13 & BUG-14: Room Edit, Ghost Bed/Quota, Check-In Resume', () {
    testWidgets(
      'showRoomEditorSheet prefills and preserves existing securityDeposit and isAttachedBathroom on edit',
      (tester) async {
        final room = RoomItemDto.fromApiMap({
          'RoomId': 12,
          'PropertyId': 7,
          'RoomNumber': '301',
          'FloorId': 1,
          'RoomTypeId': 2,
          'MonthlyRent': 9500,
          'SecurityDeposit': 15000,
          'Occupancy': 2,
          'IsAC': true,
          'IsAttachedBathroom': true,
        });
        expect(room.securityDeposit, 15000);
        expect(room.isAttachedBathroom, isTrue);

        UpsertRoomPayload? savedPayload;
        const lookups = RoomMasterLookupsDto(
          floors: [FloorDto(floorId: 1, floorName: '1st Floor', propertyId: 7)],
          roomTypes: [
            RoomTypeDto(roomTypeId: 2, roomTypeName: '2-Sharing AC', capacity: 2),
          ],
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (ctx) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => showRoomEditorSheet(
                    context: ctx,
                    propertyId: 7,
                    lookups: lookups,
                    existingRoom: room,
                    onSave: (p) async {
                      savedPayload = p;
                      return null;
                    },
                  ),
                  child: const Text('Open Edit'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Edit'));
        await tester.pumpAndSettle();

        expect(find.text('15000'), findsOneWidget);
        await tester.drag(
          find.byType(SingleChildScrollView).last,
          const Offset(0, -600),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save Room Changes'));
        await tester.pumpAndSettle();

        expect(savedPayload, isNotNull);
        expect(savedPayload!.securityDeposit, 15000);
        expect(savedPayload!.isAttachedBathroom, isTrue);
      },
    );

    test(
      'RoomDetailsNotifier clears archived last bed (no ghost bed) and enforces MAX_BEDS quota',
      () async {
        final mockRepo = _MockRoomsRepository();
        final mockSubRepo = _MockSubscriptionRepository();
        const initialRoom = RoomItemDto(
          roomId: 12,
          propertyId: 7,
          roomNumber: '301',
          beds: [
            BedItemDto(
              bedId: 99,
              roomId: 12,
              propertyId: 7,
              bedNumber: 'B1',
            ),
          ],
        );

        when(
          () => mockRepo.getRoomDetails(propertyId: 7, roomId: 12),
        ).thenAnswer(
          (_) async => const RoomItemDto(
            roomId: 12,
            propertyId: 7,
            roomNumber: '301',
            beds: [],
          ),
        );
        when(
          () => mockRepo.listRoomImages(propertyId: 7, roomId: 12),
        ).thenAnswer((_) async => const []);
        when(
          () => mockRepo.getRoomCleaningHistory(propertyId: 7, roomId: 12),
        ).thenAnswer((_) async => const []);
        when(
          () => mockRepo.deleteBed(propertyId: 7, bedId: 99),
        ).thenAnswer((_) async {});
        when(
          () => mockSubRepo.validateFeatureLimit(
            propertyId: 7,
            featureCode: 'MAX_BEDS',
            requestedUsage: 1,
          ),
        ).thenAnswer(
          (_) async => const SubscriptionFeatureValidationResult(
            allowed: false,
            message: 'Bed quota reached for Basic plan.',
          ),
        );

        var subscriptionInvalidatedCount = 0;
        final notifier = RoomDetailsNotifier(
          repository: mockRepo,
          subscriptionRepository: mockSubRepo,
          roomId: 12,
          propertyId: 7,
          initialRoom: initialRoom,
          onSubscriptionUsageChanged: () => subscriptionInvalidatedCount++,
        );

        // Archiving last bed must NOT restore stale bed B1
        final archiveErr = await notifier.archiveBed(99);
        expect(archiveErr, isNull);
        expect(notifier.state.room?.beds, isEmpty);
        expect(subscriptionInvalidatedCount, 1);

        // Adding a bed must enforce MAX_BEDS quota before calling insertBed
        final quotaErr = await notifier.saveBed(
          const UpsertBedPayload(
            propertyId: 7,
            roomId: 12,
            bedNumber: 'B2',
            monthlyRent: 8000,
          ),
        );
        expect(quotaErr, contains('Bed quota reached'));
        verifyNever(() => mockRepo.insertBed(any()));
      },
    );

    test(
      'BookingsRepositoryImpl resumes failed KYC step without re-posting InsertBooking (zero duplicates)',
      () async {
        final remote = _MockBookingsRemoteDataSource();
        final conn = _MockConnectivityService();
        when(() => conn.hasInternetConnection()).thenAnswer((_) async => true);

        when(() => remote.insertBooking(any())).thenAnswer(
          (_) async => const BookingCreateResultDto(
            bookingId: 777,
            sessionId: 'sess-777',
            bookingStatus: 'Confirmed',
          ),
        );

        var kycAttempts = 0;
        when(
          () => remote.uploadKycOccupant(
            bookingId: 777,
            payload: any(named: 'payload'),
            sessionId: 'sess-777',
          ),
        ).thenAnswer((_) async {
          kycAttempts++;
          if (kycAttempts == 1) {
            throw Exception('Temporary upload timeout');
          }
        });

        when(
          () => remote.bookingCheckin(
            propertyId: 7,
            bookingId: 777,
            roomId: 12,
            bedId: 99,
          ),
        ).thenAnswer((_) async {});

        final repo = BookingsRepositoryImpl(
          remoteDataSource: remote,
          connectivityService: conn,
        );

        final firstPayload = CreateCheckInBookingPayload(
          propertyId: 7,
          roomId: 12,
          bedId: 99,
          checkInDate: DateTime(2026, 4, 1),
          monthlyRent: 8500,
          securityDeposit: 5000,
          advancePaid: 0,
          tenantName: 'Meera Das',
          tenantPhone: '9876543210',
          kycFilePath: 'id_card.jpg',
        );

        PartialBookingCheckInException? caught;
        try {
          await repo.createBookingAndCheckIn(firstPayload);
        } on PartialBookingCheckInException catch (e) {
          caught = e;
        }

        expect(caught, isNotNull);
        expect(caught!.bookingId, 777);
        expect(caught.kycUploaded, isFalse);
        expect(caught.checkedIn, isFalse);

        // Retry with persisted bookingId -> MUST NOT call insertBooking a second time!
        final resumePayload = CreateCheckInBookingPayload(
          propertyId: 7,
          roomId: 12,
          bedId: 99,
          checkInDate: DateTime(2026, 4, 1),
          monthlyRent: 8500,
          securityDeposit: 5000,
          advancePaid: 0,
          tenantName: 'Meera Das',
          tenantPhone: '9876543210',
          kycFilePath: 'id_card.jpg',
          existingBookingId: caught.bookingId,
          existingBookingCode: caught.bookingCode,
          existingSessionId: caught.sessionId,
          skipKycUpload: caught.kycUploaded,
          skipBookingCheckIn: caught.checkedIn,
        );

        final finalResult = await repo.createBookingAndCheckIn(resumePayload);
        expect(finalResult.bookingId, 777);
        expect(finalResult.bookingStatus, 'CheckedIn');
        verify(() => remote.insertBooking(any())).called(1);
        verify(
          () => remote.uploadKycOccupant(
            bookingId: 777,
            payload: any(named: 'payload'),
            sessionId: 'sess-777',
          ),
        ).called(2);
        verify(
          () => remote.bookingCheckin(
            propertyId: 7,
            bookingId: 777,
            roomId: 12,
            bedId: 99,
          ),
        ).called(1);
      },
    );
  });

  group('BUG-08: SetFloor Race Condition & Fail-Closed Guard', () {
    test(
      'RoomsNotifier.saveFloors verifies live rooms when board is unloaded and blocks destructive SetFloor when rooms exist',
      () async {
        final mockRepo = _MockRoomsRepository();
        when(
          () => mockRepo.loadRoomsBoard(
            propertyId: 7,
            cachedLookups: any(named: 'cachedLookups'),
          ),
        ).thenAnswer(
          (_) async => const RoomsBoardBundle(
            rooms: [
              RoomItemDto(roomId: 10, propertyId: 7, roomNumber: '101'),
            ],
            lookups: RoomMasterLookupsDto(),
          ),
        );

        final notifier = RoomsNotifier(repository: mockRepo);
        final err = await notifier.saveFloors(
          propertyId: 7,
          userId: 1,
          floorNames: const ['Ground Floor', 'First Floor'],
        );

        expect(err, contains('Floors are locked'));
        verifyNever(
          () => mockRepo.setFloors(
            propertyId: any(named: 'propertyId'),
            userId: any(named: 'userId'),
            floorNames: any(named: 'floorNames'),
          ),
        );
      },
    );

    test(
      'RoomsNotifier.saveFloors fails CLOSED if live room verification throws',
      () async {
        final mockRepo = _MockRoomsRepository();
        when(
          () => mockRepo.loadRoomsBoard(
            propertyId: 7,
            cachedLookups: any(named: 'cachedLookups'),
          ),
        ).thenThrow(Exception('Network timeout'));

        final notifier = RoomsNotifier(repository: mockRepo);
        final err = await notifier.saveFloors(
          propertyId: 7,
          userId: 1,
          floorNames: const ['Ground Floor'],
        );

        expect(err, isNotNull);
        verifyNever(
          () => mockRepo.setFloors(
            propertyId: any(named: 'propertyId'),
            userId: any(named: 'userId'),
            floorNames: any(named: 'floorNames'),
          ),
        );
      },
    );

    test(
      'RoomsNotifier.saveFloors succeeds when verified room inventory is empty',
      () async {
        final mockRepo = _MockRoomsRepository();
        when(
          () => mockRepo.loadRoomsBoard(
            propertyId: 7,
            cachedLookups: any(named: 'cachedLookups'),
          ),
        ).thenAnswer(
          (_) async => const RoomsBoardBundle(
            rooms: [],
            lookups: RoomMasterLookupsDto(),
          ),
        );
        when(
          () => mockRepo.setFloors(
            propertyId: 7,
            userId: 1,
            floorNames: const ['Ground Floor', 'First Floor'],
          ),
        ).thenAnswer((_) async {});
        when(
          () => mockRepo.getMasterLookups(propertyId: 7),
        ).thenAnswer((_) async => const RoomMasterLookupsDto());

        final notifier = RoomsNotifier(repository: mockRepo);
        final err = await notifier.saveFloors(
          propertyId: 7,
          userId: 1,
          floorNames: const ['Ground Floor', 'First Floor'],
        );

        expect(err, isNull);
        verify(
          () => mockRepo.setFloors(
            propertyId: 7,
            userId: 1,
            floorNames: const ['Ground Floor', 'First Floor'],
          ),
        ).called(1);
      },
    );
  });
}
