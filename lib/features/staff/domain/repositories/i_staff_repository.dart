import 'dart:typed_data';

import '../entities/cleaning_task.dart';
import '../entities/staff_attendance.dart';
import '../entities/staff_member.dart';
import '../entities/staff_menu_permission.dart';
import '../entities/staff_permission.dart';
import '../entities/staff_salary.dart';
import '../entities/staff_workload.dart';

abstract class IStaffRepository {
  Future<List<StaffMember>> getStaff({
    required int propertyId,
    int staffId = 0,
  });

  Future<String> insertStaff({
    required String fullName,
    required String mobile,
    required String email,
    required String role,
    required int staffDeptId,
    required String govtIdType,
    required String joiningDate,
    required bool isActive,
    required int propertyId,
    String? filePath,
    Uint8List? fileBytes,
    String? fileName,
  });

  Future<String> updateStaff({
    required int staffId,
    required String fullName,
    required String mobile,
    required String email,
    required String role,
    required String govtIdType,
    required String joiningDate,
    required bool isActive,
    required int propertyId,
    String? filePath,
    Uint8List? fileBytes,
    String? fileName,
  });

  Future<String> insertStaffAttendance({
    required int propertyId,
    required int staffId,
    required bool isPresent,
  });

  Future<List<StaffAttendance>> listAttendance({
    required int propertyId,
    required int staffId,
    required String month,
    required String year,
  });

  Future<String> checkTodaysAttendance({required int staffId});

  Future<List<StaffSalary>> listStaffSalary({
    required int propertyId,
    required int staffId,
    required int month,
    required int year,
  });

  Future<String> addStaffSalary({
    required int staffId,
    required int propertyId,
    required double amount,
    required int month,
    required int year,
    String category = 'StaffSalary',
    String paymentType = 'Expense',
  });

  Future<List<StaffPermission>> listStaffPermissions({
    required int staffId,
    required int propertyId,
  });

  Future<String> saveStaffPermissions({
    required int staffId,
    required int propertyId,
    required List<StaffPermission> permissions,
  });

  Future<List<StaffMenuPermission>> getStaffMenuPermissions({
    required int userId,
  });

  Future<List<CleaningTask>> listStaffTasks({
    required int propertyId,
    required int assignedStaffId,
  });

  /// Retrieves cleaning tasks across all authorized staff members in [propertyId]
  /// by first fetching the verified staff list (`getStaff`) and then querying
  /// `listStaffTasks` per staff member—without assuming `assignedStaffId: 0` works.
  Future<List<CleaningTask>> listPropertyTasks({required int propertyId});

  Future<List<StaffWorkload>> listStaffWorkload({
    required int propertyId,
    required int roomId,
  });

  Future<String> assignCleaningTask({
    required int propertyId,
    required int bookingId,
    required int bedId,
    required int roomId,
    required int assignedStaffId,
  });

  Future<String> cancelCleaningTask({required int cleaningId});

  Future<String> completeCleaningTask({required int cleaningId});
}
