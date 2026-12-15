import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/design_theme_extension.dart';
import '../tokens/design_elevation.dart';
import '../tokens/design_radii.dart';
import '../tokens/design_spacing.dart';

/// Canonical Keyboard-Safe Bottom Sheet Scaffold with drag handle, sticky
/// header, scrollable content body, and optional sticky CTA footer.
///
/// Replaces `IosG2BottomSheet` and ad-hoc `showModalBottomSheet` wrappers.
class BottomSheetScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget body;
  final Widget? footer;
  final bool showCloseButton;
  final VoidCallback? onClose;
  final double maxHeightFactor;
  final bool expandToMaxHeight;
  final bool scrollable;
  final EdgeInsetsGeometry bodyPadding;

  const BottomSheetScaffold({
    super.key,
    required this.title,
    required this.body,
    this.subtitle,
    this.leading,
    this.footer,
    this.showCloseButton = true,
    this.onClose,
    this.maxHeightFactor = 0.90,
    this.expandToMaxHeight = false,
    this.scrollable = true,
    this.bodyPadding = const EdgeInsets.fromLTRB(
      DesignSpacing.s16,
      DesignSpacing.s12,
      DesignSpacing.s16,
      DesignSpacing.s16,
    ),
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: DesignSpacing.maxFormWidth,
              maxHeight: screenHeight * maxHeightFactor,
            ),
            child: Container(
              height: expandToMaxHeight ? screenHeight * maxHeightFactor : null,
              decoration: ShapeDecoration(
                color: c.surface,
                shape: DesignRadii.sheetShape(
                  side: BorderSide(color: c.divider, width: 1),
                ),
                shadows: DesignElevation.floating(isDark: c.isDark),
              ),
              child: Column(
                mainAxisSize: expandToMaxHeight
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Drag handle
                  Padding(
                    padding: const EdgeInsets.only(
                      top: DesignSpacing.s12,
                      bottom: DesignSpacing.s8,
                    ),
                    child: Center(
                      child: Semantics(
                        label: 'Sheet drag handle',
                        child: Container(
                          key: const Key('bottom_sheet_drag_handle'),
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: c.borderStrong,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Sticky Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      DesignSpacing.s16,
                      DesignSpacing.s4,
                      DesignSpacing.s8,
                      DesignSpacing.s12,
                    ),
                    child: Row(
                      children: [
                        if (leading != null) ...[
                          leading!,
                          const SizedBox(width: DesignSpacing.s12),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: t.title.copyWith(color: c.textPrimary),
                              ),
                              if (subtitle != null && subtitle!.isNotEmpty) ...[
                                const SizedBox(height: DesignSpacing.s4),
                                Text(
                                  subtitle!,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.caption.copyWith(
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (showCloseButton)
                          Semantics(
                            button: true,
                            label: 'Close sheet',
                            child: IconButton(
                              key: const Key('bottom_sheet_close_btn'),
                              tooltip: 'Close',
                              constraints: const BoxConstraints(
                                minWidth: DesignSpacing.minTouchTarget,
                                minHeight: DesignSpacing.minTouchTarget,
                              ),
                              onPressed:
                                  onClose ?? () => Navigator.of(context).maybePop(),
                              icon: Icon(
                                CupertinoIcons.xmark,
                                size: 18,
                                color: c.textSecondary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Divider(height: 1, thickness: 1, color: c.divider),

                  // Scrollable / Flexible Body
                  Flexible(
                    fit: expandToMaxHeight ? FlexFit.tight : FlexFit.loose,
                    child: scrollable
                        ? SingleChildScrollView(
                            padding: bodyPadding,
                            child: body,
                          )
                        : Padding(padding: bodyPadding, child: body),
                  ),

                  // Sticky CTA Footer
                  if (footer != null) ...[
                    Divider(height: 1, thickness: 1, color: c.divider),
                    Container(
                      key: const Key('bottom_sheet_sticky_footer'),
                      padding: const EdgeInsets.all(DesignSpacing.s16),
                      color: c.surface,
                      child: footer!,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Presents a themed [BottomSheetScaffold] modally using DormIn tokens.
Future<T?> showDesignBottomSheet<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder bodyBuilder,
  String? subtitle,
  Widget? leading,
  WidgetBuilder? footerBuilder,
  bool isDismissible = true,
  bool enableDrag = true,
  bool scrollable = true,
  double maxHeightFactor = 0.90,
  bool expandToMaxHeight = false,
}) {
  final c = context.designColors;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    backgroundColor: Colors.transparent,
    barrierColor: c.scrim,
    builder: (sheetCtx) => BottomSheetScaffold(
      title: title,
      subtitle: subtitle,
      leading: leading,
      scrollable: scrollable,
      maxHeightFactor: maxHeightFactor,
      expandToMaxHeight: expandToMaxHeight,
      body: bodyBuilder(sheetCtx),
      footer: footerBuilder?.call(sheetCtx),
    ),
  );
}
