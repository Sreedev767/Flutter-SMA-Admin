import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/application/app_initialization_service.dart';
import '../../../core/connectivity/connectivity_notifier.dart';
import '../../../core/connectivity/connectivity_status.dart';
import '../../../core/connectivity/i_connectivity_service.dart';
import '../../../core/lifecycle/app_lifecycle_service.dart';
import '../../../core/logging/security_audit_logger.dart';
import '../../../core/network/auth_interceptor.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/request_queue/prioritized_offline_request_queue.dart';
import '../../../core/network/sp_result_parser.dart';
import '../../../core/security/inactivity_service.dart';
import '../../../core/security/jwt_decoder_util.dart';
import '../../../core/security/kyc_temp_cleaner.dart';
import '../../dashboard/infrastructure/cache/dashboard_snapshot_cache.dart';
import '../../../core/security/permissions/permissions_provider.dart';
import '../../../core/storage/encrypted_workspace_cache.dart';
import '../../../core/storage/secure_credential_storage.dart';
import '../../../core/sync/synchronization_pipeline.dart';
import '../domain/entities/biometric_status.dart';
import '../domain/failures/auth_failure.dart';
import '../domain/repositories/i_auth_repository.dart';
import '../domain/services/i_biometric_service.dart';
import '../infrastructure/datasources/auth_remote_data_source.dart';
import '../infrastructure/repositories/auth_repository_impl.dart';
import '../infrastructure/services/biometric_service_impl.dart';
import 'auth_state.dart';

final secureCredentialStorageProvider = Provider<ISecureCredentialStorage>((
  ref,
) {
  return SecureCredentialStorage();
});

final encryptedWorkspaceCacheProvider = Provider<IEncryptedWorkspaceCache>((
  ref,
) {
  return EncryptedWorkspaceCache();
});

final biometricServiceProvider = Provider<IBiometricService>((ref) {
  return BiometricServiceImpl();
});

final securityAuditLoggerProvider = Provider<ISecurityAuditLogger>((ref) {
  return const SecurityAuditLogger();
});

final prioritizedOfflineQueueProvider =
    Provider<IPrioritizedOfflineRequestQueue>((ref) {
      return PrioritizedOfflineRequestQueue();
    });

final synchronizationPipelineProvider = Provider<SynchronizationPipeline>((
  ref,
) {
  return SynchronizationPipeline();
});

final appInitializationServiceProvider = Provider<AppInitializationService>((
  ref,
) {
  final storage = ref.watch(secureCredentialStorageProvider);
  final workspaceCache = ref.watch(encryptedWorkspaceCacheProvider);
  final connectivityService = ref.watch(connectivityServiceProvider);
  final authRepository = ref.watch(authRepositoryProvider);
  final syncPipeline = ref.watch(synchronizationPipelineProvider);

  return AppInitializationService(
    secureStorage: storage,
    workspaceCache: workspaceCache,
    connectivityService: connectivityService,
    authRepository: authRepository,
    syncPipeline: syncPipeline,
  );
});

final Provider<Dio> dioProvider = Provider<Dio>((ref) {
  final storage = ref.watch(secureCredentialStorageProvider);
  return DioClient.createDio(
    storage,
    interceptor: AuthInterceptor(
      credentialStorage: storage,
      dio: Dio(
        BaseOptions(
          baseUrl: DioClient.defaultBaseUrl,
          connectTimeout: const Duration(seconds: 45),
          receiveTimeout: const Duration(seconds: 45),
        ),
      ),
      refreshTokenCallback: () async {
        final repo = ref.read(authRepositoryProvider);
        final res = await repo.refreshToken();
        return res.fold((_) => null, (token) => token.accessToken);
      },
      onAuthFailed: () {
        ref.read(authNotifierProvider.notifier).handleSessionExpired();
      },
      onMaintenance: () {
        ref.read(authNotifierProvider.notifier).handleMaintenanceMode();
      },
      onNetworkOffline: () {
        ref.read(authNotifierProvider.notifier).handleNetworkOffline();
      },
    ),
  );
});

