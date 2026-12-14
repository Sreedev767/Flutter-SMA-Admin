import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/staff_member.dart';
import '../../domain/repositories/i_staff_repository.dart';
import '../states/staff_form_state.dart';

class StaffFormNotifier extends StateNotifier<StaffFormState> {
  final IStaffRepository repository;
  final int propertyId;

  StaffFormNotifier({required this.repository, required this.propertyId})
    : super(const StaffFormState());

  void setUploadedFilePath(
    String? path, {
    Uint8List? fileBytes,
    String? fileName,
  }) {
    final normalized = (path == null || path.trim().isEmpty)
        ? null
        : path.trim();
    state = state.copyWith(
      uploadedFilePath: normalized,
      uploadedFileBytes: normalized == null ? null : fileBytes,
      uploadedFileName: normalized == null
          ? null
          : (fileName ?? normalized.split('/').last.split('\\').last),
      clearUploadedFilePath: normalized == null,
    );
  }

  Future<bool> submitStaff({
    StaffMember? existingStaff,
    required String fullName,
    required String mobile,
    required String email,
    required String role,
    required String govtIdType,
    required String joiningDate,
    required bool isActive,
    int staffDeptId = 2,
    String? filePath,
    Uint8List? fileBytes,
    String? fileName,
  }) async {
    state = state.copyWith(
      isSubmitting: true,
      errorMessage: null,
      successMessage: null,
    );
    try {
      final candidatePath = filePath ?? state.uploadedFilePath;
      final effectiveFilePath =
          (candidatePath != null && candidatePath.trim().isNotEmpty)
          ? candidatePath.trim()
          : null;
      final effectiveFileBytes = fileBytes ?? state.uploadedFileBytes;
      final effectiveFileName =
          fileName ??
          state.uploadedFileName ??
          effectiveFilePath?.split('/').last.split('\\').last;
      String result;

      if (existingStaff != null && existingStaff.staffId > 0) {
        result = await repository.updateStaff(
          staffId: existingStaff.staffId,
          fullName: fullName,
          mobile: mobile,
          email: email,
          role: role,
          govtIdType: govtIdType,
          joiningDate: joiningDate,
          isActive: isActive,
          propertyId: propertyId,
          filePath: effectiveFilePath,
          fileBytes: effectiveFileBytes,
          fileName: effectiveFileName,
        );
      } else {
        result = await repository.insertStaff(
          fullName: fullName,
          mobile: mobile,
          email: email,
          role: role,
          staffDeptId: staffDeptId,
          govtIdType: govtIdType,
          joiningDate: joiningDate,
          isActive: isActive,
          propertyId: propertyId,
          filePath: effectiveFilePath,
          fileBytes: effectiveFileBytes,
          fileName: effectiveFileName,
        );
      }

      if (result.toUpperCase().contains('ERROR')) {
        final cleanMsg = result
            .replaceAll('ERROR|', '')
            .replaceAll('ERROR', '')
            .replaceAll(':', '')
            .trim();
        if (mounted) {
          state = state.copyWith(
            isSubmitting: false,
            errorMessage: cleanMsg.isNotEmpty ? cleanMsg : 'Operation failed',
          );
        }
        return false;
      }

      if (mounted) {
        state = state.copyWith(isSubmitting: false, successMessage: result);
      }
      return true;
    } catch (e) {
      if (mounted) {
        state = state.copyWith(
          isSubmitting: false,
          errorMessage: 'Operation failed: ${e.toString()}',
        );
      }
      return false;
    }
  }
}
