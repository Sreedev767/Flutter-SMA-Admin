import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/safe_navigation.dart';

import '../../../../core/adaptive/domain/entities/property_feature_config.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../application/operations_notifier.dart';

/// Consolidated Multi-Property Master Dashboard (PDF §§1, 3, 14).
/// Designed so an owner can complete daily cross-property review in 10–15 minutes.
class MasterPortfolioPage extends ConsumerStatefulWidget {
  const MasterPortfolioPage({super.key});

  @override
  ConsumerState<MasterPortfolioPage> createState() => _MasterPortfolioPageState();
}

class _MasterPortfolioPageState extends ConsumerState<MasterPortfolioPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(operationsNotifierProvider.notifier).loadMasterPortfolio(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final opsState = ref.watch(operationsNotifierProvider);
    final accessible =
        ref.watch(permissionsProvider).valueOrNull?.accessibleProperties ??
        const [];
    final portfolio = opsState.portfolio;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkBackground : AppTheme.lightBackground;
    final surfaceColor =
        isDark ? AppTheme.cardDarkBackground : AppTheme.cardLightBackground;
    final textPrimary =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final textSecondary =
        isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight;
    final dividerColor =
        isDark ? AppTheme.hairlineDividerDark : AppTheme.hairlineDividerLight;

    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          Container(
            color: surfaceColor,
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: BoxDecoration(
                color: surfaceColor,
                border: Border(bottom: BorderSide(color: dividerColor, width: 1)),
              ),
              child: Row(
                children: [
                  if (context.safeCanPop()) ...[
                    GestureDetector(
                      onTap: () => context.safePop(fallbackRoute: '/operations'),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkElevatedSurface
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: dividerColor),
                        ),
                        child: Icon(
                          CupertinoIcons.chevron_back,
                          color: textPrimary,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      CupertinoIcons.square_grid_2x2,
                      color: Color(0xFFFB7185),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DormIn Portfolio',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                            color: textPrimary,
                          ),
                        ),
                        Text(
                          '${portfolio.totalProperties > 0 ? portfolio.totalProperties : accessible.length} properties · Live overview',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => context.push('/properties'),
                    child: Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.brandRose,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            CupertinoIcons.plus,
                            size: 14,
                            color: Colors.white,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Property',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppTheme.primaryColor,
              onRefresh: () =>
                  ref.read(operationsNotifierProvider.notifier).loadMasterPortfolio(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                    // Consolidated KPI Strip
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.7,
                      children: [
                        _KpiBox(
                          label: 'Properties',
                          value:
                              '${portfolio.totalProperties > 0 ? portfolio.totalProperties : accessible.length}',
                          surfaceColor: surfaceColor,
                          dividerColor: dividerColor,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                        _KpiBox(
                          label: 'Overall Occupancy',
                          value:
                              '${portfolio.overallOccupancyPercent.toStringAsFixed(1)}%',
                          surfaceColor: surfaceColor,
                          dividerColor: dividerColor,
                          textPrimary: AppTheme.primaryColor,
                          textSecondary: textSecondary,
                        ),
                        _KpiBox(
                          label: 'Dirty Rooms',
                          value: '${portfolio.dirtyRoomsCount}',
                          surfaceColor: surfaceColor,
                          dividerColor: dividerColor,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                        _KpiBox(
                          label: 'Open Tickets',
                          value: '${portfolio.openMaintenanceTickets}',
                          surfaceColor: surfaceColor,
                          dividerColor: dividerColor,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    Text(
                      'Your Properties',
                      style: AppPageLayout.sectionTitle(context),
                    ),
                    const SizedBox(height: 12),

                    if (portfolio.properties.isNotEmpty)
                      ...portfolio.properties.map((p) {
                        final subType =
                            PropertySubType.fromString(p.propertyTypeName);
                        return _PortfolioCard(
                          name: p.propertyName,
                          subtitle:
                              '${subType.displayLabel} · ${p.occupiedBeds}/${p.totalBeds} occupied · ${p.openTickets} open tickets',
                          assetPath: subType.asset3dPath,
                          tier: p.subscriptionTier,
                          surfaceColor: surfaceColor,
                          dividerColor: dividerColor,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                          onOpen: () async {
                            await ref
                                .read(activePropertyIdProvider.notifier)
                                .selectProperty(p.propertyId);
                            if (context.mounted) context.go('/dashboard');
                          },
                        );
                      })
                    else
                      ...accessible.map((p) {
                        final subType =
                            PropertySubType.fromString(p.propertyType);
                        return _PortfolioCard(
                          name: p.propertyName,
                          subtitle:
                              '${subType.displayLabel} · ${subType.shortTagline}',
                          assetPath: subType.asset3dPath,
                          tier: 'ACTIVE',
                          surfaceColor: surfaceColor,
                          dividerColor: dividerColor,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                          onOpen: () async {
                            await ref
                                .read(activePropertyIdProvider.notifier)
                                .selectProperty(p.propertyId);
                            if (context.mounted) context.go('/dashboard');
                          },
                        );
                      }),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiBox extends StatelessWidget {
  final String label;
  final String value;
  final Color surfaceColor;
  final Color dividerColor;
  final Color textPrimary;
  final Color textSecondary;

  const _KpiBox({
    required this.label,
    required this.value,
    required this.surfaceColor,
    required this.dividerColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 12.5, color: textSecondary)),
        ],
      ),
    );
  }
}

class _PortfolioCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final String assetPath;
  final String tier;
  final Color surfaceColor;
  final Color dividerColor;
  final Color textPrimary;
  final Color textSecondary;
  final VoidCallback onOpen;

  const _PortfolioCard({
    required this.name,
    required this.subtitle,
    required this.assetPath,
    required this.tier,
    required this.surfaceColor,
    required this.dividerColor,
    required this.textPrimary,
    required this.textSecondary,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: dividerColor),
      ),
      child: Row(
        children: [
          Property3DThumb(assetPath: assetPath, size: 58, radius: 14),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12.5, color: textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          CupertinoButton(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: AppTheme.primaryColor,
            borderRadius: BorderRadius.circular(10),
            onPressed: onOpen,
            child: const Text(
              'Open',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
