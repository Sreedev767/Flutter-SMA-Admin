import 'package:fpdart/fpdart.dart';
import '../entities/auth_token.dart';
import '../entities/biometric_status.dart';
import '../entities/login_response.dart';
import '../failures/auth_failure.dart';

abstract class IAuthRepository {
  Future<Either<AuthFailure, LoginResponse>> login({
    required String email,
    required String password,
  });

  Future<Either<AuthFailure, AuthToken>> refreshToken();

  Future<Either<AuthFailure, Unit>> logout();

  Future<Either<AuthFailure, String>> requestPasswordResetOtp({
    required String email,
  });

  Future<Either<AuthFailure, String>> resetPassword({
    required String email,
    required String otpCode,
    required String newPassword,
  });

  Future<Either<AuthFailure, String>> checkEmailExist({
    required String email,
  });

  // Biometric Orchestration
  Future<Either<AuthFailure, BiometricAvailability>>
  checkBiometricAvailability();

  Future<Either<AuthFailure, List<BiometricTypeInfo>>>
  getAvailableBiometricTypes();

  Future<Either<AuthFailure, bool>> enableBiometrics();

  Future<Either<AuthFailure, Unit>> disableBiometrics();

  Future<bool> isBiometricEnabled();

  Future<Either<AuthFailure, AuthToken>> authenticateWithBiometrics();
}
