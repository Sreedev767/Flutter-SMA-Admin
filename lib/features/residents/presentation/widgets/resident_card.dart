import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../../rooms/presentation/widgets/bed_status_style.dart';
import '../../infrastructure/dtos/resident_dtos.dart';

/// Tactile Apple HIG G2 Resident Card for Hostel/PG operations (`IA-04`).
/// Scoped strictly to active roster, rent reminders, leave management, and
/// direct navigation links to `/finance?tab=dues` and `/bookings/:bookingId`.
class ResidentCard extends StatelessWidget {
  final ResidentItemDto resident;
  final VoidCallback onOpenDues;
  final VoidCallback onRemind;
  final VoidCallback onLeaveAction;
  final VoidCallback onOpenBooking;

  const ResidentCard({
    super.key,
    required this.resident,
    required this.onOpenDues,
    required this.onRemind,
    required this.onLeaveAction,
    required this.onOpenBooking,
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
    final divider = isDark
        ? AppColors.darkSeparator
        : AppColors.lightGroupedSeparator;

    final statusAccent = resident.isOnLeave
        ? const Color(0xFFFF9F0A)
        : (resident.hasRentDue ? AppColors.appleRed : AppColors.appleGreen);
    final statusLabel = resident.isOnLeave
        ? 'On Leave'
        : (resident.hasRentDue ? 'Rent Due' : 'Rent Paid');

    return IosG2Card(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: AppShapes.decoration(
                  color: statusAccent.withValues(alpha: isDark ? 0.22 : 0.12),
                  radius: 14,
                  borderColor: statusAccent.withValues(alpha: 0.30),
                ),
                alignment: Alignment.center,
                child: Text(
                  resident.initials,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: statusAccent,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resident.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: primaryText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          CupertinoIcons.bed_double_fill,
                          size: 13,
                          color: AppColors.brandRose,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            resident.unitLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (resident.mobile.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            CupertinoIcons.phone_fill,
                            size: 12,
                            color: secondaryText,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            resident.mobile,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: secondaryText,
                            ),
                          ),
                          if (resident.profession != null &&
                              resident.profession!.isNotEmpty) ...[
                            Text(
                              ' · ${resident.profession!}',
                              style: TextStyle(
                                fontSize: 12,
                                color: secondaryText,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: AppShapes.decoration(
                  color: statusAccent.withValues(alpha: isDark ? 0.20 : 0.10),
                  radius: 10,
                  borderColor: statusAccent.withValues(alpha: 0.30),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: statusAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Monthly Rent & Dues Metric Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: AppShapes.decoration(
              color: isDark
                  ? AppColors.darkElevatedSurface
                  : AppColors.lightBackground,
              radius: AppShapes.chipRadius,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _ResidentMetric(
                    icon: CupertinoIcons.calendar,
                    label: 'Joined',
                    value: resident.formattedCheckInDate,
                  ),
                ),
                Container(width: 1, height: 26, color: divider),
                const SizedBox(width: 10),
                Expanded(
                  child: _ResidentMetric(
                    icon: CupertinoIcons.money_dollar_circle,
                    label: 'Rent / mo',
                    value: resident.monthlyRent > 0
                        ? formatInr(resident.monthlyRent)
                        : '—',
                  ),
                ),
                Container(width: 1, height: 26, color: divider),
                const SizedBox(width: 10),
                _ResidentMetric(
                  icon: resident.hasRentDue
                      ? CupertinoIcons.exclamationmark_circle_fill
                      : CupertinoIcons.checkmark_circle_fill,
                  label: 'Balance',
                  value: resident.pendingFee > 0
                      ? formatInr(resident.pendingFee)
                      : 'Clear',
                  valueColor: resident.hasRentDue
                      ? AppColors.appleRed
                      : AppColors.appleGreen,
                  alignEnd: true,
                ),
              ],
            ),
          ),

          // Active Leave or Masked KYC Metadata Tags
          if (resident.activeLeave != null ||
              (resident.maskedGovtId != null &&
                  resident.maskedGovtId!.isNotEmpty)) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (resident.activeLeave != null)
                  _InfoBadge(
                    icon: CupertinoIcons.airplane,
                    label:
                        'Leave: ${resident.activeLeave!.formattedDateRange}',
                    accent: const Color(0xFFFF9F0A),
                  ),
                if (resident.maskedGovtId != null &&
                    resident.maskedGovtId!.isNotEmpty)
                  _InfoBadge(
                    icon: CupertinoIcons.lock_shield_fill,
                    label: resident.maskedGovtId!,
                    accent: secondaryText,
                  ),
              ],
            ),
          ],

          const SizedBox(height: 12),
          Divider(height: 0.5, thickness: 0.5, color: divider),
          const SizedBox(height: 10),

          // Roster Actions: Remind, Dues link (/finance?tab=dues), Leave, Booking link (/bookings/:id)
          Row(
            children: [
              if (resident.hasRentDue) ...[
                Expanded(
                  child: PermissionGate(
                    menuKey: 'occupants',
                    action: PermissionActionType.edit,
                    hideWhenLocked: true,
                    child: _ResidentActionChip(
                      key: Key('resident_remind_${resident.occupantId}'),
                      icon: CupertinoIcons.bell_fill,
                      label: 'Remind',
                      color: AppColors.brandRose,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        onRemind();
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: PermissionGate(
                    menuKey: 'assets.payments',
                    action: PermissionActionType.view,
                    hideWhenLocked: true,
                    child: _ResidentActionChip(
                      key: Key('resident_dues_${resident.occupantId}'),
                      icon: CupertinoIcons.money_dollar_circle_fill,
                      label: 'Dues',
                      color: AppColors.appleGreen,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        onOpenDues();
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: PermissionGate(
                  menuKey: 'occupants',
                  action: PermissionActionType.edit,
                  hideWhenLocked: true,
                  child: _ResidentActionChip(
                    key: Key('resident_leave_${resident.occupantId}'),
                    icon: resident.isOnLeave
                        ? CupertinoIcons.arrow_uturn_left_circle_fill
                        : CupertinoIcons.calendar_badge_minus,
                    label: resident.isOnLeave ? 'Return' : 'Leave',
                    color: const Color(0xFFFF9F0A),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onLeaveAction();
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PermissionGate(
                menuKey: 'booking',
                action: PermissionActionType.view,
                hideWhenLocked: true,
                child: _ResidentActionChip(
                  key: Key('resident_booking_${resident.occupantId}'),
                  icon: CupertinoIcons.doc_text_fill,
                  label: 'Booking',
                  color: primaryText,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onOpenBooking();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResidentMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool alignEnd;

  const _ResidentMetric({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.alignEnd = false,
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

    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 11.5, color: secondaryText),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontSize: 11, color: secondaryText)),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: valueColor ?? primaryText,
          ),
        ),
      ],
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accent;

  const _InfoBadge({
    required this.icon,
    required this.label,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: AppShapes.decoration(
        color: accent.withValues(alpha: isDark ? 0.16 : 0.09),
        radius: 9,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: accent),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _ResidentActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ResidentActionChip({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: AppShapes.decoration(
          color: color.withValues(alpha: isDark ? 0.16 : 0.09),
          radius: 10,
          borderColor: color.withValues(alpha: 0.25),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
