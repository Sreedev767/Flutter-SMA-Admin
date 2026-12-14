import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../core/adaptive/domain/policies/permission_policy.dart';
import '../../domain/repositories/i_staff_repository.dart';
import '../states/staff_tasks_state.dart';

class StaffTasksNotifier extends StateNotifier<StaffTasksState> {
  final IStaffRepository repository;
  final int propertyId;
  final int assignedStaffId;
  final RoleType activeRole;
  final int? authenticatedStaffId;
  final bool allowPropertyWide;

  StaffTasksNotifier({
    required this.repository,
    required this.propertyId,
    required this.assignedStaffId,
    this.activeRole = RoleType.staff,
    this.authenticatedStaffId,
    this.allowPropertyWide = false,
  }) : super(const StaffTasksState()) {
    loadTasks();
  }

  /// Dispatches to the appropriate task-loading flow without ever using
  /// `assignedStaffId <= 0` as an implicit personal-task fallback to property-wide tasks.
  Future<void> loadTasks() async {
    if (assignedStaffId > 0) {
      await loadStaffMemberTasks(assignedStaffId);
      return;
    }

    if (allowPropertyWide &&
        PermissionPolicy.canAccessPropertyWideTasks(activeRole)) {
      await loadPropertyTasks();
      return;
    }

    await loadPersonalTasks();
  }

