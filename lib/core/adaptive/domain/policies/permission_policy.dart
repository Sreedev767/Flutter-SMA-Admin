import '../../../../features/authentication/domain/entities/user_model.dart';
import '../entities/adaptive_enums.dart';
import '../entities/visibility_definition.dart';
import '../entities/workspace_context.dart';

class PermissionPolicy {
  const PermissionPolicy();

  /// Resolves [RoleType] from the authenticated [UserModel] without allowing
  /// generic `isStaff` flags to overwrite specific roles such as Manager,
  /// Accountant, Receptionist, Housekeeping, FoodManager, or Security.
  static RoleType resolveUserRole(
    UserModel user, {
    RoleType fallback = RoleType.staff,
  }) {
    if (user.isSuperSuperAdmin || user.isSuperAdmin) {
      return RoleType.superAdmin;
    }

    final normalizedRole = user.role.toLowerCase().trim();
    if (normalizedRole.isNotEmpty) {
      switch (normalizedRole) {
        case 'superadmin':
        case 'super_admin':
          return RoleType.superAdmin;
        case 'owner':
          return RoleType.owner;
        case 'admin':
          return RoleType.admin;
        case 'manager':
          return RoleType.manager;
        case 'accountant':
          return RoleType.accountant;
        case 'receptionist':
          return RoleType.receptionist;
        case 'housekeeping':
          return RoleType.housekeeping;
        case 'foodmanager':
        case 'food_manager':
          return RoleType.foodManager;
        case 'security':
          return RoleType.security;
        case 'staff':
          return RoleType.staff;
      }
    }

    if (user.isAdmin) {
      return RoleType.admin;
    }
    if (user.isStaff) {
      return RoleType.staff;
    }
    if (normalizedRole.isNotEmpty) {
      return RoleType.fromString(user.role);
    }
    return fallback;
  }

  /// Whether [role] belongs to the administrative / property-management tier.
  static bool isManagementRole(RoleType role) {
    return role == RoleType.superAdmin ||
        role == RoleType.owner ||
        role == RoleType.admin ||
        role == RoleType.manager;
  }

  /// Whether [role] is an operational staff role (renders shift/attendance view).
  static bool isOperationalStaffRole(RoleType role) {
    return role == RoleType.staff ||
        role == RoleType.receptionist ||
        role == RoleType.housekeeping ||
        role == RoleType.foodManager ||
        role == RoleType.security;
  }

  /// Administrative access to the Staff Directory (`/staff`, `/staff/add`, `/staff/details`).
  static bool canAccessStaffDirectory(RoleType role) {
    return role == RoleType.superAdmin ||
        role == RoleType.owner ||
        role == RoleType.admin ||
        role == RoleType.manager;
  }

  /// Whether [role] can view a staff member's menu permissions (`/staff/permissions`).
  static bool canViewStaffPermissions(RoleType role) {
    return role == RoleType.superAdmin ||
        role == RoleType.owner ||
        role == RoleType.admin ||
        role == RoleType.manager;
  }

  /// Whether [role] can modify and save staff menu permissions.
  /// Distinguished from [canViewStaffPermissions] so Managers do not automatically
  /// receive full permission-granting authority unless explicitly permitted.
  static bool canManageStaffPermissions(RoleType role) {
    return role == RoleType.superAdmin ||
        role == RoleType.owner ||
        role == RoleType.admin;
  }

  /// Whether [role] can view staff salary history and summary (`/staff/salary`).
  static bool canViewStaffSalary(RoleType role) {
    return role == RoleType.superAdmin ||
        role == RoleType.owner ||
        role == RoleType.admin ||
        role == RoleType.manager ||
        role == RoleType.accountant;
  }

  /// Whether [role] can access `/staff/salary` for a specific [staffId].
  /// Rejects missing or non-positive [staffId] values so `/staff/salary` never
  /// silently falls back to `staffId = 0`.
  static bool canAccessStaffSalaryForMember(
    RoleType role, {
    required int? staffId,
  }) {
    if (!canViewStaffSalary(role)) return false;
    return staffId != null && staffId > 0;
  }

  /// Whether [role] can record/disburse new staff salary payments.
  static bool canManageStaffSalary(RoleType role) {
    return role == RoleType.superAdmin ||
        role == RoleType.owner ||
        role == RoleType.admin ||
        role == RoleType.accountant;
  }

  /// Whether [role] is authorized to load property-wide cleaning tasks across
  /// all staff members (`listPropertyTasks`).
  /// Strictly limited to management roles; Staff and Housekeeping are excluded.
  static bool canAccessPropertyWideTasks(RoleType role) {
    return isManagementRole(role);
  }

  /// Whether [role] is authorized to inspect or load tasks for an arbitrary
  /// staff member (`targetStaffId`).
  /// Strictly limited to management roles; Staff and Housekeeping cannot view
  /// another employee's tasks via route parameters or `state.extra`.
  static bool canSelectArbitraryStaffTasks(RoleType role) {
    return isManagementRole(role);
  }

