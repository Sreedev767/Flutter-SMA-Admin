import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/design_system/design_system.dart';
import '../../../../../core/security/permissions/permission_gate.dart';
import '../../../../../core/utils/currency_formatter.dart';
import '../../../domain/entities/dashboard_section_result.dart';
import '../../../infrastructure/dtos/dashboard_dtos.dart';

/// Priority 4 (Bottom): Interactive Secondary Analytics.
/// Strictly gated via `PermissionGate(capability: 'OWNER_ANALYTICS')` AND
/// respects per-section backend HTTP `403` restrictions so owner P&L data
/// never leaks to unauthorized Staff.
class SecondaryAnalyticsSection extends StatelessWidget {
  final DashboardSectionResult<List<RevenueTrendPointDto>> revenueTrendsResult;
  final DashboardSectionResult<OccupancyAnalyticsDto> occupancyResult;
  final DashboardSectionResult<GuestAnalyticsDto> guestResult;
  final VoidCallback? onUpgradeTap;

  const SecondaryAnalyticsSection({
    super.key,
    required this.revenueTrendsResult,
    required this.occupancyResult,
    required this.guestResult,
    this.onUpgradeTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Performance Analytics',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: primaryText,
          ),
        ),
        const SizedBox(height: 10),
        PermissionGate(
          capability: 'OWNER_ANALYTICS',
          onUpgradeTap: onUpgradeTap,
          child: _buildPermittedAnalytics(context),
        ),
      ],
    );
  }

  Widget _buildPermittedAnalytics(BuildContext context) {
    if (revenueTrendsResult.isRestricted &&
        occupancyResult.isRestricted &&
        guestResult.isRestricted) {
      return IosPremiumLockBanner(
        title: revenueTrendsResult.restrictionCode == 'PREMIUM_PLAN_REQUIRED'
            ? 'Premium Plan Required'
            : 'Analytics Restricted',
        message:
            revenueTrendsResult.restrictionMessage ??
            'Owner financial and occupancy analytics require owner access or Premium delegation.',
        errorCode: revenueTrendsResult.restrictionCode ?? 'PERMISSION_DENIED',
        requiredFeature:
            revenueTrendsResult.requiredFeature ?? 'OWNER_ANALYTICS',
        onUpgrade: onUpgradeTap,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Revenue Trends Interactive Area/Line Chart
        if (revenueTrendsResult.isRestricted)
          IosPremiumLockBanner(
            title: 'Revenue Trends Restricted',
            message:
                revenueTrendsResult.restrictionMessage ??
                'Revenue trend analytics is restricted for your role.',
            errorCode:
                revenueTrendsResult.restrictionCode ?? 'PERMISSION_DENIED',
            requiredFeature: revenueTrendsResult.requiredFeature,
            onUpgrade: onUpgradeTap,
          )
        else
          _RevenueTrendsChartCard(
            points: revenueTrendsResult.data ?? const [],
            errorMessage: revenueTrendsResult.errorMessage,
          ),

        const SizedBox(height: 14),

        // 2. Occupancy Breakdown Card
        if (occupancyResult.isLoaded && occupancyResult.data != null) ...[
          _OccupancyBreakdownCard(analytics: occupancyResult.data!),
          const SizedBox(height: 14),
        ],

        // 3. Guest Analytics Card
        if (guestResult.isLoaded && guestResult.data != null)
          _GuestAnalyticsCard(analytics: guestResult.data!),
      ],
    );
  }
}

class _RevenueTrendsChartCard extends StatefulWidget {
  final List<RevenueTrendPointDto> points;
  final String? errorMessage;

  const _RevenueTrendsChartCard({
    required this.points,
    this.errorMessage,
  });

  @override
  State<_RevenueTrendsChartCard> createState() =>
      _RevenueTrendsChartCardState();
}

class _RevenueTrendsChartCardState extends State<_RevenueTrendsChartCard> {
  int? _lastTouchedIndex;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final gridColor = isDark
        ? AppColors.darkSeparator
        : AppColors.lightGroupedSeparator;

    final points = widget.points;
    final totalPeriodRevenue = points.fold<double>(
      0.0,
      (sum, p) => sum + p.revenue,
    );

