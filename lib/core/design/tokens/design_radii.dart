import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/material.dart';

/// Canonical Apple HIG G2 Squircle Radius & Shape Tokens (`DS-07`).
///
/// Strict three-tier surface radius contract:
/// - **Card:** `20` (cards, KPI blocks, summary containers)
/// - **Tile:** `14` (bed tiles, buttons, text fields, interactive list rows)
/// - **Chip:** `12` (status chips, filter pills, compact tags)
/// - **Sheet:** `28` (bottom sheet top corners)
abstract final class DesignRadii {
  static const double cornerSmoothing = 0.7;

  static const double card = 20.0;
  static const double tile = 14.0;
  static const double chip = 12.0;
  static const double sheet = 28.0;
  static const double pill = 999.0;

  static SmoothBorderRadius smooth(double radius) => SmoothBorderRadius(
    cornerRadius: radius,
    cornerSmoothing: cornerSmoothing,
  );

  static SmoothBorderRadius get cardBorderRadius => smooth(card);
  static SmoothBorderRadius get tileBorderRadius => smooth(tile);
  static SmoothBorderRadius get chipBorderRadius => smooth(chip);
  static SmoothBorderRadius get pillBorderRadius => smooth(pill);

  static SmoothBorderRadius get sheetBorderRadius => SmoothBorderRadius.only(
    topLeft: SmoothRadius(
      cornerRadius: sheet,
      cornerSmoothing: cornerSmoothing,
    ),
    topRight: SmoothRadius(
      cornerRadius: sheet,
      cornerSmoothing: cornerSmoothing,
    ),
  );

  static SmoothRectangleBorder cardShape({BorderSide side = BorderSide.none}) =>
      SmoothRectangleBorder(borderRadius: cardBorderRadius, side: side);

  static SmoothRectangleBorder tileShape({BorderSide side = BorderSide.none}) =>
      SmoothRectangleBorder(borderRadius: tileBorderRadius, side: side);

  static SmoothRectangleBorder chipShape({BorderSide side = BorderSide.none}) =>
      SmoothRectangleBorder(borderRadius: chipBorderRadius, side: side);

  static SmoothRectangleBorder pillShape({BorderSide side = BorderSide.none}) =>
      SmoothRectangleBorder(borderRadius: pillBorderRadius, side: side);

  static SmoothRectangleBorder sheetShape({
    BorderSide side = BorderSide.none,
  }) => SmoothRectangleBorder(borderRadius: sheetBorderRadius, side: side);

  /// Safe squircle [ShapeDecoration] helper that guarantees `color` and
  /// `gradient` are never passed simultaneously (avoiding Flutter 3.x assertions).
  static ShapeDecoration decoration({
    Color? color,
    Gradient? gradient,
    double radius = card,
    Color? borderColor,
    double borderWidth = 1.0,
    List<BoxShadow>? shadows,
  }) {
    return ShapeDecoration(
      color: gradient == null ? color : null,
      gradient: gradient,
      shadows: shadows,
      shape: SmoothRectangleBorder(
        borderRadius: smooth(radius),
        side: borderColor != null
            ? BorderSide(color: borderColor, width: borderWidth)
            : BorderSide.none,
      ),
    );
  }
}
