import 'dart:convert';
import 'package:dio/dio.dart';

import '../../../../core/network/sp_result_parser.dart';
import '../../domain/exceptions/booking_exceptions.dart';
import '../../domain/services/deposit_settlement_calculator.dart';
import '../dtos/booking_dtos.dart';

abstract class IBookingsRemoteDataSource {
  Future<List<BookingItemDto>> listBookings({
    required int propertyId,
    int page = 1,
    int pageSize = 50,
  });

  Future<BookingItemDto?> getBookingDetails({
    required int propertyId,
    required int bookingId,
  });

  Future<BookingCreateResultDto> insertBooking(
    CreateCheckInBookingPayload payload,
  );

  Future<void> confirmBooking({
    required int propertyId,
    required int bookingId,
  });

  Future<void> bookingCheckin({
    required int propertyId,
    required int bookingId,
    int? roomId,
    int? bedId,
  });

  Future<void> checkoutBooking(CheckoutBookingPayload payload);

  Future<void> emergencyCheckoutBooking(CheckoutBookingPayload payload);

  Future<void> cancelBooking({
    required int propertyId,
    required int bookingId,
    String? reason,
  });

  Future<bool> checkExtensionAvailability(ExtendBookingPayload payload);

  Future<void> confirmExtension(ExtendBookingPayload payload);

  Future<void> addBookingPayment(AddBookingPaymentPayload payload);

  Future<BookingFullBillDto> getBookingFullBill({
    required int propertyId,
    required int bookingId,
  });

  Future<BookingFullBillDto> getBookingInvoice({
    required int propertyId,
    required int bookingId,
  });

  Future<BookingCreateResultDto> regenerateSessionId({
    required int propertyId,
    required int bookingId,
    int? roomId,
  });

  Future<void> uploadKycOccupant({
    required int bookingId,
    required CreateCheckInBookingPayload payload,
    String? sessionId,
  });

  Future<SignedKycUrlDto> getSignedKycUrl({
    required String publicId,
    required int propertyId,
  });
}

/// Live `.NET C#` Bookings, Occupant KYC & Signed Media API data source matching
/// `Flutter/Dorm-Api/API_CONTRACT_SUMMARY.md`.
class BookingsRemoteDataSource implements IBookingsRemoteDataSource {
  final Dio dio;

  BookingsRemoteDataSource({required this.dio});

  Map<String, dynamic> _buildPayload(Map<String, dynamic> params) {
    return <String, dynamic>{
      'BusinessUnit': 'DormIn',
      'Parameter': jsonEncode(params),
    };
  }

