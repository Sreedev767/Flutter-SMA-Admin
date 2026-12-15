import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/domain/policies/permission_policy.dart';
import '../../../../core/design/design.dart';
import '../../../../core/design_system/design_system.dart' show Property3DThumb;
import '../../../../core/router/safe_navigation.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/security/subscription/property_subscription_provider.dart';
import '../../../../core/security/subscription/subscription_quota_card.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../../dashboard/application/dashboard_notifier.dart';
import '../../../dashboard/presentation/widgets/navigation/floating_bottom_nav.dart';
import '../../../rooms/application/rooms_notifier.dart';
import '../../application/account_notifier.dart';
import '../../application/account_state.dart';

/// Streamlined Account & Workspace Setup Hub (`/account`, `IA-03`).
///
/// Strictly scoped to:
/// 1. Profile (`/edit-profile`)
/// 2. Subscription (opens live Plan Comparison & Upgrade sheet)
/// 3. Properties (`/properties` -> each property card has "Manage Rooms & Beds")
/// 4. Staff (`/staff`, reachable by Owner, Admin, and Manager with `assets.staffs`)
/// 5. Settings (`/settings`)
/// 6. Legal (Terms of Service, Privacy Policy & About DormIn)
/// 7. Sign Out
class AccountPage extends ConsumerWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountState = ref.watch(accountNotifierProvider);
    final authNotifier = ref.read(authNotifierProvider.notifier);
    final authUser = ref.watch(authNotifierProvider).user;
    final permissionsAsync = ref.watch(permissionsProvider);
    final permissions = permissionsAsync.valueOrNull;
    final subscriptionSnapshot = ref
        .watch(propertySubscriptionProvider)
        .valueOrNull;
    final roomsState = ref.watch(roomsNotifierProvider);
    final dashboardRole = ref.watch(
      dashboardNotifierProvider.select((s) => s.workspaceContext.role),
    );
    final activeRole = resolveUserRole(authUser, fallback: dashboardRole);

    final isOwner = permissions?.isOwner ?? false;
    final canViewProperties =
        permissions != null &&
        (isOwner || permissions.hasMenuPermission('settings.properties'));
    final canAccessStaff =
        permissions != null &&
        PermissionPolicy.canAccessStaffDirectory(activeRole) &&
        (isOwner || permissions.hasMenuPermission('assets.staffs'));

    final activeProp = ref.watch(activePropertyProvider);
    final activeSubType = ref.watch(activePropertySubTypeProvider);

    final c = context.designColors;
    final t = context.designText;

    final info = accountState.accountInfo;
    // DS-08: Guard against whitespace-only names so initial extraction never throws.
    final trimmedInfoName = info.fullName.trim();
    final trimmedAuthName = authUser.fullName.trim();
    final trimmedAuthEmail = authUser.email.trim();
    final displayName = trimmedInfoName.isNotEmpty
        ? trimmedInfoName
        : (trimmedAuthName.isNotEmpty
              ? trimmedAuthName
              : (trimmedAuthEmail.isNotEmpty
                    ? trimmedAuthEmail.split('@').first
                    : 'DormIn User'));
    final displayEmail = info.email.trim().isNotEmpty
        ? info.email.trim()
        : trimmedAuthEmail;
    final userRole = info.role.trim().isNotEmpty
        ? info.role.trim()
        : (authUser.role.trim().isNotEmpty
              ? authUser.role.trim()
              : (isOwner ? 'Property Owner' : 'Staff'));
    final avatarInitials = trimmedInfoName.isNotEmpty
        ? info.initials
        : (displayName.isNotEmpty ? displayName[0].toUpperCase() : 'D');

    final planName = subscriptionSnapshot != null
        ? subscriptionSnapshot.planName
        : ((permissions?.subscription.planName.isNotEmpty ?? false)
              ? permissions!.subscription.planName
              : 'DormIn Active Plan');
    final planStatusLabel = subscriptionSnapshot != null
        ? (subscriptionSnapshot.isExpired
              ? 'Expired'
              : (subscriptionSnapshot.hasActiveSubscription
                    ? 'Active'
                    : 'No Active Plan'))
        : ((permissions?.subscription.isActive ?? true)
              ? 'Active'
              : 'Inactive');
    final quotaLine = subscriptionSnapshot != null
        ? (subscriptionSnapshot.maxRooms != null
              ? '${subscriptionSnapshot.effectiveRoomUsage(roomsState.rooms.length)}/${subscriptionSnapshot.maxRooms} rooms${subscriptionSnapshot.maxBeds != null ? ' · ${subscriptionSnapshot.effectiveBedUsage(roomsState.totalBedsCount)}/${subscriptionSnapshot.maxBeds} beds' : ''}'
              : '${roomsState.rooms.length} rooms · ${roomsState.totalBedsCount} beds')
        : null;
    final accessibleCount = permissions?.accessibleProperties.length ?? 0;
    final hasProfileImage =
        info.profileImage != null && info.profileImage!.trim().isNotEmpty;

    void openSubscriptionSheet() {
      if (subscriptionSnapshot != null) {
        showSubscriptionPlanComparisonSheet(
          context: context,
          snapshot: subscriptionSnapshot,
          liveRoomCount: roomsState.rooms.length,
          liveBedCount: roomsState.totalBedsCount,
        );
      } else {
        _showInfoDialog(
          context,
          title: 'Subscription',
          content:
              'Current Plan: $planName ($planStatusLabel)\nProperties Linked: $accessibleCount',
        );
      }
    }

    final rows = <Widget>[
      _AccountNavigationRow(
        key: const Key('account_row_profile'),
        icon: CupertinoIcons.person_crop_circle,
        title: 'Profile',
        subtitle: displayEmail.isNotEmpty
            ? displayEmail
            : 'Edit personal details',
        onTap: () => context.push('/edit-profile'),
      ),
      _AccountNavigationRow(
        key: const Key('account_row_subscription'),
        icon: CupertinoIcons.creditcard,
        title: 'Subscription',
        subtitle: quotaLine != null
            ? '$planName ($planStatusLabel) · $quotaLine'
            : '$planName ($planStatusLabel)',
        onTap: openSubscriptionSheet,
      ),
      if (canViewProperties)
        _AccountNavigationRow(
          key: const Key('account_row_properties'),
          icon: CupertinoIcons.building_2_fill,
          title: 'Properties',
          subtitle: 'Switch properties, edit details & Manage Rooms & Beds',
          onTap: () => context.push('/properties'),
        ),
      if (canAccessStaff)
        _AccountNavigationRow(
          key: const Key('account_row_staff'),
          icon: CupertinoIcons.person_2_fill,
          title: 'Staff',
          subtitle: 'Team directory, attendance, tasks & permissions',
          onTap: () => context.push('/staff'),
        ),
      _AccountNavigationRow(
        key: const Key('account_row_settings'),
        icon: CupertinoIcons.slider_horizontal_3,
        title: 'Settings',
        subtitle: 'Appearance, biometrics, notifications & preferences',
        onTap: () => context.push('/settings'),
      ),
      _AccountNavigationRow(
        key: const Key('account_row_legal'),
        icon: CupertinoIcons.doc_text,
        title: 'Legal',
        subtitle: 'Terms of service, privacy policy & about DormIn',
        onTap: () => _showLegalSheet(context),
      ),
    ];

    final showSkeleton =
        accountState.status == AccountStatus.loading &&
        trimmedInfoName.isEmpty &&
        trimmedAuthName.isEmpty;

    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          TopLevelHeader(
            title: 'Account',
            subtitle:
                '${activeProp?.propertyName ?? 'DormIn Workspace'} · $userRole',
            leading: Semantics(
              button: true,
              label: 'Back to Dashboard',
              child: IconButton(
                key: const Key('account_back_button'),
                tooltip: 'Back',
                constraints: const BoxConstraints(
                  minWidth: DesignSpacing.minTouchTarget,
                  minHeight: DesignSpacing.minTouchTarget,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: c.surfaceSecondary,
                  shape: RoundedRectangleBorder(
                    borderRadius: DesignRadii.chipBorderRadius,
                    side: BorderSide(color: c.divider),
                  ),
                ),
                onPressed: () => context.safePop(fallbackRoute: '/dashboard'),
                icon: Icon(
                  CupertinoIcons.chevron_back,
                  color: c.textPrimary,
                  size: 18,
                ),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                final userId = ref.read(authNotifierProvider).user.userId;
                ref.invalidate(propertySubscriptionProvider);
                await ref
                    .read(accountNotifierProvider.notifier)
                    .fetchAccountInfo(userId);
              },
              color: c.brandPrimary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  vertical: DesignSpacing.s16,
                ),
                child: MaxWidthContainer.form(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (accountState.errorMessage != null &&
                          accountState.errorMessage!.trim().isNotEmpty) ...[
                        ErrorState(
                          title: 'Could not refresh account',
                          message: accountState.errorMessage!,
                          retryLabel: 'Retry',
                          onRetry: () {
                            final userId =
                                ref.read(authNotifierProvider).user.userId;
                            ref
                                .read(accountNotifierProvider.notifier)
                                .fetchAccountInfo(userId);
                          },
                        ),
                        const SizedBox(height: DesignSpacing.s16),
                      ],

                      if (showSkeleton)
                        const SkeletonLoader.card(lines: 3)
                      else
                        // Identity Banner
                        AppCard(
                          padding: const EdgeInsets.all(DesignSpacing.s16),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: c.isDark
                                      ? c.brandContainer
                                      : c.surfaceInverse,
                                  borderRadius: DesignRadii.tileBorderRadius,
                                  border: c.isDark
                                      ? Border.all(color: c.brandBorder)
                                      : null,
                                  image: hasProfileImage
                                      ? DecorationImage(
                                          image: NetworkImage(
                                            info.profileImage!,
                                          ),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                alignment: Alignment.center,
                                child: !hasProfileImage
                                    ? Text(
                                        avatarInitials,
                                        style: t.title.copyWith(
                                          color: c.isDark
                                              ? c.brandText
                                              : c.textInverse,
                                        ),
                                      )
                                    : null,
                              ),
                              const SizedBox(width: DesignSpacing.s12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: t.titleSmall.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: c.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      displayEmail.isNotEmpty
                                          ? '$displayEmail · $userRole'
                                          : userRole,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: t.caption.copyWith(
                                        color: c.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: DesignSpacing.s8),
                              Property3DThumb.forSubType(
                                activeSubType,
                                size: 42,
                                radius: DesignRadii.chip,
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: DesignSpacing.s16),

                      // Trimmed Account & Setup List
                      AppCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: DesignSpacing.s16,
                        ),
                        child: Column(
                          children: [
                            for (int i = 0; i < rows.length; i++) ...[
                              rows[i],
                              if (i < rows.length - 1)
                                Divider(
                                  color: c.divider,
                                  height: 1,
                                  thickness: 1,
                                ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: DesignSpacing.s24),

                      // Sign Out Button
                      AppButton(
                        key: const Key('account_sign_out_button'),
                        label: 'Sign Out',
                        variant: AppButtonVariant.secondary,
                        leadingIcon: CupertinoIcons.square_arrow_right,
                        expand: true,
                        onPressed: () =>
                            _showLogoutConfirmation(context, authNotifier),
                      ),
                      const SizedBox(height: DesignSpacing.s16),

                      Center(
                        child: Text(
                          'DormIn v2 · Production Build',
                          style: t.caption.copyWith(color: c.textSecondary),
                        ),
                      ),
                      const SizedBox(height: DesignSpacing.s32),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLegalSheet(BuildContext context) {
    showDesignBottomSheet<void>(
      context: context,
      title: 'Legal & About',
      subtitle: 'DormIn Enterprise Property Management Platform',
      bodyBuilder: (sheetCtx) {
        final c = sheetCtx.designColors;
        final t = sheetCtx.designText;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _LegalSheetRow(
              icon: CupertinoIcons.doc_text,
              title: 'Terms of Service',
              c: c,
              t: t,
              onTap: () {
                Navigator.of(sheetCtx).pop();
                _showInfoDialog(
                  context,
                  title: 'Terms of Service',
                  content:
                      'By using DormIn Admin SaaS platform, you agree to our standard enterprise service level terms, data safety regulations, and fair usage guidelines.',
                );
              },
            ),
            const SizedBox(height: DesignSpacing.s12),
            _LegalSheetRow(
              icon: CupertinoIcons.shield,
              title: 'Privacy Policy',
              c: c,
              t: t,
              onTap: () {
                Navigator.of(sheetCtx).pop();
                _showInfoDialog(
                  context,
                  title: 'Privacy Policy',
                  content:
                      'DormIn protects administrative and resident data with TLS transport encryption, masked government IDs, and strict per-property access controls.',
                );
              },
            ),
            const SizedBox(height: DesignSpacing.s12),
            _LegalSheetRow(
              icon: CupertinoIcons.info_circle,
              title: 'About & Support',
              c: c,
              t: t,
              onTap: () {
                Navigator.of(sheetCtx).pop();
                _showInfoDialog(
                  context,
                  title: 'About DormIn',
                  content:
                      'DormIn is an enterprise multi-property management platform for Hostels, PG / Co-Living, Hotels, and Tourist Stays.\n\nSupport: support@dormin.app',
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _showInfoDialog(
    BuildContext context, {
    required String title,
    required String content,
  }) {
    final c = context.designColors;
    final t = context.designText;
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: c.surface,
        shape: DesignRadii.cardShape(side: BorderSide(color: c.divider)),
        title: Text(title, style: t.title.copyWith(color: c.textPrimary)),
        content: Text(content, style: t.body.copyWith(color: c.textSecondary)),
        actions: [
          AppButton(
            label: 'OK',
            variant: AppButtonVariant.text,
            size: AppButtonSize.compact,
            onPressed: () => Navigator.of(dialogCtx).pop(),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmation(
    BuildContext context,
    AuthNotifier authNotifier,
  ) {
    final c = context.designColors;
    final t = context.designText;
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: c.surface,
        shape: DesignRadii.cardShape(side: BorderSide(color: c.divider)),
        title: Text('Sign out', style: t.title.copyWith(color: c.textPrimary)),
        content: Text(
          'Are you sure you want to sign out of your DormIn account?',
          style: t.body.copyWith(color: c.textSecondary),
        ),
        actions: [
          AppButton(
            label: 'Cancel',
            variant: AppButtonVariant.text,
            size: AppButtonSize.compact,
            onPressed: () => Navigator.of(dialogCtx).pop(),
          ),
          AppButton(
            label: 'Sign Out',
            variant: AppButtonVariant.destructive,
            size: AppButtonSize.compact,
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              authNotifier.logout();
            },
          ),
        ],
      ),
    );
  }
}

class _LegalSheetRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final DesignColorTokens c;
  final DesignTypography t;
  final VoidCallback onTap;

  const _LegalSheetRow({
    required this.icon,
    required this.title,
    required this.c,
    required this.t,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: DesignRadii.tile,
      padding: const EdgeInsets.all(DesignSpacing.s16),
      semanticsLabel: title,
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: c.textPrimary, size: 20),
          const SizedBox(width: DesignSpacing.s12),
          Expanded(
            child: Text(
              title,
              style: t.bodyStrong.copyWith(color: c.textPrimary),
            ),
          ),
          Icon(
            CupertinoIcons.chevron_right,
            size: 16,
            color: c.textSecondary,
          ),
        ],
      ),
    );
  }
}

class _AccountNavigationRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _AccountNavigationRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return Semantics(
      button: true,
      label: subtitle != null && subtitle!.isNotEmpty
          ? '$title. $subtitle'
          : title,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: DesignSpacing.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                Icon(icon, size: 22, color: c.textPrimary),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: t.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: t.caption.copyWith(color: c.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: DesignSpacing.s8),
                Icon(
                  CupertinoIcons.chevron_right,
                  color: c.textSecondary,
                  size: 17,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
