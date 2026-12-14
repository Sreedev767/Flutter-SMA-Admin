import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../../core/network/sp_result_parser.dart';
import '../dto/cleaning_task_dto.dart';
import '../dto/staff_attendance_dto.dart';
import '../dto/staff_member_dto.dart';
import '../dto/staff_menu_permission_dto.dart';
import '../dto/staff_permission_dto.dart';
import '../dto/staff_salary_dto.dart';
import '../dto/staff_workload_dto.dart';

abstract class IStaffRemoteDataSource {
  Future<List<StaffMemberDto>> getStaff({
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

  Future<List<StaffAttendanceDto>> listAttendance({
    required int propertyId,
    required int staffId,
    required String month,
    required String year,
  });

  Future<String> checkTodaysAttendance({required int staffId});

  Future<List<StaffSalaryDto>> listStaffSalary({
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

  Future<List<StaffPermissionDto>> listStaffPermissions({
    required int staffId,
    required int propertyId,
  });

  Future<String> saveStaffPermissions({
    required int staffId,
    required int propertyId,
    required List<Map<String, dynamic>> permissions,
  });

  Future<List<StaffMenuPermissionDto>> getStaffMenuPermissions({
    required int userId,
  });

  Future<List<CleaningTaskDto>> listStaffTasks({
    required int propertyId,
    required int assignedStaffId,
  });

  Future<List<StaffWorkloadDto>> listStaffWorkload({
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

class StaffRemoteDataSource implements IStaffRemoteDataSource {
  final Dio dio;

  StaffRemoteDataSource({required this.dio});

  Map<String, dynamic> _buildPayload(Map<String, dynamic> params) {
    return {'BusinessUnit': 'DormIn', 'Parameter': jsonEncode(params)};
  }

  @override
  Future<List<StaffMemberDto>> getStaff({
    required int propertyId,
    int staffId = 0,
  }) async {
    final response = await dio.post(
      '/api/Staff/GetStaff',
      data: _buildPayload({'propertyId': propertyId, 'staffId': staffId}),
    );

    return SpResultParser.extractMapList(response.data)
        .map(StaffMemberDto.fromJson)
        .toList();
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
  }) async {
    final map = <String, dynamic>{
      'fullName': fullName,
      'mobile': mobile,
      'email': email,
      'role': role,
      'staffDeptID': staffDeptId,
      'govtIdType': govtIdType,
      'joiningDate': joiningDate,
      'isActive': isActive,
      'propertyId': propertyId,
    };

    if (fileBytes != null && fileBytes.isNotEmpty) {
      final resolvedName = _resolveAttachmentName(
        fileName: fileName,
        filePath: filePath,
      );
      map['govtIdFile'] = MultipartFile.fromBytes(
        fileBytes,
        filename: resolvedName,
      );
    } else if (filePath != null && filePath.trim().isNotEmpty) {
      throw const FormatException(
        'Attached government ID document bytes are missing. Please re-attach the file.',
      );
    }

    final formData = FormData.fromMap(map);
    final response = await dio.post('/api/Staff/InsertStaff', data: formData);
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Unable to add staff member.',
    );

    return SpResultParser.extractMessage(response.data) ??
        'Staff Added Successfully';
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
  }) async {
    final map = <String, dynamic>{
      'staffId': staffId,
      'fullName': fullName,
      'mobile': mobile,
      'role': role,
      'govtIdType': govtIdType,
      'isActive': isActive,
      'propertyId': propertyId,
    };

    // Only send email and joiningDate when explicitly provided so omitted
    // fields from `/api/Staff/GetStaff` never silently overwrite valid backend data.
    if (email.trim().isNotEmpty) {
      map['email'] = email.trim();
    }
    if (joiningDate.trim().isNotEmpty) {
      map['joiningDate'] = joiningDate.trim();
    }

    if (fileBytes != null && fileBytes.isNotEmpty) {
      final resolvedName = _resolveAttachmentName(
        fileName: fileName,
        filePath: filePath,
      );
      map['govtIdFile'] = MultipartFile.fromBytes(
        fileBytes,
        filename: resolvedName,
      );
    } else if (filePath != null && filePath.trim().isNotEmpty) {
      throw const FormatException(
        'Attached government ID document bytes are missing. Please re-attach the file.',
      );
    }

    final formData = FormData.fromMap(map);
    final response = await dio.post('/api/Staff/UpdateStaff', data: formData);
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Unable to update staff member.',
    );

    return SpResultParser.extractMessage(response.data) ??
        'Staff Updated Successfully';
  }

  String _resolveAttachmentName({String? fileName, String? filePath}) {
    final raw = (fileName != null && fileName.trim().isNotEmpty)
        ? fileName.trim()
        : (filePath?.trim() ?? '');
    final base = raw.split('/').last.split('\\').last.trim();
    return base.isNotEmpty ? base : 'govt_id_proof.jpg';
  }

  @override
  Future<String> insertStaffAttendance({
    required int propertyId,
    required int staffId,
    required bool isPresent,
  }) async {
    final response = await dio.post(
      '/api/Staff/InsertStaffAttendance',
      data: _buildPayload({
        'propertyId': propertyId,
        'StaffId': staffId,
        'IsPresent': isPresent ? 1 : 0,
      }),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Unable to mark staff attendance.',
    );

    return SpResultParser.extractMessage(response.data) ??
        'Attendance marked successfully';
  }

  @override
  Future<List<StaffAttendanceDto>> listAttendance({
    required int propertyId,
    required int staffId,
    required String month,
    required String year,
  }) async {
    final response = await dio.post(
      '/api/Staff/ListAttendance',
      data: _buildPayload({
        'propertyId': propertyId,
        'staffId': staffId,
        'month': month,
        'year': year,
      }),
    );

    return SpResultParser.extractMapList(response.data)
        .map(StaffAttendanceDto.fromJson)
        .toList();
  }

  @override
  Future<String> checkTodaysAttendance({required int staffId}) async {
    final response = await dio.post(
      '/api/Staff/CheckTodaysAttandance',
      data: _buildPayload({'StaffId': staffId}),
    );

    final extracted = SpResultParser.extractData(response.data);
    if (extracted is String && extracted.isNotEmpty) return extracted;
    return SpResultParser.extractMessage(response.data) ??
        'Attandance not found';
  }

  @override
  Future<List<StaffSalaryDto>> listStaffSalary({
    required int propertyId,
    required int staffId,
    required int month,
    required int year,
  }) async {
    final response = await dio.post(
      '/api/Staff/ListStaffSalary',
      data: _buildPayload({
        'propertyId': propertyId,
        'staffId': staffId,
        'month': month,
        'year': year,
      }),
    );

    return SpResultParser.extractMapList(response.data)
        .map(StaffSalaryDto.fromJson)
        .toList();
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
  }) async {
    final response = await dio.post(
      '/api/Staff/AddStaffSalary',
      data: _buildPayload({
        'staffId': staffId,
        'propertyId': propertyId,
        'category': category,
        'paymentType': paymentType,
        'amount': amount,
        'month': month,
        'year': year,
      }),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Unable to add staff salary payment.',
    );

    return SpResultParser.extractMessage(response.data) ??
        'Payment Added Successfully';
  }

  @override
  Future<List<StaffPermissionDto>> listStaffPermissions({
    required int staffId,
    required int propertyId,
  }) async {
    final response = await dio.post(
      '/api/Staff/ListStaffPermissions',
      data: _buildPayload({'staffId': staffId, 'propertyId': propertyId}),
    );

    return SpResultParser.extractMapList(response.data)
        .map(StaffPermissionDto.fromJson)
        .toList();
  }

  @override
  Future<String> saveStaffPermissions({
    required int staffId,
    required int propertyId,
    required List<Map<String, dynamic>> permissions,
  }) async {
    final response = await dio.post(
      '/api/Staff/StaffPermissionsSave',
      data: _buildPayload({
        'staffId': staffId,
        'propertyId': propertyId,
        'permissions': permissions,
      }),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Unable to save staff permissions.',
    );

    return SpResultParser.extractMessage(response.data) ??
        'Permissions Saved Successfully';
  }

  @override
  Future<List<StaffMenuPermissionDto>> getStaffMenuPermissions({
    required int userId,
  }) async {
    final response = await dio.post(
      '/api/Staff/GetStaffMenuPermissions',
      data: _buildPayload({'userId': userId}),
    );

    return SpResultParser.extractMapList(response.data)
        .map(StaffMenuPermissionDto.fromJson)
        .toList();
  }

  @override
  Future<List<CleaningTaskDto>> listStaffTasks({
    required int propertyId,
    required int assignedStaffId,
  }) async {
    final response = await dio.post(
      '/api/Staff/ListStaffTasks',
      data: _buildPayload({
        'propertyId': propertyId,
        'assignedStaffId': assignedStaffId,
      }),
    );

    return SpResultParser.extractMapList(response.data)
        .map(CleaningTaskDto.fromJson)
        .toList();
  }

  @override
  Future<List<StaffWorkloadDto>> listStaffWorkload({
    required int propertyId,
    required int roomId,
  }) async {
    final response = await dio.post(
      '/api/Staff/ListStaffWorkLoad',
      data: _buildPayload({'propertyId': propertyId, 'roomId': roomId}),
    );

    return SpResultParser.extractMapList(response.data)
        .map(StaffWorkloadDto.fromJson)
        .toList();
  }

  @override
  Future<String> assignCleaningTask({
    required int propertyId,
    required int bookingId,
    required int bedId,
    required int roomId,
    required int assignedStaffId,
  }) async {
    final response = await dio.post(
      '/api/Staff/AssignCleaningTask',
      data: _buildPayload({
        'PropertyId': propertyId,
        'BookingId': bookingId,
        'BedId': bedId,
        'RoomId': roomId,
        'AssignedStaffId': assignedStaffId,
      }),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Unable to assign cleaning task.',
    );

    return SpResultParser.extractMessage(response.data) ??
        'Cleaning task assigned';
  }

  @override
  Future<String> cancelCleaningTask({required int cleaningId}) async {
    final response = await dio.post(
      '/api/Staff/CancelCleaningTask',
      data: _buildPayload({'CleaningId': cleaningId}),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Unable to cancel cleaning task.',
    );

    return SpResultParser.extractMessage(response.data) ??
        'Cleaning task cancelled successfully';
  }

  @override
  Future<String> completeCleaningTask({required int cleaningId}) async {
    final response = await dio.post(
      '/api/Staff/CompleteCleaningTask',
      data: _buildPayload({'CleaningId': cleaningId}),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Unable to complete cleaning task.',
    );

    return SpResultParser.extractMessage(response.data) ??
        'Cleaning task completed successfully';
  }
}
