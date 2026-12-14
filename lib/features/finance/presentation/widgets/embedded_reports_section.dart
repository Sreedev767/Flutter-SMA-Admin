import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/domain/policies/permission_policy.dart';
import '../../../../core/design_system/components/ios_g2_card.dart';
import '../../../../core/design_system/foundation/colors/app_colors.dart';
import '../../../../core/design_system/foundation/shapes/app_shapes.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../../dashboard/application/dashboard_notifier.dart';
import '../../../report/domain/entities/report_registry.dart';

/// Section D of Unified Finance Hub:
/// Apple HIG grouped list inside `/finance` linking to all 8 Reports
/// (`Payment Logs`, `Revenue`, `Misc Expenses`, `Outstanding Advance`,
/// `Active Bookings`, `Daily Check-In/Out`, `Occupants`, `Security Deposit`)
/// with live `FINANCE_FULL_PNL` lock awareness and zero standalone Reports tab.
class EmbeddedReportsSection extends ConsumerWidget {
  const EmbeddedReportsSection({super.key});

  Color _accentForCategory(ReportCategory category) {
    return switch (category) {
      ReportCategory.financial => AppColors.brandRose,
      ReportCategory.operational => AppColors.appleBlue,
      ReportCategory.guest => AppColors.appleGreen,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final textSecondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final dividerColor = isDark
        ? AppColors.darkSeparator
        : AppColors.lightGroupedSeparator;

    final permissionsAsync = ref.watch(permissionsProvider);
    final permissions = permissionsAsync.valueOrNull;
    final authUser = ref.watch(authNotifierProvider.select((s) => s.user));
    final dashboardRole = ref.watch(
      dashboardNotifierProvider.select((s) => s.workspaceContext.role),
    );
    final activeRole = PermissionPolicy.resolveUserRole(
      authUser,
      fallback: dashboardRole,
    );
    final isPnlLocked =
        permissions?.findLockForCapability('FINANCE_FULL_PNL') != null;

    if (permissionsAsync.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CupertinoActivityIndicator()),
      );
    }

    final visibleByCategory = <ReportCategory, List<ReportDefinition>>{
      for (final category in ReportCategory.values)
        category: ReportRegistry.getVisibleByCategory(
          category,
          activeRole,
          livePermissions: permissions,
        ),
    };
    final hasAnyVisible = visibleByCategory.values.any((list) => list.isNotEmpty);

    if (!hasAnyVisible) {
      return IosG2Card(
        padding: const EdgeInsets.all(20),
        child: Text(
          'No reports are authorized for your current role.',
          style: TextStyle(fontSize: 13.5, color: textSecondary),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final category in ReportCategory.values)
          if (visibleByCategory[category]!.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
            child: Text(
              category.title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: textSecondary,
              ),
            ),
          ),
          IosG2Card(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (
                  int i = 0;
                  i < visibleByCategory[category]!.length;
                  i++
                ) ...[
                  Builder(
                    builder: (context) {
                      final def = visibleByCategory[category]![i];
                      final accent = _accentForCategory(category);
                      final showPremiumBadge =
                          def.type == ReportType.revenueSummary && isPnlLocked;
                      return InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          context.push(def.route);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: ShapeDecoration(
                                  color: accent.withValues(
                                    alpha: isDark ? 0.2 : 0.11,
                                  ),
                                  shape: SmoothRectangleBorder(
                                    borderRadius: AppShapes.chipBorderRadius,
                                  ),
                                ),
                                child: Icon(def.icon, size: 19, color: accent),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            def.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: textPrimary,
                                            ),
                                          ),
                                        ),
                                        if (showPremiumBadge) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: ShapeDecoration(
                                              color: AppColors.brandRose
                                                  .withValues(
                                                    alpha: isDark ? 0.24 : 0.12,
                                                  ),
                                              shape: SmoothRectangleBorder(
                                                borderRadius:
                                                    AppShapes.smoothRadius(6),
                                              ),
                                            ),
                                            child: const Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  CupertinoIcons.lock_fill,
                                                  size: 10,
                                                  color: AppColors.brandRose,
                                                ),
                                                SizedBox(width: 3),
                                                Text(
                                                  'PRO',
                                                  style: TextStyle(
                                                    fontSize: 9.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.brandRose,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      def.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                CupertinoIcons.chevron_forward,
                                size: 15,
                                color: textSecondary.withValues(alpha: 0.65),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  if (i < visibleByCategory[category]!.length - 1)
                    Divider(height: 1, indent: 64, color: dividerColor),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
        ],
      ],
    );
  }
}
