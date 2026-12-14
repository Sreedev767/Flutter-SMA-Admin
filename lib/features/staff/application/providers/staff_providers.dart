import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/adaptive/domain/policies/permission_policy.dart';
import '../../../../core/connectivity/connectivity_notifier.dart';
import '../../../../core/security/permissions/permissions_provider.dart';
import '../../../authentication/application/auth_notifier.dart';
import '../../../dashboard/application/dashboard_notifier.dart';
import '../../../report/application/providers/report_providers.dart';
import '../../domain/entities/staff_member.dart';
import '../../domain/repositories/i_staff_repository.dart';
import '../../infrastructure/datasources/staff_remote_data_source.dart';
import '../../infrastructure/repositories/staff_repository_impl.dart';
import '../notifiers/staff_attendance_notifier.dart';
import '../notifiers/staff_directory_notifier.dart';
import '../notifiers/staff_form_notifier.dart';
import '../notifiers/staff_permissions_notifier.dart';
import '../notifiers/staff_salary_notifier.dart';
import '../notifiers/staff_tasks_notifier.dart';
import '../states/staff_attendance_state.dart';
import '../states/staff_directory_state.dart';
import '../states/staff_form_state.dart';
import '../states/staff_permissions_state.dart';
import '../states/staff_salary_state.dart';
import '../states/staff_tasks_state.dart';

final staffRemoteDataSourceProvider = Provider<IStaffRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return StaffRemoteDataSource(dio: dio);
});

final staffRepositoryProvider = Provider<IStaffRepository>((ref) {
  final remoteDataSource = ref.watch(staffRemoteDataSourceProvider);
  final connectivity = ref.watch(connectivityServiceProvider);
  final offlineQueue = ref.watch(prioritizedOfflineQueueProvider);
  return StaffRepositoryImpl(
    remoteDataSource: remoteDataSource,
    connectivityService: connectivity,
    offlineQueue: offlineQueue,
  );
});

final staffDirectoryNotifierProvider =
    StateNotifierProvider.autoDispose<
      StaffDirectoryNotifier,
      StaffDirectoryState
    >((ref) {
      final repository = ref.watch(staffRepositoryProvider);
      final propertyId = ref.watch(currentPropertyIdProvider);
      return StaffDirectoryNotifier(
        repository: repository,
        propertyId: propertyId,
      );
    });

final staffFormNotifierProvider =
    StateNotifierProvider.autoDispose<StaffFormNotifier, StaffFormState>((ref) {
      final repository = ref.watch(staffRepositoryProvider);
      final propertyId = ref.watch(currentPropertyIdProvider);
      return StaffFormNotifier(repository: repository, propertyId: propertyId);
    });

final staffPermissionsNotifierProvider = StateNotifierProvider.autoDispose
    .family<StaffPermissionsNotifier, StaffPermissionsState, int>((
      ref,
      staffId,
    ) {
      final repository = ref.watch(staffRepositoryProvider);
      final propertyId = ref.watch(currentPropertyIdProvider);
      final authState = ref.watch(authNotifierProvider);
      final dashboardRole = ref.watch(
        dashboardNotifierProvider.select((s) => s.workspaceContext.role),
      );
      final activeRole = PermissionPolicy.resolveUserRole(
        authState.user,
        fallback: dashboardRole,
      );
      final livePerms = ref.watch(permissionsProvider).valueOrNull;
      return StaffPermissionsNotifier(
        repository: repository,
        propertyId: propertyId,
        staffId: staffId,
        activeRole: activeRole,
        isOwnerOverride: livePerms?.isOwner ?? false,
      );
    });

final staffSalaryNotifierProvider = StateNotifierProvider.autoDispose
    .family<StaffSalaryNotifier, StaffSalaryState, int>((ref, staffId) {
      final repository = ref.watch(staffRepositoryProvider);
      final propertyId = ref.watch(currentPropertyIdProvider);
      final authState = ref.watch(authNotifierProvider);
      final dashboardRole = ref.watch(
        dashboardNotifierProvider.select((s) => s.workspaceContext.role),
      );
      final activeRole = PermissionPolicy.resolveUserRole(
        authState.user,
        fallback: dashboardRole,
      );
      return StaffSalaryNotifier(
        repository: repository,
        propertyId: propertyId,
        staffId: staffId,
        activeRole: activeRole,
      );
    });

final staffTasksNotifierProvider = StateNotifierProvider.autoDispose
    .family<StaffTasksNotifier, StaffTasksState, int>((ref, staffId) {
      final repository = ref.watch(staffRepositoryProvider);
      final propertyId = ref.watch(currentPropertyIdProvider);
      final authState = ref.watch(authNotifierProvider);
      final dashboardRole = ref.watch(
        dashboardNotifierProvider.select((s) => s.workspaceContext.role),
      );
      final activeRole = PermissionPolicy.resolveUserRole(
        authState.user,
        fallback: dashboardRole,
      );
      final allowPropertyWide =
          staffId <= 0 &&
          PermissionPolicy.canAccessPropertyWideTasks(activeRole);
      return StaffTasksNotifier(
        repository: repository,
        propertyId: propertyId,
        assignedStaffId: staffId,
        activeRole: activeRole,
        allowPropertyWide: allowPropertyWide,
      );
    });

final staffAttendanceNotifierProvider = StateNotifierProvider.autoDispose
    .family<StaffAttendanceNotifier, StaffAttendanceState, int>((ref, staffId) {
      final repository = ref.watch(staffRepositoryProvider);
      final propertyId = ref.watch(currentPropertyIdProvider);
      return StaffAttendanceNotifier(
        repository: repository,
        propertyId: propertyId,
        staffId: staffId,
      );
    });

/// Resolves a [StaffMember] by URL path parameter [staffId] (`BUG-22`).
///
/// 1. Checks cached directory items first when `staffDirectoryNotifierProvider`
///    is already active (instant transition from `/staff`).
/// 2. Falls back to `repository.getStaff(propertyId: propertyId, staffId: staffId)`
///    on direct URL loads / Web refreshes.
/// Returns `null` when invalid or missing — never fabricates a dummy staff member.
final staffByIdProvider = FutureProvider.autoDispose.family<StaffMember?, int>((
  ref,
  staffId,
) async {
  if (staffId <= 0) return null;

  if (ref.exists(staffDirectoryNotifierProvider)) {
    final directoryState = ref.read(staffDirectoryNotifierProvider);
    for (final member in directoryState.staffMembers) {
      if (member.staffId == staffId) return member;
    }
  }

  final propertyId = ref.watch(currentPropertyIdProvider);
  if (propertyId <= 0) return null;

  final repository = ref.watch(staffRepositoryProvider);
  final fetched = await repository.getStaff(
    propertyId: propertyId,
    staffId: staffId,
  );
  for (final member in fetched) {
    if (member.staffId == staffId) return member;
  }
  return null;
});
