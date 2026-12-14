import 'package:flutter/material.dart';
import '../../foundation/radius/radius_tokens.dart';
import '../../theme/app_theme_extension.dart';

enum AppBadgeVariant { success, warning, danger, info, neutral }

/// Universal Enterprise AppBadge / Status Tag Component.
class AppBadge extends StatelessWidget {
  final String label;
  final AppBadgeVariant variant;
  final IconData? icon;

  const AppBadge({
    super.key,
    required this.label,
    this.variant = AppBadgeVariant.neutral,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;

    Color bg;
    Color fg;

    switch (variant) {
      case AppBadgeVariant.success:
        bg = colors.successContainer;
        fg = colors.success;
        break;
      case AppBadgeVariant.warning:
        bg = colors.warningContainer;
        fg = colors.warning;
        break;
      case AppBadgeVariant.danger:
        bg = colors.dangerContainer;
        fg = colors.danger;
        break;
      case AppBadgeVariant.info:
        bg = colors.infoContainer;
        fg = colors.info;
        break;
      case AppBadgeVariant.neutral:
        bg = colors.surfaceContainer;
        fg = colors.textSecondary;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.borderMd,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
