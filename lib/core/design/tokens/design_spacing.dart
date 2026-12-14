import 'package:flutter/material.dart';

/// Strict 4pt spatial grid, page gutters, touch-target floor, and desktop
/// max-width layout tokens (`DS-06`, `DS-07`).
abstract final class DesignSpacing {
  // 4pt grid scale
  static const double s0 = 0.0;
  static const double s4 = 4.0;
  static const double s8 = 8.0;
  static const double s12 = 12.0;
  static const double s16 = 16.0;
  static const double s20 = 20.0;
  static const double s24 = 24.0;
  static const double s32 = 32.0;
  static const double s40 = 40.0;
  static const double s48 = 48.0;
  static const double s56 = 56.0;
  static const double s64 = 64.0;

  // Semantic spatial aliases
  static const double pageGutterMobile = s16;
  static const double pageGutterDesktop = s24;
  static const double cardPadding = s16;
  static const double sectionGap = s24;
  static const double itemGap = s12;
  static const double chipGap = s8;

  // Accessibility touch-target minimum (>= 48dp per Material / WCAG 2.2)
  static const double minTouchTarget = s48;

  // Canonical Desktop Web layout max-widths (`DS-06`)
  static const double maxFormWidth = 640.0;
  static const double maxDataWidth = 1040.0;
  static const double desktopSidebarBreakpoint = 840.0;

  // Common EdgeInsets presets
  static const EdgeInsets insetCard = EdgeInsets.all(cardPadding);
  static const EdgeInsets insetPageMobile = EdgeInsets.symmetric(
    horizontal: pageGutterMobile,
  );
  static const EdgeInsets insetPageDesktop = EdgeInsets.symmetric(
    horizontal: pageGutterDesktop,
  );

  /// Responsive horizontal page gutter (`16dp` mobile, `24dp` desktop).
  static double pageGutter(double viewportWidth) =>
      viewportWidth >= desktopSidebarBreakpoint
      ? pageGutterDesktop
      : pageGutterMobile;
}
