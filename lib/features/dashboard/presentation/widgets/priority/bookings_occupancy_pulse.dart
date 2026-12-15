import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../../../../core/design/design.dart';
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
    final c = context.designColors;
    final t = context.designText;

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
            Flexible(
              child: Text(
                'Bookings & Occupancy Pulse',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.title.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(width: DesignSpacing.s8),
            Semantics(
              button: true,
              label: 'See All Bookings',
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSeeAllTap();
                },
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'See All',
                        style: t.labelCompact.copyWith(
                          fontSize: 13.5,
                          color: c.brandText,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        CupertinoIcons.chevron_right,
                        size: 14,
                        color: c.brandText,
                      ),
                    ],
                  ),
                ),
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
                color: c.info.accent,
                label: 'Active',
                value: '$activeBookings',
                onTap: onSeeAllTap,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PulseSummaryCard(
                icon: CupertinoIcons.arrow_down_left,
                color: c.success.accent,
                label: 'Check-Ins',
                value: '$arrivals',
                onTap: onSeeAllTap,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PulseSummaryCard(
                icon: CupertinoIcons.arrow_up_right,
                color: c.warning.accent,
                label: 'Check-Outs',
                value: '$departures',
                onTap: onSeeAllTap,
              ),
            ),
          ],
        ),

        if (bookings.isNotEmpty) ...[
          const SizedBox(height: DesignSpacing.s12),
          ...bookings.take(3).map((b) {
            final roomText = [
              if (b.roomNumber.isNotEmpty) 'Room ${b.roomNumber}',
              if (b.bedNumber.isNotEmpty) 'Bed ${b.bedNumber}',
            ].join(' · ');

            final isDue = b.dueAmount > 0;
            final statusTone = _statusTone(c, b.status);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                radius: DesignRadii.tile,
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
                      decoration: DesignRadii.decoration(
                        color: c.surfaceSecondary,
                        radius: DesignRadii.chip,
                      ),
                      child: Icon(
                        CupertinoIcons.person_fill,
                        size: 18,
                        color: c.brandPrimary,
                      ),
                    ),
                    const SizedBox(width: DesignSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b.guestName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.bodyStrong.copyWith(
                              fontSize: 15,
                              color: c.textPrimary,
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
                            style: t.caption.copyWith(
                              fontSize: 12.5,
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: DesignSpacing.s8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignSpacing.s8,
                            vertical: 3,
                          ),
                          decoration: DesignRadii.decoration(
                            color: statusTone.background,
                            radius: DesignSpacing.s8,
                            borderColor: statusTone.border,
                          ),
                          child: Text(
                            b.status,
                            style: t.caption.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: statusTone.foreground,
                            ),
                          ),
                        ),
                        if (isDue) ...[
                          const SizedBox(height: DesignSpacing.s4),
                          Text(
                            'Due ${CurrencyFormatter.compact(b.dueAmount)}',
                            style: t.moneyCaption.copyWith(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: c.danger.foreground,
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

  DesignStatusToken _statusTone(DesignColorTokens c, String status) {
    final s = status.toLowerCase();
    if (s.contains('in') || s.contains('active') || s.contains('confirm')) {
      return c.success;
    }
    if (s.contains('pending') || s.contains('notice')) {
      return c.warning;
    }
    if (s.contains('cancel') || s.contains('overdue')) {
      return c.danger;
    }
    return c.info;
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
    final c = context.designColors;
    final t = context.designText;
    return AppCard(
      radius: DesignRadii.tile,
      padding: const EdgeInsets.all(DesignSpacing.s12),
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(height: DesignSpacing.s8),
          Text(
            value,
            style: t.moneyTitle.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.caption.copyWith(
              fontSize: 11.5,
              color: c.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
