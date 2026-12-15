import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../core/design/design.dart';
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
    final c = context.designColors;
    final t = context.designText;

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
        AppCard(
          padding: const EdgeInsets.all(DesignSpacing.s16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: DesignRadii.decoration(
                  color: c.brandContainer,
                  radius: DesignRadii.tile,
                ),
                child: Icon(
                  CupertinoIcons.sun_max_fill,
                  color: c.brandPrimary,
                  size: 22,
                ),
              ),
              const SizedBox(width: DesignSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Today',
                      style: t.title.copyWith(color: c.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$displayName · $roleLabel · $propertyName',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.caption.copyWith(
                        fontSize: 12.5,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: DesignSpacing.s16),

        // Personal Tasks & Attendance section (depends on verified nullable staffId)
        const SectionHeader(title: 'My Shift & Tasks'),
        const SizedBox(height: DesignSpacing.s12),

        if (resolvedStaffId == null)
          AppCard(
            key: const Key('staff_profile_unlinked_card'),
            padding: const EdgeInsets.all(DesignSpacing.s16),
            backgroundColor: c.warning.background,
            borderColor: c.warning.border,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(
                    CupertinoIcons.person_crop_circle_badge_exclam,
                    color: c.warning.foreground,
                    size: 22,
                  ),
                ),
                const SizedBox(width: DesignSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Staff profile not linked — contact your admin',
                        style: t.bodyStrong.copyWith(color: c.textPrimary),
                      ),
                      const SizedBox(height: DesignSpacing.s4),
                      Text(
                        'Personal tasks and self-attendance unlock once your account is linked to a staff record. You can still use the property tools below.',
                        style: t.caption.copyWith(color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else if (selfShortcuts.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(DesignSpacing.s16),
            child: Text(
              'No personal shift tools are currently assigned for your role.',
              style: t.body.copyWith(color: c.textSecondary),
            ),
          )
        else
          Column(
            children: [
              for (int i = 0; i < selfShortcuts.length; i++) ...[
                _StaffShortcutTile(
                  action: selfShortcuts[i],
                  onTap: () => onNavigate(selfShortcuts[i].route),
                ),
                if (i < selfShortcuts.length - 1)
                  const SizedBox(height: DesignSpacing.s12),
              ],
            ],
          ),

        const SizedBox(height: DesignSpacing.s20),

        // Property-wide productive tools (no staffId required; RoutePolicy-filtered)
        const SectionHeader(title: 'Property Tools'),
        const SizedBox(height: DesignSpacing.s12),

        if (permissionsAsync.isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: DesignSpacing.s20),
            child: Center(child: CupertinoActivityIndicator()),
          )
        else if (propertyShortcuts.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(DesignSpacing.s16),
            child: Text(
              'No property modules are enabled for your account yet. Ask your property admin to update your menu permissions.',
              style: t.body.copyWith(color: c.textSecondary),
            ),
          )
        else
          Column(
            children: [
              for (int i = 0; i < propertyShortcuts.length; i++) ...[
                _StaffShortcutTile(
                  action: propertyShortcuts[i],
                  onTap: () => onNavigate(propertyShortcuts[i].route),
                ),
                if (i < propertyShortcuts.length - 1)
                  const SizedBox(height: DesignSpacing.s12),
              ],
            ],
          ),
      ],
    );
  }
}

class _StaffShortcutTile extends StatelessWidget {
  final ShellQuickAction action;
  final VoidCallback onTap;

  const _StaffShortcutTile({required this.action, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return AppCard(
      key: Key('staff_today_shortcut_${action.id}'),
      radius: DesignRadii.tile,
      padding: const EdgeInsets.symmetric(
        horizontal: DesignSpacing.s16,
        vertical: DesignSpacing.s12,
      ),
      semanticsLabel: '${action.label}. ${action.subtitle}',
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: DesignRadii.decoration(
              color: action.accent.withValues(alpha: c.isDark ? 0.22 : 0.12),
              radius: DesignRadii.chip,
            ),
            child: Icon(action.icon, color: action.accent, size: 20),
          ),
          const SizedBox(width: DesignSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  action.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodyStrong.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  action.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.caption.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: DesignSpacing.s8),
          Icon(
            CupertinoIcons.chevron_right,
            size: 14,
            color: c.textSecondary,
          ),
        ],
      ),
    );
  }
}
