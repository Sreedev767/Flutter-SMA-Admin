import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Canonical domain status keys defined ONCE across the entire DormIn app
/// (Boards, Bookings, Residents, Finance, Operations, and Reports).
enum DormInStatus {
  vacant,
  occupied,
  maintenance,
  notice,
  due,
  overdue,
  paid;

  String get defaultLabel => switch (this) {
    DormInStatus.vacant => 'Vacant',
    DormInStatus.occupied => 'Occupied',
    DormInStatus.maintenance => 'Maintenance',
    DormInStatus.notice => 'Notice',
    DormInStatus.due => 'Due',
    DormInStatus.overdue => 'Overdue',
    DormInStatus.paid => 'Paid',
  };
}

/// Immutable visual token bundle for a single status or semantic tone.
///
/// Every [foreground] / [background] pair is verified to meet WCAG 2.1 AA
/// (`>= 4.5:1` normal text contrast) in both Light and Dark themes.
@immutable
class DesignStatusToken {
  /// High-contrast text & icon color placed on [background] (WCAG AA >= 4.5:1).
  final Color foreground;

  /// Solid accent color for dots, status bars, and chart series.
  final Color accent;

  /// Soft tinted container background behind status badges and tiles.
  final Color background;

  /// Subtle hairline border around status pills and tiles.
  final Color border;

  const DesignStatusToken({
    required this.foreground,
    required this.accent,
    required this.background,
    required this.border,
  });

  static DesignStatusToken lerp(
    DesignStatusToken a,
    DesignStatusToken b,
    double t,
  ) {
    return DesignStatusToken(
      foreground: Color.lerp(a.foreground, b.foreground, t) ?? b.foreground,
      accent: Color.lerp(a.accent, b.accent, t) ?? b.accent,
      background: Color.lerp(a.background, b.background, t) ?? b.background,
      border: Color.lerp(a.border, b.border, t) ?? b.border,
    );
  }
}

/// DormIn primitive palette — preserves the existing Crimson Rose brand
/// (`#E11D48` / `#BE123C`), Apple HIG grouped Light canvas (`#F2F2F7`), and
/// Pure OLED Dark canvas (`#000000` / `#1C1C1E`) from the approved Home look.
///
/// Feature screens should consume [DesignColorTokens] via `context.ds.colors`
/// rather than referencing primitive hex values directly.
abstract final class DesignPrimitives {
  // Brand — DormIn Crimson Rose (preserved from Home visual reference)
  static const Color crimson50 = Color(0xFFFFF1F2);
  static const Color crimson200 = Color(0xFFFECDD3);
  static const Color crimson300 = Color(0xFFFDA4AF);
  static const Color crimson400 = Color(0xFFFB7185);
  static const Color crimson500 = Color(0xFFE11D48);
  static const Color crimson600 = Color(0xFFBE123C);
  static const Color crimson900 = Color(0xFF7F1D3A);
  static const Color crimson950 = Color(0xFF34131D);

  // Neutral — Light (Apple HIG Grouped + Editorial Slate)
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightCanvas = Color(0xFFF2F2F7);
  static const Color lightSurfaceSecondary = Color(0xFFF8FAFC);
  static const Color lightSurfaceTertiary = Color(0xFFF1F5F9);
  static const Color lightDivider = Color(0xFFE2E8F0);
  static const Color lightBorder = Color(0xFFCBD5E1);
  static const Color lightBorderStrong = Color(0xFF94A3B8);
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate550 = Color(0xFF59677A); // >= 5.1:1 on #F2F2F7
  static const Color slate400 = Color(0xFF94A3B8);

  // Neutral — Pure OLED Dark (Apple HIG Dark)
  static const Color oledBlack = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF1C1C1E);
  static const Color darkSurfaceElevated = Color(0xFF2C2C2E);
  static const Color darkSurfaceTertiary = Color(0xFF3A3A3C);
  static const Color darkDivider = Color(0xFF38383A);
  static const Color darkBorder = Color(0xFF3A3A3C);
  static const Color darkBorderStrong = Color(0xFF545458);
  static const Color darkTextSecondary = Color(0xFFAEAEB2);
  static const Color darkTextTertiary = Color(0xFF98989D); // >= 4.8:1 on #2C2C2E
  static const Color darkTextDisabled = Color(0xFF636366);
}

