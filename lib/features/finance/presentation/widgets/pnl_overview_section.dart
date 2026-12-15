import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/design/design.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../rooms/presentation/widgets/bed_status_style.dart';
import '../../application/finance_state.dart';
import '../../infrastructure/dtos/finance_dtos.dart';
import 'payment_detail_sheet.dart';

/// Section A of Unified Finance Hub:
/// - P&L Hero [AppCard] (Total Collected, Pending Dues, Expenses, Net Profit
///   + Cash vs. UPI/Bank breakdown) gated behind `FINANCE_FULL_PNL`
/// - Interactive `fl_chart` Monthly Income vs. Expense bar chart wrapped in
///   [RepaintBoundary] (`duration: Duration.zero`) with touch tooltips
/// - Recent Ledger Transactions list (tap opens `PaymentDetailSheet`)
class PnlOverviewSection extends StatefulWidget {
  final FinanceState state;
  final VoidCallback onGoToRentDues;

  const PnlOverviewSection({
    super.key,
    required this.state,
    required this.onGoToRentDues,
  });

  @override
  State<PnlOverviewSection> createState() => _PnlOverviewSectionState();
}

class _PnlOverviewSectionState extends State<PnlOverviewSection> {
  int _touchedGroupIndex = -1;

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final summary = widget.state.effectiveSummary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Gated Full P&L Hero + Interactive Chart
        PermissionGate(
          capability: 'FINANCE_FULL_PNL',
          child: widget.state.pnlLock.isLocked
              ? _PnlLockedCard(
                  title:
                      widget.state.pnlLock.errorCode == 'OWNER_ONLY_CAPABILITY'
                      ? 'Property Owner Only'
                      : 'Premium Plan Required',
                  message: widget.state.pnlLock.message.isNotEmpty
                      ? widget.state.pnlLock.message
                      : 'Full Profit & Loss analytics require an active Premium subscription or Owner access.',
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildPnlHeroCard(context, summary),
                    const SizedBox(height: DesignSpacing.s16),
                    _buildMonthlyChartCard(context),
                  ],
                ),
        ),

        const SizedBox(height: DesignSpacing.s20),

        // Recent Ledger Transactions Header
        SectionHeader(
          title: 'Recent Ledger',
          actionLabel: widget.state.pendingRents.isNotEmpty
              ? '${widget.state.pendingRents.length} pending dues'
              : null,
          onActionTap: widget.state.pendingRents.isNotEmpty
              ? () {
                  HapticFeedback.selectionClick();
                  widget.onGoToRentDues();
                }
              : null,
        ),
        const SizedBox(height: DesignSpacing.s8),

        if (widget.state.transactions.isEmpty)
          const EmptyState(
            icon: CupertinoIcons.doc_text_search,
            title: 'No ledger transactions yet',
            message:
                'Collect rent or log expenses to build your live immutable ledger.',
          )
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (int i = 0; i < widget.state.transactions.length; i++) ...[
                  _LedgerTransactionTile(
                    item: widget.state.transactions[i],
                    onTap: () {
                      HapticFeedback.lightImpact();
                      showPaymentDetailSheet(
                        context: context,
                        payment: widget.state.transactions[i],
                        propertyName: widget.state.propertyName,
                      );
                    },
                  ),
                  if (i < widget.state.transactions.length - 1)
                    Divider(height: 1, indent: 68, color: c.divider),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildPnlHeroCard(BuildContext context, FinanceSummaryDto summary) {
    final c = context.designColors;
    final t = context.designText;
    final isPositiveProfit = summary.netProfit >= 0;
    final cashPct = (summary.cashRatio * 100).round();
    final digitalPct = summary.modeTotal > 0 ? (100 - cashPct) : 0;

    return AppCard(
      padding: const EdgeInsets.all(DesignSpacing.s20),
      elevated: true,
      borderColor: c.brandBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                CupertinoIcons.chart_bar_alt_fill,
                size: 16,
                color: c.brandText,
              ),
              const SizedBox(width: DesignSpacing.s8),
              Expanded(
                child: Text(
                  summary.periodLabel.isNotEmpty
                      ? 'NET PROFIT (${summary.periodLabel.toUpperCase()})'
                      : 'MONTHLY PROFIT & LOSS',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: c.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: DesignSpacing.s8),
              StatusChip(
                status: isPositiveProfit
                    ? DormInStatus.paid
                    : DormInStatus.overdue,
                icon: isPositiveProfit
                    ? CupertinoIcons.arrow_up_right
                    : CupertinoIcons.arrow_down_right,
                label: isPositiveProfit ? 'Profitable' : 'Deficit',
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: DesignSpacing.s8),
          AmountText(
            amount: summary.netProfit,
            size: AmountTextSize.display,
            color: c.textPrimary,
          ),
          const SizedBox(height: DesignSpacing.s16),

          // 3 Compact KPI Metrics
          Row(
            children: [
              Expanded(
                child: _HeroMiniStat(
                  label: 'Collected',
                  amount: summary.totalCollected,
                  icon: CupertinoIcons.arrow_down_left_circle_fill,
                  tone: c.statusPaid,
                ),
              ),
              const SizedBox(width: DesignSpacing.s8),
              Expanded(
                child: _HeroMiniStat(
                  label: 'Pending Dues',
                  amount: summary.pendingDues,
                  icon: CupertinoIcons.clock_fill,
                  tone: c.statusDue,
                ),
              ),
              const SizedBox(width: DesignSpacing.s8),
              Expanded(
                child: _HeroMiniStat(
                  label: 'Expenses',
                  amount: summary.totalExpenses,
                  icon: CupertinoIcons.arrow_up_right_circle_fill,
                  tone: c.danger,
                ),
              ),
            ],
          ),

          const SizedBox(height: DesignSpacing.s16),

          // Cash vs UPI/Bank Breakdown Bar
          Row(
            children: [
              Expanded(
                child: Text(
                  'UPI / Bank: ${formatInr(summary.digitalTotal)} ($digitalPct%)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.caption
                      .copyWith(
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      )
                      .tabular,
                ),
              ),
              const SizedBox(width: DesignSpacing.s8),
              Flexible(
                child: Text(
                  'Cash: ${formatInr(summary.cashTotal)} ($cashPct%)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: t.caption
                      .copyWith(
                        fontWeight: FontWeight.w600,
                        color: c.textSecondary,
                      )
                      .tabular,
                ),
              ),
            ],
          ),
          const SizedBox(height: DesignSpacing.s8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 8,
              child: Row(
                children: [
                  Expanded(
                    flex: summary.modeTotal > 0 ? digitalPct.clamp(1, 99) : 50,
                    child: Container(color: c.info.accent),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    flex: summary.modeTotal > 0 ? cashPct.clamp(1, 99) : 50,
                    child: Container(color: c.statusDue.accent),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyChartCard(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final points = widget.state.monthlyProfitLoss;

    final maxVal = points.fold<double>(0.0, (best, p) {
      final localMax = p.income > p.expense ? p.income : p.expense;
      return localMax > best ? localMax : best;
    });
    final chartMaxY = maxVal > 0 ? maxVal * 1.2 : 10000.0;

    return AppCard(
      padding: DesignSpacing.insetCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Income vs. Expense',
                      style: t.titleSmall.copyWith(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _touchedGroupIndex >= 0 &&
                              _touchedGroupIndex < points.length
                          ? '${points[_touchedGroupIndex].monthLabel}: '
                                'In ${formatInr(points[_touchedGroupIndex].income)} / '
                                'Out ${formatInr(points[_touchedGroupIndex].expense)}'
                          : 'Tap any month bar to inspect cashflow',
                      style: t.caption
                          .copyWith(color: c.textSecondary)
                          .tabular,
                    ),
                  ],
                ),
              ),
              _LegendDot(color: c.statusPaid.accent, label: 'In'),
              const SizedBox(width: DesignSpacing.s12),
              _LegendDot(color: c.brandPrimary, label: 'Out'),
            ],
          ),
          const SizedBox(height: DesignSpacing.s16),
          if (points.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: DesignSpacing.s24),
              child: Center(
                child: Text(
                  'Monthly trend will appear once payments are posted.',
                  style: t.body.copyWith(color: c.textSecondary),
                ),
              ),
            )
          else
            RepaintBoundary(
              child: SizedBox(
                height: 185,
                child: BarChart(
                  duration: Duration.zero,
                  BarChartData(
                    maxY: chartMaxY,
                    minY: 0,
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: chartMaxY / 4,
                      getDrawingHorizontalLine: (_) =>
                          FlLine(color: c.divider, strokeWidth: 0.75),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 44,
                          getTitlesWidget: (val, _) {
                            if (val <= 0) return const SizedBox.shrink();
                            final k = val >= 1000
                                ? '${(val / 1000).toStringAsFixed(0)}k'
                                : val.toStringAsFixed(0);
                            return Text(
                              k,
                              style: t.caption
                                  .copyWith(
                                    fontSize: 11,
                                    color: c.textSecondary,
                                  )
                                  .tabular,
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          getTitlesWidget: (val, _) {
                            final idx = val.toInt();
                            if (idx < 0 || idx >= points.length) {
                              return const SizedBox.shrink();
                            }
                            final selected = idx == _touchedGroupIndex;
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                points[idx].monthLabel,
                                style: t.caption.copyWith(
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: selected
                                      ? c.brandText
                                      : c.textSecondary,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barTouchData: BarTouchData(
                      enabled: true,
                      touchCallback: (event, response) {
                        if (!event.isInterestedForInteractions ||
                            response == null ||
                            response.spot == null) {
                          return;
                        }
                        final newIdx = response.spot!.touchedBarGroupIndex;
                        if (newIdx != _touchedGroupIndex) {
                          HapticFeedback.selectionClick();
                          setState(() => _touchedGroupIndex = newIdx);
                        }
                      },
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (_) => c.surfaceInverse,
                        tooltipBorderRadius: BorderRadius.circular(10),
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          final pt = points[group.x];
                          final label = rodIndex == 0 ? 'Income' : 'Expense';
                          return BarTooltipItem(
                            '${pt.monthLabel} $label\n${formatInr(rod.toY)}',
                            t.caption
                                .copyWith(
                                  color: c.textInverse,
                                  fontWeight: FontWeight.w600,
                                )
                                .tabular,
                          );
                        },
                      ),
                    ),
                    barGroups: [
                      for (int i = 0; i < points.length; i++)
                        BarChartGroupData(
                          x: i,
                          barsSpace: 4,
                          barRods: [
                            BarChartRodData(
                              toY: points[i].income,
                              width: 10,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                              color: i == _touchedGroupIndex
                                  ? c.statusPaid.accent
                                  : c.statusPaid.accent.withValues(alpha: 0.8),
                            ),
                            BarChartRodData(
                              toY: points[i].expense,
                              width: 10,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                              color: i == _touchedGroupIndex
                                  ? c.brandPrimary
                                  : c.brandPrimary.withValues(alpha: 0.78),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PnlLockedCard extends StatelessWidget {
  final String title;
  final String message;

  const _PnlLockedCard({required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    return AppCard(
      borderColor: c.brandBorder,
      backgroundColor: c.brandContainer,
      padding: DesignSpacing.insetCard,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: DesignRadii.decoration(
              color: c.surface,
              radius: DesignRadii.chip,
              borderColor: c.brandBorder,
            ),
            child: Icon(
              CupertinoIcons.lock_shield_fill,
              color: c.brandText,
              size: 20,
            ),
          ),
          const SizedBox(width: DesignSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: t.titleSmall.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: DesignSpacing.s4),
                Text(message, style: t.body.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMiniStat extends StatelessWidget {
  final String label;
  final double amount;
  final IconData icon;
  final DesignStatusToken tone;

  const _HeroMiniStat({
    required this.label,
    required this.amount,
    required this.icon,
    required this.tone,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignSpacing.s8,
        vertical: DesignSpacing.s12,
      ),
      decoration: DesignRadii.decoration(
        color: c.surfaceSecondary,
        radius: DesignRadii.tile,
        borderColor: c.divider,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: tone.foreground),
              const SizedBox(width: DesignSpacing.s4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.caption.copyWith(color: c.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: DesignSpacing.s4),
          AmountText(
            amount: amount,
            size: AmountTextSize.caption,
            color: c.textPrimary,
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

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
        const SizedBox(width: DesignSpacing.s4),
        Text(
          label,
          style: t.caption.copyWith(
            fontWeight: FontWeight.w600,
            color: c.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _LedgerTransactionTile extends StatelessWidget {
  final PaymentLedgerItemDto item;
  final VoidCallback onTap;

  const _LedgerTransactionTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    final DesignStatusToken tone;
    final IconData icon;
    if (item.isReversed || item.isReversal) {
      tone = c.danger;
      icon = CupertinoIcons.arrow_uturn_left_circle_fill;
    } else if (item.isExpense) {
      tone = c.warning;
      icon = CupertinoIcons.arrow_up_right_circle_fill;
    } else {
      tone = c.statusPaid;
      icon = CupertinoIcons.arrow_down_left_circle_fill;
    }

    return Semantics(
      button: true,
      label: '${item.displayTitle}, ${formatInr(item.amount)}',
      child: InkWell(
        onTap: onTap,
        hoverColor: c.interactiveHover,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: DesignSpacing.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignSpacing.s16,
              vertical: DesignSpacing.s12,
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: DesignRadii.decoration(
                    color: tone.background,
                    radius: DesignRadii.chip,
                    borderColor: tone.border,
                  ),
                  child: Icon(icon, size: 20, color: tone.foreground),
                ),
                const SizedBox(width: DesignSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.displayTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodyStrong.copyWith(
                          color: c.textPrimary,
                          decoration: item.isReversed
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          item.category,
                          item.paymentMode,
                          if (item.unitLabel.isNotEmpty) item.unitLabel,
                          item.formattedDate,
                        ].join(' / '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.caption.copyWith(color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: DesignSpacing.s12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${item.isExpense || item.isReversal ? '-' : '+'}${formatInr(item.amount)}',
                      style: t.moneyBody.copyWith(color: tone.foreground),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.isReversed
                          ? 'REVERSED'
                          : (item.isReversal
                                ? 'CREDIT NOTE'
                                : item.receiptNumber),
                      style: t.caption
                          .copyWith(
                            fontWeight: FontWeight.w600,
                            color: item.isReversed || item.isReversal
                                ? c.danger.foreground
                                : c.textSecondary,
                          )
                          .tabular,
                    ),
                  ],
                ),
                const SizedBox(width: DesignSpacing.s4),
                Icon(
                  CupertinoIcons.chevron_forward,
                  size: 16,
                  color: c.textTertiary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
