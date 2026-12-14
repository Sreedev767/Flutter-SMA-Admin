import 'package:flutter/material.dart';
import '../../../../../core/theme/dashboard_design_tokens.dart';
import '../../../../../core/theme/dashboard_theme_extension.dart';
import '../../../domain/entities/traffic_metric.dart';
import 'traffic_card.dart';

/// Today's Traffic Section Container matching Figma specs:
/// - Title "Today's Traffic"
/// - View More link #FF383C
/// - 2-column grid of traffic cards
class TodaysTrafficSection extends StatelessWidget {
  final List<TrafficMetric> metrics;
  final ValueChanged<TrafficMetric>? onMetricTap;
  final VoidCallback? onViewMoreTap;

  const TodaysTrafficSection({
    super.key,
    required this.metrics,
    this.onMetricTap,
    this.onViewMoreTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.dashboardTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Row: Title + View More Link
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Today's Traffic",
              style: TextStyle(
                color: theme.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFamily: 'SF Pro',
              ),
            ),
            InkWell(
              onTap: onViewMoreTap,
              borderRadius: BorderRadius.circular(4),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View more',
                      style: TextStyle(
                        color: DashboardColors.primaryAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'SF Pro',
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: DashboardColors.primaryAccent,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // 2-Column Grid of Traffic Cards
        Row(
          children: metrics.map((metric) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: TrafficCard(
                  metric: metric,
                  onTap: () => onMetricTap?.call(metric),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
