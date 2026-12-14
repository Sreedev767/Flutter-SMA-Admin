import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Surface & Container Tokens for Light (#F2F2F7 / #FFFFFF) and OLED Dark (#000000 / #1C1C1E / #2C2C2E).
abstract class SurfaceColors {
  // OLED Dark Surfaces
  static const Color darkBackground = AppColors.darkBackground; // #000000
  static const Color darkCard = AppColors.darkSurface; // #1C1C1E
  static const Color darkElevated = AppColors.darkElevatedSurface; // #2C2C2E
  static const Color darkSecondary = AppColors.darkTertiarySurface; // #3A3A3C
  static const Color darkBorder = AppColors.darkBorder; // #3A3A3C
  static const Color darkDivider = AppColors.darkSeparator; // #38383A

  // Apple HIG Light Surfaces
  static const Color lightBackground = AppColors.lightBackground; // #F2F2F7
  static const Color lightCard = AppColors.lightSurface; // #FFFFFF
  static const Color lightElevated = AppColors.lightSurface; // #FFFFFF
  static const Color lightInputFill = AppColors.lightSurface; // #FFFFFF
  static const Color lightBorder = AppColors.lightBorder; // #D1D1D6
  static const Color lightDivider = AppColors.lightGroupedSeparator; // #E5E5EA
}
