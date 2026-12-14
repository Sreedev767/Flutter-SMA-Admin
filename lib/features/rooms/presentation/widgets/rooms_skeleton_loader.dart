import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/design_system/design_system.dart';

/// Solid-surface G2 Squircle skeleton loader for the Visual Floor & Bed Map.
class RoomsSkeletonLoader extends StatelessWidget {
  const RoomsSkeletonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bone = isDark
        ? AppColors.darkElevatedSurface
        : const Color(0xFFE5E5EA);

    Widget box(double width, double height, {double radius = 10}) {
      return Container(
        width: width,
        height: height,
        decoration: AppShapes.decoration(color: bone, radius: radius),
      );
    }

    return Column(
          children: List.generate(3, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: IosG2Card(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        box(42, 42, radius: 13),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              box(120, 15, radius: 6),
                              const SizedBox(height: 6),
                              box(180, 12, radius: 6),
                            ],
                          ),
                        ),
                        box(44, 24, radius: 8),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: box(double.infinity, 56, radius: 14)),
                        const SizedBox(width: 10),
                        Expanded(child: box(double.infinity, 56, radius: 14)),
                        const SizedBox(width: 10),
                        Expanded(child: box(double.infinity, 56, radius: 14)),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .fade(begin: 0.55, end: 1.0, duration: 850.ms, curve: Curves.easeInOut);
  }
}
