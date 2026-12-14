import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/design_theme_extension.dart';
import '../tokens/design_radii.dart';
import '../tokens/design_spacing.dart';
import '../tokens/design_typography.dart';

/// Descriptor for a single selectable option inside [ChipSelector].
@immutable
class ChipSelectorOption<T> {
  final T value;
  final String label;
  final IconData? icon;
  final bool enabled;
  final bool tabular;

  const ChipSelectorOption({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
    this.tabular = false,
  });
}

/// Canonical Single- or Multi-Select Chip Group (`DesignRadii.chip = 12`).
///
/// Guarantees `>= 48dp` touch targets, keyboard focus rings, web hover states,
/// screen-reader `selected` semantics, and 1.3x text-scale safety.
class ChipSelector<T> extends StatelessWidget {
  final String? label;
  final List<ChipSelectorOption<T>> options;
  final Set<T> selectedValues;
  final ValueChanged<T>? onSelected;
  final bool scrollable;
  final bool enabled;

  const ChipSelector({
    super.key,
    this.label,
    required this.options,
    required this.selectedValues,
    required this.onSelected,
    this.scrollable = false,
    this.enabled = true,
  });

  /// Convenience constructor for single-value selection.
  factory ChipSelector.single({
    Key? key,
    String? label,
    required List<ChipSelectorOption<T>> options,
    required T? selected,
    required ValueChanged<T>? onChanged,
    bool scrollable = false,
    bool enabled = true,
  }) {
    return ChipSelector<T>(
      key: key,
      label: label,
      options: options,
      selectedValues: selected == null ? const {} : {selected},
      onSelected: onChanged,
      scrollable: scrollable,
      enabled: enabled,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    final chips = options.map((opt) {
      final isSelected = selectedValues.contains(opt.value);
      final isInteractive = enabled && opt.enabled && onSelected != null;
      return _DesignChoiceChip(
        label: opt.label,
        icon: opt.icon,
        selected: isSelected,
        tabular: opt.tabular,
        enabled: isInteractive,
        onTap: isInteractive ? () => onSelected!(opt.value) : null,
      );
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null && label!.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: DesignSpacing.s8),
            child: Text(
              label!,
              style: t.labelCompact.copyWith(color: c.textSecondary),
            ),
          ),
        ],
        if (scrollable)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < chips.length; i++) ...[
                  if (i > 0) const SizedBox(width: DesignSpacing.chipGap),
                  chips[i],
                ],
              ],
            ),
          )
        else
          Wrap(
            spacing: DesignSpacing.chipGap,
            runSpacing: DesignSpacing.chipGap,
            children: chips,
          ),
      ],
    );
  }
}

class _DesignChoiceChip extends StatefulWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final bool tabular;
  final bool enabled;
  final VoidCallback? onTap;

  const _DesignChoiceChip({
    required this.label,
    required this.selected,
    required this.tabular,
    required this.enabled,
    this.icon,
    this.onTap,
  });

  @override
  State<_DesignChoiceChip> createState() => _DesignChoiceChipState();
}

class _DesignChoiceChipState extends State<_DesignChoiceChip> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    final bg = !widget.enabled
        ? c.interactiveDisabledBg
        : widget.selected
        ? c.brandContainer
        : (_hovered ? c.surfaceElevated : c.surfaceSecondary);
    final fg = !widget.enabled
        ? c.textDisabled
        : widget.selected
        ? c.brandText
        : c.textPrimary;
    final borderColor = _focused
        ? c.brandPrimary
        : !widget.enabled
        ? c.divider
        : widget.selected
        ? c.brandPrimary
        : (_hovered ? c.borderStrong : c.border);

    final style = t.labelCompact.copyWith(color: fg);
    final shape = DesignRadii.chipShape(
      side: BorderSide(color: borderColor, width: _focused ? 2.0 : 1.0),
    );

    return Semantics(
      button: true,
      selected: widget.selected,
      enabled: widget.enabled,
      label: widget.label,
      child: MouseRegion(
        cursor: widget.enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.forbidden,
        child: DecoratedBox(
          decoration: DesignRadii.decoration(
            color: bg,
            radius: DesignRadii.chip,
            borderColor: borderColor,
            borderWidth: _focused ? 2.0 : 1.0,
          ),
          child: Material(
            type: MaterialType.transparency,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              customBorder: shape,
              hoverColor: c.interactiveHover,
              onHover: (v) {
                if (_hovered != v) setState(() => _hovered = v);
              },
              onFocusChange: (v) {
                if (_focused != v) setState(() => _focused = v);
              },
              onTap: widget.enabled
                  ? () {
                      HapticFeedback.selectionClick();
                      widget.onTap?.call();
                    }
                  : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: DesignSpacing.minTouchTarget,
                  minWidth: DesignSpacing.minTouchTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignSpacing.s12,
                    vertical: DesignSpacing.s8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, size: 16, color: fg),
                        const SizedBox(width: DesignSpacing.s8),
                      ],
                      Flexible(
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: widget.tabular ? style.tabular : style,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
