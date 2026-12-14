import 'package:flutter/material.dart';
import '../../foundation/colors/semantic_colors.dart';
import '../../foundation/shapes/app_shapes.dart';

/// Modular Bottom Sheet Theme Builder enforcing iOS G2 Squircle (28px top corners).
abstract class AppSheetTheme {
  static BottomSheetThemeData bottomSheetTheme(SemanticColors colors) {
    return BottomSheetThemeData(
      backgroundColor: colors.surface,
      modalBackgroundColor: colors.surface,
      elevation: 0,
      shape: AppShapes.sheet(side: BorderSide(color: colors.divider, width: 1)),
      dragHandleColor: colors.textMuted,
      showDragHandle: true,
    );
  }
}
