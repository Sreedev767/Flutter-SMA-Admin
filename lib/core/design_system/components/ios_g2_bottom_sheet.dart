import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../foundation/colors/app_colors.dart';
import '../foundation/shapes/app_shapes.dart';

/// Displays an Apple HIG solid-surface iOS G2 Squircle modal bottom sheet (28px top corners).
/// Set [heightFactor] (e.g. `0.90`) to open at a fixed percentage of screen height.
Future<T?> showIosG2BottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
  String? subtitle,
  Widget? leading,
  double? heightFactor,
  bool isScrollControlled = true,
  bool useSafeArea = true,
  bool isDismissible = true,
  bool enableDrag = true,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final bg = isDark ? AppColors.darkSurface : AppColors.lightSurface;
  final divider = isDark
      ? AppColors.darkSeparator
      : AppColors.lightGroupedSeparator;

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    backgroundColor: bg,
    elevation: 0,
    shape: AppShapes.sheet(side: BorderSide(color: divider, width: 0.75)),
    builder: (sheetContext) {
      final sheet = IosG2BottomSheet(
        title: title,
        subtitle: subtitle,
        leading: leading,
        expandBody: heightFactor != null,
        child: builder(sheetContext),
      );
      if (heightFactor != null) {
        return FractionallySizedBox(
          heightFactor: heightFactor.clamp(0.3, 0.96),
          child: sheet,
        );
      }
      return sheet;
    },
  );
}

class IosG2BottomSheet extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final Widget? leading;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool expandBody;

  const IosG2BottomSheet({
    super.key,
    this.title,
    this.subtitle,
    this.leading,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 24),
    this.expandBody = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final subColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final handleColor = isDark
        ? const Color(0xFF48484A)
        : const Color(0xFFD1D1D6);

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: expandBody ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            Center(
              child: Container(
                width: 38,
                height: 4.5,
                decoration: BoxDecoration(
                  color: handleColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            if (title != null) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 14, 8),
                child: Row(
                  children: [
                    if (leading != null) ...[
                      leading!,
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.35,
                              color: titleColor,
                            ),
                          ),
                          if (subtitle != null && subtitle!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              subtitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: subColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: Icon(
                        CupertinoIcons.xmark_circle_fill,
                        color: subColor.withValues(alpha: 0.7),
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (expandBody)
              Expanded(
                child: Padding(padding: padding, child: child),
              )
            else
              Flexible(
                child: Padding(padding: padding, child: child),
              ),
          ],
        ),
      ),
    );
  }
}
