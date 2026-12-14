import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design_system/design_system.dart';
import 'property_subscription_model.dart';

/// Compact live Subscription & Inventory Capacity card shown on `/rooms`.
/// Displays the owner's verified active plan, exact Room & Bed usage vs. plan
/// quotas, and the next available upgrade tier's allowance.
class SubscriptionQuotaBanner extends StatelessWidget {
  final PropertySubscriptionSnapshot snapshot;
  final int liveRoomCount;
  final int liveBedCount;
  final VoidCallback onComparePlans;

  const SubscriptionQuotaBanner({
    super.key,
    required this.snapshot,
    required this.liveRoomCount,
    required this.liveBedCount,
    required this.onComparePlans,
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
    final surface = isDark ? AppColors.darkSurface : Colors.white;
    final borderColor = isDark
        ? AppColors.darkSeparator
        : const Color(0xFFE2E8F0);

    final usedRooms = snapshot.effectiveRoomUsage(liveRoomCount);
    final usedBeds = snapshot.effectiveBedUsage(liveBedCount);
    final maxRooms = snapshot.maxRooms;
    final maxBeds = snapshot.maxBeds;
    final atRoomLimit = snapshot.isAtRoomLimit(liveRoomCount);
    final atBedLimit = snapshot.isAtBedLimit(liveBedCount);
    final nearRoomLimit =
        maxRooms != null && maxRooms > 0 && (usedRooms / maxRooms) >= 0.8;

    final Color statusColor;
    final String statusBadge;
    if (!snapshot.hasActiveSubscription || snapshot.isExpired) {
      statusColor = AppColors.appleRed;
      statusBadge = snapshot.isExpired ? 'Expired' : 'No Active Plan';
    } else if (atRoomLimit || atBedLimit) {
      statusColor = AppColors.appleOrange;
      statusBadge = 'Limit Reached';
    } else if (snapshot.isExpiringSoon) {
      statusColor = AppColors.appleOrange;
      statusBadge = 'Expiring in ${snapshot.daysRemaining ?? 0}d';
    } else {
      statusColor = AppColors.appleGreen;
      statusBadge = 'Active';
    }

    final upgradeHint = snapshot.nextUpgradeHeadline();
    final roomProgress = snapshot.roomUsageRatio(liveRoomCount);

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onComparePlans();
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: (atRoomLimit || atBedLimit || snapshot.isExpired)
                ? statusColor.withValues(alpha: 0.45)
                : borderColor,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: isDark ? 0.22 : 0.12),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    atRoomLimit || atBedLimit || snapshot.isExpired
                        ? CupertinoIcons.exclamationmark_shield_fill
                        : CupertinoIcons.checkmark_seal_fill,
                    size: 16,
                    color: statusColor,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              '${snapshot.planName} Plan',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: primaryText,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(
                                alpha: isDark ? 0.22 : 0.12,
                              ),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Text(
                              statusBadge,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _quotaSummaryLine(
                          usedRooms: usedRooms,
                          maxRooms: maxRooms,
                          usedBeds: usedBeds,
                          maxBeds: maxBeds,
                        ),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Plans',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandRose,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      CupertinoIcons.chevron_right,
                      size: 13,
                      color: AppColors.brandRose,
                    ),
                  ],
                ),
              ],
            ),
            if (maxRooms != null && maxRooms > 0) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: roomProgress,
                  minHeight: 6,
                  backgroundColor: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : const Color(0xFFF1F5F9),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    atRoomLimit
                        ? AppColors.appleRed
                        : (nearRoomLimit
                              ? AppColors.appleOrange
                              : AppColors.brandRose),
                  ),
                ),
              ),
            ],
            if (upgradeHint != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    CupertinoIcons.arrow_up_circle_fill,
                    size: 14,
                    color: AppColors.brandRose,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      upgradeHint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: primaryText,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _quotaSummaryLine({
    required int usedRooms,
    required int? maxRooms,
    required int usedBeds,
    required int? maxBeds,
  }) {
    final roomPart = maxRooms != null && maxRooms > 0
        ? '$usedRooms / $maxRooms rooms (${(maxRooms - usedRooms).clamp(0, maxRooms)} left)'
        : '$usedRooms rooms';
    final bedPart = maxBeds != null && maxBeds > 0
        ? '$usedBeds / $maxBeds beds'
        : '$usedBeds beds';
    return '$roomPart · $bedPart';
  }
}

