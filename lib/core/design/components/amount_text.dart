import 'package:flutter/material.dart';

import '../theme/design_theme_extension.dart';
import '../tokens/design_typography.dart';

/// Typography tier for [AmountText].
enum AmountTextSize { display, title, body, caption }

/// Canonical Indian Rupee (`₹`) Currency Display with Indian digit grouping
/// (`₹1,24,500`) and OpenType tabular figures so ledgers, KPIs, and bills
/// align vertically without jitter.
class AmountText extends StatelessWidget {
  final double amount;
  final AmountTextSize size;
  final bool showDecimals;
  final bool showPlusSign;
  final String? suffix;
  final Color? color;
  final TextAlign? textAlign;
  final String? semanticsLabel;

  const AmountText({
    super.key,
    required this.amount,
    this.size = AmountTextSize.body,
    this.showDecimals = false,
    this.showPlusSign = false,
    this.suffix,
    this.color,
    this.textAlign,
    this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    final rawFormatted = DesignTypography.formatInr(
      amount,
      showDecimals: showDecimals,
    );
    final signed = (showPlusSign && amount > 0) ? '+$rawFormatted' : rawFormatted;
    final fullText = suffix != null ? '$signed$suffix' : signed;

    final baseStyle = switch (size) {
      AmountTextSize.display => t.moneyDisplay,
      AmountTextSize.title => t.moneyTitle,
      AmountTextSize.body => t.moneyBody,
      AmountTextSize.caption => t.moneyCaption,
    };

    return Semantics(
      label: semanticsLabel ?? fullText,
      child: Text(
        fullText,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: textAlign,
        style: baseStyle.copyWith(color: color ?? c.textPrimary),
      ),
    );
  }
}
