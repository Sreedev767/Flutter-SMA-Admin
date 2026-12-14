import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:admin_app/core/adaptive/domain/entities/adaptive_enums.dart';
import 'package:admin_app/core/application/app_initialization_service.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/logging/log_redactor.dart';
import 'package:admin_app/core/network/request_queue/prioritized_offline_request_queue.dart';
import 'package:admin_app/core/router/route_policy.dart';
import 'package:admin_app/core/security/inactivity_service.dart';
import 'package:admin_app/core/security/kyc_temp_cleaner.dart';
import 'package:admin_app/core/security/permissions/user_permissions_model.dart';
import 'package:admin_app/core/storage/encrypted_workspace_cache.dart';
import 'package:admin_app/core/storage/secure_credential_storage.dart';
import 'package:admin_app/core/sync/synchronization_pipeline.dart';
import 'package:admin_app/core/validation/domain/form_validators.dart';
import 'package:admin_app/core/validation/domain/value_objects/aadhaar_number.dart';
import 'package:admin_app/features/authentication/application/auth_notifier.dart';
import 'package:admin_app/features/authentication/application/auth_state.dart';
import 'package:admin_app/features/authentication/application/login_form_notifier.dart';
import 'package:admin_app/features/authentication/domain/entities/biometric_status.dart';
import 'package:admin_app/features/authentication/domain/entities/user_model.dart';
import 'package:admin_app/features/authentication/domain/repositories/i_auth_repository.dart';
import 'package:admin_app/features/authentication/domain/services/i_biometric_service.dart';
import 'package:admin_app/features/authentication/infrastructure/datasources/auth_remote_data_source.dart';
import 'package:admin_app/features/authentication/infrastructure/dtos/login_response_dto.dart';
import 'package:admin_app/features/authentication/infrastructure/dtos/user_dto.dart';
import 'package:admin_app/features/authentication/infrastructure/repositories/auth_repository_impl.dart';
import 'package:admin_app/features/authentication/presentation/pages/session_lock_page.dart';
import 'package:admin_app/features/bookings/infrastructure/datasources/bookings_remote_data_source.dart';
import 'package:admin_app/features/bookings/infrastructure/dtos/booking_dtos.dart';
import 'package:admin_app/features/bookings/presentation/widgets/signed_kyc_viewer_sheet.dart';
import 'package:admin_app/features/report/infrastructure/dto/occupant_report_item_dto.dart';
import 'package:admin_app/features/report/infrastructure/dto/security_deposit_report_item_dto.dart';
import 'package:admin_app/features/report/infrastructure/mappers/report_mappers.dart';
import 'package:admin_app/features/residents/infrastructure/datasources/residents_remote_data_source.dart';
import 'package:admin_app/features/residents/infrastructure/dtos/resident_dtos.dart';

class _MockDio extends Mock implements Dio {}

class _MockAuthRemoteDataSource extends Mock implements IAuthRemoteDataSource {}

class _MockAuthRepository extends Mock implements IAuthRepository {}

class _MockSecureStorage extends Mock implements ISecureCredentialStorage {}

class _MockWorkspaceCache extends Mock implements IEncryptedWorkspaceCache {}

class _MockBiometricService extends Mock implements IBiometricService {}

class _MockConnectivityService extends Mock implements IConnectivityService {}

class _MockOfflineQueue extends Mock implements IPrioritizedOfflineRequestQueue {}

class _MockInitService extends Mock implements AppInitializationService {}

