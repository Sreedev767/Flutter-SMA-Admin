import 'package:fpdart/fpdart.dart';
import '../entities/biometric_status.dart';
import '../failures/auth_failure.dart';

abstract class IBiometricService {
  Future<bool> isDeviceSupported();
  Future<bool> canCheckBiometrics();
  Future<List<BiometricTypeInfo>> getAvailableBiometrics();
  Future<Either<AuthFailure, bool>> authenticate({required String localizedReason});
}
