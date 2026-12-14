import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'primitive_colors.dart';

/// Primary Brand Identity Tokens (DormIn Rose Apple HIG System).
abstract class BrandColors {
  static const Color primary = AppColors.brandRose;
  static const Color primaryLight = AppColors.brandRoseGradientStart;
  static const Color primaryDark = AppColors.brandRoseGradientEnd;
  static const Color primaryContainer = AppColors.brandRoseSoftLight;
  static const Color secondary = AppColors.lightTextPrimary;
  static const Color accent = AppColors.brandRoseGradientEnd;

  // Primary CTA Gradient
  static const List<Color> primaryCtaGradient = [
    AppColors.brandRoseGradientStart,
    AppColors.brandRoseGradientEnd,
  ];

  // Hero Gradients (Refined subtle tonal gradients — zero glass blur)
  static const List<Color> heroGradientDark = [
    AppColors.darkBackground,
    Color(0xFF2B0B14),
    AppColors.brandRoseGradientEnd,
  ];

  static const List<Color> heroGradientLight = [
    AppColors.brandRoseGradientStart,
    AppColors.brandRose,
    AppColors.brandRoseGradientEnd,
  ];

  static const Color mutedInk = PrimitiveColors.airbnbSecondary;
}