/// Full 90%-height Plan Verification & Upgrade Comparison Sheet.
/// Shows the verified live subscription plan, exact Room/Bed/Staff quotas, and
/// every available upgrade plan fetched from `POST /api/Subscription/ListSubscriptionPlans`.
Future<void> showSubscriptionPlanComparisonSheet({
  required BuildContext context,
  required PropertySubscriptionSnapshot snapshot,
  required int liveRoomCount,
  required int liveBedCount,
  String? limitBlockedReason,
}) {
  final usedRooms = snapshot.effectiveRoomUsage(liveRoomCount);
  final usedBeds = snapshot.effectiveBedUsage(liveBedCount);
  final plans = snapshot.sortedCatalogPlans;

  return showIosG2BottomSheet<void>(
    context: context,
    heightFactor: 0.90,
    title: '${snapshot.planName} Plan',
    subtitle: snapshot.propertyName.isNotEmpty
        ? '${snapshot.propertyName} · Verified Live Subscription'
        : 'Verified Live Subscription & Upgrade Limits',
    builder: (sheetCtx) {
      final isDark = Theme.of(sheetCtx).brightness == Brightness.dark;
      final primaryText = isDark
          ? AppColors.darkTextPrimary
          : AppColors.lightTextPrimary;
      final secondaryText = isDark
          ? AppColors.darkTextSecondary
          : AppColors.lightTextSecondary;
      final cardBg = isDark
          ? AppColors.darkElevatedSurface
          : const Color(0xFFF8FAFC);
      final border = isDark
          ? AppColors.darkSeparator
          : const Color(0xFFE2E8F0);

      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (limitBlockedReason != null &&
                limitBlockedReason.trim().isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: AppShapes.decoration(
                  color: AppColors.appleRed.withValues(
                    alpha: isDark ? 0.18 : 0.08,
                  ),
                  radius: 16,
                  borderColor: AppColors.appleRed.withValues(alpha: 0.35),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      CupertinoIcons.exclamationmark_triangle_fill,
                      size: 18,
                      color: AppColors.appleRed,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        limitBlockedReason,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.appleRed,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Current Verified Subscription Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppShapes.decoration(
                color: cardBg,
                radius: 18,
                borderColor: border,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'CURRENT PLAN · ${snapshot.planTier}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: secondaryText,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: (snapshot.hasActiveSubscription
                                  ? AppColors.appleGreen
                                  : AppColors.appleRed)
                              .withValues(alpha: isDark ? 0.22 : 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          snapshot.expiryStatus.isNotEmpty
                              ? snapshot.expiryStatus
                              : snapshot.subscriptionStatus,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: snapshot.hasActiveSubscription
                                ? AppColors.appleGreen
                                : AppColors.appleRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    snapshot.planName,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: primaryText,
                    ),
                  ),
                  if (snapshot.planDescription.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      snapshot.planDescription,
                      style: TextStyle(fontSize: 12.5, color: secondaryText),
                    ),
                  ],
                  if (snapshot.expiryDate != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Valid until ${_formatDate(snapshot.expiryDate!)}${snapshot.daysRemaining != null ? ' (${snapshot.daysRemaining} days left)' : ''}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: secondaryText,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _QuotaMetricTile(
                          label: 'Rooms Used',
                          value: snapshot.maxRooms != null
                              ? '$usedRooms / ${snapshot.maxRooms}'
                              : '$usedRooms',
                          sublabel: snapshot.maxRooms != null
                              ? '${snapshot.remainingRooms(liveRoomCount) ?? 0} remaining'
                              : 'Unlimited',
                          accent: snapshot.isAtRoomLimit(liveRoomCount)
                              ? AppColors.appleRed
                              : AppColors.brandRose,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuotaMetricTile(
                          label: 'Beds Active',
                          value: snapshot.maxBeds != null
                              ? '$usedBeds / ${snapshot.maxBeds}'
                              : '$usedBeds',
                          sublabel: snapshot.maxBeds != null
                              ? '${snapshot.remainingBeds(liveBedCount) ?? 0} remaining'
                              : 'Per room occupancy',
                          accent: snapshot.isAtBedLimit(liveBedCount)
                              ? AppColors.appleRed
                              : AppColors.appleBlue,
                        ),
                      ),
                      if (snapshot.maxStaff != null) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuotaMetricTile(
                            label: 'Staff Limit',
                            value: '${snapshot.maxStaff}',
                            sublabel: 'Team seats',
                            accent: AppColors.appleGreen,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),
            Text(
              'AVAILABLE PLANS & NEXT UPGRADE CAPACITY',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: secondaryText,
              ),
            ),
            const SizedBox(height: 10),

            if (plans.isEmpty)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: AppShapes.decoration(
                  color: cardBg,
                  radius: 14,
                  borderColor: border,
                ),
                child: Text(
                  'No additional subscription plans returned from server.',
                  style: TextStyle(fontSize: 13, color: secondaryText),
                ),
              )
            else
              ...plans.map((plan) {
                final isCurrent = snapshot.planId == plan.planId;
                final isNextUpgrade =
                    snapshot.nextUpgradePlan?.planId == plan.planId;
                final extraRooms =
                    (plan.maxRooms != null && snapshot.maxRooms != null)
                    ? plan.maxRooms! - snapshot.maxRooms!
                    : null;
                final extraBeds =
                    (plan.maxBeds != null && snapshot.maxBeds != null)
                    ? plan.maxBeds! - snapshot.maxBeds!
                    : null;

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: AppShapes.decoration(
                    color: isNextUpgrade
                        ? AppColors.brandRose.withValues(
                            alpha: isDark ? 0.14 : 0.05,
                          )
                        : cardBg,
                    radius: 16,
                    borderColor: isCurrent
                        ? AppColors.appleGreen
                        : (isNextUpgrade ? AppColors.brandRose : border),
                    borderWidth: (isCurrent || isNextUpgrade) ? 1.4 : 1,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    plan.planName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: primaryText,
                                    ),
                                  ),
                                ),
                                if (isCurrent) ...[
                                  const SizedBox(width: 8),
                                  _PlanTag(
                                    label: 'Current',
                                    color: AppColors.appleGreen,
                                  ),
                                ] else if (isNextUpgrade) ...[
                                  const SizedBox(width: 8),
                                  _PlanTag(
                                    label: 'Recommended Next',
                                    color: AppColors.brandRose,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (plan.monthlyCost > 0)
                            Text(
                              '₹${plan.monthlyCost.round()}/mo',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: primaryText,
                              ),
                            ),
                        ],
                      ),
                      if (plan.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          plan.description,
                          style: TextStyle(
                            fontSize: 12,
                            color: secondaryText,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _CapacityChip(
                            icon: CupertinoIcons.house_fill,
                            label: plan.maxRooms != null
                                ? 'Up to ${plan.maxRooms} Rooms${(extraRooms != null && extraRooms > 0) ? ' (+$extraRooms)' : ''}'
                                : 'Rooms: Standard',
                          ),
                          if (plan.maxBeds != null)
                            _CapacityChip(
                              icon: CupertinoIcons.bed_double_fill,
                              label:
                                  'Up to ${plan.maxBeds} Beds${(extraBeds != null && extraBeds > 0) ? ' (+$extraBeds)' : ''}',
                            ),
                          if (plan.maxStaff != null)
                            _CapacityChip(
                              icon: CupertinoIcons.person_2_fill,
                              label: 'Up to ${plan.maxStaff} Staff',
                            ),
                          if (plan.yearlyCost > 0)
                            _CapacityChip(
                              icon: CupertinoIcons.calendar,
                              label: '₹${plan.yearlyCost.round()}/yr',
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              }),

            const SizedBox(height: 8),
            Text(
              'To upgrade or renew your property plan, contact your DormIn Platform Admin or upgrade from the billing portal.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: secondaryText, height: 1.4),
            ),
            const SizedBox(height: 12),
          ],
        ),
      );
    },
  );
}

class _QuotaMetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String sublabel;
  final Color accent;

  const _QuotaMetricTile({
    required this.label,
    required this.value,
    required this.sublabel,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkSeparator : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sublabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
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

class _PlanTag extends StatelessWidget {
  final String label;
  final Color color;

  const _PlanTag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.22 : 0.12),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _CapacityChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _CapacityChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: isDark ? AppColors.darkSeparator : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12.5,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

String _formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
}
