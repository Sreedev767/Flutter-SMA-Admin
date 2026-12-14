import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../tokens/design_colors.dart';
import '../tokens/design_typography.dart';

/// Canonical DormIn Phase 3 Design Tokens ThemeExtension.
///
/// Access anywhere inside a widget tree via `context.ds`, `context.designColors`,
/// or `context.designText`.
@immutable
class DesignTokensExtension extends ThemeExtension<DesignTokensExtension> {
  final DesignColorTokens colors;
  final DesignTypography typography;

  const DesignTokensExtension({
    required this.colors,
    required this.typography,
  });

  factory DesignTokensExtension.light() => DesignTokensExtension(
    colors: DesignColorTokens.light(),
    typography: DesignTypography.standard(),
  );

  factory DesignTokensExtension.dark() => DesignTokensExtension(
    colors: DesignColorTokens.dark(),
    typography: DesignTypography.standard(),
  );

  /// Builds a brightness-synchronized [CupertinoThemeData] so Cupertino
  /// widgets (`CupertinoTextField`, `CupertinoSlidingSegmentedControl`,
  /// `CupertinoAlertDialog`, date pickers) never render white-on-white in
  /// in-app Dark Mode (`DS-01`).
  CupertinoThemeData toCupertinoTheme() {
    return CupertinoThemeData(
      brightness: colors.brightness,
      primaryColor: colors.brandPrimary,
      primaryContrastingColor: colors.onBrand,
      scaffoldBackgroundColor: colors.background,
      barBackgroundColor: colors.surface,
      applyThemeToAll: true,
      textTheme: CupertinoTextThemeData(
        primaryColor: colors.brandPrimary,
        textStyle: typography.bodyLarge.copyWith(color: colors.textPrimary),
        actionTextStyle: typography.label.copyWith(color: colors.brandText),
        navTitleTextStyle: typography.title.copyWith(color: colors.textPrimary),
        navLargeTitleTextStyle: typography.display.copyWith(
          color: colors.textPrimary,
        ),
        pickerTextStyle: typography.bodyLarge.copyWith(
          color: colors.textPrimary,
        ),
        dateTimePickerTextStyle: typography.bodyLarge.copyWith(
          color: colors.textPrimary,
        ),
        tabLabelTextStyle: typography.caption.copyWith(
          color: colors.textSecondary,
        ),
      ),
    );
  }

  @override
  DesignTokensExtension copyWith({
    DesignColorTokens? colors,
    DesignTypography? typography,
  }) {
    return DesignTokensExtension(
      colors: colors ?? this.colors,
      typography: typography ?? this.typography,
    );
  }

  @override
  DesignTokensExtension lerp(
    covariant ThemeExtension<DesignTokensExtension>? other,
    double t,
  ) {
    if (other is! DesignTokensExtension) return this;
    return DesignTokensExtension(
      colors: DesignColorTokens.lerp(colors, other.colors, t),
      typography: t < 0.5 ? typography : other.typography,
    );
  }
}

/// Concise BuildContext accessors for the canonical `/core/design` tokens.
extension DormInDesignContextX on BuildContext {
  DesignTokensExtension get ds {
    final theme = Theme.of(this);
    return theme.extension<DesignTokensExtension>() ??
        (theme.brightness == Brightness.dark
            ? DesignTokensExtension.dark()
            : DesignTokensExtension.light());
  }

  DesignColorTokens get designColors => ds.colors;
  DesignTypography get designText => ds.typography;
}
