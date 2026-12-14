import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/connectivity/i_connectivity_service.dart';
import '../../../../core/network/request_queue/prioritized_offline_request_queue.dart';
import '../../domain/entities/cleaning_task.dart';
import '../../domain/entities/staff_attendance.dart';
import '../../domain/entities/staff_member.dart';
import '../../domain/entities/staff_menu_permission.dart';
import '../../domain/entities/staff_permission.dart';
import '../../domain/entities/staff_salary.dart';
import '../../domain/entities/staff_workload.dart';
import '../../domain/repositories/i_staff_repository.dart';
import '../datasources/staff_remote_data_source.dart';
import '../mappers/staff_mappers.dart';

class StaffRepositoryImpl implements IStaffRepository {
  final IStaffRemoteDataSource remoteDataSource;
  final IConnectivityService? connectivityService;
  final IPrioritizedOfflineRequestQueue? offlineQueue;
  final Uuid _uuid;

  static const String _attendanceEndpoint = '/api/Staff/InsertStaffAttendance';

  StaffRepositoryImpl({
    required this.remoteDataSource,
    this.connectivityService,
    this.offlineQueue,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  @override
  Future<List<StaffMember>> getStaff({
    required int propertyId,
    int staffId = 0,
  }) async {
    final dtos = await remoteDataSource.getStaff(
      propertyId: propertyId,
      staffId: staffId,
    );
    return dtos.map(StaffMappers.toStaffMember).toList();
  }

  @override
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
  }) {
    return remoteDataSource.insertStaff(
      fullName: fullName,
      mobile: mobile,
      email: email,
      role: role,
      staffDeptId: staffDeptId,
      govtIdType: govtIdType,
      joiningDate: joiningDate,
      isActive: isActive,
      propertyId: propertyId,
      filePath: filePath,
      fileBytes: fileBytes,
      fileName: fileName,
    );
  }

