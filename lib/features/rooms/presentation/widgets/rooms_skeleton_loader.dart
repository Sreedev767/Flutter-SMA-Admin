import 'package:flutter/material.dart';

import '../../../../core/design/design.dart';

/// Reduced-motion-safe single-ticker G2 skeleton loader for the Live Occupancy
/// Board and Manage Rooms & Beds screens.
class RoomsSkeletonLoader extends StatelessWidget {
  const RoomsSkeletonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonPulseScope(
      child: Column(
        children: List.generate(3, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: DesignSpacing.s16),
            child: AppCard(
              padding: DesignSpacing.insetCard,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      SkeletonLoader(
                        width: 42,
                        height: 42,
                        radius: DesignRadii.tile,
                      ),
                      SizedBox(width: DesignSpacing.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SkeletonLoader(width: 120, height: 15, radius: 6),
                            SizedBox(height: DesignSpacing.s8),
                            SkeletonLoader(width: 180, height: 12, radius: 6),
                          ],
                        ),
                      ),
                      SkeletonLoader(width: 44, height: 24, radius: 8),
                    ],
                  ),
                  const SizedBox(height: DesignSpacing.s16),
                  const Row(
                    children: [
                      Expanded(
                        child: SkeletonLoader(
                          height: 56,
                          radius: DesignRadii.tile,
                        ),
                      ),
                      SizedBox(width: DesignSpacing.s12),
                      Expanded(
                        child: SkeletonLoader(
                          height: 56,
                          radius: DesignRadii.tile,
                        ),
                      ),
                      SizedBox(width: DesignSpacing.s12),
                      Expanded(
                        child: SkeletonLoader(
                          height: 56,
                          radius: DesignRadii.tile,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
