import 'package:flutter/material.dart';
import '../../foundation/colors/semantic_colors.dart';

/// Modular Navigation Theme Builder for M3.
abstract class AppNavigationTheme {
  static NavigationBarThemeData navigationBarTheme(SemanticColors colors, TextTheme textTheme) {
    return NavigationBarThemeData(
      backgroundColor: colors.surface,
      indicatorColor: colors.surfaceElevated,
      elevation: 8,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return textTheme.labelSmall?.copyWith(color: colors.brandPrimary);
        }
        return textTheme.labelSmall?.copyWith(color: colors.textSecondary);
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(color: colors.brandPrimary, size: 20);
        }
        return IconThemeData(color: colors.textSecondary, size: 20);
      }),
    );
  }
}
