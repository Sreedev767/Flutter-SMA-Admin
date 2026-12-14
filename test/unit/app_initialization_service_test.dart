import 'package:admin_app/core/application/app_initialization_service.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/storage/encrypted_workspace_cache.dart';
import 'package:admin_app/core/storage/secure_credential_storage.dart';
import 'package:admin_app/core/sync/synchronization_pipeline.dart';
import 'package:admin_app/features/authentication/application/auth_state.dart';
import 'package:admin_app/features/authentication/domain/entities/auth_token.dart';
import 'package:admin_app/features/authentication/domain/failures/auth_failure.dart';
import 'package:admin_app/features/authentication/domain/repositories/i_auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockSecureCredentialStorage extends Mock
    implements ISecureCredentialStorage {}

class MockEncryptedWorkspaceCache extends Mock
    implements IEncryptedWorkspaceCache {}

class MockConnectivityService extends Mock implements IConnectivityService {}

class MockAuthRepository extends Mock implements IAuthRepository {}

void main() {
  late MockSecureCredentialStorage mockStorage;
  late MockEncryptedWorkspaceCache mockCache;
  late MockConnectivityService mockConnectivity;
  late MockAuthRepository mockRepo;
  late SynchronizationPipeline pipeline;
  late AppInitializationService service;

  setUp(() {
    mockStorage = MockSecureCredentialStorage();
    mockCache = MockEncryptedWorkspaceCache();
    mockConnectivity = MockConnectivityService();
    mockRepo = MockAuthRepository();
    pipeline = SynchronizationPipeline();

    when(() => mockStorage.getAccessToken()).thenAnswer((_) async => null);
    when(() => mockCache.getWorkspaceData()).thenAnswer((_) async => null);

    service = AppInitializationService(
      secureStorage: mockStorage,
      workspaceCache: mockCache,
      connectivityService: mockConnectivity,
      authRepository: mockRepo,
      syncPipeline: pipeline,
    );
  });

  group('AppInitializationService Unit Tests', () {
    test(
      'returns waitingForInternet when offline with stored refresh token',
      () async {
        when(
          () => mockStorage.getRefreshToken(),
        ).thenAnswer((_) async => 'stored_refresh');
        when(
          () => mockRepo.isBiometricEnabled(),
        ).thenAnswer((_) async => false);
        when(
          () => mockConnectivity.hasInternetConnection(),
        ).thenAnswer((_) async => false);

        final result = await service.initializeApp();

        expect(
          result.initialAuthState.status,
          equals(AuthStatus.waitingForInternet),
        );
        expect(result.isOnline, isFalse);
      },
    );

    test('returns unauthenticated when no refresh token stored', () async {
      when(() => mockStorage.getRefreshToken()).thenAnswer((_) async => null);
      when(() => mockRepo.isBiometricEnabled()).thenAnswer((_) async => false);
      when(
        () => mockConnectivity.hasInternetConnection(),
      ).thenAnswer((_) async => true);

      final result = await service.initializeApp();

      expect(
        result.initialAuthState.status,
        equals(AuthStatus.unauthenticated),
      );
    });

    test(
      'returns awaitingBiometric when biometric lock is enabled with stored refresh token',
      () async {
        when(
          () => mockStorage.getRefreshToken(),
        ).thenAnswer((_) async => 'stored_refresh');
        when(() => mockRepo.isBiometricEnabled()).thenAnswer((_) async => true);
        when(
          () => mockConnectivity.hasInternetConnection(),
        ).thenAnswer((_) async => true);

        final result = await service.initializeApp();

        expect(
          result.initialAuthState.status,
          equals(AuthStatus.awaitingBiometric),
        );
        expect(result.initialAuthState.isBiometricEnabled, isTrue);
      },
    );

    test(
      'rotates refresh token and returns authenticated when biometric is disabled',
      () async {
        when(
          () => mockStorage.getRefreshToken(),
        ).thenAnswer((_) async => 'stored_refresh');
        when(
          () => mockRepo.isBiometricEnabled(),
        ).thenAnswer((_) async => false);
        when(
          () => mockConnectivity.hasInternetConnection(),
        ).thenAnswer((_) async => true);
        when(() => mockRepo.refreshToken()).thenAnswer(
          (_) async => right(
            const AuthToken(
              accessToken: 'valid_access_token',
              refreshToken: 'rotated_refresh_token',
            ),
          ),
        );

        final result = await service.initializeApp();

        expect(
          result.initialAuthState.status,
          equals(AuthStatus.authenticated),
        );
        expect(result.initialAuthState.isBiometricEnabled, isFalse);
        expect(
          result.initialAuthState.accessToken,
          equals('valid_access_token'),
        );
      },
    );

    test('returns sessionExpired when token refresh fails with 401', () async {
      when(
        () => mockStorage.getRefreshToken(),
      ).thenAnswer((_) async => 'expired_refresh');
      when(() => mockRepo.isBiometricEnabled()).thenAnswer((_) async => false);
      when(
        () => mockConnectivity.hasInternetConnection(),
      ).thenAnswer((_) async => true);
      when(
        () => mockRepo.refreshToken(),
      ).thenAnswer((_) async => left(const ServerFailure('401 Unauthorized')));

      final result = await service.initializeApp();

      expect(result.initialAuthState.status, equals(AuthStatus.sessionExpired));
    });
  });
}
