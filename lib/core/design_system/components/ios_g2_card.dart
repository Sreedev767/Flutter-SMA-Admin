import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/material.dart';
import '../foundation/colors/app_colors.dart';
import '../foundation/shapes/app_shapes.dart';

/// Solid High-Contrast Apple HIG iOS G2 Squircle Card (Zero Glassmorphism).
class IosG2Card extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double cornerRadius;
  final Color? backgroundColor;
  final Gradient? gradient;
  final Color? borderColor;
  final double borderWidth;
  final bool elevated;
  final VoidCallback? onTap;

  const IosG2Card({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.cornerRadius = AppShapes.cardRadius,
    this.backgroundColor,
    this.gradient,
    this.borderColor,
    this.borderWidth = 1.0,
    this.elevated = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolvedBg =
        backgroundColor ??
        (isDark
            ? (elevated ? AppColors.darkElevatedSurface : AppColors.darkSurface)
            : AppColors.lightSurface);
    final resolvedBorder =
        borderColor ??
        (isDark ? AppColors.darkSeparator : AppColors.lightGroupedSeparator);

    final smoothRadius = AppShapes.smoothRadius(cornerRadius);
    final shape = SmoothRectangleBorder(
      borderRadius: smoothRadius,
      side: BorderSide(color: resolvedBorder, width: borderWidth),
    );

    final shadows = isDark
        ? null
        : <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: elevated ? 0.06 : 0.03),
              blurRadius: elevated ? 16 : 8,
              offset: const Offset(0, 2),
            ),
          ];

    final cardBody = Container(
      margin: margin,
      decoration: ShapeDecoration(
        color: gradient == null ? resolvedBg : null,
        gradient: gradient,
        shape: shape,
        shadows: shadows,
      ),
      child: Material(
        type: MaterialType.transparency,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                customBorder: shape,
                child: Padding(padding: padding, child: child),
              )
            : Padding(padding: padding, child: child),
      ),
    );

    return cardBody;
  }
}
