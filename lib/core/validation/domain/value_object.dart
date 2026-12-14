import 'package:equatable/equatable.dart';
import 'validation_result.dart';

abstract class ValueObject<T> extends Equatable {
  final T value;
  final ValidationResult<T> result;

  const ValueObject(this.value, this.result);

  bool get isValid => result.isValid;
  String? get errorMessage => result.error?.defaultMessage;

  @override
  List<Object?> get props => [value, result];

  @override
  String toString() => value.toString();
}
