import 'package:admin_app/core/connectivity/connectivity_notifier.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/features/account/presentation/pages/settings_page.dart';
import 'package:admin_app/features/authentication/application/auth_notifier.dart';
import 'package:admin_app/features/authentication/application/auth_state.dart';
import 'package:admin_app/features/authentication/domain/entities/biometric_status.dart';
import 'package:admin_app/features/authentication/domain/entities/user_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockConnectivityService implements IConnectivityService {
  @override
  Stream<ConnectivityStatus> get onConnectivityChanged => const Stream.empty();

  @override
  Future<bool> hasInternetConnection() async => true;

  @override
  Future<ConnectivityStatus> checkStatus() async => ConnectivityStatus.online;

  @override
  void dispose() {}
}

class _FakeAuthNotifier extends StateNotifier<AuthState>
    implements AuthNotifier {
  _FakeAuthNotifier(super.state);

  @override
  Future<bool> enableBiometrics() async {
    state = state.copyWith(isBiometricEnabled: true);
    return true;
  }

  @override
  Future<void> disableBiometrics() async {
    state = state.copyWith(isBiometricEnabled: false);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'SettingsPage renders live Biometric Lock CupertinoSwitch when supported',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            connectivityServiceProvider.overrideWithValue(
              MockConnectivityService(),
            ),
            authNotifierProvider.overrideWith(
              (ref) => _FakeAuthNotifier(
                const AuthState(
                  status: AuthStatus.authenticated,
                  user: UserModel.empty(),
                  accessToken: 'token',
                  biometricAvailability: BiometricAvailability.available,
                  isBiometricEnabled: false,
                ),
              ),
            ),
          ],
          child: const MaterialApp(home: SettingsPage()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Biometric Lock'), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.lock_shield), findsOneWidget);

      final switchFinder = find.byWidgetPredicate(
        (widget) =>
            widget is CupertinoSwitch &&
            widget.value == false &&
            widget.onChanged != null,
      );
      expect(switchFinder, findsWidgets);
    },
  );
}
