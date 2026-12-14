import 'package:flutter/material.dart';
import '../../foundation/colors/semantic_colors.dart';
import '../../foundation/shapes/app_shapes.dart';
import '../../foundation/sizing/sizing_tokens.dart';

/// Modular Button Theme Builder enforcing iOS G2 Squircle (14px, cornerSmoothing 0.7).
abstract class AppButtonTheme {
  static ElevatedButtonThemeData elevatedButtonTheme(
    SemanticColors colors,
    TextTheme textTheme,
  ) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(AppSizing.minTouchTarget, 50),
        backgroundColor: colors.brandPrimary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: colors.interactiveDisabled,
        disabledForegroundColor: Colors.white,
        elevation: 0,
        shape: AppShapes.button(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }

  static OutlinedButtonThemeData outlinedButtonTheme(
    SemanticColors colors,
    TextTheme textTheme,
  ) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(AppSizing.minTouchTarget, 50),
        foregroundColor: colors.textPrimary,
        side: BorderSide(color: colors.border, width: 1),
        shape: AppShapes.button(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }

  static TextButtonThemeData textButtonTheme(
    SemanticColors colors,
    TextTheme textTheme,
  ) {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(AppSizing.minTouchTarget, 44),
        foregroundColor: colors.brandPrimary,
        shape: AppShapes.button(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
