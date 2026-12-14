import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/adaptive/domain/policies/permission_policy.dart';
import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design_system/foundation/colors/semantic_colors.dart';
import '../../../../core/design_system/layouts/page_header.dart';
import '../../../../core/design_system/layouts/page_scaffold.dart';
import '../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../../dashboard/application/dashboard_notifier.dart';
import '../../domain/entities/staff_member.dart';
import '../widgets/staff_profile_header.dart';
import 'staff_salary_page.dart';

class StaffDetailsPage extends ConsumerStatefulWidget {
  final StaffMember staff;

  const StaffDetailsPage({super.key, required this.staff});

  @override
  ConsumerState<StaffDetailsPage> createState() => _StaffDetailsPageState();
}

class _StaffDetailsPageState extends ConsumerState<StaffDetailsPage> {
  late StaffMember _currentStaff;

  @override
  void initState() {
    super.initState();
    _currentStaff = widget.staff;
  }

  @override
  void didUpdateWidget(covariant StaffDetailsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.staff != widget.staff) {
      _currentStaff = widget.staff;
    }
  }

  Future<void> _openEditStaffProfile() async {
    final updated = await context.push<StaffMember>(
      '/staff/${_currentStaff.staffId}/edit',
      extra: _currentStaff,
    );
    if (mounted && updated != null) {
      setState(() {
        _currentStaff = updated;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final authState = ref.watch(authNotifierProvider);
    final dashboardRole = ref.watch(
      dashboardNotifierProvider.select((s) => s.workspaceContext.role),
    );
    final activeRole = PermissionPolicy.resolveUserRole(
      authState.user,
      fallback: dashboardRole,
    );

    final canManageSalary =
        PermissionPolicy.canManageStaffSalary(activeRole) &&
        _currentStaff.staffId > 0;
    final canAccessTasks = PermissionPolicy.canAccessStaffTasks(
      activeRole,
      targetStaffId: _currentStaff.staffId,
    );
    final canAccessAttendance = PermissionPolicy.canManageStaffAttendance(
      activeRole,
    );
    final canAccessPermissions = PermissionPolicy.canViewStaffPermissions(
      activeRole,
    );
    final canAccessSalary = PermissionPolicy.canAccessStaffSalaryForMember(
      activeRole,
      staffId: _currentStaff.staffId,
    );

    return ConnectivityGuard(
      child: PageScaffold(
        header: PageHeader(
          title: 'Staff Profile',
          subtitle: 'Overview and operational management',
          onBackTap: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/staff');
            }
          },
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Profile Header (Avatar on left, Name/Designation/Phone/Status + Edit Pencil on right)
              StaffProfileHeader(
                staff: _currentStaff,
                onEditTap: _openEditStaffProfile,
              ),
              const SizedBox(height: 20),

              // 2. Primary Action: ONLY Add Salary (hidden when user lacks salary disbursement permission)
              if (canManageSalary) ...[
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      showAddStaffSalarySheet(
                        context: context,
                        ref: ref,
                        staff: _currentStaff,
                      );
                    },
                    icon: const Icon(Icons.payments_outlined, size: 19),
                    label: const Text(
                      'Add Salary',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.brandPrimary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // 3. Settings-Style Navigation Rows (Tasks, Attendance, Permissions, Salary)
              Container(
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  children: [
                    _buildSettingsNavRow(
                      colors: colors,
                      icon: Icons.cleaning_services_outlined,
                      title: 'Tasks',
                      description:
                          'View this employee\'s assigned cleaning tasks.',
                      isFirst: true,
                      isLast: false,
                      onTap: canAccessTasks
                          ? () => context.push(
                              '/staff/${_currentStaff.staffId}/tasks',
                              extra: _currentStaff,
                            )
                          : null,
                    ),
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: colors.border,
                      indent: 62,
                    ),
                    _buildSettingsNavRow(
                      colors: colors,
                      icon: Icons.fact_check_outlined,
                      title: 'Attendance',
                      description: 'View attendance history.',
                      isFirst: false,
                      isLast: false,
                      onTap: canAccessAttendance
                          ? () => context.push(
                              '/staff/${_currentStaff.staffId}/attendance',
                              extra: _currentStaff,
                            )
                          : null,
                    ),
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: colors.border,
                      indent: 62,
                    ),
                    _buildSettingsNavRow(
                      colors: colors,
                      icon: Icons.security_rounded,
                      title: 'Permissions',
                      description:
                          'Manage this employee\'s access permissions.',
                      isFirst: false,
                      isLast: false,
                      onTap: canAccessPermissions
                          ? () => context.push(
                              '/staff/${_currentStaff.staffId}/permissions',
                              extra: _currentStaff,
                            )
                          : null,
                    ),
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: colors.border,
                      indent: 62,
                    ),
                    _buildSettingsNavRow(
                      colors: colors,
                      icon: Icons.payments_outlined,
                      title: 'Salary',
                      description: 'View salary history and payment details.',
                      isFirst: false,
                      isLast: true,
                      onTap: canAccessSalary
                          ? () => context.push(
                              '/staff/${_currentStaff.staffId}/salary',
                              extra: _currentStaff,
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsNavRow({
    required SemanticColors colors,
    required IconData icon,
    required String title,
    required String description,
    required bool isFirst,
    required bool isLast,
    required VoidCallback? onTap,
  }) {
    final borderRadius = BorderRadius.vertical(
      top: isFirst ? const Radius.circular(20) : Radius.zero,
      bottom: isLast ? const Radius.circular(20) : Radius.zero,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.brandPrimary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: colors.brandPrimary, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.textMuted,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