  @override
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
  }) {
    return remoteDataSource.updateStaff(
      staffId: staffId,
      fullName: fullName,
      mobile: mobile,
      email: email,
      role: role,
      govtIdType: govtIdType,
      joiningDate: joiningDate,
      isActive: isActive,
      propertyId: propertyId,
      filePath: filePath,
      fileBytes: fileBytes,
      fileName: fileName,
    );
  }

  @override
  Future<String> insertStaffAttendance({
    required int propertyId,
    required int staffId,
    required bool isPresent,
  }) async {
    Future<String> enqueueOffline() async {
      final key = _uuid.v4();
      await offlineQueue!.enqueue(
        QueuedRequest(
          id: key,
          endpoint: _attendanceEndpoint,
          method: 'POST',
          payload: {
            'BusinessUnit': 'DormIn',
            'Parameter': jsonEncode({
              'propertyId': propertyId,
              'StaffId': staffId,
              'IsPresent': isPresent ? 1 : 0,
            }),
          },
          priority: QueuePriority.high,
          idempotencyKey: key,
          createdAt: DateTime.now().toUtc(),
        ),
      );
      return 'Offline mode: attendance queued and will sync automatically when back online.';
    }

    if (offlineQueue != null && connectivityService != null) {
      final online = await connectivityService!.hasInternetConnection();
      if (!online) {
        return enqueueOffline();
      }
    }

    try {
      return await remoteDataSource.insertStaffAttendance(
        propertyId: propertyId,
        staffId: staffId,
        isPresent: isPresent,
      );
    } on DioException catch (e) {
      final isConnectivityError =
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout;
      if (offlineQueue != null && isConnectivityError) {
        return enqueueOffline();
      }
      rethrow;
    }
  }

  @override
  Future<List<StaffAttendance>> listAttendance({
    required int propertyId,
    required int staffId,
    required String month,
    required String year,
  }) async {
    final dtos = await remoteDataSource.listAttendance(
      propertyId: propertyId,
      staffId: staffId,
      month: month,
      year: year,
    );
    return dtos.map(StaffMappers.toStaffAttendance).toList();
  }

  @override
  Future<String> checkTodaysAttendance({required int staffId}) {
    return remoteDataSource.checkTodaysAttendance(staffId: staffId);
  }

  @override
  Future<List<StaffSalary>> listStaffSalary({
    required int propertyId,
    required int staffId,
    required int month,
    required int year,
  }) async {
    final dtos = await remoteDataSource.listStaffSalary(
      propertyId: propertyId,
      staffId: staffId,
      month: month,
      year: year,
    );
    return dtos.map(StaffMappers.toStaffSalary).toList();
  }

  @override
  Future<String> addStaffSalary({
    required int staffId,
    required int propertyId,
    required double amount,
    required int month,
    required int year,
    String category = 'StaffSalary',
    String paymentType = 'Expense',
  }) {
    return remoteDataSource.addStaffSalary(
      staffId: staffId,
      propertyId: propertyId,
      amount: amount,
      month: month,
      year: year,
      category: category,
      paymentType: paymentType,
    );
  }

  @override
  Future<List<StaffPermission>> listStaffPermissions({
    required int staffId,
    required int propertyId,
  }) async {
    final dtos = await remoteDataSource.listStaffPermissions(
      staffId: staffId,
      propertyId: propertyId,
    );
    return dtos.map(StaffMappers.toStaffPermission).toList();
  }

  @override
  Future<String> saveStaffPermissions({
    required int staffId,
    required int propertyId,
    required List<StaffPermission> permissions,
  }) {
    final permissionDtos = permissions
        .map(StaffMappers.toStaffPermissionDto)
        .toList();
    // Flatten parent and child permission items as required by `/api/Staff/StaffPermissionsSave`
    final flatJsonList = permissionDtos
        .expand((dto) => dto.toFlattenedSaveList())
        .toList();
    return remoteDataSource.saveStaffPermissions(
      staffId: staffId,
      propertyId: propertyId,
      permissions: flatJsonList,
    );
  }

  @override
  Future<List<StaffMenuPermission>> getStaffMenuPermissions({
    required int userId,
  }) async {
    final dtos = await remoteDataSource.getStaffMenuPermissions(userId: userId);
    return dtos.map(StaffMappers.toStaffMenuPermission).toList();
  }

  @override
  Future<List<CleaningTask>> listStaffTasks({
    required int propertyId,
    required int assignedStaffId,
  }) async {
    final dtos = await remoteDataSource.listStaffTasks(
      propertyId: propertyId,
      assignedStaffId: assignedStaffId,
    );
    return dtos.map(StaffMappers.toCleaningTask).toList();
  }

  @override
  Future<List<CleaningTask>> listPropertyTasks({
    required int propertyId,
  }) async {
    final staffMembers = await getStaff(propertyId: propertyId, staffId: 0);
    final validStaff = staffMembers.where((s) => s.staffId > 0).toList();
    if (validStaff.isEmpty) return [];

    final taskLists = await Future.wait(
      validStaff.map((member) async {
        try {
          final tasks = await listStaffTasks(
            propertyId: propertyId,
            assignedStaffId: member.staffId,
          );
          return tasks
              .map(
                (t) => t.staffName.isEmpty
                    ? CleaningTask(
                        cleaningId: t.cleaningId,
                        staffId: t.staffId > 0 ? t.staffId : member.staffId,
                        roomId: t.roomId,
                        roomNumber: t.roomNumber,
                        staffName: member.fullName,
                        assignedDate: t.assignedDate,
                        completedDate: t.completedDate,
                        status: t.status,
                        remarks: t.remarks,
                        propertyId: t.propertyId,
                      )
                    : t,
              )
              .toList();
        } catch (_) {
          return <CleaningTask>[];
        }
      }),
    );

    final seenIds = <int>{};
    final aggregated = <CleaningTask>[];
    for (final list in taskLists) {
      for (final task in list) {
        if (task.cleaningId > 0) {
          if (seenIds.add(task.cleaningId)) {
            aggregated.add(task);
          }
        } else {
          aggregated.add(task);
        }
      }
    }

    aggregated.sort((a, b) {
      final dateA = a.parsedAssignedDate;
      final dateB = b.parsedAssignedDate;
      if (dateA != null && dateB != null) {
        return dateB.compareTo(dateA);
      }
      return b.cleaningId.compareTo(a.cleaningId);
    });

    return aggregated;
  }

  @override
  Future<List<StaffWorkload>> listStaffWorkload({
    required int propertyId,
    required int roomId,
  }) async {
    final dtos = await remoteDataSource.listStaffWorkload(
      propertyId: propertyId,
      roomId: roomId,
    );
    return dtos.map(StaffMappers.toStaffWorkload).toList();
  }

  @override
  Future<String> assignCleaningTask({
    required int propertyId,
    required int bookingId,
    required int bedId,
    required int roomId,
    required int assignedStaffId,
  }) {
    return remoteDataSource.assignCleaningTask(
      propertyId: propertyId,
      bookingId: bookingId,
      bedId: bedId,
      roomId: roomId,
      assignedStaffId: assignedStaffId,
    );
  }

  @override
  Future<String> cancelCleaningTask({required int cleaningId}) {
    return remoteDataSource.cancelCleaningTask(cleaningId: cleaningId);
  }

  @override
  Future<String> completeCleaningTask({required int cleaningId}) {
    return remoteDataSource.completeCleaningTask(cleaningId: cleaningId);
  }
}
