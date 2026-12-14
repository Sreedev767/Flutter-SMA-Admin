import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/router/safe_navigation.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../application/operations_notifier.dart';
import '../../domain/operations_models.dart';

/// Premium AI Operations Copilot (PDF §6):
/// Strictly tier-gated to PREMIUM properties; BASIC tier displays a clean upgrade card.
/// Covers AI Room Allocation, Predictive Risk Profiling, and Smart Staff Task Routing.
class PremiumAiHubPage extends ConsumerStatefulWidget {
  const PremiumAiHubPage({super.key});

  @override
  ConsumerState<PremiumAiHubPage> createState() => _PremiumAiHubPageState();
}

class _PremiumAiHubPageState extends ConsumerState<PremiumAiHubPage> {
  int _selectedTab = 0;
  int _stayDays = 30;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    final propertyId = ref.read(activePropertyIdProvider) ?? 0;
    if (propertyId > 0) {
      await ref
          .read(operationsNotifierProvider.notifier)
          .loadPremiumIntelligence(propertyId, requestedStayDays: _stayDays);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(operationsNotifierProvider);
    final ai = state.premiumAi;
    final activePropertyId = ref.watch(activePropertyIdProvider) ?? 0;
    final activeProperty = ref.watch(activePropertyProvider);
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
      body: SafeArea(
        child: RefreshIndicator(
          color: AppTheme.primaryColor,
          onRefresh: _refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 108),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (context.safeCanPop())
                          IconButton(
                            onPressed: () =>
                                context.safePop(fallbackRoute: '/operations'),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                            icon: Icon(
                              CupertinoIcons.chevron_back,
                              color: textPrimary,
                              size: 22,
                            ),
                          ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Premium AI Copilot',
                                style: AppPageLayout.pageTitle(context),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${activeProperty?.propertyName ?? 'Active Property'} · ${ai.subscriptionTier} Tier',
                                style: TextStyle(fontSize: 13.5, color: textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    if (ai.isUpgradeRequired)
                      _PremiumUpgradeGateCard(
                        surfaceColor: surfaceColor,
                        dividerColor: dividerColor,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                      )
                    else ...[
                      SizedBox(
                        width: double.infinity,
                        child: CupertinoSlidingSegmentedControl<int>(
                          groupValue: _selectedTab,
                          children: const {
                            0: Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Text('Room Allocation', style: TextStyle(fontSize: 12)),
                            ),
                            1: Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Text('Risk Profiles', style: TextStyle(fontSize: 12)),
                            ),
                            2: Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Text('Task Routing', style: TextStyle(fontSize: 12)),
                            ),
                          },
                          onValueChanged: (v) {
                            if (v != null) setState(() => _selectedTab = v);
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (_selectedTab == 0) ...[
                        Row(
                          children: [
                            Text(
                              'Target Stay:',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: textSecondary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            for (final days in const [7, 30, 90, 180]) ...[
                              GestureDetector(
                                onTap: () {
                                  setState(() => _stayDays = days);
                                  _refresh();
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _stayDays == days
                                        ? AppTheme.primaryColor
                                        : surfaceColor,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: _stayDays == days
                                          ? AppTheme.primaryColor
                                          : dividerColor,
                                    ),
                                  ),
                                  child: Text(
                                    '${days}d',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: _stayDays == days
                                          ? Colors.white
                                          : textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 14),
                      ],

                      if (state.isLoading &&
                          ai.roomAllocations.isEmpty &&
                          ai.riskProfiles.isEmpty &&
                          ai.taskRouting.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(child: CupertinoActivityIndicator()),
                        )
                      else if (_selectedTab == 0)
                        _RoomAllocationList(
                          items: ai.roomAllocations,
                          surfaceColor: surfaceColor,
                          dividerColor: dividerColor,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        )
                      else if (_selectedTab == 1)
                        _RiskProfilesList(
                          items: ai.riskProfiles,
                          propertyId: activePropertyId,
                          surfaceColor: surfaceColor,
                          dividerColor: dividerColor,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        )
                      else
                        _TaskRoutingList(
                          items: ai.taskRouting,
                          surfaceColor: surfaceColor,
                          dividerColor: dividerColor,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PremiumUpgradeGateCard extends StatelessWidget {
  final Color surfaceColor;
  final Color dividerColor;
  final Color textPrimary;
  final Color textSecondary;

  const _PremiumUpgradeGateCard({
    required this.surfaceColor,
    required this.dividerColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            CupertinoIcons.sparkles,
            color: AppTheme.primaryColor,
            size: 28,
          ),
          const SizedBox(height: 12),
          Text(
            'Upgrade to Premium Tier',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'This property is currently on the BASIC plan. Ask your Super Admin to switch the subscription tier to PREMIUM to unlock:',
            style: TextStyle(fontSize: 13.5, color: textSecondary, height: 1.4),
          ),
          const SizedBox(height: 14),
          _BulletLine(
            text: 'AI Room Allocation optimized by stay duration and room readiness.',
            textColor: textPrimary,
          ),
          _BulletLine(
            text: 'Predictive Occupant Risk Profiling from payment regularity & KYC status.',
            textColor: textPrimary,
          ),
          _BulletLine(
            text: 'Smart Staff Task Routing with SLA prioritization across roles.',
            textColor: textPrimary,
          ),
        ],
      ),
    );
  }
}

class _BulletLine extends StatelessWidget {
  final String text;
  final Color textColor;

  const _BulletLine({required this.text, required this.textColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              CupertinoIcons.checkmark_circle_fill,
              size: 16,
              color: AppColors.appleGreen,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, color: textColor, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoomAllocationList extends StatelessWidget {
  final List<AiRoomAllocationItem> items;
  final Color surfaceColor;
  final Color dividerColor;
  final Color textPrimary;
  final Color textSecondary;

  const _RoomAllocationList({
    required this.items,
    required this.surfaceColor,
    required this.dividerColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return _AiEmptyBox(
        title: 'No allocation recommendations yet',
        subtitle: 'Add vacant rooms or beds to see AI stay-duration fit scores.',
        surfaceColor: surfaceColor,
        dividerColor: dividerColor,
        textPrimary: textPrimary,
        textSecondary: textSecondary,
      );
    }
    return Column(
      children: items.map((item) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Room ${item.roomNo} · ${item.floorName}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                  Text(
                    'Fit ${item.fitScore}% · ${item.recommendationTag}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.appleGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${item.vacantBeds}/${item.totalBeds} beds vacant · ${item.housekeepingStatus}',
                style: TextStyle(fontSize: 12.5, color: textSecondary),
              ),
              if (item.rationale.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  item.rationale,
                  style: TextStyle(fontSize: 12.5, color: textPrimary),
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _RiskProfilesList extends ConsumerWidget {
  final List<OccupantRiskProfileItem> items;
  final int propertyId;
  final Color surfaceColor;
  final Color dividerColor;
  final Color textPrimary;
  final Color textSecondary;

  const _RiskProfilesList({
    required this.items,
    required this.propertyId,
    required this.surfaceColor,
    required this.dividerColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (items.isEmpty) {
      return _AiEmptyBox(
        title: 'All residents in healthy standing',
        subtitle: 'No overdue rent or DigiLocker compliance risks detected.',
        surfaceColor: surfaceColor,
        dividerColor: dividerColor,
        textPrimary: textPrimary,
        textSecondary: textSecondary,
      );
    }
    return Column(
      children: items.map((item) {
        final isHigh = item.riskBand.toUpperCase() == 'HIGH';
        final bandColor = isHigh
            ? AppColors.appleRed
            : item.riskBand.toUpperCase() == 'MEDIUM'
                ? AppColors.appleOrange
                : AppColors.appleGreen;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${item.occupantName} · Room ${item.roomNo}',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    '${item.riskBand} (${item.riskScore})',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: bandColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Overdue ₹${item.overdueAmount.toStringAsFixed(0)} · DigiLocker: ${item.isDigiLockerVerified ? 'Verified' : 'Pending'}',
                style: TextStyle(fontSize: 12.5, color: textSecondary),
              ),
              if (item.riskFactors.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  item.riskFactors.join(' · '),
                  style: TextStyle(fontSize: 12, color: textSecondary),
                ),
              ],
              if (item.recommendedAction.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  'Action: ${item.recommendedAction}',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
              ],
              if (isHigh && propertyId > 0) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    color: AppTheme.primaryColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    onPressed: () async {
                      await ref.read(operationsNotifierProvider.notifier).sendBroadcast(
                            propertyId: propertyId,
                            tier: 1,
                            title: 'Action Required: ${item.occupantName}',
                            body: item.recommendedAction.isNotEmpty
                                ? item.recommendedAction
                                : 'Please complete pending rent or DigiLocker KYC verification.',
                          );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Tier-1 priority reminder dispatched.'),
                          ),
                        );
                      }
                    },
                    child: const Text(
                      'Send Tier-1 Reminder',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _TaskRoutingList extends StatelessWidget {
  final List<SmartTaskRoutingItem> items;
  final Color surfaceColor;
  final Color dividerColor;
  final Color textPrimary;
  final Color textSecondary;

  const _TaskRoutingList({
    required this.items,
    required this.surfaceColor,
    required this.dividerColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return _AiEmptyBox(
        title: 'No pending tasks to route',
        subtitle: 'Open maintenance tickets and dirty rooms will appear here with smart staff assignments.',
        surfaceColor: surfaceColor,
        dividerColor: dividerColor,
        textPrimary: textPrimary,
        textSecondary: textSecondary,
      );
    }
    return Column(
      children: items.map((item) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${item.title} · Room ${item.roomNo}',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    'SLA ${item.slaMinutes}m',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Assign to: ${item.recommendedStaffName} (${item.recommendedStaffRole}) · ${item.priority}',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
              if (item.routingReason.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  item.routingReason,
                  style: TextStyle(fontSize: 12, color: textSecondary),
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _AiEmptyBox extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color surfaceColor;
  final Color dividerColor;
  final Color textPrimary;
  final Color textSecondary;

  const _AiEmptyBox({
    required this.title,
    required this.subtitle,
    required this.surfaceColor,
    required this.dividerColor,
    required this.textPrimary,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: dividerColor),
      ),
      child: Column(
        children: [
          Icon(CupertinoIcons.sparkles, size: 28, color: textSecondary),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: textSecondary),
          ),
        ],
      ),
    );
  }
}
