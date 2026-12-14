import '../../infrastructure/dtos/booking_dtos.dart';

abstract class IBookingsRepository {
  Future<List<BookingItemDto>> listBookings({
    required int propertyId,
    int page = 1,
    int pageSize = 50,
  });

  Future<BookingItemDto?> getBookingDetails({
    required int propertyId,
    required int bookingId,
  });

  /// Creates booking + optional private KYC upload + optional immediate check-in.
  /// Strictly requires live connectivity (never queued offline).
  Future<BookingCreateResultDto> createBookingAndCheckIn(
    CreateCheckInBookingPayload payload,
  );

  Future<void> confirmBooking({
    required int propertyId,
    required int bookingId,
  });

  Future<void> checkInBooking({
    required int propertyId,
    required int bookingId,
    int? roomId,
    int? bedId,
  });

  Future<void> checkOutBooking(CheckoutBookingPayload payload);

  Future<void> cancelBooking({
    required int propertyId,
    required int bookingId,
    String? reason,
  });

  Future<void> extendBooking(ExtendBookingPayload payload);

  Future<void> addBookingPayment(AddBookingPaymentPayload payload);

  Future<BookingFullBillDto> getBookingFullBill({
    required int propertyId,
    required int bookingId,
  });

  Future<BookingFullBillDto> getBookingInvoice({
    required int propertyId,
    required int bookingId,
  });

  Future<BookingCreateResultDto> regenerateQrSession({
    required int propertyId,
    required int bookingId,
    int? roomId,
  });

  Future<SignedKycUrlDto> getSignedKycUrl({
    required String publicId,
    required int propertyId,
  });
}
