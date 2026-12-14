import 'dart:convert';
import 'package:dio/dio.dart';
import '../../../../core/storage/secure_credential_storage.dart';
import '../../domain/entities/auth_token.dart';
import '../dtos/login_response_dto.dart';

abstract class IAuthRemoteDataSource {
  Future<LoginResponseDto> login({
    required String email,
    required String password,
  });

  /// Rotates the stored 30-day refresh token via `POST /api/Auth/refresh`
  /// passing `{ "refreshToken": <token> }` in the JSON body.
  Future<AuthToken> refreshToken({String? refreshToken});

  Future<void> logout({String? refreshToken});

  /// Step 1 of 2-step OTP password reset: `POST /api/Auth/request-password-reset-otp`
  Future<String> requestPasswordResetOtp({required String email});

  /// Step 2 of 2-step OTP password reset: `POST /api/Auth/reset-password`
  Future<String> resetPassword({
    required String email,
    required String otpCode,
    required String newPassword,
  });

  Future<String> checkEmailExist({required String email});
}

class AuthRemoteDataSource implements IAuthRemoteDataSource {
  final Dio dio;
  final ISecureCredentialStorage? secureStorage;

  AuthRemoteDataSource({required this.dio, this.secureStorage});

  @override
  Future<LoginResponseDto> login({
    required String email,
    required String password,
  }) async {
    final response = await dio.post(
      '/api/Auth/login',
      data: {'email': email, 'password': password},
    );

    if (response.statusCode == 200 && response.data != null) {
      final data = response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : <String, dynamic>{};
      return LoginResponseDto.fromJson(data);
    } else {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        error: 'Login failed',
      );
    }
  }

  @override
  Future<AuthToken> refreshToken({String? refreshToken}) async {
    final storedRefreshToken =
        refreshToken ?? await secureStorage?.getRefreshToken() ?? '';

    if (storedRefreshToken.isEmpty) {
      throw DioException(
        requestOptions: RequestOptions(path: '/api/Auth/refresh'),
        response: Response(
          requestOptions: RequestOptions(path: '/api/Auth/refresh'),
          statusCode: 401,
          data: {
            'success': false,
            'errorCode': 'REFRESH_TOKEN_MISSING',
            'message': 'Refresh token is missing',
          },
        ),
        error: 'Refresh token is missing',
      );
    }

    final response = await dio.post(
      '/api/Auth/refresh',
      data: {'refreshToken': storedRefreshToken},
      options: Options(headers: {'Content-Type': 'application/json'}),
    );

    if (response.statusCode == 200 && response.data != null) {
      if (response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        final newAccess =
            data['accessToken'] as String? ?? data['token'] as String? ?? '';
        final newRefresh =
            data['refreshToken'] as String? ?? storedRefreshToken;
        return AuthToken(accessToken: newAccess, refreshToken: newRefresh);
      } else if (response.data is String) {
        return AuthToken(
          accessToken: response.data as String,
          refreshToken: storedRefreshToken,
        );
      }
      return const AuthToken.empty();
    } else {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        error: 'Refresh token failed',
      );
    }
  }

  @override
  Future<void> logout({String? refreshToken}) async {
    final tokenToRevoke =
        refreshToken ?? await secureStorage?.getRefreshToken();
    await dio.post(
      '/api/Auth/logout',
      data: {
        if (tokenToRevoke != null && tokenToRevoke.isNotEmpty)
          'refreshToken': tokenToRevoke,
      },
    );
  }

  @override
  Future<String> requestPasswordResetOtp({required String email}) async {
    final response = await dio.post(
      '/api/Auth/request-password-reset-otp',
      data: {'email': email},
    );

    if (response.statusCode != null &&
        response.statusCode! >= 200 &&
        response.statusCode! < 300) {
      if (response.data is Map && (response.data as Map)['message'] != null) {
        return (response.data as Map)['message'].toString();
      }
      return 'A 6-digit verification OTP has been sent to your email.';
    }

    throw DioException(
      requestOptions: response.requestOptions,
      response: response,
      error: 'Failed to request password reset OTP',
    );
  }

  @override
  Future<String> resetPassword({
    required String email,
    required String otpCode,
    required String newPassword,
  }) async {
    final response = await dio.post(
      '/api/Auth/reset-password',
      data: {
        'email': email,
        'otp': otpCode,
        'otpCode': otpCode,
        'newPassword': newPassword,
      },
    );

    if (response.statusCode == 200 && response.data != null) {
      if (response.data is Map && (response.data as Map)['message'] != null) {
        return (response.data as Map)['message'].toString();
      }
      return 'Password reset successfully';
    } else {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        error: 'Password reset failed',
      );
    }
  }

  @override
  Future<String> checkEmailExist({required String email}) async {
    final response = await dio.post(
      '/api/Auth/CheckEmailExist',
      data: {
        'BusinessUnit': 'DormIn',
        'Parameter': jsonEncode({'email': email}),
      },
      options: Options(
        validateStatus: (status) => status != null && status < 500,
      ),
    );

    if (response.statusCode == 200 && response.data != null) {
      if (response.data is Map &&
          (response.data as Map).containsKey('message')) {
        return (response.data as Map)['message'].toString();
      }
      return 'Email exists';
    } else if (response.statusCode == 404) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        error: 'Email does not exist in system.',
      );
    } else {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        error: 'Check email failed',
      );
    }
  }
}
