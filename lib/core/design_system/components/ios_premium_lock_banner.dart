import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../foundation/colors/app_colors.dart';
import '../foundation/shapes/app_shapes.dart';
import 'ios_g2_button.dart';
import 'ios_g2_card.dart';

/// Solid high-contrast Apple HIG Premium/RBAC Lock Banner.
/// Renders crisp feedback for `PREMIUM_PLAN_REQUIRED`, `OWNER_ONLY_CAPABILITY`,
/// and `PERMISSION_DENIED` states.
class IosPremiumLockBanner extends StatelessWidget {
  final String title;
  final String message;
  final String errorCode;
  final String? requiredFeature;
  final VoidCallback? onUpgrade;

  const IosPremiumLockBanner({
    super.key,
    required this.title,
    required this.message,
    this.errorCode = 'PREMIUM_PLAN_REQUIRED',
    this.requiredFeature,
    this.onUpgrade,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPremiumGate = errorCode == 'PREMIUM_PLAN_REQUIRED';
    final accent = isPremiumGate
        ? AppColors.brandRose
        : (errorCode == 'OWNER_ONLY_CAPABILITY'
              ? AppColors.appleOrange
              : AppColors.appleRed);

    final badgeBg = accent.withValues(alpha: isDark ? 0.2 : 0.12);
    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final bodyColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return IosG2Card(
      padding: const EdgeInsets.all(18),
      borderColor: accent.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: ShapeDecoration(
                  color: badgeBg,
                  shape: SmoothRectangleBorder(
                    borderRadius: AppShapes.chipBorderRadius,
                  ),
                ),
                child: Icon(
                  isPremiumGate
                      ? CupertinoIcons.sparkles
                      : CupertinoIcons.lock_shield_fill,
                  size: 20,
                  color: accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: titleColor,
                      ),
                    ),
                    if (requiredFeature != null &&
                        requiredFeature!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        requiredFeature!.replaceAll('_', ' '),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.4,
              color: bodyColor,
            ),
          ),
          if (isPremiumGate && onUpgrade != null) ...[
            const SizedBox(height: 14),
            IosG2Button(
              label: 'Upgrade to Premium',
              leadingIcon: CupertinoIcons.arrow_up_circle_fill,
              height: 44,
              onPressed: onUpgrade,
            ),
          ],
        ],
      ),
    );
  }
}
