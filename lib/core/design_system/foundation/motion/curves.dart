import 'package:flutter/animation.dart';

/// Motion Curve Easing Tokens.
abstract class AppCurves {
  static const Curve standard = Curves.easeInOut;
  static const Curve emphasized = Curves.fastOutSlowIn;
  static const Curve decelerate = Curves.easeOutCubic;
  static const Curve accelerate = Curves.easeInCubic;
  static const Curve spring = Curves.elasticOut;
  static const Curve bounce = Curves.bounceOut;
}
