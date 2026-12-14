import 'package:flutter/material.dart';
import '../design_system/foundation/colors/app_colors.dart';

/// Solid High-Contrast Apple HIG Dashboard Tokens (Zero Glassmorphism).
class DashboardColors {
  // Primary Backgrounds (OLED Black / Elevated Dark)
  static const Color primaryBackground = AppColors.darkBackground;
  static const Color sheetBackground = AppColors.darkBackground;
  static const Color cardDark = AppColors.darkSurface;
  static const Color secondarySurface = AppColors.darkElevatedSurface;
  static const Color circleIconBg = AppColors.darkSurface;
  static const Color iconCircleBorder = AppColors.darkBorder;

  // Refined Tonal Gradient Colors
  static const Color heroGradientTop = AppColors.brandRoseGradientStart;
  static const Color heroGradientMiddle = AppColors.brandRose;
  static const Color heroGradientBottom = AppColors.brandRoseGradientEnd;
  static const Color cardGradientStart = AppColors.darkElevatedSurface;
  static const Color cardGradientEnd = AppColors.darkSurface;

  // Accent & Status Colors
  static const Color primaryAccent = AppColors.brandRose;
  static const Color accentRed = AppColors.brandRoseGradientEnd;
  static const Color rupeeBadge = AppColors.appleIndigo;
  static const Color greenBadge = AppColors.appleGreen;
  static const Color orangeBadge = AppColors.appleOrange;
  static const Color dividerColor = AppColors.darkSeparator;

  // Solid High-Contrast Card Surfaces (Zero translucent glass fills)
  static const Color glassFill = AppColors.darkElevatedSurface;
  static const Color glassBorder = AppColors.darkBorder;
  static const Color kpiCardBg = AppColors.darkSurface;
  static const Color kpiIconBg = AppColors.lightBackground;

  // Typography Text Colors
  static const Color textPrimary = AppColors.darkTextPrimary;
  static const Color textSecondary = AppColors.darkTextSecondary;
  static const Color textSubtle = AppColors.darkTextTertiary;
  static const Color textMuted = Color(0xFF8E8E93);
  static const Color textDarkMuted = Color(0xFF636366);

  // Subtle Elevation Shadows
  static const Color shadowPrimary = Color(0x40000000);
  static const Color redGlow = AppColors.brandRoseSoftDark;
}

class DashboardRadius {
  static const double sheetTop = 28.0;
  static const double heroBottomSheet = 28.0;
  static const double quickActionWidget = 16.0;
  static const double kpiCards = 20.0;
  static const double dashboardCards = 20.0;
  static const double actionPillCards = 14.0;
  static const double circularIcons = 20.0;
  static const double iconCircleInner = 100.0;
  static const double performancePill = 12.0;
  static const double buttons = 14.0;
  static const double bottomNav = 28.0;
  static const double badgePill = 12.0;
}

class DashboardSpacing {
  static const double space4 = 4.0;
  static const double space8 = 8.0;
  static const double space12 = 12.0;
  static const double space16 = 16.0;
  static const double space20 = 20.0;
  static const double space24 = 24.0;
  static const double space28 = 28.0;
  static const double space32 = 32.0;
  static const double space40 = 40.0;
  static const double space48 = 48.0;
}

class DashboardShadows {
  static const BoxShadow appleLayer1 = BoxShadow(
    color: Color(0x1F000000),
    blurRadius: 24,
    offset: Offset(0, 10),
  );

  static const BoxShadow appleLayer2 = BoxShadow(
    color: Color(0x0A000000),
    blurRadius: 4,
    offset: Offset(0, 1),
  );

  static const List<BoxShadow> containerShadows = [
    appleLayer1,
    appleLayer2,
  ];

  static const List<BoxShadow> cardShadows = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> floatingNavShadows = [
    BoxShadow(
      color: Color(0x33000000),
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
  ];
}
