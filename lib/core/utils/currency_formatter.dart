class CurrencyFormatter {
  const CurrencyFormatter._();

  /// Formats numbers to INR currency format: e.g. ₹21,000.00
  static String format(num? amount, {bool decimal = true}) {
    if (amount == null) return '₹0';
    final double val = amount.toDouble();
    final bool isNegative = val < 0;
    final double absVal = val.abs();

    final parts = (decimal ? absVal.toStringAsFixed(2) : absVal.toStringAsFixed(0)).split('.');
    final intPart = parts[0];
    final decPart = parts.length > 1 ? '.${parts[1]}' : '';

    String formattedInt;
    if (intPart.length <= 3) {
      formattedInt = intPart;
    } else {
      final lastThree = intPart.substring(intPart.length - 3);
      final remaining = intPart.substring(0, intPart.length - 3);
      final formattedRemaining = remaining.replaceAllMapped(
        RegExp(r'(\d)(?=(\d\d)+$)'),
        (Match m) => '${m[1]},',
      );
      formattedInt = '$formattedRemaining,$lastThree';
    }

    return '${isNegative ? '-' : ''}₹$formattedInt$decPart';
  }

  /// Compact representation: e.g. ₹1.2L, ₹45.5k
  static String compact(num? amount) {
    if (amount == null) return '₹0';
    final double val = amount.toDouble();
    final bool isNegative = val < 0;
    final double absVal = val.abs();

    String result;
    if (absVal >= 10000000) {
      result = '₹${(absVal / 10000000).toStringAsFixed(1)}Cr';
    } else if (absVal >= 100000) {
      result = '₹${(absVal / 100000).toStringAsFixed(1)}L';
    } else if (absVal >= 1000) {
      result = '₹${(absVal / 1000).toStringAsFixed(1)}k';
    } else {
      result = '₹${absVal.toStringAsFixed(0)}';
    }
    return isNegative ? '-$result' : result;
  }
}

