import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:admin_app/core/connectivity/connectivity_status.dart';
import 'package:admin_app/core/connectivity/i_connectivity_service.dart';
import 'package:admin_app/core/network/request_queue/prioritized_offline_request_queue.dart';
import 'package:admin_app/features/finance/application/finance_notifier.dart';
import 'package:admin_app/features/finance/application/finance_state.dart';
import 'package:admin_app/features/finance/domain/exceptions/finance_exceptions.dart';
import 'package:admin_app/features/finance/infrastructure/datasources/finance_remote_data_source.dart';
import 'package:admin_app/features/finance/infrastructure/dtos/finance_dtos.dart';
import 'package:admin_app/features/finance/infrastructure/repositories/finance_repository_impl.dart';
import 'package:admin_app/features/finance/infrastructure/services/finance_pdf_service.dart';

class _StubConnectivity implements IConnectivityService {
  bool online;
  _StubConnectivity({this.online = true});

  @override
  Future<ConnectivityStatus> checkStatus() async =>
      online ? ConnectivityStatus.online : ConnectivityStatus.offline;

  @override
  void dispose() {}

  @override
  Future<bool> hasInternetConnection() async => online;

  @override
  Stream<ConnectivityStatus> get onConnectivityChanged => const Stream.empty();
}

class _InMemoryOfflineQueue implements IPrioritizedOfflineRequestQueue {
  final List<QueuedRequest> _items = [];

  @override
  Future<void> clearQueue() async => _items.clear();

  @override
  Future<void> enqueue(QueuedRequest request) async {
    if (!OfflineQueuePolicy.isEndpointAllowedOffline(request.endpoint)) {
      throw UnsupportedOfflineActionException(request.endpoint);
    }
    if (_items.any((e) => e.idempotencyKey == request.idempotencyKey)) return;
    _items.add(request);
  }

  @override
  Future<List<QueuedRequest>> getQueuedRequests() async =>
      List<QueuedRequest>.from(_items);

  @override
  Future<void> removeRequest(String id) async =>
      _items.removeWhere((e) => e.id == id);

  @override
  Future<void> replayQueue(
    Future<bool> Function(QueuedRequest request) executor,
  ) async {
    final copy = List<QueuedRequest>.from(_items);
    for (final req in copy) {
      final ok = await executor(req);
      if (ok) {
        _items.removeWhere((e) => e.id == req.id);
      }
    }
  }
}

class _FakeHttpAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;

  _FakeHttpAdapter(this.handler);

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return handler(options);
  }
}

