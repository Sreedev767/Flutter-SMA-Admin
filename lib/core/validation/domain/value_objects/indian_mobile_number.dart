import '../value_object.dart';
import '../../infrastructure/composite_validator.dart';
import '../../infrastructure/rules/atomic_rules.dart';

class IndianMobileNumber extends ValueObject<String> {
  static final _mobileRegex = RegExp(r'^[6-9]\d{9}$');

  const IndianMobileNumber._(super.value, super.result);

  factory IndianMobileNumber(String input) {
    var digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('91') && digits.length == 12) {
      digits = digits.substring(2);
    } else if (digits.startsWith('0') && digits.length == 11) {
      digits = digits.substring(1);
    }

    final validator = CompositeValidator<String>([
      const RequiredRule<String>(defaultMessage: 'Mobile number is required.'),
      RegexRule(
        regex: _mobileRegex,
        defaultMessage: 'Please enter a valid 10-digit Indian mobile number starting with 6-9.',
      ),
    ]);
    final result = validator.validate(digits);
    return IndianMobileNumber._(digits, result);
  }
}
