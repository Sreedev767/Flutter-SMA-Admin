import 'package:flutter/material.dart';

/// 8-Point Spatial Grid Tokens.
abstract class AppSpacing {
  static const double xxxs = 2.0;
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  static const double xxxl = 64.0;

  // EdgeInsets Helpers
  static const EdgeInsets insetAllXxs = EdgeInsets.all(xxs);
  static const EdgeInsets insetAllXs = EdgeInsets.all(xs);
  static const EdgeInsets insetAllSm = EdgeInsets.all(sm);
  static const EdgeInsets insetAllMd = EdgeInsets.all(md);
  static const EdgeInsets insetAllLg = EdgeInsets.all(lg);
  static const EdgeInsets insetAllXl = EdgeInsets.all(xl);

  static const EdgeInsets insetHorizMd = EdgeInsets.symmetric(horizontal: md);
  static const EdgeInsets insetHorizLg = EdgeInsets.symmetric(horizontal: lg);
  static const EdgeInsets insetVertSm = EdgeInsets.symmetric(vertical: sm);
  static const EdgeInsets insetVertMd = EdgeInsets.symmetric(vertical: md);
}
