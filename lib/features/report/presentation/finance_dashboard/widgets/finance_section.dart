import 'package:flutter/material.dart';
import '../../../../../core/design_system/foundation/radius/radius_tokens.dart';
import '../../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../../../core/utils/currency_formatter.dart';
import '../finance_aggregations.dart';

/// Shared spacing tokens for the Finance overview.
abstract class FinanceSpacing {
  static const double pageHorizontal = 20;
  static const double sectionGap = 32;
  static const double titleToContent = 16;
}

/// A subtle horizontal divider separating major sections with 28–36dp effective spacing.
class FinanceSectionDivider extends StatelessWidget {
  const FinanceSectionDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Divider(
        height: 1,
        thickness: 1,
        color: colors.border.withValues(alpha: 0.55),
      ),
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
    final colors = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                title,
                style: textTheme.titleMedium?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            if (actionLabel != null && onAction != null)
              FinanceLinkButton(label: actionLabel!, onTap: onAction!),
          ],
        ),
        if (description != null) ...[
          const SizedBox(height: 4),
          Text(
            description!,
            style: textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
              height: 1.35,
            ),
          ),
        ],
        const SizedBox(height: FinanceSpacing.titleToContent),
        child,
      ],
    );
  }
}

/// Text + chevron navigation affordance with a 48dp touch target.
class FinanceLinkButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const FinanceLinkButton({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        foregroundColor: colors.brandPrimary,
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const Icon(Icons.chevron_right_rounded, size: 18),
        ],
      ),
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
    final colors = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;
    final labelStyle = (compact ? textTheme.bodySmall : textTheme.bodyMedium)
        ?.copyWith(color: colors.textPrimary);
    final valueStyle = (compact ? textTheme.bodySmall : textTheme.bodyMedium)
        ?.copyWith(color: colors.textPrimary, fontWeight: FontWeight.w600);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: compact ? 8 : 10),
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
              const SizedBox(width: 12),
              Text(CurrencyFormatter.format(item.amount), style: valueStyle),
              SizedBox(
                width: 44,
                child: Text(
                  '${(item.share * 100).round()}%',
                  textAlign: TextAlign.right,
                  style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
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
    final colors = context.semanticColors;
    return ClipRRect(
      borderRadius: AppRadius.borderFull,
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: height,
        backgroundColor: colors.surfaceContainerHigh,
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
    final colors = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: colors.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: const Text('Retry'),
            ),
        ],
      ),
    );
  }
}

/// Label above a large, scale-down-safe INR value.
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
    final colors = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            CurrencyFormatter.format(amount),
            style: (large ? textTheme.headlineMedium : textTheme.titleLarge)?.copyWith(
              color: valueColor ?? colors.textPrimary,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
        ),
      ],
    );
  }
}
