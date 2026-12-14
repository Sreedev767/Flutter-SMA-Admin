import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/design_system/design_system.dart';
import '../../../infrastructure/dtos/dashboard_dtos.dart';

class _FeedEntry {
  final String title;
  final String subtitle;
  final String badgeText;
  final Color statusColor;
  final IconData icon;
  final String route;

  const _FeedEntry({
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.statusColor,
    required this.icon,
    required this.route,
  });
}

/// Priority 2: Today's Activity Feed combining live `Operations` and `Alerts`.
class TodaysActivityFeed extends StatelessWidget {
  final DashboardOperationsDto? operations;
  final List<DashboardAlertItemDto> alerts;
  final ValueChanged<String> onNavigate;

  const TodaysActivityFeed({
    super.key,
    required this.operations,
    required this.alerts,
    required this.onNavigate,
  });

  List<_FeedEntry> _buildEntries() {
    final entries = <_FeedEntry>[];

    for (final alert in alerts.take(4)) {
      final severity = alert.severity.toLowerCase();
      final color = switch (severity) {
        'high' || 'urgent' || 'critical' => AppColors.appleRed,
        'medium' || 'warning' => AppColors.appleOrange,
        _ => AppColors.appleBlue,
      };
      entries.add(
        _FeedEntry(
          title: alert.title,
          subtitle: alert.message.isNotEmpty
              ? alert.message
              : 'Requires attention today',
          badgeText: alert.count > 0 ? '${alert.count}' : severity.toUpperCase(),
          statusColor: color,
          icon: _iconForCategory(alert.category),
          route: _routeForCategory(alert.category, alert.route),
        ),
      );
    }

    final ops = operations;
    if (ops != null) {
      for (final act in ops.activities.take(4)) {
        final lowerCat = act.category.toLowerCase();
        final lowerStatus = act.status.toLowerCase();
        final color = lowerCat.contains('out')
            ? AppColors.appleOrange
            : (lowerStatus.contains('complete') || lowerStatus.contains('in')
                  ? AppColors.appleGreen
                  : AppColors.appleBlue);
        entries.add(
          _FeedEntry(
            title: act.title,
            subtitle: act.subtitle,
            badgeText: act.timestamp.isNotEmpty ? act.timestamp : act.status,
            statusColor: color,
            icon: _iconForCategory(lowerCat),
            route: _routeForCategory(lowerCat, act.route),
          ),
        );
      }

      if (entries.isEmpty &&
          (ops.todayCheckInsCount > 0 ||
              ops.todayCheckOutsCount > 0 ||
              ops.pendingCleaningTasks > 0 ||
              ops.openMaintenanceTickets > 0)) {
        if (ops.todayCheckInsCount > 0) {
          entries.add(
            _FeedEntry(
              title: "Today's Check-Ins",
              subtitle: '${ops.todayCheckInsCount} scheduled arrivals',
              badgeText: '${ops.todayCheckInsCount}',
              statusColor: AppColors.appleGreen,
              icon: CupertinoIcons.arrow_down_left,
              route: '/bookings',
            ),
          );
        }
        if (ops.todayCheckOutsCount > 0) {
          entries.add(
            _FeedEntry(
              title: "Today's Check-Outs",
              subtitle: '${ops.todayCheckOutsCount} scheduled departures',
              badgeText: '${ops.todayCheckOutsCount}',
              statusColor: AppColors.appleOrange,
              icon: CupertinoIcons.arrow_up_right,
              route: '/bookings',
            ),
          );
        }
        if (ops.pendingCleaningTasks > 0) {
          entries.add(
            _FeedEntry(
              title: 'Pending Housekeeping Tasks',
              subtitle: '${ops.pendingCleaningTasks} rooms awaiting turnover',
              badgeText: '${ops.pendingCleaningTasks}',
              statusColor: AppColors.appleBlue,
              icon: CupertinoIcons.sparkles,
              route: '/staff/tasks',
            ),
          );
        }
      }
    }

    return entries.take(6).toList();
  }

  IconData _iconForCategory(String category) {
    final c = category.toLowerCase();
    if (c.contains('rent') || c.contains('due') || c.contains('pay')) {
      return CupertinoIcons.exclamationmark_circle;
    }
    if (c.contains('check_out') || c.contains('checkout') || c.contains('out')) {
      return CupertinoIcons.arrow_up_right_circle;
    }
    if (c.contains('check') || c.contains('arrival')) {
      return CupertinoIcons.arrow_down_left_circle;
    }
    if (c.contains('maint') || c.contains('ticket')) {
      return CupertinoIcons.wrench;
    }
    return CupertinoIcons.bell;
  }

  String _routeForCategory(String category, String? explicitRoute) {
    if (explicitRoute != null && explicitRoute.startsWith('/')) {
      return explicitRoute;
    }
    final c = category.toLowerCase();
    if (c.contains('rent') || c.contains('due') || c.contains('pay')) {
      return '/finance';
    }
    if (c.contains('room') || c.contains('bed')) {
      return '/rooms';
    }
    if (c.contains('task') || c.contains('clean')) {
      return '/staff/tasks';
    }
    return '/bookings';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final separatorColor = isDark
        ? AppColors.darkSeparator
        : AppColors.lightGroupedSeparator;

    final entries = _buildEntries();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Today's Activity",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
                color: primaryText,
              ),
            ),
            if (entries.isNotEmpty)
              Text(
                '${entries.length} live updates',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: secondaryText,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (entries.isEmpty)
          IosG2Card(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.appleGreen.withValues(
                      alpha: isDark ? 0.20 : 0.12,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    CupertinoIcons.checkmark_seal_fill,
                    size: 19,
                    color: AppColors.appleGreen,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'All caught up for today',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: primaryText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'No overdue alerts or pending operational tasks right now.',
                        style: TextStyle(fontSize: 12.5, color: secondaryText),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          IosG2Card(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (int i = 0; i < entries.length; i++) ...[
                  InkWell(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      onNavigate(entries[i].route);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: entries[i].statusColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entries[i].title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -0.2,
                                    color: primaryText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  entries[i].subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (entries[i].badgeText.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: AppShapes.decoration(
                                color: entries[i].statusColor.withValues(
                                  alpha: isDark ? 0.18 : 0.10,
                                ),
                                radius: 8,
                              ),
                              child: Text(
                                entries[i].badgeText,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: entries[i].statusColor,
                                ),
                              ),
                            ),
                          const SizedBox(width: 6),
                          Icon(
                            CupertinoIcons.chevron_right,
                            size: 14,
                            color: secondaryText,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (i < entries.length - 1)
                    Padding(
                      padding: const EdgeInsets.only(left: 37),
                      child: Container(height: 0.5, color: separatorColor),
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
