import 'dart:convert';
import 'package:admin_app/core/network/request_queue/prioritized_offline_request_queue.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late MockFlutterSecureStorage mockStorage;
  late PrioritizedOfflineRequestQueue queue;

  setUp(() {
    mockStorage = MockFlutterSecureStorage();
    queue = PrioritizedOfflineRequestQueue(mockStorage);
  });

  group('PrioritizedOfflineRequestQueue Unit Tests', () {
    test(
      'getQueuedRequests sorts allowlisted requests strictly by priority then createdAt',
      () async {
        final reqLow = QueuedRequest(
          id: '1',
          endpoint: '/api/Staff/CompleteCleaningTask',
          method: 'POST',
          payload: {},
          priority: QueuePriority.low,
          idempotencyKey: 'key1',
          createdAt: DateTime.now(),
        );

        final reqCritical = QueuedRequest(
          id: '2',
          endpoint: '/api/Staff/InsertStaffAttendance',
          method: 'POST',
          payload: {},
          priority: QueuePriority.critical,
          idempotencyKey: 'key2',
          createdAt: DateTime.now(),
        );

        final jsonStr = json.encode([reqLow.toJson(), reqCritical.toJson()]);
        when(
          () => mockStorage.read(key: 'auth_prioritized_offline_request_queue'),
        ).thenAnswer((_) async => jsonStr);

        final results = await queue.getQueuedRequests();

        expect(results.length, equals(2));
        expect(results.first.priority, equals(QueuePriority.critical));
      },
    );

    test(
      'enqueue blocks bed assignment, booking, check-in, and check-out mutations offline',
      () async {
        final blockedEndpoints = [
          '/api/Booking/InsertBooking',
          '/api/Booking/BookingCheckin',
          '/api/Booking/CheckoutBooking',
          '/api/Bed/UpdateBed',
        ];

        for (final ep in blockedEndpoints) {
          final req = QueuedRequest(
            id: 'blocked_$ep',
            endpoint: ep,
            method: 'POST',
            payload: {},
            priority: QueuePriority.critical,
            idempotencyKey: 'k_$ep',
            createdAt: DateTime.now(),
          );
          await expectLater(
            () => queue.enqueue(req),
            throwsA(isA<UnsupportedOfflineActionException>()),
          );
        }
      },
    );
  });
}