  /// Loads property-wide cleaning tasks across all staff members.
  /// Strictly restricted to authorized management roles (`Admin`, `Owner`, `SuperAdmin`, `Manager`).
  Future<void> loadPropertyTasks() async {
    if (!PermissionPolicy.canAccessPropertyWideTasks(activeRole)) {
      state = state.copyWith(
        isLoading: false,
        tasks: const [],
        errorMessage:
            'Unauthorized: Property-wide cleaning tasks are restricted to management roles.',
      );
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final list = await repository.listPropertyTasks(propertyId: propertyId);
      if (!mounted) return;
      state = state.copyWith(isLoading: false, tasks: list);
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load property tasks: ${e.toString()}',
      );
    }
  }

  /// Loads tasks for a specific [targetStaffId].
  /// Never falls back to property-wide task loading if [targetStaffId] is invalid (`<= 0`),
  /// and prevents non-management roles from loading another staff member's tasks.
  Future<void> loadStaffMemberTasks([int? staffIdOverride]) async {
    final targetStaffId = staffIdOverride ?? assignedStaffId;
    if (targetStaffId <= 0) {
      state = state.copyWith(
        isLoading: false,
        tasks: const [],
        errorMessage:
            'Invalid staff identity: A valid staffId (> 0) is required to load individual staff tasks.',
      );
      return;
    }

    if (!PermissionPolicy.canAccessStaffTasks(
      activeRole,
      targetStaffId: targetStaffId,
      authenticatedStaffId: authenticatedStaffId,
    )) {
      state = state.copyWith(
        isLoading: false,
        tasks: const [],
        errorMessage: PermissionPolicy.isPersonalTaskEligibleRole(activeRole)
            ? 'Unauthorized: You cannot view another staff member\'s tasks, and personal task identity mapping (userId -> staffId) is not yet verified.'
            : 'Unauthorized to view cleaning tasks for this staff member.',
      );
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final list = await repository.listStaffTasks(
        propertyId: propertyId,
        assignedStaffId: targetStaffId,
      );
      if (!mounted) return;
      state = state.copyWith(isLoading: false, tasks: list);
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load tasks: ${e.toString()}',
      );
    }
  }

  /// Loads personal tasks for a logged-in Staff/Housekeeping user only when a
  /// verified [authenticatedStaffId] (`> 0`) exists. Never falls back to `listPropertyTasks()`.
  Future<void> loadPersonalTasks() async {
    final verifiedStaffId = authenticatedStaffId;
    if (verifiedStaffId == null || verifiedStaffId <= 0) {
      state = state.copyWith(
        isLoading: false,
        tasks: const [],
        errorMessage:
            'Personal task loading is unavailable until your login account is linked to a verified staffId.',
      );
      return;
    }

    await loadStaffMemberTasks(verifiedStaffId);
  }

  Future<void> loadWorkload(int roomId) async {
    if (!PermissionPolicy.canAssignCleaningTasks(activeRole)) {
      state = state.copyWith(
        isActionInProgress: false,
        errorMessage:
            'Unauthorized: Only management roles can inspect staff workload.',
      );
      return;
    }

    state = state.copyWith(isActionInProgress: true, errorMessage: null);
    try {
      final list = await repository.listStaffWorkload(
        propertyId: propertyId,
        roomId: roomId,
      );
      if (!mounted) return;
      state = state.copyWith(isActionInProgress: false, workloads: list);
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isActionInProgress: false,
        errorMessage: 'Failed to load workload: ${e.toString()}',
      );
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setStatusFilter(String? status) {
    state = state.copyWith(selectedStatusFilter: status);
  }

  Future<bool> assignTask({
    required int bookingId,
    required int bedId,
    required int roomId,
    required int staffId,
  }) async {
    if (!PermissionPolicy.canAssignCleaningTasks(activeRole)) {
      state = state.copyWith(
        isActionInProgress: false,
        errorMessage:
            'Unauthorized: Only management roles can assign cleaning tasks.',
      );
      return false;
    }

    state = state.copyWith(
      isActionInProgress: true,
      errorMessage: null,
      successMessage: null,
    );
    try {
      final result = await repository.assignCleaningTask(
        propertyId: propertyId,
        bookingId: bookingId,
        bedId: bedId,
        roomId: roomId,
        assignedStaffId: staffId,
      );
      if (!mounted) return true;
      state = state.copyWith(isActionInProgress: false, successMessage: result);
      await loadTasks();
      return true;
    } catch (e) {
      if (!mounted) return false;
      state = state.copyWith(
        isActionInProgress: false,
        errorMessage: 'Failed to assign task: ${e.toString()}',
      );
      return false;
    }
  }

  Future<bool> cancelTask(int cleaningId) async {
    if (!PermissionPolicy.canCancelCleaningTasks(activeRole)) {
      state = state.copyWith(
        isActionInProgress: false,
        errorMessage:
            'Unauthorized: Only management roles can cancel cleaning tasks.',
      );
      return false;
    }

    state = state.copyWith(
      isActionInProgress: true,
      errorMessage: null,
      successMessage: null,
    );
    try {
      final result = await repository.cancelCleaningTask(
        cleaningId: cleaningId,
      );
      if (!mounted) return true;
      state = state.copyWith(isActionInProgress: false, successMessage: result);
      await loadTasks();
      return true;
    } catch (e) {
      if (!mounted) return false;
      state = state.copyWith(
        isActionInProgress: false,
        errorMessage: 'Failed to cancel task: ${e.toString()}',
      );
      return false;
    }
  }

  Future<bool> completeTask(int cleaningId) async {
    if (!PermissionPolicy.canCompleteCleaningTasks(
      activeRole,
      targetStaffId: assignedStaffId > 0 ? assignedStaffId : null,
      authenticatedStaffId: authenticatedStaffId,
    )) {
      state = state.copyWith(
        isActionInProgress: false,
        errorMessage: 'Unauthorized to complete this cleaning task.',
      );
      return false;
    }

    state = state.copyWith(
      isActionInProgress: true,
      errorMessage: null,
      successMessage: null,
    );
    try {
      final result = await repository.completeCleaningTask(
        cleaningId: cleaningId,
      );
      if (!mounted) return true;
      state = state.copyWith(isActionInProgress: false, successMessage: result);
      await loadTasks();
      return true;
    } catch (e) {
      if (!mounted) return false;
      state = state.copyWith(
        isActionInProgress: false,
        errorMessage: 'Failed to complete task: ${e.toString()}',
      );
      return false;
    }
  }
}
