import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/connectivity/connectivity_notifier.dart';
import '../../../core/security/permissions/permissions_provider.dart';
import '../../authentication/application/auth_notifier.dart';
import '../../dashboard/application/dashboard_notifier.dart';
import '../domain/exceptions/finance_exceptions.dart';
import '../domain/repositories/i_finance_repository.dart';
import '../infrastructure/datasources/finance_remote_data_source.dart';
import '../infrastructure/dtos/finance_dtos.dart';
import '../infrastructure/repositories/finance_repository_impl.dart';
import 'finance_state.dart';

final Provider<FinanceRemoteDataSource> financeRemoteDataSourceProvider =
    Provider<FinanceRemoteDataSource>((ref) {
      return FinanceRemoteDataSource(ref.watch(dioProvider));
    });

final Provider<IFinanceRepository> financeRepositoryProvider =
    Provider<IFinanceRepository>((ref) {
      return FinanceRepositoryImpl(
        remoteDataSource: ref.watch(financeRemoteDataSourceProvider),
        connectivityService: ref.watch(connectivityServiceProvider),
        offlineQueue: ref.watch(prioritizedOfflineQueueProvider),
      );
    });

final StateNotifierProvider<FinanceNotifier, FinanceState>
financeNotifierProvider = StateNotifierProvider<FinanceNotifier, FinanceState>((
  ref,
) {
  final repository = ref.watch(financeRepositoryProvider);
  final activePropId = ref.watch(activePropertyIdProvider) ?? 0;
  final activePropertyName = ref.watch(
    dashboardNotifierProvider.select(
      (s) => s.workspaceContext.propertyName.isNotEmpty
          ? s.workspaceContext.propertyName
          : 'DormIn Property',
    ),
  );

  final notifier = FinanceNotifier(
    repository: repository,
    initialPropertyId: activePropId,
    initialPropertyName: activePropertyName,
  );

  if (activePropId > 0) {
    Future.microtask(
      () => notifier.loadFinanceHub(
        propertyId: activePropId,
        propertyName: activePropertyName,
      ),
    );
  }
  return notifier;
});

class FinanceNotifier extends StateNotifier<FinanceState> {
  final IFinanceRepository _repository;

  FinanceNotifier({
    required this._repository,
    int initialPropertyId = 0,
    String initialPropertyName = 'DormIn Property',
  }) : super(
         FinanceState(
           propertyId: initialPropertyId,
           propertyName: initialPropertyName,
         ),
       );

  void selectSegment(FinanceHubSegment segment) {
    if (state.activeSegment == segment) return;
    state = state.copyWith(activeSegment: segment, clearError: true);
  }