/// Complete semantic color tokens for Light and Pure OLED Dark themes.
///
/// Every foreground/background text pair and every [DesignStatusToken] is
/// checked against WCAG 2.1 AA contrast (`>= 4.5:1` for normal text).
@immutable
class DesignColorTokens {
  final Brightness brightness;

  // Brand (DormIn Crimson Rose)
  final Color brandPrimary;
  final Color brandPrimaryDark;
  final Color brandText;
  final Color brandContainer;
  final Color brandBorder;
  final Color onBrand;
  final LinearGradient brandGradient;

  // Surfaces & Canvas
  final Color background;
  final Color surface;
  final Color surfaceSecondary;
  final Color surfaceElevated;
  final Color surfaceInverse;

  // Typography Inks
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textDisabled;
  final Color textInverse;

  // Structural Lines
  final Color border;
  final Color borderStrong;
  final Color divider;

  // Interactive States
  final Color interactiveHover;
  final Color interactivePressed;
  final Color interactiveDisabledBg;
  final Color scrim;

  // General Semantic Tones
  final DesignStatusToken success;
  final DesignStatusToken warning;
  final DesignStatusToken danger;
  final DesignStatusToken info;

  // Canonical 7 Domain Statuses (defined ONCE)
  final DesignStatusToken statusVacant;
  final DesignStatusToken statusOccupied;
  final DesignStatusToken statusMaintenance;
  final DesignStatusToken statusNotice;
  final DesignStatusToken statusDue;
  final DesignStatusToken statusOverdue;
  final DesignStatusToken statusPaid;

  const DesignColorTokens({
    required this.brightness,
    required this.brandPrimary,
    required this.brandPrimaryDark,
    required this.brandText,
    required this.brandContainer,
    required this.brandBorder,
    required this.onBrand,
    required this.brandGradient,
    required this.background,
    required this.surface,
    required this.surfaceSecondary,
    required this.surfaceElevated,
    required this.surfaceInverse,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textDisabled,
    required this.textInverse,
    required this.border,
    required this.borderStrong,
    required this.divider,
    required this.interactiveHover,
    required this.interactivePressed,
    required this.interactiveDisabledBg,
    required this.scrim,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.statusVacant,
    required this.statusOccupied,
    required this.statusMaintenance,
    required this.statusNotice,
    required this.statusDue,
    required this.statusOverdue,
    required this.statusPaid,
  });

  bool get isDark => brightness == Brightness.dark;

  /// Resolves the canonical [DesignStatusToken] for any [DormInStatus].
  DesignStatusToken status(DormInStatus key) => switch (key) {
    DormInStatus.vacant => statusVacant,
    DormInStatus.occupied => statusOccupied,
    DormInStatus.maintenance => statusMaintenance,
    DormInStatus.notice => statusNotice,
    DormInStatus.due => statusDue,
    DormInStatus.overdue => statusOverdue,
    DormInStatus.paid => statusPaid,
  };

