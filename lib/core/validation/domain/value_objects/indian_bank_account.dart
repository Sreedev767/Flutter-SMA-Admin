import '../value_object.dart';
import '../../infrastructure/composite_validator.dart';
import '../../infrastructure/rules/atomic_rules.dart';

class IndianBankAccount extends ValueObject<String> {
  static final _accountRegex = RegExp(r'^\d{9,18}$');

  const IndianBankAccount._(super.value, super.result);

  factory IndianBankAccount(String input) {
    final cleanInput = input.replaceAll(RegExp(r'\D'), '');
    final validator = CompositeValidator<String>([
      const RequiredRule<String>(defaultMessage: 'Bank account number is required.'),
      RegexRule(
        regex: _accountRegex,
        defaultMessage: 'Please enter a valid bank account number (9-18 digits).',
      ),
    ]);
    final result = validator.validate(cleanInput);
    return IndianBankAccount._(cleanInput, result);
  }
}
