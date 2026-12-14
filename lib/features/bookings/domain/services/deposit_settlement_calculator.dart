import 'package:equatable/equatable.dart';

/// Pure immutable calculation output for Check-Out Security Deposit Settlement.
class DepositSettlementSummary extends Equatable {
  final double securityDepositHeld;
  final double pendingRentDues;
  final double electricityExtraCharges;
  final double damagesDeductions;
  final double totalDeductions;

  /// Positive => refund owed to tenant; Negative => balance payable by tenant.
  final double netAmount;

  const DepositSettlementSummary({
    required this.securityDepositHeld,
    required this.pendingRentDues,
    required this.electricityExtraCharges,
    required this.damagesDeductions,
    required this.totalDeductions,
    required this.netAmount,
  });

  bool get isRefundToTenant => netAmount >= 0;

  double get refundableAmount => netAmount > 0 ? netAmount : 0.0;

  double get payableByTenantAmount => netAmount < 0 ? netAmount.abs() : 0.0;

  @override
  List<Object?> get props => [
    securityDepositHeld,
    pendingRentDues,
    electricityExtraCharges,
    damagesDeductions,
    totalDeductions,
    netAmount,
  ];
}

/// Pure, deterministic Security Deposit Settlement Calculator.
abstract final class DepositSettlementCalculator {
  static double _clampNonNegative(double value) {
    if (value.isNaN || value.isInfinite || value < 0) return 0.0;
    return value;
  }

  static DepositSettlementSummary calculate({
    required double securityDepositHeld,
    required double pendingRentDues,
    double electricityExtraCharges = 0.0,
    double damagesDeductions = 0.0,
  }) {
    final deposit = _clampNonNegative(securityDepositHeld);
    final dues = _clampNonNegative(pendingRentDues);
    final extra = _clampNonNegative(electricityExtraCharges);
    final damages = _clampNonNegative(damagesDeductions);
    final totalDeductions = dues + extra + damages;
    final net = deposit - totalDeductions;

    return DepositSettlementSummary(
      securityDepositHeld: deposit,
      pendingRentDues: dues,
      electricityExtraCharges: extra,
      damagesDeductions: damages,
      totalDeductions: totalDeductions,
      netAmount: net,
    );
  }
}

/// DPDP Act 2023 Aadhaar validation & masking helpers.
abstract final class AadhaarPrivacyHelper {
  static String digitsOnly(String input) =>
      input.replaceAll(RegExp(r'[^0-9]'), '');

  static bool isValidAadhaar(String input) => digitsOnly(input).length == 12;

  static final RegExp _maskedPattern = RegExp(
    r'^X{4}-X{4}-\d{4}$',
    caseSensitive: false,
  );

  static bool isAlreadyMasked(String? raw) =>
      raw != null && _maskedPattern.hasMatch(raw.trim());

  /// `true` only when [govtIdType] explicitly denotes an Aadhaar number.
  static bool isAadhaarType(String? govtIdType) {
    final t = (govtIdType ?? '').trim().toLowerCase();
    return t.contains('aadhaar') || t.contains('aadhar');
  }

  /// Masks any 12-digit Aadhaar (or already-masked string) as `XXXX-XXXX-1234`.
  static String mask(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    final trimmed = raw.trim();
    if (_maskedPattern.hasMatch(trimmed)) {
      return trimmed.toUpperCase();
    }
    final digits = digitsOnly(trimmed);
    if (digits.length >= 4) {
      final last4 = digits.substring(digits.length - 4);
      return 'XXXX-XXXX-$last4';
    }
    return 'XXXX-XXXX-XXXX';
  }

  /// Normalizes non-Aadhaar government IDs (PAN, Passport, Voter ID, Driving
  /// Licence) while PRESERVING letters: strips separators/whitespace only and
  /// upper-cases. (`digitsOnly` would corrupt `ABCDE1234F` into `1234`.)
  static String normalizeAlphanumericId(String? raw) {
    if (raw == null) return '';
    return raw.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
  }

  /// Returns the ONLY representation of a government ID that may be
  /// serialized to the server (`SEC-06`):
  ///   * Aadhaar -> `XXXX-XXXX-1234` (raw 12 digits NEVER leave the device).
  ///     An unmaskable value (not 12 digits and not already masked) yields `''`.
  ///   * PAN / Passport / others -> normalized alphanumeric value.
  static String forTransmission(String? raw, {String? govtIdType}) {
    if (raw == null || raw.trim().isEmpty) return '';
    final typeBlank = (govtIdType ?? '').trim().isEmpty;
    // Untyped legacy payloads: decide by shape (purely numeric => Aadhaar).
    final treatAsAadhaar = typeBlank
        ? (isAlreadyMasked(raw) || RegExp(r'^[0-9\s-]+$').hasMatch(raw.trim()))
        : isAadhaarType(govtIdType);
    if (treatAsAadhaar) {
      if (isAlreadyMasked(raw)) return raw.trim().toUpperCase();
      return isValidAadhaar(raw) ? mask(raw) : '';
    }
    return normalizeAlphanumericId(raw);
  }

  /// Display-safe representation for reports/cards: masks Aadhaar-typed values
  /// and any bare 12-digit number; leaves other alphanumeric IDs untouched.
  static String forDisplay(String? raw, {String? govtIdType}) {
    if (raw == null || raw.trim().isEmpty) return '';
    final trimmed = raw.trim();
    if (isAlreadyMasked(trimmed)) return trimmed.toUpperCase();
    final looksLikeBareAadhaar = isValidAadhaar(trimmed) &&
        RegExp(r'^[0-9\s-]+$').hasMatch(trimmed);
    if (looksLikeBareAadhaar || isAadhaarType(govtIdType)) {
      return mask(trimmed);
    }
    return trimmed;
  }
}

const int kMaxKycDocumentBytes = 5 * 1024 * 1024; // 5 MB

class KycFileValidationResult {
  final bool isValid;
  final String? errorMessage;
  final String? mimeType;

  const KycFileValidationResult._({
    required this.isValid,
    this.errorMessage,
    this.mimeType,
  });

  const KycFileValidationResult.valid(String mimeType)
    : this._(isValid: true, mimeType: mimeType);

  const KycFileValidationResult.invalid(String errorMessage)
    : this._(isValid: false, errorMessage: errorMessage);
}

/// Validates KYC upload files client-side: max 5 MB, allowed JPEG/PNG/WebP/PDF.
KycFileValidationResult validateKycDocumentFile({
  required String fileName,
  required int byteLength,
}) {
  if (byteLength <= 0) {
    return const KycFileValidationResult.invalid(
      'Selected KYC file is empty. Please choose another document.',
    );
  }
  if (byteLength > kMaxKycDocumentBytes) {
    final sizeMb = (byteLength / (1024 * 1024)).toStringAsFixed(1);
    return KycFileValidationResult.invalid(
      'KYC file is $sizeMb MB. Maximum allowed size is 5.0 MB.',
    );
  }

  final lower = fileName.trim().toLowerCase();
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) {
    return const KycFileValidationResult.valid('image/jpeg');
  }
  if (lower.endsWith('.png')) {
    return const KycFileValidationResult.valid('image/png');
  }
  if (lower.endsWith('.webp')) {
    return const KycFileValidationResult.valid('image/webp');
  }
  if (lower.endsWith('.pdf')) {
    return const KycFileValidationResult.valid('application/pdf');
  }

  return const KycFileValidationResult.invalid(
    'Unsupported KYC file. Please upload a JPEG, PNG, WebP, or PDF document.',
  );
}
