import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../application/providers/staff_providers.dart';
import '../../domain/entities/staff_member.dart';

/// Resolves a staff sub-route (`/staff/:staffId/*`) cleanly from either an
/// optional in-memory [initialStaff] hint or [staffByIdProvider] (`BUG-22`).
///
/// Eliminates the legacy dummy `StaffMember(mobile: '0000000000')` fallback on
/// Web page reloads and direct deep links.
class StaffRouteLoader extends ConsumerWidget {
  final int staffId;
  final StaffMember? initialStaff;
  final Widget Function(StaffMember staff) builder;

  const StaffRouteLoader({
    super.key,
    required this.staffId,
    this.initialStaff,
    required this.builder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (initialStaff != null &&
        initialStaff!.staffId > 0 &&
        initialStaff!.staffId == staffId) {
      return builder(initialStaff!);
    }

    if (staffId <= 0) {
      return _buildMessageScaffold(
        context,
        key: const Key('staff_route_not_found'),
        title: 'Staff Member Not Found',
        message: 'The requested staff link is invalid or incomplete.',
      );
    }

    final staffAsync = ref.watch(staffByIdProvider(staffId));
    return staffAsync.when(
      loading: () => const Scaffold(
        body: Center(
          child: CupertinoActivityIndicator(
            key: Key('staff_route_loading'),
            radius: 14,
          ),
        ),
      ),
      error: (_, _) => _buildMessageScaffold(
        context,
        key: const Key('staff_route_error'),
        title: 'Unable to Load Staff Member',
        message: 'Could not retrieve staff profile #$staffId right now.',
        onRetry: () => ref.invalidate(staffByIdProvider(staffId)),
      ),
      data: (staff) {
        if (staff == null) {
          return _buildMessageScaffold(
            context,
            key: const Key('staff_route_not_found'),
            title: 'Staff Member Not Found',
            message: 'Staff member #$staffId was not found in this property.',
          );
        }
        return builder(staff);
      },
    );
  }

  Widget _buildMessageScaffold(
    BuildContext context, {
    required Key key,
    required String title,
    required String message,
    VoidCallback? onRetry,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final primary = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Scaffold(
      key: key,
      backgroundColor: bg,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: IosG2Card(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    CupertinoIcons.person_crop_circle_badge_xmark,
                    size: 38,
                    color: AppColors.appleRed,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.4,
                      color: secondary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (onRetry != null) ...[
                    IosG2Button(
                      label: 'Retry',
                      leadingIcon: CupertinoIcons.refresh,
                      onPressed: onRetry,
                    ),
                    const SizedBox(height: 10),
                  ],
                  IosG2Button(
                    label: 'Back to Staff Directory',
                    variant: IosG2ButtonVariant.secondary,
                    onPressed: () => context.go('/staff'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
