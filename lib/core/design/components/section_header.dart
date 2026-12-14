import 'package:flutter/material.dart';

import '../theme/design_theme_extension.dart';
import '../tokens/design_spacing.dart';
import 'app_button.dart';

/// Canonical Section Header with optional subtitle and accessible `>= 48dp`
/// trailing action button. Text-scale safe at 1.3x+.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onActionTap;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onActionTap,
    this.trailing,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.titleSmall.copyWith(color: c.textPrimary),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: DesignSpacing.s4),
                    Text(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.caption.copyWith(color: c.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: DesignSpacing.s8),
            trailing!,
          ] else if (actionLabel != null && onActionTap != null) ...[
            const SizedBox(width: DesignSpacing.s8),
            AppButton(
              label: actionLabel!,
              variant: AppButtonVariant.text,
              size: AppButtonSize.compact,
              onPressed: onActionTap,
            ),
          ],
        ],
      ),
    );
  }
}
