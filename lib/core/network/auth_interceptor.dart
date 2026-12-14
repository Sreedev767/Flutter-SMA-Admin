import 'dart:async';
import 'package:dio/dio.dart';
import '../security/jwt_decoder_util.dart';
import '../storage/secure_credential_storage.dart';

typedef RefreshTokenCallback = Future<String?> Function();
typedef AuthFailedCallback = void Function();
typedef MaintenanceCallback = void Function();
typedef NetworkOfflineCallback = void Function();

class AuthInterceptor extends Interceptor {
  final ISecureCredentialStorage credentialStorage;
  final RefreshTokenCallback refreshTokenCallback;
  final AuthFailedCallback? onAuthFailed;
  final MaintenanceCallback? onMaintenance;
  final NetworkOfflineCallback? onNetworkOffline;
  final Dio dio;

  Completer<String?>? _refreshCompleter;

  AuthInterceptor({
    required this.credentialStorage,
    required this.refreshTokenCallback,
    required this.dio,
    this.onAuthFailed,
    this.onMaintenance,
    this.onNetworkOffline,
  });

  Future<String?> _getOrRefreshToken() async {
    if (_refreshCompleter != null && !_refreshCompleter!.isCompleted) {
      return await _refreshCompleter!.future;
    }

    _refreshCompleter = Completer<String?>();
    try {
      final newToken = await refreshTokenCallback();
      _refreshCompleter!.complete(newToken);
      return newToken;
    } catch (e) {
      _refreshCompleter!.complete(null);
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final path = options.path.toLowerCase();
    final isAnonymousAuthPath =
        path.contains('/api/auth/refresh') ||
        path.contains('/api/auth/login') ||
        path.contains('/api/auth/request-password-reset-otp') ||
        path.contains('/api/auth/reset-password') ||
        path.contains('/api/auth/checkemailexist');

    if (!isAnonymousAuthPath) {
      var token = await credentialStorage.getAccessToken();

      // Proactive silent refresh if 15-min JWT is expiring soon
      if (token != null &&
          token.isNotEmpty &&
          JwtDecoderUtil.isExpiringSoon(token)) {
        final refreshedToken = await _getOrRefreshToken();
        if (refreshedToken != null && refreshedToken.isNotEmpty) {
          token = refreshedToken;
        }
      }

      if (token != null && token.isNotEmpty) {
        final bearer = token.startsWith('Bearer ') ? token : 'Bearer $token';
        options.headers['Authorization'] = bearer;
      }
    }

    return handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final response = err.response;
    final statusCode = response?.statusCode;

    if (statusCode == 503) {
      onMaintenance?.call();
      return handler.next(err);
    }

    final lowerPath = err.requestOptions.path.toLowerCase();
    final isRefreshOrLogin =
        lowerPath.contains('/api/auth/refresh') ||
        lowerPath.contains('/api/auth/login');
    final isRetry = err.requestOptions.extra['isRetry'] == true;

    if (statusCode == 401 && !isRefreshOrLogin && !isRetry) {
      final requestData = err.requestOptions.data;
      final isNonReplayable = requestData is FormData || requestData is Stream;
      if (isNonReplayable) {
        onAuthFailed?.call();
        return handler.next(err);
      }

      final newToken = await _getOrRefreshToken();

      if (newToken != null && newToken.isNotEmpty) {
        final retryOptions = err.requestOptions;
        retryOptions.extra['isRetry'] = true;
        retryOptions.headers['Authorization'] = 'Bearer $newToken';

        try {
          final response = await dio.fetch(retryOptions);
          return handler.resolve(response);
        } on DioException catch (retryErr) {
          return handler.next(retryErr);
        }
      } else {
        onAuthFailed?.call();
        return handler.next(err);
      }
    } else if (statusCode == 401 &&
        (lowerPath.contains('/api/auth/refresh') || isRetry)) {
      onAuthFailed?.call();
      return handler.next(err);
    }

    if (statusCode == 429 && !isRefreshOrLogin) {
      try {
        await Future.delayed(const Duration(milliseconds: 1500));
        final retryResponse = await dio.fetch(err.requestOptions);
        return handler.resolve(retryResponse);
      } catch (_) {}
    }

    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError) {
      onNetworkOffline?.call();
    }

    return handler.next(err);
  }
}
