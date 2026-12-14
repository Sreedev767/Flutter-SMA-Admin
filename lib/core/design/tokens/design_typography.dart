import 'package:flutter/material.dart';

/// DormIn Single-Family Typography System (`Plus Jakarta Sans`) bundled as
/// local font assets with bundled `Noto Sans Malayalam` fallback — zero
/// runtime font fetching (`google_fonts` removed), >= 14sp body floor, and
/// tabular figures for all currency / ledger numbers.
@immutable
class DesignTypography {
  static const String primaryFamily = 'Plus Jakarta Sans';
  static const String malayalamFamily = 'Noto Sans Malayalam';

  /// Ordered fallback stack starting with locally bundled `Noto Sans Malayalam`
  /// so Malayalam ligatures and chillu characters render deterministically on
  /// Android, iOS, and Flutter Web without network access.
  static const List<String> malayalamSafeFallback = <String>[
    malayalamFamily,
    'Manjari',
    'Malayalam Sangam MN',
    'Nirmala UI',
    'Roboto',
    'sans-serif',
  ];

  static const List<FontFeature> tabularFeatures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  /// Minimum readable body text size across the app (`14sp`).
  static const double minBodyFontSize = 14.0;

  // Canonical 5-role scale (Display, Title, Body, Label, Caption)
  final TextStyle display;
  final TextStyle titleLarge;
  final TextStyle title;
  final TextStyle titleSmall;
  final TextStyle bodyLarge;
  final TextStyle body;
  final TextStyle bodyStrong;
  final TextStyle label;
  final TextStyle labelCompact;
  final TextStyle caption;

  // Tabular-figure currency styles
  final TextStyle moneyDisplay;
  final TextStyle moneyTitle;
  final TextStyle moneyBody;
  final TextStyle moneyCaption;

  const DesignTypography({
    required this.display,
    required this.titleLarge,
    required this.title,
    required this.titleSmall,
    required this.bodyLarge,
    required this.body,
    required this.bodyStrong,
    required this.label,
    required this.labelCompact,
    required this.caption,
    required this.moneyDisplay,
    required this.moneyTitle,
    required this.moneyBody,
    required this.moneyCaption,
  });

  static TextStyle _base({
    required double fontSize,
    required FontWeight fontWeight,
    required double height,
    double letterSpacing = 0.0,
    List<FontFeature>? fontFeatures,
  }) {
    return TextStyle(
      fontFamily: primaryFamily,
      fontFamilyFallback: malayalamSafeFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      fontFeatures: fontFeatures,
    );
  }

  /// Builds the canonical DormIn typography scale.
  ///
  /// `FontWeight.w800` is reserved exclusively for [display] and [moneyDisplay]
  /// (Home KPI numbers); [titleLarge] uses `FontWeight.w700`.
  factory DesignTypography.standard() {
    return DesignTypography(
      display: _base(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 1.18,
        letterSpacing: -0.6,
      ),
      titleLarge: _base(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.22,
        letterSpacing: -0.5,
      ),
      title: _base(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.28,
        letterSpacing: -0.3,
      ),
      titleSmall: _base(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.32,
        letterSpacing: -0.2,
      ),
      bodyLarge: _base(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.45,
        letterSpacing: -0.1,
      ),
      body: _base(
        fontSize: minBodyFontSize, // 14sp floor
        fontWeight: FontWeight.w400,
        height: 1.45,
      ),
      bodyStrong: _base(
        fontSize: minBodyFontSize, // 14sp floor
        fontWeight: FontWeight.w600,
        height: 1.42,
        letterSpacing: -0.1,
      ),
      label: _base(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.25,
        letterSpacing: -0.1,
      ),
      labelCompact: _base(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.24,
      ),
      caption: _base(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.35,
        letterSpacing: 0.1,
      ),
      moneyDisplay: _base(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 1.15,
        letterSpacing: -0.7,
        fontFeatures: tabularFeatures,
      ),
      moneyTitle: _base(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.4,
        fontFeatures: tabularFeatures,
      ),
      moneyBody: _base(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        height: 1.3,
        letterSpacing: -0.2,
        fontFeatures: tabularFeatures,
      ),
      moneyCaption: _base(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.25,
        fontFeatures: tabularFeatures,
      ),
    );
  }

  /// Generates a Material 3 [TextTheme] synchronized 1:1 with the canonical scale.
  TextTheme toMaterialTextTheme({
    required Color primaryColor,
    required Color secondaryColor,
  }) {
    return TextTheme(
      displayLarge: display.copyWith(fontSize: 32, color: primaryColor),
      displayMedium: display.copyWith(color: primaryColor),
      displaySmall: titleLarge.copyWith(color: primaryColor),
      headlineLarge: titleLarge.copyWith(color: primaryColor),
      headlineMedium: title.copyWith(color: primaryColor),
      headlineSmall: titleSmall.copyWith(color: primaryColor),
      titleLarge: title.copyWith(color: primaryColor),
      titleMedium: titleSmall.copyWith(color: primaryColor),
      titleSmall: bodyStrong.copyWith(color: primaryColor),
      bodyLarge: bodyLarge.copyWith(color: primaryColor),
      bodyMedium: body.copyWith(color: primaryColor),
      bodySmall: caption.copyWith(color: secondaryColor),
      labelLarge: label.copyWith(color: primaryColor),
      labelMedium: labelCompact.copyWith(color: secondaryColor),
      labelSmall: caption.copyWith(
        fontWeight: FontWeight.w600,
        color: secondaryColor,
      ),
    );
  }

  /// Formats an INR amount with Indian digit grouping (e.g. `₹1,24,500` or
  /// `-₹8,500.50`) so amounts align cleanly under [tabularFeatures].
  static String formatInr(double amount, {bool showDecimals = false}) {
    final isNegative = amount < 0;
    final absVal = amount.abs();
    final fixed = showDecimals
        ? absVal.toStringAsFixed(2)
        : absVal.round().toString();
    final parts = fixed.split('.');
    final intPart = parts[0];
    final decPart = parts.length > 1 ? '.${parts[1]}' : '';

    final String grouped;
    if (intPart.length <= 3) {
      grouped = intPart;
    } else {
      final lastThree = intPart.substring(intPart.length - 3);
      final leading = intPart.substring(0, intPart.length - 3);
      final buffer = StringBuffer();
      for (var i = 0; i < leading.length; i++) {
        final posFromRight = leading.length - i;
        buffer.write(leading[i]);
        if (posFromRight > 1 && posFromRight.isOdd) {
          buffer.write(',');
        }
      }
      grouped = '$buffer,$lastThree';
    }
    return '${isNegative ? '-' : ''}₹$grouped$decPart';
  }
}

extension DesignTextStyleX on TextStyle {
  /// Returns a copy with OpenType tabular figures enabled for numeric alignment.
  TextStyle get tabular => copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
    fontFamilyFallback: DesignTypography.malayalamSafeFallback,
  );
}
