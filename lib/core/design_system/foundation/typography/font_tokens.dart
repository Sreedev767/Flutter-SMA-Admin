import 'package:flutter/material.dart';

import '../../../design/tokens/design_typography.dart';

/// Legacy typography entry point bridged to local bundled `Plus Jakarta Sans` +
/// `Noto Sans Malayalam` fallback (`DesignTypography`). Zero runtime font
/// fetching (`google_fonts` removed).
abstract class FontTokens {
  static const String primaryFontFamily = DesignTypography.primaryFamily;

  static TextTheme createTextTheme(TextTheme baseTheme) {
    final typo = DesignTypography.standard();
    return baseTheme.copyWith(
      displayLarge: typo.display.copyWith(fontSize: 32),
      displayMedium: typo.display,
      displaySmall: typo.titleLarge,
      headlineLarge: typo.titleLarge,
      headlineMedium: typo.title,
      headlineSmall: typo.titleSmall,
      titleLarge: typo.title,
      titleMedium: typo.titleSmall,
      titleSmall: typo.bodyStrong,
      bodyLarge: typo.bodyLarge,
      bodyMedium: typo.body,
      bodySmall: typo.caption,
      labelLarge: typo.label,
      labelMedium: typo.labelCompact,
      labelSmall: typo.caption.copyWith(fontWeight: FontWeight.w600),
    );
  }
}
