import 'value_objects/currency_amount.dart';
import 'value_objects/email_address.dart';
import 'value_objects/gstin_number.dart';
import 'value_objects/indian_mobile_number.dart';
import 'value_objects/password_strength.dart';

/// Central, UI-agnostic input validation built on the `core/validation` value
/// objects (`SEC-10`). Every function returns a user-facing error message or
/// `null` when the input is acceptable, so forms and notifiers share one rule
/// set and no form relies on `double.tryParse(...) ?? 0` silent coercion.
abstract final class FormValidators {
  /// Upper bounds (defence-in-depth; the server remains authoritative).
  static const double maxMoneyAmount = 10000000; // ₹1 crore
  static const int maxRoomCapacity = 50;
  static const int maxNameLength = 80;
  static const int maxAddressLength = 250;
  static const int maxNotesLength = 500;
  static const int maxShortTextLength = 100;

  /// Parses a user-entered money string (commas allowed). Returns `null` for
  /// empty, non-numeric, `NaN`, or infinite input.
  static double? parseMoney(String raw) {
    final cleaned = raw.replaceAll(',', '').trim();
    if (cleaned.isEmpty) return null;
    final value = double.tryParse(cleaned);
    if (value == null || value.isNaN || value.isInfinite) return null;
    return value;
  }

  static String? money(
    String raw, {
    String label = 'Amount',
    double min = 0,
    double max = maxMoneyAmount,
    bool required = true,
  }) {
    if (raw.trim().isEmpty) {
      return required ? '$label is required.' : null;
    }
    final value = parseMoney(raw);
    if (value == null) return '$label must be a valid number.';
    if (value < 0) return '$label cannot be negative.';
    if (!CurrencyAmount(value, min: min, max: max).isValid) {
      return '$label must be between ₹${min.toStringAsFixed(0)} and '
          '₹${max.toStringAsFixed(0)}.';
    }
    return null;
  }

  static String? integerInRange(
    String raw, {
    required String label,
    required int min,
    required int max,
    bool required = true,
  }) {
    final text = raw.trim();
    if (text.isEmpty) return required ? '$label is required.' : null;
    final value = int.tryParse(text);
    if (value == null) return '$label must be a whole number.';
    if (value < min || value > max) {
      return '$label must be between $min and $max.';
    }
    return null;
  }

  static String? mobile(String raw, {bool required = true}) {
    if (raw.trim().isEmpty) {
      return required ? 'Mobile number is required.' : null;
    }
    final vo = IndianMobileNumber(raw);
    return vo.isValid ? null : vo.errorMessage;
  }

  static String? email(String raw, {bool required = false}) {
    if (raw.trim().isEmpty) {
      return required ? 'Email address is required.' : null;
    }
    final vo = EmailAddress(raw);
    return vo.isValid ? null : vo.errorMessage;
  }

  static String? gstin(String raw, {bool required = false}) {
    if (raw.trim().isEmpty) {
      return required ? 'GSTIN is required.' : null;
    }
    final vo = GSTINNumber(raw);
    return vo.isValid ? null : vo.errorMessage;
  }

  static String? newPassword(String raw) {
    final vo = PasswordStrength(raw);
    return vo.isValid ? null : vo.errorMessage;
  }

  /// Required free-text name with sane bounds (Unicode-safe: no ASCII-only
  /// regex so Malayalam / Hindi / Tamil names are accepted).
  static String? fullName(String raw, {String label = 'Full name'}) {
    final text = raw.trim();
    if (text.isEmpty) return '$label is required.';
    if (text.length < 2) return '$label must be at least 2 characters.';
    if (text.length > maxNameLength) {
      return '$label must be at most $maxNameLength characters.';
    }
    return null;
  }

  static String? maxLength(String raw, int max, {String label = 'This field'}) {
    if (raw.trim().length > max) {
      return '$label must be at most $max characters.';
    }
    return null;
  }

  /// Returns the first non-null error from [checks], or `null`.
  static String? firstError(Iterable<String? Function()> checks) {
    for (final check in checks) {
      final err = check();
      if (err != null) return err;
    }
    return null;
  }
}