  /// Access to Staff Cleaning Tasks (`/staff/tasks`), separated between
  /// management property-wide/per-staff oversight and personal task access.
  ///
  /// - Management roles (`superAdmin`, `owner`, `admin`, `manager`) can access
  ///   both property-wide tasks (`targetStaffId == null || targetStaffId <= 0`)
  ///   and specific staff member tasks (`targetStaffId > 0`).
  /// - `housekeeping` and `staff` roles are blocked from property-wide task
  ///   aggregation (`targetStaffId == null || targetStaffId <= 0`) and blocked
  ///   from viewing any other employee's tasks. Until backend `userId -> staffId`
  ///   identity mapping provides a verified [authenticatedStaffId], personal
  ///   task loading is also blocked.
  static bool canAccessStaffTasks(
    RoleType role, {
    int? targetStaffId,
    int? authenticatedStaffId,
  }) {
    if (isManagementRole(role)) {
      return true;
    }
    if (role == RoleType.housekeeping || role == RoleType.staff) {
      if (targetStaffId == null || targetStaffId <= 0) {
        return false;
      }
      if (authenticatedStaffId == null || authenticatedStaffId <= 0) {
        return false;
      }
      return targetStaffId == authenticatedStaffId;
    }
    return false;
  }

  /// Whether [role] belongs to a role family that will use personal task views
  /// once backend `userId -> staffId` mapping is available.
  static bool isPersonalTaskEligibleRole(RoleType role) {
    return role == RoleType.housekeeping || role == RoleType.staff;
  }

  /// Whether [role] can check staff workload and assign cleaning tasks.
  static bool canAssignCleaningTasks(RoleType role) {
    return isManagementRole(role);
  }

  /// Whether [role] can mark a cleaning task as completed for [targetStaffId].
  static bool canCompleteCleaningTasks(
    RoleType role, {
    int? targetStaffId,
    int? authenticatedStaffId,
  }) {
    return canAccessStaffTasks(
      role,
      targetStaffId: targetStaffId,
      authenticatedStaffId: authenticatedStaffId,
    );
  }

  /// Whether [role] can cancel an assigned cleaning task.
  static bool canCancelCleaningTasks(RoleType role) {
    return isManagementRole(role);
  }

  /// Whether [role] can view and mark staff attendance in Staff Management.
  static bool canManageStaffAttendance(RoleType role) {
    return role == RoleType.superAdmin ||
        role == RoleType.owner ||
        role == RoleType.admin ||
        role == RoleType.manager;
  }

  /// Default permission set associated with each [RoleType].
  static Set<String> defaultPermissionsForRole(RoleType role) {
    switch (role) {
      case RoleType.superAdmin:
      case RoleType.owner:
      case RoleType.admin:
        return const {
          'dashboard.view',
          'bookings.manage',
          'payments.manage',
          'staff.manage',
          'staff.permissions.manage',
          'staff.salary.view',
          'staff.salary.manage',
          'staff.tasks.view',
          'staff.tasks.manage',
          'staff.attendance.manage',
          'reports.view',
          'reports.financial.view',
          'reports.operational.view',
          'reports.guest.view',
          'analytics.view',
        };
      case RoleType.manager:
        return const {
          'dashboard.view',
          'bookings.manage',
          'payments.manage',
          'staff.manage',
          'staff.salary.view',
          'staff.tasks.view',
          'staff.tasks.manage',
          'staff.attendance.manage',
          'reports.view',
          'reports.financial.view',
          'reports.operational.view',
          'reports.guest.view',
          'analytics.view',
        };
      case RoleType.accountant:
        return const {
          'dashboard.view',
          'payments.manage',
          'staff.salary.view',
          'staff.salary.manage',
          'reports.view',
          'reports.financial.view',
          'reports.guest.view',
          'analytics.view',
        };
      case RoleType.receptionist:
        return const {
          'dashboard.view',
          'bookings.manage',
          'payments.manage',
          'reports.view',
          'reports.operational.view',
          'reports.guest.view',
        };
      case RoleType.housekeeping:
        return const {'dashboard.view', 'staff.tasks.view'};
      case RoleType.foodManager:
      case RoleType.security:
      case RoleType.staff:
        return const {
          'dashboard.view',
          'staff.tasks.view',
          'reports.view',
          'reports.operational.view',
        };
    }
  }

  bool isComponentVisible(
    VisibilityDefinition definition,
    WorkspaceContext context,
  ) {
    if (definition.allowedRoles.isNotEmpty &&
        !definition.allowedRoles.contains(context.role)) {
      return false;
    }
    if (definition.allowedPropertyTypes.isNotEmpty &&
        !definition.allowedPropertyTypes.contains(context.propertyType)) {
      return false;
    }
    if (definition.requiredPermissions.isNotEmpty &&
        !definition.requiredPermissions.every(
          (p) => context.hasPermission(p),
        )) {
      return false;
    }
    if (definition.requiredFeatureFlags.isNotEmpty &&
        !definition.requiredFeatureFlags.every(
          (f) => context.isFeatureEnabled(f),
        )) {
      return false;
    }
    return true;
  }
}
