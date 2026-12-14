import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/adaptive/domain/policies/permission_policy.dart';
import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design_system/layouts/page_header.dart';
import '../../../../core/design_system/layouts/page_scaffold.dart';
import '../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../../dashboard/application/dashboard_notifier.dart';
import '../../application/providers/staff_providers.dart';
import '../../domain/entities/staff_attendance.dart';
import '../../domain/entities/staff_member.dart';

class StaffAttendancePage extends ConsumerWidget {
  final StaffMember staff;

  const StaffAttendancePage({super.key, required this.staff});

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _years = [2024, 2025, 2026, 2027];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.semanticColors;
    final state = ref.watch(staffAttendanceNotifierProvider(staff.staffId));
    final notifier = ref.read(
      staffAttendanceNotifierProvider(staff.staffId).notifier,
    );
    final authState = ref.watch(authNotifierProvider);
    final dashboardRole = ref.watch(
      dashboardNotifierProvider.select((s) => s.workspaceContext.role),
    );
    final activeRole = PermissionPolicy.resolveUserRole(
      authState.user,
      fallback: dashboardRole,
    );
    final livePerms = ref.watch(permissionsProvider).valueOrNull;
    final canMarkAttendance =
        PermissionPolicy.canManageStaffAttendance(activeRole) &&
        (livePerms == null
            ? true
            : (livePerms.isOwner ||
                  livePerms.hasMenuPermission(
                    'assets.staffs',
                    action: PermissionActionType.create,
                  ) ||
                  livePerms.hasMenuPermission(
                    'assets.staffs',
                    action: PermissionActionType.edit,
                  )));

    Future<void> handleMarkAttendance(bool isPresent) async {
      final ok = await notifier.markAttendance(isPresent: isPresent);
      if (!context.mounted) return;
      final latest = ref.read(staffAttendanceNotifierProvider(staff.staffId));
      final msg = ok
          ? (latest.successMessage ??
                (isPresent
                    ? 'Marked ${staff.fullName} Present.'
                    : 'Marked ${staff.fullName} Absent.'))
          : (latest.errorMessage ?? 'Unable to mark attendance.');
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(msg),
            behavior: SnackBarBehavior.floating,
            backgroundColor: ok ? colors.brandPrimary : colors.danger,
          ),
        );
    }

    final AttendancePresenceStatus confirmedStatus = state.todayConfirmedStatus;
    final Color statusBadgeColor = switch (confirmedStatus) {
      AttendancePresenceStatus.present => colors.brandPrimary,
      AttendancePresenceStatus.absent => colors.danger,
      AttendancePresenceStatus.unknown => colors.textSecondary,
    };
    final String statusBadgeLabel = switch (confirmedStatus) {
      AttendancePresenceStatus.present => 'Present',
      AttendancePresenceStatus.absent => 'Absent',
      AttendancePresenceStatus.unknown => 'Unknown',
    };

    final monthRecords = state.recordsForSelectedMonth;

    return ConnectivityGuard(
      child: PageScaffold(
        header: PageHeader(
          title: 'Staff Attendance',
          subtitle: '${staff.fullName}\'s attendance history',
          onBackTap: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/staff');
            }
          },
        ),
        body: RefreshIndicator(
          onRefresh: () => notifier.loadAttendance(),
          color: colors.brandPrimary,
          backgroundColor: colors.surfaceContainer,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Today's Presence Status Card + Offline-Queue-Aware Mark Present/Absent CTAs
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainer,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Today\'s Presence Status',
                            style: TextStyle(
                              color: colors.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusBadgeColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: statusBadgeColor.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Text(
                              statusBadgeLabel,
                              style: TextStyle(
                                color: statusBadgeColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (canMarkAttendance) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 42,
                                child: ElevatedButton.icon(
                                  key: const Key(
                                    'staff_attendance_mark_present',
                                  ),
                                  onPressed: state.isMarking
                                      ? null
                                      : () => handleMarkAttendance(true),
                                  icon: state.isMarking
                                      ? const SizedBox(
                                          width: 15,
                                          height: 15,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.check_circle_outline_rounded,
                                          size: 17,
                                        ),
                                  label: const Text(
                                    'Mark Present',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: colors.brandPrimary,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: SizedBox(
                                height: 42,
                                child: OutlinedButton.icon(
                                  key: const Key(
                                    'staff_attendance_mark_absent',
                                  ),
                                  onPressed: state.isMarking
                                      ? null
                                      : () => handleMarkAttendance(false),
                                  icon: Icon(
                                    Icons.cancel_outlined,
                                    size: 17,
                                    color: colors.danger,
                                  ),
                                  label: Text(
                                    'Mark Absent',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: colors.danger,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                      color: colors.danger.withValues(
                                        alpha: 0.45,
                                      ),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Month & Year Dropdown Filters
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainer,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: colors.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: state.selectedMonth,
                            dropdownColor: colors.surfaceContainer,
                            isExpanded: true,
                            icon: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: colors.textMuted,
                            ),
                            items: List.generate(12, (index) {
                              return DropdownMenuItem(
                                value: index + 1,
                                child: Text(
                                  _months[index],
                                  style: TextStyle(color: colors.textPrimary),
                                ),
                              );
                            }),
                            onChanged: (val) {
                              if (val != null) {
                                notifier.loadAttendance(month: val);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainer,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: colors.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: state.selectedYear,
                            dropdownColor: colors.surfaceContainer,
                            isExpanded: true,
                            icon: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: colors.textMuted,
                            ),
                            items: _years.map((y) {
                              return DropdownMenuItem(
                                value: y,
                                child: Text(
                                  y.toString(),
                                  style: TextStyle(color: colors.textPrimary),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                notifier.loadAttendance(year: val);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Table Header Labels
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'DATE  /  REMARKS',
                        style: TextStyle(
                          color: colors.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        'PRESENCE STATUS',
                        style: TextStyle(
                          color: colors.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                if (state.isLoading)
                  Padding(
                    padding: const EdgeInsets.all(40),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: colors.brandPrimary,
                      ),
                    ),
                  )
                else if (state.errorMessage != null)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        state.errorMessage!,
                        style: TextStyle(color: colors.danger),
                      ),
                    ),
                  )
                else if (monthRecords.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(40),
                    child: Center(
                      child: Text(
                        'No attendance records found for the selected month.',
                        style: TextStyle(color: colors.textMuted),
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: monthRecords.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final record = monthRecords[index];
                      final badgeColor = switch (record.status) {
                        AttendancePresenceStatus.present => colors.brandPrimary,
                        AttendancePresenceStatus.absent => colors.danger,
                        AttendancePresenceStatus.unknown =>
                          colors.textSecondary,
                      };
                      final badgeText = switch (record.status) {
                        AttendancePresenceStatus.present => 'Present',
                        AttendancePresenceStatus.absent => 'Absent',
                        AttendancePresenceStatus.unknown => 'Unknown',
                      };

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainer,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: colors.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    record.attendanceDate,
                                    style: TextStyle(
                                      color: colors.textPrimary,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Remarks: ${record.remarks}',
                                    style: TextStyle(
                                      color: colors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: badgeColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: badgeColor.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Text(
                                badgeText,
                                style: TextStyle(
                                  color: badgeColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