    return IosG2Card(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.brandRose.withValues(
                    alpha: isDark ? 0.20 : 0.12,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  CupertinoIcons.graph_circle_fill,
                  size: 18,
                  color: AppColors.brandRose,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Revenue Trends',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.25,
                        color: primaryText,
                      ),
                    ),
                    Text(
                      points.isNotEmpty
                          ? 'Touch & scrub chart for period breakdown'
                          : 'Live revenue analytics',
                      style: TextStyle(fontSize: 12, color: secondaryText),
                    ),
                  ],
                ),
              ),
              if (points.isNotEmpty)
                Text(
                  CurrencyFormatter.compact(totalPeriodRevenue),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: primaryText,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (points.isEmpty)
            Container(
              height: 130,
              alignment: Alignment.center,
              decoration: AppShapes.decoration(
                color: isDark
                    ? AppColors.darkElevatedSurface
                    : AppColors.lightSecondarySurface,
                radius: 14,
              ),
              child: Text(
                widget.errorMessage ??
                    'No revenue trend data available for this property yet.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: secondaryText),
              ),
            )
          else
            SizedBox(
              height: 185,
              child: _buildLineChart(
                points: points,
                isDark: isDark,
                secondaryText: secondaryText,
                gridColor: gridColor,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLineChart({
    required List<RevenueTrendPointDto> points,
    required bool isDark,
    required Color secondaryText,
    required Color gridColor,
  }) {
    final spots = <FlSpot>[
      for (int i = 0; i < points.length; i++)
        FlSpot(i.toDouble(), points[i].revenue),
    ];

    final maxVal = points.fold<double>(
      0.0,
      (prev, item) => math.max(prev, item.revenue),
    );
    final maxY = maxVal <= 0 ? 100.0 : maxVal * 1.22;

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: math.max(1, points.length - 1).toDouble(),
        minY: 0,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 3,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: gridColor, strokeWidth: 0.7),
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
              interval: maxY / 3,
              getTitlesWidget: (value, meta) {
                if (value == 0) return const SizedBox.shrink();
                return Text(
                  CurrencyFormatter.compact(value),
                  style: TextStyle(fontSize: 10, color: secondaryText),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final idx = value.round();
                if (idx < 0 || idx >= points.length) {
                  return const SizedBox.shrink();
                }
                final label = points[idx].label;
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    label.length > 5 ? label.substring(0, 5) : label,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: secondaryText,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          handleBuiltInTouches: true,
          touchCallback: (event, response) {
            final spotIndex = response?.lineBarSpots?.firstOrNull?.spotIndex;
            if (spotIndex != null && spotIndex != _lastTouchedIndex) {
              _lastTouchedIndex = spotIndex;
              HapticFeedback.selectionClick();
            } else if (spotIndex == null) {
              _lastTouchedIndex = null;
            }
          },
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) =>
                isDark ? AppColors.darkElevatedSurface : AppColors.lightTextPrimary,
            tooltipBorderRadius: BorderRadius.circular(12),
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final idx = spot.spotIndex;
                final pt = (idx >= 0 && idx < points.length)
                    ? points[idx]
                    : null;
                final header = pt?.label ?? '';
                return LineTooltipItem(
                  '$header\n${CurrencyFormatter.compact(spot.y)}',
                  const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                );
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.32,
            color: AppColors.brandRose,
            barWidth: 2.8,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: points.length <= 8,
              getDotPainter: (spot, pct, bar, index) => FlDotCirclePainter(
                radius: 3.5,
                color: AppColors.brandRose,
                strokeWidth: 2,
                strokeColor: isDark
                    ? AppColors.darkSurface
                    : AppColors.lightSurface,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.brandRose.withValues(alpha: isDark ? 0.30 : 0.22),
                  AppColors.brandRose.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OccupancyBreakdownCard extends StatelessWidget {
  final OccupancyAnalyticsDto analytics;

  const _OccupancyBreakdownCard({required this.analytics});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final trackColor = isDark
        ? AppColors.darkElevatedSurface
        : AppColors.lightBackground;

    return IosG2Card(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Occupancy Breakdown',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.25,
                  color: primaryText,
                ),
              ),
              Text(
                '${analytics.overallOccupancyRate.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandRose,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (analytics.roomTypeBreakdown.isEmpty)
            Text(
              '${analytics.occupiedBeds} occupied · ${analytics.vacantBeds} vacant · ${analytics.maintenanceBeds} maintenance',
              style: TextStyle(fontSize: 13, color: secondaryText),
            )
          else
            ...analytics.roomTypeBreakdown.take(5).map((item) {
              final ratio = (item.occupancyPercent / 100.0).clamp(0.0, 1.0);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: primaryText,
                          ),
                        ),
                        Text(
                          '${item.occupied}/${item.total} (${item.occupancyPercent.round()}%)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: secondaryText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 6,
                        backgroundColor: trackColor,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.brandRose,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _GuestAnalyticsCard extends StatelessWidget {
  final GuestAnalyticsDto analytics;

  const _GuestAnalyticsCard({required this.analytics});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;

    return IosG2Card(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Guest Insights',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.25,
              color: primaryText,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _InsightStat(
                  label: 'Total Residents',
                  value: '${analytics.totalGuests}',
                ),
              ),
              Expanded(
                child: _InsightStat(
                  label: 'New (Month)',
                  value: '${analytics.newGuestsThisMonth}',
                ),
              ),
              Expanded(
                child: _InsightStat(
                  label: 'Avg Stay',
                  value: '${analytics.averageStayDays.round()}d',
                ),
              ),
              Expanded(
                child: _InsightStat(
                  label: 'On Notice',
                  value: '${analytics.noticePeriodGuests}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InsightStat extends StatelessWidget {
  final String label;
  final String value;

  const _InsightStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: isDark
                ? AppColors.darkTextPrimary
                : AppColors.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
          ),
        ),
      ],
    );
  }
}
