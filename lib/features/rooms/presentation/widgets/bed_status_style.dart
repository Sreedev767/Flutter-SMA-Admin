import 'package:flutter/cupertino.dart';

import '../../../../core/design_system/design_system.dart';
import '../../infrastructure/dtos/room_bed_dtos.dart';

/// Semantic Apple HIG visual tokens for each [BedStatus].
class BedStatusStyle {
  final Color accent;
  final Color surfaceTint;
  final Color borderTint;
  final IconData icon;
  final String label;

  const BedStatusStyle({
    required this.accent,
    required this.surfaceTint,
    required this.borderTint,
    required this.icon,
    required this.label,
  });

  static BedStatusStyle of(BedStatus status, {required bool isDark}) {
    final accent = switch (status) {
      BedStatus.vacant => const Color(0xFF34C759),
      BedStatus.occupied => AppColors.brandRose,
      BedStatus.notice => const Color(0xFFFF9F0A),
      BedStatus.maintenance => const Color(0xFF8E8E93),
    };
    final icon = switch (status) {
      BedStatus.vacant => CupertinoIcons.checkmark_circle_fill,
      BedStatus.occupied => CupertinoIcons.person_fill,
      BedStatus.notice => CupertinoIcons.clock_fill,
      BedStatus.maintenance => CupertinoIcons.wrench_fill,
    };
    return BedStatusStyle(
      accent: accent,
      surfaceTint: accent.withValues(alpha: isDark ? 0.18 : 0.10),
      borderTint: accent.withValues(alpha: isDark ? 0.40 : 0.28),
      icon: icon,
      label: status.label,
    );
  }
}

/// Formats currency neatly in Indian Rupee notation (e.g. ₹8,500).
String formatInr(double amount) {
  final rounded = amount.round();
  final digits = rounded.abs().toString();
  if (digits.length <= 3) {
    return '${rounded < 0 ? '-' : ''}₹$digits';
  }
  final lastThree = digits.substring(digits.length - 3);
  final remaining = digits.substring(0, digits.length - 3);
  final buffer = StringBuffer();
  for (int i = 0; i < remaining.length; i++) {
    final posFromRight = remaining.length - i;
    buffer.write(remaining[i]);
    if (posFromRight > 1 && posFromRight.isOdd) {
      buffer.write(',');
    }
  }
  return '${rounded < 0 ? '-' : ''}₹$buffer,$lastThree';
}
