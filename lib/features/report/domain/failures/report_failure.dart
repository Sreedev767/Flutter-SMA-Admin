import 'package:equatable/equatable.dart';

abstract class ReportFailure extends Equatable {
  final String message;
  final int? statusCode;

  const ReportFailure(this.message, [this.statusCode]);

  @override
  List<Object?> get props => [message, statusCode];
}

class NetworkFailure extends ReportFailure {
  const NetworkFailure([super.message = 'No internet connection. Please check your network setting.']);
}

class ServerFailure extends ReportFailure {
  const ServerFailure([super.message = 'Server error occurred while processing report.', super.statusCode]);
}

class UnauthorizedFailure extends ReportFailure {
  const UnauthorizedFailure([super.message = 'Session expired or unauthorized access.']);
}

class ValidationFailure extends ReportFailure {
  const ValidationFailure([super.message = 'Invalid filter parameters provided.']);
}

class UnknownFailure extends ReportFailure {
  const UnknownFailure([super.message = 'An unexpected error occurred.']);
}
