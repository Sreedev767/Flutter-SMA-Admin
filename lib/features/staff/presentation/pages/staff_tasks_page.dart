import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/adaptive/domain/policies/permission_policy.dart';
import '../../../../core/connectivity/connectivity_guard.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../../core/design_system/components/inputs/app_search_bar.dart';
import '../../../../core/design_system/layouts/page_header.dart';
import '../../../../core/design_system/layouts/page_scaffold.dart';
import '../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../../dashboard/application/dashboard_notifier.dart';
import '../../../report/application/providers/report_providers.dart';
import '../../../report/domain/entities/active_booking.dart';
import '../../../report/domain/filters/report_filter.dart';
import '../../application/providers/staff_providers.dart';
import '../../domain/entities/staff_member.dart';
import '../widgets/cleaning_task_card.dart';

class StaffTasksPage extends ConsumerWidget {
  final StaffMember? staff;

  const StaffTasksPage({super.key, this.staff});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.semanticColors;
    final authState = ref.watch(authNotifierProvider);
    final dashboardRole = ref.watch(
      dashboardNotifierProvider.select((s) => s.workspaceContext.role),
    );
    final activeRole = PermissionPolicy.resolveUserRole(
      authState.user,
      fallback: dashboardRole,
    );

    final int? authenticatedStaffId = ref.watch(resolvedStaffIdProvider);
    final int? targetStaffId = (staff != null && staff!.staffId > 0)
        ? staff!.staffId
        : null;
    final bool isAuthorized = PermissionPolicy.canAccessStaffTasks(
      activeRole,
      targetStaffId: targetStaffId,
      authenticatedStaffId: authenticatedStaffId,
    );

