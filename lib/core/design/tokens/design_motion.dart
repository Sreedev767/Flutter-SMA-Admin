import 'package:flutter/material.dart';

/// Canonical Motion Tokens (reduced-motion aware).
abstract final class DesignMotion {
  // Durations
  static const Duration instant = Duration.zero;
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration normal = Duration(milliseconds: 220);
  static const Duration emphasized = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 400);
  static const Duration skeletonPulse = Duration(milliseconds: 1200);

  // Curves
  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasizedCurve = Curves.fastOutSlowIn;
  static const Curve decelerate = Curves.easeOutQuart;
  static const Curve accelerate = Curves.easeInCubic;

  // Micro-interaction constants
  static const double pressScale = 0.97;

  /// Returns [Duration.zero] when the platform requests reduced motion.
  static Duration resolve(BuildContext context, Duration target) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Duration.zero;
    }
    return target;
  }
}
