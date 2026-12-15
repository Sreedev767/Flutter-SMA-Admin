import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import 'package:admin_app/core/connectivity/connectivity_notifier.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/router/safe_navigation.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/core/theme/app_theme.dart';
import 'package:admin_app/core/validation/domain/value_objects/govt_id_document.dart';
import 'package:admin_app/features/authentication/application/auth_notifier.dart';
import 'package:admin_app/features/authentication/application/auth_state.dart';
import 'package:admin_app/features/authentication/domain/entities/user_model.dart';
import 'package:admin_app/features/bookings/infrastructure/datasources/bookings_remote_data_source.dart';
import 'package:admin_app/features/bookings/infrastructure/dtos/booking_dtos.dart';
import 'package:admin_app/features/occupant_portal/presentation/pages/occupant_pwa_portal_page.dart';
import 'package:admin_app/features/report/application/providers/report_providers.dart';
import 'package:admin_app/features/report/presentation/financial/revenue_report_page.dart';
import 'package:admin_app/features/residents/domain/exceptions/residents_exceptions.dart';
import 'package:admin_app/features/residents/infrastructure/datasources/residents_remote_data_source.dart';
import 'package:admin_app/features/residents/infrastructure/dtos/resident_dtos.dart';
import 'package:admin_app/features/rooms/infrastructure/datasources/rooms_remote_data_source.dart';
import 'package:admin_app/features/staff/application/notifiers/staff_form_notifier.dart';
import 'package:admin_app/features/staff/application/providers/staff_providers.dart';
import 'package:admin_app/features/staff/domain/repositories/i_staff_repository.dart';
import 'package:admin_app/features/staff/infrastructure/datasources/staff_remote_data_source.dart';
import 'package:admin_app/features/staff/presentation/pages/staff_form_page.dart';

class _MockDio extends Mock implements Dio {}

class _MockStaffRepository extends Mock implements IStaffRepository {}

class _OnlineConnectivityService implements IConnectivityService {
  @override
  Future<ConnectivityStatus> checkStatus() async => ConnectivityStatus.online;

  @override
  Future<bool> hasInternetConnection() async => true;

  @override
  Stream<ConnectivityStatus> get onConnectivityChanged =>
      const Stream<ConnectivityStatus>.empty();

  @override
  void dispose() {}
}

