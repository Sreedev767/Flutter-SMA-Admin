import 'package:flutter/material.dart';
import '../theme/app_theme_extension.dart';

/// Reusable Enterprise Page Scaffold Layout Primitive.
class PageScaffold extends StatelessWidget {
  final Widget? header;
  final Widget body;
  final Widget? footer;
  final Widget? floatingActionButton;
  final bool useSafeArea;

  const PageScaffold({
    super.key,
    this.header,
    required this.body,
    this.footer,
    this.floatingActionButton,
    this.useSafeArea = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;

    Widget content = Column(
      children: [
        if (header != null) ...[header!],
        Expanded(child: body),
        if (footer != null) ...[footer!],
      ],
    );

    if (useSafeArea) {
      content = SafeArea(child: content);
    }

    return Scaffold(
      backgroundColor: colors.background,
      body: content,
      floatingActionButton: floatingActionButton,
    );
  }
}
