import 'package:flutter/material.dart';
import 'dashboard_design_tokens.dart';

/// Centralized Design System ThemeExtension for Dashboard Theme Tokens.
/// Eliminates hardcoded colors across widgets and provides consistent iOS red-and-black branding.
class DashboardThemeExtension extends ThemeExtension<DashboardThemeExtension> {
  // Brand Colors
  final Color primaryRed;
  final Color darkRed;
  final Color accentRed;
  final Color heroGradientStart;
  final Color heroGradientMiddle;
  final Color heroGradientEnd;

  // Surface & Card Colors
  final Color darkBackground;
  final Color darkSurface;
  final Color cardBackground;
  final Color secondarySurface;
  final Color glassBorder;
  final Color glassFill;

  // KPI & Badge Colors
  final Color kpiCardBg;
  final Color kpiIconBg;
  final Color rupeeBadge;
  final Color greenBadge;
  final Color orangeBadge;

  // Status & Text Colors
  final Color badgeRed;
  final Color textPrimary;
  final Color textSecondary;
  final Color textSubtle;
  final Color textMuted;

  // Glow & Shadow Colors
  final Color redGlow;
  final Color shadowColor;

  const DashboardThemeExtension({
    required this.primaryRed,
    required this.darkRed,
    required this.accentRed,
    required this.heroGradientStart,
    required this.heroGradientMiddle,
    required this.heroGradientEnd,
    required this.darkBackground,
    required this.darkSurface,
    required this.cardBackground,
    required this.secondarySurface,
    required this.glassBorder,
    required this.glassFill,
    required this.kpiCardBg,
    required this.kpiIconBg,
    required this.rupeeBadge,
    required this.greenBadge,
    required this.orangeBadge,
    required this.badgeRed,
    required this.textPrimary,
    required this.textSecondary,
    required this.textSubtle,
    required this.textMuted,
    required this.redGlow,
    required this.shadowColor,
  });

  /// Default Dark Mode Tokens (Primary iOS Specs)
  factory DashboardThemeExtension.dark() {
    return const DashboardThemeExtension(
      primaryRed: DashboardColors.primaryAccent,
      darkRed: DashboardColors.heroGradientTop,
      accentRed: DashboardColors.accentRed,
      heroGradientStart: DashboardColors.heroGradientTop,
      heroGradientMiddle: DashboardColors.heroGradientMiddle,
      heroGradientEnd: DashboardColors.heroGradientBottom,
      darkBackground: DashboardColors.primaryBackground,
      darkSurface: DashboardColors.sheetBackground,
      cardBackground: DashboardColors.cardDark,
      secondarySurface: DashboardColors.secondarySurface,
      glassBorder: DashboardColors.glassBorder,
      glassFill: DashboardColors.glassFill,
      kpiCardBg: DashboardColors.kpiCardBg,
      kpiIconBg: DashboardColors.kpiIconBg,
      rupeeBadge: DashboardColors.rupeeBadge,
      greenBadge: DashboardColors.greenBadge,
      orangeBadge: DashboardColors.orangeBadge,
      badgeRed: DashboardColors.primaryAccent,
      textPrimary: DashboardColors.textPrimary,
      textSecondary: DashboardColors.textSecondary,
      textSubtle: DashboardColors.textSubtle,
      textMuted: DashboardColors.textMuted,
      redGlow: DashboardColors.redGlow,
      shadowColor: DashboardColors.shadowPrimary,
    );
  }

  /// Light Mode Tokens (DormIn v2 Pure White & Crimson)
  factory DashboardThemeExtension.light() {
    return const DashboardThemeExtension(
      primaryRed: Color(0xFFE11D48),
      darkRed: Color(0xFFBE123C),
      accentRed: Color(0xFFBE123C),
      heroGradientStart: Color(0xFFE11D48),
      heroGradientMiddle: Color(0xFFE11D48),
      heroGradientEnd: Color(0xFFBE123C),
      darkBackground: Color(0xFFF2F2F7),
      darkSurface: Color(0xFFFFFFFF),
      cardBackground: Color(0xFFFFFFFF),
      secondarySurface: Color(0xFFF8FAFC),
      glassBorder: Color(0xFFE2E8F0),
      glassFill: Color(0xFFF8FAFC),
      kpiCardBg: Color(0xFFFFFFFF),
      kpiIconBg: Color(0xFFF1F5F9),
      rupeeBadge: DashboardColors.rupeeBadge,
      greenBadge: DashboardColors.greenBadge,
      orangeBadge: DashboardColors.orangeBadge,
      badgeRed: Color(0xFFE11D48),
      textPrimary: Color(0xFF0F172A),
      textSecondary: Color(0xFF475569),
      textSubtle: Color(0xFF64748B),
      textMuted: Color(0xFF64748B),
      redGlow: Color(0x33E11D48),
      shadowColor: Color(0x14000000),
    );
  }

