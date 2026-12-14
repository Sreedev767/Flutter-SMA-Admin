import 'package:flutter/material.dart';
import '../design/design.dart';
import '../design_system/foundation/colors/app_colors.dart';
import '../design_system/foundation/colors/semantic_colors.dart';
import '../design_system/theme/app_theme_extension.dart';
import '../design_system/theme/builders/button_theme.dart';
import '../design_system/theme/builders/card_theme.dart';
import '../design_system/theme/builders/chip_theme.dart';
import '../design_system/theme/builders/dialog_theme.dart';
import '../design_system/theme/builders/input_theme.dart';
import '../design_system/theme/builders/list_tile_theme.dart';
import '../design_system/theme/builders/navigation_theme.dart';
import '../design_system/theme/builders/search_theme.dart';
import '../design_system/theme/builders/sheet_theme.dart';
import '../design_system/theme/builders/snackbar_theme.dart';
import 'dashboard_theme_extension.dart';

class AppTheme {
  // DormIn Apple HIG Static References
  static const Color primaryColor = AppColors.brandRose;
  static const Color primaryGradientStart = AppColors.brandRoseGradientStart;
  static const Color primaryGradientEnd = AppColors.brandRoseGradientEnd;
  static const Color darkBackground = AppColors.darkBackground;
  static const Color cardDarkBackground = AppColors.darkSurface;
  static const Color lightBackground = AppColors.lightBackground;
  static const Color cardLightBackground = AppColors.lightSurface;
  static const Color textPrimaryDark = AppColors.darkTextPrimary;
  static const Color textSecondaryDark = AppColors.darkTextSecondary;
  static const Color textPrimaryLight = AppColors.lightTextPrimary;
  static const Color textSecondaryLight = AppColors.lightTextSecondary;
  static const Color hairlineDividerLight = AppColors.lightGroupedSeparator;
  static const Color hairlineDividerDark = AppColors.darkSeparator;
  static const Color inputBorderLight = AppColors.lightBorder;
  static const Color disabledFillLight = Color(0xFFD1D1D6);
  static const Color successColor = AppColors.appleGreen;
  static const Color errorColor = AppColors.appleRed;

  static ThemeData lightTheme() {
    final semanticColors = SemanticColors.light();
    final designTokens = DesignTokensExtension.light();
    final baseTextTheme = designTokens.typography.toMaterialTextTheme(
      primaryColor: designTokens.colors.textPrimary,
      secondaryColor: designTokens.colors.textSecondary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: designTokens.colors.brandPrimary,
      scaffoldBackgroundColor: designTokens.colors.background,
      dividerColor: designTokens.colors.divider,
      cupertinoOverrideTheme: designTokens.toCupertinoTheme(),
      colorScheme: ColorScheme.light(
        primary: designTokens.colors.brandPrimary,
        secondary: designTokens.colors.textPrimary,
        tertiary: designTokens.colors.info.accent,
        surface: designTokens.colors.surface,
        error: designTokens.colors.danger.accent,
        onPrimary: designTokens.colors.onBrand,
        onSecondary: designTokens.colors.textInverse,
        onSurface: designTokens.colors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: semanticColors.background,
        foregroundColor: semanticColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: baseTextTheme.titleLarge?.copyWith(
          color: semanticColors.textPrimary,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: semanticColors.divider,
        thickness: 1,
        space: 1,
      ),
      textTheme: baseTextTheme,
      inputDecorationTheme: AppInputTheme.inputDecorationTheme(semanticColors, baseTextTheme),
      elevatedButtonTheme: AppButtonTheme.elevatedButtonTheme(semanticColors, baseTextTheme),
      outlinedButtonTheme: AppButtonTheme.outlinedButtonTheme(semanticColors, baseTextTheme),
      textButtonTheme: AppButtonTheme.textButtonTheme(semanticColors, baseTextTheme),
      cardTheme: AppCardTheme.cardTheme(semanticColors),
      navigationBarTheme: AppNavigationTheme.navigationBarTheme(semanticColors, baseTextTheme),
      dialogTheme: AppDialogTheme.dialogTheme(semanticColors, baseTextTheme),
      bottomSheetTheme: AppSheetTheme.bottomSheetTheme(semanticColors),
      chipTheme: AppChipTheme.chipTheme(semanticColors, baseTextTheme),
      listTileTheme: AppListTileTheme.listTileTheme(semanticColors, baseTextTheme),
      searchBarTheme: AppSearchTheme.searchBarTheme(semanticColors, baseTextTheme),
      snackBarTheme: AppSnackBarTheme.snackBarTheme(semanticColors, baseTextTheme),
      extensions: [
        designTokens,
        AppThemeExtension.light(),
        DashboardThemeExtension.light(),
      ],
    );
  }

  static ThemeData darkTheme() {
    final semanticColors = SemanticColors.dark();
    final designTokens = DesignTokensExtension.dark();
    final baseTextTheme = designTokens.typography.toMaterialTextTheme(
      primaryColor: designTokens.colors.textPrimary,
      secondaryColor: designTokens.colors.textSecondary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: designTokens.colors.brandPrimary,
      scaffoldBackgroundColor: designTokens.colors.background,
      dividerColor: designTokens.colors.divider,
      cupertinoOverrideTheme: designTokens.toCupertinoTheme(),
      colorScheme: ColorScheme.dark(
        primary: designTokens.colors.brandPrimary,
        secondary: designTokens.colors.textPrimary,
        tertiary: designTokens.colors.info.accent,
        surface: designTokens.colors.surface,
        error: designTokens.colors.danger.accent,
        onPrimary: designTokens.colors.onBrand,
        onSecondary: designTokens.colors.background,
        onSurface: designTokens.colors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: semanticColors.background,
        foregroundColor: semanticColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: baseTextTheme.titleLarge?.copyWith(
          color: semanticColors.textPrimary,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: semanticColors.divider,
        thickness: 1,
        space: 1,
      ),
      textTheme: baseTextTheme,
      inputDecorationTheme: AppInputTheme.inputDecorationTheme(semanticColors, baseTextTheme),
      elevatedButtonTheme: AppButtonTheme.elevatedButtonTheme(semanticColors, baseTextTheme),
      outlinedButtonTheme: AppButtonTheme.outlinedButtonTheme(semanticColors, baseTextTheme),
      textButtonTheme: AppButtonTheme.textButtonTheme(semanticColors, baseTextTheme),
      cardTheme: AppCardTheme.cardTheme(semanticColors),
      navigationBarTheme: AppNavigationTheme.navigationBarTheme(semanticColors, baseTextTheme),
      dialogTheme: AppDialogTheme.dialogTheme(semanticColors, baseTextTheme),
      bottomSheetTheme: AppSheetTheme.bottomSheetTheme(semanticColors),
      chipTheme: AppChipTheme.chipTheme(semanticColors, baseTextTheme),
      listTileTheme: AppListTileTheme.listTileTheme(semanticColors, baseTextTheme),
      searchBarTheme: AppSearchTheme.searchBarTheme(semanticColors, baseTextTheme),
      snackBarTheme: AppSnackBarTheme.snackBarTheme(semanticColors, baseTextTheme),
      extensions: [
        designTokens,
        AppThemeExtension.dark(),
        DashboardThemeExtension.dark(),
      ],
    );
  }
}
