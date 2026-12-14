import 'package:flutter/material.dart';

import '../tokens/design_spacing.dart';

/// Canonical Desktop/Web Layout Width Wrapper (`DS-06`).
///
/// Enforces consistent centered maximum widths across wide viewports while
/// applying responsive horizontal page gutters (`16dp` mobile / `24dp` desktop):
/// - [MaxWidthContainer.form] (`640px`): Auth, Settings, Profile, Account, Forms
/// - [MaxWidthContainer.data] (`1040px`): Dashboards, Boards, Lists, Ledgers, Reports
class MaxWidthContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final bool applyHorizontalGutter;
  final EdgeInsetsGeometry? padding;

  const MaxWidthContainer({
    super.key,
    required this.child,
    this.maxWidth = DesignSpacing.maxDataWidth,
    this.applyHorizontalGutter = true,
    this.padding,
  });

  /// Form / Settings / Single-column workflow width (`640px`).
  const MaxWidthContainer.form({
    super.key,
    required this.child,
    this.applyHorizontalGutter = true,
    this.padding,
  }) : maxWidth = DesignSpacing.maxFormWidth;

  /// Dashboard / Board / Ledger / Table width (`1040px`).
  const MaxWidthContainer.data({
    super.key,
    required this.child,
    this.applyHorizontalGutter = true,
    this.padding,
  }) : maxWidth = DesignSpacing.maxDataWidth;

  @override
  Widget build(BuildContext context) {
    final gutter = DesignSpacing.pageGutter(MediaQuery.sizeOf(context).width);
    final resolvedPadding = padding ??
        (applyHorizontalGutter
            ? EdgeInsets.symmetric(horizontal: gutter)
            : EdgeInsets.zero);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: resolvedPadding, child: child),
      ),
    );
  }
}
