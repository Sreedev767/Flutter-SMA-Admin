import '../value_object.dart';
import '../../infrastructure/composite_validator.dart';
import '../../infrastructure/rules/atomic_rules.dart';

class PANNumber extends ValueObject<String> {
  static final _panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');

  const PANNumber._(super.value, super.result);

  factory PANNumber(String input) {
    final cleanInput = input.trim().toUpperCase();
    final validator = CompositeValidator<String>([
      const RequiredRule<String>(defaultMessage: 'PAN number is required.'),
      RegexRule(
        regex: _panRegex,
        defaultMessage: 'Please enter a valid 10-character PAN number (e.g. ABCDE1234F).',
      ),
    ]);
    final result = validator.validate(cleanInput);
    return PANNumber._(cleanInput, result);
  }
}
