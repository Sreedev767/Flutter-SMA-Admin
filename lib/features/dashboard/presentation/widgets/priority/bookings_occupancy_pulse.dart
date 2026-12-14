import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/design_system/design_system.dart';
import '../../../../../core/utils/currency_formatter.dart';
import '../../../infrastructure/dtos/dashboard_dtos.dart';

/// Priority 3: Bookings & Occupancy Pulse showing active/upcoming check-ins
/// with quick "See All" chevron navigating to `/bookings`.
class BookingsOccupancyPulse extends StatelessWidget {
  final DashboardOverviewDto? overview;
  final DashboardOperationsDto? operations;
  final VoidCallback onSeeAllTap;

  const BookingsOccupancyPulse({
    super.key,
    required this.overview,
    required this.operations,
    required this.onSeeAllTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final bookings = operations?.upcomingBookings ?? const [];
    final arrivals =
        operations?.todayCheckInsCount ?? overview?.todayCheckIns ?? 0;
    final departures =
        operations?.todayCheckOutsCount ?? overview?.todayCheckOuts ?? 0;
    final activeBookings = overview?.activeBookings ?? bookings.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Bookings & Occupancy Pulse',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
                color: primaryText,
              ),
            ),
            GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onSeeAllTap();
              },
              behavior: HitTestBehavior.opaque,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'See All',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brandRose,
                    ),
                  ),
                  SizedBox(width: 2),
                  Icon(
                    CupertinoIcons.chevron_right,
                    size: 14,
                    color: AppColors.brandRose,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // 3 Compact Pulse Summary Chips
        Row(
          children: [
            Expanded(
              child: _PulseSummaryCard(
                icon: CupertinoIcons.calendar_badge_plus,
                color: AppColors.appleBlue,
                label: 'Active',
                value: '$activeBookings',
                onTap: onSeeAllTap,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PulseSummaryCard(
                icon: CupertinoIcons.arrow_down_left,
                color: AppColors.appleGreen,
                label: 'Check-Ins',
                value: '$arrivals',
                onTap: onSeeAllTap,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PulseSummaryCard(
                icon: CupertinoIcons.arrow_up_right,
                color: AppColors.appleOrange,
                label: 'Check-Outs',
                value: '$departures',
                onTap: onSeeAllTap,
              ),
            ),
          ],
        ),

        if (bookings.isNotEmpty) ...[
          const SizedBox(height: 12),
          ...bookings.take(3).map((b) {
            final roomText = [
              if (b.roomNumber.isNotEmpty) 'Room ${b.roomNumber}',
              if (b.bedNumber.isNotEmpty) 'Bed ${b.bedNumber}',
            ].join(' · ');

            final isDue = b.dueAmount > 0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: IosG2Card(
                cornerRadius: AppShapes.tileRadius,
                padding: const EdgeInsets.all(14),
                onTap: () {
                  HapticFeedback.lightImpact();
                  onSeeAllTap();
                },
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: AppShapes.decoration(
                        color: isDark
                            ? AppColors.darkElevatedSurface
                            : AppColors.lightBackground,
                        radius: 12,
                      ),
                      child: const Icon(
                        CupertinoIcons.person_fill,
                        size: 18,
                        color: AppColors.brandRose,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b.guestName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.2,
                              color: primaryText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            roomText.isNotEmpty
                                ? roomText
                                : (b.checkInDate.isNotEmpty
                                      ? 'Check-in ${b.checkInDate}'
                                      : b.status),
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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: AppShapes.decoration(
                            color: _statusColor(b.status).withValues(
                              alpha: isDark ? 0.2 : 0.12,
                            ),
                            radius: 8,
                          ),
                          child: Text(
                            b.status,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _statusColor(b.status),
                            ),
                          ),
                        ),
                        if (isDue) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Due ${CurrencyFormatter.compact(b.dueAmount)}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.appleRed,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ],
    );
  }

  Color _statusColor(String status) {
    final s = status.toLowerCase();
    if (s.contains('in') || s.contains('active') || s.contains('confirm')) {
      return AppColors.appleGreen;
    }
    if (s.contains('pending') || s.contains('notice')) {
      return AppColors.appleOrange;
    }
    if (s.contains('cancel') || s.contains('overdue')) {
      return AppColors.appleRed;
    }
    return AppColors.appleBlue;
  }
}

class _PulseSummaryCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _PulseSummaryCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IosG2Card(
      cornerRadius: AppShapes.tileRadius,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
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
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
