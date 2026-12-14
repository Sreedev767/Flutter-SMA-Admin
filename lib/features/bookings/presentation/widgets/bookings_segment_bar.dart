import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/router/shell_navigation.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../../dashboard/application/dashboard_notifier.dart';
import '../../../dashboard/presentation/widgets/navigation/floating_bottom_nav.dart';
import '../pages/bookings_page.dart';

/// Shared Bookings tab segmented switcher (`Decision #2`):
/// - `Beds` / `Rooms` / `Units` (archetype-labeled Live Board -> `/bookings?view=board`)
/// - `Bookings` / `Stays` (chronological list -> `/bookings?view=list`)
/// - `Residents` (Hostel/PG ONLY -> `/bookings?view=residents`)
///
/// Every segment is filtered strictly through [ShellNavigation.isRouteAllowed]
/// (`RoutePolicy.evaluate`). Hidden automatically if fewer than 2 segments are
/// permitted (e.g., Housekeeping with rooms-only access).
class BookingsSegmentBar extends ConsumerWidget {
  final BookingsRouteView activeView;

  const BookingsSegmentBar({super.key, required this.activeView});

  static String boardSegmentLabel(PropertyType propertyType) {
    return switch (propertyType) {
      PropertyType.hostel => 'Beds',
      PropertyType.hotel => 'Rooms',
      PropertyType.stay => 'Units',
    };
  }

  static String listSegmentLabel(PropertyType propertyType) {
    return propertyType.usesBedLevelOccupancy ? 'Bookings' : 'Stays';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final permissionsAsync = ref.watch(permissionsProvider);
    final propertyType = ref.watch(activePropertyTypeProvider);
    final dashboardRole = ref.watch(
      dashboardNotifierProvider.select((s) => s.workspaceContext.role),
    );
    final activeRole = resolveUserRole(authState.user, fallback: dashboardRole);

    final segments = <BookingsRouteView, String>{};
    if (ShellNavigation.isRouteAllowed(
      route: '/bookings?view=board',
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
    )) {
      segments[BookingsRouteView.board] = boardSegmentLabel(propertyType);
    }
    if (ShellNavigation.isRouteAllowed(
      route: '/bookings?view=list',
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
    )) {
      segments[BookingsRouteView.list] = listSegmentLabel(propertyType);
    }
    if (propertyType.usesBedLevelOccupancy &&
        ShellNavigation.isRouteAllowed(
          route: '/bookings?view=residents',
          authState: authState,
          permissionsAsync: permissionsAsync,
          activeRole: activeRole,
        )) {
      segments[BookingsRouteView.residents] = 'Residents';
    }

    if (segments.length < 2) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final current = segments.containsKey(activeView)
        ? activeView
        : segments.keys.first;

    return Padding(
      key: const Key('bookings_segment_bar'),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
      child: SizedBox(
        width: double.infinity,
        child: CupertinoSlidingSegmentedControl<BookingsRouteView>(
          groupValue: current,
          backgroundColor: isDark
              ? AppColors.darkElevatedSurface
              : const Color(0xFFE2E8F0).withValues(alpha: 0.7),
          thumbColor: isDark ? AppColors.darkSurface : Colors.white,
          children: {
            for (final entry in segments.entries)
              entry.key: Padding(
                key: Key('bookings_segment_${entry.key.name}'),
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Text(
                  entry.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: current == entry.key
                        ? FontWeight.w700
                        : FontWeight.w600,
                    color: current == entry.key
                        ? (isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary)
                        : (isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary),
                  ),
                ),
              ),
          },
          onValueChanged: (next) {
            if (next == null || next == current) return;
            HapticFeedback.selectionClick();
            context.go('/bookings?view=${next.name}');
          },
        ),
      ),
    );
  }
}