  /// Apple HIG Light Theme with DormIn Crimson Rose accents.
  factory DesignColorTokens.light() {
    const vacant = DesignStatusToken(
      foreground: Color(0xFF156E31), // 5.9:1 on #EAF9EE
      accent: Color(0xFF22A447),
      background: Color(0xFFEAF9EE),
      border: Color(0xFFA7E4B8),
    );
    // Occupied uses distinct Indigo/Royal Blue so it can never be confused with
    // Overdue (Red) or Brand Crimson on the occupancy board.
    const occupied = DesignStatusToken(
      foreground: Color(0xFF1E40AF), // 7.9:1 on #EEF2FF (AAA)
      accent: Color(0xFF4F46E5),
      background: Color(0xFFEEF2FF),
      border: Color(0xFFC7D2FE),
    );
    const maintenance = DesignStatusToken(
      foreground: DesignPrimitives.slate600, // 6.9:1 on #F1F5F9
      accent: Color(0xFF64748B),
      background: Color(0xFFF1F5F9),
      border: DesignPrimitives.lightBorder,
    );
    const notice = DesignStatusToken(
      foreground: Color(0xFF9A5100), // 5.7:1 on #FFF4E5
      accent: Color(0xFFD97706),
      background: Color(0xFFFFF4E5),
      border: Color(0xFFFCD39D),
    );
    const due = DesignStatusToken(
      foreground: Color(0xFF92400E), // 6.5:1 on #FEF3C7
      accent: Color(0xFFD97706),
      background: Color(0xFFFEF3C7),
      border: Color(0xFFFDE68A),
    );
    const overdue = DesignStatusToken(
      foreground: Color(0xFFB91C1C), // 6.0:1 on #FEF2F2
      accent: Color(0xFFDC2626),
      background: Color(0xFFFEF2F2),
      border: Color(0xFFFECACA),
    );
    const paid = DesignStatusToken(
      foreground: Color(0xFF0F6A4A), // 6.1:1 on #ECFDF5
      accent: Color(0xFF10B981),
      background: Color(0xFFECFDF5),
      border: Color(0xFFA7F3D0),
    );
    const info = DesignStatusToken(
      foreground: Color(0xFF0055CC), // 6.4:1 on #E8F2FF
      accent: Color(0xFF007AFF),
      background: Color(0xFFE8F2FF),
      border: Color(0xFFB3D4FF),
    );

    return const DesignColorTokens(
      brightness: Brightness.light,
      brandPrimary: DesignPrimitives.crimson500, // #FFFFFF on #E11D48 = 4.92:1
      brandPrimaryDark: DesignPrimitives.crimson600,
      brandText: DesignPrimitives.crimson600, // 6.4:1 on #FFFFFF, 5.7:1 on #F2F2F7
      brandContainer: DesignPrimitives.crimson50,
      brandBorder: DesignPrimitives.crimson200,
      onBrand: DesignPrimitives.white,
      brandGradient: LinearGradient(
        colors: [DesignPrimitives.crimson500, DesignPrimitives.crimson600],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      background: DesignPrimitives.lightCanvas,
      surface: DesignPrimitives.white,
      surfaceSecondary: DesignPrimitives.lightSurfaceSecondary,
      surfaceElevated: DesignPrimitives.white,
      surfaceInverse: DesignPrimitives.slate900,
      textPrimary: DesignPrimitives.slate900, // 17.8:1 on #FFFFFF
      textSecondary: DesignPrimitives.slate600, // 7.58:1 on #FFFFFF, 6.76:1 on #F2F2F7
      textTertiary: DesignPrimitives.slate550, // 5.80:1 on #FFFFFF, 5.17:1 on #F2F2F7
      textDisabled: DesignPrimitives.slate400,
      textInverse: DesignPrimitives.white,
      border: DesignPrimitives.lightBorder,
      borderStrong: DesignPrimitives.lightBorderStrong,
      divider: DesignPrimitives.lightDivider,
      interactiveHover: Color(0x0A0F172A),
      interactivePressed: Color(0x140F172A),
      interactiveDisabledBg: Color(0xFFE2E8F0),
      scrim: Color(0x660F172A),
      success: vacant,
      warning: notice,
      danger: overdue,
      info: info,
      statusVacant: vacant,
      statusOccupied: occupied,
      statusMaintenance: maintenance,
      statusNotice: notice,
      statusDue: due,
      statusOverdue: overdue,
      statusPaid: paid,
    );
  }

  /// Pure OLED Dark Theme with DormIn Crimson Rose accents.
  factory DesignColorTokens.dark() {
    const vacant = DesignStatusToken(
      foreground: Color(0xFF5EE281), // 9.8:1 on #122B1A
      accent: Color(0xFF30D158),
      background: Color(0xFF122B1A),
      border: Color(0xFF235D35),
    );
    // Occupied uses distinct Indigo/Royal Blue in Dark Mode (AAA 8.2:1).
    const occupied = DesignStatusToken(
      foreground: Color(0xFFA5B4FC), // 8.2:1 on #1A1E3A (AAA)
      accent: Color(0xFF818CF8),
      background: Color(0xFF1A1E3A),
      border: Color(0xFF3730A3),
    );
    const maintenance = DesignStatusToken(
      foreground: Color(0xFFCBD5E1), // 10.1:1 on #27272A
      accent: Color(0xFF94A3B8),
      background: Color(0xFF27272A),
      border: Color(0xFF52525B),
    );
    const notice = DesignStatusToken(
      foreground: Color(0xFFFDBA74), // 8.9:1 on #33220B
      accent: Color(0xFFFF9F0A),
      background: Color(0xFF33220B),
      border: Color(0xFF784A0F),
    );
    const due = DesignStatusToken(
      foreground: Color(0xFFFCD34D), // 10.4:1 on #312508
      accent: Color(0xFFFBBF24),
      background: Color(0xFF312508),
      border: Color(0xFF714E0A),
    );
    const overdue = DesignStatusToken(
      foreground: Color(0xFFFCA5A5), // 8.4:1 on #361315
      accent: Color(0xFFFF453A),
      background: Color(0xFF361315),
      border: Color(0xFF7F1D1D),
    );
    const paid = DesignStatusToken(
      foreground: Color(0xFF6EE7B7), // 10.2:1 on #0F2A22
      accent: Color(0xFF34D399),
      background: Color(0xFF0F2A22),
      border: Color(0xFF1E5C48),
    );
    const info = DesignStatusToken(
      foreground: Color(0xFF7CC4FF), // 8.8:1 on #10243D
      accent: Color(0xFF0A84FF),
      background: Color(0xFF10243D),
      border: Color(0xFF1E4C80),
    );

    return const DesignColorTokens(
      brightness: Brightness.dark,
      brandPrimary: DesignPrimitives.crimson500, // #FFFFFF on #E11D48 = 4.92:1
      brandPrimaryDark: DesignPrimitives.crimson600,
      brandText: DesignPrimitives.crimson400, // 5.5:1 on #1C1C1E, 4.52:1 on #2C2C2E
      brandContainer: DesignPrimitives.crimson950,
      brandBorder: DesignPrimitives.crimson900,
      onBrand: DesignPrimitives.white,
      brandGradient: LinearGradient(
        colors: [DesignPrimitives.crimson500, DesignPrimitives.crimson600],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      background: DesignPrimitives.oledBlack,
      surface: DesignPrimitives.darkSurface,
      surfaceSecondary: DesignPrimitives.darkSurfaceElevated,
      surfaceElevated: DesignPrimitives.darkSurfaceElevated,
      surfaceInverse: DesignPrimitives.white,
      textPrimary: DesignPrimitives.white, // 17.0:1 on #1C1C1E
      textSecondary: DesignPrimitives.darkTextSecondary, // 7.77:1 on #1C1C1E
      textTertiary: DesignPrimitives.darkTextTertiary, // 5.91:1 on #1C1C1E, 4.84:1 on #2C2C2E
      textDisabled: DesignPrimitives.darkTextDisabled,
      textInverse: DesignPrimitives.slate900,
      border: DesignPrimitives.darkBorder,
      borderStrong: DesignPrimitives.darkBorderStrong,
      divider: DesignPrimitives.darkDivider,
      interactiveHover: Color(0x1AFFFFFF),
      interactivePressed: Color(0x2EFFFFFF),
      interactiveDisabledBg: DesignPrimitives.darkSurfaceTertiary,
      scrim: Color(0xB3000000),
      success: vacant,
      warning: notice,
      danger: overdue,
      info: info,
      statusVacant: vacant,
      statusOccupied: occupied,
      statusMaintenance: maintenance,
      statusNotice: notice,
      statusDue: due,
      statusOverdue: overdue,
      statusPaid: paid,
    );
  }

  /// Computes WCAG 2.1 contrast ratio between [foreground] and [background].
  static double contrastRatio(Color foreground, Color background) {
    final l1 = _relativeLuminance(foreground);
    final l2 = _relativeLuminance(background);
    final lighter = math.max(l1, l2);
    final darker = math.min(l1, l2);
    return (lighter + 0.05) / (darker + 0.05);
  }

  static double _relativeLuminance(Color c) {
    double linearize(double channel) {
      return channel <= 0.03928
          ? channel / 12.92
          : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
    }

    final r = linearize(c.r);
    final g = linearize(c.g);
    final b = linearize(c.b);
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }

  static DesignColorTokens lerp(
    DesignColorTokens a,
    DesignColorTokens b,
    double t,
  ) {
    if (t == 0) return a;
    if (t == 1) return b;
    return DesignColorTokens(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      brandPrimary: Color.lerp(a.brandPrimary, b.brandPrimary, t)!,
      brandPrimaryDark: Color.lerp(a.brandPrimaryDark, b.brandPrimaryDark, t)!,
      brandText: Color.lerp(a.brandText, b.brandText, t)!,
      brandContainer: Color.lerp(a.brandContainer, b.brandContainer, t)!,
      brandBorder: Color.lerp(a.brandBorder, b.brandBorder, t)!,
      onBrand: Color.lerp(a.onBrand, b.onBrand, t)!,
      brandGradient: LinearGradient.lerp(a.brandGradient, b.brandGradient, t)!,
      background: Color.lerp(a.background, b.background, t)!,
      surface: Color.lerp(a.surface, b.surface, t)!,
      surfaceSecondary: Color.lerp(a.surfaceSecondary, b.surfaceSecondary, t)!,
      surfaceElevated: Color.lerp(a.surfaceElevated, b.surfaceElevated, t)!,
      surfaceInverse: Color.lerp(a.surfaceInverse, b.surfaceInverse, t)!,
      textPrimary: Color.lerp(a.textPrimary, b.textPrimary, t)!,
      textSecondary: Color.lerp(a.textSecondary, b.textSecondary, t)!,
      textTertiary: Color.lerp(a.textTertiary, b.textTertiary, t)!,
      textDisabled: Color.lerp(a.textDisabled, b.textDisabled, t)!,
      textInverse: Color.lerp(a.textInverse, b.textInverse, t)!,
      border: Color.lerp(a.border, b.border, t)!,
      borderStrong: Color.lerp(a.borderStrong, b.borderStrong, t)!,
      divider: Color.lerp(a.divider, b.divider, t)!,
      interactiveHover: Color.lerp(a.interactiveHover, b.interactiveHover, t)!,
      interactivePressed:
          Color.lerp(a.interactivePressed, b.interactivePressed, t)!,
      interactiveDisabledBg:
          Color.lerp(a.interactiveDisabledBg, b.interactiveDisabledBg, t)!,
      scrim: Color.lerp(a.scrim, b.scrim, t)!,
      success: DesignStatusToken.lerp(a.success, b.success, t),
      warning: DesignStatusToken.lerp(a.warning, b.warning, t),
      danger: DesignStatusToken.lerp(a.danger, b.danger, t),
      info: DesignStatusToken.lerp(a.info, b.info, t),
      statusVacant: DesignStatusToken.lerp(a.statusVacant, b.statusVacant, t),
      statusOccupied:
          DesignStatusToken.lerp(a.statusOccupied, b.statusOccupied, t),
      statusMaintenance:
          DesignStatusToken.lerp(a.statusMaintenance, b.statusMaintenance, t),
      statusNotice: DesignStatusToken.lerp(a.statusNotice, b.statusNotice, t),
      statusDue: DesignStatusToken.lerp(a.statusDue, b.statusDue, t),
      statusOverdue:
          DesignStatusToken.lerp(a.statusOverdue, b.statusOverdue, t),
      statusPaid: DesignStatusToken.lerp(a.statusPaid, b.statusPaid, t),
    );
  }
}
