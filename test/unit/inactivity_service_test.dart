import 'package:admin_app/core/security/inactivity_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InactivityService Unit Tests', () {
    test('triggers onInactivityTimeout after configured duration', () async {
      bool didTimeout = false;
      final service = InactivityService(
        timeout: const Duration(milliseconds: 100),
        onInactivityTimeout: () {
          didTimeout = true;
        },
      );

      await Future.delayed(const Duration(milliseconds: 150));

      expect(didTimeout, isTrue);
      service.dispose();
    });

    test('resetTimer delays inactivity timeout trigger', () async {
      bool didTimeout = false;
      final service = InactivityService(
        timeout: const Duration(milliseconds: 150),
        onInactivityTimeout: () {
          didTimeout = true;
        },
      );

      await Future.delayed(const Duration(milliseconds: 80));
      service.userActivityDetected();

      await Future.delayed(const Duration(milliseconds: 80));
      expect(didTimeout, isFalse);

      await Future.delayed(const Duration(milliseconds: 100));
      expect(didTimeout, isTrue);
      service.dispose();
    });

    test(
      'checkInactivityOnResume returns true and triggers timeout when elapsed exceeds timeout',
      () async {
        bool didTimeout = false;
        final service = InactivityService(
          timeout: const Duration(milliseconds: 50),
          onInactivityTimeout: () {
            didTimeout = true;
          },
        );

        await Future.delayed(const Duration(milliseconds: 70));
        final timedOut = service.checkInactivityOnResume();

        expect(timedOut, isTrue);
        expect(didTimeout, isTrue);
        service.dispose();
      },
    );

    test(
      'checkInactivityOnResume returns false when elapsed is within timeout',
      () async {
        bool didTimeout = false;
        final service = InactivityService(
          timeout: const Duration(milliseconds: 200),
          onInactivityTimeout: () {
            didTimeout = true;
          },
        );

        await Future.delayed(const Duration(milliseconds: 50));
        final timedOut = service.checkInactivityOnResume();

        expect(timedOut, isFalse);
        expect(didTimeout, isFalse);
        service.dispose();
      },
    );

    test('checkInactivityOnResume returns true and triggers timeout when elapsed exceeds timeout', () async {
      bool didTimeout = false;
      final service = InactivityService(
        timeout: const Duration(milliseconds: 50),
        onInactivityTimeout: () {
          didTimeout = true;
        },
      );

      await Future.delayed(const Duration(milliseconds: 70));
      final timedOut = service.checkInactivityOnResume();

      expect(timedOut, isTrue);
      expect(didTimeout, isTrue);
      service.dispose();
    });

    test('checkInactivityOnResume returns false when elapsed is within timeout', () async {
      bool didTimeout = false;
      final service = InactivityService(
        timeout: const Duration(milliseconds: 200),
        onInactivityTimeout: () {
          didTimeout = true;
        },
      );

      await Future.delayed(const Duration(milliseconds: 50));
      final timedOut = service.checkInactivityOnResume();

      expect(timedOut, isFalse);
      expect(didTimeout, isFalse);
      service.dispose();
    });
  });
}
