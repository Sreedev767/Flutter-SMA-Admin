import 'package:admin_app/core/network/auth_interceptor.dart';
import 'package:admin_app/core/security/permissions/permissions_provider.dart';
import 'package:admin_app/core/storage/secure_credential_storage.dart';
import 'package:admin_app/features/authentication/application/auth_notifier.dart';
import 'package:admin_app/features/authentication/application/auth_state.dart';
import 'package:admin_app/features/authentication/infrastructure/datasources/auth_remote_data_source.dart';
import 'package:admin_app/features/report/application/providers/report_providers.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockSecureCredentialStorage extends Mock
    implements ISecureCredentialStorage {}

class MockDio extends Mock implements Dio {}

class _FakeAuthNotifier extends StateNotifier<AuthState>
    implements AuthNotifier {
  _FakeAuthNotifier(super.state);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class TestErrorInterceptorHandler extends ErrorInterceptorHandler {
  Response? resolvedResponse;
  DioException? forwardedError;

  @override
  void resolve(Response response) {
    resolvedResponse = response;
  }

  @override
  void next(DioException err) {
    forwardedError = err;
  }

  @override
  void reject(DioException err, [bool silent = false]) {
    forwardedError = err;
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Core Property Identity Fallback Safety', () {
    test(
      'currentPropertyIdProvider returns activePropertyIdProvider value when selected',
      () {
        final container = ProviderContainer(
          overrides: [
            activePropertyIdProvider.overrideWith(
              (ref) => ActivePropertyIdNotifier()..state = 42,
            ),
          ],
        );
        addTearDown(container.dispose);

        final propertyId = container.read(currentPropertyIdProvider);
        expect(propertyId, equals(42));
      },
    );

    test(
      'currentPropertyIdProvider returns 0 (missing identity) without unsafe fallback to 15',
      () {
        final container = ProviderContainer(
          overrides: [
            activePropertyIdProvider.overrideWith(
              (ref) => ActivePropertyIdNotifier()..state = null,
            ),
            authNotifierProvider.overrideWith(
              (ref) => _FakeAuthNotifier(AuthState.unauthenticated()),
            ),
          ],
        );
        addTearDown(container.dispose);

        final propertyId = container.read(currentPropertyIdProvider);
        expect(propertyId, equals(0));
        expect(propertyId, isNot(equals(15)));
      },
    );
  });

  group('AuthInterceptor Safe JWT Refresh & Multipart Guard', () {
    late MockSecureCredentialStorage mockStorage;
    late MockDio mockDio;

    setUp(() {
      mockStorage = MockSecureCredentialStorage();
      mockDio = MockDio();
    });

    test(
      'abort retry and call onAuthFailed when request contains FormData',
      () async {
        bool authFailedCalled = false;
        final interceptor = AuthInterceptor(
          credentialStorage: mockStorage,
          refreshTokenCallback: () async => 'new_valid_token',
          dio: mockDio,
          onAuthFailed: () {
            authFailedCalled = true;
          },
        );

        final handler = TestErrorInterceptorHandler();
        final err = DioException(
          requestOptions: RequestOptions(
            path: '/api/staff/create',
            data: FormData(),
          ),
          response: Response(
            requestOptions: RequestOptions(path: '/api/staff/create'),
            statusCode: 401,
          ),
        );

        await interceptor.onError(err, handler);

        expect(authFailedCalled, isTrue);
        expect(handler.resolvedResponse, isNull);
        expect(handler.forwardedError, isNotNull);
      },
    );

    test('retries at most once and prevents infinite 401 loops', () async {
      bool authFailedCalled = false;
      final interceptor = AuthInterceptor(
        credentialStorage: mockStorage,
        refreshTokenCallback: () async => 'new_valid_token',
        dio: mockDio,
        onAuthFailed: () {
          authFailedCalled = true;
        },
      );

      final handler = TestErrorInterceptorHandler();
      final options = RequestOptions(
        path: '/api/staff/list',
        extra: {'isRetry': true},
      );
      final err = DioException(
        requestOptions: options,
        response: Response(requestOptions: options, statusCode: 401),
      );

      await interceptor.onError(err, handler);

      expect(authFailedCalled, isTrue);
      expect(handler.resolvedResponse, isNull);
    });
  });

  group('AuthRemoteDataSource Backend Refresh Contract', () {
    late MockSecureCredentialStorage mockStorage;
    late MockDio mockDio;

    setUp(() {
      mockStorage = MockSecureCredentialStorage();
      mockDio = MockDio();
    });

    test(
      'refreshToken sends real refreshToken in JSON body and returns rotated AuthToken',
      () async {
        when(
          () => mockStorage.getRefreshToken(),
        ).thenAnswer((_) async => 'stored_refresh_token');

        when(
          () => mockDio.post(
            '/api/Auth/refresh',
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        ).thenAnswer((invocation) async {
          final capturedData =
              invocation.namedArguments[#data] as Map<String, dynamic>?;

          expect(capturedData?['refreshToken'], equals('stored_refresh_token'));

          return Response(
            requestOptions: RequestOptions(path: '/api/Auth/refresh'),
            statusCode: 200,
            data: {
              'accessToken': 'new_jwt_from_backend',
              'refreshToken': 'rotated_refresh_token',
            },
          );
        });

        final dataSource = AuthRemoteDataSource(
          dio: mockDio,
          secureStorage: mockStorage,
        );

        final rotatedToken = await dataSource.refreshToken();
        expect(rotatedToken.accessToken, equals('new_jwt_from_backend'));
        expect(rotatedToken.refreshToken, equals('rotated_refresh_token'));
      },
    );

    test(
      'refreshToken does not send request and throws 401 if refreshToken is empty',
      () async {
        when(() => mockStorage.getRefreshToken()).thenAnswer((_) async => '');

        final dataSource = AuthRemoteDataSource(
          dio: mockDio,
          secureStorage: mockStorage,
        );

        expect(() => dataSource.refreshToken(), throwsA(isA<DioException>()));
        verifyNever(
          () => mockDio.post(
            '/api/Auth/refresh',
            data: any(named: 'data'),
            options: any(named: 'options'),
          ),
        );
      },
    );
  });
}