class _StubAuthNotifier extends StateNotifier<AuthState>
    implements AuthNotifier {
  _StubAuthNotifier(super.state);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Response<dynamic> _okResponse(String path, dynamic data) => Response<dynamic>(
  requestOptions: RequestOptions(path: path),
  statusCode: 200,
  data: data,
);

void main() {
  group('BUG-01: Staff Bytes-Based Upload & Cross-Platform Validation', () {
    test(
      'GovtIdDocument validates Uint8List bytes & 5 MB limit without dart:io',
      () {
        final okBytes = Uint8List.fromList(List<int>.filled(2048, 1));
        expect(
          GovtIdDocument(
            'aadhaar.png',
            isRequired: true,
            fileBytes: okBytes,
            requireExistingFile: true,
          ).isValid,
          isTrue,
        );

        expect(
          GovtIdDocument(
            'aadhaar.png',
            isRequired: true,
            fileBytes: Uint8List(0),
            requireExistingFile: true,
          ).isValid,
          isFalse,
        );

        expect(
          GovtIdDocument(
            'huge.pdf',
            isRequired: true,
            fileSizeInBytes: (5 * 1024 * 1024) + 10,
            requireExistingFile: true,
          ).isValid,
          isFalse,
        );
      },
    );

    test(
      'StaffRemoteDataSource uploads Uint8List via MultipartFile.fromBytes, rejects path-only without bytes, and surfaces ERROR|',
      () async {
        final dio = _MockDio();
        FormData? captured;
        when(
          () => dio.post('/api/Staff/InsertStaff', data: any(named: 'data')),
        ).thenAnswer((inv) async {
          captured = inv.namedArguments[#data] as FormData;
          return _okResponse('/api/Staff/InsertStaff', [
            {'rowNo': 1, 'Result': 'Staff Added Successfully'},
          ]);
        });

        final ds = StaffRemoteDataSource(dio: dio);
        final payloadBytes = Uint8List.fromList([1, 2, 3, 4, 5, 6]);
        final msg = await ds.insertStaff(
          fullName: 'Arun Das',
          mobile: '9876543210',
          email: 'arun@dormin.app',
          role: 'Manager',
          staffDeptId: 2,
          govtIdType: 'Aadhaar',
          joiningDate: '2026-04-01',
          isActive: true,
          propertyId: 7,
          fileBytes: payloadBytes,
          fileName: 'id_proof.jpg',
        );

        expect(msg, 'Staff Added Successfully');
        expect(captured, isNotNull);
        expect(
          captured!.files.any(
            (e) =>
                e.key == 'govtIdFile' &&
                e.value.filename == 'id_proof.jpg' &&
                e.value.length == 6,
          ),
          isTrue,
        );

        // Path-only without bytes must fail cleanly (never dart:io File/fromFile)
        await expectLater(
          ds.insertStaff(
            fullName: 'Arun Das',
            mobile: '9876543210',
            email: 'arun@dormin.app',
            role: 'Manager',
            staffDeptId: 2,
            govtIdType: 'Aadhaar',
            joiningDate: '2026-04-01',
            isActive: true,
            propertyId: 7,
            filePath: '/fake/path/id.jpg',
          ),
          throwsA(isA<FormatException>()),
        );

        // HTTP 200 SP ERROR| on updateStaff must throw FormatException
        when(
          () => dio.post('/api/Staff/UpdateStaff', data: any(named: 'data')),
        ).thenAnswer(
          (_) async => _okResponse('/api/Staff/UpdateStaff', [
            {'rowNo': 0, 'result': 'ERROR|Duplicate staff mobile'},
          ]),
        );

        await expectLater(
          ds.updateStaff(
            staffId: 9,
            fullName: 'Arun Das',
            mobile: '9876543210',
            email: 'arun@dormin.app',
            role: 'Manager',
            govtIdType: 'Aadhaar',
            joiningDate: '2026-04-01',
            isActive: true,
            propertyId: 7,
            fileBytes: payloadBytes,
            fileName: 'id_proof.jpg',
          ),
          throwsA(isA<FormatException>()),
        );
      },
    );
  });

  group('BUG-02: Room Photo Bytes Upload & SP Assertions on Upload/Delete', () {
    test(
      'RoomsRemoteDataSource.uploadRoomImage uses MultipartFile.fromBytes and asserts SP success on upload & delete',
      () async {
        final dio = _MockDio();
        FormData? captured;
        when(
          () => dio.post(
            '/api/Media/UploadRoomImage',
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        ).thenAnswer((inv) async {
          captured = inv.namedArguments[#data] as FormData;
          return _okResponse('/api/Media/UploadRoomImage', [
            {'rowNo': 1, 'Result': 'Image Uploaded Successfully'},
          ]);
        });

        final ds = RoomsRemoteDataSource(dio: dio);
        final imgBytes = Uint8List.fromList(List<int>.filled(256, 9));
        await ds.uploadRoomImage(
          roomId: 42,
          fileBytes: imgBytes,
          fileName: 'room_42.jpg',
        );

        expect(captured, isNotNull);
        expect(
          captured!.files.any(
            (e) =>
                e.key == 'File' &&
                e.value.filename == 'room_42.jpg' &&
                e.value.length == 256,
          ),
          isTrue,
        );

        // SP ERROR| on uploadRoomImage must throw
        when(
          () => dio.post(
            '/api/Media/UploadRoomImage',
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => _okResponse('/api/Media/UploadRoomImage', [
            {'rowNo': 0, 'Result': 'ERROR|Storage quota exceeded'},
          ]),
        );

        await expectLater(
          ds.uploadRoomImage(
            roomId: 42,
            fileBytes: imgBytes,
            fileName: 'room_42.jpg',
          ),
          throwsA(isA<FormatException>()),
        );

        // SP ERROR| on deleteRoomImages must throw
        when(
          () => dio.post(
            '/api/Media/DeleteRoomImages',
            data: any(named: 'data'),
          ),
        ).thenAnswer(
          (_) async => _okResponse('/api/Media/DeleteRoomImages', [
            {'rowNo': 0, 'result': 'ERROR|Image delete failed'},
          ]),
        );

        await expectLater(
          ds.deleteRoomImages(roomId: 42, fileNames: const ['room_42.jpg']),
          throwsA(isA<FormatException>()),
        );
      },
    );
  });

  group('BUG-03 & BUG-10: Check-In KYC & Residents Bytes-Only Uploads', () {
    test(
      'BookingsRemoteDataSource.uploadKycOccupant uses MultipartFile.fromBytes and asserts SP success',
      () async {
        final dio = _MockDio();
        FormData? captured;
        when(
          () => dio.post(
            '/api/Occupant/InsertOccupant',
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        ).thenAnswer((inv) async {
          captured = inv.namedArguments[#data] as FormData;
          return _okResponse('/api/Occupant/InsertOccupant', [
            {'rowNo': 1, 'result': 'Added Successfully'},
          ]);
        });

        final ds = BookingsRemoteDataSource(dio: dio);
        final kycBytes = Uint8List.fromList(List<int>.filled(128, 3));
        final payload = CreateCheckInBookingPayload(
          propertyId: 7,
          roomId: 12,
          bedId: 33,
          checkInDate: DateTime(2026, 4, 1),
          monthlyRent: 8000,
          securityDeposit: 5000,
          advancePaid: 0,
          tenantName: 'Meera Das',
          tenantPhone: '9876543210',
          kycFileBytesData: kycBytes,
          kycFileName: 'kyc_aadhaar.pdf',
          kycFileBytes: kycBytes.length,
        );

        await ds.uploadKycOccupant(bookingId: 100, payload: payload);
        expect(captured, isNotNull);
        expect(
          captured!.files.any(
            (e) =>
                e.key == 'occupants[0].file' &&
                e.value.filename == 'kyc_aadhaar.pdf' &&
                e.value.length == 128,
          ),
          isTrue,
        );

        // SP ERROR| must throw instead of silently succeeding
        when(
          () => dio.post(
            '/api/Occupant/InsertOccupant',
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => _okResponse('/api/Occupant/InsertOccupant', [
            {'rowNo': 0, 'result': 'ERROR|KYC upload rejected by SP'},
          ]),
        );

        await expectLater(
          ds.uploadKycOccupant(bookingId: 100, payload: payload),
          throwsA(isA<FormatException>()),
        );

        // Path-only without bytes fails cleanly
        final pathOnlyPayload = CreateCheckInBookingPayload(
          propertyId: 7,
          roomId: 12,
          bedId: 33,
          checkInDate: DateTime(2026, 4, 1),
          monthlyRent: 8000,
          securityDeposit: 5000,
          advancePaid: 0,
          tenantName: 'Meera Das',
          tenantPhone: '9876543210',
          kycFilePath: '/local/only.jpg',
          kycFileName: 'only.jpg',
          kycFileBytes: 100,
        );
        await expectLater(
          ds.uploadKycOccupant(bookingId: 100, payload: pathOnlyPayload),
          throwsA(isA<FormatException>()),
        );
      },
    );

    test(
      'ResidentsRemoteDataSource rejects path-only uploads without bytes and uploads bytes cleanly',
      () async {
        final dio = _MockDio();
        FormData? captured;
        when(
          () => dio.post(
            '/api/Occupant/UpdateOccupant',
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        ).thenAnswer((inv) async {
          captured = inv.namedArguments[#data] as FormData;
          return _okResponse('/api/Occupant/UpdateOccupant', [
            {'rowNo': 1, 'result': 'Updated Successfully'},
          ]);
        });

        final ds = ResidentsRemoteDataSource(dio: dio);
        final bytes = Uint8List.fromList(List<int>.filled(64, 5));
        await ds.updateOccupant(
          UpdateResidentPayload(
            occupantId: 42,
            fullName: 'Meera Das',
            mobile: '9876543210',
            kycFileBytesData: bytes,
            kycFileName: 'passport.png',
            kycFileBytes: 64,
          ),
        );
        expect(
          captured!.files.any(
            (e) =>
                e.key == 'file' &&
                e.value.filename == 'passport.png' &&
                e.value.length == 64,
          ),
          isTrue,
        );

        await expectLater(
          ds.updateOccupant(
            const UpdateResidentPayload(
              occupantId: 42,
              fullName: 'Meera Das',
              mobile: '9876543210',
              kycFilePath: '/tmp/only_path.jpg',
              kycFileName: 'only_path.jpg',
              kycFileBytes: 64,
            ),
          ),
          throwsA(isA<ResidentsValidationException>()),
        );
      },
    );
  });

  group('BUG-16: Safe context.pop() Fallback & Safe JSON Casts', () {
    testWidgets(
      'Direct-loaded StaffFormPage (canPop == false) falls back cleanly to /staff without GoError',
      (tester) async {
        final mockRepo = _MockStaffRepository();
        final router = GoRouter(
          initialLocation: '/staff/add',
          routes: [
            GoRoute(
              path: '/staff',
              builder: (_, _) =>
                  const Scaffold(body: Center(child: Text('STAFF_FALLBACK'))),
            ),
            GoRoute(
              path: '/staff/add',
              builder: (_, _) => const StaffFormPage(),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _OnlineConnectivityService(),
              ),
              staffFormNotifierProvider.overrideWith(
                (_) => StaffFormNotifier(repository: mockRepo, propertyId: 7),
              ),
            ],
            child: MaterialApp.router(
              theme: AppTheme.lightTheme(),
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Cancel'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        expect(find.text('STAFF_FALLBACK'), findsOneWidget);
      },
    );

    testWidgets(
      'Direct-loaded RevenueReportPage (/reports/revenue with canPop == false) falls back cleanly to /finance without GoError',
      (tester) async {
        final router = GoRouter(
          initialLocation: '/reports/revenue',
          routes: [
            GoRoute(
              path: '/finance',
              builder: (_, _) =>
                  const Scaffold(body: Center(child: Text('FINANCE_FALLBACK'))),
            ),
            GoRoute(
              path: '/reports/revenue',
              builder: (_, _) => const RevenueReportPage(),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              connectivityServiceProvider.overrideWithValue(
                _OnlineConnectivityService(),
              ),
              permissionsProvider.overrideWith(
                (_) async => const UserPermissionsSummary(
                  userId: 1,
                  role: 'Owner',
                  isOwner: true,
                ),
              ),
              currentPropertyIdProvider.overrideWithValue(0),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        // Pump frames while the pulsing ReportSkeletonLoader is active (the
        // unmocked report request stays loading in this navigation-only test).
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        await tester.tap(find.byType(IconButton).first);
        await tester.pumpAndSettle();

        expect(find.text('FINANCE_FALLBACK'), findsOneWidget);
      },
    );

    testWidgets(
      'SafeNavigationContext.safeCanPop() and safePop() never crash without GoRouter',
      (tester) async {
        bool? canPopResult;
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () {
                    canPopResult = context.safeCanPop();
                    context.safePop(fallbackRoute: '/finance');
                  },
                  child: const Text('Trigger SafePop'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Trigger SafePop'));
        await tester.pumpAndSettle();

        expect(canPopResult, isFalse);
      },
    );

    testWidgets(
      'OccupantPwaPortalPage handles string numeric IDs and malformed non-Map payloads without TypeError',
      (tester) async {
        final dio = _MockDio();
        when(
          () => dio.get(
            '/api/v1/Occupant/properties',
            queryParameters: any(named: 'queryParameters'),
          ),
        ).thenAnswer(
          (_) async => _okResponse('/api/v1/Occupant/properties', {
            'properties': [
              {
                'propertyId': '7', // String instead of num
                'propertyName': 'DormIn Residency',
                'propertyTypeName': 'Hostel',
                'city': 'Kochi',
                'rooms': [
                  {
                    'roomId': '101', // String instead of num
                    'roomNumber': '101',
                    'roomType': '2-Sharing',
                    'baseRateInr': 8500,
                    'availableBeds': 2,
                  },
                  'unexpected-non-map-entry',
                ],
              },
            ],
          }),
        );

        final router = GoRouter(
          initialLocation: '/occupant',
          routes: [
            GoRoute(
              path: '/occupant',
              builder: (_, _) => const OccupantPwaPortalPage(),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              dioProvider.overrideWithValue(dio),
              authNotifierProvider.overrideWith(
                (_) => _StubAuthNotifier(
                  const AuthState(
                    status: AuthStatus.unauthenticated,
                    user: UserModel.empty(),
                    accessToken: '',
                  ),
                ),
              ),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('DormIn Residency'), findsWidgets);
        expect(find.text('Room 101 · 2-Sharing'), findsOneWidget);
      },
    );
  });
}
