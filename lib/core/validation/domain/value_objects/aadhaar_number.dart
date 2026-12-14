import '../validation_result.dart';
import '../value_object.dart';

class AadhaarNumber extends ValueObject<String> {
  const AadhaarNumber._(super.value, super.result);

  static const List<List<int>> _d = [
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
    [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
    [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
    [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
    [4, 0, 1, 2, 3, 9, 5, 6, 7, 8],
    [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
    [6, 5, 9, 8, 7, 1, 0, 4, 3, 2],
    [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
    [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
    [9, 8, 7, 6, 5, 4, 3, 2, 1, 0]
  ];

  static const List<List<int>> _p = [
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
    [1, 5, 7, 6, 2, 8, 3, 4, 9, 0],
    [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
    [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
    [9, 4, 5, 3, 1, 2, 6, 8, 7, 0],
    [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
    [2, 7, 9, 3, 8, 0, 6, 4, 1, 5],
    [7, 0, 4, 6, 9, 1, 3, 2, 5, 8]
  ];

  static bool _validateVerhoeff(String numStr) {
    int c = 0;
    final reversed = numStr.split('').map(int.parse).toList().reversed.toList();
    for (int i = 0; i < reversed.length; i++) {
      c = _d[c][_p[i % 8][reversed[i]]];
    }
    return c == 0;
  }

  factory AadhaarNumber(String input) {
    final cleanInput = input.replaceAll(RegExp(r'\D'), '');

    if (cleanInput.isEmpty) {
      return AadhaarNumber._(
        cleanInput,
        ValidationResult.failure(const ValidationError(
          messageKey: 'validation.aadhaar_required',
          defaultMessage: 'Aadhaar number is required.',
        )),
      );
    }

    if (cleanInput.length != 12) {
      return AadhaarNumber._(
        cleanInput,
        ValidationResult.failure(const ValidationError(
          messageKey: 'validation.aadhaar_length',
          defaultMessage: 'Aadhaar number must be exactly 12 digits.',
        )),
      );
    }

    if (!_validateVerhoeff(cleanInput)) {
      return AadhaarNumber._(
        cleanInput,
        ValidationResult.failure(const ValidationError(
          messageKey: 'validation.aadhaar_invalid',
          defaultMessage: 'Invalid Aadhaar number (checksum failed).',
        )),
      );
    }

    return AadhaarNumber._(cleanInput, ValidationResult.success(cleanInput));
  }

  String get maskedValue {
    if (value.length == 12) {
      return 'XXXX-XXXX-${value.substring(8)}';
    }
    return value;
  }
}
