import 'package:flutter/material.dart';
import 'brand_config.dart';
import 'brand_registry.dart';

/// ThemeExtension allowing runtime brand switching and access via `context.brand`.
class BrandThemeExtension extends ThemeExtension<BrandThemeExtension> {
  final BrandConfig brandConfig;

  const BrandThemeExtension({
    required this.brandConfig,
  });

  factory BrandThemeExtension.defaultBrand() {
    return const BrandThemeExtension(brandConfig: BrandRegistry.dorminBrand);
  }

  @override
  ThemeExtension<BrandThemeExtension> copyWith({
    BrandConfig? brandConfig,
  }) {
    return BrandThemeExtension(
      brandConfig: brandConfig ?? this.brandConfig,
    );
  }

  @override
  ThemeExtension<BrandThemeExtension> lerp(
    covariant ThemeExtension<BrandThemeExtension>? other,
    double t,
  ) {
    if (other is! BrandThemeExtension) return this;
    return BrandThemeExtension(
      brandConfig: brandConfig,
    );
  }
}

extension BrandThemeX on BuildContext {
  BrandConfig get brand =>
      Theme.of(this).extension<BrandThemeExtension>()?.brandConfig ??
      BrandRegistry.dorminBrand;
}
