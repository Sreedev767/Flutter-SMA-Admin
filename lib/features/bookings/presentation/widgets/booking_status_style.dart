import 'package:flutter/cupertino.dart';

import '../../../../core/design/design.dart';
import '../../infrastructure/dtos/booking_dtos.dart';

/// Maps [BookingStatus] onto the canonical [DormInStatus] palette.
extension BookingStatusDesignX on BookingStatus {
  DormInStatus get dormInStatus => switch (this) {
    BookingStatus.active => DormInStatus.paid,
    BookingStatus.upcoming => DormInStatus.occupied,
    BookingStatus.notice => DormInStatus.notice,
    BookingStatus.checkedOut => DormInStatus.maintenance,
    BookingStatus.cancelled => DormInStatus.overdue,
  };
}

/// Semantic visual tokens for each [BookingStatus], sourced strictly from
/// [DesignColorTokens].
class BookingStatusStyle {
  final DormInStatus dormInStatus;
  final Color foreground;
  final Color accent;
  final Color surfaceTint;
  final Color borderTint;
  final IconData icon;
  final String label;

  const BookingStatusStyle({
    required this.dormInStatus,
    required this.foreground,
    required this.accent,
    required this.surfaceTint,
    required this.borderTint,
    required this.icon,
    required this.label,
  });

  static BookingStatusStyle fromTokens(
    BookingStatus status,
    DesignColorTokens colors,
  ) {
    final token = switch (status) {
      BookingStatus.active => colors.statusPaid,
      BookingStatus.upcoming => colors.info,
      BookingStatus.notice => colors.statusNotice,
      BookingStatus.checkedOut => colors.statusMaintenance,
      BookingStatus.cancelled => colors.danger,
    };
    final icon = switch (status) {
      BookingStatus.active => CupertinoIcons.checkmark_seal_fill,
      BookingStatus.upcoming => CupertinoIcons.calendar_today,
      BookingStatus.notice => CupertinoIcons.clock_fill,
      BookingStatus.checkedOut => CupertinoIcons.arrow_right_square_fill,
      BookingStatus.cancelled => CupertinoIcons.xmark_circle_fill,
    };
    return BookingStatusStyle(
      dormInStatus: status.dormInStatus,
      foreground: token.foreground,
      accent: token.accent,
      surfaceTint: token.background,
      borderTint: token.border,
      icon: icon,
      label: status.label,
    );
  }

  /// Backwards-compatible factory delegating to canonical tokens.
  static BookingStatusStyle of(BookingStatus status, {required bool isDark}) {
    return fromTokens(
      status,
      isDark ? DesignColorTokens.dark() : DesignColorTokens.light(),
    );
  }
}