    if (!isAuthorized) {
      final isPersonalRole = PermissionPolicy.isPersonalTaskEligibleRole(
        activeRole,
      );
      return ConnectivityGuard(
        child: PageScaffold(
          header: PageHeader(
            title: 'Cleaning Tasks',
            subtitle: 'Task access verification',
            onBackTap: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/dashboard');
              }
            },
          ),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.lock_person_outlined,
                      size: 40,
                      color: colors.warning,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isPersonalRole
                          ? 'Personal Task View Unavailable'
                          : 'Access Restricted',
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isPersonalRole
                          ? 'Personal task loading is blocked until your login account (userId) is linked to a verified staff profile (staffId). Property-wide cleaning tasks and other employees\' tasks are restricted to management roles.'
                          : 'You do not have permission to view cleaning tasks.',
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final int effectiveStaffId = targetStaffId ?? 0;
    final state = ref.watch(staffTasksNotifierProvider(effectiveStaffId));
    final notifier = ref.read(
      staffTasksNotifierProvider(effectiveStaffId).notifier,
    );

    final canAssignTasks = PermissionPolicy.canAssignCleaningTasks(activeRole);
    final canCancelTasks = PermissionPolicy.canCancelCleaningTasks(activeRole);
    final canCompleteTasks = PermissionPolicy.canCompleteCleaningTasks(
      activeRole,
      targetStaffId: targetStaffId,
      authenticatedStaffId: authenticatedStaffId,
    );
    final isPropertyWide = targetStaffId == null;
    final displayStaff =
        staff ?? const StaffMember(fullName: 'All Staff', mobile: '');

    return ConnectivityGuard(
      child: PageScaffold(
        header: PageHeader(
          title: 'Cleaning Tasks',
          subtitle: isPropertyWide
              ? 'Property-wide housekeeping tasks & staff workload'
              : '${displayStaff.fullName}\'s assigned tasks',
          onBackTap: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/dashboard');
            }
          },
        ),
        body: RefreshIndicator(
          onRefresh: () => notifier.loadTasks(),
          color: colors.brandPrimary,
          backgroundColor: colors.surfaceContainer,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Input Bar with Filter trigger
                AppSearchBar(
                  hintText: 'Search Room, Staff, Status, Date...',
                  onChanged: (val) => notifier.setSearchQuery(val),
                  onFilterTap: () {
                    _showFilterBottomSheet(
                      context,
                      notifier,
                      state.selectedStatusFilter,
                    );
                  },
                ),
                const SizedBox(height: 12),

                // Status Filter Chips (All, Pending, Completed, Cancelled)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'Pending', 'Completed', 'Cancelled'].map((
                      filterLabel,
                    ) {
                      final isSelected =
                          (filterLabel == 'All' &&
                              (state.selectedStatusFilter == null ||
                                  state.selectedStatusFilter!.isEmpty)) ||
                          state.selectedStatusFilter == filterLabel;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(filterLabel),
                          selected: isSelected,
                          onSelected: (_) {
                            notifier.setStatusFilter(
                              filterLabel == 'All' ? null : filterLabel,
                            );
                          },
                          selectedColor: colors.brandPrimary.withValues(
                            alpha: 0.2,
                          ),
                          backgroundColor: colors.surfaceContainer,
                          side: BorderSide(
                            color: isSelected
                                ? colors.brandPrimary
                                : colors.border,
                          ),
                          labelStyle: TextStyle(
                            color: isSelected
                                ? colors.brandPrimary
                                : colors.textSecondary,
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),

                if (canAssignTasks) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      key: const Key('staff_tasks_assign_button'),
                      onPressed: () {
                        showAssignCleaningTaskSheet(
                          context: context,
                          ref: ref,
                          defaultStaff: displayStaff,
                        );
                      },
                      icon: const Icon(Icons.assignment_ind_outlined, size: 18),
                      label: const Text(
                        'Check Workload & Assign Cleaning Task',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.brandPrimary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ] else
                  const SizedBox(height: 8),

                // Tasks List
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
                else if (state.filteredTasks.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(40),
                    child: Center(
                      child: Text(
                        'No cleaning tasks assigned.',
                        style: TextStyle(color: colors.textMuted),
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.filteredTasks.length,
                    itemBuilder: (context, index) {
                      final task = state.filteredTasks[index];
                      return CleaningTaskCard(
                        task: task,
                        onCancel: canCancelTasks
                            ? () async {
                                final success = await notifier.cancelTask(
                                  task.cleaningId,
                                );
                                if (context.mounted && success) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Task cancelled'),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              }
                            : null,
                        onComplete: canCompleteTasks
                            ? () async {
                                final success = await notifier.completeTask(
                                  task.cleaningId,
                                );
                                if (context.mounted && success) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Text('Task completed'),
                                      backgroundColor: colors.brandPrimary,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              }
                            : null,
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

  void _showFilterBottomSheet(
    BuildContext context,
    dynamic notifier,
    String? currentFilter,
  ) {
    final colors = context.semanticColors;
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      backgroundColor: colors.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        final filters = ['All', 'Pending', 'Completed', 'Cancelled'];
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filter Tasks by Status',
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ...filters.map((f) {
                  final isSelected =
                      (f == 'All' &&
                          (currentFilter == null || currentFilter.isEmpty)) ||
                      (f == currentFilter);
                  return ListTile(
                    title: Text(
                      f,
                      style: TextStyle(
                        color: isSelected
                            ? colors.brandPrimary
                            : colors.textPrimary,
                      ),
                    ),
                    trailing: isSelected
                        ? Icon(Icons.check_rounded, color: colors.brandPrimary)
                        : null,
                    onTap: () {
                      notifier.setStatusFilter(f == 'All' ? null : f);
                      Navigator.pop(sheetContext);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}

bool _isAssignCleaningSheetOpen = false;

/// Opens the existing task assignment & workload modal bottom sheet workflow.
void showAssignCleaningTaskSheet({
  required BuildContext context,
  required WidgetRef ref,
  required StaffMember defaultStaff,
}) {
  if (_isAssignCleaningSheetOpen) return;
  _isAssignCleaningSheetOpen = true;

  showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.semanticColors.surfaceContainer,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) =>
        _AssignCleaningTaskSheet(parentStaffId: defaultStaff.staffId),
  ).whenComplete(() {
    _isAssignCleaningSheetOpen = false;
  });
}

class _AssignCleaningTaskSheet extends ConsumerStatefulWidget {
  final int parentStaffId;

  const _AssignCleaningTaskSheet({required this.parentStaffId});

  @override
  ConsumerState<_AssignCleaningTaskSheet> createState() =>
      _AssignCleaningTaskSheetState();
}

class _AssignCleaningTaskSheetState
    extends ConsumerState<_AssignCleaningTaskSheet> {
  final _roomIdController = TextEditingController();
  final _bookingIdController = TextEditingController();
  final _bedIdController = TextEditingController(text: '0');

  int? _selectedStaffId;
  List<ActiveBooking> _activeBookings = const [];
  bool _loadingBookings = false;

  @override
  void initState() {
    super.initState();
    if (widget.parentStaffId > 0) {
      _selectedStaffId = widget.parentStaffId;
    }
    _loadActiveBookings();
  }

  Future<void> _loadActiveBookings() async {
    setState(() => _loadingBookings = true);
    try {
      final propertyId = ref.read(currentPropertyIdProvider);
      final reportRepo = ref.read(reportRepositoryProvider);
      final result = await reportRepo.getActiveBookings(
        ReportFilter(propertyId: propertyId),
      );
      if (!mounted) return;
      result.fold(
        (_) => setState(() => _loadingBookings = false),
        (paginated) => setState(() {
          _activeBookings = paginated.items;
          _loadingBookings = false;
        }),
      );
    } catch (_) {
      if (mounted) {
        setState(() => _loadingBookings = false);
      }
    }
  }

  @override
  void dispose() {
    _roomIdController.dispose();
    _bookingIdController.dispose();
    _bedIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final tasksState = ref.watch(
      staffTasksNotifierProvider(widget.parentStaffId),
    );
    final tasksNotifier = ref.read(
      staffTasksNotifierProvider(widget.parentStaffId).notifier,
    );
    final directoryState = ref.watch(staffDirectoryNotifierProvider);

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Workload & Task Assignment',
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close_rounded, color: colors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (_loadingBookings)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Loading active room bookings...',
                  style: TextStyle(color: colors.textSecondary, fontSize: 12),
                ),
              )
            else if (_activeBookings.isNotEmpty) ...[
              Text(
                'Select Active Room Booking (Auto-fills Room & Booking ID)',
                style: TextStyle(
                  color: colors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<ActiveBooking>(
                    hint: Text(
                      'Choose from active bookings',
                      style: TextStyle(color: colors.textMuted, fontSize: 13),
                    ),
                    dropdownColor: colors.surfaceContainer,
                    isExpanded: true,
                    items: _activeBookings.map((b) {
                      return DropdownMenuItem(
                        value: b,
                        child: Text(
                          'Room ${b.roomNumber} (RoomID: ${b.roomId}) · Booking #${b.bookingId}',
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontSize: 13,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (b) {
                      if (b != null) {
                        final selectedRoomId = b.roomId ?? 0;
                        final selectedBedId = b.bedId ?? 0;
                        setState(() {
                          _roomIdController.text = selectedRoomId > 0
                              ? selectedRoomId.toString()
                              : '';
                          _bookingIdController.text = b.bookingId.toString();
                          _bedIdController.text = selectedBedId.toString();
                        });
                        if (selectedRoomId > 0) {
                          tasksNotifier.loadWorkload(selectedRoomId);
                        }
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _roomIdController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: colors.textPrimary, fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'Room ID',
                      labelStyle: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 12,
                      ),
                      filled: true,
                      fillColor: colors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: tasksState.isActionInProgress
                      ? null
                      : () {
                          final roomId = int.tryParse(
                            _roomIdController.text.trim(),
                          );
                          if (roomId != null && roomId > 0) {
                            tasksNotifier.loadWorkload(roomId);
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.surface,
                    foregroundColor: colors.textPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: colors.border),
                    ),
                  ),
                  child: const Text('Check Workload'),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (tasksState.workloads.isNotEmpty) ...[
              Text(
                'Staff Workload for Room:',
                style: TextStyle(
                  color: colors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              ...tasksState.workloads.map((w) {
                final isSelected = _selectedStaffId == w.staffId;
                return InkWell(
                  onTap: () => setState(() => _selectedStaffId = w.staffId),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colors.brandPrimary.withValues(alpha: 0.12)
                          : colors.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? colors.brandPrimary : colors.border,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${w.fullName} (ID: ${w.staffId})',
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '${w.pendingTasks} pending tasks',
                          style: TextStyle(
                            color: colors.warning,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),
            ],

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _bookingIdController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: colors.textPrimary, fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'Booking ID',
                      labelStyle: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 12,
                      ),
                      filled: true,
                      fillColor: colors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _bedIdController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: colors.textPrimary, fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'Bed ID (0 for Room)',
                      labelStyle: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 12,
                      ),
                      filled: true,
                      fillColor: colors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (directoryState.staffMembers.isNotEmpty) ...[
              Text(
                'Assign Staff Member',
                style: TextStyle(
                  color: colors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value:
                        directoryState.staffMembers.any(
                          (s) => s.staffId == _selectedStaffId,
                        )
                        ? _selectedStaffId
                        : null,
                    hint: Text(
                      'Select staff member',
                      style: TextStyle(color: colors.textMuted, fontSize: 13),
                    ),
                    dropdownColor: colors.surfaceContainer,
                    isExpanded: true,
                    items: directoryState.staffMembers
                        .where((s) => s.staffId > 0)
                        .map((s) {
                          return DropdownMenuItem(
                            value: s.staffId,
                            child: Text(
                              '${s.fullName} (${s.role})',
                              style: TextStyle(
                                color: colors.textPrimary,
                                fontSize: 13,
                              ),
                            ),
                          );
                        })
                        .toList(),
                    onChanged: (val) {
                      setState(() => _selectedStaffId = val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: tasksState.isActionInProgress
                    ? null
                    : () async {
                        final roomId = int.tryParse(
                          _roomIdController.text.trim(),
                        );
                        final bookingId = int.tryParse(
                          _bookingIdController.text.trim(),
                        );
                        final bedId =
                            int.tryParse(_bedIdController.text.trim()) ?? 0;
                        final staffId = _selectedStaffId;

                        if (roomId == null ||
                            roomId <= 0 ||
                            bookingId == null ||
                            bookingId <= 0 ||
                            staffId == null ||
                            staffId <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(
                                'Please provide valid Room ID, Booking ID, and Staff Member',
                              ),
                              backgroundColor: colors.danger,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          return;
                        }

                        final success = await tasksNotifier.assignTask(
                          bookingId: bookingId,
                          bedId: bedId,
                          roomId: roomId,
                          staffId: staffId,
                        );
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              success
                                  ? 'Cleaning task assigned'
                                  : 'Failed to assign cleaning task',
                            ),
                            backgroundColor: success
                                ? colors.brandPrimary
                                : colors.danger,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.brandPrimary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  tasksState.isActionInProgress
                      ? 'Submitting...'
                      : 'Assign Cleaning Task',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
