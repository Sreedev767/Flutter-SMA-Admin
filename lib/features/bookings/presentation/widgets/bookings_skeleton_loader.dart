import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/design_system/design_system.dart';

/// Apple HIG G2 Squircle shimmer skeletons for the Bookings Hub.
class BookingsSkeletonLoader extends StatelessWidget {
  const BookingsSkeletonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark
        ? AppColors.darkElevatedSurface
        : const Color(0xFFE5E5EA);
    final highlightColor = isDark
        ? const Color(0xFF3A3A3C)
        : const Color(0xFFF2F2F7);

    return Column(
      children: List.generate(
        4,
        (index) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            height: 156,
            decoration: AppShapes.decoration(
              color: baseColor,
              radius: AppShapes.cardRadius,
            ),
          )
              .animate(onPlay: (controller) => controller.repeat())
              .shimmer(duration: 1200.ms, color: highlightColor),
        ),
      ),
    );
  }
}
