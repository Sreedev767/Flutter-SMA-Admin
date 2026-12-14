import 'package:flutter/material.dart';
import '../../foundation/colors/semantic_colors.dart';
import '../../foundation/shapes/app_shapes.dart';

/// Modular Chip Theme Builder enforcing iOS G2 Squircle (12px).
abstract class AppChipTheme {
  static ChipThemeData chipTheme(SemanticColors colors, TextTheme textTheme) {
    return ChipThemeData(
      backgroundColor: colors.surfaceContainer,
      disabledColor: colors.interactiveDisabled,
      selectedColor: colors.brandPrimary.withValues(alpha: 0.14),
      secondarySelectedColor: colors.brandPrimary,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      labelStyle: textTheme.labelSmall?.copyWith(
        color: colors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      secondaryLabelStyle: textTheme.labelSmall?.copyWith(
        color: colors.brandPrimary,
        fontWeight: FontWeight.w600,
      ),
      shape: AppShapes.chip(side: BorderSide(color: colors.divider, width: 1)),
    );
  }
}
