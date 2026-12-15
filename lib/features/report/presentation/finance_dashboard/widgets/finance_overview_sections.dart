import 'package:flutter/material.dart';

import '../../../../../core/design/design.dart';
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
    final c = context.designColors;
    final t = context.designText;
    final share = FinanceAggregations.collectedShare(summary);

    final collected = FinanceFigure(
      label: 'Collected',
      amount: summary.totalReceived,
      valueColor: c.statusPaid.foreground,
    );
    final outstanding = FinanceFigure(
      label: 'Outstanding',
      amount: summary.outstanding,
      valueColor: summary.outstanding > 0 ? c.danger.foreground : c.textPrimary,
    );

    return FinanceSection(
      title: 'Collections & Outstanding',
      description:
          'Payments actually received, compared with the balance guests still owe.',
      child: AppCard(
        padding: const EdgeInsets.all(DesignSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 280) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      collected,
                      const SizedBox(height: DesignSpacing.s12),
                      outstanding,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: collected),
                    const SizedBox(width: DesignSpacing.s16),
                    Expanded(child: outstanding),
                  ],
                );
              },
            ),
            if (share != null) ...[
              const SizedBox(height: DesignSpacing.s16),
              FinanceProgressBar(
                value: share,
                color: c.statusPaid.accent,
                height: 8,
              ),
              const SizedBox(height: DesignSpacing.s8),
              Text(
                '${(share * 100).round()}% of the amount due has been collected',
                style: t.caption.copyWith(color: c.textSecondary).tabular,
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
    final c = context.designColors;
    final t = context.designText;
    final barColors = [
      c.warning.accent,
      c.info.accent,
      c.brandPrimary,
      c.textSecondary,
    ];

    return FinanceSection(
      title: 'Expense Analytics',
      child: topCategories.isEmpty
          ? const FinanceInlineMessage(
              message: 'No expenses recorded for this period.',
            )
          : AppCard(
              padding: const EdgeInsets.all(DesignSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FinanceFigure(label: 'Total spent', amount: totalExpenses),
                  const SizedBox(height: DesignSpacing.s12),
                  for (var i = 0; i < topCategories.length; i++)
                    FinanceShareRow(
                      item: topCategories[i],
                      color: barColors[i % barColors.length],
                    ),
                  if (netResult != null) ...[
                    const SizedBox(height: DesignSpacing.s16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DesignSpacing.s12,
                        vertical: DesignSpacing.s12,
                      ),
                      decoration: DesignRadii.decoration(
                        color: c.surfaceSecondary,
                        radius: DesignRadii.chip,
                        borderColor: c.divider,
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
                                  style: t.bodyStrong.copyWith(
                                    color: c.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Billed revenue minus expenses',
                                  style: t.caption.copyWith(
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: DesignSpacing.s12),
                          Text(
                            CurrencyFormatter.format(netResult),
                            style: t.moneyBody.copyWith(
                              color: netResult! >= 0
                                  ? c.statusPaid.foreground
                                  : c.danger.foreground,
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

  const PaymentMethodsSection({super.key, required this.modes});

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;

    return FinanceSection(
      title: 'Payment Methods',
      child: modes.isEmpty
          ? const FinanceInlineMessage(message: 'No payments logged yet.')
          : AppCard(
              padding: const EdgeInsets.all(DesignSpacing.s16),
              child: Column(
                children: [
                  for (final m in modes)
                    FinanceShareRow(
                      item: m,
                      compact: false,
                      color: m.label == FinanceAggregations.unspecifiedLabel
                          ? c.textSecondary
                          : c.brandPrimary,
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

  const DepositsSection({super.key, this.advance, this.deposits});

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final hasAdvance = advance != null && !advance!.isEmpty;
    final hasDeposits = deposits != null && !deposits!.isEmpty;

    return FinanceSection(
      title: 'Advance & Security Deposits',
      description:
          'Security deposits are refundable and are not counted as revenue.',
      child: !hasAdvance && !hasDeposits
          ? const FinanceInlineMessage(message: 'No advance or deposit records.')
          : AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: DesignSpacing.s16,
                vertical: DesignSpacing.s8,
              ),
              child: Column(
                children: [
                  if (hasAdvance)
                    _MetricRow(
                      label: 'Advance pending',
                      caption:
                          '${CurrencyFormatter.format(advance!.paidAmount)} paid of '
                          '${CurrencyFormatter.format(advance!.totalAmount)} booked',
                      value: CurrencyFormatter.format(
                        advance!.outstandingAmount,
                      ),
                      valueColor: advance!.outstandingAmount > 0
                          ? c.danger.foreground
                          : null,
                    ),
                  if (hasAdvance && hasDeposits)
                    Divider(height: 1, color: c.divider),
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
      if (d.pendingRefunds > 0)
        '${d.pendingRefunds} pending refund${d.pendingRefunds == 1 ? '' : 's'}',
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
    final c = context.designColors;
    final t = context.designText;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: DesignSpacing.s8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: t.bodyStrong.copyWith(color: c.textPrimary)),
                  const SizedBox(height: 2),
                  Text(
                    caption,
                    style: t.caption.copyWith(color: c.textSecondary).tabular,
                  ),
                ],
              ),
            ),
            const SizedBox(width: DesignSpacing.s12),
            Text(
              value,
              style: t.moneyBody.copyWith(color: valueColor ?? c.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
