import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../../core/design_system/design_system.dart';

/// Smooth G2 squircle shimmer skeletons matching the Priority Dashboard layout.
class DashboardSkeletonLoader extends StatelessWidget {
  const DashboardSkeletonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final highlightColor = isDark
        ? AppColors.darkElevatedSurface
        : AppColors.lightGroupedSeparator;

    Widget shimmerBox({required double height, double radius = 20}) {
      return Container(
            height: height,
            decoration: AppShapes.decoration(
              color: baseColor,
              radius: radius,
              borderColor: isDark
                  ? AppColors.darkSeparator
                  : AppColors.lightGroupedSeparator,
            ),
          )
          .animate(onPlay: (c) => c.repeat())
          .shimmer(duration: 1200.ms, color: highlightColor);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        shimmerBox(height: 196, radius: 24),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: shimmerBox(height: 70, radius: 16)),
            const SizedBox(width: 12),
            Expanded(child: shimmerBox(height: 70, radius: 16)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: shimmerBox(height: 70, radius: 16)),
            const SizedBox(width: 12),
            Expanded(child: shimmerBox(height: 70, radius: 16)),
          ],
        ),
        const SizedBox(height: 22),
        shimmerBox(height: 168, radius: 20),
        const SizedBox(height: 22),
        shimmerBox(height: 195, radius: 20),
      ],
    );
  }
}
