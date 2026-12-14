import '../value_object.dart';
import '../../infrastructure/composite_validator.dart';
import '../../infrastructure/rules/atomic_rules.dart';

class EmailAddress extends ValueObject<String> {
  static final _emailRegex = RegExp(r'^[\w\-\.\+]+@([\w-]+\.)+[\w-]{2,24}$');

  const EmailAddress._(super.value, super.result);

  factory EmailAddress(String input) {
    final validator = CompositeValidator<String>([
      const RequiredRule<String>(defaultMessage: 'Email address is required.'),
      RegexRule(
        regex: _emailRegex,
        defaultMessage: 'Please enter a valid email address.',
      ),
    ]);
    final result = validator.validate(input.trim());
    return EmailAddress._(input.trim(), result);
  }
}
