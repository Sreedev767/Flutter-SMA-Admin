import 'package:flutter/material.dart';
import '../foundation/colors/app_colors.dart';
import '../foundation/colors/brand_colors.dart';
import '../foundation/colors/semantic_colors.dart';

/// Centralized Enterprise Design System Theme Extension.
/// Enforces solid Apple HIG surfaces (zero frosted glass blur) and DormIn Rose tonal accents.
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  final SemanticColors colors;
  final List<Color> heroGradient;
  final Color glassFill;
  final Color glassBorder;
  final Color primaryGlow;

  const AppThemeExtension({
    required this.colors,
    required this.heroGradient,
    required this.glassFill,
    required this.glassBorder,
    required this.primaryGlow,
  });

  factory AppThemeExtension.dark() {
    return AppThemeExtension(
      colors: SemanticColors.dark(),
      heroGradient: BrandColors.heroGradientDark,
      glassFill: AppColors.darkElevatedSurface,
      glassBorder: AppColors.darkBorder,
      primaryGlow: AppColors.brandRoseSoftDark,
    );
  }

  factory AppThemeExtension.light() {
    return AppThemeExtension(
      colors: SemanticColors.light(),
      heroGradient: BrandColors.heroGradientLight,
      glassFill: AppColors.lightSurface,
      glassBorder: AppColors.lightGroupedSeparator,
      primaryGlow: AppColors.brandRoseSoftLight,
    );
  }

  @override
  ThemeExtension<AppThemeExtension> copyWith({
    SemanticColors? colors,
    List<Color>? heroGradient,
    Color? glassFill,
    Color? glassBorder,
    Color? primaryGlow,
  }) {
    return AppThemeExtension(
      colors: colors ?? this.colors,
      heroGradient: heroGradient ?? this.heroGradient,
      glassFill: glassFill ?? this.glassFill,
      glassBorder: glassBorder ?? this.glassBorder,
      primaryGlow: primaryGlow ?? this.primaryGlow,
    );
  }

  @override
  ThemeExtension<AppThemeExtension> lerp(
    covariant ThemeExtension<AppThemeExtension>? other,
    double t,
  ) {
    if (other is! AppThemeExtension) return this;
    return AppThemeExtension(
      colors: colors,
      heroGradient: heroGradient,
      glassFill: Color.lerp(glassFill, other.glassFill, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      primaryGlow: Color.lerp(primaryGlow, other.primaryGlow, t)!,
    );
  }
}

/// Extension on BuildContext for quick type-safe token access.
extension AppThemeX on BuildContext {
  AppThemeExtension get appTheme =>
      Theme.of(this).extension<AppThemeExtension>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppThemeExtension.dark()
          : AppThemeExtension.light());

  SemanticColors get semanticColors => appTheme.colors;
}
