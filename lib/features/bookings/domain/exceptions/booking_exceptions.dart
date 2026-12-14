/// Thrown when the backend ACID lock returns HTTP 409 `BED_ALREADY_OCCUPIED`.
class BedAlreadyOccupiedException implements Exception {
  final String message;
  final String? traceId;

  const BedAlreadyOccupiedException(
    this.message, {
    this.traceId,
  });

  @override
  String toString() => message;
}

/// Thrown when `GET /api/Media/SignedKycUrl` returns HTTP 403 (`KYC_ACCESS_DENIED`,
/// `PROPERTY_ACCESS_DENIED`, or `PERMISSION_DENIED`).
class KycAccessRestrictedException implements Exception {
  final String message;
  final String errorCode;

  const KycAccessRestrictedException(
    this.message, {
    this.errorCode = 'KYC_ACCESS_DENIED',
  });

  @override
  String toString() => message;
}

/// Thrown when an online-only ACID mutation (Check-In, Create Booking, Check-Out)
/// is attempted without live network connectivity.
class OfflineOperationBlockedException implements Exception {
  final String message;

  const OfflineOperationBlockedException(this.message);

  @override
  String toString() => message;
}

/// Thrown when `InsertBooking` succeeded (persisting a real `bookingId`),
/// but a subsequent check-in step (KYC upload or `BookingCheckin`) failed (`BUG-14`).
///
/// Carries the created booking metadata and step completion flags so the UI
/// can retry ONLY the remaining step(s) without creating a duplicate booking.
class PartialBookingCheckInException implements Exception {
  final int bookingId;
  final String bookingCode;
  final String? sessionId;
  final bool kycUploaded;
  final bool checkedIn;
  final String failedStep;
  final String message;
  final Object cause;

  const PartialBookingCheckInException({
    required this.bookingId,
    required this.bookingCode,
    this.sessionId,
    required this.kycUploaded,
    required this.checkedIn,
    required this.failedStep,
    required this.message,
    required this.cause,
  });

  @override
  String toString() => message;
}
