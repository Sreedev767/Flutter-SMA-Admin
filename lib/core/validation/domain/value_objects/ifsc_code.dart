import '../value_object.dart';
import '../../infrastructure/composite_validator.dart';
import '../../infrastructure/rules/atomic_rules.dart';

class IFSCCode extends ValueObject<String> {
  static final _ifscRegex = RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$');

  const IFSCCode._(super.value, super.result);

  factory IFSCCode(String input) {
    final cleanInput = input.trim().toUpperCase();
    final validator = CompositeValidator<String>([
      const RequiredRule<String>(defaultMessage: 'IFSC code is required.'),
      RegexRule(
        regex: _ifscRegex,
        defaultMessage: 'Please enter a valid 11-character IFSC code (e.g. SBIN0001234).',
      ),
    ]);
    final result = validator.validate(cleanInput);
    return IFSCCode._(cleanInput, result);
  }
}
