import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'brand_colors.dart';
import 'status_colors.dart';
import 'surface_colors.dart';

/// Centralized Role-Based Semantic Color Token Class (Apple HIG Dual Theme).
class SemanticColors {
  final Color brandPrimary;
  final Color brandSecondary;
  final Color brandAccent;
  final Color background;
  final Color surface;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceElevated;
  final Color textPrimary;
  final Color textSecondary;
  final Color textSubtle;
  final Color textMuted;
  final Color textDisabled;
  final Color border;
  final Color borderVariant;
  final Color divider;
  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color danger;
  final Color dangerContainer;
  final Color info;
  final Color infoContainer;
  final Color interactiveHover;
  final Color interactivePressed;
  final Color interactiveDisabled;

  const SemanticColors({
    required this.brandPrimary,
    required this.brandSecondary,
    required this.brandAccent,
    required this.background,
    required this.surface,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceElevated,
    required this.textPrimary,
    required this.textSecondary,
    required this.textSubtle,
    required this.textMuted,
    required this.textDisabled,
    required this.border,
    required this.borderVariant,
    required this.divider,
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.danger,
    required this.dangerContainer,
    required this.info,
    required this.infoContainer,
    required this.interactiveHover,
    required this.interactivePressed,
    required this.interactiveDisabled,
  });

  factory SemanticColors.dark() {
    return const SemanticColors(
      brandPrimary: BrandColors.primary,
      brandSecondary: AppColors.darkTextPrimary,
      brandAccent: BrandColors.accent,
      background: SurfaceColors.darkBackground,
      surface: SurfaceColors.darkCard,
      surfaceContainer: SurfaceColors.darkElevated,
      surfaceContainerHigh: SurfaceColors.darkSecondary,
      surfaceElevated: SurfaceColors.darkElevated,
      textPrimary: AppColors.darkTextPrimary,
      textSecondary: AppColors.darkTextSecondary,
      textSubtle: AppColors.darkTextTertiary,
      textMuted: Color(0xFF636366),
      textDisabled: Color(0xFF48484A),
      border: SurfaceColors.darkBorder,
      borderVariant: AppColors.darkSeparator,
      divider: SurfaceColors.darkDivider,
      success: AppColors.appleGreenDark,
      successContainer: StatusColors.successContainerDark,
      warning: AppColors.appleOrangeDark,
      warningContainer: StatusColors.warningContainerDark,
      danger: AppColors.appleRedDark,
      dangerContainer: StatusColors.dangerContainerDark,
      info: AppColors.appleBlueDark,
      infoContainer: StatusColors.infoContainerDark,
      interactiveHover: Color(0x1FFFFFFF),
      interactivePressed: Color(0x33FFFFFF),
      interactiveDisabled: Color(0xFF3A3A3C),
    );
  }

  factory SemanticColors.light() {
    return const SemanticColors(
      brandPrimary: BrandColors.primary,
      brandSecondary: AppColors.lightTextPrimary,
      brandAccent: BrandColors.accent,
      background: SurfaceColors.lightBackground,
      surface: SurfaceColors.lightCard,
      surfaceContainer: AppColors.lightSecondarySurface,
      surfaceContainerHigh: AppColors.lightGroupedSeparator,
      surfaceElevated: SurfaceColors.lightElevated,
      textPrimary: AppColors.lightTextPrimary,
      textSecondary: AppColors.lightTextSecondary,
      textSubtle: AppColors.lightTextTertiary,
      textMuted: AppColors.lightBorder,
      textDisabled: Color(0xFFC7C7CC),
      border: SurfaceColors.lightBorder,
      borderVariant: AppColors.lightGroupedSeparator,
      divider: SurfaceColors.lightDivider,
      success: StatusColors.success,
      successContainer: StatusColors.successContainerLight,
      warning: StatusColors.warning,
      warningContainer: StatusColors.warningContainerLight,
      danger: StatusColors.danger,
      dangerContainer: StatusColors.dangerContainerLight,
      info: StatusColors.info,
      infoContainer: StatusColors.infoContainerLight,
      interactiveHover: Color(0x0A000000),
      interactivePressed: Color(0x14000000),
      interactiveDisabled: Color(0xFFD1D1D6),
    );
  }
}
