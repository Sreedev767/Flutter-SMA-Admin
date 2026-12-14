import '../value_object.dart';
import '../../infrastructure/composite_validator.dart';
import '../../infrastructure/rules/atomic_rules.dart';

class PhoneNumber extends ValueObject<String> {
  static final _phoneRegex = RegExp(r'^\+?[0-9]{7,15}$');

  const PhoneNumber._(super.value, super.result);

  factory PhoneNumber(String input) {
    final cleanInput = input.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    final validator = CompositeValidator<String>([
      const RequiredRule<String>(defaultMessage: 'Phone number is required.'),
      RegexRule(
        regex: _phoneRegex,
        defaultMessage: 'Please enter a valid phone number (7-15 digits).',
      ),
    ]);
    final result = validator.validate(cleanInput);
    return PhoneNumber._(cleanInput, result);
  }
}
