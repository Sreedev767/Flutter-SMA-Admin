import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/design/design.dart';
import '../../../../../core/design_system/design_system.dart'
    show IosPremiumLockBanner;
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
  final VoidCallback? onRetryRevenue;
  final VoidCallback? onRetryOccupancy;
  final VoidCallback? onRetryGuest;

  /// Counts how many times [LineChartData] is constructed across rebuilds
  /// (used by `P1-5` tests to verify memoization avoids recomputation).
  @visibleForTesting
  static int chartDataBuildCount = 0;

  const SecondaryAnalyticsSection({
    super.key,
    required this.revenueTrendsResult,
    required this.occupancyResult,
    required this.guestResult,
    this.onUpgradeTap,
    this.onRetryRevenue,
    this.onRetryOccupancy,
    this.onRetryGuest,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Performance Analytics',
          style: t.title.copyWith(color: c.textPrimary),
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
        // 1. Revenue Trends Interactive Area/Line Chart (progressive per-section state)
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
        else if (revenueTrendsResult.isLoading && !revenueTrendsResult.hasData)
          const SkeletonLoader.card(lines: 4)
        else if (revenueTrendsResult.hasError && !revenueTrendsResult.hasData)
          ErrorState(
            title: 'Revenue Trends Unavailable',
            message:
                revenueTrendsResult.errorMessage ??
                'Could not load revenue trends right now.',
            retryLabel: 'Retry Chart',
            onRetry: onRetryRevenue,
          )
        else
          _RevenueTrendsChartCard(
            points: revenueTrendsResult.data ?? const [],
            errorMessage: revenueTrendsResult.errorMessage,
          ),

        const SizedBox(height: 14),

        // 2. Occupancy Breakdown Card (progressive)
        if (occupancyResult.isLoading && !occupancyResult.hasData) ...[
          const SkeletonLoader.card(lines: 3),
          const SizedBox(height: 14),
        ] else if (occupancyResult.hasError && !occupancyResult.hasData) ...[
          ErrorState(
            title: 'Occupancy Analytics Unavailable',
            message:
                occupancyResult.errorMessage ??
                'Could not load occupancy breakdown.',
            retryLabel: 'Retry',
            onRetry: onRetryOccupancy,
          ),
          const SizedBox(height: 14),
        ] else if (occupancyResult.hasData) ...[
          _OccupancyBreakdownCard(analytics: occupancyResult.data!),
          const SizedBox(height: 14),
        ],

        // 3. Guest Analytics Card (progressive)
        if (guestResult.isLoading && !guestResult.hasData)
          const SkeletonLoader.card(lines: 2)
        else if (guestResult.hasError && !guestResult.hasData)
          ErrorState(
            title: 'Guest Insights Unavailable',
            message:
                guestResult.errorMessage ?? 'Could not load guest insights.',
            retryLabel: 'Retry',
            onRetry: onRetryGuest,
          )
        else if (guestResult.hasData)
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

  // P1-5 memoized chart state: only rebuilt when `points` or theme tokens change.
  List<RevenueTrendPointDto>? _cachedPoints;
  Brightness? _cachedBrightness;
  Color? _cachedBrandPrimary;
  double _cachedTotalRevenue = 0.0;
  LineChartData? _cachedChartData;

  void _ensureMemoizedData({
    required List<RevenueTrendPointDto> points,
    required DesignColorTokens c,
    required DesignTypography t,
  }) {
    if (_cachedChartData != null &&
        _cachedBrightness == c.brightness &&
        _cachedBrandPrimary == c.brandPrimary &&
        listEquals(_cachedPoints, points)) {
      return;
    }

    _cachedPoints = List<RevenueTrendPointDto>.unmodifiable(points);
    _cachedBrightness = c.brightness;
    _cachedBrandPrimary = c.brandPrimary;
    _cachedTotalRevenue = points.fold<double>(
      0.0,
      (sum, p) => sum + p.revenue,
    );

    if (points.isEmpty) {
      _cachedChartData = null;
      return;
    }

    SecondaryAnalyticsSection.chartDataBuildCount++;
    _cachedChartData = _buildLineChartData(
      points: _cachedPoints!,
      c: c,
      t: t,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final points = widget.points;
    _ensureMemoizedData(points: points, c: c, t: t);

    return AppCard(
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
                  color: c.brandContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  CupertinoIcons.graph_circle_fill,
                  size: 18,
                  color: c.brandPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Revenue Trends',
                      style: t.titleSmall.copyWith(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                    Text(
                      points.isNotEmpty
                          ? 'Touch & scrub chart for period breakdown'
                          : 'Live revenue analytics',
                      style: t.caption.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
              ),
              if (points.isNotEmpty)
                Text(
                  CurrencyFormatter.compact(_cachedTotalRevenue),
                  style: t.moneyBody.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: c.textPrimary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (points.isEmpty)
            Container(
              height: 130,
              padding: const EdgeInsets.symmetric(
                horizontal: DesignSpacing.s16,
              ),
              alignment: Alignment.center,
              decoration: DesignRadii.decoration(
                color: c.surfaceSecondary,
                radius: DesignRadii.tile,
              ),
              child: Text(
                widget.errorMessage ??
                    'No revenue trend data available for this property yet.',
                textAlign: TextAlign.center,
                style: t.caption.copyWith(
                  fontSize: 13,
                  color: c.textSecondary,
                ),
              ),
            )
          else
            SizedBox(
              height: 185,
              child: RepaintBoundary(
                key: const Key('revenue_trends_chart_repaint_boundary'),
                child: LineChart(
                  _cachedChartData!,
                  duration: Duration.zero,
                ),
              ),
            ),
        ],
      ),
    );
  }

  LineChartData _buildLineChartData({
    required List<RevenueTrendPointDto> points,
    required DesignColorTokens c,
    required DesignTypography t,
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

    return LineChartData(
      minX: 0,
      maxX: math.max(1, points.length - 1).toDouble(),
      minY: 0,
      maxY: maxY,
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: maxY / 3,
        getDrawingHorizontalLine: (_) =>
            FlLine(color: c.divider, strokeWidth: 0.7),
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
                style: t.caption.copyWith(
                  fontSize: 10,
                  color: c.textSecondary,
                ).tabular,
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
                  style: t.caption.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: c.textSecondary,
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
              c.isDark ? c.surfaceElevated : c.surfaceInverse,
          tooltipBorderRadius: DesignRadii.chipBorderRadius,
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((spot) {
              final idx = spot.spotIndex;
              final pt = (idx >= 0 && idx < points.length)
                  ? points[idx]
                  : null;
              final header = pt?.label ?? '';
              return LineTooltipItem(
                '$header\n${CurrencyFormatter.compact(spot.y)}',
                t.caption.copyWith(
                  color: c.isDark ? c.textPrimary : c.textInverse,
                  fontWeight: FontWeight.w700,
                ).tabular,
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
          color: c.brandPrimary,
          barWidth: 2.8,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: points.length <= 8,
            getDotPainter: (spot, pct, bar, index) => FlDotCirclePainter(
              radius: 3.5,
              color: c.brandPrimary,
              strokeWidth: 2,
              strokeColor: c.surface,
            ),
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                c.brandPrimary.withValues(alpha: c.isDark ? 0.30 : 0.22),
                c.brandPrimary.withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _OccupancyBreakdownCard extends StatelessWidget {
  final OccupancyAnalyticsDto analytics;

  const _OccupancyBreakdownCard({required this.analytics});

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Occupancy Breakdown',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.titleSmall.copyWith(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: DesignSpacing.s8),
              Text(
                '${analytics.overallOccupancyRate.toStringAsFixed(1)}%',
                style: t.moneyBody.copyWith(
                  fontWeight: FontWeight.w800,
                  color: c.brandText,
                ),
              ),
            ],
          ),
          const SizedBox(height: DesignSpacing.s12),
          if (analytics.roomTypeBreakdown.isEmpty)
            Text(
              '${analytics.occupiedBeds} occupied · ${analytics.vacantBeds} vacant · ${analytics.maintenanceBeds} maintenance',
              style: t.caption.copyWith(fontSize: 13, color: c.textSecondary),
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
                        Expanded(
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.labelCompact.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: DesignSpacing.s8),
                        Text(
                          '${item.occupied}/${item.total} (${item.occupancyPercent.round()}%)',
                          style: t.caption.copyWith(
                            fontWeight: FontWeight.w600,
                            color: c.textSecondary,
                          ).tabular,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(DesignSpacing.s4),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 6,
                        backgroundColor: c.surfaceSecondary,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          c.brandPrimary,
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
    final c = context.designColors;
    final t = context.designText;

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Guest Insights',
            style: t.titleSmall.copyWith(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: DesignSpacing.s12),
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
    final c = context.designColors;
    final t = context.designText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: t.moneyTitle.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: c.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: t.caption.copyWith(fontSize: 11, color: c.textSecondary),
        ),
      ],
    );
  }
}
