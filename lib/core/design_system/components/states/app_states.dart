import 'package:flutter/material.dart';
import '../../foundation/radius/radius_tokens.dart';
import '../../theme/app_theme_extension.dart';
import '../buttons/app_button.dart';

/// Centralized Reusable AppEmptyState Component.
class AppEmptyState extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback? onActionTap;
  final VoidCallback? onRetry;
  final String actionLabel;

  const AppEmptyState({
    super.key,
    this.title = 'No Data Found',
    this.description = 'There are no records matching your criteria.',
    this.icon = Icons.inbox_outlined,
    this.onActionTap,
    this.onRetry,
    this.actionLabel = 'Refresh',
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;
    final callback = onRetry ?? onActionTap;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 36, color: colors.textMuted),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: textTheme.headlineSmall?.copyWith(color: colors.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              description,
              style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
              textAlign: TextAlign.center,
            ),
            if (callback != null) ...[
              const SizedBox(height: 16),
              AppButton(
                label: actionLabel,
                onPressed: callback,
                variant: AppButtonVariant.outlined,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Centralized Reusable AppErrorState Component.
class AppErrorState extends StatelessWidget {
  final String errorMessage;
  final VoidCallback? onRetry;

  const AppErrorState({
    super.key,
    required this.errorMessage,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.dangerContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.error_outline_rounded, size: 36, color: colors.danger),
            ),
            const SizedBox(height: 16),
            Text(
              'Something Went Wrong',
              style: textTheme.headlineSmall?.copyWith(color: colors.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              errorMessage,
              style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              AppButton(
                label: 'Retry',
                onPressed: onRetry,
                variant: AppButtonVariant.primary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Centralized Reusable AppSkeletonLoader Component.
class AppSkeletonLoader extends StatelessWidget {
  final int itemCount;

  const AppSkeletonLoader({
    super.key,
    this.itemCount = 4,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;

    return ListView.separated(
      itemCount: itemCount,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, _) => Container(
        height: 80,
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          borderRadius: AppRadius.borderLg,
        ),
      ),
    );
  }
}
