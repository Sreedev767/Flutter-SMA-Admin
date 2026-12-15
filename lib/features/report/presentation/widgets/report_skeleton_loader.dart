import 'package:flutter/material.dart';

import '../../../../core/design/design.dart';

/// Reduced-motion-safe single-ticker skeleton loader for Report screens
/// (replaces hardcoded dark `0xFF18181B` boxes so Light & OLED Dark both work).
class ReportSkeletonLoader extends StatelessWidget {
  const ReportSkeletonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonPulseScope(
      child: Column(
        children: List.generate(
          5,
          (_) => const Padding(
            padding: EdgeInsets.only(bottom: DesignSpacing.s12),
            child: SkeletonLoader.card(lines: 3),
          ),
        ),
      ),
    );
  }
}
