import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design_system/components/ios_premium_lock_banner.dart';
import 'permissions_provider.dart';
import 'user_permissions_model.dart';

enum _GateOutcome { loading, error, empty, lockedCapability, lockedMenu, allow }

@immutable
class _PermissionGateDecision {
  final _GateOutcome outcome;
  final String? errorCode;
  final String? reason;
  final String? requiredFeature;

  const _PermissionGateDecision(
    this.outcome, {
    this.errorCode,
    this.reason,
    this.requiredFeature,
  });

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is _PermissionGateDecision &&
            other.outcome == outcome &&
            other.errorCode == errorCode &&
            other.reason == reason &&
            other.requiredFeature == requiredFeature);
  }

  @override
  int get hashCode => Object.hash(outcome, errorCode, reason, requiredFeature);
}

/// Declarative RBAC & Subscription gate widget.
///
/// Uses granular `permissionsProvider.select(...)` (`P1-4`) so each gate only
/// rebuilds when its own `(menuKey, action, capability)` decision changes.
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

  _PermissionGateDecision _evaluate(
    AsyncValue<UserPermissionsSummary?> permissionsAsync,
  ) {
    return permissionsAsync.when(
      loading: () => const _PermissionGateDecision(_GateOutcome.loading),
      error: (_, _) => const _PermissionGateDecision(_GateOutcome.error),
      data: (summary) {
        if (summary == null) {
          return const _PermissionGateDecision(_GateOutcome.empty);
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
            return _PermissionGateDecision(
              _GateOutcome.lockedCapability,
              errorCode: lock.errorCode,
              reason: lock.reason,
              requiredFeature: lock.requiredFeature,
            );
          }
        }

        if (menuKey != null &&
            menuKey!.isNotEmpty &&
            !summary.hasMenuPermission(menuKey!, action: action)) {
          return const _PermissionGateDecision(_GateOutcome.lockedMenu);
        }

        return const _PermissionGateDecision(_GateOutcome.allow);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final decision = ref.watch(permissionsProvider.select(_evaluate));

    return switch (decision.outcome) {
      _GateOutcome.loading => loadingFallback ?? const SizedBox.shrink(),
      _GateOutcome.empty => const SizedBox.shrink(),
      _GateOutcome.error => hideWhenLocked
          ? const SizedBox.shrink()
          : lockedFallback ??
                const IosPremiumLockBanner(
                  title: 'Permissions Unavailable',
                  message:
                      'Unable to verify access permissions right now. Pull to refresh and try again.',
                  errorCode: 'PERMISSION_DENIED',
                ),
      _GateOutcome.lockedCapability => hideWhenLocked
          ? const SizedBox.shrink()
          : lockedFallback ??
                IosPremiumLockBanner(
                  title: _titleForErrorCode(decision.errorCode ?? ''),
                  message: decision.reason ?? '',
                  errorCode: decision.errorCode ?? 'PERMISSION_DENIED',
                  requiredFeature: decision.requiredFeature,
                  onUpgrade: onUpgradeTap,
                ),
      _GateOutcome.lockedMenu => hideWhenLocked
          ? const SizedBox.shrink()
          : lockedFallback ??
                const IosPremiumLockBanner(
                  title: 'Access Restricted',
                  message:
                      'Your assigned role does not include permission for this action. Contact the property owner to update your access.',
                  errorCode: 'PERMISSION_DENIED',
                ),
      _GateOutcome.allow => child,
    };
  }

  String _titleForErrorCode(String errorCode) {
    return switch (errorCode) {
      'PREMIUM_PLAN_REQUIRED' => 'Premium Plan Required',
      'OWNER_ONLY_CAPABILITY' => 'Property Owner Only',
      _ => 'Access Restricted',
    };
  }
}
