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
    final refreshToken = await secureStorage.getRefreshToken();
    final accessToken = await secureStorage.getAccessToken();
    final isOnline = await connectivityService.hasInternetConnection();
    final isBiometricEnabled = await authRepository.isBiometricEnabled();

    final hasSessionToken =
        (refreshToken != null && refreshToken.isNotEmpty) ||
        (accessToken != null && accessToken.isNotEmpty);

    if (!hasSessionToken) {
      return AppInitializationResult(
        initialAuthState: AuthState.unauthenticated(),
        isOnline: isOnline,
      );
    }

    final cachedData = await workspaceCache.getWorkspaceData();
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
