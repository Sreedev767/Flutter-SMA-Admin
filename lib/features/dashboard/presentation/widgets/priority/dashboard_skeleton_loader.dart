import 'package:flutter/material.dart';

import '../../../../../core/design/design.dart';

/// Reduced-motion-safe G2 squircle skeleton placeholders matching the Priority
/// Dashboard layout using canonical `/core/design` [SkeletonLoader] primitives.
class DashboardSkeletonLoader extends StatelessWidget {
  const DashboardSkeletonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SkeletonLoader(height: 196, radius: DesignRadii.sheet),
        SizedBox(height: DesignSpacing.s20),
        Row(
          children: [
            Expanded(
              child: SkeletonLoader(height: 70, radius: DesignRadii.tile),
            ),
            SizedBox(width: DesignSpacing.s12),
            Expanded(
              child: SkeletonLoader(height: 70, radius: DesignRadii.tile),
            ),
          ],
        ),
        SizedBox(height: DesignSpacing.s12),
        Row(
          children: [
            Expanded(
              child: SkeletonLoader(height: 70, radius: DesignRadii.tile),
            ),
            SizedBox(width: DesignSpacing.s12),
            Expanded(
              child: SkeletonLoader(height: 70, radius: DesignRadii.tile),
            ),
          ],
        ),
        SizedBox(height: DesignSpacing.s20),
        SkeletonLoader(height: 168, radius: DesignRadii.card),
        SizedBox(height: DesignSpacing.s20),
        SkeletonLoader(height: 195, radius: DesignRadii.card),
      ],
    );
  }
}
