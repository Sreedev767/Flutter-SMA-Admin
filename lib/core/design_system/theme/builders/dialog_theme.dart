import 'package:flutter/material.dart';
import '../../foundation/colors/semantic_colors.dart';
import '../../foundation/radius/radius_tokens.dart';

/// Modular Dialog Theme Builder for M3.
abstract class AppDialogTheme {
  static DialogThemeData dialogTheme(SemanticColors colors, TextTheme textTheme) {
    return DialogThemeData(
      backgroundColor: colors.surface,
      elevation: 16,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.borderXl,
        side: BorderSide(color: colors.border),
      ),
      titleTextStyle: textTheme.headlineMedium?.copyWith(color: colors.textPrimary),
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
    );
  }
}
