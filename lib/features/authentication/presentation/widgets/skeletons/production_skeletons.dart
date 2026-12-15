import 'package:flutter/material.dart';
import '../../../../../core/design/design.dart';
import '../../../../../core/theme/app_theme.dart';

/// Shared-ticker, reduced-motion-safe skeleton placeholder (`P2`: delegates to
/// [SkeletonLoader] so layouts wrapped in [SkeletonPulseScope] use 1 shared
/// controller instead of 11 independent repeating controllers).
class SkeletonBox extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const SkeletonBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return SkeletonLoader(
      width: width,
      height: height,
      radius: borderRadius,
    );
  }
}

class DashboardSkeletonLayout extends StatelessWidget {
  const DashboardSkeletonLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SkeletonPulseScope(
      child: RepaintBoundary(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Container(
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.cardDarkBackground : Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SkeletonBox(width: 80, height: 80, borderRadius: 40),
                  SizedBox(height: 20),
                  SkeletonBox(width: 180, height: 24, borderRadius: 6),
                  SizedBox(height: 8),
                  SkeletonBox(width: 220, height: 16, borderRadius: 4),
                  SizedBox(height: 20),
                  SkeletonBox(width: 120, height: 28, borderRadius: 14),
                  SizedBox(height: 28),
                  Divider(),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SkeletonBox(width: 100, height: 16),
                      SkeletonBox(width: 80, height: 16),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SkeletonBox(width: 100, height: 16),
                      SkeletonBox(width: 60, height: 16),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SkeletonBox(width: 130, height: 16),
                      SkeletonBox(width: 70, height: 16),
                    ],
                  ),
                  SizedBox(height: 28),
                  SkeletonBox(
                    width: double.infinity,
                    height: 48,
                    borderRadius: 12,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
