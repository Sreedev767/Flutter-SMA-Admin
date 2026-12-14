import 'package:flutter/material.dart';
import '../../foundation/colors/semantic_colors.dart';
import '../../foundation/radius/radius_tokens.dart';

/// Modular SnackBar Theme Builder for M3.
abstract class AppSnackBarTheme {
  static SnackBarThemeData snackBarTheme(SemanticColors colors, TextTheme textTheme) {
    return SnackBarThemeData(
      backgroundColor: colors.surfaceElevated,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: colors.textPrimary),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
      behavior: SnackBarBehavior.floating,
      elevation: 6,
    );
  }
}
