import 'package:admin_app/core/logging/security_audit_logger.dart';
import 'package:admin_app/core/storage/encrypted_workspace_cache.dart';
import 'package:admin_app/core/storage/secure_credential_storage.dart';
import 'package:admin_app/features/authentication/domain/entities/auth_token.dart';
import 'package:admin_app/features/authentication/domain/failures/auth_failure.dart';
import 'package:admin_app/features/authentication/domain/services/i_biometric_service.dart';
import 'package:admin_app/features/authentication/infrastructure/datasources/auth_remote_data_source.dart';
import 'package:admin_app/features/authentication/infrastructure/dtos/login_response_dto.dart';
import 'package:admin_app/features/authentication/infrastructure/dtos/user_dto.dart';
import 'package:admin_app/features/authentication/infrastructure/repositories/auth_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRemoteDataSource extends Mock implements IAuthRemoteDataSource {}

class MockSecureCredentialStorage extends Mock
    implements ISecureCredentialStorage {}

class MockBiometricService extends Mock implements IBiometricService {}

class MockSecurityAuditLogger extends Mock implements ISecurityAuditLogger {}

class MockEncryptedWorkspaceCache extends Mock
    implements IEncryptedWorkspaceCache {}

void main() {
  late MockAuthRemoteDataSource mockRemote;
  late MockSecureCredentialStorage mockStorage;
  late MockBiometricService mockBioService;
  late MockSecurityAuditLogger mockLogger;
  late MockEncryptedWorkspaceCache mockCache;
  late AuthRepositoryImpl repository;

  setUp(() {
    mockRemote = MockAuthRemoteDataSource();
    mockStorage = MockSecureCredentialStorage();
    mockBioService = MockBiometricService();
    mockLogger = MockSecurityAuditLogger();
    mockCache = MockEncryptedWorkspaceCache();

    when(() => mockCache.saveWorkspaceData(any())).thenAnswer((_) async {});
    when(() => mockCache.clearCache()).thenAnswer((_) async {});
    when(() => mockCache.getWorkspaceData()).thenAnswer((_) async => null);

    repository = AuthRepositoryImpl(
      remoteDataSource: mockRemote,
      secureStorage: mockStorage,
      biometricService: mockBioService,
      workspaceCache: mockCache,
      auditLogger: mockLogger,
    );
  });

  group('AuthRepositoryImpl Unit Tests', () {
    test(
      'login saves separate accessToken and refreshToken from backend response',
      () async {
        const dto = LoginResponseDto(
          rowNo: 1,
          responseModel: UserDto(
            userId: 1,
            fullName: 'Test User',
            email: 'test@example.com',
            role: 'Admin',
            propertyType: 'Hotel',
            propertyId: 1,
            isAdmin: true,
            isStaff: false,
            isSuperSuperAdmin: false,
            isSuperAdmin: false,
            subscriptionStatus: true,
            subscriptionExpiry: false,
          ),
          accessToken: 'access123',
          refreshToken: 'refresh456',
        );

        when(
          () => mockRemote.login(
            email: 'test@example.com',
            password: 'password123',
          ),
        ).thenAnswer((_) async => dto);
        when(
          () => mockStorage.saveAccessToken('access123'),
        ).thenAnswer((_) async {});
        when(
          () => mockStorage.saveRefreshToken('refresh456'),
        ).thenAnswer((_) async {});

        final result = await repository.login(
          email: 'test@example.com',
          password: 'password123',
        );

        expect(result.isRight(), isTrue);
        verify(() => mockStorage.saveAccessToken('access123')).called(1);
        verify(() => mockStorage.saveRefreshToken('refresh456')).called(1);
        verify(() => mockLogger.logEvent('LOGIN_SUCCESS')).called(1);
      },
    );

    test(
      'enableBiometrics runs biometric verification and sets biometric_enabled to true on success',
      () async {
        when(
          () => mockBioService.authenticate(
            localizedReason: any(named: 'localizedReason'),
          ),
        ).thenAnswer((_) async => right(true));
        when(
          () => mockStorage.setBiometricEnabled(true),
        ).thenAnswer((_) async {});

        final result = await repository.enableBiometrics();

        expect(result.isRight(), isTrue);
        verify(() => mockStorage.setBiometricEnabled(true)).called(1);
        verify(() => mockLogger.logEvent('BIOMETRIC_ENABLED')).called(1);
      },
    );

    test(
      'authenticateWithBiometrics unlocks session, rotates refreshToken, and returns new AuthToken',
      () async {
        when(
          () => mockStorage.isBiometricEnabled(),
        ).thenAnswer((_) async => true);
        when(
          () => mockBioService.authenticate(
            localizedReason: any(named: 'localizedReason'),
          ),
        ).thenAnswer((_) async => right(true));
        when(
          () => mockStorage.getRefreshToken(),
        ).thenAnswer((_) async => 'refresh123');
        when(() => mockRemote.refreshToken()).thenAnswer(
          (_) async => const AuthToken(
            accessToken: 'newAccess123',
            refreshToken: 'newRefresh456',
          ),
        );
        when(
          () => mockStorage.saveAccessToken('newAccess123'),
        ).thenAnswer((_) async {});
        when(
          () => mockStorage.saveRefreshToken('newRefresh456'),
        ).thenAnswer((_) async {});

        final result = await repository.authenticateWithBiometrics();

        expect(result.isRight(), isTrue);
        result.fold(
          (_) => fail('Should succeed'),
          (token) {
            expect(token.accessToken, equals('newAccess123'));
            expect(token.refreshToken, equals('newRefresh456'));
          },
        );
        verify(() => mockStorage.saveAccessToken('newAccess123')).called(1);
        verify(() => mockStorage.saveRefreshToken('newRefresh456')).called(1);
      },
    );

    test(
      'refreshToken saves rotated accessToken and refreshToken in secure storage',
      () async {
        when(() => mockRemote.refreshToken()).thenAnswer(
          (_) async => const AuthToken(
            accessToken: 'refreshedToken789',
            refreshToken: 'rotatedRefresh999',
          ),
        );
        when(
          () => mockStorage.saveAccessToken('refreshedToken789'),
        ).thenAnswer((_) async {});
        when(
          () => mockStorage.saveRefreshToken('rotatedRefresh999'),
        ).thenAnswer((_) async {});

        final result = await repository.refreshToken();

        expect(result.isRight(), isTrue);
        result.fold(
          (_) => fail('Should succeed'),
          (token) {
            expect(token.accessToken, equals('refreshedToken789'));
            expect(token.refreshToken, equals('rotatedRefresh999'));
          },
        );
        verify(
          () => mockStorage.saveAccessToken('refreshedToken789'),
        ).called(1);
        verify(
          () => mockStorage.saveRefreshToken('rotatedRefresh999'),
        ).called(1);
      },
    );

    test(
      'refreshToken returns SessionExpiredFailure and clears storage on HTTP 401',
      () async {
        when(() => mockRemote.refreshToken()).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: '/api/Auth/refresh'),
            response: Response(
              requestOptions: RequestOptions(path: '/api/Auth/refresh'),
              statusCode: 401,
            ),
          ),
        );
        when(() => mockStorage.clearAll()).thenAnswer((_) async {});

        final result = await repository.refreshToken();

        expect(result.isLeft(), isTrue);
        result.fold(
          (failure) => expect(failure, isA<SessionExpiredFailure>()),
          (_) => fail('Should fail with SessionExpiredFailure'),
        );
        verify(() => mockStorage.clearAll()).called(1);
        verify(() => mockCache.clearCache()).called(1);
      },
    );

    test('logout clears secure storage and logs audit event', () async {
      when(() => mockRemote.logout()).thenAnswer((_) async {});
      when(() => mockStorage.clearAll()).thenAnswer((_) async {});

      final result = await repository.logout();

      expect(result.isRight(), isTrue);
      verify(() => mockStorage.clearAll()).called(1);
      verify(() => mockLogger.logEvent('LOGOUT')).called(1);
    });
  });
}
