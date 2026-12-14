import 'package:admin_app/core/application/app_initialization_service.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/network/request_queue/prioritized_offline_request_queue.dart';
import 'package:admin_app/core/storage/encrypted_workspace_cache.dart';
import 'package:admin_app/core/storage/secure_credential_storage.dart';
import 'package:admin_app/core/sync/synchronization_pipeline.dart';
import 'package:admin_app/features/authentication/application/auth_notifier.dart';
import 'package:admin_app/features/authentication/application/auth_state.dart';
import 'package:admin_app/features/authentication/domain/entities/biometric_status.dart';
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
  late AuthNotifier notifier;

  setUp(() {
    mockRepo = MockAuthRepository();
    mockStorage = MockSecureCredentialStorage();
    mockCache = MockEncryptedWorkspaceCache();
    mockConnectivity = MockConnectivityService();
    mockQueue = MockPrioritizedOfflineQueue();
    mockInitService = MockAppInitializationService();
    pipeline = SynchronizationPipeline();

    when(() => mockStorage.getRefreshToken()).thenAnswer((_) async => null);
    when(() => mockStorage.setBiometricEnabled(any())).thenAnswer((_) async {});
    when(() => mockCache.getWorkspaceData()).thenAnswer((_) async => null);
    when(() => mockQueue.clearQueue()).thenAnswer((_) async {});
    when(
      () => mockConnectivity.hasInternetConnection(),
    ).thenAnswer((_) async => true);
    when(
      () => mockConnectivity.onConnectivityChanged,
    ).thenAnswer((_) => const Stream<ConnectivityStatus>.empty());
    when(() => mockRepo.isBiometricEnabled()).thenAnswer((_) async => true);
    when(
      () => mockRepo.checkBiometricAvailability(),
    ).thenAnswer((_) async => right(BiometricAvailability.available));
    when(
      () => mockRepo.getAvailableBiometricTypes(),
    ).thenAnswer((_) async => right([]));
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

    notifier = AuthNotifier(
      mockRepo,
      mockStorage,
      mockCache,
      mockConnectivity,
      mockQueue,
      pipeline,
      mockInitService,
    );
  });

  group('AuthNotifier Unit Tests', () {
    test(
      'checkAuthStatus sets authenticated and loads live biometric capability',
      () async {
        when(() => mockInitService.initializeApp()).thenAnswer(
          (_) async => const AppInitializationResult(
            initialAuthState: AuthState(
              status: AuthStatus.authenticated,
              user: UserModel(
                userId: 1,
                fullName: 'Admin User',
                email: 'admin@dormin.com',
                role: 'Admin',
                propertyType: 'Hotel',
                propertyId: 2,
                isAdmin: true,
                isStaff: false,
                isSuperSuperAdmin: false,
                isSuperAdmin: false,
                subscriptionStatus: true,
                subscriptionExpiry: false,
              ),
              accessToken: 'valid_access_token',
              isBiometricEnabled: true,
            ),
            isOnline: true,
          ),
        );

        await notifier.checkAuthStatus();

        expect(notifier.state.status, equals(AuthStatus.authenticated));
        expect(notifier.state.isBiometricEnabled, isTrue);
        expect(
          notifier.state.biometricAvailability,
          equals(BiometricAvailability.available),
        );
      },
    );

    test(
      'inactivity timeout triggers handleSessionExpired and transitions to sessionExpired',
      () async {
        when(() => mockStorage.clearAll()).thenAnswer((_) async {});
        when(() => mockCache.clearCache()).thenAnswer((_) async {});
        await Future<void>.delayed(Duration.zero);

        notifier.state = const AuthState(
          status: AuthStatus.authenticated,
          user: UserModel(
            userId: 1,
            fullName: 'Admin',
            email: 'admin@dormin.com',
            role: 'Admin',
            propertyType: 'Hotel',
            propertyId: 2,
            isAdmin: true,
            isStaff: false,
            isSuperSuperAdmin: false,
            isSuperAdmin: false,
            subscriptionStatus: true,
            subscriptionExpiry: false,
          ),
          accessToken: 'valid_token',
        );

        notifier.setInactivityTimeout(const Duration(milliseconds: 50));

        await Future.delayed(const Duration(milliseconds: 80));

        expect(notifier.state.status, equals(AuthStatus.sessionExpired));
        verify(() => mockStorage.clearAll()).called(1);
      },
    );

    test(
      'userActivityDetected resets inactivity timer and delays session expiration',
      () async {
        when(() => mockStorage.clearAll()).thenAnswer((_) async {});
        when(() => mockCache.clearCache()).thenAnswer((_) async {});
        await Future<void>.delayed(Duration.zero);

        notifier.state = const AuthState(
          status: AuthStatus.authenticated,
          user: UserModel.empty(),
          accessToken: 'token',
        );

        notifier.setInactivityTimeout(const Duration(milliseconds: 100));

        await Future.delayed(const Duration(milliseconds: 60));
        notifier.userActivityDetected();

        await Future.delayed(const Duration(milliseconds: 60));
        expect(notifier.state.status, equals(AuthStatus.authenticated));

        await Future.delayed(const Duration(milliseconds: 60));
        expect(notifier.state.status, equals(AuthStatus.sessionExpired));
      },
    );

    test(
      'logout updates state to unauthenticated and disposes session',
      () async {
        when(() => mockRepo.logout()).thenAnswer((_) async => right(unit));
        when(() => mockCache.clearCache()).thenAnswer((_) async {});
        when(() => mockQueue.clearQueue()).thenAnswer((_) async {});

        await notifier.logout();

        expect(notifier.state.status, equals(AuthStatus.unauthenticated));
      },
    );
  });
}
