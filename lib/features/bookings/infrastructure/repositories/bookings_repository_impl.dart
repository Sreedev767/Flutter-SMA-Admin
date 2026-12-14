import '../../../../core/connectivity/i_connectivity_service.dart';
import '../../domain/exceptions/booking_exceptions.dart';
import '../../domain/repositories/i_bookings_repository.dart';
import '../datasources/bookings_remote_data_source.dart';
import '../dtos/booking_dtos.dart';

/// Concrete Bookings repository enforcing online-only ACID mutations for
/// Check-In, Create Booking, and Check-Out (never queued offline).
class BookingsRepositoryImpl implements IBookingsRepository {
  final IBookingsRemoteDataSource remoteDataSource;
  final IConnectivityService connectivityService;

  BookingsRepositoryImpl({
    required this.remoteDataSource,
    required this.connectivityService,
  });

  Future<void> _requireOnline(String operationName) async {
    final online = await connectivityService.hasInternetConnection();
    if (!online) {
      throw OfflineOperationBlockedException(
        '$operationName requires an active internet connection to prevent double-bookings and payment conflicts. Please reconnect and try again.',
      );
    }
  }

  @override
  Future<List<BookingItemDto>> listBookings({
    required int propertyId,
    int page = 1,
    int pageSize = 50,
  }) {
    return remoteDataSource.listBookings(
      propertyId: propertyId,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<BookingItemDto?> getBookingDetails({
    required int propertyId,
    required int bookingId,
  }) {
    return remoteDataSource.getBookingDetails(
      propertyId: propertyId,
      bookingId: bookingId,
    );
  }

  @override
  Future<BookingCreateResultDto> createBookingAndCheckIn(
    CreateCheckInBookingPayload payload,
  ) async {
    await _requireOnline('Check-In');

    // Step 1: Create booking once; if retrying after a partial failure (`BUG-14`),
    // reuse the already-created `existingBookingId` instead of duplicating.
    final BookingCreateResultDto created;
    if (payload.existingBookingId != null && payload.existingBookingId! > 0) {
      created = BookingCreateResultDto(
        bookingId: payload.existingBookingId!,
        sessionId: payload.existingSessionId,
        bookingStatus: payload.skipBookingCheckIn ? 'CheckedIn' : 'Confirmed',
      );
    } else {
      created = await remoteDataSource.insertBooking(payload);
    }

    final bookingRef =
        (payload.existingBookingCode?.trim().isNotEmpty ?? false)
        ? payload.existingBookingCode!.trim()
        : 'BK-${created.bookingId}';

    var kycUploaded = payload.skipKycUpload;
    var checkedIn =
        payload.skipBookingCheckIn ||
        created.bookingStatus.toLowerCase() == 'checkedin';

    final hasKycAttachment =
        (payload.kycFileBytesData != null &&
            payload.kycFileBytesData!.isNotEmpty) ||
        (payload.kycFilePath != null && payload.kycFilePath!.trim().isNotEmpty);

    // Step 2: Upload KYC occupant document if attached and not yet uploaded.
    if (!kycUploaded && created.bookingId > 0 && hasKycAttachment) {
      try {
        await remoteDataSource.uploadKycOccupant(
          bookingId: created.bookingId,
          payload: payload,
          sessionId: created.sessionId,
        );
        kycUploaded = true;
      } catch (e) {
        throw PartialBookingCheckInException(
          bookingId: created.bookingId,
          bookingCode: bookingRef,
          sessionId: created.sessionId,
          kycUploaded: false,
          checkedIn: checkedIn,
          failedStep: 'kyc_upload',
          message:
              'Booking $bookingRef was created, but KYC upload failed. Retry to finish without creating a duplicate booking.',
          cause: e,
        );
      }
    } else {
      kycUploaded = true;
    }

    // Step 3: Activate immediate check-in if requested and not yet checked in.
    if (payload.immediateCheckIn && created.bookingId > 0 && !checkedIn) {
      try {
        await remoteDataSource.bookingCheckin(
          propertyId: payload.propertyId,
          bookingId: created.bookingId,
          roomId: payload.roomId,
          bedId: payload.bedId,
        );
        checkedIn = true;
        return created.copyWith(bookingStatus: 'CheckedIn');
      } catch (e) {
        throw PartialBookingCheckInException(
          bookingId: created.bookingId,
          bookingCode: bookingRef,
          sessionId: created.sessionId,
          kycUploaded: kycUploaded,
          checkedIn: false,
          failedStep: 'booking_checkin',
          message:
              'Booking $bookingRef was created, but activating check-in failed. Retry to finish without creating a duplicate booking.',
          cause: e,
        );
      }
    }

    return checkedIn ? created.copyWith(bookingStatus: 'CheckedIn') : created;
  }

  @override
  Future<void> confirmBooking({
    required int propertyId,
    required int bookingId,
  }) async {
    await _requireOnline('Confirm Booking');
    return remoteDataSource.confirmBooking(
      propertyId: propertyId,
      bookingId: bookingId,
    );
  }

  @override
  Future<void> checkInBooking({
    required int propertyId,
    required int bookingId,
    int? roomId,
    int? bedId,
  }) async {
    await _requireOnline('Check-In');
    return remoteDataSource.bookingCheckin(
      propertyId: propertyId,
      bookingId: bookingId,
      roomId: roomId,
      bedId: bedId,
    );
  }

  @override
  Future<void> checkOutBooking(CheckoutBookingPayload payload) async {
    await _requireOnline('Check-Out');
    if (payload.isEmergencyCheckout) {
      return remoteDataSource.emergencyCheckoutBooking(payload);
    }
    return remoteDataSource.checkoutBooking(payload);
  }

  @override
  Future<void> cancelBooking({
    required int propertyId,
    required int bookingId,
    String? reason,
  }) {
    return remoteDataSource.cancelBooking(
      propertyId: propertyId,
      bookingId: bookingId,
      reason: reason,
    );
  }

  @override
  Future<void> extendBooking(ExtendBookingPayload payload) async {
    await _requireOnline('Extend Stay');
    final isAvailable = await remoteDataSource.checkExtensionAvailability(
      payload,
    );
    if (!isAvailable) {
      throw const BedAlreadyOccupiedException(
        'Selected bed is reserved by another booking during the extension period.',
      );
    }
    return remoteDataSource.confirmExtension(payload);
  }

  @override
  Future<void> addBookingPayment(AddBookingPaymentPayload payload) async {
    await _requireOnline('Record Payment');
    return remoteDataSource.addBookingPayment(payload);
  }

  @override
  Future<BookingFullBillDto> getBookingFullBill({
    required int propertyId,
    required int bookingId,
  }) {
    return remoteDataSource.getBookingFullBill(
      propertyId: propertyId,
      bookingId: bookingId,
    );
  }

  @override
  Future<BookingFullBillDto> getBookingInvoice({
    required int propertyId,
    required int bookingId,
  }) {
    return remoteDataSource.getBookingInvoice(
      propertyId: propertyId,
      bookingId: bookingId,
    );
  }

  @override
  Future<BookingCreateResultDto> regenerateQrSession({
    required int propertyId,
    required int bookingId,
    int? roomId,
  }) {
    return remoteDataSource.regenerateSessionId(
      propertyId: propertyId,
      bookingId: bookingId,
      roomId: roomId,
    );
  }

  @override
  Future<SignedKycUrlDto> getSignedKycUrl({
    required String publicId,
    required int propertyId,
  }) {
    return remoteDataSource.getSignedKycUrl(
      publicId: publicId,
      propertyId: propertyId,
    );
  }
}
