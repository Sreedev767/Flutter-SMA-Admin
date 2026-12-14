import 'package:flutter/material.dart';
import '../../foundation/colors/semantic_colors.dart';

/// Modular ListTile Theme Builder for M3.
abstract class AppListTileTheme {
  static ListTileThemeData listTileTheme(SemanticColors colors, TextTheme textTheme) {
    return ListTileThemeData(
      tileColor: colors.surface,
      selectedTileColor: colors.surfaceElevated,
      iconColor: colors.textSecondary,
      selectedColor: colors.brandPrimary,
      textColor: colors.textPrimary,
      titleTextStyle: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      subtitleTextStyle: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      horizontalTitleGap: 12,
    );
  }
}
