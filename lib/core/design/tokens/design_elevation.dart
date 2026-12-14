import 'package:flutter/material.dart';

import 'design_colors.dart';

/// Theme-aware Elevation & Shadow Tokens.
///
/// - **Light Mode:** Soft Apple HIG layered shadows that subtly lift white cards
///   off the `#F2F2F7` grouped canvas.
/// - **Pure OLED Dark Mode:** Cards rely on 1px structural borders (`#3A3A3C`)
///   and tonal elevation (`#1C1C1E` -> `#2C2C2E`) rather than muddy drop shadows;
///   only floating overlays and primary Crimson CTAs carry depth.
abstract final class DesignElevation {
  static const List<BoxShadow> none = <BoxShadow>[];

  /// Subtle card lift (e.g., standard `AppCard`, KPI tile).
  static List<BoxShadow> sm({required bool isDark}) => isDark
      ? none
      : const <BoxShadow>[
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ];

  /// Elevated container lift (e.g., popovers, active filter bars, selected cards).
  static List<BoxShadow> md({required bool isDark}) => isDark
      ? none
      : const <BoxShadow>[
          BoxShadow(
            color: Color(0x120F172A),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ];

  /// Floating overlays (e.g., bottom sheets, floating bottom nav bar, modals).
  static List<BoxShadow> floating({required bool isDark}) => isDark
      ? const <BoxShadow>[
          BoxShadow(
            color: Color(0x99000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ]
      : const <BoxShadow>[
          BoxShadow(
            color: Color(0x1F0F172A),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ];

  /// Subtle DormIn Crimson glow reserved for primary hero/floating CTAs.
  static List<BoxShadow> brandGlow({required bool isDark}) => <BoxShadow>[
    BoxShadow(
      color: DesignPrimitives.crimson500.withValues(alpha: isDark ? 0.32 : 0.24),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];
}
