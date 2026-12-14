import 'package:admin_app/features/authentication/domain/failures/auth_failure.dart';
import 'package:admin_app/features/authentication/infrastructure/services/biometric_service_impl.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mocktail/mocktail.dart';

class MockLocalAuthentication extends Mock implements LocalAuthentication {}

void main() {
  late MockLocalAuthentication mockLocalAuth;
  late BiometricServiceImpl biometricService;

  setUp(() {
    mockLocalAuth = MockLocalAuthentication();
    biometricService = BiometricServiceImpl(mockLocalAuth);
  });

  group('BiometricServiceImpl Unit Tests', () {
    test('isDeviceSupported calls LocalAuthentication.isDeviceSupported', () async {
      when(() => mockLocalAuth.isDeviceSupported()).thenAnswer((_) async => true);

      final result = await biometricService.isDeviceSupported();

      expect(result, isTrue);
      verify(() => mockLocalAuth.isDeviceSupported()).called(1);
    });

    test('canCheckBiometrics calls LocalAuthentication.canCheckBiometrics', () async {
      when(() => mockLocalAuth.canCheckBiometrics).thenAnswer((_) async => true);

      final result = await biometricService.canCheckBiometrics();

      expect(result, isTrue);
    });

    test('authenticate returns BiometricNotAvailableFailure if device not supported', () async {
      when(() => mockLocalAuth.isDeviceSupported()).thenAnswer((_) async => false);

      final result = await biometricService.authenticate(localizedReason: 'Test');

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure, isA<BiometricNotAvailableFailure>()),
        (_) => fail('Should return failure'),
      );
    });

    test('authenticate maps NotEnrolled PlatformException correctly', () async {
      when(() => mockLocalAuth.isDeviceSupported()).thenAnswer((_) async => true);
      when(() => mockLocalAuth.canCheckBiometrics).thenAnswer((_) async => true);
      when(() => mockLocalAuth.authenticate(
            localizedReason: any(named: 'localizedReason'),
            biometricOnly: any(named: 'biometricOnly'),
            persistAcrossBackgrounding: any(named: 'persistAcrossBackgrounding'),
          )).thenThrow(PlatformException(code: 'NotEnrolled', message: 'No biometrics'));

      final result = await biometricService.authenticate(localizedReason: 'Test');

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure, isA<BiometricNotEnrolledFailure>()),
        (_) => fail('Should return failure'),
      );
    });

    test('authenticate returns right(true) on successful authentication', () async {
      when(() => mockLocalAuth.isDeviceSupported()).thenAnswer((_) async => true);
      when(() => mockLocalAuth.canCheckBiometrics).thenAnswer((_) async => true);
      when(() => mockLocalAuth.authenticate(
            localizedReason: any(named: 'localizedReason'),
            biometricOnly: any(named: 'biometricOnly'),
            persistAcrossBackgrounding: any(named: 'persistAcrossBackgrounding'),
          )).thenAnswer((_) async => true);

      final result = await biometricService.authenticate(localizedReason: 'Test');

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Should succeed'),
        (success) => expect(success, isTrue),
      );
    });
  });
}
