import 'package:flutter/material.dart';

import '../theme/design_theme_extension.dart';
import '../tokens/design_elevation.dart';
import '../tokens/design_radii.dart';
import '../tokens/design_spacing.dart';

/// Canonical DormIn Surface Card (`DesignRadii.card = 20`, G2 squircle `0.7`).
///
/// Replaces `IosG2Card`, legacy `AppCard`, and ad-hoc rounded `Container`s
/// with consistent Light/OLED-Dark elevation, borders, and web hover/focus states.
class AppCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderWidth;
  final bool elevated;
  final VoidCallback? onTap;
  final String? semanticsLabel;

  const AppCard({
    super.key,
    required this.child,
    this.padding = DesignSpacing.insetCard,
    this.margin,
    this.radius = DesignRadii.card,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 1.0,
    this.elevated = false,
    this.onTap,
    this.semanticsLabel,
  });

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final interactive = widget.onTap != null;

    final resolvedBg = widget.backgroundColor ??
        (widget.elevated ? c.surfaceElevated : c.surface);
    final resolvedBorder = _focused
        ? c.brandPrimary
        : (widget.borderColor ??
              (_hovered && interactive ? c.borderStrong : c.divider));
    final effectiveBorderWidth = _focused ? 2.0 : widget.borderWidth;

    final shape = DesignRadii.smooth(widget.radius);
    final shadows = widget.elevated
        ? DesignElevation.md(isDark: c.isDark)
        : DesignElevation.sm(isDark: c.isDark);

    final inner = Padding(padding: widget.padding, child: widget.child);

    final card = Container(
      margin: widget.margin,
      decoration: DesignRadii.decoration(
        color: resolvedBg,
        radius: widget.radius,
        borderColor: resolvedBorder,
        borderWidth: effectiveBorderWidth,
        shadows: shadows,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: shape,
        clipBehavior: Clip.antiAlias,
        child: interactive
            ? InkWell(
                borderRadius: shape,
                hoverColor: c.interactiveHover,
                splashColor: c.interactivePressed,
                focusColor: c.interactiveHover,
                onHover: (v) {
                  if (_hovered != v) setState(() => _hovered = v);
                },
                onFocusChange: (v) {
                  if (_focused != v) setState(() => _focused = v);
                },
                onTap: widget.onTap,
                child: inner,
              )
            : inner,
      ),
    );

    if (!interactive && widget.semanticsLabel == null) {
      return card;
    }

    return Semantics(
      button: interactive,
      label: widget.semanticsLabel,
      child: interactive
          ? MouseRegion(cursor: SystemMouseCursors.click, child: card)
          : card,
    );
  }
}
