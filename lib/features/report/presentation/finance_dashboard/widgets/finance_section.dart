import 'package:flutter/material.dart';

import '../../../../../core/design/design.dart';
import '../../../../../core/utils/currency_formatter.dart';
import '../finance_aggregations.dart';

/// Shared spacing tokens for the Finance overview.
abstract class FinanceSpacing {
  static const double pageHorizontal = DesignSpacing.s20;
  static const double sectionGap = DesignSpacing.s32;
  static const double titleToContent = DesignSpacing.s16;
}

/// A subtle horizontal divider separating major sections with 28–36dp effective spacing.
class FinanceSectionDivider extends StatelessWidget {
  const FinanceSectionDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DesignSpacing.s16),
      child: Divider(height: 1, thickness: 1, color: c.divider),
    );
  }
}

/// A flat, card-less section: heading, optional one-line explanation,
/// optional navigation action, then content.
class FinanceSection extends StatelessWidget {
  final String title;
  final String? description;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget child;

  const FinanceSection({
    super.key,
    required this.title,
    required this.child,
    this.description,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                title,
                style: t.titleSmall.copyWith(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (actionLabel != null && onAction != null)
              FinanceLinkButton(label: actionLabel!, onTap: onAction!),
          ],
        ),
        if (description != null) ...[
          const SizedBox(height: DesignSpacing.s4),
          Text(description!, style: t.caption.copyWith(color: c.textSecondary)),
        ],
        const SizedBox(height: FinanceSpacing.titleToContent),
        child,
      ],
    );
  }
}

/// Text + chevron navigation affordance with a >= 48dp touch target.
class FinanceLinkButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const FinanceLinkButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: label,
      variant: AppButtonVariant.text,
      size: AppButtonSize.compact,
      trailingIcon: Icons.chevron_right_rounded,
      onPressed: onTap,
    );
  }
}

/// A labelled amount with a thin proportional bar underneath.
class FinanceShareRow extends StatelessWidget {
  final AmountShare item;
  final Color color;
  final bool compact;

  const FinanceShareRow({
    super.key,
    required this.item,
    required this.color,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final labelStyle = (compact ? t.caption : t.body).copyWith(
      color: c.textPrimary,
    );
    final valueStyle = (compact ? t.moneyCaption : t.moneyBody).copyWith(
      color: c.textPrimary,
    );

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: compact ? DesignSpacing.s8 : DesignSpacing.s12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.label,
                  style: labelStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: DesignSpacing.s12),
              Text(CurrencyFormatter.format(item.amount), style: valueStyle),
              SizedBox(
                width: 44,
                child: Text(
                  '${(item.share * 100).round()}%',
                  textAlign: TextAlign.right,
                  style: t.caption.copyWith(color: c.textSecondary).tabular,
                ),
              ),
            ],
          ),
          const SizedBox(height: DesignSpacing.s8),
          FinanceProgressBar(
            value: item.share,
            color: color,
            height: compact ? 5 : 7,
          ),
        ],
      ),
    );
  }
}

class FinanceProgressBar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;

  const FinanceProgressBar({
    super.key,
    required this.value,
    required this.color,
    this.height = 6,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(DesignRadii.pill),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: height,
        backgroundColor: c.surfaceSecondary,
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}

/// Quiet inline message for empty or failed sections. Never shows
/// placeholder numbers.
class FinanceInlineMessage extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const FinanceInlineMessage({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DesignSpacing.s8),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: c.textSecondary),
          const SizedBox(width: DesignSpacing.s12),
          Expanded(
            child: Text(
              message,
              style: t.body.copyWith(color: c.textSecondary),
            ),
          ),
          if (onRetry != null)
            AppButton(
              label: 'Retry',
              variant: AppButtonVariant.text,
              size: AppButtonSize.compact,
              onPressed: onRetry,
            ),
        ],
      ),
    );
  }
}

/// Label above a large, scale-down-safe tabular INR value.
class FinanceFigure extends StatelessWidget {
  final String label;
  final double amount;
  final Color? valueColor;
  final bool large;

  const FinanceFigure({
    super.key,
    required this.label,
    required this.amount,
    this.valueColor,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: t.caption.copyWith(color: c.textSecondary)),
        const SizedBox(height: DesignSpacing.s4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            CurrencyFormatter.format(amount),
            style: (large ? t.titleLarge : t.moneyTitle)
                .copyWith(
                  color: valueColor ?? c.textPrimary,
                  fontWeight: FontWeight.w700,
                )
                .tabular,
          ),
        ),
      ],
    );
  }
}
