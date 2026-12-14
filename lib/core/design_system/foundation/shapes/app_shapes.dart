import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/material.dart';

/// Mandatory Apple iOS G2 Curvature (Squircle) Shape Tokens.
/// All interactive cards, tiles, inputs, buttons, chips, and sheets use
/// `cornerSmoothing: 0.7` via `figma_squircle`.
abstract final class AppShapes {
  static const double cornerSmoothing = 0.7;

  // Radius tokens
  static const double cardRadius = 20.0;
  static const double tileRadius = 16.0;
  static const double buttonRadius = 14.0;
  static const double inputRadius = 14.0;
  static const double chipRadius = 12.0;
  static const double sheetRadius = 28.0;

  // SmoothBorderRadius tokens
  static SmoothBorderRadius smoothRadius(double radius) => SmoothBorderRadius(
    cornerRadius: radius,
    cornerSmoothing: cornerSmoothing,
  );

  static SmoothBorderRadius get cardBorderRadius => smoothRadius(cardRadius);
  static SmoothBorderRadius get tileBorderRadius => smoothRadius(tileRadius);
  static SmoothBorderRadius get buttonBorderRadius =>
      smoothRadius(buttonRadius);
  static SmoothBorderRadius get inputBorderRadius => smoothRadius(inputRadius);
  static SmoothBorderRadius get chipBorderRadius => smoothRadius(chipRadius);
  static SmoothBorderRadius get sheetBorderRadius => SmoothBorderRadius.only(
    topLeft: SmoothRadius(
      cornerRadius: sheetRadius,
      cornerSmoothing: cornerSmoothing,
    ),
    topRight: SmoothRadius(
      cornerRadius: sheetRadius,
      cornerSmoothing: cornerSmoothing,
    ),
  );

  // SmoothRectangleBorder helpers
  static SmoothRectangleBorder card({BorderSide side = BorderSide.none}) =>
      SmoothRectangleBorder(borderRadius: cardBorderRadius, side: side);

  static SmoothRectangleBorder tile({BorderSide side = BorderSide.none}) =>
      SmoothRectangleBorder(borderRadius: tileBorderRadius, side: side);

  static SmoothRectangleBorder button({BorderSide side = BorderSide.none}) =>
      SmoothRectangleBorder(borderRadius: buttonBorderRadius, side: side);

  static SmoothRectangleBorder input({BorderSide side = BorderSide.none}) =>
      SmoothRectangleBorder(borderRadius: inputBorderRadius, side: side);

  static SmoothRectangleBorder chip({BorderSide side = BorderSide.none}) =>
      SmoothRectangleBorder(borderRadius: chipBorderRadius, side: side);

  static SmoothRectangleBorder sheet({BorderSide side = BorderSide.none}) =>
      SmoothRectangleBorder(borderRadius: sheetBorderRadius, side: side);

  static ShapeDecoration decoration({
    required Color color,
    double radius = cardRadius,
    Color? borderColor,
    double borderWidth = 1.0,
    Gradient? gradient,
    List<BoxShadow>? shadows,
  }) {
    return ShapeDecoration(
      color: gradient == null ? color : null,
      gradient: gradient,
      shadows: shadows,
      shape: SmoothRectangleBorder(
        borderRadius: smoothRadius(radius),
        side: borderColor != null
            ? BorderSide(color: borderColor, width: borderWidth)
            : BorderSide.none,
      ),
    );
  }
}
