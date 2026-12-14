import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';
import 'package:local_auth/local_auth.dart';
import '../../domain/entities/biometric_status.dart';
import '../../domain/failures/auth_failure.dart';
import '../../domain/services/i_biometric_service.dart';

class BiometricServiceImpl implements IBiometricService {
  final LocalAuthentication _auth;

  BiometricServiceImpl([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();

  @override
  Future<bool> isDeviceSupported() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> canCheckBiometrics() async {
    try {
      return await _auth.canCheckBiometrics;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<BiometricTypeInfo>> getAvailableBiometrics() async {
    try {
      final types = await _auth.getAvailableBiometrics();
      return types.map(_mapPlatformTypeToDomain).toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<Either<AuthFailure, bool>> authenticate({required String localizedReason}) async {
    try {
      final supported = await isDeviceSupported();
      if (!supported) {
        return left(const BiometricNotAvailableFailure());
      }

      final canCheck = await canCheckBiometrics();
      if (!canCheck) {
        return left(const BiometricNotEnrolledFailure());
      }

      final didAuth = await _auth.authenticate(
        localizedReason: localizedReason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );

      if (didAuth) {
        return right(true);
      } else {
        return left(const BiometricCancelledFailure());
      }
    } on PlatformException catch (e) {
      return left(_mapPlatformExceptionToFailure(e));
    } catch (e) {
      return left(BiometricAuthFailedFailure(e.toString()));
    }
  }

  BiometricTypeInfo _mapPlatformTypeToDomain(BiometricType type) {
    switch (type) {
      case BiometricType.fingerprint:
        return BiometricTypeInfo.fingerprint;
      case BiometricType.face:
        return BiometricTypeInfo.face;
      case BiometricType.iris:
        return BiometricTypeInfo.iris;
      case BiometricType.weak:
        return BiometricTypeInfo.weak;
      default:
        return BiometricTypeInfo.unknown;
    }
  }

  AuthFailure _mapPlatformExceptionToFailure(PlatformException e) {
    switch (e.code) {
      case 'NotAvailable':
      case 'notAvailable':
        return const BiometricNotAvailableFailure();
      case 'NotEnrolled':
      case 'notEnrolled':
      case 'PasscodeNotSet':
        return const BiometricNotEnrolledFailure();
      case 'LockedOut':
      case 'lockedOut':
        return const BiometricTemporaryLockoutFailure();
      case 'PermanentlyLockedOut':
      case 'permanentlyLockedOut':
        return const BiometricPermanentLockoutFailure();
      default:
        return BiometricAuthFailedFailure(e.message ?? 'Biometric authentication error occurred.');
    }
  }
}
