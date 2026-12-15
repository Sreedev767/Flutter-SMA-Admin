import 'package:flutter/cupertino.dart';

import '../../../../core/design/design.dart';
import '../../infrastructure/dtos/room_bed_dtos.dart';

/// Maps [BedStatus] onto the canonical 7-status [DormInStatus] palette.
extension BedStatusDesignX on BedStatus {
  DormInStatus get dormInStatus => switch (this) {
    BedStatus.vacant => DormInStatus.vacant,
    BedStatus.occupied => DormInStatus.occupied,
    BedStatus.notice => DormInStatus.notice,
    BedStatus.maintenance => DormInStatus.maintenance,
  };
}

/// Semantic visual tokens for each [BedStatus], sourced strictly from
/// [DesignColorTokens] so Occupied uses distinct Indigo/Royal Blue
/// (`statusOccupied`) instead of Brand Crimson or Overdue Red.
class BedStatusStyle {
  final DormInStatus dormInStatus;
  final Color foreground;
  final Color accent;
  final Color surfaceTint;
  final Color borderTint;
  final IconData icon;
  final String label;

  const BedStatusStyle({
    required this.dormInStatus,
    required this.foreground,
    required this.accent,
    required this.surfaceTint,
    required this.borderTint,
    required this.icon,
    required this.label,
  });

  static BedStatusStyle fromTokens(BedStatus status, DesignColorTokens colors) {
    final mapped = status.dormInStatus;
    final token = colors.status(mapped);
    final icon = switch (status) {
      BedStatus.vacant => CupertinoIcons.checkmark_circle_fill,
      BedStatus.occupied => CupertinoIcons.person_fill,
      BedStatus.notice => CupertinoIcons.clock_fill,
      BedStatus.maintenance => CupertinoIcons.wrench_fill,
    };
    return BedStatusStyle(
      dormInStatus: mapped,
      foreground: token.foreground,
      accent: token.accent,
      surfaceTint: token.background,
      borderTint: token.border,
      icon: icon,
      label: status.label,
    );
  }

  /// Backwards-compatible factory used by Step 3d screens until migrated.
  static BedStatusStyle of(BedStatus status, {required bool isDark}) {
    return fromTokens(
      status,
      isDark ? DesignColorTokens.dark() : DesignColorTokens.light(),
    );
  }
}

/// Formats currency neatly in Indian Rupee notation (e.g. `₹8,500`).
/// Delegates to [DesignTypography.formatInr] as the single source of truth.
String formatInr(double amount) => DesignTypography.formatInr(amount);
