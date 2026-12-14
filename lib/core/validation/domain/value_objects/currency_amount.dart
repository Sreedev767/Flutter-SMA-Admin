import '../value_object.dart';
import '../../infrastructure/composite_validator.dart';
import '../../infrastructure/rules/atomic_rules.dart';

class CurrencyAmount extends ValueObject<double> {
  const CurrencyAmount._(super.value, super.result);

  factory CurrencyAmount(double amount, {double min = 0.01, double max = 1000000.0}) {
    final validator = CompositeValidator<double>([
      NumericRangeRule(
        min: min,
        max: max,
        defaultMessage: 'Amount must be between ₹$min and ₹$max.',
      ),
    ]);
    final result = validator.validate(amount);
    return CurrencyAmount._(amount, result);
  }
}
