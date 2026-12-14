import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/connectivity/i_connectivity_service.dart';
import '../../../../core/network/request_queue/prioritized_offline_request_queue.dart';
import '../../domain/repositories/i_finance_repository.dart';
import '../datasources/finance_remote_data_source.dart';
import '../dtos/finance_dtos.dart';

/// Live repository implementation wired to `.NET C#` `PaymentController`
/// with offline-safe `PrioritizedOfflineRequestQueue` support strictly for
/// operational expense logging (using UUID `Idempotency-Key`).
class FinanceRepositoryImpl implements IFinanceRepository {
  final FinanceRemoteDataSource _remoteDataSource;
  final IConnectivityService _connectivityService;
  final IPrioritizedOfflineRequestQueue _offlineQueue;
  final Uuid _uuid;

  static const String _offlineExpenseEndpoint = '/api/payment/addexpense';

  FinanceRepositoryImpl({
    required this._remoteDataSource,
    required this._connectivityService,
    required this._offlineQueue,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  @override
  Future<List<PaymentLedgerItemDto>> fetchPayments({
    required int propertyId,
    int pageNumber = 1,
    int pageSize = 50,
    String? paymentType,
    String? category,
    String? search,
  }) async {
    final rows = await _remoteDataSource.listPayments(
      propertyId: propertyId,
      pageNumber: pageNumber,
      pageSize: pageSize,
      paymentType: paymentType,
      category: category,
      search: search,
    );
    return rows.map(PaymentLedgerItemDto.fromApiMap).toList(growable: false);
  }

  @override
  Future<FinanceSummaryDto> fetchPaymentSummary({
    required int propertyId,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final raw = await _remoteDataSource.listPaymentSummary(
      propertyId: propertyId,
      fromDate: fromDate,
      toDate: toDate,
    );
    return FinanceSummaryDto.fromApiMap(raw);
  }

  @override
  Future<PaymentLedgerItemDto?> fetchPaymentDetails({
    required int propertyId,
    required int paymentId,
  }) async {
    final raw = await _remoteDataSource.getPaymentDetails(
      propertyId: propertyId,
      paymentId: paymentId,
    );
    if (raw == null) return null;
    return PaymentLedgerItemDto.fromApiMap(raw);
  }

  @override
  Future<List<PaymentCategorySummaryDto>> fetchCategorySummary({
    required int propertyId,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final rows = await _remoteDataSource.listPaymentCategorySummary(
      propertyId: propertyId,
      fromDate: fromDate,
      toDate: toDate,
    );
    return rows
        .map(PaymentCategorySummaryDto.fromApiMap)
        .toList(growable: false);
  }

  @override
  Future<List<MonthlyProfitLossPointDto>> fetchMonthlyProfitLoss({
    required int propertyId,
    int months = 6,
  }) async {
    final rows = await _remoteDataSource.listMonthlyProfitLoss(
      propertyId: propertyId,
      months: months,
    );
    return rows
        .map(MonthlyProfitLossPointDto.fromApiMap)
        .toList(growable: false);
  }

  @override
  Future<List<PaymentLedgerItemDto>> fetchPaymentLogs({
    required int propertyId,
    int pageNumber = 1,
    int pageSize = 50,
  }) async {
    final rows = await _remoteDataSource.getPaymentLogs(
      propertyId: propertyId,
      pageNumber: pageNumber,
      pageSize: pageSize,
    );
    return rows.map(PaymentLedgerItemDto.fromApiMap).toList(growable: false);
  }

  @override
  Future<List<PendingRentItemDto>> fetchPendingPayments({
    required int propertyId,
  }) async {
    final rows = await _remoteDataSource.listPendingPayments(
      propertyId: propertyId,
    );
    return rows.map(PendingRentItemDto.fromApiMap).toList(growable: false);
  }

  @override
  Future<List<PaymentLedgerItemDto>> fetchFeeHistory({
    required int propertyId,
    int? bookingId,
  }) async {
    final rows = await _remoteDataSource.getFeeHistory(
      propertyId: propertyId,
      bookingId: bookingId,
    );
    return rows.map(PaymentLedgerItemDto.fromApiMap).toList(growable: false);
  }

  @override
  Future<FinanceWriteResult> recordRentPayment(
    RecordRentPaymentPayload payload,
  ) async {
    final idempotencyKey = _uuid.v4();
    final paymentId = await _remoteDataSource.addPayment(
      payload.toSpParameterMap(),
      idempotencyKey: idempotencyKey,
    );

    final receipt = PaymentLedgerItemDto(
      paymentId: paymentId,
      receiptNumber: paymentId > 0
          ? 'RCP-$paymentId'
          : 'RCP-${DateTime.now().millisecondsSinceEpoch % 100000}',
      propertyId: payload.propertyId,
      bookingId: payload.bookingId,
      tenantName: payload.tenantName,
      tenantPhone: payload.tenantPhone,
      roomNumber: payload.roomNumber,
      bedNumber: payload.bedNumber,
      amount: payload.amount,
      paymentMode: payload.paymentMode,
      paymentType: 'Income',
      category: payload.category,
      status: 'Paid',
      transactionRef: payload.transactionRef?.trim() ?? '',
      paymentDate: payload.paymentDate,
      notes: payload.notes?.trim() ?? '',
    );

    return FinanceWriteResult(
      paymentId: paymentId,
      queuedOffline: false,
      idempotencyKey: idempotencyKey,
      message: 'Payment recorded successfully.',
      receiptItem: receipt,
    );
  }

  @override
  Future<FinanceWriteResult> logExpense(
    LogExpensePayload payload, {
    bool allowOfflineQueue = true,
  }) async {
    final idempotencyKey = _uuid.v4();
    final spParam = payload.toSpParameterMap();

    Future<FinanceWriteResult> queueLocally() async {
      final request = QueuedRequest(
        id: idempotencyKey,
        endpoint: _offlineExpenseEndpoint,
        method: 'POST',
        payload: spParam,
        priority: QueuePriority.high,
        idempotencyKey: idempotencyKey,
        createdAt: DateTime.now(),
      );
      await _offlineQueue.enqueue(request);

      final queuedItem = PaymentLedgerItemDto(
        paymentId: 0,
        receiptNumber: 'QUEUED',
        propertyId: payload.propertyId,
        tenantName: payload.vendorName?.trim() ?? '',
        amount: payload.amount,
        paymentMode: payload.paymentMode,
        paymentType: 'Expense',
        category: FinanceExpenseCategories.normalize(payload.category),
        status: 'Queued Offline',
        transactionRef: payload.referenceNo?.trim() ?? '',
        paymentDate: payload.expenseDate,
        notes: payload.description.trim(),
        queuedOffline: true,
      );

      return FinanceWriteResult(
        paymentId: 0,
        queuedOffline: true,
        idempotencyKey: idempotencyKey,
        message:
            'Offline mode: expense queued safely and will sync automatically when back online.',
        receiptItem: queuedItem,
      );
    }

    final isOnline = await _connectivityService.hasInternetConnection();
    if (!isOnline && allowOfflineQueue) {
      return queueLocally();
    }

    try {
      final paymentId = await _remoteDataSource.addPayment(
        spParam,
        idempotencyKey: idempotencyKey,
      );

      final item = PaymentLedgerItemDto(
        paymentId: paymentId,
        receiptNumber: paymentId > 0 ? 'EXP-$paymentId' : 'EXP-RECORDED',
        propertyId: payload.propertyId,
        tenantName: payload.vendorName?.trim() ?? '',
        amount: payload.amount,
        paymentMode: payload.paymentMode,
        paymentType: 'Expense',
        category: FinanceExpenseCategories.normalize(payload.category),
        status: 'Paid',
        transactionRef: payload.referenceNo?.trim() ?? '',
        paymentDate: payload.expenseDate,
        notes: payload.description.trim(),
      );

      return FinanceWriteResult(
        paymentId: paymentId,
        queuedOffline: false,
        idempotencyKey: idempotencyKey,
        message: 'Expense logged successfully.',
        receiptItem: item,
      );
    } on DioException catch (e) {
      final isConnectivityError =
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout;
      if (allowOfflineQueue && isConnectivityError) {
        return queueLocally();
      }
      rethrow;
    }
  }

  @override
  Future<ReversePaymentResultDto> reversePayment(
    ReversePaymentPayload payload,
  ) {
    final idempotencyKey = _uuid.v4();
    return _remoteDataSource.reversePayment(
      payload,
      idempotencyKey: idempotencyKey,
    );
  }

  @override
  Future<List<PaymentLedgerItemDto>> getQueuedOfflineExpenses({
    required int propertyId,
  }) async {
    final queued = await _offlineQueue.getQueuedRequests();
    return queued
        .where(
          (req) =>
              req.endpoint.toLowerCase().endsWith(_offlineExpenseEndpoint) &&
              (req.payload['propertyId'] == propertyId ||
                  req.payload['PropertyId'] == propertyId ||
                  propertyId <= 0),
        )
        .map((req) {
          final map = Map<String, dynamic>.from(req.payload)
            ..['QueuedOffline'] = true
            ..['Status'] = 'Queued Offline'
            ..['ReceiptNumber'] = 'QUEUED';
          return PaymentLedgerItemDto.fromApiMap(map);
        })
        .toList(growable: false);
  }

  @override
  Future<int> replayQueuedExpenses() async {
    final isOnline = await _connectivityService.hasInternetConnection();
    if (!isOnline) return 0;

    int syncedCount = 0;
    await _offlineQueue.replayQueue((req) async {
      if (!req.endpoint.toLowerCase().endsWith(_offlineExpenseEndpoint)) {
        return false;
      }
      try {
        await _remoteDataSource.addPayment(
          req.payload,
          idempotencyKey: req.idempotencyKey,
        );
        syncedCount++;
        return true;
      } catch (_) {
        return false;
      }
    });
    return syncedCount;
  }
}
