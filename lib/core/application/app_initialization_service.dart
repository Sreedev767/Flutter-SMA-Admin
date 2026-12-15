import '../storage/encrypted_workspace_cache.dart';
import '../connectivity/i_connectivity_service.dart';
import '../storage/secure_credential_storage.dart';
import '../sync/synchronization_pipeline.dart';
import '../../features/authentication/domain/repositories/i_auth_repository.dart';
import '../../features/authentication/domain/entities/user_model.dart';
import '../../features/authentication/application/auth_state.dart';

class AppInitializationResult {
  final AuthState initialAuthState;
  final bool isOnline;

  const AppInitializationResult({
    required this.initialAuthState,
    required this.isOnline,
  });
}

class AppInitializationService {
  final ISecureCredentialStorage secureStorage;
  final IEncryptedWorkspaceCache workspaceCache;
  final IConnectivityService connectivityService;
  final IAuthRepository authRepository;
  final SynchronizationPipeline syncPipeline;

  AppInitializationService({
    required this.secureStorage,
    required this.workspaceCache,
    required this.connectivityService,
    required this.authRepository,
    required this.syncPipeline,
  });

  Future<AppInitializationResult> initializeApp() async {
    // P0-2: Run all independent local storage & connectivity probes in parallel
    // instead of serial awaits while preserving exact Phase 0.5 security order.
    final refreshTokenFuture = secureStorage.getRefreshToken();
    final accessTokenFuture = secureStorage.getAccessToken();
    final isOnlineFuture = connectivityService.hasInternetConnection();
    final biometricFuture = authRepository.isBiometricEnabled();
    final cachedDataFuture = workspaceCache.getWorkspaceData();

    final results = await Future.wait<Object?>([
      refreshTokenFuture,
      accessTokenFuture,
      isOnlineFuture,
      biometricFuture,
      cachedDataFuture,
    ]);

    final refreshToken = results[0] as String?;
    final accessToken = results[1] as String?;
    final isOnline = results[2] as bool;
    final isBiometricEnabled = results[3] as bool;
    final cachedData = results[4] as Map<String, dynamic>?;

    final hasSessionToken =
        (refreshToken != null && refreshToken.isNotEmpty) ||
        (accessToken != null && accessToken.isNotEmpty);

    if (!hasSessionToken) {
      return AppInitializationResult(
        initialAuthState: AuthState.unauthenticated(),
        isOnline: isOnline,
      );
    }

    UserModel cachedUser = const UserModel.empty();
    if (cachedData != null && cachedData['user'] is Map) {
      cachedUser = UserModel.fromJson(
        Map<String, dynamic>.from(cachedData['user'] as Map),
      );
    }

    if (!isOnline) {
      return AppInitializationResult(
        initialAuthState: AuthState.waitingForInternet(),
        isOnline: false,
      );
    }

    if (isBiometricEnabled &&
        refreshToken != null &&
        refreshToken.isNotEmpty) {
      return AppInitializationResult(
        initialAuthState: AuthState(
          status: AuthStatus.awaitingBiometric,
          user: cachedUser,
          accessToken: accessToken ?? '',
          isBiometricEnabled: true,
        ),
        isOnline: isOnline,
      );
    }

    final refreshRes = await authRepository.refreshToken();

    return refreshRes.fold(
      (failure) {
        return AppInitializationResult(
          initialAuthState: AuthState.sessionExpired(),
          isOnline: isOnline,
        );
      },
      (authToken) async {
        return AppInitializationResult(
          initialAuthState: AuthState.authenticated(
            user: cachedUser,
            accessToken: authToken.accessToken,
            isBiometricEnabled: isBiometricEnabled,
          ),
          isOnline: isOnline,
        );
      },
    );
  }
}
