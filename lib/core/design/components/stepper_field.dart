import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/design_theme_extension.dart';
import '../tokens/design_radii.dart';
import '../tokens/design_spacing.dart';

/// Canonical Numeric Stepper Field (`>= 48dp` `-` / `+` buttons, tabular value,
/// accessible semantics, and 1.3x text-scale-safe layout).
class StepperField extends StatelessWidget {
  final String label;
  final String? subtitle;
  final int value;
  final int min;
  final int max;
  final int step;
  final bool enabled;
  final String? valueSuffix;
  final ValueChanged<int>? onChanged;

  const StepperField({
    super.key,
    required this.label,
    required this.value,
    this.subtitle,
    this.min = 0,
    this.max = 999,
    this.step = 1,
    this.enabled = true,
    this.valueSuffix,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final canDecrement = enabled && onChanged != null && value - step >= min;
    final canIncrement = enabled && onChanged != null && value + step <= max;
    final displayText = valueSuffix != null ? '$value $valueSuffix' : '$value';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignSpacing.s16,
        vertical: DesignSpacing.s12,
      ),
      decoration: DesignRadii.decoration(
        color: enabled ? c.surfaceSecondary : c.interactiveDisabledBg,
        radius: DesignRadii.tile,
        borderColor: c.border,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodyStrong.copyWith(
                    color: enabled ? c.textPrimary : c.textDisabled,
                  ),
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
          const SizedBox(width: DesignSpacing.s12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StepIconButton(
                key: const Key('stepper_decrement_btn'),
                icon: CupertinoIcons.minus,
                semanticsLabel: 'Decrease $label',
                enabled: canDecrement,
                onTap: canDecrement
                    ? () {
                        HapticFeedback.selectionClick();
                        onChanged!((value - step).clamp(min, max));
                      }
                    : null,
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignSpacing.s8,
                  ),
                  child: Semantics(
                    liveRegion: true,
                    label: '$label: $displayText',
                    child: Text(
                      displayText,
                      textAlign: TextAlign.center,
                      style: t.moneyTitle.copyWith(
                        color: enabled ? c.textPrimary : c.textDisabled,
                      ),
                    ),
                  ),
                ),
              ),
              _StepIconButton(
                key: const Key('stepper_increment_btn'),
                icon: CupertinoIcons.plus,
                semanticsLabel: 'Increase $label',
                enabled: canIncrement,
                onTap: canIncrement
                    ? () {
                        HapticFeedback.selectionClick();
                        onChanged!((value + step).clamp(min, max));
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepIconButton extends StatefulWidget {
  final IconData icon;
  final String semanticsLabel;
  final bool enabled;
  final VoidCallback? onTap;

  const _StepIconButton({
    super.key,
    required this.icon,
    required this.semanticsLabel,
    required this.enabled,
    this.onTap,
  });

  @override
  State<_StepIconButton> createState() => _StepIconButtonState();
}

class _StepIconButtonState extends State<_StepIconButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final borderColor = _focused
        ? c.brandPrimary
        : (widget.enabled ? c.border : c.divider);
    final shape = DesignRadii.chipShape(
      side: BorderSide(color: borderColor, width: _focused ? 2.0 : 1.0),
    );

    return Semantics(
      button: true,
      enabled: widget.enabled,
      label: widget.semanticsLabel,
      child: MouseRegion(
        cursor: widget.enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.forbidden,
        child: DecoratedBox(
          decoration: DesignRadii.decoration(
            color: widget.enabled ? c.surface : c.interactiveDisabledBg,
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
              onFocusChange: (v) {
                if (_focused != v) setState(() => _focused = v);
              },
              onTap: widget.onTap,
              child: SizedBox(
                width: DesignSpacing.minTouchTarget,
                height: DesignSpacing.minTouchTarget,
                child: Icon(
                  widget.icon,
                  size: 18,
                  color: widget.enabled ? c.textPrimary : c.textDisabled,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
