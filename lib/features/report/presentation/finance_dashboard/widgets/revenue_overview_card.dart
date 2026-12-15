import 'package:flutter/material.dart';

import '../../../../../core/design/design.dart';
import '../../../../../core/utils/currency_formatter.dart';
import '../../../domain/entities/revenue_summary.dart';
import '../finance_aggregations.dart';
import 'finance_section.dart';

/// Primary Finance block: billed revenue and its Room / Food / Misc split.
class RevenueOverviewCard extends StatelessWidget {
  final RevenueSummary summary;
  final VoidCallback onTap;

  const RevenueOverviewCard({
    super.key,
    required this.summary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final composition = FinanceAggregations.revenueComposition(summary);
    final partColors = [c.brandPrimary, c.info.accent, c.warning.accent];

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(
        DesignSpacing.s20,
        DesignSpacing.s20,
        DesignSpacing.s12,
        DesignSpacing.s20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: FinanceFigure(
                  label: 'Billed revenue',
                  amount: summary.grossRevenue,
                  large: true,
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: c.textSecondary),
            ],
          ),
          const SizedBox(height: DesignSpacing.s8),
          Padding(
            padding: const EdgeInsets.only(right: DesignSpacing.s8),
            child: Text(
              'Room, food and miscellaneous charges billed in this period. '
              'This is not the same as cash collected.',
              style: t.caption.copyWith(color: c.textSecondary),
            ),
          ),
          if (composition.isNotEmpty) ...[
            const SizedBox(height: DesignSpacing.s20),
            Padding(
              padding: const EdgeInsets.only(right: DesignSpacing.s8),
              child: _StackedBar(
                shares: composition.map((e) => e.share).toList(),
                colors: partColors,
              ),
            ),
            const SizedBox(height: DesignSpacing.s12),
            Padding(
              padding: const EdgeInsets.only(right: DesignSpacing.s8),
              child: Wrap(
                spacing: DesignSpacing.s20,
                runSpacing: DesignSpacing.s8,
                children: [
                  for (var i = 0; i < composition.length; i++)
                    _LegendItem(
                      color: partColors[i % partColors.length],
                      item: composition[i],
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StackedBar extends StatelessWidget {
  final List<double> shares;
  final List<Color> colors;

  const _StackedBar({required this.shares, required this.colors});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(DesignRadii.pill),
      child: SizedBox(
        height: 8,
        child: Row(
          children: [
            for (var i = 0; i < shares.length; i++)
              Expanded(
                // Minimum flex of 1 keeps very small parts visible.
                flex: (shares[i] * 1000).round().clamp(1, 1000),
                child: Container(
                  margin: EdgeInsets.only(
                    right: i == shares.length - 1 ? 0 : 2,
                  ),
                  color: colors[i % colors.length],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final AmountShare item;

  const _LegendItem({required this.color, required this.item});

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: DesignSpacing.s8),
        Text(item.label, style: t.caption.copyWith(color: c.textSecondary)),
        const SizedBox(width: DesignSpacing.s8),
        Text(
          CurrencyFormatter.format(item.amount, decimal: false),
          style: t.moneyCaption.copyWith(color: c.textPrimary),
        ),
      ],
    );
  }
}
