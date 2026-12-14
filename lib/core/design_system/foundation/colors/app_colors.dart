import 'package:flutter/material.dart';

/// DormIn Dual-Theme Apple HIG Color System (Light & Pure OLED Dark).
/// Zero glassmorphism: crisp, solid, high-contrast surfaces with DormIn Rose brand accents.
abstract final class AppColors {
  // Brand — DormIn Crimson Rose (synced 1:1 with DormIn v2 Design System)
  static const Color brandRose = Color(0xFFE11D48);
  static const Color brandRoseGradientStart = Color(0xFFE11D48);
  static const Color brandRoseGradientEnd = Color(0xFFBE123C);
  static const Color brandRoseSoftLight = Color(0xFFFFF1F2);
  static const Color brandRoseSoftDark = Color(0x2EE11D48);

  static const LinearGradient brandRoseGradient = LinearGradient(
    colors: [brandRoseGradientStart, brandRoseGradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Light Mode Surfaces (Apple HIG Grouped Canvas + Editorial Slate Ink)
  static const Color lightBackground = Color(0xFFF2F2F7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSecondarySurface = Color(0xFFF8FAFC);
  static const Color lightGroupedSeparator = Color(0xFFE2E8F0);
  static const Color lightBorder = Color(0xFFCBD5E1);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);
  static const Color lightTextTertiary = Color(0xFF94A3B8);

  // Dark Mode Surfaces (Pure OLED Black)
  static const Color darkBackground = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF1C1C1E);
  static const Color darkElevatedSurface = Color(0xFF2C2C2E);
  static const Color darkTertiarySurface = Color(0xFF3A3A3C);
  static const Color darkSeparator = Color(0xFF38383A);
  static const Color darkBorder = Color(0xFF3A3A3C);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFAEAEB2);
  static const Color darkTextTertiary = Color(0xFF8E8E93);

  // Apple HIG Semantic Accents
  static const Color appleGreen = Color(0xFF34C759);
  static const Color appleGreenDark = Color(0xFF30D158);
  static const Color appleOrange = Color(0xFFFF9500);
  static const Color appleOrangeDark = Color(0xFFFF9F0A);
  static const Color appleRed = Color(0xFFFF3B30);
  static const Color appleRedDark = Color(0xFFFF453A);
  static const Color appleBlue = Color(0xFF007AFF);
  static const Color appleBlueDark = Color(0xFF0A84FF);
  static const Color appleIndigo = Color(0xFF5856D6);
  static const Color applePurple = Color(0xFFAF52DE);
}
