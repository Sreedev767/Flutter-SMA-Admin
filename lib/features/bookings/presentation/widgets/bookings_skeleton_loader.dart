import 'package:flutter/material.dart';

import '../../../../core/design/design.dart';

/// Reduced-motion-safe single-ticker skeleton loader for the Bookings Hub.
class BookingsSkeletonLoader extends StatelessWidget {
  const BookingsSkeletonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonPulseScope(
      child: Column(
        children: List.generate(
          4,
          (index) => const Padding(
            padding: EdgeInsets.only(bottom: DesignSpacing.s12),
            child: SkeletonLoader.card(lines: 3),
          ),
        ),
      ),
    );
  }
}
