import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/design_theme_extension.dart';
import '../tokens/design_colors.dart';
import '../tokens/design_elevation.dart';
import '../tokens/design_motion.dart';
import '../tokens/design_radii.dart';
import '../tokens/design_spacing.dart';

/// Semantic hierarchy variants for [AppButton].
enum AppButtonVariant { primary, secondary, destructive, text }

/// Size presets for [AppButton]. Both enforce a >= 48dp accessible hit target.
enum AppButtonSize {
  /// Full-height primary/form button (`minHeight: 50`, G2 tile radius `14`).
  regular,

  /// Visually compact pill button (`38dp` visual pill inside a `>= 48dp` hit
  /// target, `DesignRadii.pill`) for headers and inline actions.
  compact,
}

/// Canonical DormIn Button Component (`DS-04`).
///
/// Replaces `IosG2Button`, legacy `AppButton`, `ElevatedButton`,
/// `OutlinedButton`, `TextButton`, `CupertinoButton`, and custom `GestureDetector`
/// pills with unified Crimson styling, >= 48dp touch targets, web hover/focus
/// rings, loading & disabled states, and 1.3x text-scale safety.
class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool expand;
  final String? semanticsLabel;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.regular,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.expand = false,
    this.semanticsLabel,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;

  bool get _isEnabled => widget.onPressed != null && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final isCompact = widget.size == AppButtonSize.compact;

    final radius = isCompact ? DesignRadii.pill : DesignRadii.tile;
    final fg = _foregroundColor(c);
    final bg = _backgroundColor(c);
    final gradient = (widget.variant == AppButtonVariant.primary && _isEnabled)
        ? c.brandGradient
        : null;
    final borderColor = _borderColor(c);
    final borderWidth = _focused ? 2.0 : 1.0;

    final shape = isCompact
        ? DesignRadii.pillShape(
            side: borderColor != null
                ? BorderSide(color: borderColor, width: borderWidth)
                : BorderSide.none,
          )
        : DesignRadii.tileShape(
            side: borderColor != null
                ? BorderSide(color: borderColor, width: borderWidth)
                : BorderSide.none,
          );

    final shadows =
        (widget.variant == AppButtonVariant.primary && _isEnabled && !isCompact)
        ? DesignElevation.brandGlow(isDark: c.isDark)
        : DesignElevation.none;

    final textStyle = (isCompact ? t.labelCompact : t.label).copyWith(
      color: fg,
    );
    final iconSize = isCompact ? 16.0 : 18.0;

    final visualContent = AnimatedScale(
      scale: (_pressed && _isEnabled) ? DesignMotion.pressScale : 1.0,
      duration: DesignMotion.resolve(context, DesignMotion.fast),
      curve: DesignMotion.standard,
      child: AnimatedOpacity(
        opacity: _isEnabled ? 1.0 : 0.6,
        duration: DesignMotion.resolve(context, DesignMotion.fast),
        child: DecoratedBox(
          decoration: DesignRadii.decoration(
            color: bg,
            gradient: gradient,
            radius: radius,
            borderColor: borderColor,
            borderWidth: borderWidth,
            shadows: shadows,
          ),
          child: Material(
            type: MaterialType.transparency,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              customBorder: shape,
              hoverColor: widget.variant == AppButtonVariant.primary ||
                      widget.variant == AppButtonVariant.destructive
                  ? c.onBrand.withValues(alpha: 0.12)
                  : c.interactiveHover,
              splashColor: c.interactivePressed,
              focusColor: c.interactiveHover,
              onHover: (v) {
                if (_hovered != v) setState(() => _hovered = v);
              },
              onFocusChange: (v) {
                if (_focused != v) setState(() => _focused = v);
              },
              onHighlightChanged: (v) {
                if (_isEnabled && _pressed != v) {
                  setState(() => _pressed = v);
                }
              },
              onTap: _isEnabled
                  ? () {
                      HapticFeedback.lightImpact();
                      widget.onPressed?.call();
                    }
                  : null,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: isCompact ? 38.0 : 50.0,
                  minWidth: DesignSpacing.minTouchTarget,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isCompact
                        ? DesignSpacing.s16
                        : DesignSpacing.s20,
                    vertical: isCompact ? DesignSpacing.s8 : DesignSpacing.s12,
                  ),
                  child: Row(
                    mainAxisSize: widget.expand
                        ? MainAxisSize.max
                        : MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.isLoading)
                        SizedBox(
                          width: iconSize,
                          height: iconSize,
                          child: CupertinoActivityIndicator(
                            color: fg,
                            radius: isCompact ? 8 : 9,
                          ),
                        )
                      else ...[
                        if (widget.leadingIcon != null) ...[
                          Icon(widget.leadingIcon, size: iconSize, color: fg),
                          const SizedBox(width: DesignSpacing.s8),
                        ],
                        Flexible(
                          child: Text(
                            widget.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: textStyle,
                          ),
                        ),
                        if (widget.trailingIcon != null) ...[
                          const SizedBox(width: DesignSpacing.s8),
                          Icon(widget.trailingIcon, size: iconSize, color: fg),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // Guarantee >= 48dp accessible hit box even for visually compact pills.
    final hitBox = ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: DesignSpacing.minTouchTarget,
        minWidth: DesignSpacing.minTouchTarget,
      ),
      child: Align(
        alignment: Alignment.center,
        widthFactor: widget.expand ? null : 1.0,
        heightFactor: isCompact ? null : 1.0,
        child: visualContent,
      ),
    );

    return Semantics(
      button: true,
      enabled: _isEnabled,
      label: widget.semanticsLabel ??
          (widget.isLoading ? '${widget.label}, loading' : widget.label),
      child: MouseRegion(
        cursor: _isEnabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.forbidden,
        child: widget.expand
            ? SizedBox(width: double.infinity, child: hitBox)
            : hitBox,
      ),
    );
  }

  Color? _backgroundColor(DesignColorTokens c) {
    if (!_isEnabled) {
      return switch (widget.variant) {
        AppButtonVariant.text => null,
        _ => c.interactiveDisabledBg,
      };
    }
    return switch (widget.variant) {
      AppButtonVariant.primary => null, // uses brandGradient
      AppButtonVariant.secondary =>
        _hovered ? c.surfaceElevated : c.surfaceSecondary,
      AppButtonVariant.destructive => c.danger.accent,
      AppButtonVariant.text => _hovered ? c.interactiveHover : null,
    };
  }

  Color _foregroundColor(DesignColorTokens c) {
    if (!_isEnabled) return c.textDisabled;
    return switch (widget.variant) {
      AppButtonVariant.primary => c.onBrand,
      AppButtonVariant.destructive => c.onBrand,
      AppButtonVariant.secondary => c.textPrimary,
      AppButtonVariant.text => c.brandText,
    };
  }

  Color? _borderColor(DesignColorTokens c) {
    if (_focused) {
      return widget.variant == AppButtonVariant.destructive
          ? c.danger.foreground
          : c.brandPrimary;
    }
    if (widget.variant == AppButtonVariant.secondary) {
      return _hovered ? c.borderStrong : c.border;
    }
    return null;
  }
}
