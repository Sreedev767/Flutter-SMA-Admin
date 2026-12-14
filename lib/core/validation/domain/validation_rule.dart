import 'validation_result.dart';

abstract class ValidationRule<T> {
  ValidationResult<T> validate(T value);
}
