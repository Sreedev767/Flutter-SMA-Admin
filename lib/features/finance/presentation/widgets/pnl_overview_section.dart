import 'package:figma_squircle/figma_squircle.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/design_system/components/ios_g2_card.dart';
import '../../../../core/design_system/components/ios_premium_lock_banner.dart';
import '../../../../core/design_system/foundation/colors/app_colors.dart';
import '../../../../core/design_system/foundation/shapes/app_shapes.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../rooms/presentation/widgets/bed_status_style.dart';
import '../../application/finance_state.dart';
import '../../infrastructure/dtos/finance_dtos.dart';
import 'payment_detail_sheet.dart';

/// Section A of Unified Finance Hub:
/// - P&L Hero `IosG2Card` (Total Collected, Pending Dues, Expenses, Net Profit
///   + Cash vs. UPI/Bank breakdown) gated behind `FINANCE_FULL_PNL`
/// - Interactive `fl_chart` Monthly Income vs. Expense bar chart with touch
///   tooltips and subtle haptic feedback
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final summary = widget.state.effectiveSummary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Gated Full P&L Hero + Interactive Chart
        PermissionGate(
          capability: 'FINANCE_FULL_PNL',
          child: widget.state.pnlLock.isLocked
              ? IosPremiumLockBanner(
                  title: widget.state.pnlLock.errorCode == 'OWNER_ONLY_CAPABILITY'
                      ? 'Property Owner Only'
                      : 'Premium Plan Required',
                  message: widget.state.pnlLock.message.isNotEmpty
                      ? widget.state.pnlLock.message
                      : 'Full Profit & Loss analytics require an active Premium subscription or Owner access.',
                  errorCode: widget.state.pnlLock.errorCode.isNotEmpty
                      ? widget.state.pnlLock.errorCode
                      : 'PREMIUM_PLAN_REQUIRED',
                  requiredFeature:
                      widget.state.pnlLock.requiredFeature ?? 'FINANCE_FULL_PNL',
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildPnlHeroCard(context, summary),
                    const SizedBox(height: 14),
                    _buildMonthlyChartCard(context),
                  ],
                ),
        ),

        const SizedBox(height: 20),

        // Recent Ledger Transactions Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Recent Ledger',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                  color: textPrimary,
                ),
              ),
            ),
            if (widget.state.pendingRents.isNotEmpty)
              CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                onPressed: () {
                  HapticFeedback.selectionClick();
                  widget.onGoToRentDues();
                },
                child: Text(
                  '${widget.state.pendingRents.length} pending dues',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brandRose,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),

        if (widget.state.transactions.isEmpty)
          IosG2Card(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            child: Column(
              children: [
                Icon(
                  CupertinoIcons.doc_text_search,
                  size: 36,
                  color: textSecondary.withValues(alpha: 0.7),
                ),
                const SizedBox(height: 10),
                Text(
                  'No ledger transactions yet',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Collect rent or log expenses to build your live immutable ledger.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: textSecondary),
                ),
              ],
            ),
          )
        else
          IosG2Card(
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
                    Divider(
                      height: 1,
                      indent: 64,
                      color: isDark
                          ? AppColors.darkSeparator
                          : AppColors.lightGroupedSeparator,
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildPnlHeroCard(BuildContext context, FinanceSummaryDto summary) {
    final isPositiveProfit = summary.netProfit >= 0;
    final cashPct = (summary.cashRatio * 100).round();
    final digitalPct = summary.modeTotal > 0 ? (100 - cashPct) : 0;

    return IosG2Card(
      padding: const EdgeInsets.all(20),
      elevated: true,
      borderColor: AppColors.brandRose.withValues(alpha: 0.35),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF1E2235),
          Color(0xFF2B1C2E),
          Color(0xFF421C30),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                CupertinoIcons.chart_bar_alt_fill,
                size: 16,
                color: Color(0xFFFFB5C7),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  summary.periodLabel.isNotEmpty
                      ? 'NET PROFIT (${summary.periodLabel.toUpperCase()})'
                      : 'MONTHLY PROFIT & LOSS',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: Color(0xFFFFD6E0),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: ShapeDecoration(
                  color: (isPositiveProfit
                          ? AppColors.appleGreen
                          : AppColors.appleRed)
                      .withValues(alpha: 0.22),
                  shape: SmoothRectangleBorder(
                    borderRadius: AppShapes.chipBorderRadius,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isPositiveProfit
                          ? CupertinoIcons.arrow_up_right
                          : CupertinoIcons.arrow_down_right,
                      size: 12,
                      color: isPositiveProfit
                          ? const Color(0xFF7BF1A8)
                          : const Color(0xFFFF8A8A),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isPositiveProfit ? 'Profitable' : 'Deficit',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isPositiveProfit
                            ? const Color(0xFF7BF1A8)
                            : const Color(0xFFFF8A8A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            formatInr(summary.netProfit),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.0,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),

          // 3 Compact KPI Metrics
          Row(
            children: [
              Expanded(
                child: _HeroMiniStat(
                  label: 'Collected',
                  value: formatInr(summary.totalCollected),
                  icon: CupertinoIcons.arrow_down_left_circle_fill,
                  accent: const Color(0xFF7BF1A8),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroMiniStat(
                  label: 'Pending Dues',
                  value: formatInr(summary.pendingDues),
                  icon: CupertinoIcons.clock_fill,
                  accent: const Color(0xFFFFD166),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroMiniStat(
                  label: 'Expenses',
                  value: formatInr(summary.totalExpenses),
                  icon: CupertinoIcons.arrow_up_right_circle_fill,
                  accent: const Color(0xFFFF8FA3),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Cash vs UPI/Bank Breakdown Bar
          Row(
            children: [
              Expanded(
                child: Text(
                  'UPI / Bank: ${formatInr(summary.digitalTotal)} ($digitalPct%)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFE5E5EA),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Cash: ${formatInr(summary.cashTotal)} ($cashPct%)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFC7C7CC),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 7,
              child: Row(
                children: [
                  Expanded(
                    flex: summary.modeTotal > 0 ? digitalPct.clamp(1, 99) : 50,
                    child: Container(color: const Color(0xFF64D2FF)),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    flex: summary.modeTotal > 0 ? cashPct.clamp(1, 99) : 50,
                    child: Container(color: const Color(0xFFFFD166)),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final points = widget.state.monthlyProfitLoss;

    final maxVal = points.fold<double>(0.0, (best, p) {
      final localMax = p.income > p.expense ? p.income : p.expense;
      return localMax > best ? localMax : best;
    });
    final chartMaxY = maxVal > 0 ? maxVal * 1.2 : 10000.0;

    return IosG2Card(
      padding: const EdgeInsets.all(16),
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
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: textPrimary,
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
                      style: TextStyle(fontSize: 12.5, color: textSecondary),
                    ),
                  ],
                ),
              ),
              _LegendDot(color: AppColors.appleGreen, label: 'In'),
              const SizedBox(width: 10),
              _LegendDot(color: AppColors.brandRose, label: 'Out'),
            ],
          ),
          const SizedBox(height: 18),
          if (points.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  'Monthly trend will appear once payments are posted.',
                  style: TextStyle(fontSize: 13, color: textSecondary),
                ),
              ),
            )
          else
            SizedBox(
              height: 185,
              child: BarChart(
                BarChartData(
                  maxY: chartMaxY,
                  minY: 0,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: chartMaxY / 4,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: isDark
                          ? AppColors.darkSeparator
                          : AppColors.lightGroupedSeparator,
                      strokeWidth: 0.75,
                    ),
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
                            style: TextStyle(
                              fontSize: 10.5,
                              color: textSecondary,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 26,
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
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: selected
                                    ? AppColors.brandRose
                                    : textSecondary,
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
                      getTooltipColor: (_) => isDark
                          ? AppColors.darkElevatedSurface
                          : const Color(0xFF1C1C1E),
                      tooltipBorderRadius: BorderRadius.circular(10),
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final pt = points[group.x];
                        final label = rodIndex == 0 ? 'Income' : 'Expense';
                        return BarTooltipItem(
                          '${pt.monthLabel} $label\n${formatInr(rod.toY)}',
                          const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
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
                                ? const Color(0xFF28CD41)
                                : AppColors.appleGreen.withValues(alpha: 0.85),
                          ),
                          BarChartRodData(
                            toY: points[i].expense,
                            width: 10,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                            color: i == _touchedGroupIndex
                                ? AppColors.brandRose
                                : AppColors.brandRose.withValues(alpha: 0.78),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroMiniStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  const _HeroMiniStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: ShapeDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        shape: SmoothRectangleBorder(
          borderRadius: AppShapes.smoothRadius(14),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: accent),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFD1D1D6),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final Color accent;
    final IconData icon;
    if (item.isReversed || item.isReversal) {
      accent = AppColors.appleRed;
      icon = CupertinoIcons.arrow_uturn_left_circle_fill;
    } else if (item.isExpense) {
      accent = AppColors.appleOrange;
      icon = CupertinoIcons.arrow_up_right_circle_fill;
    } else {
      accent = AppColors.appleGreen;
      icon = CupertinoIcons.arrow_down_left_circle_fill;
    }

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: ShapeDecoration(
                color: accent.withValues(alpha: isDark ? 0.18 : 0.11),
                shape: SmoothRectangleBorder(
                  borderRadius: AppShapes.chipBorderRadius,
                ),
              ),
              child: Icon(icon, size: 20, color: accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.displayTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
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
                    style: TextStyle(fontSize: 12.5, color: textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${item.isExpense || item.isReversal ? '-' : '+'}${formatInr(item.amount)}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.isReversed
                      ? 'REVERSED'
                      : (item.isReversal ? 'CREDIT NOTE' : item.receiptNumber),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: item.isReversed || item.isReversal
                        ? AppColors.appleRed
                        : textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 4),
            Icon(
              CupertinoIcons.chevron_forward,
              size: 15,
              color: textSecondary.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }
}