  @override
  ThemeExtension<DashboardThemeExtension> copyWith({
    Color? primaryRed,
    Color? darkRed,
    Color? accentRed,
    Color? heroGradientStart,
    Color? heroGradientMiddle,
    Color? heroGradientEnd,
    Color? darkBackground,
    Color? darkSurface,
    Color? cardBackground,
    Color? secondarySurface,
    Color? glassBorder,
    Color? glassFill,
    Color? kpiCardBg,
    Color? kpiIconBg,
    Color? rupeeBadge,
    Color? greenBadge,
    Color? orangeBadge,
    Color? badgeRed,
    Color? textPrimary,
    Color? textSecondary,
    Color? textSubtle,
    Color? textMuted,
    Color? redGlow,
    Color? shadowColor,
  }) {
    return DashboardThemeExtension(
      primaryRed: primaryRed ?? this.primaryRed,
      darkRed: darkRed ?? this.darkRed,
      accentRed: accentRed ?? this.accentRed,
      heroGradientStart: heroGradientStart ?? this.heroGradientStart,
      heroGradientMiddle: heroGradientMiddle ?? this.heroGradientMiddle,
      heroGradientEnd: heroGradientEnd ?? this.heroGradientEnd,
      darkBackground: darkBackground ?? this.darkBackground,
      darkSurface: darkSurface ?? this.darkSurface,
      cardBackground: cardBackground ?? this.cardBackground,
      secondarySurface: secondarySurface ?? this.secondarySurface,
      glassBorder: glassBorder ?? this.glassBorder,
      glassFill: glassFill ?? this.glassFill,
      kpiCardBg: kpiCardBg ?? this.kpiCardBg,
      kpiIconBg: kpiIconBg ?? this.kpiIconBg,
      rupeeBadge: rupeeBadge ?? this.rupeeBadge,
      greenBadge: greenBadge ?? this.greenBadge,
      orangeBadge: orangeBadge ?? this.orangeBadge,
      badgeRed: badgeRed ?? this.badgeRed,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textSubtle: textSubtle ?? this.textSubtle,
      textMuted: textMuted ?? this.textMuted,
      redGlow: redGlow ?? this.redGlow,
      shadowColor: shadowColor ?? this.shadowColor,
    );
  }

  @override
  ThemeExtension<DashboardThemeExtension> lerp(
    covariant ThemeExtension<DashboardThemeExtension>? other,
    double t,
  ) {
    if (other is! DashboardThemeExtension) return this;
    return DashboardThemeExtension(
      primaryRed: Color.lerp(primaryRed, other.primaryRed, t)!,
      darkRed: Color.lerp(darkRed, other.darkRed, t)!,
      accentRed: Color.lerp(accentRed, other.accentRed, t)!,
      heroGradientStart: Color.lerp(heroGradientStart, other.heroGradientStart, t)!,
      heroGradientMiddle: Color.lerp(heroGradientMiddle, other.heroGradientMiddle, t)!,
      heroGradientEnd: Color.lerp(heroGradientEnd, other.heroGradientEnd, t)!,
      darkBackground: Color.lerp(darkBackground, other.darkBackground, t)!,
      darkSurface: Color.lerp(darkSurface, other.darkSurface, t)!,
      cardBackground: Color.lerp(cardBackground, other.cardBackground, t)!,
      secondarySurface: Color.lerp(secondarySurface, other.secondarySurface, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      glassFill: Color.lerp(glassFill, other.glassFill, t)!,
      kpiCardBg: Color.lerp(kpiCardBg, other.kpiCardBg, t)!,
      kpiIconBg: Color.lerp(kpiIconBg, other.kpiIconBg, t)!,
      rupeeBadge: Color.lerp(rupeeBadge, other.rupeeBadge, t)!,
      greenBadge: Color.lerp(greenBadge, other.greenBadge, t)!,
      orangeBadge: Color.lerp(orangeBadge, other.orangeBadge, t)!,
      badgeRed: Color.lerp(badgeRed, other.badgeRed, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textSubtle: Color.lerp(textSubtle, other.textSubtle, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      redGlow: Color.lerp(redGlow, other.redGlow, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
    );
  }
}

/// Convenient BuildContext Extension for accessing DashboardThemeExtension tokens.
extension DashboardThemeX on BuildContext {
  DashboardThemeExtension get dashboardTheme =>
      Theme.of(this).extension<DashboardThemeExtension>() ??
      DashboardThemeExtension.dark();
}
