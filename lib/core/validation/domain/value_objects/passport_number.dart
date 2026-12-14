import '../value_object.dart';
import '../../infrastructure/composite_validator.dart';
import '../../infrastructure/rules/atomic_rules.dart';

class PassportNumber extends ValueObject<String> {
  static final _passportRegex = RegExp(r'^[A-Z][0-9]{7}$');

  const PassportNumber._(super.value, super.result);

  factory PassportNumber(String input) {
    final cleanInput = input.trim().toUpperCase();
    final validator = CompositeValidator<String>([
      const RequiredRule<String>(defaultMessage: 'Passport number is required.'),
      RegexRule(
        regex: _passportRegex,
        defaultMessage: 'Please enter a valid Indian passport number (e.g. A1234567).',
      ),
    ]);
    final result = validator.validate(cleanInput);
    return PassportNumber._(cleanInput, result);
  }
}
