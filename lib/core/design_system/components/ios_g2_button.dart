import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../foundation/colors/app_colors.dart';
import '../foundation/shapes/app_shapes.dart';

enum IosG2ButtonVariant { primary, secondary, destructive, ghost }

/// Apple HIG iOS G2 Squircle Action Button with DormIn Rose gradient primary variant,
/// tactile press-scale spring animation, and `HapticFeedback.lightImpact()`.
class IosG2Button extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IosG2ButtonVariant variant;
  final IconData? leadingIcon;
  final bool isLoading;
  final bool expand;
  final double height;
  final EdgeInsetsGeometry padding;

  const IosG2Button({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = IosG2ButtonVariant.primary,
    this.leadingIcon,
    this.isLoading = false,
    this.expand = true,
    this.height = 52,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
  });

  @override
  State<IosG2Button> createState() => _IosG2ButtonState();
}

class _IosG2ButtonState extends State<IosG2Button> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed != value) {
      setState(() => _isPressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bool isEnabled = widget.onPressed != null && !widget.isLoading;
    final shape = AppShapes.button(side: _borderSide(isDark, isEnabled));

    final decoration = ShapeDecoration(
      gradient: widget.variant == IosG2ButtonVariant.primary && isEnabled
          ? AppColors.brandRoseGradient
          : null,
      color: _backgroundColor(isDark, isEnabled),
      shape: shape,
    );

    final fgColor = _foregroundColor(isDark, isEnabled);

    return AnimatedScale(
      scale: (_isPressed && isEnabled) ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      child: SizedBox(
        width: widget.expand ? double.infinity : null,
        height: widget.height,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 160),
          opacity: isEnabled ? 1.0 : 0.55,
          child: DecoratedBox(
            decoration: decoration,
            child: Material(
              type: MaterialType.transparency,
              shape: shape,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                customBorder: shape,
                onHighlightChanged: (highlighted) {
                  if (isEnabled) _setPressed(highlighted);
                },
                onTap: isEnabled
                    ? () {
                        HapticFeedback.lightImpact();
                        widget.onPressed?.call();
                      }
                    : null,
                child: Padding(
                  padding: widget.padding,
                  child: Row(
                    mainAxisSize: widget.expand
                        ? MainAxisSize.max
                        : MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.isLoading)
                        CupertinoActivityIndicator(
                          color: fgColor,
                          radius: 10,
                        )
                      else ...[
                        if (widget.leadingIcon != null) ...[
                          Icon(widget.leadingIcon, size: 18, color: fgColor),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            widget.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.2,
                              color: fgColor,
                            ),
                          ),
                        ),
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
  }

  BorderSide _borderSide(bool isDark, bool isEnabled) {
    if (widget.variant == IosG2ButtonVariant.secondary) {
      return BorderSide(
        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        width: 1,
      );
    }
    return BorderSide.none;
  }

  Color? _backgroundColor(bool isDark, bool isEnabled) {
    return switch (widget.variant) {
      IosG2ButtonVariant.primary => isEnabled
          ? null
          : (isDark ? AppColors.darkTertiarySurface : const Color(0xFFD1D1D6)),
      IosG2ButtonVariant.secondary =>
        isDark ? AppColors.darkElevatedSurface : AppColors.lightSurface,
      IosG2ButtonVariant.destructive =>
        isDark ? AppColors.appleRedDark : AppColors.appleRed,
      IosG2ButtonVariant.ghost => Colors.transparent,
    };
  }

  Color _foregroundColor(bool isDark, bool isEnabled) {
    return switch (widget.variant) {
      IosG2ButtonVariant.primary => Colors.white,
      IosG2ButtonVariant.destructive => Colors.white,
      IosG2ButtonVariant.secondary =>
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
      IosG2ButtonVariant.ghost => AppColors.brandRose,
    };
  }
}
