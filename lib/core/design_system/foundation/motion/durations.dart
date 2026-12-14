/// Motion Duration Tokens.
abstract class AppDurations {
  static const Duration instant = Duration.zero;
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
  static const Duration modal = Duration(milliseconds: 300);
  static const Duration pageTransition = Duration(milliseconds: 350);
}
