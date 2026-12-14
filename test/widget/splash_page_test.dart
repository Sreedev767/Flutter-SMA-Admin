import 'package:admin_app/core/connectivity/connectivity_notifier.dart';
import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/features/authentication/presentation/pages/splash_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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

void main() {
  testWidgets('SplashPage renders brand title and subtitle', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectivityServiceProvider.overrideWithValue(MockConnectivityService()),
        ],
        child: const MaterialApp(
          home: SplashPage(),
        ),
      ),
    );

    await tester.pump();

    expect(find.text('DormIn'), findsOneWidget);
    expect(find.text('Owner · Staff · Occupant App'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
  });
}