final Provider<IAuthRemoteDataSource> authRemoteDataSourceProvider =
    Provider<IAuthRemoteDataSource>((ref) {
      final dio = ref.watch(dioProvider);
      final storage = ref.watch(secureCredentialStorageProvider);
      return AuthRemoteDataSource(dio: dio, secureStorage: storage);
    });

final Provider<IAuthRepository> authRepositoryProvider =
    Provider<IAuthRepository>((ref) {
      final remote = ref.watch(authRemoteDataSourceProvider);
      final storage = ref.watch(secureCredentialStorageProvider);
      final biometricService = ref.watch(biometricServiceProvider);
      final auditLogger = ref.watch(securityAuditLoggerProvider);
      final workspaceCache = ref.watch(encryptedWorkspaceCacheProvider);
      return AuthRepositoryImpl(
        remoteDataSource: remote,
        secureStorage: storage,
        biometricService: biometricService,
        auditLogger: auditLogger,
        workspaceCache: workspaceCache,
      );
    });

class AuthNotifier extends StateNotifier<AuthState>
    implements AppLifecycleHandler {
  final IAuthRepository _authRepository;
  final ISecureCredentialStorage _secureStorage;
  final IEncryptedWorkspaceCache _workspaceCache;
  final IConnectivityService _connectivityService;
  final IPrioritizedOfflineRequestQueue _offlineQueue;
  final SynchronizationPipeline _syncPipeline;
  final AppInitializationService _initService;
  final Future<void> Function(int? userPropertyId)? onPostLoginHydrate;
  final Future<bool> Function(QueuedRequest request)? offlineRequestExecutor;
  final Future<bool> Function()? onRefreshPermissions;

  /// Optional factory so tests can inject an [InactivityService] with a fake
  /// clock (`SEC-11`). Production always uses the default 30-minute service.
  final InactivityService Function(
    Duration timeout,
    InactivityCallback onTimeout,
  )?
  inactivityServiceFactory;
  InactivityService? _inactivityService;
  Future<void>? _pendingTimeoutFuture;
  StreamSubscription<ConnectivityStatus>? _connectivitySub;

  AuthNotifier(
    this._authRepository,
    this._secureStorage,
    this._workspaceCache,
    this._connectivityService,
    this._offlineQueue,
    this._syncPipeline,
    this._initService, {
    this.onPostLoginHydrate,
    this.offlineRequestExecutor,
    this.onRefreshPermissions,
    this.inactivityServiceFactory,
  }) : super(AuthState.initial()) {
    _initInactivityService();
    _initConnectivityListener();
    checkAuthStatus();
  }

  void _initInactivityService([Duration? timeout]) {
    _inactivityService?.dispose();
    final effectiveTimeout = timeout ?? const Duration(minutes: 30);
    void onTimeout() {
      if (state.isAuthenticated) {
        // With biometrics enabled the session is LOCKED (refresh token kept,
        // in-memory access token dropped) so the user can unlock with a
        // biometric prompt; otherwise the session is fully expired (`SEC-11`).
        _pendingTimeoutFuture = state.isBiometricEnabled
            ? lockSession()
            : handleSessionExpired();
      }
    }

    final factory = inactivityServiceFactory;
    _inactivityService = factory != null
        ? factory(effectiveTimeout, onTimeout)
        : InactivityService(
            timeout: effectiveTimeout,
            onInactivityTimeout: onTimeout,
          );
  }

  void setInactivityTimeout(Duration timeout) {
    _initInactivityService(timeout);
  }

  void _initConnectivityListener() {
    _connectivitySub = _connectivityService.onConnectivityChanged.listen((
      status,
    ) {
      if (status == ConnectivityStatus.online ||
          status == ConnectivityStatus.restored) {
        if (state.status == AuthStatus.waitingForInternet) {
          state = AuthState.authenticated(
            user: state.user,
            accessToken: state.accessToken,
            isBiometricEnabled: state.isBiometricEnabled,
          );
        }
      }
    });
  }

  void userActivityDetected() {
    _inactivityService?.userActivityDetected();
  }

  Future<void> checkAuthStatus() async {
    state = state.copyWith(status: AuthStatus.checkingStorage);
    final result = await _initService.initializeApp();
    state = result.initialAuthState;
    await loadBiometricCapability();
  }

  /// Queries live biometric hardware capability and persisted user opt-in state.
  Future<void> loadBiometricCapability() async {
    final availabilityRes = await _authRepository.checkBiometricAvailability();
    final typesRes = await _authRepository.getAvailableBiometricTypes();
    final isEnabled = await _authRepository.isBiometricEnabled();

    final availability = availabilityRes.fold(
      (_) => BiometricAvailability.unsupported,
      (avail) => avail,
    );

    final types = typesRes.fold((_) => <BiometricTypeInfo>[], (tList) => tList);

    state = state.copyWith(
      biometricAvailability: availability,
      availableBiometrics: types,
      isBiometricEnabled:
          isEnabled && availability != BiometricAvailability.unsupported,
    );
  }

  Future<void> authenticateBiometricSession() async {
    if (state.status != AuthStatus.awaitingBiometric &&
        state.status != AuthStatus.sessionLocked) {
      return;
    }

    final isOnline = await _connectivityService.hasInternetConnection();
    if (!isOnline) {
      state = state.copyWith(
        status: AuthStatus.waitingForInternet,
        isOffline: true,
      );
      return;
    }

    state = state.copyWith(status: AuthStatus.loading, clearFailure: true);

    final authResult = await _authRepository.authenticateWithBiometrics();

    if (authResult.isLeft()) {
      final failure = authResult.getLeft().toNullable()!;
      if (failure is SessionExpiredFailure) {
        state = AuthState.sessionExpired();
      } else {
        state = AuthState.unauthenticated(failure);
      }
    } else {
      final authToken = authResult.getRight().toNullable()!;
      final hydrate = onPostLoginHydrate;
      if (hydrate != null) {
        try {
          await hydrate(
            state.user.propertyId > 0 ? state.user.propertyId : null,
          );
        } catch (_) {}
      }
      state = AuthState.authenticated(
        user: state.user,
        accessToken: authToken.accessToken,
        isBiometricEnabled: true,
      );
      _inactivityService?.resetTimer();
    }
  }

  Future<bool> enableBiometrics() async {
    state = state.copyWith(clearFailure: true);
    final result = await _authRepository.enableBiometrics();

    return result.fold(
      (failure) {
        state = state.copyWith(isBiometricEnabled: false, failure: failure);
        return false;
      },
      (success) {
        state = state.copyWith(
          isBiometricEnabled: true,
          biometricAvailability: BiometricAvailability.available,
          clearFailure: true,
        );
        return true;
      },
    );
  }

  Future<void> disableBiometrics() async {
    await _authRepository.disableBiometrics();
    final availabilityRes = await _authRepository.checkBiometricAvailability();
    final availability = availabilityRes.fold(
      (_) => BiometricAvailability.disabled,
      (avail) => avail,
    );
    state = state.copyWith(
      isBiometricEnabled: false,
      biometricAvailability: availability,
      clearFailure: true,
    );
  }

  Future<void> login({required String email, required String password}) async {
    final isOnline = await _connectivityService.hasInternetConnection();
    if (!isOnline) {
      state = AuthState.unauthenticated(
        const NetworkUnavailableFailure(
          'No internet connection. Sign in disabled.',
        ),
      );
      return;
    }

    state = AuthState.loading();
    final result = await _authRepository.login(
      email: email,
      password: password,
    );
    await result.fold(
      (failure) async {
        state = AuthState.unauthenticated(failure);
      },
      (loginResponse) async {
        final isEnabled = await _authRepository.isBiometricEnabled();
        final hydrate = onPostLoginHydrate;
        if (hydrate != null) {
          try {
            await hydrate(
              loginResponse.user.propertyId > 0
                  ? loginResponse.user.propertyId
                  : null,
            );
          } catch (_) {}
        }
        state = AuthState.authenticated(
          user: loginResponse.user,
          accessToken: loginResponse.accessToken,
          isBiometricEnabled: isEnabled,
        );
        _inactivityService?.resetTimer();
        await loadBiometricCapability();
      },
    );
  }

  Future<void> logout() async {
    state = AuthState.loading();
    await _authRepository.logout();
    await _workspaceCache.clearCache();
    await _offlineQueue.clearQueue();
    await KycTempCleaner.purgeTempDocumentCache();
    await DashboardSnapshotCache.clearAll();
    state = AuthState.unauthenticated();
  }

  /// Locks an inactive biometric-enabled session (`SEC-11`). Drops the access
  /// token from state/storage so protected routes redirect to the real `/lock`
  /// screen ([SessionLockPage]); the refresh token is preserved solely so
  /// [authenticateBiometricSession] can rotate it after biometric unlock.
  Future<void> lockSession() async {
    if (!mounted || !state.isAuthenticated) return;
    state = state.copyWith(
      status: AuthStatus.sessionLocked,
      accessToken: '',
      clearFailure: true,
    );
    try {
      await _secureStorage.deleteAccessToken();
    } catch (_) {
      // Lock state already blocks every protected route.
    }
  }

  /// Fully purges the session on every expiry path (`SEC-02`): credentials,
  /// cached workspace PII, offline mutation queue, and residual KYC temp files
  /// are all awaited. State flips to `sessionExpired` FIRST so route guards
  /// block immediately.
  Future<void> handleSessionExpired() async {
    if (!mounted) return;
    state = AuthState.sessionExpired();
    try {
      await _secureStorage.clearAll();
    } catch (_) {}
    try {
      await _workspaceCache.clearCache();
    } catch (_) {}
    try {
      await _offlineQueue.clearQueue();
    } catch (_) {}
    await KycTempCleaner.purgeTempDocumentCache();
    await DashboardSnapshotCache.clearAll();
  }

  void handleMaintenanceMode() {
    state = AuthState.maintenance();
  }

  void handleNetworkOffline() {
    if (state.status == AuthStatus.authenticated) {
      state = state.copyWith(
        status: AuthStatus.waitingForInternet,
        isOffline: true,
      );
    }
  }

  Future<void> runSynchronizationPipeline() async {
    final isOnline = await _connectivityService.hasInternetConnection();
    if (!isOnline) {
      state = state.copyWith(
        status: AuthStatus.waitingForInternet,
        isOffline: true,
      );
      return;
    }

    await _syncPipeline.executePipeline(
      refreshTokensTask: () async {
        final res = await _authRepository.refreshToken();
        return res.isRight();
      },
      refreshProfileTask: () async => true,
      refreshPropertyTask: () async => true,
      refreshRolesAndPermissionsTask: () async {
        final refresher = onRefreshPermissions;
        if (refresher == null) return true;
        try {
          return await refresher();
        } catch (_) {
          return false;
        }
      },
      refreshFeatureFlagsTask: () async => true,
      refreshDashboardTask: () async => true,
      replayOfflineQueueTask: () async {
        final executor = offlineRequestExecutor;
        if (executor == null) {
          // Never drop queued offline mutations when no HTTP executor is wired.
          return false;
        }
        await _offlineQueue.replayQueue(executor);
        final remaining = await _offlineQueue.getQueuedRequests();
        return remaining.isEmpty;
      },
    );

    final remainingCount = (await _offlineQueue.getQueuedRequests()).length;

    state = AuthState.authenticated(
      user: state.user,
      accessToken: state.accessToken,
      isBiometricEnabled: state.isBiometricEnabled,
    ).copyWith(
      lastSyncTimestamp: DateTime.now(),
      queueCount: remainingCount,
    );
  }

  @override
  Future<void> onAppResumed() async {
    // `SEC-11`: evaluate background inactivity BEFORE any silent token refresh
    // so a backgrounded session can never be kept alive past its timeout.
    if (state.isAuthenticated) {
      final timedOut = _inactivityService?.checkInactivityOnResume() ?? false;
      if (timedOut || !state.isAuthenticated) {
        final pending = _pendingTimeoutFuture;
        if (pending != null) {
          await pending;
        }
        return;
      }
    }

    final isOnline = await _connectivityService.hasInternetConnection();
    if (!mounted ||
        (!state.isAuthenticated &&
            state.status != AuthStatus.waitingForInternet)) {
      return;
    }
    final token = await _secureStorage.getAccessToken();

    if (token != null && JwtDecoderUtil.isExpiringSoon(token) && isOnline) {
      await _authRepository.refreshToken();
    }

    if (isOnline && state.status == AuthStatus.waitingForInternet) {
      await runSynchronizationPipeline();
    }
  }

  @override
  void onAppPaused() {
    if (state.isAuthenticated) {
      _inactivityService?.recordPaused();
    }
  }

  @override
  void onAppDetached() {}

  @override
  void dispose() {
    _connectivitySub?.cancel();
    _inactivityService?.dispose();
    super.dispose();
  }
}