class _StubAuthNotifier extends StateNotifier<AuthState>
    implements AuthNotifier {
  _StubAuthNotifier(super.state);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// 1x1 transparent PNG bytes for in-app MemoryImage rendering tests.
final Uint8List _samplePngBytes = Uint8List.fromList(<int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

const _ownerUser = UserModel(
  userId: 10,
  fullName: 'Sreedev Nair',
  email: 'sreedev@dormin.app',
  role: 'Owner',
  propertyType: 'Hostel',
  propertyId: 7,
  isAdmin: true,
  isStaff: false,
  isSuperSuperAdmin: false,
  isSuperAdmin: false,
  subscriptionStatus: true,
  subscriptionExpiry: false,
);

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(RequestOptions(path: '/'));
    registerFallbackValue(Options());
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SEC-06: Mask Aadhaar Before Serialization & Preserve PAN/Passport', () {
    test('CreateCheckInBookingPayload.toInsertBookingMap never emits raw 12-digit Aadhaar', () {
      final payload = CreateCheckInBookingPayload(
        propertyId: 7,
        roomId: 101,
        bedId: 1,
        checkInDate: DateTime(2026, 4, 10),
        monthlyRent: 8500,
        securityDeposit: 5000,
        advancePaid: 2000,
        tenantName: 'Arjun Menon',
        tenantPhone: '9876543210',
        aadhaarNumber: '2345 6700 1234',
      );

      final map = payload.toInsertBookingMap();
      expect(map['govtId'], 'XXXX-XXXX-1234');
      expect((map['occupant'] as Map)['govtId'], 'XXXX-XXXX-1234');
      expect(map.toString().contains('234567001234'), isFalse);
      expect(map.toString().contains('2345 6700 1234'), isFalse);
    });

    test('BookingsRemoteDataSource.uploadKycOccupant sends masked Aadhaar only', () async {
      final dio = _MockDio();
      FormData? capturedForm;
      when(
        () => dio.post<dynamic>(
          '/api/Occupant/InsertOccupant',
          data: any(named: 'data'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((inv) async {
        capturedForm = inv.namedArguments[#data] as FormData?;
        return Response(
          requestOptions: RequestOptions(path: '/api/Occupant/InsertOccupant'),
          statusCode: 200,
          data: const [
            {'result': 'SUCCESS|Saved'},
          ],
        );
      });

      final ds = BookingsRemoteDataSource(dio: dio);
      await ds.uploadKycOccupant(
        bookingId: 501,
        payload: CreateCheckInBookingPayload(
          propertyId: 7,
          roomId: 101,
          bedId: 1,
          checkInDate: DateTime(2026, 4, 10),
          monthlyRent: 8500,
          securityDeposit: 5000,
          advancePaid: 2000,
          tenantName: 'Arjun Menon',
          tenantPhone: '9876543210',
          aadhaarNumber: '234567001234',
        ),
      );

      expect(capturedForm, isNotNull);
      final fields = Map.fromEntries(capturedForm!.fields);
      expect(fields['occupants[0].govtId'], 'XXXX-XXXX-1234');
      expect(fields.values.any((v) => v.contains('234567001234')), isFalse);
    });

    test('ResidentsRemoteDataSource masks Aadhaar and keeps PAN/Passport alphanumeric', () async {
      final dio = _MockDio();
      final captured = <Map<String, String>>[];
      when(
        () => dio.post<dynamic>(
          any(),
          data: any(named: 'data'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((inv) async {
        final fd = inv.namedArguments[#data] as FormData;
        captured.add(Map.fromEntries(fd.fields));
        return Response(
          requestOptions: RequestOptions(path: inv.positionalArguments.first as String),
          statusCode: 200,
          data: const [
            {'result': 'SUCCESS|OK'},
          ],
        );
      });

      final ds = ResidentsRemoteDataSource(dio: dio);

      // 1) Aadhaar insert -> masked
      await ds.insertOccupant(
        CreateResidentPayload(
          propertyId: 7,
          roomId: 101,
          bedId: 1,
          fullName: 'Meera Nair',
          mobile: '9876543210',
          govtId: '234567001234',
          govtIdType: 'Aadhaar',
          checkInDate: DateTime(2026, 4, 10),
        ),
      );
      expect(captured.last['occupants[0].govtId'], 'XXXX-XXXX-1234');

      // 2) PAN insert -> alphanumeric letters preserved
      await ds.insertOccupant(
        CreateResidentPayload(
          propertyId: 7,
          roomId: 101,
          bedId: 1,
          fullName: 'Meera Nair',
          mobile: '9876543210',
          govtId: 'abcde1234f',
          govtIdType: 'PAN',
          checkInDate: DateTime(2026, 4, 10),
        ),
      );
      expect(captured.last['occupants[0].govtId'], 'ABCDE1234F');

      // 3) Passport update -> alphanumeric preserved
      await ds.updateOccupant(
        const UpdateResidentPayload(
          occupantId: 55,
          fullName: 'Meera Nair',
          mobile: '9876543210',
          govtId: 'a1234567',
          govtIdType: 'Passport',
        ),
      );
      expect(captured.last['govtId'], 'A1234567');
    });

    test('ReportMappers masks Aadhaar while preserving PAN/Passport & Verhoeff validates AadhaarNumber', () {
      final occAadhaar = ReportMappers.mapOccupantReportItem(
        OccupantReportItemDto(
          occupantId: 1,
          fullName: 'Arun',
          govtId: '234567001234',
          govtIdType: 'Aadhaar',
        ),
      );
      expect(occAadhaar.govtId, 'XXXX-XXXX-1234');

      final occPan = ReportMappers.mapOccupantReportItem(
        OccupantReportItemDto(
          occupantId: 2,
          fullName: 'Priya',
          govtId: 'ABCDE1234F',
          govtIdType: 'PAN',
        ),
      );
      expect(occPan.govtId, 'ABCDE1234F');

      final sdAadhaar = ReportMappers.mapSecurityDepositReportItem(
        SecurityDepositReportItemDto(
          bookingId: 9,
          govtId: '2345 6700 1234',
          govtIdType: 'Aadhaar',
        ),
      );
      expect(sdAadhaar.govtId, 'XXXX-XXXX-1234');

      expect(AadhaarNumber('234567001234').isValid, isTrue);
      expect(AadhaarNumber('234567891234').isValid, isFalse);
    });
  });

  group('SEC-01 & SEC-02: Token Isolation, Workspace Cache, Purge & Android allowBackup', () {
    test('Web SecureCredentialStorage keeps JWT in memory only and purges legacy localStorage tokens', () async {
      SharedPreferences.setMockInitialValues({
        'auth_access_token': 'legacy_leaked_jwt',
        'auth_refresh_token': 'legacy_leaked_refresh',
        'auth_encrypted_workspace_cache': '{"accessToken":"leaked"}',
      });

      final webStorage = SecureCredentialStorage(null, true);
      await webStorage.saveAccessToken('mem_jwt_123');
      await webStorage.saveRefreshToken('mem_refresh_456');

      expect(await webStorage.getAccessToken(), 'mem_jwt_123');
      expect(await webStorage.getRefreshToken(), 'mem_refresh_456');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('auth_access_token'), isNull);
      expect(prefs.getString('auth_refresh_token'), isNull);

      await webStorage.clearAll();
      expect(await webStorage.getAccessToken(), isNull);
      expect(await webStorage.getRefreshToken(), isNull);
      expect(prefs.getString('auth_encrypted_workspace_cache'), isNull);
    });

    test('Default FlutterSecureStorage uses hardened AndroidOptions & IOSOptions', () {
      const storage = SecureCredentialStorage.defaultSecureStorage;
      expect(storage.aOptions.toMap()['encryptedSharedPreferences'], 'true');
      expect(
        storage.iOptions.toMap()['accessibility'],
        KeychainAccessibility.first_unlock_this_device.name,
      );
    });

    test('EncryptedWorkspaceCache strips tokens on write and on schema migration', () async {
      final cache = EncryptedWorkspaceCache(null, true);
      await cache.saveWorkspaceData({
        'user': {'userId': 10, 'fullName': 'Owner'},
        'accessToken': 'MUST_NOT_PERSIST',
        'refreshToken': 'MUST_NOT_PERSIST',
        'nested': {'jwt': 'SECRET', 'safe': 'ok'},
      });

      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('auth_encrypted_workspace_cache') ?? '';
      expect(raw.contains('MUST_NOT_PERSIST'), isFalse);
      expect(raw.contains('SECRET'), isFalse);

      final loaded = await cache.getWorkspaceData();
      expect(loaded?['accessToken'], isNull);
      expect((loaded?['nested'] as Map)['jwt'], isNull);
      expect((loaded?['nested'] as Map)['safe'], 'ok');
    });

    test('AuthRepositoryImpl never writes accessToken into workspaceCache', () async {
      final remote = _MockAuthRemoteDataSource();
      final storage = _MockSecureStorage();
      final bio = _MockBiometricService();
      final cache = _MockWorkspaceCache();

      Map<String, dynamic>? savedWorkspace;
      when(() => cache.saveWorkspaceData(any())).thenAnswer((inv) async {
        savedWorkspace = Map<String, dynamic>.from(
          inv.positionalArguments.first as Map,
        );
      });
      when(() => storage.saveAccessToken(any())).thenAnswer((_) async {});
      when(() => storage.saveRefreshToken(any())).thenAnswer((_) async {});
      when(
        () => remote.login(email: 'a@b.com', password: 'pw'),
      ).thenAnswer(
        (_) async => const LoginResponseDto(
          rowNo: 1,
          responseModel: UserDto(
            userId: 10,
            fullName: 'Owner',
            email: 'a@b.com',
            role: 'Owner',
            propertyType: 'Hostel',
            propertyId: 7,
            isAdmin: true,
            isStaff: false,
            isSuperSuperAdmin: false,
            isSuperAdmin: false,
            subscriptionStatus: true,
            subscriptionExpiry: false,
          ),
          accessToken: 'jwt_secret',
          refreshToken: 'ref_secret',
        ),
      );

      final repo = AuthRepositoryImpl(
        remoteDataSource: remote,
        secureStorage: storage,
        biometricService: bio,
        workspaceCache: cache,
      );
      await repo.login(email: 'a@b.com', password: 'pw');

      expect(savedWorkspace, isNotNull);
      expect(savedWorkspace!.containsKey('accessToken'), isFalse);
      expect(savedWorkspace!.containsKey('refreshToken'), isFalse);
      expect(savedWorkspace!['user'], isA<Map>());
    });

    test('AndroidManifest.xml disables Android backup (allowBackup=false)', () {
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      expect(manifest, contains('android:allowBackup="false"'));
      expect(manifest, contains('android:fullBackupContent="false"'));
    });
  });

  group('SEC-11: Inactivity Checked Before Refresh & Real /lock Screen', () {
    test('onAppResumed evaluates checkInactivityOnResume BEFORE refreshing token (non-biometric -> full purge)', () async {
      final repo = _MockAuthRepository();
      final storage = _MockSecureStorage();
      final cache = _MockWorkspaceCache();
      final conn = _MockConnectivityService();
      final queue = _MockOfflineQueue();
      final init = _MockInitService();

      var fakeNow = DateTime(2026, 4, 10, 10, 0);

      when(() => conn.hasInternetConnection()).thenAnswer((_) async => true);
      when(() => conn.onConnectivityChanged)
          .thenAnswer((_) => const Stream<ConnectivityStatus>.empty());
      when(() => repo.isBiometricEnabled()).thenAnswer((_) async => false);
      when(() => repo.checkBiometricAvailability())
          .thenAnswer((_) async => right(BiometricAvailability.disabled));
      when(() => repo.getAvailableBiometricTypes()).thenAnswer((_) async => right([]));
      when(() => storage.clearAll()).thenAnswer((_) async {});
      when(() => cache.clearCache()).thenAnswer((_) async {});
      when(() => queue.clearQueue()).thenAnswer((_) async {});
      when(() => init.initializeApp()).thenAnswer(
        (_) async => AppInitializationResult(
          initialAuthState: AuthState.unauthenticated(),
          isOnline: true,
        ),
      );

      final notifier = AuthNotifier(
        repo,
        storage,
        cache,
        conn,
        queue,
        SynchronizationPipeline(),
        init,
        inactivityServiceFactory: (timeout, onTimeout) => InactivityService(
          timeout: timeout,
          onInactivityTimeout: onTimeout,
          clock: () => fakeNow,
        ),
      );
      addTearDown(notifier.dispose);
      await Future<void>.delayed(Duration.zero);

      notifier.state = AuthState.authenticated(
        user: _ownerUser,
        accessToken: 'jwt',
        isBiometricEnabled: false,
      );
      notifier.userActivityDetected();
      notifier.onAppPaused();

      // Advance 35 minutes past 30-min inactivity threshold
      fakeNow = fakeNow.add(const Duration(minutes: 35));
      await notifier.onAppResumed();

      expect(notifier.state.status, AuthStatus.sessionExpired);
      verifyNever(() => repo.refreshToken());
      verify(() => storage.clearAll()).called(1);
      verify(() => cache.clearCache()).called(1);
      verify(() => queue.clearQueue()).called(1);
    });

    test('onAppResumed locks biometric-enabled session to /lock without calling refreshToken', () async {
      final repo = _MockAuthRepository();
      final storage = _MockSecureStorage();
      final cache = _MockWorkspaceCache();
      final conn = _MockConnectivityService();
      final queue = _MockOfflineQueue();
      final init = _MockInitService();

      var fakeNow = DateTime(2026, 4, 10, 10, 0);

      when(() => conn.hasInternetConnection()).thenAnswer((_) async => true);
      when(() => conn.onConnectivityChanged)
          .thenAnswer((_) => const Stream<ConnectivityStatus>.empty());
      when(() => repo.isBiometricEnabled()).thenAnswer((_) async => true);
      when(() => repo.checkBiometricAvailability())
          .thenAnswer((_) async => right(BiometricAvailability.available));
      when(() => repo.getAvailableBiometricTypes()).thenAnswer((_) async => right([]));
      when(() => storage.deleteAccessToken()).thenAnswer((_) async {});
      when(() => init.initializeApp()).thenAnswer(
        (_) async => AppInitializationResult(
          initialAuthState: AuthState.unauthenticated(),
          isOnline: true,
        ),
      );

      final notifier = AuthNotifier(
        repo,
        storage,
        cache,
        conn,
        queue,
        SynchronizationPipeline(),
        init,
        inactivityServiceFactory: (timeout, onTimeout) => InactivityService(
          timeout: timeout,
          onInactivityTimeout: onTimeout,
          clock: () => fakeNow,
        ),
      );
      addTearDown(notifier.dispose);
      await Future<void>.delayed(Duration.zero);

      notifier.state = AuthState.authenticated(
        user: _ownerUser,
        accessToken: 'jwt',
        isBiometricEnabled: true,
      );
      notifier.userActivityDetected();
      notifier.onAppPaused();

      fakeNow = fakeNow.add(const Duration(minutes: 31));
      await notifier.onAppResumed();

      expect(notifier.state.status, AuthStatus.sessionLocked);
      expect(notifier.state.accessToken, isEmpty);
      verifyNever(() => repo.refreshToken());
      verify(() => storage.deleteAccessToken()).called(1);

      // RoutePolicy redirects every route (incl. /dashboard and /login) to /lock
      for (final p in ['/dashboard', '/rooms', '/login', '/occupant']) {
        final d = RoutePolicy.evaluate(
          uri: Uri.parse(p),
          authState: notifier.state,
          permissionsAsync: const AsyncData(
            UserPermissionsSummary(userId: 10, role: 'Owner', isOwner: true),
          ),
          activeRole: RoleType.owner,
        );
        expect(d.kind, RouteAccessKind.redirect, reason: p);
        expect(d.redirectTo, '/lock', reason: p);
      }
      // `/lock` itself is allowed
      expect(
        RoutePolicy.evaluate(
          uri: Uri.parse('/lock'),
          authState: notifier.state,
          permissionsAsync: const AsyncData(null),
          activeRole: RoleType.owner,
        ).kind,
        RouteAccessKind.allow,
      );
    });

    testWidgets('SessionLockPage renders lock UI with biometric, password, and sign-out controls', (tester) async {
      final stubAuth = _StubAuthNotifier(
        const AuthState(
          status: AuthStatus.sessionLocked,
          user: _ownerUser,
          accessToken: '',
          isBiometricEnabled: true,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [authNotifierProvider.overrideWith((_) => stubAuth)],
          child: const MaterialApp(home: SessionLockPage()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('session_lock_title')), findsOneWidget);
      expect(find.byKey(const Key('session_lock_biometric_button')), findsOneWidget);
      expect(find.byKey(const Key('session_lock_show_password_button')), findsOneWidget);
      expect(find.byKey(const Key('session_lock_signout_button')), findsOneWidget);
      expect(find.text('sr***@dormin.app'), findsOneWidget);
    });
  });

  group('SEC-08: In-App KYC Viewer, Buffer Eviction & Temp File Cleanup', () {
    test('fetchKycDocumentBytes rejects non-HTTPS schemes', () async {
      await expectLater(
        fetchKycDocumentBytes('http://example.com/kyc.png'),
        throwsFormatException,
      );
      await expectLater(
        fetchKycDocumentBytes('file:///etc/passwd'),
        throwsFormatException,
      );
      await expectLater(
        fetchKycDocumentBytes('javascript:alert(1)'),
        throwsFormatException,
      );
    });

    testWidgets('SignedKycViewerSheet renders in-app only and zeroizes bytes on dispose', (tester) async {
      final mutableBytes = Uint8List.fromList(_samplePngBytes);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SignedKycViewerSheet(
              signedKyc: const SignedKycUrlDto(
                publicId: 'kyc/tenant_1.png',
                signedUrl: 'https://cdn.dormin.app/kyc/tenant_1.png?sig=abc',
                expiresInSeconds: 60,
              ),
              fetcher: (_) async => KycDocumentBytes(
                bytes: mutableBytes,
                isPdf: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byKey(const Key('kyc_viewer_content')), findsOneWidget);
      expect(find.text('Open Document in Secure Viewer'), findsNothing);

      // Unmount viewer -> must overwrite sensitive bytes with zeros
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      expect(mutableBytes.every((b) => b == 0), isTrue);
    });

    test('KycTempCleaner purges residual systemTemp/dormin_doc_proofs directory', () async {
      final dir = Directory(
        '${Directory.systemTemp.path}${Platform.pathSeparator}dormin_doc_proofs',
      );
      await dir.create(recursive: true);
      final tempProof = File('${dir.path}${Platform.pathSeparator}id_proof.jpg');
      await tempProof.writeAsBytes([1, 2, 3, 4]);
      expect(await tempProof.exists(), isTrue);

      await KycTempCleaner.purgeTempDocumentCache();
      expect(await dir.exists(), isFalse);
    });
  });

  group('SEC-09: Log Redaction', () {
    test('LogRedactor redacts headers case-insensitively, URI queries, JWTs, emails, Aadhaar, and phones', () {
      final headers = LogRedactor.redactHeaders({
        'authorization': 'Bearer eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxIn0.sig',
        'COOKIE': 'dormin_refresh=secret',
        'Set-Cookie': 'sid=xyz',
        'X-Api-Key': 'key_123',
        'Content-Type': 'application/json',
      });
      expect(headers['authorization'], LogRedactor.redacted);
      expect(headers['COOKIE'], LogRedactor.redacted);
      expect(headers['Set-Cookie'], LogRedactor.redacted);
      expect(headers['X-Api-Key'], LogRedactor.redacted);
      expect(headers['Content-Type'], 'application/json');

      final redactedUri = LogRedactor.redactUri(
        Uri.parse('https://api.dormin.app/api/v1/Occupant/stays/lookup?query=9876543210&publicId=kyc_55'),
      );
      expect(redactedUri, 'https://api.dormin.app/api/v1/Occupant/stays/lookup?[REDACTED]');
      expect(redactedUri.contains('9876543210'), isFalse);
      expect(redactedUri.contains('kyc_55'), isFalse);

      final redactedText = LogRedactor.redactText(
        'Failed for user@dormin.app phone +91 9876543210 aadhaar 2345 6700 1234 Bearer secretTok123',
      );
      expect(redactedText.contains('user@dormin.app'), isFalse);
      expect(redactedText.contains('9876543210'), isFalse);
      expect(redactedText.contains('2345 6700 1234'), isFalse);
      expect(redactedText.contains('secretTok123'), isFalse);

      final meta = LogRedactor.redactMetadata({
        'statusCode': 401,
        'email': 'owner@dormin.app',
        'signedUrl': 'https://s3.example.com/kyc?sig=abc',
        'error': 'Token eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxIn0.abc expired',
      });
      expect(meta['statusCode'], 401);
      expect(meta['email'], LogRedactor.redacted);
      expect(meta['signedUrl'], LogRedactor.redacted);
      expect((meta['error'] as String).contains('eyJhbGci'), isFalse);
    });
  });

  group('SEC-10: Core Validation Value Objects & Bounds', () {
    test('FormValidators enforces money, capacity, mobile, email, GSTIN, password, and length bounds', () {
      // Negative / NaN / excessive money rejected
      expect(FormValidators.money('-5000', label: 'Rent'), isNotNull);
      expect(FormValidators.money('NaN', label: 'Rent'), isNotNull);
      expect(FormValidators.money('Infinity', label: 'Rent'), isNotNull);
      expect(FormValidators.money('999999999', label: 'Rent'), isNotNull);
      expect(FormValidators.money('8500', label: 'Rent'), isNull);

      // Capacity bounds
      expect(
        FormValidators.integerInRange('0', label: 'Capacity', min: 1, max: 50),
        isNotNull,
      );
      expect(
        FormValidators.integerInRange('999999', label: 'Capacity', min: 1, max: 50),
        isNotNull,
      );
      expect(
        FormValidators.integerInRange('4', label: 'Capacity', min: 1, max: 50),
        isNull,
      );

      // Mobile, Email, GSTIN, PasswordStrength
      expect(FormValidators.mobile('abc'), isNotNull);
      expect(FormValidators.mobile('1234567890'), isNotNull);
      expect(FormValidators.mobile('+91 9876543210'), isNull);

      expect(FormValidators.email('@', required: true), isNotNull);
      expect(FormValidators.email('ops+pg@dormin.studio', required: true), isNull);

      expect(FormValidators.gstin('INVALID_GST'), isNotNull);
      expect(FormValidators.gstin('29ABCDE1234F1Z5'), isNull);

      expect(FormValidators.newPassword('11111111'), isNotNull);
      expect(FormValidators.newPassword('DormIn@2026!'), isNull);

      // Unicode-safe name with length cap
      expect(FormValidators.fullName('ശ്രീദേവ് നായർ'), isNull);
      expect(FormValidators.fullName('A' * 100), isNotNull);
    });

    test('LoginFormNotifier.resetPassword rejects weak password 11111111 via PasswordStrength', () async {
      final repo = _MockAuthRepository();
      final stubAuth = _StubAuthNotifier(AuthState.unauthenticated());
      final form = LoginFormNotifier(repo, stubAuth);
      form.emailChanged('owner@dormin.app');

      final ok = await form.resetPassword(
        otpCode: '123456',
        newPassword: '11111111',
      );
      expect(ok, isFalse);
      expect(form.state.errorMessage, isNotNull);
      verifyNever(
        () => repo.resetPassword(
          email: any(named: 'email'),
          otpCode: any(named: 'otpCode'),
          newPassword: any(named: 'newPassword'),
        ),
      );
    });
  });
}
