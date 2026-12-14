import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../domain/entities/misc_expense.dart';
import '../../domain/entities/outstanding_advance.dart';
import '../../domain/entities/payment_log.dart';
import '../../domain/entities/revenue_summary.dart';
import '../../domain/entities/security_deposit_report_item.dart';

/// A labelled amount and its share (0–1) of the group total.
class AmountShare {
  final String label;
  final double amount;
  final double share;

  const AmountShare({
    required this.label,
    required this.amount,
    required this.share,
  });
}

class AdvanceSummary {
  final double totalAmount;
  final double paidAmount;
  final double outstandingAmount;

  const AdvanceSummary({
    required this.totalAmount,
    required this.paidAmount,
    required this.outstandingAmount,
  });

  bool get isEmpty =>
      totalAmount == 0 && paidAmount == 0 && outstandingAmount == 0;
}

class DepositSummary {
  final double received;
  final double refunded;
  final double held;
  final int pendingRefunds;

  /// Records whose refund status is null/blank and not flagged refunded.
  final int unknownStatus;

  const DepositSummary({
    required this.received,
    required this.refunded,
    required this.held,
    required this.pendingRefunds,
    required this.unknownStatus,
  });

  bool get isEmpty => received == 0 && pendingRefunds == 0;
}

/// Pure, side-effect free aggregations used by the Finance overview.
/// All functions operate on the complete dataset passed in.
class FinanceAggregations {
  const FinanceAggregations._();

  static const String otherLabel = 'Other';
  static const String unspecifiedLabel = 'Unspecified';

  /// Room / Food / Misc composition of billed revenue (zero parts omitted).
  static List<AmountShare> revenueComposition(RevenueSummary summary) {
    final total = summary.grossRevenue;
    if (total <= 0) return const [];
    final parts = <String, double>{
      'Room': summary.roomRevenue,
      'Food': summary.foodRevenue,
      'Misc': summary.miscRevenue,
    };
    return parts.entries
        .where((e) => e.value > 0)
        .map((e) => AmountShare(
              label: e.key,
              amount: e.value,
              share: e.value / total,
            ))
        .toList();
  }

  /// Share of the amount due that has been collected:
  /// totalReceived / (totalReceived + outstanding). Null when nothing is due.
  static double? collectedShare(RevenueSummary summary) {
    final due = summary.totalReceived + summary.outstanding;
    if (due <= 0) return null;
    return (summary.totalReceived / due).clamp(0.0, 1.0);
  }

  static double totalExpenses(List<MiscExpense> expenses) =>
      expenses.fold(0.0, (s, e) => s + e.amount);

  /// Expense totals grouped by category, largest first. Categories beyond
  /// [limit] are merged into a single "Other" row.
  static List<AmountShare> topExpenseCategories(
    List<MiscExpense> expenses, {
    int limit = 3,
  }) {
    final grouped = <String, double>{};
    for (final e in expenses) {
      final cat = e.category.trim().isEmpty ? 'Miscellaneous' : e.category.trim();
      grouped[cat] = (grouped[cat] ?? 0) + e.amount;
    }
    return _rank(grouped, limit);
  }

  /// Payment amounts grouped by payment mode (null/blank → Unspecified).
  static List<AmountShare> paymentModeShares(
    List<PaymentLog> logs, {
    int limit = 4,
  }) {
    final grouped = <String, double>{};
    for (final log in logs) {
      final raw = log.paymentMode?.trim() ?? '';
      final mode = raw.isEmpty ? unspecifiedLabel : raw;
      grouped[mode] = (grouped[mode] ?? 0) + log.amount;
    }
    return _rank(grouped, limit);
  }

  static AdvanceSummary advanceSummary(List<OutstandingAdvance> items) {
    return AdvanceSummary(
      totalAmount: items.fold(0.0, (s, a) => s + a.totalAmount),
      paidAmount: items.fold(0.0, (s, a) => s + a.paidAmount),
      outstandingAmount: items.fold(0.0, (s, a) => s + a.outstandingAmount),
    );
  }

  /// Security deposits are refundable liabilities, never revenue.
  static DepositSummary depositSummary(List<SecurityDepositReportItem> items) {
    double received = 0;
    double refunded = 0;
    int pending = 0;
    int unknown = 0;

    for (final d in items) {
      received += d.securityDeposit;
      final status = d.refundStatus?.trim().toLowerCase() ?? '';
      final isRefunded = d.isSDRefund == true || status == 'refunded';
      if (isRefunded) {
        refunded += d.securityDeposit;
      } else if (status == 'pending') {
        pending++;
      } else if (status.isEmpty) {
        unknown++;
      }
    }

    return DepositSummary(
      received: received,
      refunded: refunded,
      held: received - refunded,
      pendingRefunds: pending,
      unknownStatus: unknown,
    );
  }

  /// Advance & Security Deposits apply to Hostel properties only, and only
  /// when the role can access at least one of the two underlying reports.
  static bool showDepositsSection({
    required PropertyType propertyType,
    required bool canAccessOutstanding,
    required bool canAccessSecurityDeposit,
  }) {
    return propertyType == PropertyType.hostel &&
        (canAccessOutstanding || canAccessSecurityDeposit);
  }

  static List<AmountShare> _rank(Map<String, double> grouped, int limit) {
    final total = grouped.values.fold(0.0, (s, v) => s + v);
    if (total <= 0) return const [];

    final sorted = grouped.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final result = <AmountShare>[];
    double otherAmount = 0;
    for (var i = 0; i < sorted.length; i++) {
      if (i < limit) {
        result.add(AmountShare(
          label: sorted[i].key,
          amount: sorted[i].value,
          share: sorted[i].value / total,
        ));
      } else {
        otherAmount += sorted[i].value;
      }
    }
    if (otherAmount > 0) {
      result.add(AmountShare(
        label: otherLabel,
        amount: otherAmount,
        share: otherAmount / total,
      ));
    }
    return result;
  }
}

