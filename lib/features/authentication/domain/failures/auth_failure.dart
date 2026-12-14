import 'package:equatable/equatable.dart';

abstract class AuthFailure extends Equatable {
  final String message;

  const AuthFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends AuthFailure {
  const ServerFailure([super.message = 'A server error occurred. Please try again later.']);
}

class InvalidEmailAndPasswordCombination extends AuthFailure {
  const InvalidEmailAndPasswordCombination([super.message = 'Invalid email or password.']);
}

class EmailNotFoundFailure extends AuthFailure {
  const EmailNotFoundFailure([super.message = 'Email address not found.']);
}

class PasswordResetFailure extends AuthFailure {
  const PasswordResetFailure([super.message = 'Failed to reset password.']);
}

class NetworkFailure extends AuthFailure {
  const NetworkFailure([super.message = 'No internet connection. Please check your network.']);
}

class BiometricNotAvailableFailure extends AuthFailure {
  const BiometricNotAvailableFailure([super.message = 'Biometric authentication is not supported on this device.']);
}

class BiometricNotEnrolledFailure extends AuthFailure {
  const BiometricNotEnrolledFailure([super.message = 'No biometrics are enrolled on this device. Please add Face ID or Fingerprint in device settings.']);
}

class BiometricAuthFailedFailure extends AuthFailure {
  const BiometricAuthFailedFailure([super.message = 'Biometric verification failed. Please try again.']);
}

class BiometricCancelledFailure extends AuthFailure {
  const BiometricCancelledFailure([super.message = 'Biometric authentication was cancelled.']);
}

class BiometricTemporaryLockoutFailure extends AuthFailure {
  const BiometricTemporaryLockoutFailure([super.message = 'Too many failed biometric attempts. Biometrics temporarily locked out.']);
}

class BiometricPermanentLockoutFailure extends AuthFailure {
  const BiometricPermanentLockoutFailure([super.message = 'Biometric authentication permanently locked. Please unlock device using primary passcode.']);
}

class MaintenanceFailure extends AuthFailure {
  const MaintenanceFailure([super.message = 'System maintenance is currently in progress. Please try again shortly.']);
}

class SessionExpiredFailure extends AuthFailure {
  const SessionExpiredFailure([super.message = 'Your session has expired. Please log in again.']);
}

class NetworkUnavailableFailure extends AuthFailure {
  const NetworkUnavailableFailure([super.message = 'Network is unavailable. Operating in offline mode.']);
}

class BiometricLockoutFailure extends AuthFailure {
  const BiometricLockoutFailure([super.message = 'Maximum biometric attempts exceeded. Please log in with your email and password.']);
}

class PermissionFailure extends AuthFailure {
  const PermissionFailure([super.message = 'You do not have permission to perform this action.']);
}

class RateLimitFailure extends AuthFailure {
  const RateLimitFailure([super.message = 'Too many requests. Please wait a moment and try again.']);
}

class SubscriptionExpiredFailure extends AuthFailure {
  const SubscriptionExpiredFailure([super.message = 'Your workspace subscription has expired. Access is restricted to read-only.']);
}
