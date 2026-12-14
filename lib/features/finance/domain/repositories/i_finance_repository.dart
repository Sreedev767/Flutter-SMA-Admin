import '../../infrastructure/dtos/finance_dtos.dart';

/// Clean Architecture contract for the Unified Finance & Payments Hub.
abstract class IFinanceRepository {
  Future<List<PaymentLedgerItemDto>> fetchPayments({
    required int propertyId,
    int pageNumber = 1,
    int pageSize = 50,
    String? paymentType,
    String? category,
    String? search,
  });

  Future<FinanceSummaryDto> fetchPaymentSummary({
    required int propertyId,
    DateTime? fromDate,
    DateTime? toDate,
  });

  Future<PaymentLedgerItemDto?> fetchPaymentDetails({
    required int propertyId,
    required int paymentId,
  });

  Future<List<PaymentCategorySummaryDto>> fetchCategorySummary({
    required int propertyId,
    DateTime? fromDate,
    DateTime? toDate,
  });

  Future<List<MonthlyProfitLossPointDto>> fetchMonthlyProfitLoss({
    required int propertyId,
    int months = 6,
  });

  Future<List<PaymentLedgerItemDto>> fetchPaymentLogs({
    required int propertyId,
    int pageNumber = 1,
    int pageSize = 50,
  });

  Future<List<PendingRentItemDto>> fetchPendingPayments({
    required int propertyId,
  });

  Future<List<PaymentLedgerItemDto>> fetchFeeHistory({
    required int propertyId,
    int? bookingId,
  });

  Future<FinanceWriteResult> recordRentPayment(
    RecordRentPaymentPayload payload,
  );

  Future<FinanceWriteResult> logExpense(
    LogExpensePayload payload, {
    bool allowOfflineQueue = true,
  });

  Future<ReversePaymentResultDto> reversePayment(
    ReversePaymentPayload payload,
  );

  Future<List<PaymentLedgerItemDto>> getQueuedOfflineExpenses({
    required int propertyId,
  });

  Future<int> replayQueuedExpenses();
}
