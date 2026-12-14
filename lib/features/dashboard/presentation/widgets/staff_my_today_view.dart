import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/router/shell_navigation.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../../authentication/application/auth_state.dart';

/// Focused `"My Today"` home view rendered on `/dashboard` for operational Staff
/// roles (`Housekeeping`, `Receptionist` / Front Desk, `FoodManager`, `Security`,
/// `Staff`, `Accountant`).
///
/// - When `resolvedStaffId == null`: displays `"Staff profile not linked — contact
///   your admin"` for self-tasks & self-attendance while keeping property-wide
///   permission-gated shortcuts (e.g. Housekeeping Board, Maintenance Tickets,
///   Occupancy Board, Arrivals, Dues) immediately accessible.
/// - Every shortcut card is derived strictly from [ShellNavigation] /
///   `RoutePolicy.evaluate` so zero denied routes ever appear.
class StaffMyTodayView extends StatelessWidget {
  final AuthState authState;
  final AsyncValue<UserPermissionsSummary?> permissionsAsync;
  final RoleType activeRole;
  final PropertyType propertyType;
  final String propertyName;
  final ValueChanged<String> onNavigate;

  const StaffMyTodayView({
    super.key,
    required this.authState,
    required this.permissionsAsync,
    required this.activeRole,
    required this.propertyType,
    required this.propertyName,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final resolvedStaffId = ShellNavigation.resolveStaffId(
      authState: authState,
      permissionsAsync: permissionsAsync,
    );
    final selfShortcuts = ShellNavigation.buildStaffTodaySelfShortcuts(
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
    );
    final propertyShortcuts = ShellNavigation.buildStaffTodayPropertyShortcuts(
      authState: authState,
      permissionsAsync: permissionsAsync,
      activeRole: activeRole,
      propertyType: propertyType,
    );

    final displayName = authState.user.fullName.trim().isNotEmpty
        ? authState.user.fullName.trim()
        : 'Team Member';
    final roleLabel = authState.user.role.trim().isNotEmpty
        ? authState.user.role.trim()
        : activeRole.name;

    return Column(
      key: const Key('staff_my_today_view'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Role & shift context header card
        IosG2Card(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.brandRose.withValues(
                    alpha: isDark ? 0.22 : 0.10,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  CupertinoIcons.sun_max_fill,
                  color: AppColors.brandRose,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Today',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        color: primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$displayName · $roleLabel · $propertyName',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Personal Tasks & Attendance section (depends on verified nullable staffId)
        Text(
          'My Shift & Tasks',
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.25,
            color: primaryText,
          ),
        ),
        const SizedBox(height: 10),

        if (resolvedStaffId == null)
          IosG2Card(
            key: const Key('staff_profile_unlinked_card'),
            padding: const EdgeInsets.all(14),
            backgroundColor: AppColors.appleOrange.withValues(
              alpha: isDark ? 0.16 : 0.08,
            ),
            borderColor: AppColors.appleOrange.withValues(alpha: 0.35),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    CupertinoIcons.person_crop_circle_badge_exclam,
                    color: AppColors.appleOrange,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Staff profile not linked — contact your admin',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: primaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Personal tasks and self-attendance unlock once your account is linked to a staff record. You can still use the property tools below.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.35,
                          color: secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else if (selfShortcuts.isEmpty)
          IosG2Card(
            padding: const EdgeInsets.all(14),
            child: Text(
              'No personal shift tools are currently assigned for your role.',
              style: TextStyle(fontSize: 13, color: secondaryText),
            ),
          )
        else
          Column(
            children: [
              for (int i = 0; i < selfShortcuts.length; i++) ...[
                _StaffShortcutTile(
                  action: selfShortcuts[i],
                  isDark: isDark,
                  primaryText: primaryText,
                  secondaryText: secondaryText,
                  onTap: () => onNavigate(selfShortcuts[i].route),
                ),
                if (i < selfShortcuts.length - 1) const SizedBox(height: 10),
              ],
            ],
          ),

        const SizedBox(height: 20),

        // Property-wide productive tools (no staffId required; RoutePolicy-filtered)
        Text(
          'Property Tools',
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.25,
            color: primaryText,
          ),
        ),
        const SizedBox(height: 10),

        if (permissionsAsync.isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(child: CupertinoActivityIndicator()),
          )
        else if (propertyShortcuts.isEmpty)
          IosG2Card(
            padding: const EdgeInsets.all(14),
            child: Text(
              'No property modules are enabled for your account yet. Ask your property admin to update your menu permissions.',
              style: TextStyle(fontSize: 13, color: secondaryText),
            ),
          )
        else
          Column(
            children: [
              for (int i = 0; i < propertyShortcuts.length; i++) ...[
                _StaffShortcutTile(
                  action: propertyShortcuts[i],
                  isDark: isDark,
                  primaryText: primaryText,
                  secondaryText: secondaryText,
                  onTap: () => onNavigate(propertyShortcuts[i].route),
                ),
                if (i < propertyShortcuts.length - 1) const SizedBox(height: 10),
              ],
            ],
          ),
      ],
    );
  }
}

class _StaffShortcutTile extends StatelessWidget {
  final ShellQuickAction action;
  final bool isDark;
  final Color primaryText;
  final Color secondaryText;
  final VoidCallback onTap;

  const _StaffShortcutTile({
    required this.action,
    required this.isDark,
    required this.primaryText,
    required this.secondaryText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IosG2Card(
      key: Key('staff_today_shortcut_${action.id}'),
      cornerRadius: AppShapes.tileRadius,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: action.accent.withValues(alpha: isDark ? 0.22 : 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(action.icon, color: action.accent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  action.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  action.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: secondaryText),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            CupertinoIcons.chevron_right,
            size: 14,
            color: secondaryText,
          ),
        ],
      ),
    );
  }
}
