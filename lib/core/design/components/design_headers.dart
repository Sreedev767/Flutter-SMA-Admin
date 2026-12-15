import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../theme/design_theme_extension.dart';
import '../tokens/design_spacing.dart';

/// Canonical Header #1 (`DS-05`): Top-Level Hub Header.
///
/// Sticky, left-aligned `24sp w700` (`titleLarge`) header used by primary
/// tab hubs (Bookings, Finance, Ops, Notifications, Account). Replaces custom
/// inline header `Container`s and non-sticky `Row` headers.
class TopLevelHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final Widget? bottom;
  final bool showDivider;

  const TopLevelHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.bottom,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final gutter = DesignSpacing.pageGutter(MediaQuery.sizeOf(context).width);

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: showDivider
            ? Border(bottom: BorderSide(color: c.divider, width: 1))
            : null,
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                gutter,
                DesignSpacing.s12,
                gutter,
                DesignSpacing.s12,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: DesignSpacing.s12),
                  ],
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.titleLarge.copyWith(color: c.textPrimary),
                          ),
                          if (subtitle != null && subtitle!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              subtitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.caption.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (actions.isNotEmpty) ...[
                    const SizedBox(width: DesignSpacing.s8),
                    Row(mainAxisSize: MainAxisSize.min, children: actions),
                  ],
                ],
              ),
            ),
            ?bottom,
          ],
        ),
      ),
    );
  }
}

/// Canonical Header #2 (`DS-05`, `BUG-16`): Drill-Down Screen Header.
///
/// Centered `18sp w700` (`title`) header with a guaranteed `>= 48dp` safe back
/// button that checks `canPop()` before popping (falling back cleanly to
/// [fallbackRoute] on direct Web URL refresh). Replaces `IosMinimalAppBar`,
/// `PageHeader`, and raw Material `AppBar`.
class DrillDownHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final bool showBack;
  final VoidCallback? onBack;
  final String fallbackRoute;
  final List<Widget> actions;
  final bool showDivider;

  const DrillDownHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack = true,
    this.onBack,
    this.fallbackRoute = '/dashboard',
    this.actions = const [],
    this.showDivider = true,
  });

  @override
  Size get preferredSize => Size.fromHeight(
    subtitle != null && subtitle!.isNotEmpty ? 68 : 60,
  );

  void _handleSafeBack(BuildContext context) {
    HapticFeedback.lightImpact();
    if (onBack != null) {
      onBack!();
      return;
    }
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      if (router.canPop()) {
        router.pop();
      } else {
        router.go(fallbackRoute);
      }
      return;
    }
    final nav = Navigator.maybeOf(context);
    if (nav != null && nav.canPop()) {
      nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: showDivider
            ? Border(bottom: BorderSide(color: c.divider, width: 1))
            : null,
      ),
      child: SafeArea(
        bottom: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignSpacing.s8,
              vertical: DesignSpacing.s4,
            ),
            child: Row(
              children: [
                if (showBack)
                  Semantics(
                    button: true,
                    label: 'Back',
                    child: IconButton(
                      key: const Key('drill_down_back_btn'),
                      tooltip: 'Back',
                      constraints: const BoxConstraints(
                        minWidth: DesignSpacing.minTouchTarget,
                        minHeight: DesignSpacing.minTouchTarget,
                      ),
                      onPressed: () => _handleSafeBack(context),
                      icon: Icon(
                        CupertinoIcons.back,
                        size: 22,
                        color: c.textPrimary,
                      ),
                    ),
                  )
                else
                  const SizedBox(width: DesignSpacing.minTouchTarget),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: t.title.copyWith(color: c.textPrimary),
                        ),
                        if (subtitle != null && subtitle!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: t.caption.copyWith(color: c.textSecondary),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (actions.isNotEmpty)
                  Row(mainAxisSize: MainAxisSize.min, children: actions)
                else
                  const SizedBox(width: DesignSpacing.minTouchTarget),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
