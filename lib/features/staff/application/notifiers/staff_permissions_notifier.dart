import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../core/adaptive/domain/policies/permission_policy.dart';
import '../../domain/entities/staff_permission.dart';
import '../../domain/repositories/i_staff_repository.dart';
import '../states/staff_permissions_state.dart';

class StaffPermissionsNotifier extends StateNotifier<StaffPermissionsState> {
  final IStaffRepository repository;
  final int propertyId;
  final int staffId;
  final RoleType activeRole;

  /// When provided from live `permissionsProvider`, enforces Owner-only
  /// permission editing (Manager strictly read-only).
  final bool? isOwnerOverride;

  StaffPermissionsNotifier({
    required this.repository,
    required this.propertyId,
    required this.staffId,
    this.activeRole = RoleType.staff,
    this.isOwnerOverride,
  }) : super(const StaffPermissionsState()) {
    loadPermissions();
  }

  bool get canManagePermissions {
    if (isOwnerOverride != null) {
      return isOwnerOverride! &&
          PermissionPolicy.canManageStaffPermissions(activeRole);
    }
    return PermissionPolicy.canManageStaffPermissions(activeRole);
  }

  Future<void> loadPermissions() async {
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      successMessage: null,
    );
    try {
      final list = await repository.listStaffPermissions(
        staffId: staffId,
        propertyId: propertyId,
      );
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        permissions: list,
        initialPermissions: list,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load permissions: ${e.toString()}',
      );
    }
  }

  StaffPermission _applyToggleToItem(
    StaffPermission item,
    String toggleType,
    bool value,
  ) {
    if (toggleType == 'all') {
      return item.toggleAll(value);
    }
    bool nextView = toggleType == 'view' ? value : item.canView;
    bool nextAdd = toggleType == 'add' ? value : item.canAdd;
    bool nextEdit = toggleType == 'edit' ? value : item.canEdit;
    bool nextDelete = toggleType == 'delete' ? value : item.canDelete;

    // Enabling add/edit/delete requires view access; disabling view clears sub-actions.
    if ((toggleType == 'add' ||
            toggleType == 'edit' ||
            toggleType == 'delete') &&
        value) {
      nextView = true;
    } else if (toggleType == 'view' && !value) {
      nextAdd = false;
      nextEdit = false;
      nextDelete = false;
    }

    final updatedChildren = item.children.isNotEmpty
        ? item.children
              .map((c) => _applyToggleToItem(c, toggleType, value))
              .toList()
        : item.children;

    return item.copyWith(
      canView: nextView,
      canAdd: nextAdd,
      canEdit: nextEdit,
      canDelete: nextDelete,
      children: updatedChildren,
    );
  }

  void updatePermissionToggle({
    required int menuId,
    required String toggleType, // 'view', 'add', 'edit', 'delete', 'all'
    required bool value,
  }) {
    if (!canManagePermissions) {
      return;
    }

    List<StaffPermission> updateList(List<StaffPermission> currentList) {
      return currentList.map((item) {
        if (item.menuId == menuId) {
          return _applyToggleToItem(item, toggleType, value);
        } else if (item.children.isNotEmpty) {
          final updatedChildren = updateList(item.children);
          if (updatedChildren != item.children) {
            // Synchronize parent flags with updated child permissions
            final anyChildView = updatedChildren.any(
              (c) => c.canView || c.canAdd || c.canEdit || c.canDelete,
            );
            final anyChildAdd = updatedChildren.any((c) => c.canAdd);
            final anyChildEdit = updatedChildren.any((c) => c.canEdit);
            final anyChildDelete = updatedChildren.any((c) => c.canDelete);
            return item.copyWith(
              canView: anyChildView,
              canAdd: anyChildAdd,
              canEdit: anyChildEdit,
              canDelete: anyChildDelete,
              children: updatedChildren,
            );
          }
        }
        return item;
      }).toList();
    }

    state = state.copyWith(
      permissions: updateList(state.permissions),
      errorMessage: null,
      successMessage: null,
    );
  }

  /// Restores any unsaved permission edits back to the last loaded/saved backend state.
  void resetPermissions() {
    if (!canManagePermissions) {
      return;
    }
    state = state.copyWith(
      permissions: state.initialPermissions,
      errorMessage: null,
      successMessage: 'Changes reset to last saved permissions.',
    );
  }

  Future<bool> savePermissions() async {
    if (!canManagePermissions) {
      state = state.copyWith(
        isSaving: false,
        errorMessage:
            'Read-only mode: Only the Property Owner can modify staff permissions.',
      );
      return false;
    }

    state = state.copyWith(
      isSaving: true,
      errorMessage: null,
      successMessage: null,
    );
    try {
      final result = await repository.saveStaffPermissions(
        staffId: staffId,
        propertyId: propertyId,
        permissions: state.permissions,
      );
      if (!mounted) return true;
      state = state.copyWith(
        isSaving: false,
        successMessage: result,
        initialPermissions: state.permissions,
      );
      return true;
    } catch (e) {
      if (!mounted) return false;
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Failed to save permissions: ${e.toString()}',
      );
      return false;
    }
  }
}