final StateNotifierProvider<AuthNotifier, AuthState> authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  final storage = ref.watch(secureCredentialStorageProvider);
  final workspaceCache = ref.watch(encryptedWorkspaceCacheProvider);
  final connectivityService = ref.watch(connectivityServiceProvider);
  final offlineQueue = ref.watch(prioritizedOfflineQueueProvider);
  final syncPipeline = ref.watch(synchronizationPipelineProvider);
  final initService = ref.watch(appInitializationServiceProvider);

  final notifier = AuthNotifier(
    repository,
    storage,
    workspaceCache,
    connectivityService,
    offlineQueue,
    syncPipeline,
    initService,
    onPostLoginHydrate: (userPropertyId) async {
      final activePropNotifier = ref.read(activePropertyIdProvider.notifier);
      if (userPropertyId != null && userPropertyId > 0) {
        await activePropNotifier.selectProperty(userPropertyId);
      }
      final permsRepo = ref.read(permissionsRepositoryProvider);
      final summary = await permsRepo.fetchPermissions(
        propertyId: ref.read(activePropertyIdProvider) ?? userPropertyId,
      );
      if (summary.accessibleProperties.isNotEmpty) {
        await activePropNotifier.syncFromAccessibleProperties(
          summary.accessibleProperties,
        );
      }
    },
    offlineRequestExecutor: (request) async {
      final dio = ref.read(dioProvider);
      try {
        final method = request.method.trim().isNotEmpty
            ? request.method.trim().toUpperCase()
            : 'POST';
        final response = await dio.request<dynamic>(
          request.endpoint,
          data: request.payload,
          options: Options(
            method: method,
            headers: <String, dynamic>{
              'Idempotency-Key': request.idempotencyKey,
            },
          ),
        );
        final status = response.statusCode ?? 0;
        if (status < 200 || status >= 300) return false;
        SpResultParser.assertMutationSuccess(response.data);
        return true;
      } on DioException catch (e) {
        // HTTP 409 Conflict indicates an already-processed idempotent write.
        if (e.response?.statusCode == 409) return true;
        return false;
      } catch (_) {
        return false;
      }
    },
    onRefreshPermissions: () async {
      ref.invalidate(permissionsProvider);
      final summary = await ref.read(permissionsProvider.future);
      return summary != null;
    },
  );

  final appLifecycleService = AppLifecycleService();
  appLifecycleService.addHandler(notifier);
  ref.onDispose(() {
    appLifecycleService.removeHandler(notifier);
    appLifecycleService.dispose();
  });

  return notifier;
});
