import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../logging/log_redactor.dart';
import '../storage/secure_credential_storage.dart';
import 'idempotency_interceptor.dart';

class DioClient {
  static const String _envBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://dorm-api-7pob.onrender.com',
  );

  static String get defaultBaseUrl {
    if (kIsWeb && (_envBaseUrl == '__SAME_ORIGIN__' || _envBaseUrl.isEmpty)) {
      return Uri.base.origin;
    }
    return _envBaseUrl;
  }

  static Dio createDio(
    ISecureCredentialStorage credentialStorage, {
    String? baseUrl,
    Interceptor? interceptor,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl ?? defaultBaseUrl,
        connectTimeout: const Duration(seconds: 45),
        receiveTimeout: const Duration(seconds: 45),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Attach Idempotency-Key interceptor before auth/network execution
    dio.interceptors.add(IdempotencyInterceptor());

    // Attach AuthInterceptor or fallback Bearer token interceptor
    if (interceptor != null) {
      dio.interceptors.add(interceptor);
    } else {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            final token = await credentialStorage.getAccessToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
            return handler.next(options);
          },
        ),
      );
    }

    // Debug-only network logging. Query strings, headers (case-insensitive),
    // and error text are redacted (`SEC-09`) — never log raw PII or tokens.
    if (kDebugMode) {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final sanitizedHeaders = LogRedactor.redactHeaders(options.headers);
            debugPrint(
              '[HTTP REQUEST] ${options.method} ${LogRedactor.redactUri(options.uri)} | Headers: $sanitizedHeaders',
            );
            return handler.next(options);
          },
          onResponse: (response, handler) {
            debugPrint(
              '[HTTP RESPONSE ${response.statusCode}] ${response.requestOptions.method} ${LogRedactor.redactUri(response.requestOptions.uri)}',
            );
            return handler.next(response);
          },
          onError: (DioException error, handler) {
            debugPrint(
              '[HTTP ERROR ${error.response?.statusCode ?? 'NO STATUS'}] ${error.requestOptions.method} ${LogRedactor.redactUri(error.requestOptions.uri)} | ${error.type}: ${LogRedactor.redactText(error.message)}',
            );
            return handler.next(error);
          },
        ),
      );
    }

    return dio;
  }
}
