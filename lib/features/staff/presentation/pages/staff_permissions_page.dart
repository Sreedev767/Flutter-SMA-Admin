import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/adaptive/domain/policies/permission_policy.dart';
import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/design_system/layouts/page_header.dart';
import '../../../../core/design_system/layouts/page_scaffold.dart';
import '../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../../dashboard/application/dashboard_notifier.dart';
import '../../application/providers/staff_providers.dart';
import '../../domain/entities/staff_member.dart';
import '../widgets/staff_permission_item.dart';

class StaffPermissionsPage extends ConsumerWidget {
  final StaffMember staff;

  const StaffPermissionsPage({super.key, required this.staff});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.semanticColors;
    final state = ref.watch(staffPermissionsNotifierProvider(staff.staffId));
    final notifier = ref.read(
      staffPermissionsNotifierProvider(staff.staffId).notifier,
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
    final canManagePermissions =
        notifier.canManagePermissions &&
        (livePerms == null
            ? PermissionPolicy.canManageStaffPermissions(activeRole)
            : livePerms.isOwner);

    final visibleModules = state.visibleModules;

    return ConnectivityGuard(
      child: PageScaffold(
        header: PageHeader(
          title: 'Staff Permissions',
          subtitle: '${staff.fullName}\'s access permissions',
          onBackTap: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/staff');
            }
          },
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!canManagePermissions) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainer,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.lock_outline_rounded,
                        size: 18,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Read-only view: Only the Property Owner can modify staff permissions.',
                          style: TextStyle(
                            color: colors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              if (state.errorMessage != null && !state.isLoading) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: colors.danger.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: colors.danger.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 18,
                        color: colors.danger,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.errorMessage!,
                          style: TextStyle(color: colors.danger, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              if (state.successMessage != null && !state.isLoading) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: colors.brandPrimary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: colors.brandPrimary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: 18,
                        color: colors.brandPrimary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.successMessage!,
                          style: TextStyle(
                            color: colors.brandPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Settings-Style Permission Modules List
              if (state.isLoading)
                Padding(
                  padding: const EdgeInsets.all(40),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: colors.brandPrimary,
                    ),
                  ),
                )
              else if (visibleModules.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(40),
                  child: Center(
                    child: Text(
                      'No permission rules found.',
                      style: TextStyle(color: colors.textMuted),
                    ),
                  ),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    color: colors.surfaceContainer,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    children: List.generate(visibleModules.length, (index) {
                      final module = visibleModules[index];
                      final isFirst = index == 0;
                      final isLast = index == visibleModules.length - 1;
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          StaffPermissionItemWidget(
                            key: ValueKey('perm_module_${module.menuId}'),
                            permission: module,
                            isReadOnly: !canManagePermissions || state.isSaving,
                            isFirst: isFirst,
                            isLast: isLast,
                            onToggle: (menuId, toggleType, value) {
                              notifier.updatePermissionToggle(
                                menuId: menuId,
                                toggleType: toggleType,
                                value: value,
                              );
                            },
                          ),
                          if (!isLast)
                            Divider(
                              height: 1,
                              thickness: 1,
                              color: colors.border,
                              indent: 68,
                            ),
                        ],
                      );
                    }),
                  ),
                ),

              if (canManagePermissions && visibleModules.isNotEmpty) ...[
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: OutlinedButton.icon(
                          onPressed: (state.isSaving || !state.hasChanges)
                              ? null
                              : () {
                                  notifier.resetPermissions();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Permissions reset to last saved state',
                                      ),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                          icon: const Icon(Icons.restart_alt_rounded, size: 19),
                          label: const Text(
                            'Reset',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.textPrimary,
                            side: BorderSide(color: colors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: state.isSaving
                              ? null
                              : () async {
                                  final success = await notifier
                                      .savePermissions();
                                  if (context.mounted) {
                                    final updatedState = ref.read(
                                      staffPermissionsNotifierProvider(
                                        staff.staffId,
                                      ),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          success
                                              ? 'Permissions saved successfully'
                                              : (updatedState.errorMessage ??
                                                    'Save failed'),
                                        ),
                                        backgroundColor: success
                                            ? colors.brandPrimary
                                            : colors.danger,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                },
                          icon: state.isSaving
                              ? SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.save_outlined, size: 19),
                          label: Text(
                            state.isSaving ? 'Saving...' : 'Save Permissions',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.brandPrimary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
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
      ),
    );
  }
}
