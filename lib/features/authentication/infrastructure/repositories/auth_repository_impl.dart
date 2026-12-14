import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/logging/security_audit_logger.dart';
import '../../../../core/storage/encrypted_workspace_cache.dart';
import '../../../../core/storage/secure_credential_storage.dart';
import '../../domain/entities/auth_token.dart';
import '../../domain/entities/biometric_status.dart';
import '../../domain/entities/login_response.dart';
import '../../domain/failures/auth_failure.dart';
import '../../domain/repositories/i_auth_repository.dart';
import '../../domain/services/i_biometric_service.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements IAuthRepository {
  final IAuthRemoteDataSource remoteDataSource;
  final ISecureCredentialStorage secureStorage;
  final IBiometricService biometricService;
  final ISecurityAuditLogger auditLogger;
  final IEncryptedWorkspaceCache workspaceCache;

  int _biometricFailureCount = 0;
  DateTime? _cooldownUntil;

  int get biometricFailureCount => _biometricFailureCount;
  DateTime? get cooldownUntil => _cooldownUntil;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.secureStorage,
    required this.biometricService,
    IEncryptedWorkspaceCache? workspaceCache,
    this.auditLogger = const SecurityAuditLogger(),
  }) : workspaceCache = workspaceCache ?? EncryptedWorkspaceCache();

  @override
  Future<Either<AuthFailure, LoginResponse>> login({
    required String email,
    required String password,
  }) async {
    try {
      final responseDto = await remoteDataSource.login(
        email: email,
        password: password,
      );
      final loginResponse = responseDto.toDomain();

      _biometricFailureCount = 0;
      _cooldownUntil = null;

      await secureStorage.saveAccessToken(loginResponse.accessToken);
      if (loginResponse.refreshToken.isNotEmpty) {
        await secureStorage.saveRefreshToken(loginResponse.refreshToken);
      }

      // Never persist bearer/refresh tokens inside the workspace cache (`SEC-01`).
      await workspaceCache.saveWorkspaceData({
        'user': loginResponse.user.toJson(),
      });

      auditLogger.logEvent('LOGIN_SUCCESS');
      return right(loginResponse);
    } on DioException catch (e) {
      auditLogger.logEvent('LOGIN_FAILURE', {
        'statusCode': e.response?.statusCode,
      });
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.receiveTimeout) {
        final uri = e.requestOptions.uri;
        return left(
          NetworkFailure(
            'Unable to connect to server (${uri.scheme}://${uri.host}:${uri.port}). Please verify your API base URL and internet connection.',
          ),
        );
      }

      if (e.response?.statusCode == 401 || e.response?.statusCode == 400) {
        String msg = 'Invalid email or password.';
        if (e.response?.data is Map &&
            (e.response?.data as Map).containsKey('message')) {
          msg = e.response!.data['message'].toString();
        } else if (e.response?.data is Map &&
            (e.response?.data as Map).containsKey('error')) {
          msg = e.response!.data['error'].toString();
        }
        return left(InvalidEmailAndPasswordCombination(msg));
      }
      return left(
        ServerFailure(e.message ?? 'An unexpected server error occurred.'),
      );
    } catch (e) {
      auditLogger.logEvent('LOGIN_FAILURE', {'error': e.toString()});
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, AuthToken>> refreshToken() async {
    try {
      final rotated = await remoteDataSource.refreshToken();
      if (rotated.accessToken.isEmpty) {
        return left(
          const ServerFailure('Server returned an empty access token.'),
        );
      }
      await secureStorage.saveAccessToken(rotated.accessToken);
      if (rotated.refreshToken.isNotEmpty) {
        await secureStorage.saveRefreshToken(rotated.refreshToken);
      }

      auditLogger.logEvent('REFRESH_TOKEN_SUCCESS');
      return right(rotated);
    } on DioException catch (e) {
      auditLogger.logEvent('REFRESH_TOKEN_FAILURE', {
        'statusCode': e.response?.statusCode,
      });
      if (e.response?.statusCode == 401) {
        await secureStorage.clearAll();
        await workspaceCache.clearCache();
        return left(const SessionExpiredFailure());
      }
      return left(
        ServerFailure(e.message ?? 'Failed to refresh authentication token.'),
      );
    } catch (e) {
      auditLogger.logEvent('REFRESH_TOKEN_FAILURE', {'error': e.toString()});
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, Unit>> logout() async {
    try {
      await remoteDataSource.logout();
    } catch (_) {
      // Always clear local credentials even if remote revoke fails
    } finally {
      await secureStorage.clearAll();
      await workspaceCache.clearCache();
      _biometricFailureCount = 0;
      _cooldownUntil = null;
      auditLogger.logEvent('LOGOUT');
    }
    return right(unit);
  }

  @override
  Future<Either<AuthFailure, String>> requestPasswordResetOtp({
    required String email,
  }) async {
    try {
      final msg = await remoteDataSource.requestPasswordResetOtp(email: email);
      return right(msg);
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg = (data is Map && data['message'] != null)
          ? data['message'].toString()
          : (e.message ?? 'Failed to send verification OTP.');
      return left(PasswordResetFailure(msg));
    } catch (e) {
      return left(PasswordResetFailure(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, String>> resetPassword({
    required String email,
    required String otpCode,
    required String newPassword,
  }) async {
    try {
      final message = await remoteDataSource.resetPassword(
        email: email,
        otpCode: otpCode,
        newPassword: newPassword,
      );
      return right(message);
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg = (data is Map && data['message'] != null)
          ? data['message'].toString()
          : (e.message ?? 'Failed to reset password.');
      return left(PasswordResetFailure(msg));
    } catch (e) {
      return left(PasswordResetFailure(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, String>> checkEmailExist({
    required String email,
  }) async {
    try {
      final resultToken = await remoteDataSource.checkEmailExist(email: email);
      return right(resultToken);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return left(
          const EmailNotFoundFailure('Email address not found in system.'),
        );
      }
      String msg = 'Email does not exist in the system.';
      if (e.response?.data is Map) {
        final map = e.response!.data as Map;
        if (map.containsKey('message')) {
          msg = map['message'].toString();
        } else if (map.containsKey('error')) {
          msg = map['error'].toString();
        } else if (map.containsKey('title')) {
          msg = map['title'].toString();
        }
      } else if (e.response?.data is String &&
          (e.response?.data as String).isNotEmpty) {
        msg = e.response!.data.toString();
      } else if (e.error != null) {
        msg = e.error.toString();
      } else if (e.message != null) {
        msg = e.message!;
      }
      return left(EmailNotFoundFailure(msg));
    } catch (e) {
      return left(EmailNotFoundFailure(e.toString()));
    }
  }

  // --- BIOMETRIC ORCHESTRATION & PROGRESSIVE SECURITY POLICY ---

  @override
  Future<Either<AuthFailure, BiometricAvailability>>
  checkBiometricAvailability() async {
    try {
      final supported = await biometricService.isDeviceSupported();
      if (!supported) {
        return right(BiometricAvailability.unsupported);
      }
      final canCheck = await biometricService.canCheckBiometrics();
      if (!canCheck) {
        return right(BiometricAvailability.notEnrolled);
      }
      final isEnabled = await isBiometricEnabled();
      return right(
        isEnabled
            ? BiometricAvailability.available
            : BiometricAvailability.disabled,
      );
    } catch (e) {
      return left(BiometricNotAvailableFailure(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, List<BiometricTypeInfo>>>
  getAvailableBiometricTypes() async {
    try {
      final types = await biometricService.getAvailableBiometrics();
      return right(types);
    } catch (e) {
      return left(BiometricNotAvailableFailure(e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, bool>> enableBiometrics() async {
    final authResult = await biometricService.authenticate(
      localizedReason:
          'Please verify your identity to enable Biometric Login.',
    );

    return authResult.fold(
      (failure) {
        auditLogger.logEvent('BIOMETRIC_ENABLE_FAILURE', {
          'reason': failure.message,
        });
        return left(failure);
      },
      (success) async {
        if (success) {
          await secureStorage.setBiometricEnabled(true);
          auditLogger.logEvent('BIOMETRIC_ENABLED');
          return right(true);
        }
        return left(const BiometricAuthFailedFailure());
      },
    );
  }

  @override
  Future<Either<AuthFailure, Unit>> disableBiometrics() async {
    await secureStorage.setBiometricEnabled(false);
    auditLogger.logEvent('BIOMETRIC_DISABLED');
    return right(unit);
  }

  @override
  Future<bool> isBiometricEnabled() async {
    return await secureStorage.isBiometricEnabled();
  }

  @override
  Future<Either<AuthFailure, AuthToken>> authenticateWithBiometrics() async {
    if (_cooldownUntil != null && DateTime.now().isBefore(_cooldownUntil!)) {
      final diff = _cooldownUntil!.difference(DateTime.now()).inSeconds;
      return left(
        BiometricTemporaryLockoutFailure(
          'Biometric cooldown active. Please wait $diff seconds or sign in with password.',
        ),
      );
    }

    if (_biometricFailureCount >= 5) {
      return left(
        const BiometricLockoutFailure(
          'Maximum biometric attempts exceeded. Please sign in using email and password.',
        ),
      );
    }

    final isEnabled = await isBiometricEnabled();
    if (!isEnabled) {
      return left(
        const BiometricNotAvailableFailure(
          'Biometric login is not enabled on this account.',
        ),
      );
    }

    final bioResult = await biometricService.authenticate(
      localizedReason:
          'Verify your biometric identity to unlock your DormIn session.',
    );

    return bioResult.fold(
      (failure) {
        _biometricFailureCount++;
        auditLogger.logEvent('BIOMETRIC_UNLOCK_FAILED', {
          'failureCount': _biometricFailureCount,
          'reason': failure.message,
        });

        if (_biometricFailureCount == 3) {
          _cooldownUntil = DateTime.now().add(const Duration(seconds: 30));
        } else if (_biometricFailureCount == 4) {
          _cooldownUntil = DateTime.now().add(const Duration(minutes: 2));
        }

        return left(failure);
      },
      (success) async {
        if (!success) {
          _biometricFailureCount++;
          return left(const BiometricCancelledFailure());
        }

        _biometricFailureCount = 0;
        _cooldownUntil = null;
        auditLogger.logEvent('BIOMETRIC_UNLOCK_SUCCESS');

        final storedRefresh = await secureStorage.getRefreshToken();
        if (storedRefresh == null || storedRefresh.isEmpty) {
          await secureStorage.clearAll();
          await workspaceCache.clearCache();
          return left(
            const ServerFailure(
              'No valid refresh session found. Please sign in again.',
            ),
          );
        }

        final refreshResult = await refreshToken();
        return refreshResult.fold(
          (failure) async {
            if (failure is SessionExpiredFailure) {
              await secureStorage.clearAll();
              await workspaceCache.clearCache();
            }
            return left(failure);
          },
          (authToken) {
            return right(authToken);
          },
        );
      },
    );
  }
}
