import '../../domain/entities/cleaning_task.dart';
import '../../domain/entities/staff_attendance.dart';
import '../../domain/entities/staff_member.dart';
import '../../domain/entities/staff_menu_permission.dart';
import '../../domain/entities/staff_permission.dart';
import '../../domain/entities/staff_salary.dart';
import '../../domain/entities/staff_workload.dart';
import '../dto/cleaning_task_dto.dart';
import '../dto/staff_attendance_dto.dart';
import '../dto/staff_member_dto.dart';
import '../dto/staff_menu_permission_dto.dart';
import '../dto/staff_permission_dto.dart';
import '../dto/staff_salary_dto.dart';
import '../dto/staff_workload_dto.dart';

class StaffMappers {
  static StaffMember toStaffMember(StaffMemberDto dto) {
    return StaffMember(
      staffId: dto.staffId,
      fullName: dto.fullName,
      mobile: dto.mobile,
      email: dto.email,
      role: dto.role,
      staffDeptId: dto.staffDeptId,
      govtIdType: dto.govtIdType,
      joiningDate: dto.joiningDate,
      isActive: dto.isActive,
      propertyId: dto.propertyId,
      govtIdFilePath: dto.govtIdFilePath,
    );
  }

  static StaffAttendance toStaffAttendance(StaffAttendanceDto dto) {
    return StaffAttendance(
      attendanceId: dto.attendanceId,
      staffId: dto.staffId,
      staffName: dto.staffName,
      attendanceDate: dto.attendanceDate,
      remarks: dto.remarks,
      isPresent: dto.isPresent,
    );
  }

  static StaffSalary toStaffSalary(StaffSalaryDto dto) {
    return StaffSalary(
      staffId: dto.staffId,
      staffName: dto.staffName,
      departmentName: dto.departmentName,
      amount: dto.amount,
      propertyId: dto.propertyId,
      paidDate: dto.paidDate,
      status: dto.status,
      salaryMonth: dto.salaryMonth,
      salaryYear: dto.salaryYear,
      salaryPaidMonth: dto.salaryPaidMonth,
    );
  }

  static StaffPermission toStaffPermission(StaffPermissionDto dto) {
    return StaffPermission(
      permissionId: dto.permissionId,
      menuId: dto.menuId,
      menuName: dto.menuName,
      menuKey: dto.menuKey,
      staffName: dto.staffName,
      canView: dto.canView,
      canAdd: dto.canAdd,
      canEdit: dto.canEdit,
      canDelete: dto.canDelete,
      children: dto.children.map(toStaffPermission).toList(),
    );
  }

  static StaffPermissionDto toStaffPermissionDto(StaffPermission entity) {
    return StaffPermissionDto(
      permissionId: entity.permissionId,
      menuId: entity.menuId,
      menuName: entity.menuName,
      menuKey: entity.menuKey,
      staffName: entity.staffName,
      canView: entity.canView,
      canAdd: entity.canAdd,
      canEdit: entity.canEdit,
      canDelete: entity.canDelete,
      children: entity.children.map(toStaffPermissionDto).toList(),
    );
  }

  static StaffMenuPermission toStaffMenuPermission(StaffMenuPermissionDto dto) {
    return StaffMenuPermission(
      menuId: dto.menuId,
      menuName: dto.menuName,
      menuKey: dto.menuKey,
      sortOrder: dto.sortOrder,
      routeUrl: dto.routeUrl,
      icon: dto.icon,
      canView: dto.canView,
      canAdd: dto.canAdd,
      canEdit: dto.canEdit,
      canDelete: dto.canDelete,
      children: dto.children.map(toStaffMenuPermission).toList(),
    );
  }

  static CleaningTask toCleaningTask(CleaningTaskDto dto) {
    return CleaningTask(
      cleaningId: dto.cleaningId,
      staffId: dto.staffId,
      roomId: dto.roomId,
      roomNumber: dto.roomNumber,
      staffName: dto.staffName,
      assignedDate: dto.assignedDate,
      completedDate: dto.completedDate,
      status: dto.status,
      remarks: dto.remarks,
      propertyId: dto.propertyId,
    );
  }

  static StaffWorkload toStaffWorkload(StaffWorkloadDto dto) {
    return StaffWorkload(
      cleaningId: dto.cleaningId,
      staffId: dto.staffId,
      fullName: dto.fullName,
      mobile: dto.mobile,
      pendingTasks: dto.pendingTasks,
    );
  }
}
