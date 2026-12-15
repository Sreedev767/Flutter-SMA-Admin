import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../core/design/design.dart';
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

    final c = context.designColors;
    final t = context.designText;
    final current = segments.containsKey(activeView)
        ? activeView
        : segments.keys.first;

    return MaxWidthContainer.data(
      key: const Key('bookings_segment_bar'),
      padding: const EdgeInsets.fromLTRB(
        DesignSpacing.s16,
        DesignSpacing.s12,
        DesignSpacing.s16,
        DesignSpacing.s4,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: DesignSpacing.minTouchTarget,
        ),
        child: SizedBox(
          width: double.infinity,
          child: CupertinoSlidingSegmentedControl<BookingsRouteView>(
            groupValue: current,
            backgroundColor: c.isDark ? c.surfaceElevated : c.divider,
            thumbColor: c.surface,
            children: {
              for (final entry in segments.entries)
                entry.key: Semantics(
                  button: true,
                  selected: current == entry.key,
                  label: entry.value,
                  child: Padding(
                    key: Key('bookings_segment_${entry.key.name}'),
                    padding: const EdgeInsets.symmetric(
                      vertical: DesignSpacing.s8,
                    ),
                    child: Text(
                      entry.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.labelCompact.copyWith(
                        fontWeight: current == entry.key
                            ? FontWeight.w700
                            : FontWeight.w600,
                        color: current == entry.key
                            ? c.textPrimary
                            : c.textSecondary,
                      ),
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
      ),
    );
  }
}
