import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/adaptive/domain/policies/permission_policy.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/router/safe_navigation.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/security/subscription/property_subscription_provider.dart';
import '../../../../core/security/subscription/subscription_quota_card.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../../dashboard/application/dashboard_notifier.dart';
import '../../../dashboard/presentation/widgets/navigation/floating_bottom_nav.dart';
import '../../../rooms/application/rooms_notifier.dart';
import '../../application/account_notifier.dart';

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
    final permissions = ref.watch(permissionsProvider).valueOrNull;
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

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = isDark ? AppTheme.darkBackground : AppTheme.lightBackground;
    final surfaceColor =
        isDark ? AppTheme.cardDarkBackground : AppTheme.cardLightBackground;
    final textPrimary =
        isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight;
    final textSecondary =
        isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight;
    final dividerColor =
        isDark ? AppTheme.hairlineDividerDark : AppTheme.hairlineDividerLight;

    final info = accountState.accountInfo;
    final displayName = info.fullName.isNotEmpty
        ? info.fullName
        : (authUser.fullName.isNotEmpty
              ? authUser.fullName
              : (authUser.email.isNotEmpty
                    ? authUser.email.split('@').first
                    : 'DormIn User'));
    final displayEmail = info.email.isNotEmpty ? info.email : authUser.email;
    final userRole = info.role.isNotEmpty
        ? info.role
        : (authUser.role.isNotEmpty
              ? authUser.role
              : (isOwner ? 'Property Owner' : 'Staff'));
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
        : ((permissions?.subscription.isActive ?? true) ? 'Active' : 'Inactive');
    final quotaLine = subscriptionSnapshot != null
        ? (subscriptionSnapshot.maxRooms != null
              ? '${subscriptionSnapshot.effectiveRoomUsage(roomsState.rooms.length)}/${subscriptionSnapshot.maxRooms} rooms${subscriptionSnapshot.maxBeds != null ? ' · ${subscriptionSnapshot.effectiveBedUsage(roomsState.totalBedsCount)}/${subscriptionSnapshot.maxBeds} beds' : ''}'
              : '${roomsState.rooms.length} rooms · ${roomsState.totalBedsCount} beds')
        : null;
    final accessibleCount = permissions?.accessibleProperties.length ?? 0;
    final hasProfileImage =
        info.profileImage != null && info.profileImage!.isNotEmpty;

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
        subtitle: displayEmail.isNotEmpty ? displayEmail : 'Edit personal details',
        onTap: () => context.push('/edit-profile'),
        textColor: textPrimary,
        subtitleColor: textSecondary,
      ),
      _AccountNavigationRow(
        key: const Key('account_row_subscription'),
        icon: CupertinoIcons.creditcard,
        title: 'Subscription',
        subtitle: quotaLine != null
            ? '$planName ($planStatusLabel) · $quotaLine'
            : '$planName ($planStatusLabel)',
        onTap: openSubscriptionSheet,
        textColor: textPrimary,
        subtitleColor: textSecondary,
      ),
      if (canViewProperties)
        _AccountNavigationRow(
          key: const Key('account_row_properties'),
          icon: CupertinoIcons.building_2_fill,
          title: 'Properties',
          subtitle: 'Switch properties, edit details & Manage Rooms & Beds',
          onTap: () => context.push('/properties'),
          textColor: textPrimary,
          subtitleColor: textSecondary,
        ),
      if (canAccessStaff)
        _AccountNavigationRow(
          key: const Key('account_row_staff'),
          icon: CupertinoIcons.person_2_fill,
          title: 'Staff',
          subtitle: 'Team directory, attendance, tasks & permissions',
          onTap: () => context.push('/staff'),
          textColor: textPrimary,
          subtitleColor: textSecondary,
        ),
      _AccountNavigationRow(
        key: const Key('account_row_settings'),
        icon: CupertinoIcons.slider_horizontal_3,
        title: 'Settings',
        subtitle: 'Appearance, biometrics, notifications & preferences',
        onTap: () => context.push('/settings'),
        textColor: textPrimary,
        subtitleColor: textSecondary,
      ),
      _AccountNavigationRow(
        key: const Key('account_row_legal'),
        icon: CupertinoIcons.doc_text,
        title: 'Legal',
        subtitle: 'Terms of service, privacy policy & about DormIn',
        onTap: () => _showLegalSheet(context, isDark: isDark),
        textColor: textPrimary,
        subtitleColor: textSecondary,
      ),
    ];

    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          Container(
            color: surfaceColor,
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: surfaceColor,
                border: Border(
                  bottom: BorderSide(color: dividerColor, width: 1),
                ),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.safePop(fallbackRoute: '/dashboard'),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkElevatedSurface
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: dividerColor),
                      ),
                      child: Icon(
                        CupertinoIcons.chevron_back,
                        color: textPrimary,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Account',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            color: textPrimary,
                          ),
                        ),
                        Text(
                          '${activeProp?.propertyName ?? 'DormIn Workspace'} · $userRole',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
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
              color: AppTheme.primaryColor,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Identity Banner
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: surfaceColor,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: dividerColor, width: 1),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0F172A),
                                  borderRadius: BorderRadius.circular(15),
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
                                        info.fullName.isNotEmpty
                                            ? info.initials
                                            : displayName[0].toUpperCase(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w800,
                                        color: textPrimary,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      displayEmail.isNotEmpty
                                          ? '$displayEmail · $userRole'
                                          : userRole,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Property3DThumb.forSubType(
                                activeSubType,
                                size: 42,
                                radius: 12,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Trimmed Account & Setup List
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: surfaceColor,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: dividerColor, width: 1),
                          ),
                          child: Column(
                            children: [
                              for (int i = 0; i < rows.length; i++) ...[
                                rows[i],
                                if (i < rows.length - 1)
                                  Divider(
                                    color: dividerColor,
                                    height: 1,
                                    thickness: 1,
                                  ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(height: 22),

                        // Sign Out Button
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton.icon(
                            key: const Key('account_sign_out_button'),
                            onPressed: () =>
                                _showLogoutConfirmation(context, authNotifier),
                            icon: const Icon(
                              CupertinoIcons.square_arrow_right,
                              size: 18,
                              color: AppColors.brandRose,
                            ),
                            label: const Text(
                              'Sign Out',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brandRose,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: surfaceColor,
                              side: BorderSide(
                                color: AppColors.brandRose.withValues(
                                  alpha: 0.35,
                                ),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        Center(
                          child: Text(
                            'DormIn v2 · Production Build',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              color: textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 36),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLegalSheet(BuildContext context, {required bool isDark}) {
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    showIosG2BottomSheet<void>(
      context: context,
      title: 'Legal & About',
      subtitle: 'DormIn Enterprise Property Management Platform',
      builder: (sheetCtx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IosG2Card(
            padding: const EdgeInsets.all(14),
            onTap: () {
              Navigator.of(sheetCtx).pop();
              _showInfoDialog(
                context,
                title: 'Terms of Service',
                content:
                    'By using DormIn Admin SaaS platform, you agree to our standard enterprise service level terms, data safety regulations, and fair usage guidelines.',
              );
            },
            child: Row(
              children: [
                Icon(CupertinoIcons.doc_text, color: primaryText, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Terms of Service',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: primaryText,
                    ),
                  ),
                ),
                Icon(
                  CupertinoIcons.chevron_right,
                  size: 16,
                  color: secondaryText,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          IosG2Card(
            padding: const EdgeInsets.all(14),
            onTap: () {
              Navigator.of(sheetCtx).pop();
              _showInfoDialog(
                context,
                title: 'Privacy Policy',
                content:
                    'DormIn protects administrative and resident data with TLS transport encryption, masked government IDs, and strict per-property access controls.',
              );
            },
            child: Row(
              children: [
                Icon(CupertinoIcons.shield, color: primaryText, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Privacy Policy',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: primaryText,
                    ),
                  ),
                ),
                Icon(
                  CupertinoIcons.chevron_right,
                  size: 16,
                  color: secondaryText,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          IosG2Card(
            padding: const EdgeInsets.all(14),
            onTap: () {
              Navigator.of(sheetCtx).pop();
              _showInfoDialog(
                context,
                title: 'About DormIn',
                content:
                    'DormIn is an enterprise multi-property management platform for Hostels, PG / Co-Living, Hotels, and Tourist Stays.\n\nSupport: support@dormin.app',
              );
            },
            child: Row(
              children: [
                Icon(CupertinoIcons.info_circle, color: primaryText, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'About & Support',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: primaryText,
                    ),
                  ),
                ),
                Icon(
                  CupertinoIcons.chevron_right,
                  size: 16,
                  color: secondaryText,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showInfoDialog(
    BuildContext context, {
    required String title,
    required String content,
  }) {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(content, style: theme.textTheme.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmation(
    BuildContext context,
    AuthNotifier authNotifier,
  ) {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          'Sign out',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Are you sure you want to sign out of your DormIn account?',
          style: theme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              authNotifier.logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Sign Out'),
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
  final Color textColor;
  final Color subtitleColor;

  const _AccountNavigationRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    required this.textColor,
    required this.subtitleColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Row(
          children: [
            Icon(icon, size: 22, color: textColor),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: subtitleColor),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(CupertinoIcons.chevron_right, color: subtitleColor, size: 17),
          ],
        ),
      ),
    );
  }
}
