import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import '../errors/failure.dart';

class ApiResponseNormalizer {
  const ApiResponseNormalizer._();

  /// Extracts data array/map from standard API wrapper format `[{rowNo: 1, result: [...]}]`
  /// or returns error string if `result` starts with `ERROR|` or `ERROR:`
  static Either<Failure, dynamic> normalize(dynamic rawData) {
    if (rawData == null) {
      return const Left(ServerFailure('Received empty response from server.'));
    }

    if (rawData is List && rawData.isNotEmpty) {
      final firstItem = rawData.first;
      if (firstItem is Map && firstItem.containsKey('result')) {
        final resultVal = firstItem['result'];

        if (resultVal is String) {
          if (resultVal.toUpperCase().startsWith('ERROR')) {
            final cleanMessage = resultVal
                .replaceAll('ERROR|', '')
                .replaceAll('ERROR:', '')
                .replaceAll('ERROR', '')
                .trim();
            return Left(ValidationFailure(
              cleanMessage.isNotEmpty ? cleanMessage : 'Server validation error.',
            ));
          }
          return Right(resultVal);
        } else if (resultVal != null) {
          return Right(resultVal);
        }
      }
      return Right(rawData);
    }

    if (rawData is Map) {
      if (rawData.containsKey('result') && rawData['result'] is String) {
        final resultVal = rawData['result'] as String;
        if (resultVal.toUpperCase().startsWith('ERROR')) {
          final cleanMessage = resultVal
              .replaceAll('ERROR|', '')
              .replaceAll('ERROR:', '')
              .replaceAll('ERROR', '')
              .trim();
          return Left(ValidationFailure(
            cleanMessage.isNotEmpty ? cleanMessage : 'Server validation error.',
          ));
        }
      }
      return Right(rawData);
    }

    if (rawData is String && rawData.toUpperCase().startsWith('ERROR')) {
      final cleanMessage = rawData
          .replaceAll('ERROR|', '')
          .replaceAll('ERROR:', '')
          .replaceAll('ERROR', '')
          .trim();
      return Left(ValidationFailure(
        cleanMessage.isNotEmpty ? cleanMessage : 'Server validation error.',
      ));
    }

    return Right(rawData);
  }

  /// Maps Dio exceptions to domain Failure instances
  static Failure mapDioExceptionToFailure(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutFailure('Connection timed out. Please check your connection.');
      case DioExceptionType.connectionError:
        return const NetworkFailure('No internet connection. Please verify your connection.');
      case DioExceptionType.badResponse:
        final statusCode = exception.response?.statusCode;
        if (statusCode == 401) {
          return const SessionExpiredFailure('Your session has expired. Please log in again.');
        } else if (statusCode == 403) {
          return const PermissionFailure('You do not have permission to perform this action.');
        } else if (statusCode == 404) {
          return const NotFoundFailure('Requested server resource was not found.');
        } else if (statusCode == 503) {
          return const MaintenanceFailure('System is currently under maintenance. Please try again shortly.');
        }
        return ServerFailure('Server returned status code $statusCode');
      case DioExceptionType.cancel:
        return const NetworkFailure('Request was cancelled.');
      default:
        return ServerFailure(exception.message ?? 'An unexpected error occurred.');
    }
  }
}
