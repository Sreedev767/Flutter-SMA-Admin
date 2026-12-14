import '../validation_result.dart';
import '../value_object.dart';

class PasswordStrength extends ValueObject<String> {
  const PasswordStrength._(super.value, super.result);

  factory PasswordStrength(String input) {
    if (input.isEmpty) {
      return PasswordStrength._(
        input,
        ValidationResult.failure(const ValidationError(
          messageKey: 'validation.password_required',
          defaultMessage: 'Password is required.',
        )),
      );
    }
    if (input.length < 8) {
      return PasswordStrength._(
        input,
        ValidationResult.failure(const ValidationError(
          messageKey: 'validation.password_min_length',
          defaultMessage: 'Password must be at least 8 characters long.',
        )),
      );
    }
    if (!RegExp(r'[A-Z]').hasMatch(input)) {
      return PasswordStrength._(
        input,
        ValidationResult.failure(const ValidationError(
          messageKey: 'validation.password_uppercase',
          defaultMessage: 'Password must contain at least one uppercase letter.',
        )),
      );
    }
    if (!RegExp(r'[a-z]').hasMatch(input)) {
      return PasswordStrength._(
        input,
        ValidationResult.failure(const ValidationError(
          messageKey: 'validation.password_lowercase',
          defaultMessage: 'Password must contain at least one lowercase letter.',
        )),
      );
    }
    if (!RegExp(r'[0-9]').hasMatch(input)) {
      return PasswordStrength._(
        input,
        ValidationResult.failure(const ValidationError(
          messageKey: 'validation.password_digit',
          defaultMessage: 'Password must contain at least one number.',
        )),
      );
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(input)) {
      return PasswordStrength._(
        input,
        ValidationResult.failure(const ValidationError(
          messageKey: 'validation.password_special',
          defaultMessage: 'Password must contain at least one special character (!@#\$%^&*).',
        )),
      );
    }

    return PasswordStrength._(input, ValidationResult.success(input));
  }
}
