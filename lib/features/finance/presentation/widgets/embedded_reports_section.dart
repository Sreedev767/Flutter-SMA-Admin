import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/domain/policies/permission_policy.dart';
import '../../../../core/design/design.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../../dashboard/application/dashboard_notifier.dart';
import '../../../report/domain/entities/report_registry.dart';

/// Section D of Unified Finance Hub:
/// Canonical grouped list inside `/finance` linking to all 8 Reports
/// (`Payment Logs`, `Revenue`, `Misc Expenses`, `Outstanding Advance`,
/// `Active Bookings`, `Daily Check-In/Out`, `Occupants`, `Security Deposit`)
/// with live `FINANCE_FULL_PNL` lock awareness and zero standalone Reports tab.
class EmbeddedReportsSection extends ConsumerWidget {
  const EmbeddedReportsSection({super.key});

  DesignStatusToken _toneForCategory(
    ReportCategory category,
    DesignColorTokens c,
  ) {
    return switch (category) {
      ReportCategory.financial => DesignStatusToken(
        foreground: c.brandText,
        accent: c.brandPrimary,
        background: c.brandContainer,
        border: c.brandBorder,
      ),
      ReportCategory.operational => c.info,
      ReportCategory.guest => c.statusPaid,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.designColors;
    final t = context.designText;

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
      return const SkeletonPulseScope(
        child: Column(
          children: [
            SkeletonLoader.card(lines: 3),
            SizedBox(height: DesignSpacing.s12),
            SkeletonLoader.card(lines: 3),
          ],
        ),
      );
    }

    if (permissionsAsync.hasError) {
      return PermissionDeniedState(
        title: 'Reports Access Unavailable',
        message:
            'Unable to verify your permissions for reports. Please refresh permissions.',
        onRetry: () => ref.invalidate(permissionsProvider),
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
    final hasAnyVisible = visibleByCategory.values.any(
      (list) => list.isNotEmpty,
    );

    if (!hasAnyVisible) {
      return const PermissionDeniedState(
        title: 'No Reports Authorized',
        message: 'No reports are authorized for your current role.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final category in ReportCategory.values)
          if (visibleByCategory[category]!.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                DesignSpacing.s4,
                DesignSpacing.s4,
                DesignSpacing.s4,
                DesignSpacing.s8,
              ),
              child: Text(
                category.title.toUpperCase(),
                style: t.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: c.textSecondary,
                ),
              ),
            ),
            AppCard(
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
                        final tone = _toneForCategory(category, c);
                        final showPremiumBadge =
                            def.type == ReportType.revenueSummary &&
                            isPnlLocked;
                        return Semantics(
                          button: true,
                          label: '${def.title}. ${def.description}',
                          child: InkWell(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              context.push(def.route);
                            },
                            hoverColor: c.interactiveHover,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: DesignSpacing.minTouchTarget,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: DesignSpacing.s16,
                                  vertical: DesignSpacing.s12,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: DesignRadii.decoration(
                                        color: tone.background,
                                        radius: DesignRadii.chip,
                                        borderColor: tone.border,
                                      ),
                                      child: Icon(
                                        def.icon,
                                        size: 19,
                                        color: tone.foreground,
                                      ),
                                    ),
                                    const SizedBox(width: DesignSpacing.s12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  def.title,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: t.bodyStrong.copyWith(
                                                    color: c.textPrimary,
                                                  ),
                                                ),
                                              ),
                                              if (showPremiumBadge) ...[
                                                const SizedBox(
                                                  width: DesignSpacing.s8,
                                                ),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 2,
                                                      ),
                                                  decoration:
                                                      DesignRadii.decoration(
                                                        color: c.brandContainer,
                                                        radius: 6,
                                                        borderColor:
                                                            c.brandBorder,
                                                      ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                        CupertinoIcons
                                                            .lock_fill,
                                                        size: 10,
                                                        color: c.brandText,
                                                      ),
                                                      const SizedBox(width: 3),
                                                      Text(
                                                        'PRO',
                                                        style: t.caption
                                                            .copyWith(
                                                              fontSize: 10,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              color:
                                                                  c.brandText,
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
                                            style: t.caption.copyWith(
                                              color: c.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: DesignSpacing.s8),
                                    Icon(
                                      CupertinoIcons.chevron_forward,
                                      size: 16,
                                      color: c.textTertiary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    if (i < visibleByCategory[category]!.length - 1)
                      Divider(height: 1, indent: 68, color: c.divider),
                  ],
                ],
              ),
            ),
            const SizedBox(height: DesignSpacing.s16),
          ],
      ],
    );
  }
}
