import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Semantic Status Tokens (Apple HIG Success, Warning, Danger, Info).
abstract class StatusColors {
  // Success (#34C759)
  static const Color success = AppColors.appleGreen;
  static const Color successContainerDark = Color(0x2630D158);
  static const Color successContainerLight = Color(0xFFEAF9EE);
  static const Color successTextLight = Color(0xFF1F7A36);

  // Warning (#FF9500)
  static const Color warning = AppColors.appleOrange;
  static const Color warningContainerDark = Color(0x26FF9F0A);
  static const Color warningContainerLight = Color(0xFFFFF4E5);
  static const Color warningTextLight = Color(0xFFB36200);

  // Danger / Error (#FF3B30)
  static const Color danger = AppColors.appleRed;
  static const Color dangerContainerDark = Color(0x26FF453A);
  static const Color dangerContainerLight = Color(0xFFFFECEB);
  static const Color dangerTextLight = Color(0xFFC6221A);

  // Info (#007AFF)
  static const Color info = AppColors.appleBlue;
  static const Color infoContainerDark = Color(0x260A84FF);
  static const Color infoContainerLight = Color(0xFFE8F2FF);
}
