import 'package:flutter/cupertino.dart';

import '../../../../core/design_system/design_system.dart';
import '../../infrastructure/dtos/booking_dtos.dart';

/// Semantic Apple HIG visual tokens for each [BookingStatus].
class BookingStatusStyle {
  final Color accent;
  final Color surfaceTint;
  final Color borderTint;
  final IconData icon;
  final String label;

  const BookingStatusStyle({
    required this.accent,
    required this.surfaceTint,
    required this.borderTint,
    required this.icon,
    required this.label,
  });

  static BookingStatusStyle of(BookingStatus status, {required bool isDark}) {
    final accent = switch (status) {
      BookingStatus.active => const Color(0xFF34C759),
      BookingStatus.upcoming => AppColors.appleBlue,
      BookingStatus.notice => const Color(0xFFFF9F0A),
      BookingStatus.checkedOut => const Color(0xFF8E8E93),
      BookingStatus.cancelled => AppColors.appleRed,
    };
    final icon = switch (status) {
      BookingStatus.active => CupertinoIcons.checkmark_seal_fill,
      BookingStatus.upcoming => CupertinoIcons.calendar_today,
      BookingStatus.notice => CupertinoIcons.clock_fill,
      BookingStatus.checkedOut => CupertinoIcons.arrow_right_square_fill,
      BookingStatus.cancelled => CupertinoIcons.xmark_circle_fill,
    };
    return BookingStatusStyle(
      accent: accent,
      surfaceTint: accent.withValues(alpha: isDark ? 0.18 : 0.10),
      borderTint: accent.withValues(alpha: isDark ? 0.38 : 0.25),
      icon: icon,
      label: status.label,
    );
  }
}
