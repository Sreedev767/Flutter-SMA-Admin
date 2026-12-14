import 'package:flutter/material.dart';
import '../../../../../core/design_system/foundation/radius/radius_tokens.dart';
import '../../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../../../core/utils/currency_formatter.dart';
import '../../../domain/entities/revenue_summary.dart';
import '../finance_aggregations.dart';
import 'finance_section.dart';

/// Primary Finance block: billed revenue and its Room / Food / Misc split.
/// This is intentionally the only elevated surface on the page.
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
    final colors = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;
    final composition = FinanceAggregations.revenueComposition(summary);
    final partColors = [colors.brandPrimary, colors.info, colors.warning];

    return Material(
      color: colors.surface,
      borderRadius: AppRadius.borderXl,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderXl,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 12, 20),
          decoration: BoxDecoration(
            borderRadius: AppRadius.borderXl,
            border: Border.all(color: colors.border),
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
                  Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
                ],
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  'Room, food and miscellaneous charges billed in this period. '
                  'This is not the same as cash collected.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
              if (composition.isNotEmpty) ...[
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _StackedBar(
                    shares: composition.map((c) => c.share).toList(),
                    colors: partColors,
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Wrap(
                    spacing: 20,
                    runSpacing: 10,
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
        ),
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
      borderRadius: AppRadius.borderFull,
      child: SizedBox(
        height: 8,
        child: Row(
          children: [
            for (var i = 0; i < shares.length; i++)
              Expanded(
                // Minimum flex of 1 keeps very small parts visible.
                flex: (shares[i] * 1000).round().clamp(1, 1000),
                child: Container(
                  margin: EdgeInsets.only(right: i == shares.length - 1 ? 0 : 2),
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
    final colors = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          item.label,
          style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(width: 6),
        Text(
          // Whole rupees keep the legend compact on small screens.
          CurrencyFormatter.format(item.amount, decimal: false),
          style: textTheme.bodySmall?.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