  void selectExpenseCategory(String category) {
    if (state.selectedExpenseCategory == category) return;
    state = state.copyWith(selectedExpenseCategory: category);
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearInfo: true);
  }

  /// Loads all Finance Hub sections in parallel.
  ///
  /// Gracefully isolates HTTP `403` (`PREMIUM_PLAN_REQUIRED` /
  /// `OWNER_ONLY_CAPABILITY`) on P&L endpoints so Staff users can continue
  /// collecting permitted rent dues and logging expenses uninterrupted.
  Future<void> loadFinanceHub({
    int? propertyId,
    String? propertyName,
    bool isRefresh = false,
  }) async {
    final targetPropId = propertyId ?? state.propertyId;
    if (targetPropId <= 0) return;

    state = state.copyWith(
      propertyId: targetPropId,
      propertyName: propertyName ?? state.propertyName,
      isLoading: !isRefresh && state.transactions.isEmpty,
      isRefreshing: isRefresh,
      clearError: true,
    );

    // Best-effort sync of any previously offline-queued expenses first.
    int replayedCount = 0;
    try {
      replayedCount = await _repository.replayQueuedExpenses();
    } catch (_) {
      // Ignore replay errors while offline.
    }

    FinanceSummaryDto summary = state.summary;
    FinanceLockStatus pnlLock = FinanceLockStatus.unlocked;
    List<MonthlyProfitLossPointDto> monthlyPoints = state.monthlyProfitLoss;
    List<PaymentCategorySummaryDto> categories = state.categorySummary;
    List<PaymentLedgerItemDto> transactions = state.transactions;
    List<PendingRentItemDto> pendingRents = state.pendingRents;
    List<PaymentLedgerItemDto> queuedExpenses = const [];
    String? softError;

    await Future.wait([
      // 1. P&L Summary (FINANCE_FULL_PNL)
      _repository
          .fetchPaymentSummary(propertyId: targetPropId)
          .then((res) {
            summary = res;
          })
          .catchError((Object err) {
            if (err is FinanceFeatureLockedException) {
              pnlLock = FinanceLockStatus(
                isLocked: true,
                errorCode: err.errorCode,
                message: err.message,
                requiredFeature: err.requiredFeature ?? 'FINANCE_FULL_PNL',
              );
            } else {
              softError ??= _humanizeError(err);
            }
          }),

      // 2. Monthly Income vs Expense chart (FINANCE_FULL_PNL)
      _repository
          .fetchMonthlyProfitLoss(propertyId: targetPropId)
          .then((res) {
            monthlyPoints = res;
          })
          .catchError((Object err) {
            if (err is FinanceFeatureLockedException) {
              pnlLock = FinanceLockStatus(
                isLocked: true,
                errorCode: err.errorCode,
                message: err.message,
                requiredFeature: err.requiredFeature ?? 'FINANCE_FULL_PNL',
              );
            }
          }),

      // 3. Payment Category Summary (FINANCE_FULL_PNL)
      _repository
          .fetchCategorySummary(propertyId: targetPropId)
          .then((res) {
            categories = res;
          })
          .catchError((Object _) {
            // Non-blocking supplementary breakdown
          }),

      // 4. Ledger Transactions (MenuPayments.View)
      _repository
          .fetchPayments(propertyId: targetPropId, pageNumber: 1, pageSize: 60)
          .then((res) {
            transactions = res;
          })
          .catchError((Object err) {
            if (err is! FinanceFeatureLockedException) {
              softError ??= _humanizeError(err);
            }
          }),

      // 5. Pending Rent Dues (Permitted for Staff with payment collection access)
      _repository
          .fetchPendingPayments(propertyId: targetPropId)
          .then((res) {
            pendingRents = res;
          })
          .catchError((Object err) {
            if (err is! FinanceFeatureLockedException) {
              softError ??= _humanizeError(err);
            }
          }),

      // 6. Locally queued offline expenses
      _repository
          .getQueuedOfflineExpenses(propertyId: targetPropId)
          .then((res) {
            queuedExpenses = res;
          })
          .catchError((Object _) {}),
    ]);

    if (!mounted) return;
    state = state.copyWith(
      isLoading: false,
      isRefreshing: false,
      summary: summary,
      pnlLock: pnlLock,
      monthlyProfitLoss: monthlyPoints,
      categorySummary: categories,
      transactions: transactions,
      pendingRents: pendingRents,
      queuedOfflineExpenses: queuedExpenses,
      errorMessage: softError,
      infoMessage: replayedCount > 0
          ? 'Synced $replayedCount offline expense${replayedCount == 1 ? '' : 's'}.'
          : null,
    );
  }

  /// Fetches live details for a single transaction (`GetPaymentDetails`).
  Future<PaymentLedgerItemDto?> loadPaymentDetails(int paymentId) async {
    if (state.propertyId <= 0 || paymentId <= 0) return null;
    try {
      return await _repository.fetchPaymentDetails(
        propertyId: state.propertyId,
        paymentId: paymentId,
      );
    } catch (_) {
      return null;
    }
  }

  /// Records a tenant rent payment via `POST /api/Payment/AddPayment` and
  /// refreshes the live ledger & pending dues.
  Future<FinanceWriteResult?> recordRentPayment(
    RecordRentPaymentPayload payload,
  ) async {
    state = state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearInfo: true,
    );
    try {
      final result = await _repository.recordRentPayment(payload);
      if (!mounted) return result;
      state = state.copyWith(isSubmitting: false, infoMessage: result.message);
      await loadFinanceHub(propertyId: payload.propertyId, isRefresh: true);
      return result;
    } catch (err) {
      if (!mounted) return null;
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: _humanizeError(err),
      );
      return null;
    }
  }

  /// Logs an operational expense (live or safely queued offline via
  /// `PrioritizedOfflineRequestQueue` with UUID `Idempotency-Key`).
  Future<FinanceWriteResult?> logExpense(LogExpensePayload payload) async {
    state = state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearInfo: true,
    );
    try {
      final result = await _repository.logExpense(payload);
      if (!mounted) return result;

      if (result.queuedOffline) {
        final updatedQueued = [
          result.receiptItem,
          ...state.queuedOfflineExpenses,
        ];
        state = state.copyWith(
          isSubmitting: false,
          queuedOfflineExpenses: updatedQueued,
          infoMessage: result.message,
        );
      } else {
        state = state.copyWith(
          isSubmitting: false,
          infoMessage: result.message,
        );
        await loadFinanceHub(propertyId: payload.propertyId, isRefresh: true);
      }
      return result;
    } catch (err) {
      if (!mounted) return null;
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: _humanizeError(err),
      );
      return null;
    }
  }

  /// Reverses a settled payment via `POST /api/Payment/ReversePayment`
  /// (Credit Note). Settled payments are NEVER deleted.
  Future<ReversePaymentResultDto?> reversePayment({
    required int paymentId,
    required String reason,
    String? referenceNo,
  }) async {
    if (state.propertyId <= 0 || paymentId <= 0) return null;
    state = state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearInfo: true,
    );
    try {
      final result = await _repository.reversePayment(
        ReversePaymentPayload(
          paymentId: paymentId,
          propertyId: state.propertyId,
          reason: reason,
          referenceNo: referenceNo,
        ),
      );
      if (!mounted) return result;
      state = state.copyWith(
        isSubmitting: false,
        infoMessage:
            'Credit Note #${result.reversalPaymentId > 0 ? result.reversalPaymentId : paymentId} issued.',
      );
      await loadFinanceHub(propertyId: state.propertyId, isRefresh: true);
      return result;
    } catch (err) {
      if (!mounted) return null;
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: _humanizeError(err),
      );
      return null;
    }
  }

  String _humanizeError(Object err) {
    if (err is FinanceFeatureLockedException) {
      return err.message;
    }
    if (err is PaymentImmutableException) {
      return err.message;
    }
    if (err is DioException) {
      final data = err.response?.data;
      if (data is Map) {
        final msg = (data['message'] ?? data['Message'] ?? '').toString();
        if (msg.isNotEmpty) return msg;
      }
      if (err.type == DioExceptionType.connectionError ||
          err.type == DioExceptionType.connectionTimeout) {
        return 'Unable to reach DormIn servers. Check your internet connection.';
      }
      return err.message ?? 'Network request failed.';
    }
    return err.toString().replaceFirst('Exception: ', '');
  }
}
