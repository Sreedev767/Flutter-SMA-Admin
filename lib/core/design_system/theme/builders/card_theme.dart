import 'package:flutter/material.dart';
import '../../foundation/colors/semantic_colors.dart';
import '../../foundation/shapes/app_shapes.dart';

/// Modular Card Theme Builder enforcing Apple iOS G2 Squircle (20px, cornerSmoothing 0.7).
abstract class AppCardTheme {
  static CardThemeData cardTheme(SemanticColors colors) {
    return CardThemeData(
      color: colors.surface,
      elevation: 0,
      shape: AppShapes.card(side: BorderSide(color: colors.divider, width: 1)),
      margin: EdgeInsets.zero,
    );
  }
}
