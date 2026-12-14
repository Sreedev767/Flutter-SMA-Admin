import 'package:flutter/material.dart';
import '../../../../../core/design_system/foundation/radius/radius_tokens.dart';
import '../../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../../../core/utils/currency_formatter.dart';
import '../../../domain/entities/revenue_summary.dart';
import '../finance_aggregations.dart';
import 'finance_section.dart';

/// Collected vs Outstanding, shown side by side for direct comparison.
class CollectionsSection extends StatelessWidget {
  final RevenueSummary summary;

  const CollectionsSection({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;
    final share = FinanceAggregations.collectedShare(summary);

    final collected = FinanceFigure(
      label: 'Collected',
      amount: summary.totalReceived,
      valueColor: colors.success,
    );
    final outstanding = FinanceFigure(
      label: 'Outstanding',
      amount: summary.outstanding,
      valueColor: summary.outstanding > 0 ? colors.danger : colors.textPrimary,
    );

    return FinanceSection(
      title: 'Collections & Outstanding',
      description:
          'Payments actually received, compared with the balance guests still owe.',
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadius.borderLg,
          border: Border.all(color: colors.border.withValues(alpha: 0.6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                // Stack on very narrow screens so values never get cramped.
                if (constraints.maxWidth < 280) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [collected, const SizedBox(height: 14), outstanding],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: collected),
                    const SizedBox(width: 16),
                    Expanded(child: outstanding),
                  ],
                );
              },
            ),
            if (share != null) ...[
              const SizedBox(height: 16),
              FinanceProgressBar(value: share, color: colors.success, height: 8),
              const SizedBox(height: 8),
              Text(
                '${(share * 100).round()}% of the amount due has been collected',
                style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The only expense section: total, top categories and net operating result.
class ExpenseSection extends StatelessWidget {
  final List<AmountShare> topCategories;
  final double totalExpenses;

  /// Billed revenue − expenses. Null when the role cannot see revenue.
  final double? netResult;

  const ExpenseSection({
    super.key,
    required this.topCategories,
    required this.totalExpenses,
    this.netResult,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;
    final barColors = [colors.warning, colors.info, colors.brandPrimary, colors.textSecondary];

    return FinanceSection(
      title: 'Expense Analytics',
      child: topCategories.isEmpty
          ? const FinanceInlineMessage(message: 'No expenses recorded for this period.')
          : Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadius.borderLg,
                border: Border.all(color: colors.border.withValues(alpha: 0.6)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FinanceFigure(label: 'Total spent', amount: totalExpenses),
                  const SizedBox(height: 14),
                  for (var i = 0; i < topCategories.length; i++)
                    FinanceShareRow(
                      item: topCategories[i],
                      color: barColors[i % barColors.length],
                    ),
                  if (netResult != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainer,
                        borderRadius: AppRadius.borderMd,
                        border: Border.all(color: colors.border.withValues(alpha: 0.5)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Net operating result',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Billed revenue minus expenses',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            CurrencyFormatter.format(netResult),
                            style: textTheme.titleMedium?.copyWith(
                              color: netResult! >= 0 ? colors.success : colors.danger,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

/// Small, secondary view of how payments were made.
class PaymentMethodsSection extends StatelessWidget {
  final List<AmountShare> modes;

  const PaymentMethodsSection({
    super.key,
    required this.modes,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;

    return FinanceSection(
      title: 'Payment Methods',
      child: modes.isEmpty
          ? const FinanceInlineMessage(message: 'No payments logged yet.')
          : Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadius.borderLg,
                border: Border.all(color: colors.border.withValues(alpha: 0.6)),
              ),
              child: Column(
                children: [
                  for (final m in modes)
                    FinanceShareRow(
                      item: m,
                      compact: false,
                      color: m.label == FinanceAggregations.unspecifiedLabel
                          ? colors.textSecondary
                          : colors.brandPrimary,
                    ),
                ],
              ),
            ),
    );
  }
}

/// Hostel-only overview of advance balances and refundable deposits.
class DepositsSection extends StatelessWidget {
  final AdvanceSummary? advance;
  final DepositSummary? deposits;

  const DepositsSection({
    super.key,
    this.advance,
    this.deposits,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final hasAdvance = advance != null && !advance!.isEmpty;
    final hasDeposits = deposits != null && !deposits!.isEmpty;

    return FinanceSection(
      title: 'Advance & Security Deposits',
      description:
          'Security deposits are refundable and are not counted as revenue.',
      child: !hasAdvance && !hasDeposits
          ? const FinanceInlineMessage(message: 'No advance or deposit records.')
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadius.borderLg,
                border: Border.all(color: colors.border.withValues(alpha: 0.6)),
              ),
              child: Column(
                children: [
                  if (hasAdvance)
                    _MetricRow(
                      label: 'Advance pending',
                      caption:
                          '${CurrencyFormatter.format(advance!.paidAmount)} paid of '
                          '${CurrencyFormatter.format(advance!.totalAmount)} booked',
                      value: CurrencyFormatter.format(advance!.outstandingAmount),
                      valueColor: advance!.outstandingAmount > 0 ? colors.danger : null,
                    ),
                  if (hasAdvance && hasDeposits)
                    Divider(height: 1, color: colors.border.withValues(alpha: 0.5)),
                  if (hasDeposits)
                    _MetricRow(
                      label: 'Deposits held',
                      caption: _depositCaption(deposits!),
                      value: CurrencyFormatter.format(deposits!.held),
                    ),
                ],
              ),
            ),
    );
  }

  String _depositCaption(DepositSummary d) {
    final parts = <String>[
      '${CurrencyFormatter.format(d.refunded)} refunded',
      if (d.pendingRefunds > 0) '${d.pendingRefunds} pending refund${d.pendingRefunds == 1 ? '' : 's'}',
      if (d.unknownStatus > 0) '${d.unknownStatus} status unknown',
    ];
    return parts.join(' · ');
  }
}

class _MetricRow extends StatelessWidget {
  final String label;
  final String caption;
  final String value;
  final Color? valueColor;

  const _MetricRow({
    required this.label,
    required this.caption,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    caption,
                    style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              value,
              style: textTheme.titleMedium?.copyWith(
                color: valueColor ?? colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
