import 'dart:typed_data';

import 'package:equatable/equatable.dart';

class StaffFormState extends Equatable {
  final bool isSubmitting;
  final String? successMessage;
  final String? errorMessage;
  final String? uploadedFilePath;
  final Uint8List? uploadedFileBytes;
  final String? uploadedFileName;

  const StaffFormState({
    this.isSubmitting = false,
    this.successMessage,
    this.errorMessage,
    this.uploadedFilePath,
    this.uploadedFileBytes,
    this.uploadedFileName,
  });

  StaffFormState copyWith({
    bool? isSubmitting,
    String? successMessage,
    String? errorMessage,
    String? uploadedFilePath,
    Uint8List? uploadedFileBytes,
    String? uploadedFileName,
    bool clearUploadedFilePath = false,
  }) {
    return StaffFormState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      successMessage: successMessage,
      errorMessage: errorMessage,
      uploadedFilePath: clearUploadedFilePath
          ? null
          : (uploadedFilePath ?? this.uploadedFilePath),
      uploadedFileBytes: clearUploadedFilePath
          ? null
          : (uploadedFileBytes ?? this.uploadedFileBytes),
      uploadedFileName: clearUploadedFilePath
          ? null
          : (uploadedFileName ?? this.uploadedFileName),
    );
  }

  @override
  List<Object?> get props => [
    isSubmitting,
    successMessage,
    errorMessage,
    uploadedFilePath,
    uploadedFileBytes,
    uploadedFileName,
  ];
}
