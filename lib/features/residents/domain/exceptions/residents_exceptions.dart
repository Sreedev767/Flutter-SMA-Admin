import 'package:dio/dio.dart';

class ResidentsException implements Exception {
  final String message;
  final int? statusCode;
  final String? errorCode;
  final String? traceId;

  const ResidentsException(
    this.message, {
    this.statusCode,
    this.errorCode,
    this.traceId,
  });

  @override
  String toString() => message;
}

class ResidentsPermissionDeniedException extends ResidentsException {
  const ResidentsPermissionDeniedException(
    super.message, {
    super.statusCode = 403,
    super.errorCode = 'FORBIDDEN',
    super.traceId,
  });
}

class ResidentsValidationException extends ResidentsException {
  const ResidentsValidationException(
    super.message, {
    super.statusCode = 400,
    super.errorCode = 'VALIDATION_ERROR',
    super.traceId,
  });
}

String extractResidentError(Object error) {
  if (error is ResidentsException) return error.message;
  if (error is FormatException) return error.message;
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map) {
      final msg =
          data['message'] ?? data['Message'] ?? data['detail'] ?? data['title'];
      if (msg != null && msg.toString().trim().isNotEmpty) {
        return msg.toString().trim();
      }
    }
    if (error.message != null && error.message!.trim().isNotEmpty) {
      return error.message!.trim();
    }
  }
  final raw = error.toString().trim();
  if (raw.startsWith('Exception: ')) {
    return raw.substring('Exception: '.length).trim();
  }
  return raw.isEmpty ? 'Something went wrong. Please try again.' : raw;
}