  Never _rethrowTranslated(DioException e, {bool isKycEndpoint = false}) {
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    String errorCode = '';
    String message = '';
    String? traceId;

    if (data is Map) {
      errorCode = (data['errorCode'] ?? data['ErrorCode'] ?? '').toString();
      message = (data['message'] ??
              data['Message'] ??
              data['detail'] ??
              data['title'] ??
              '')
          .toString()
          .trim();
      final rawTrace = data['traceId'] ?? data['TraceId'];
      if (rawTrace != null && rawTrace.toString().trim().isNotEmpty) {
        traceId = rawTrace.toString().trim();
      }
    } else if (data is String && data.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map) {
          errorCode =
              (decoded['errorCode'] ?? decoded['ErrorCode'] ?? '').toString();
          message = (decoded['message'] ?? decoded['Message'] ?? '')
              .toString()
              .trim();
        }
      } catch (_) {
        message = data.trim();
      }
    }

    if (statusCode == 409 &&
        (errorCode.toUpperCase() == 'BED_ALREADY_OCCUPIED' ||
            message.toLowerCase().contains('occupied') ||
            message.toLowerCase().contains('already booked'))) {
      throw BedAlreadyOccupiedException(
        message.isNotEmpty
            ? message
            : 'This bed was just occupied or reserved by another staff member. Refreshing room availability now.',
        traceId: traceId,
      );
    }

    if (isKycEndpoint && statusCode == 403) {
      throw KycAccessRestrictedException(
        message.isNotEmpty
            ? message
            : 'Your assigned role does not have permission to view private tenant KYC documents.',
        errorCode: errorCode.isNotEmpty ? errorCode : 'KYC_ACCESS_DENIED',
      );
    }

    throw e;
  }

  @override
  Future<List<BookingItemDto>> listBookings({
    required int propertyId,
    int page = 1,
    int pageSize = 50,
  }) async {
    final response = await dio.post(
      '/api/Booking/ListBookings',
      data: _buildPayload({
        'propertyId': propertyId,
        'page': page,
        'pageSize': pageSize,
      }),
    );
    final rows = SpResultParser.extractMapList(response.data);
    return rows
        .map(
          (m) => BookingItemDto.fromApiMap(m, fallbackPropertyId: propertyId),
        )
        .where((b) => b.bookingId > 0)
        .toList();
  }

  @override
  Future<BookingItemDto?> getBookingDetails({
    required int propertyId,
    required int bookingId,
  }) async {
    final response = await dio.post(
      '/api/Booking/GetBookingDetails',
      data: _buildPayload({
        'propertyId': propertyId,
        'bookingId': bookingId,
      }),
    );
    final rows = SpResultParser.extractMapList(response.data);
    if (rows.isEmpty) return null;
    final dto = BookingItemDto.fromApiMap(
      rows.first,
      fallbackPropertyId: propertyId,
    );
    return dto.bookingId > 0 ? dto : dto.copyWith(bookingId: bookingId);
  }

  @override
  Future<BookingCreateResultDto> insertBooking(
    CreateCheckInBookingPayload payload,
  ) async {
    try {
      final response = await dio.post(
        '/api/Booking/InsertBooking',
        data: _buildPayload(payload.toInsertBookingMap()),
      );
      SpResultParser.assertMutationSuccess(
        response.data,
        fallbackMessage: 'Unable to create booking.',
      );

      final raw = response.data;
      if (raw is List && raw.isNotEmpty && raw.first is Map) {
        final map = Map<String, dynamic>.from(raw.first as Map);
        if (map.containsKey('bookingId') || map.containsKey('BookingId')) {
          return BookingCreateResultDto.fromApiMap(map);
        }
      }
      if (raw is Map) {
        final map = Map<String, dynamic>.from(raw);
        if (map.containsKey('bookingId') || map.containsKey('BookingId')) {
          return BookingCreateResultDto.fromApiMap(map);
        }
      }

      final rows = SpResultParser.extractMapList(raw);
      if (rows.isNotEmpty) {
        return BookingCreateResultDto.fromApiMap(rows.first);
      }

      return const BookingCreateResultDto(
        bookingId: 0,
        bookingStatus: 'Confirmed',
      );
    } on DioException catch (e) {
      _rethrowTranslated(e);
    }
  }

  @override
  Future<void> confirmBooking({
    required int propertyId,
    required int bookingId,
  }) async {
    try {
      final response = await dio.post(
        '/api/Booking/ConfirmBooking',
        data: _buildPayload({
          'propertyId': propertyId,
          'bookingId': bookingId,
        }),
      );
      SpResultParser.assertMutationSuccess(
        response.data,
        fallbackMessage: 'Unable to confirm booking.',
      );
    } on DioException catch (e) {
      _rethrowTranslated(e);
    }
  }

  @override
  Future<void> bookingCheckin({
    required int propertyId,
    required int bookingId,
    int? roomId,
    int? bedId,
  }) async {
    try {
      final response = await dio.post(
        '/api/Booking/BookingCheckin',
        data: _buildPayload({
          'propertyId': propertyId,
          'bookingId': bookingId,
          'roomId': ?roomId,
          'bedId': ?bedId,
          'checkInDateTime': DateTime.now().toIso8601String(),
        }),
      );
      SpResultParser.assertMutationSuccess(
        response.data,
        fallbackMessage: 'Unable to complete check-in.',
      );
    } on DioException catch (e) {
      _rethrowTranslated(e);
    }
  }

  @override
  Future<void> checkoutBooking(CheckoutBookingPayload payload) async {
    try {
      final response = await dio.post(
        '/api/Booking/CheckoutBooking',
        data: _buildPayload(payload.toApiMap()),
      );
      SpResultParser.assertMutationSuccess(
        response.data,
        fallbackMessage: 'Unable to complete check-out.',
      );
    } on DioException catch (e) {
      _rethrowTranslated(e);
    }
  }

  @override
  Future<void> emergencyCheckoutBooking(CheckoutBookingPayload payload) async {
    try {
      final response = await dio.post(
        '/api/Booking/BookingEmergencyCheckout',
        data: _buildPayload(payload.toApiMap()),
      );
      SpResultParser.assertMutationSuccess(
        response.data,
        fallbackMessage: 'Unable to complete emergency check-out.',
      );
    } on DioException catch (e) {
      _rethrowTranslated(e);
    }
  }

  @override
  Future<void> cancelBooking({
    required int propertyId,
    required int bookingId,
    String? reason,
  }) async {
    final response = await dio.post(
      '/api/Booking/CancelBooking',
      data: _buildPayload({
        'propertyId': propertyId,
        'bookingId': bookingId,
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      }),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Unable to cancel booking.',
    );
  }

  @override
  Future<bool> checkExtensionAvailability(ExtendBookingPayload payload) async {
    try {
      final response = await dio.post(
        '/api/Booking/BookingExtensionCheck',
        data: _buildPayload(payload.toApiMap()),
      );
      SpResultParser.assertNoSpError(
        response.data,
        fallbackMessage: 'Unable to check extension availability.',
      );
      final rows = SpResultParser.extractMapList(response.data);
      if (rows.isEmpty) {
        final raw = SpResultParser.extractData(response.data);
        return _parseStrictAvailability(raw);
      }
      final first = rows.first;
      final available =
          first['isAvailable'] ??
          first['IsAvailable'] ??
          first['available'] ??
          first['Available'] ??
          first['canExtend'] ??
          first['CanExtend'];
      return _parseStrictAvailability(available);
    } on FormatException {
      // Fail CLOSED on SP errors or malformed payloads (`BUG-11`).
      return false;
    } on DioException catch (e) {
      _rethrowTranslated(e);
    }
  }

  static bool _parseStrictAvailability(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final lower = value.trim().toLowerCase();
      if (lower == 'true' ||
          lower == '1' ||
          lower == 'yes' ||
          lower == 'available' ||
          lower == 'allowed') {
        return true;
      }
      if (lower == 'false' ||
          lower == '0' ||
          lower == 'no' ||
          lower == 'unavailable' ||
          lower == 'denied' ||
          lower == 'occupied' ||
          lower == 'conflict') {
        return false;
      }
    }
    // Fail CLOSED when server does not affirmatively confirm availability.
    return false;
  }

  @override
  Future<void> confirmExtension(ExtendBookingPayload payload) async {
    try {
      final response = await dio.post(
        '/api/Booking/BookingExtensionConfirm',
        data: _buildPayload(payload.toApiMap()),
      );
      SpResultParser.assertMutationSuccess(
        response.data,
        fallbackMessage: 'Unable to extend booking.',
      );
    } on DioException catch (e) {
      _rethrowTranslated(e);
    }
  }

  @override
  Future<void> addBookingPayment(AddBookingPaymentPayload payload) async {
    final response = await dio.post(
      '/api/Booking/AddBookingPayment',
      data: _buildPayload(payload.toApiMap()),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Unable to record booking payment.',
    );
  }

  @override
  Future<BookingFullBillDto> getBookingFullBill({
    required int propertyId,
    required int bookingId,
  }) async {
    final response = await dio.post(
      '/api/Booking/GetBookingFullBill',
      data: _buildPayload({
        'propertyId': propertyId,
        'bookingId': bookingId,
      }),
    );
    final rows = SpResultParser.extractMapList(response.data);
    if (rows.isEmpty) {
      return BookingFullBillDto(
        bookingId: bookingId,
        invoiceNumber: 'BILL-$bookingId',
      );
    }
    return BookingFullBillDto.fromApiMap(
      rows.first,
      fallbackBookingId: bookingId,
    );
  }

  @override
  Future<BookingFullBillDto> getBookingInvoice({
    required int propertyId,
    required int bookingId,
  }) async {
    final response = await dio.post(
      '/api/Booking/BookingInvoice',
      data: _buildPayload({
        'propertyId': propertyId,
        'bookingId': bookingId,
      }),
    );
    final rows = SpResultParser.extractMapList(response.data);
    if (rows.isEmpty) {
      return BookingFullBillDto(
        bookingId: bookingId,
        invoiceNumber: 'INV-$bookingId',
      );
    }
    return BookingFullBillDto.fromApiMap(
      rows.first,
      fallbackBookingId: bookingId,
    );
  }

  @override
  Future<BookingCreateResultDto> regenerateSessionId({
    required int propertyId,
    required int bookingId,
    int? roomId,
  }) async {
    final response = await dio.post(
      '/api/Booking/RegenerateSessionId',
      data: <String, dynamic>{
        'propertyId': propertyId,
        'bookingId': bookingId,
        'roomId': ?roomId,
        'pageCode': 'CHECKIN',
      },
    );
    final raw = response.data;
    if (raw is List && raw.isNotEmpty && raw.first is Map) {
      return BookingCreateResultDto.fromApiMap(
        Map<String, dynamic>.from(raw.first as Map),
      );
    }
    if (raw is Map) {
      return BookingCreateResultDto.fromApiMap(Map<String, dynamic>.from(raw));
    }
    return BookingCreateResultDto(bookingId: bookingId);
  }

  @override
  Future<void> uploadKycOccupant({
    required int bookingId,
    required CreateCheckInBookingPayload payload,
    String? sessionId,
  }) async {
    final filePath = payload.kycFilePath;
    final fileBytesData = payload.kycFileBytesData;
    final fileName = payload.kycFileName;
    final byteLength = payload.kycFileBytes ?? fileBytesData?.length;
    final hasBytes = fileBytesData != null && fileBytesData.isNotEmpty;
    final hasPath = filePath != null && filePath.trim().isNotEmpty;

    final resolvedName =
        (fileName != null && fileName.trim().isNotEmpty)
        ? fileName.trim()
        : (hasPath
              ? filePath.trim().split('/').last.split('\\').last
              : 'kyc_document.jpg');

    if (hasBytes || hasPath) {
      final validation = validateKycDocumentFile(
        fileName: resolvedName,
        byteLength: byteLength ?? 0,
      );
      if (!validation.isValid) {
        throw FormatException(
          validation.errorMessage ?? 'Invalid KYC document.',
        );
      }
      if (!hasBytes) {
        throw const FormatException(
          'KYC document bytes are missing. Please re-attach the file.',
        );
      }
    }

    final normalizedAadhaar = payload.aadhaarNumber != null
        ? AadhaarPrivacyHelper.forTransmission(
            payload.aadhaarNumber!,
            govtIdType: 'Aadhaar',
          )
        : '';

    final formFields = <String, dynamic>{
      'bookingId': bookingId,
      'propertyId': payload.propertyId,
      'roomId': payload.roomId,
      'bedId': payload.bedId,
      if (sessionId != null && sessionId.isNotEmpty) 'sessionId': sessionId,
      'occupants[0].name': payload.tenantName.trim(),
      'occupants[0].mobile': payload.tenantPhone.trim(),
      if (payload.tenantEmail != null && payload.tenantEmail!.trim().isNotEmpty)
        'occupants[0].email': payload.tenantEmail!.trim(),
      'occupants[0].profession': 'Resident',
      if (normalizedAadhaar.isNotEmpty) 'occupants[0].govtId': normalizedAadhaar,
      if (normalizedAadhaar.isNotEmpty) 'occupants[0].govtIdType': 'Aadhaar',
      'occupants[0].checkInDate': payload.checkInDate.toIso8601String(),
      if (payload.expectedCheckOutDate != null)
        'occupants[0].checkOutDate':
            payload.expectedCheckOutDate!.toIso8601String(),
    };

    if (hasBytes) {
      formFields['occupants[0].file'] = MultipartFile.fromBytes(
        fileBytesData,
        filename: resolvedName,
      );
    }

    final formData = FormData.fromMap(formFields);

    final response = await dio.post(
      '/api/Occupant/InsertOccupant',
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Failed to upload occupant KYC document.',
    );
  }

  @override
  Future<SignedKycUrlDto> getSignedKycUrl({
    required String publicId,
    required int propertyId,
  }) async {
    try {
      final response = await dio.get(
        '/api/Media/SignedKycUrl',
        queryParameters: <String, dynamic>{
          'publicId': publicId,
          'propertyId': propertyId,
        },
      );
      final raw = response.data;
      if (raw is Map) {
        final dto = SignedKycUrlDto.fromApiMap(Map<String, dynamic>.from(raw));
        if (dto.signedUrl.isNotEmpty) {
          return dto;
        }
      }
      final rows = SpResultParser.extractMapList(raw);
      if (rows.isNotEmpty) {
        return SignedKycUrlDto.fromApiMap(rows.first);
      }
      throw const FormatException('Signed KYC URL was not returned by server.');
    } on DioException catch (e) {
      _rethrowTranslated(e, isKycEndpoint: true);
    }
  }
}
