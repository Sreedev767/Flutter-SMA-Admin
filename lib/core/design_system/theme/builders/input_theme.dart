import 'package:flutter/material.dart';
import '../../foundation/colors/semantic_colors.dart';
import '../../foundation/shapes/app_shapes.dart';

/// Modular InputDecoration Theme Builder enforcing iOS G2 Squircle (14px).
abstract class AppInputTheme {
  static InputDecorationTheme inputDecorationTheme(
    SemanticColors colors,
    TextTheme textTheme,
  ) {
    final radius = AppShapes.inputBorderRadius;
    return InputDecorationTheme(
      filled: true,
      fillColor: colors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: textTheme.bodyLarge?.copyWith(color: colors.textSecondary),
      labelStyle: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
      floatingLabelStyle: textTheme.bodySmall?.copyWith(color: colors.brandPrimary),
      errorStyle: textTheme.bodySmall?.copyWith(color: colors.danger),
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.border, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.border, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.brandPrimary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.danger, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.danger, width: 1.5),
      ),
    );
  }
}
