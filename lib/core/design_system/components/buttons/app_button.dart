import 'package:flutter/material.dart';
import '../../foundation/radius/radius_tokens.dart';
import '../../foundation/sizing/sizing_tokens.dart';
import '../../theme/app_theme_extension.dart';

enum AppButtonVariant { primary, secondary, outlined, text }

/// Universal Theme-Driven Enterprise AppButton Component.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final double? width;
  final double height;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.width,
    this.height = AppSizing.buttonHeightMd,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;
    final isEnabled = onPressed != null && !isLoading;

    Widget child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                variant == AppButtonVariant.primary ? Colors.white : colors.brandPrimary,
              ),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: textTheme.labelLarge?.copyWith(
                  color: !isEnabled
                      ? (variant == AppButtonVariant.primary ? Colors.white : colors.textDisabled)
                      : (variant == AppButtonVariant.primary
                          ? Colors.white
                          : colors.textPrimary),
                ),
              ),
            ],
          );

    final style = ElevatedButton.styleFrom(
      minimumSize: Size(width ?? AppSizing.minTouchTarget, height),
      backgroundColor: variant == AppButtonVariant.primary
          ? colors.brandPrimary
          : (variant == AppButtonVariant.secondary ? colors.surfaceContainer : Colors.transparent),
      foregroundColor: variant == AppButtonVariant.primary ? Colors.white : colors.textPrimary,
      disabledBackgroundColor: variant == AppButtonVariant.primary ? colors.interactiveDisabled : Colors.transparent,
      elevation: 0,
      side: variant == AppButtonVariant.outlined ? BorderSide(color: colors.textPrimary, width: 1) : BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.borderSm),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    );

    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: style,
        child: child,
      ),
    );
  }
}
