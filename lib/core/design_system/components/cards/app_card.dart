import 'package:flutter/material.dart';
import '../../foundation/radius/radius_tokens.dart';
import '../../theme/app_theme_extension.dart';

enum AppCardVariant { flat, elevated, outlined, glass }

/// Universal Enterprise AppCard Primitive.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final AppCardVariant variant;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.variant = AppCardVariant.flat,
    this.onTap,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final appTheme = context.appTheme;
    final colors = context.semanticColors;

    Color backgroundColor;
    BoxBorder? border;

    switch (variant) {
      case AppCardVariant.flat:
        backgroundColor = colors.surface;
        border = Border.all(color: colors.border);
        break;
      case AppCardVariant.elevated:
        backgroundColor = colors.surfaceElevated;
        border = Border.all(color: colors.border);
        break;
      case AppCardVariant.outlined:
        backgroundColor = colors.surface;
        border = Border.all(color: colors.brandPrimary, width: 1.5);
        break;
      case AppCardVariant.glass:
        backgroundColor = appTheme.glassFill;
        border = Border.all(color: appTheme.glassBorder);
        break;
    }

    Widget container = Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadius.borderLg,
        border: border,
      ),
      child: child,
    );

    if (onTap != null) {
      container = InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderLg,
        child: container,
      );
    }

    return container;
  }
}
