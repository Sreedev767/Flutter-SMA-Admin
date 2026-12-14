import '../value_object.dart';
import '../../infrastructure/composite_validator.dart';
import '../../infrastructure/rules/atomic_rules.dart';

class PersonName extends ValueObject<String> {
  static final _nameRegex = RegExp(r"^[a-zA-Z\s\-\']{2,50}$");

  const PersonName._(super.value, super.result);

  factory PersonName(String input) {
    final cleanInput = input.replaceAll(RegExp(r'\s+'), ' ').trim();
    final validator = CompositeValidator<String>([
      const RequiredRule<String>(defaultMessage: 'Name is required.'),
      RegexRule(
        regex: _nameRegex,
        defaultMessage: 'Name must contain only alphabets, spaces, hyphens or apostrophes (2-50 chars).',
      ),
    ]);
    final result = validator.validate(cleanInput);
    return PersonName._(cleanInput, result);
  }
}
