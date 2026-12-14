import 'package:admin_app/core/application/app_initialization_service.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/network/request_queue/prioritized_offline_request_queue.dart';
import 'package:admin_app/core/storage/encrypted_workspace_cache.dart';
import 'package:admin_app/core/storage/secure_credential_storage.dart';
import 'package:admin_app/core/sync/synchronization_pipeline.dart';
import 'package:admin_app/features/authentication/application/auth_notifier.dart';
import 'package:admin_app/features/authentication/application/auth_state.dart';
import 'package:admin_app/features/authentication/domain/entities/auth_token.dart';
import 'package:admin_app/features/authentication/domain/entities/biometric_status.dart';
import 'package:admin_app/features/authentication/domain/entities/login_response.dart';
import 'package:admin_app/features/authentication/domain/entities/user_model.dart';
import 'package:admin_app/features/authentication/domain/repositories/i_auth_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements IAuthRepository {}

class MockSecureCredentialStorage extends Mock
    implements ISecureCredentialStorage {}

class MockEncryptedWorkspaceCache extends Mock
    implements IEncryptedWorkspaceCache {}

class MockConnectivityService extends Mock implements IConnectivityService {}

class MockPrioritizedOfflineQueue extends Mock
    implements IPrioritizedOfflineRequestQueue {}

class MockAppInitializationService extends Mock
    implements AppInitializationService {}

void main() {
  late MockAuthRepository mockRepo;
  late MockSecureCredentialStorage mockStorage;
  late MockEncryptedWorkspaceCache mockCache;
  late MockConnectivityService mockConnectivity;
  late MockPrioritizedOfflineQueue mockQueue;
  late MockAppInitializationService mockInitService;
  late SynchronizationPipeline pipeline;

  setUp(() {
    mockRepo = MockAuthRepository();
    mockStorage = MockSecureCredentialStorage();
    mockCache = MockEncryptedWorkspaceCache();
    mockConnectivity = MockConnectivityService();
    mockQueue = MockPrioritizedOfflineQueue();
    mockInitService = MockAppInitializationService();
    pipeline = SynchronizationPipeline();

    when(() => mockStorage.getAccessToken()).thenAnswer((_) async => null);
    when(() => mockStorage.getRefreshToken()).thenAnswer((_) async => null);
    when(() => mockStorage.setBiometricEnabled(any())).thenAnswer((_) async {});
    when(() => mockCache.getWorkspaceData()).thenAnswer((_) async => null);
    when(
      () => mockConnectivity.hasInternetConnection(),
    ).thenAnswer((_) async => true);
    when(
      () => mockConnectivity.onConnectivityChanged,
    ).thenAnswer((_) => const Stream<ConnectivityStatus>.empty());
    when(() => mockInitService.initializeApp()).thenAnswer(
      (_) async => const AppInitializationResult(
        initialAuthState: AuthState(
          status: AuthStatus.unauthenticated,
          user: UserModel.empty(),
          accessToken: '',
        ),
        isOnline: true,
      ),
    );
  });

  group('Live Biometric Lock & Session Unlock Flow', () {
    test(
      'Initial login -> Enable biometrics -> Restart pauses in awaitingBiometric -> Biometric unlock rotates token',
      () async {
        const user = UserModel(
          userId: 1,
          fullName: 'Admin User',
          email: 'admin@dormin.com',
          role: 'Admin',
          propertyType: 'Hotel',
          propertyId: 4,
          isAdmin: true,
          isStaff: false,
          isSuperSuperAdmin: false,
          isSuperAdmin: false,
          subscriptionStatus: true,
          subscriptionExpiry: false,
        );

        const loginRes = LoginResponse(
          rowNo: 1,
          user: user,
          accessToken: 'initial_access_token',
          refreshToken: 'initial_refresh_token',
        );
        when(
          () => mockRepo.login(
            email: 'admin@dormin.com',
            password: 'secret_password',
          ),
        ).thenAnswer((_) async => right(loginRes));
        when(
          () => mockRepo.isBiometricEnabled(),
        ).thenAnswer((_) async => false);
        when(
          () => mockRepo.checkBiometricAvailability(),
        ).thenAnswer((_) async => right(BiometricAvailability.disabled));
        when(
          () => mockRepo.getAvailableBiometricTypes(),
        ).thenAnswer((_) async => right([]));
        when(
          () => mockRepo.enableBiometrics(),
        ).thenAnswer((_) async => right(true));

        final notifier = AuthNotifier(
          mockRepo,
          mockStorage,
          mockCache,
          mockConnectivity,
          mockQueue,
          pipeline,
          mockInitService,
        );

        await notifier.login(
          email: 'admin@dormin.com',
          password: 'secret_password',
        );
        expect(notifier.state.status, equals(AuthStatus.authenticated));

        final enabled = await notifier.enableBiometrics();
        expect(enabled, isTrue);
        expect(notifier.state.isBiometricEnabled, isTrue);

        // On next app restart, real AppInitializationService pauses in awaitingBiometric
        final realInitService = AppInitializationService(
          secureStorage: mockStorage,
          workspaceCache: mockCache,
          connectivityService: mockConnectivity,
          authRepository: mockRepo,
          syncPipeline: pipeline,
        );

        when(
          () => mockStorage.getAccessToken(),
        ).thenAnswer((_) async => 'initial_access_token');
        when(
          () => mockStorage.getRefreshToken(),
        ).thenAnswer((_) async => 'initial_refresh_token');
        when(
          () => mockRepo.isBiometricEnabled(),
        ).thenAnswer((_) async => true);

        final initResult = await realInitService.initializeApp();
        expect(
          initResult.initialAuthState.status,
          equals(AuthStatus.awaitingBiometric),
        );
        expect(initResult.initialAuthState.isBiometricEnabled, isTrue);

        // Unlocking with biometrics rotates the refresh token and authenticates
        when(() => mockRepo.authenticateWithBiometrics()).thenAnswer(
          (_) async => right(
            const AuthToken(
              accessToken: 'refreshed_access_token',
              refreshToken: 'rotated_refresh_token',
            ),
          ),
        );
        notifier.state = initResult.initialAuthState;
        await notifier.authenticateBiometricSession();

        expect(notifier.state.status, equals(AuthStatus.authenticated));
        expect(notifier.state.accessToken, equals('refreshed_access_token'));
      },
    );
  });
}
