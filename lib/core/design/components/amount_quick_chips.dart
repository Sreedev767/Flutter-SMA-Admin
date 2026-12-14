import 'package:flutter/material.dart';

import '../tokens/design_typography.dart';
import 'chip_selector.dart';

/// Canonical Quick INR Amount Chips (`₹5,000`, `₹8,500`, `₹10,000`, etc.) with
/// Indian grouping, tabular figures, and `>= 48dp` touch targets.
class AmountQuickChips extends StatelessWidget {
  final String? label;
  final List<double> amounts;
  final double? selectedAmount;
  final ValueChanged<double>? onSelected;
  final bool enabled;
  final bool scrollable;

  const AmountQuickChips({
    super.key,
    this.label,
    required this.amounts,
    this.selectedAmount,
    required this.onSelected,
    this.enabled = true,
    this.scrollable = false,
  });

  @override
  Widget build(BuildContext context) {
    final normalizedSelected = selectedAmount == null
        ? null
        : amounts.cast<double?>().firstWhere(
            (a) => a != null && (a - selectedAmount!).abs() < 0.01,
            orElse: () => null,
          );

    return ChipSelector<double>.single(
      label: label,
      enabled: enabled,
      scrollable: scrollable,
      selected: normalizedSelected,
      options: amounts
          .map(
            (amt) => ChipSelectorOption<double>(
              value: amt,
              label: DesignTypography.formatInr(amt),
              tabular: true,
            ),
          )
          .toList(),
      onChanged: onSelected,
    );
  }
}
