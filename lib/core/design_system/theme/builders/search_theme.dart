import 'package:flutter/material.dart';
import '../../foundation/colors/semantic_colors.dart';
import '../../foundation/radius/radius_tokens.dart';

/// Modular SearchBar Theme Builder for M3.
abstract class AppSearchTheme {
  static SearchBarThemeData searchBarTheme(SemanticColors colors, TextTheme textTheme) {
    return SearchBarThemeData(
      backgroundColor: WidgetStateProperty.all(colors.surfaceContainer),
      elevation: WidgetStateProperty.all(0),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: AppRadius.borderMd,
          side: BorderSide(color: colors.border),
        ),
      ),
      hintStyle: WidgetStateProperty.all(textTheme.bodyMedium?.copyWith(color: colors.textMuted)),
      textStyle: WidgetStateProperty.all(textTheme.bodyMedium?.copyWith(color: colors.textPrimary)),
    );
  }
}
