import '../value_object.dart';
import '../../infrastructure/composite_validator.dart';
import '../../infrastructure/rules/atomic_rules.dart';

class GSTINNumber extends ValueObject<String> {
  static final _gstinRegex = RegExp(r'^\d{2}[A-Z]{5}\d{4}[A-Z]{1}[A-Z\d]{1}[Z]{1}[A-Z\d]{1}$');

  const GSTINNumber._(super.value, super.result);

  factory GSTINNumber(String input) {
    final cleanInput = input.trim().toUpperCase();
    final validator = CompositeValidator<String>([
      const RequiredRule<String>(defaultMessage: 'GSTIN number is required.'),
      RegexRule(
        regex: _gstinRegex,
        defaultMessage: 'Please enter a valid 15-character GSTIN number (e.g. 27ABCDE1234F1Z5).',
      ),
    ]);
    final result = validator.validate(cleanInput);
    return GSTINNumber._(cleanInput, result);
  }
}
