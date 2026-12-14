import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/design_system/components/cards/app_kpi_card.dart';
import '../../../../../core/design_system/theme/app_theme_extension.dart';

class OperationalSummaryCards extends StatelessWidget {
  final int activeBookingsCount;
  final int activeResidentsCount;
  final int arrivalsCount;
  final int departuresCount;
  final bool isLoading;

  const OperationalSummaryCards({
    super.key,
    required this.activeBookingsCount,
    required this.activeResidentsCount,
    required this.arrivalsCount,
    required this.departuresCount,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Active Bookings & Residents Row
        Row(
          children: [
            Expanded(
              child: AppKpiCard(
                title: 'Active Bookings',
                value: isLoading ? '...' : '$activeBookingsCount',
                subtitle: 'Allocated Rooms & Beds',
                icon: Icons.hotel_rounded,
                accentColor: colors.brandPrimary,
                onTap: () => context.push('/reports/active-bookings'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppKpiCard(
                title: 'Active Residents',
                value: isLoading ? '...' : '$activeResidentsCount',
                subtitle: 'Registered Occupants',
                icon: Icons.groups_rounded,
                accentColor: colors.info,
                onTap: () => context.push('/reports/occupants'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 2. Today's Arrivals & Departures Row
        Row(
          children: [
            Expanded(
              child: AppKpiCard(
                title: "Today's Arrivals",
                value: isLoading ? '...' : '$arrivalsCount',
                subtitle: 'Expected Check-ins',
                icon: Icons.login_rounded,
                accentColor: colors.success,
                onTap: () => context.push('/reports/checkin-checkout'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppKpiCard(
                title: "Today's Departures",
                value: isLoading ? '...' : '$departuresCount',
                subtitle: 'Expected Check-outs',
                icon: Icons.logout_rounded,
                accentColor: colors.warning,
                onTap: () => context.push('/reports/checkin-checkout'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

