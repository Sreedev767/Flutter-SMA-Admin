import '../infrastructure/dtos/finance_dtos.dart';

/// Four Apple HIG segmented sections housed inside `/finance`.
enum FinanceHubSegment {
  overview('Overview'),
  rentAndDues('Rent & Dues'),
  expenses('Expenses'),
  reports('Reports');

  final String label;
  const FinanceHubSegment(this.label);
}

/// Captures per-section HTTP `403` lock info (`PREMIUM_PLAN_REQUIRED` /
/// `OWNER_ONLY_CAPABILITY` / `PERMISSION_DENIED`) so restricted analytics
/// display [IosPremiumLockBanner] without breaking permitted rent collection.
class FinanceLockStatus {
  final bool isLocked;
  final String errorCode;
  final String message;
  final String? requiredFeature;

  const FinanceLockStatus({
    this.isLocked = false,
    this.errorCode = '',
    this.message = '',
    this.requiredFeature,
  });

  static const FinanceLockStatus unlocked = FinanceLockStatus();
}

class FinanceState {
  final FinanceHubSegment activeSegment;
  final int propertyId;
  final String propertyName;
  final bool isLoading;
  final bool isRefreshing;
  final bool isSubmitting;

  final FinanceSummaryDto summary;
  final FinanceLockStatus pnlLock;
  final List<MonthlyProfitLossPointDto> monthlyProfitLoss;
  final List<PaymentCategorySummaryDto> categorySummary;
  final List<PaymentLedgerItemDto> transactions;
  final List<PendingRentItemDto> pendingRents;
  final List<PaymentLedgerItemDto> queuedOfflineExpenses;

  final String selectedExpenseCategory;
  final String? errorMessage;
  final String? infoMessage;

  const FinanceState({
    this.activeSegment = FinanceHubSegment.overview,
    this.propertyId = 0,
    this.propertyName = 'DormIn Property',
    this.isLoading = false,
    this.isRefreshing = false,
    this.isSubmitting = false,
    this.summary = const FinanceSummaryDto(),
    this.pnlLock = FinanceLockStatus.unlocked,
    this.monthlyProfitLoss = const [],
    this.categorySummary = const [],
    this.transactions = const [],
    this.pendingRents = const [],
    this.queuedOfflineExpenses = const [],
    this.selectedExpenseCategory = 'All',
    this.errorMessage,
    this.infoMessage,
  });

  List<PaymentLedgerItemDto> get allExpenses {
    final liveExpenses = transactions.where((t) => t.isExpense).toList();
    return [...queuedOfflineExpenses, ...liveExpenses];
  }

  List<PaymentLedgerItemDto> get filteredExpenses {
    final items = allExpenses;
    if (selectedExpenseCategory == 'All') return items;
    return items
        .where((e) => e.category == selectedExpenseCategory)
        .toList(growable: false);
  }

  double get totalFilteredExpenses =>
      filteredExpenses.fold(0.0, (sum, item) => sum + item.amount);

  double get totalPendingRentAmount =>
      pendingRents.fold(0.0, (sum, item) => sum + item.dueAmount);

  int get overdueRentCount => pendingRents.where((r) => r.isOverdue).length;

  /// Derives a fallback summary from live transactions & pending dues if the
  /// backend returns zeros or omits cash/digital splits.
  FinanceSummaryDto get effectiveSummary {
    if (summary.totalCollected > 0 ||
        summary.totalExpenses > 0 ||
        summary.pendingDues > 0) {
      return summary;
    }
    double collected = 0;
    double expenses = 0;
    double cash = 0;
    double upi = 0;
    double bank = 0;
    double card = 0;

    for (final tx in transactions) {
      if (tx.isReversed || tx.isReversal) continue;
      if (tx.isExpense) {
        expenses += tx.amount;
      } else if (tx.isSettled) {
        collected += tx.amount;
        final mode = tx.paymentMode.toLowerCase();
        if (mode.contains('cash')) {
          cash += tx.amount;
        } else if (mode.contains('bank') ||
            mode.contains('neft') ||
            mode.contains('imps')) {
          bank += tx.amount;
        } else if (mode.contains('card')) {
          card += tx.amount;
        } else {
          upi += tx.amount;
        }
      }
    }

    final pending = totalPendingRentAmount;
    return FinanceSummaryDto(
      totalCollected: collected,
      pendingDues: pending,
      totalExpenses: expenses,
      netProfit: collected - expenses,
      cashTotal: cash,
      upiTotal: upi,
      bankTotal: bank,
      cardTotal: card,
    );
  }

  FinanceState copyWith({
    FinanceHubSegment? activeSegment,
    int? propertyId,
    String? propertyName,
    bool? isLoading,
    bool? isRefreshing,
    bool? isSubmitting,
    FinanceSummaryDto? summary,
    FinanceLockStatus? pnlLock,
    List<MonthlyProfitLossPointDto>? monthlyProfitLoss,
    List<PaymentCategorySummaryDto>? categorySummary,
    List<PaymentLedgerItemDto>? transactions,
    List<PendingRentItemDto>? pendingRents,
    List<PaymentLedgerItemDto>? queuedOfflineExpenses,
    String? selectedExpenseCategory,
    String? errorMessage,
    bool clearError = false,
    String? infoMessage,
    bool clearInfo = false,
  }) {
    return FinanceState(
      activeSegment: activeSegment ?? this.activeSegment,
      propertyId: propertyId ?? this.propertyId,
      propertyName: propertyName ?? this.propertyName,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      summary: summary ?? this.summary,
      pnlLock: pnlLock ?? this.pnlLock,
      monthlyProfitLoss: monthlyProfitLoss ?? this.monthlyProfitLoss,
      categorySummary: categorySummary ?? this.categorySummary,
      transactions: transactions ?? this.transactions,
      pendingRents: pendingRents ?? this.pendingRents,
      queuedOfflineExpenses:
          queuedOfflineExpenses ?? this.queuedOfflineExpenses,
      selectedExpenseCategory:
          selectedExpenseCategory ?? this.selectedExpenseCategory,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
    );
  }
}