ResponseBody _jsonResponse(Object body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  group('FinanceRepositoryImpl', () {
    test(
      'maps 403 PREMIUM_PLAN_REQUIRED on P&L summary while ListPendingPayments still succeeds',
      () async {
        final dio = Dio(BaseOptions(baseUrl: 'https://api.dormin.test'));
        dio.httpClientAdapter = _FakeHttpAdapter((options) async {
          if (options.path.endsWith('/api/Payment/ListPaymentSummary')) {
            return _jsonResponse({
              'success': false,
              'errorCode': 'PREMIUM_PLAN_REQUIRED',
              'requiredFeature': 'FINANCE_FULL_PNL',
              'message': 'Upgrade to Premium to view full P&L analytics.',
            }, statusCode: 403);
          }
          if (options.path.endsWith('/api/Payment/ListPendingPayments')) {
            return _jsonResponse([
              {
                'result': jsonEncode([
                  {
                    'PaymentId': 901,
                    'BookingId': 42,
                    'PropertyId': 7,
                    'TenantName': 'Aarav Sharma',
                    'TenantPhone': '9876543210',
                    'RoomNumber': '101',
                    'BedNumber': 'A',
                    'DueAmount': 8500,
                    'DaysOverdue': 4,
                    'BillingPeriod': 'April 2026',
                  },
                ]),
              },
            ]);
          }
          return _jsonResponse([]);
        });

        final repo = FinanceRepositoryImpl(
          remoteDataSource: FinanceRemoteDataSource(dio),
          connectivityService: _StubConnectivity(online: true),
          offlineQueue: _InMemoryOfflineQueue(),
        );

        await expectLater(
          repo.fetchPaymentSummary(propertyId: 7),
          throwsA(
            isA<FinanceFeatureLockedException>()
                .having((e) => e.isPremiumPlanRequired, 'premium', true)
                .having((e) => e.requiredFeature, 'feature', 'FINANCE_FULL_PNL'),
          ),
        );

        final pending = await repo.fetchPendingPayments(propertyId: 7);
        expect(pending, hasLength(1));
        expect(pending.first.tenantName, 'Aarav Sharma');
        expect(pending.first.dueAmount, 8500);
        expect(pending.first.isOverdue, true);
      },
    );

    test(
      'ReversePayment posts direct JSON body with Idempotency-Key and maps 409 PAYMENT_ALREADY_REVERSED',
      () async {
        String? capturedIdempotencyKey;
        Map<String, dynamic>? capturedBody;
        int callCount = 0;

        final dio = Dio(BaseOptions(baseUrl: 'https://api.dormin.test'));
        dio.httpClientAdapter = _FakeHttpAdapter((options) async {
          if (options.path.endsWith('/api/Payment/ReversePayment')) {
            callCount++;
            capturedIdempotencyKey =
                options.headers['Idempotency-Key']?.toString();
            capturedBody = Map<String, dynamic>.from(options.data as Map);

            if (callCount == 1) {
              return _jsonResponse({
                'success': true,
                'reversalPaymentId': 555,
                'originalPaymentId': 120,
                'propertyId': 7,
                'reversedAmount': 8500,
                'reason': 'Duplicate UPI entry',
              });
            }
            return _jsonResponse({
              'success': false,
              'errorCode': 'PAYMENT_ALREADY_REVERSED',
              'message': 'This payment has already been reversed.',
            }, statusCode: 409);
          }
          return _jsonResponse({});
        });

        final repo = FinanceRepositoryImpl(
          remoteDataSource: FinanceRemoteDataSource(dio),
          connectivityService: _StubConnectivity(online: true),
          offlineQueue: _InMemoryOfflineQueue(),
        );

        final result = await repo.reversePayment(
          const ReversePaymentPayload(
            paymentId: 120,
            propertyId: 7,
            reason: 'Duplicate UPI entry',
          ),
        );

        expect(result.success, true);
        expect(result.reversalPaymentId, 555);
        expect(result.reversedAmount, 8500);
        expect(capturedIdempotencyKey, isNotNull);
        expect(capturedIdempotencyKey, isNotEmpty);
        expect(capturedBody?['paymentId'], 120);
        expect(capturedBody?['propertyId'], 7);
        expect(capturedBody?['reason'], 'Duplicate UPI entry');

        await expectLater(
          repo.reversePayment(
            const ReversePaymentPayload(
              paymentId: 120,
              propertyId: 7,
              reason: 'Duplicate UPI entry',
            ),
          ),
          throwsA(
            isA<PaymentImmutableException>().having(
              (e) => e.isAlreadyReversed,
              'alreadyReversed',
              true,
            ),
          ),
        );
      },
    );

    test(
      'logExpense queues offline via PrioritizedOfflineRequestQueue and replays with original Idempotency-Key',
      () async {
        final connectivity = _StubConnectivity(online: false);
        final queue = _InMemoryOfflineQueue();
        final replayedKeys = <String>[];

        final dio = Dio(BaseOptions(baseUrl: 'https://api.dormin.test'));
        dio.httpClientAdapter = _FakeHttpAdapter((options) async {
          if (options.path.endsWith('/api/Payment/AddPayment')) {
            final key = options.headers['Idempotency-Key']?.toString() ?? '';
            replayedKeys.add(key);
            return _jsonResponse([
              {
                'result': jsonEncode([
                  {'PaymentId': 777},
                ]),
              },
            ]);
          }
          return _jsonResponse([]);
        });

        final repo = FinanceRepositoryImpl(
          remoteDataSource: FinanceRemoteDataSource(dio),
          connectivityService: connectivity,
          offlineQueue: queue,
        );

        final writeRes = await repo.logExpense(
          LogExpensePayload(
            propertyId: 7,
            category: 'EB/Electricity',
            amount: 3200,
            paymentMode: 'UPI',
            description: 'BESCOM Meter #2',
            expenseDate: DateTime(2026, 4, 12),
          ),
        );

        expect(writeRes.queuedOffline, true);
        expect(writeRes.idempotencyKey, isNotEmpty);

        final queuedItems = await repo.getQueuedOfflineExpenses(propertyId: 7);
        expect(queuedItems, hasLength(1));
        expect(queuedItems.first.category, 'EB/Electricity');
        expect(queuedItems.first.queuedOffline, true);

        // Come back online and replay
        connectivity.online = true;
        final synced = await repo.replayQueuedExpenses();
        expect(synced, 1);
        expect(replayedKeys, [writeRes.idempotencyKey]);
        expect(await repo.getQueuedOfflineExpenses(propertyId: 7), isEmpty);
      },
    );
  });

  group('FinanceNotifier', () {
    test(
      'isolates 403 P&L lock while still loading ledger transactions and pending rents',
      () async {
        final dio = Dio(BaseOptions(baseUrl: 'https://api.dormin.test'));
        dio.httpClientAdapter = _FakeHttpAdapter((options) async {
          if (options.path.endsWith('/api/Payment/ListPaymentSummary') ||
              options.path.endsWith('/api/Payment/ListMonthlyProfitLoss')) {
            return _jsonResponse({
              'success': false,
              'errorCode': 'PREMIUM_PLAN_REQUIRED',
              'requiredFeature': 'FINANCE_FULL_PNL',
              'message': 'Premium plan required for full P&L.',
            }, statusCode: 403);
          }
          if (options.path.endsWith('/api/Payment/ListPayment')) {
            return _jsonResponse([
              {
                'result': jsonEncode([
                  {
                    'PaymentId': 11,
                    'PropertyId': 7,
                    'TenantName': 'Meera Nair',
                    'Amount': 9000,
                    'PaymentMode': 'UPI',
                    'PaymentType': 'Income',
                    'Category': 'Rent',
                    'Status': 'Paid',
                  },
                  {
                    'PaymentId': 12,
                    'PropertyId': 7,
                    'Amount': 1500,
                    'PaymentMode': 'Cash',
                    'PaymentType': 'Expense',
                    'Category': 'Water',
                    'Notes': 'Water tanker load',
                    'Status': 'Paid',
                  },
                ]),
              },
            ]);
          }
          if (options.path.endsWith('/api/Payment/ListPendingPayments')) {
            return _jsonResponse([
              {
                'result': jsonEncode([
                  {
                    'PaymentId': 905,
                    'BookingId': 51,
                    'PropertyId': 7,
                    'TenantName': 'Rohan Verma',
                    'RoomNumber': '203',
                    'BedNumber': 'B',
                    'DueAmount': 7500,
                    'DaysOverdue': 2,
                  },
                ]),
              },
            ]);
          }
          return _jsonResponse([]);
        });

        final repo = FinanceRepositoryImpl(
          remoteDataSource: FinanceRemoteDataSource(dio),
          connectivityService: _StubConnectivity(online: true),
          offlineQueue: _InMemoryOfflineQueue(),
        );

        final notifier = FinanceNotifier(
          repository: repo,
          initialPropertyId: 7,
          initialPropertyName: 'Sunrise Residency',
        );

        await notifier.loadFinanceHub(propertyId: 7);

        expect(notifier.state.pnlLock.isLocked, true);
        expect(notifier.state.pnlLock.errorCode, 'PREMIUM_PLAN_REQUIRED');
        expect(notifier.state.transactions, hasLength(2));
        expect(notifier.state.pendingRents, hasLength(1));
        expect(notifier.state.totalPendingRentAmount, 7500);
        expect(notifier.state.errorMessage, isNull);

        notifier.selectSegment(FinanceHubSegment.expenses);
        expect(notifier.state.activeSegment, FinanceHubSegment.expenses);
        notifier.selectExpenseCategory('Water');
        expect(notifier.state.filteredExpenses, hasLength(1));
        expect(notifier.state.filteredExpenses.first.notes, 'Water tanker load');
      },
    );
  });

  group('FinancePdfService & WhatsAppFinanceHelper', () {
    test('builds valid PDF bytes for Payment Receipt and Reversal Credit Note', () async {
      final payment = PaymentLedgerItemDto(
        paymentId: 404,
        receiptNumber: 'RCP-404',
        propertyId: 7,
        bookingId: 88,
        tenantName: 'Priya Menon',
        roomNumber: '302',
        bedNumber: 'A',
        amount: 9500,
        paymentMode: 'UPI',
        paymentType: 'Income',
        category: 'Rent',
        status: 'Paid',
        transactionRef: 'UTR99887766',
        paymentDate: DateTime(2026, 4, 10),
        invoiceNumber: 'INV-2026-0041',
        gstNumber: '29ABCDE1234F1Z5',
        gstAmount: 950,
      );

      final receiptBytes = await FinancePdfService.buildPaymentReceiptPdf(
        propertyName: 'Sunrise Residency',
        payment: payment,
      );
      expect(receiptBytes.length, greaterThan(500));
      expect(String.fromCharCodes(receiptBytes.take(5)), '%PDF-');

      final creditNoteBytes = await FinancePdfService.buildReversalCreditNotePdf(
        propertyName: 'Sunrise Residency',
        originalPayment: payment,
        reversal: const ReversePaymentResultDto(
          success: true,
          reversalPaymentId: 405,
          originalPaymentId: 404,
          propertyId: 7,
          reversedAmount: 9500,
          reason: 'Duplicate payment logged',
          referenceNo: 'REV-405',
        ),
      );
      expect(creditNoteBytes.length, greaterThan(500));
      expect(String.fromCharCodes(creditNoteBytes.take(5)), '%PDF-');
    });

    test('formats polite WhatsApp rent reminder message', () {
      final msg = WhatsAppFinanceHelper.buildRentReminderMessage(
        tenantName: 'Aarav Sharma',
        propertyName: 'Sunrise Residency',
        dueAmount: 8500,
        roomBedLabel: 'Room 101 / Bed A',
        dueDateLabel: '05 Apr 2026',
      );
      expect(msg, contains('Aarav Sharma'));
      expect(msg, contains('Sunrise Residency'));
      expect(msg, contains('Rs. 8,500'));
      expect(msg, contains('Room 101 / Bed A'));
    });
  });
}
