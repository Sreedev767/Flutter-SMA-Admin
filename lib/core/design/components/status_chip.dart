import 'package:flutter/material.dart';

import '../theme/design_theme_extension.dart';
import '../tokens/design_colors.dart';
import '../tokens/design_radii.dart';
import '../tokens/design_spacing.dart';

/// Canonical Status Chip driven strictly by the 7 [DormInStatus] tokens
/// (`Vacant`, `Occupied` [Indigo/Blue], `Maintenance`, `Notice`, `Due`,
/// `Overdue` [Red], `Paid`).
///
/// Replaces `AppBadge`, inline status `Container` pills, and duplicated status
/// hex maps across Boards, Bookings, Residents, Finance, and Operations.
class StatusChip extends StatelessWidget {
  final DormInStatus status;
  final String? label;
  final IconData? icon;
  final bool showDot;
  final bool compact;
  final String? semanticsLabel;

  const StatusChip({
    super.key,
    required this.status,
    this.label,
    this.icon,
    this.showDot = true,
    this.compact = false,
    this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final token = c.status(status);
    final displayLabel = label ?? status.defaultLabel;

    return Semantics(
      label: semanticsLabel ?? 'Status: $displayLabel',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? DesignSpacing.s8 : DesignSpacing.s12,
          vertical: compact ? DesignSpacing.s4 : 6.0,
        ),
        decoration: DesignRadii.decoration(
          color: token.background,
          radius: DesignRadii.chip,
          borderColor: token.border,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: compact ? 13 : 14,
                color: token.foreground,
              ),
              const SizedBox(width: DesignSpacing.s4),
            ] else if (showDot) ...[
              Container(
                width: compact ? 6 : 8,
                height: compact ? 6 : 8,
                decoration: BoxDecoration(
                  color: token.accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: DesignSpacing.s8),
            ],
            Flexible(
              child: Text(
                displayLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (compact ? t.caption : t.labelCompact).copyWith(
                  color: token.foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
