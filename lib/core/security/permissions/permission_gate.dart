import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design_system/components/ios_premium_lock_banner.dart';
import 'permissions_provider.dart';
import 'user_permissions_model.dart';

/// Declarative RBAC & Subscription gate widget.
///
/// Checks live [permissionsProvider] state for [menuKey] / [action] and/or
/// sensitive [capability] locks (`PREMIUM_PLAN_REQUIRED`, `OWNER_ONLY_CAPABILITY`,
/// `PERMISSION_DENIED`).
class PermissionGate extends ConsumerWidget {
  final String? menuKey;
  final PermissionActionType action;
  final String? capability;
  final Widget child;
  final Widget? lockedFallback;
  final Widget? loadingFallback;
  final VoidCallback? onUpgradeTap;
  final bool hideWhenLocked;

  const PermissionGate({
    super.key,
    this.menuKey,
    this.action = PermissionActionType.view,
    this.capability,
    required this.child,
    this.lockedFallback,
    this.loadingFallback,
    this.onUpgradeTap,
    this.hideWhenLocked = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permissionsAsync = ref.watch(permissionsProvider);

    return permissionsAsync.when(
      loading: () => loadingFallback ?? const SizedBox.shrink(),
      error: (_, _) => hideWhenLocked
          ? const SizedBox.shrink()
          : lockedFallback ??
                const IosPremiumLockBanner(
                  title: 'Permissions Unavailable',
                  message:
                      'Unable to verify access permissions right now. Pull to refresh and try again.',
                  errorCode: 'PERMISSION_DENIED',
                ),
      data: (summary) {
        if (summary == null) {
          return const SizedBox.shrink();
        }

        if (capability != null && capability!.isNotEmpty) {
          final lock = summary.findLockForCapability(capability!);
          // Backend includes staff-delegation ceiling hints in `lockedCapabilities`
          // for Owners on non-premium plans; those restrict delegating to staff,
          // NOT the Owner's own access to Owner Analytics.
          final isStaffDelegationHintOnly =
              summary.isOwner &&
              lock != null &&
              (lock.errorCode == 'PREMIUM_PLAN_REQUIRED_FOR_STAFF_DELEGATION' ||
                  capability!.trim().toUpperCase() == 'OWNER_ANALYTICS');
          if (lock != null && !isStaffDelegationHintOnly) {
            if (hideWhenLocked) return const SizedBox.shrink();
            return lockedFallback ??
                IosPremiumLockBanner(
                  title: _titleForErrorCode(lock.errorCode),
                  message: lock.reason,
                  errorCode: lock.errorCode,
                  requiredFeature: lock.requiredFeature,
                  onUpgrade: onUpgradeTap,
                );
          }
        }

        if (menuKey != null &&
            menuKey!.isNotEmpty &&
            !summary.hasMenuPermission(menuKey!, action: action)) {
          if (hideWhenLocked) return const SizedBox.shrink();
          return lockedFallback ??
              const IosPremiumLockBanner(
                title: 'Access Restricted',
                message:
                    'Your assigned role does not include permission for this action. Contact the property owner to update your access.',
                errorCode: 'PERMISSION_DENIED',
              );
        }

        return child;
      },
    );
  }

  String _titleForErrorCode(String errorCode) {
    return switch (errorCode) {
      'PREMIUM_PLAN_REQUIRED' => 'Premium Plan Required',
      'OWNER_ONLY_CAPABILITY' => 'Property Owner Only',
      _ => 'Access Restricted',
    };
  }
}
