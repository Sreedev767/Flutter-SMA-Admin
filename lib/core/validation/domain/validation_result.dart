import 'package:equatable/equatable.dart';

class ValidationError extends Equatable {
  final String messageKey;
  final String defaultMessage;
  final Map<String, dynamic> params;

  const ValidationError({
    required this.messageKey,
    required this.defaultMessage,
    this.params = const {},
  });

  @override
  List<Object?> get props => [messageKey, defaultMessage, params];
}

class ValidationResult<T> extends Equatable {
  final T? value;
  final ValidationError? error;
  final bool isValid;

  const ValidationResult._({
    this.value,
    this.error,
    required this.isValid,
  });

  factory ValidationResult.success(T value) {
    return ValidationResult._(value: value, isValid: true);
  }

  factory ValidationResult.failure(ValidationError error) {
    return ValidationResult._(error: error, isValid: false);
  }

  @override
  List<Object?> get props => [value, error, isValid];
}
