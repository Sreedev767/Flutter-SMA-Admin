import 'package:flutter/material.dart';

/// Immutable Raw Color Scale (Hex Values).
/// Foundation primitives must NOT be directly imported by feature code.
abstract class PrimitiveColors {
  // Slate Neutrals
  static const Color slate50 = Color(0xFFF8FAFC);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate950 = Color(0xFF020617);

  // Dark Surface Neutrals (True Black & Dark Charcoal Scale)
  static const Color black = Color(0xFF000000);
  static const Color char50 = Color(0xFF1C1C1E);
  static const Color char100 = Color(0xFF18181C);
  static const Color char200 = Color(0xFF141416);
  static const Color char300 = Color(0xFF1B1B1D);
  static const Color char400 = Color(0xFF1E1E24);
  static const Color char500 = Color(0xFF232325);
  static const Color char600 = Color(0xFF2A2A2C);
  static const Color char700 = Color(0xFF323234);

  // Pure White
  static const Color white = Color(0xFFFFFFFF);

  // Airbnb iOS Neutrals & Rausch Brand Scale
  static const Color airbnbInk = Color(0xFF222222);
  static const Color airbnbSecondary = Color(0xFF717171);
  static const Color airbnbBorder = Color(0xFFB0B0B0);
  static const Color airbnbDivider = Color(0xFFEBEBEB);
  static const Color airbnbDisabled = Color(0xFFDDDDDD);
  static const Color airbnbSurfaceSubtle = Color(0xFFF7F7F7);
  static const Color airbnbDarkBg = Color(0xFF121212);
  static const Color airbnbDarkSurface = Color(0xFF1E1E1E);
  static const Color airbnbDarkDivider = Color(0xFF2E2E2E);

  static const Color rausch500 = Color(0xFFE11D48); // DormIn Crimson Primary
  static const Color rausch600 = Color(0xFFE11D48); // Gradient Start
  static const Color rausch700 = Color(0xFFBE123C); // Gradient Mid
  static const Color rausch800 = Color(0xFF9F1239); // Gradient End
  static const Color rausch50 = Color(0xFFFFF1F2);

  // Royal Blue Scale (Primary Brand)
  static const Color blue50 = Color(0xFFEFF6FF);
  static const Color blue100 = Color(0xFFDBEAFE);
  static const Color blue200 = Color(0xFFBFDBFE);
  static const Color blue300 = Color(0xFF93C5FD);
  static const Color blue400 = Color(0xFF60A5FA);
  static const Color blue500 = Color(0xFF3B82F6);
  static const Color blue600 = Color(0xFF2563EB); // Royal Blue Primary
  static const Color blue700 = Color(0xFF1D4ED8);
  static const Color blue800 = Color(0xFF1E40AF);
  static const Color blue900 = Color(0xFF1E3A8A);

  // Emerald / Apple Green Scale
  static const Color green50 = Color(0xFFECFDF5);
  static const Color green100 = Color(0xFFD1FAE5);
  static const Color green500 = Color(0xFF10B981);
  static const Color green600 = Color(0xFF059669);
  static const Color appleGreen = Color(0xFF34C759);

  // Amber / Orange Scale
  static const Color amber50 = Color(0xFFFFFBEB);
  static const Color amber500 = Color(0xFFF59E0B);
  static const Color orange500 = Color(0xFFF97316);

  // Red / Rose Scale
  static const Color red50 = Color(0xFFFEF2F2);
  static const Color red500 = Color(0xFFEF4444);
  static const Color red600 = Color(0xFFDC2626);

  // Sky / Teal Scale
  static const Color sky500 = Color(0xFF0EA5E9);
  static const Color teal500 = Color(0xFF14B8A6);

  // Purple / Violet Scale
  static const Color purple500 = Color(0xFF6155F5);
}
