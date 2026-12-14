import 'package:admin_app/core/storage/secure_credential_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late MockFlutterSecureStorage mockStorage;
  late SecureCredentialStorage credentialStorage;

  setUp(() {
    mockStorage = MockFlutterSecureStorage();
    credentialStorage = SecureCredentialStorage(mockStorage);
  });

  group('SecureCredentialStorage Unit Tests', () {
    test('saveAccessToken writes to FlutterSecureStorage with key auth_access_token', () async {
      when(() => mockStorage.write(key: 'auth_access_token', value: 'token123'))
          .thenAnswer((_) async {});

      await credentialStorage.saveAccessToken('token123');

      verify(() => mockStorage.write(key: 'auth_access_token', value: 'token123')).called(1);
    });

    test('getAccessToken reads from FlutterSecureStorage', () async {
      when(() => mockStorage.read(key: 'auth_access_token'))
          .thenAnswer((_) async => 'token123');

      final result = await credentialStorage.getAccessToken();

      expect(result, equals('token123'));
      verify(() => mockStorage.read(key: 'auth_access_token')).called(1);
    });

    test('saveRefreshToken writes to FlutterSecureStorage with key auth_refresh_token', () async {
      when(() => mockStorage.write(key: 'auth_refresh_token', value: 'refresh123'))
          .thenAnswer((_) async {});

      await credentialStorage.saveRefreshToken('refresh123');

      verify(() => mockStorage.write(key: 'auth_refresh_token', value: 'refresh123')).called(1);
    });

    test('getRefreshToken reads from FlutterSecureStorage', () async {
      when(() => mockStorage.read(key: 'auth_refresh_token'))
          .thenAnswer((_) async => 'refresh123');

      final result = await credentialStorage.getRefreshToken();

      expect(result, equals('refresh123'));
      verify(() => mockStorage.read(key: 'auth_refresh_token')).called(1);
    });

    test('setBiometricEnabled writes true as string', () async {
      when(() => mockStorage.write(key: 'auth_biometric_enabled', value: 'true'))
          .thenAnswer((_) async {});

      await credentialStorage.setBiometricEnabled(true);

      verify(() => mockStorage.write(key: 'auth_biometric_enabled', value: 'true')).called(1);
    });

    test('isBiometricEnabled returns true if stored string is true', () async {
      when(() => mockStorage.read(key: 'auth_biometric_enabled'))
          .thenAnswer((_) async => 'true');

      final result = await credentialStorage.isBiometricEnabled();

      expect(result, isTrue);
    });

    test('clearAll invokes deleteAll on FlutterSecureStorage', () async {
      when(() => mockStorage.deleteAll()).thenAnswer((_) async {});

      await credentialStorage.clearAll();

      verify(() => mockStorage.deleteAll()).called(1);
    });
  });
}
