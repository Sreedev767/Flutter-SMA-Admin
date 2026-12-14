import '../domain/validation_result.dart';
import '../domain/validation_rule.dart';

class CompositeValidator<T> {
  final List<ValidationRule<T>> rules;

  const CompositeValidator(this.rules);

  ValidationResult<T> validate(T value) {
    for (final rule in rules) {
      final res = rule.validate(value);
      if (!res.isValid) {
        return res;
      }
    }
    return ValidationResult.success(value);
  }
}
