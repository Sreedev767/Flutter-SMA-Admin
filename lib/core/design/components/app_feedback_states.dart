import 'package:flutter/cupertino.dart';

import '../theme/design_theme_extension.dart';
import '../tokens/design_motion.dart';
import '../tokens/design_radii.dart';
import '../tokens/design_spacing.dart';
import 'app_button.dart';
import 'app_card.dart';

/// Canonical Empty State placeholder for lists, boards, and reports.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? actionIcon;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return Semantics(
      container: true,
      label: '$title. $message',
      child: Center(
        child: AppCard(
          padding: const EdgeInsets.all(DesignSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: DesignRadii.decoration(
                  color: c.surfaceSecondary,
                  radius: DesignRadii.tile,
                  borderColor: c.divider,
                ),
                child: Icon(icon, size: 28, color: c.textTertiary),
              ),
              const SizedBox(height: DesignSpacing.s16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: t.titleSmall.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: DesignSpacing.s8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: t.body.copyWith(color: c.textSecondary),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: DesignSpacing.s16),
                AppButton(
                  label: actionLabel!,
                  leadingIcon: actionIcon,
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Canonical Error State with built-in Retry CTA and loading feedback.
class ErrorState extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;
  final bool isRetrying;
  final IconData icon;

  const ErrorState({
    super.key,
    this.title = 'Something went wrong',
    required this.message,
    this.onRetry,
    this.retryLabel = 'Try Again',
    this.isRetrying = false,
    this.icon = CupertinoIcons.exclamationmark_triangle_fill,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return Semantics(
      liveRegion: true,
      container: true,
      label: '$title. $message',
      child: Center(
        child: AppCard(
          borderColor: c.danger.border,
          padding: const EdgeInsets.all(DesignSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: DesignRadii.decoration(
                  color: c.danger.background,
                  radius: DesignRadii.tile,
                  borderColor: c.danger.border,
                ),
                child: Icon(icon, size: 28, color: c.danger.accent),
              ),
              const SizedBox(height: DesignSpacing.s16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: t.titleSmall.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: DesignSpacing.s8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: t.body.copyWith(color: c.textSecondary),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: DesignSpacing.s16),
                AppButton(
                  label: retryLabel,
                  leadingIcon: CupertinoIcons.refresh,
                  variant: AppButtonVariant.secondary,
                  isLoading: isRetrying,
                  onPressed: onRetry,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Canonical Offline State card with optional retry trigger.
class OfflineState extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const OfflineState({
    super.key,
    this.title = 'You are offline',
    this.message =
        'Reconnect to the internet to load live property updates. Queued actions will sync automatically.',
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: CupertinoIcons.wifi_slash,
      title: title,
      message: message,
      actionLabel: onRetry != null ? 'Retry Connection' : null,
      actionIcon: CupertinoIcons.refresh,
      onAction: onRetry,
    );
  }
}

/// Canonical Fail-Closed Permission-Denied State card.
class PermissionDeniedState extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const PermissionDeniedState({
    super.key,
    this.title = 'Access Restricted',
    this.message =
        'You do not have permission to view this section. Contact your property owner if you need access.',
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return Semantics(
      container: true,
      label: '$title. $message',
      child: Center(
        child: AppCard(
          borderColor: c.warning.border,
          padding: const EdgeInsets.all(DesignSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: DesignRadii.decoration(
                  color: c.warning.background,
                  radius: DesignRadii.tile,
                  borderColor: c.warning.border,
                ),
                child: Icon(
                  CupertinoIcons.lock_fill,
                  size: 26,
                  color: c.warning.foreground,
                ),
              ),
              const SizedBox(height: DesignSpacing.s16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: t.titleSmall.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: DesignSpacing.s8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: t.body.copyWith(color: c.textSecondary),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: DesignSpacing.s16),
                AppButton(
                  label: 'Refresh Permissions',
                  leadingIcon: CupertinoIcons.refresh,
                  variant: AppButtonVariant.secondary,
                  onPressed: onRetry,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Reduced-motion-safe Skeleton Loader primitives (`SkeletonLoader`,
/// `SkeletonLoader.card`, `SkeletonLoader.list`).
class SkeletonLoader extends StatefulWidget {
  final double? width;
  final double height;
  final double radius;
  final int lines;
  final bool isCard;

  const SkeletonLoader({
    super.key,
    this.width,
    this.height = 16,
    this.radius = DesignRadii.chip,
  }) : lines = 1,
       isCard = false;

  const SkeletonLoader.card({
    super.key,
    this.lines = 3,
    this.radius = DesignRadii.card,
  }) : width = double.infinity,
       height = 14,
       isCard = true;

  @override
  State<SkeletonLoader> createState() => _SkeletonLoaderState();
}

class _SkeletonLoaderState extends State<SkeletonLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: DesignMotion.skeletonPulse,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    return Semantics(
      label: 'Loading content',
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final pulseColor = Color.lerp(
            c.surfaceSecondary,
            c.divider,
            _controller.value,
          )!;

          if (!widget.isCard) {
            return Container(
              width: widget.width,
              height: widget.height,
              decoration: DesignRadii.decoration(
                color: pulseColor,
                radius: widget.radius,
              ),
            );
          }

          return AppCard(
            radius: widget.radius,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(widget.lines, (index) {
                final isFirst = index == 0;
                final isLast = index == widget.lines - 1;
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: isLast ? 0 : DesignSpacing.s12,
                  ),
                  child: FractionallySizedBox(
                    widthFactor: isFirst
                        ? 0.55
                        : isLast
                        ? 0.7
                        : 1.0,
                    child: Container(
                      height: isFirst ? 18 : widget.height,
                      decoration: DesignRadii.decoration(
                        color: pulseColor,
                        radius: DesignRadii.chip,
                      ),
                    ),
                  ),
                );
              }),
            ),
          );
        },
      ),
    );
  }
}
