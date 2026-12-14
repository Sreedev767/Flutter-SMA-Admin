import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/services/deposit_settlement_calculator.dart';

part 'booking_dtos.freezed.dart';
part 'booking_dtos.g.dart';

enum BookingStatus { active, upcoming, notice, checkedOut, cancelled }

extension BookingStatusX on BookingStatus {
  String get label => switch (this) {
    BookingStatus.active => 'Active',
    BookingStatus.upcoming => 'Upcoming',
    BookingStatus.notice => 'On Notice',
    BookingStatus.checkedOut => 'Checked Out',
    BookingStatus.cancelled => 'Cancelled',
  };

  String get apiValue => switch (this) {
    BookingStatus.active => 'CheckedIn',
    BookingStatus.upcoming => 'Confirmed',
    BookingStatus.notice => 'OnNotice',
    BookingStatus.checkedOut => 'CheckedOut',
    BookingStatus.cancelled => 'Cancelled',
  };
}

BookingStatus parseBookingStatus(dynamic raw, {bool isOnNotice = false}) {
  if (isOnNotice) return BookingStatus.notice;
  final normalized = (raw ?? '').toString().trim().toLowerCase();
  if (normalized.contains('cancel')) return BookingStatus.cancelled;
  if (normalized.contains('checkedout') ||
      normalized.contains('checked_out') ||
      normalized.contains('checked out') ||
      normalized.contains('completed') ||
      normalized.contains('vacated')) {
    return BookingStatus.checkedOut;
  }
  if (normalized.contains('notice') || normalized.contains('vacating')) {
    return BookingStatus.notice;
  }
  if (normalized.contains('checkedin') ||
      normalized.contains('checked_in') ||
      normalized.contains('checked in') ||
      normalized.contains('active') ||
      normalized.contains('occup')) {
    return BookingStatus.active;
  }
  if (normalized.contains('upcoming') ||
      normalized.contains('confirm') ||
      normalized.contains('pending') ||
      normalized.contains('reserved') ||
      normalized.contains('booked')) {
    return BookingStatus.upcoming;
  }
  return BookingStatus.upcoming;
}

dynamic _ci(Map<String, dynamic> map, String key) {
  if (map.containsKey(key)) return map[key];
  final lower = key.toLowerCase();
  for (final entry in map.entries) {
    if (entry.key.toLowerCase() == lower) return entry.value;
  }
  return null;
}

int _readInt(Map<String, dynamic> map, List<String> keys, {int fallback = 0}) {
  for (final k in keys) {
    final v = _ci(map, k);
    if (v == null) continue;
    if (v is int) return v;
    if (v is num) return v.toInt();
    final parsed = int.tryParse(v.toString().trim());
    if (parsed != null) return parsed;
  }
  return fallback;
}

int? _readNullableInt(Map<String, dynamic> map, List<String> keys) {
  for (final k in keys) {
    final v = _ci(map, k);
    if (v == null) continue;
    if (v is int) return v;
    if (v is num) return v.toInt();
    final parsed = int.tryParse(v.toString().trim());
    if (parsed != null) return parsed;
  }
  return null;
}

double _readDouble(
  Map<String, dynamic> map,
  List<String> keys, {
  double fallback = 0.0,
}) {
  for (final k in keys) {
    final v = _ci(map, k);
    if (v == null) continue;
    if (v is num) return v.toDouble();
    final parsed = double.tryParse(v.toString().replaceAll(',', '').trim());
    if (parsed != null) return parsed;
  }
  return fallback;
}

String _readString(
  Map<String, dynamic> map,
  List<String> keys, {
  String fallback = '',
}) {
  for (final k in keys) {
    final v = _ci(map, k);
    if (v == null) continue;
    final s = v.toString().trim();
    if (s.isNotEmpty && s.toLowerCase() != 'null') return s;
  }
  return fallback;
}

String? _readNullableString(Map<String, dynamic> map, List<String> keys) {
  final s = _readString(map, keys);
  return s.isEmpty ? null : s;
}

bool _readBool(Map<String, dynamic> map, List<String> keys) {
  for (final k in keys) {
    final v = _ci(map, k);
    if (v == null) continue;
    if (v is bool) return v;
    if (v is num) return v != 0;
    final s = v.toString().trim().toLowerCase();
    if (s == 'true' || s == '1' || s == 'yes') return true;
  }
  return false;
}

String _formatDateOnly(String raw) {
  if (raw.isEmpty) return '';
  final dt = DateTime.tryParse(raw);
  if (dt == null) return raw;
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
}

@freezed
abstract class BookingItemDto with _$BookingItemDto {
  const BookingItemDto._();

  const factory BookingItemDto({
    required int bookingId,
    @Default('') String bookingCode,
    @Default(0) int propertyId,
    int? roomId,
    @Default('') String roomNumber,
    int? bedId,
    @Default('') String bedNumber,
    @Default('') String floorName,
    required String tenantName,
    @Default('') String tenantPhone,
    String? tenantEmail,
    String? emergencyContact,
    String? maskedAadhaar,
    String? kycPublicId,
    @Default('Aadhaar') String kycDocumentType,
    @Default('') String checkInDate,
    @Default('') String checkOutDate,
    @Default(0.0) double monthlyRent,
    @Default(0.0) double securityDeposit,
    @Default(0.0) double advancePaid,
    @Default(0.0) double pendingDues,
    @Default(0.0) double totalAmount,
    @Default(BookingStatus.upcoming) BookingStatus status,
    @Default('Pending') String paymentStatus,
    @Default('Held') String depositStatus,
    String? sessionId,
    String? qrLink,
    String? notes,
  }) = _BookingItemDto;

  factory BookingItemDto.fromJson(Map<String, dynamic> json) =>
      _$BookingItemDtoFromJson(json);

  factory BookingItemDto.fromApiMap(
    Map<String, dynamic> map, {
    int fallbackPropertyId = 0,
  }) {
    final bookingId = _readInt(map, ['bookingId', 'BookingId', 'id', 'Id']);
    final rawAadhaar = _readNullableString(map, [
      'maskedAadhaar',
      'aadhaarNumber',
      'AadhaarNumber',
      'govtId',
      'GovtId',
      'idProofNumber',
      'aadharNumber',
    ]);
    final isOnNotice = _readBool(map, ['isOnNotice', 'onNotice', 'IsOnNotice']);
    final status = parseBookingStatus(
      _ci(map, 'bookingStatus') ?? _ci(map, 'status'),
      isOnNotice: isOnNotice,
    );

    final monthlyRent = _readDouble(map, [
      'monthlyRent',
      'MonthlyRent',
      'rentAmount',
      'rent',
      'tariff',
    ]);
    final totalAmount = _readDouble(map, [
      'totalAmount',
      'TotalAmount',
      'grandTotal',
    ], fallback: monthlyRent);
    final advancePaid = _readDouble(map, [
      'advancePaid',
      'AdvancePaid',
      'paidAmount',
      'PaidAmount',
      'amountPaid',
    ]);
    final pendingDues = _readDouble(
      map,
      [
        'pendingDues',
        'PendingDues',
        'balanceDue',
        'BalanceDue',
        'dueAmount',
        'pendingAmount',
      ],
      fallback: totalAmount > advancePaid ? totalAmount - advancePaid : 0.0,
    );
    final deposit = _readDouble(map, [
      'securityDeposit',
      'SecurityDeposit',
      'depositAmount',
      'deposit',
    ]);

    return BookingItemDto(
      bookingId: bookingId,
      bookingCode: _readString(map, [
        'bookingCode',
        'BookingCode',
        'referenceCode',
      ], fallback: 'BK-$bookingId'),
      propertyId: _readInt(
        map,
        ['propertyId', 'PropertyId'],
        fallback: fallbackPropertyId,
      ),
      roomId: _readNullableInt(map, ['roomId', 'RoomId']),
      roomNumber: _readString(map, [
        'roomNumber',
        'RoomNumber',
        'roomNumbers',
        'RoomNumbers',
        'roomNo',
      ]),
      bedId: _readNullableInt(map, ['bedId', 'BedId']),
      bedNumber: _readString(map, [
        'bedNumber',
        'BedNumber',
        'bedCode',
        'bedName',
      ]),
      floorName: _readString(map, ['floorName', 'FloorName', 'floor']),
      tenantName: _readString(map, [
        'tenantName',
        'TenantName',
        'guestName',
        'GuestName',
        'occupantName',
        'OccupantName',
        'bookedBy',
        'BookedBy',
        'customerName',
      ], fallback: 'Tenant #$bookingId'),
      tenantPhone: _readString(map, [
        'tenantPhone',
        'contactPhone',
        'ContactPhone',
        'mobile',
        'Mobile',
        'phone',
        'guestPhone',
      ]),
      tenantEmail: _readNullableString(map, [
        'tenantEmail',
        'contactEmail',
        'ContactEmail',
        'email',
        'Email',
      ]),
      emergencyContact: _readNullableString(map, [
        'emergencyContact',
        'EmergencyContact',
        'guardianContact',
        'guardianPhone',
      ]),
      maskedAadhaar: rawAadhaar != null
          ? AadhaarPrivacyHelper.mask(rawAadhaar)
          : null,
      kycPublicId: _readNullableString(map, [
        'kycPublicId',
        'KycPublicId',
        'publicId',
        'PublicId',
        'documentPublicId',
        'idProofPublicId',
        'govtIdPublicId',
      ]),
      kycDocumentType: _readString(map, [
        'kycDocumentType',
        'govtIdType',
        'GovtIdType',
      ], fallback: 'Aadhaar'),
      checkInDate: _readString(map, [
        'checkInDate',
        'CheckInDate',
        'checkinDate',
        'startDate',
      ]),
      checkOutDate: _readString(map, [
        'checkOutDate',
        'CheckOutDate',
        'checkoutDate',
        'expectedCheckOutDate',
        'endDate',
      ]),
      monthlyRent: monthlyRent,
      securityDeposit: deposit,
      advancePaid: advancePaid,
      pendingDues: pendingDues,
      totalAmount: totalAmount,
      status: status,
      paymentStatus: _readString(
        map,
        ['paymentStatus', 'PaymentStatus'],
        fallback: pendingDues <= 0 ? 'Paid' : 'Pending',
      ),
      depositStatus: _readString(
        map,
        ['depositStatus', 'DepositStatus'],
        fallback: deposit > 0 ? 'Held' : 'None',
      ),
      sessionId: _readNullableString(map, ['sessionId', 'SessionId']),
      qrLink: _readNullableString(map, ['qrLink', 'QrLink', 'qrCode']),
      notes: _readNullableString(map, ['remarks', 'Remarks', 'notes', 'Notes']),
    );
  }

  String get formattedCheckInDate => _formatDateOnly(checkInDate);
  String get formattedCheckOutDate =>
      checkOutDate.isEmpty ? 'Open Stay' : _formatDateOnly(checkOutDate);

  String get roomBedLabel {
    final parts = <String>[
      if (roomNumber.isNotEmpty) 'Room $roomNumber',
      if (bedNumber.isNotEmpty) 'Bed $bedNumber',
    ];
    return parts.isEmpty ? 'Unassigned' : parts.join(' · ');
  }
}

@freezed
abstract class BookingCreateResultDto with _$BookingCreateResultDto {
  const factory BookingCreateResultDto({
    required int bookingId,
    @Default('Confirmed') String bookingStatus,
    String? qrCode,
    String? qrLink,
    String? sessionId,
    String? message,
  }) = _BookingCreateResultDto;

  factory BookingCreateResultDto.fromJson(Map<String, dynamic> json) =>
      _$BookingCreateResultDtoFromJson(json);

  factory BookingCreateResultDto.fromApiMap(Map<String, dynamic> map) {
    return BookingCreateResultDto(
      bookingId: _readInt(map, ['bookingId', 'BookingId', 'id', 'Id']),
      bookingStatus: _readString(map, [
        'bookingStatus',
        'BookingStatus',
        'status',
      ], fallback: 'Confirmed'),
      qrCode: _readNullableString(map, ['qrCode', 'QrCode']),
      qrLink: _readNullableString(map, ['qrLink', 'QrLink']),
      sessionId: _readNullableString(map, ['sessionId', 'SessionId']),
      message: _readNullableString(map, ['result', 'Result', 'message']),
    );
  }
}

@freezed
abstract class BookingBillLineDto with _$BookingBillLineDto {
  const factory BookingBillLineDto({
    required String label,
    @Default('Charge') String category,
    @Default(0.0) double amount,
    String? date,
  }) = _BookingBillLineDto;

  factory BookingBillLineDto.fromJson(Map<String, dynamic> json) =>
      _$BookingBillLineDtoFromJson(json);

  factory BookingBillLineDto.fromApiMap(Map<String, dynamic> map) {
    return BookingBillLineDto(
      label: _readString(map, [
        'label',
        'description',
        'Description',
        'itemName',
        'particulars',
        'feeType',
      ], fallback: 'Room Tariff'),
      category: _readString(map, [
        'category',
        'Category',
        'type',
      ], fallback: 'Charge'),
      amount: _readDouble(map, ['amount', 'Amount', 'total', 'Total', 'price']),
      date: _readNullableString(map, ['date', 'Date', 'createdDate']),
    );
  }
}

@freezed
abstract class BookingFullBillDto with _$BookingFullBillDto {
  const factory BookingFullBillDto({
    required int bookingId,
    @Default('') String invoiceNumber,
    @Default('') String tenantName,
    @Default('') String roomNumber,
    @Default('') String bedNumber,
    @Default(0.0) double subtotal,
    @Default(0.0) double taxAmount,
    @Default(0.0) double totalAmount,
    @Default(0.0) double paidAmount,
    @Default(0.0) double balanceDue,
    @Default(0.0) double securityDeposit,
    @Default(<BookingBillLineDto>[]) List<BookingBillLineDto> lineItems,
  }) = _BookingFullBillDto;

  factory BookingFullBillDto.fromJson(Map<String, dynamic> json) =>
      _$BookingFullBillDtoFromJson(json);

  factory BookingFullBillDto.fromApiMap(
    Map<String, dynamic> map, {
    int fallbackBookingId = 0,
  }) {
    final rawItems =
        _ci(map, 'lineItems') ?? _ci(map, 'items') ?? _ci(map, 'charges');
    final items = <BookingBillLineDto>[];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map) {
          items.add(
            BookingBillLineDto.fromApiMap(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    final id = _readInt(
      map,
      ['bookingId', 'BookingId'],
      fallback: fallbackBookingId,
    );
    final subtotal = _readDouble(map, [
      'subtotal',
      'SubTotal',
      'rentAmount',
      'baseAmount',
    ]);
    final tax = _readDouble(map, ['taxAmount', 'TaxAmount', 'gstAmount', 'tax']);
    final total = _readDouble(
      map,
      ['totalAmount', 'TotalAmount', 'grandTotal', 'netTotal'],
      fallback: subtotal + tax,
    );
    final paid = _readDouble(map, [
      'paidAmount',
      'PaidAmount',
      'amountPaid',
      'advancePaid',
    ]);
    final balance = _readDouble(
      map,
      ['balanceDue', 'BalanceDue', 'pendingDues', 'dueAmount'],
      fallback: total > paid ? total - paid : 0.0,
    );

    return BookingFullBillDto(
      bookingId: id,
      invoiceNumber: _readString(map, [
        'invoiceNumber',
        'InvoiceNumber',
        'invoiceNo',
        'billNumber',
      ], fallback: 'INV-$id'),
      tenantName: _readString(map, ['tenantName', 'guestName', 'occupantName']),
      roomNumber: _readString(map, ['roomNumber', 'RoomNumber']),
      bedNumber: _readString(map, ['bedNumber', 'BedNumber']),
      subtotal: subtotal,
      taxAmount: tax,
      totalAmount: total,
      paidAmount: paid,
      balanceDue: balance,
      securityDeposit: _readDouble(map, ['securityDeposit', 'SecurityDeposit']),
      lineItems: items,
    );
  }
}

@freezed
abstract class SignedKycUrlDto with _$SignedKycUrlDto {
  const factory SignedKycUrlDto({
    required String publicId,
    required String signedUrl,
    @Default(120) int expiresInSeconds,
    DateTime? expiresAtUtc,
  }) = _SignedKycUrlDto;

  factory SignedKycUrlDto.fromJson(Map<String, dynamic> json) =>
      _$SignedKycUrlDtoFromJson(json);

  factory SignedKycUrlDto.fromApiMap(Map<String, dynamic> map) {
    final expiresRaw = _readNullableString(map, [
      'expiresAtUtc',
      'ExpiresAtUtc',
    ]);
    return SignedKycUrlDto(
      publicId: _readString(map, ['publicId', 'PublicId']),
      signedUrl: _readString(map, ['signedUrl', 'SignedUrl', 'url']),
      expiresInSeconds: _readInt(
        map,
        ['expiresInSeconds', 'ExpiresInSeconds'],
        fallback: 120,
      ),
      expiresAtUtc: expiresRaw != null ? DateTime.tryParse(expiresRaw) : null,
    );
  }
}

/// Request payload for 3-Step Check-In Wizard (`InsertBooking` + `BookingCheckin`).
class CreateCheckInBookingPayload {
  final int propertyId;
  final int roomId;
  final int bedId;
  final DateTime checkInDate;
  final DateTime? expectedCheckOutDate;
  final double monthlyRent;
  final double securityDeposit;
  final double advancePaid;
  final String tenantName;
  final String tenantPhone;
  final String? tenantEmail;
  final String? emergencyContact;
  final String? aadhaarNumber;
  final String? kycFilePath;
  final Uint8List? kycFileBytesData;
  final String? kycFileName;
  final int? kycFileBytes;
  final bool consentAccepted;
  final bool immediateCheckIn;
  final String bookingType;

  /// Optional resume state populated after a partial check-in failure (`BUG-14`)
  /// so retrying resumes only the failed step(s) without re-posting `InsertBooking`.
  final int? existingBookingId;
  final String? existingBookingCode;
  final String? existingSessionId;
  final bool skipKycUpload;
  final bool skipBookingCheckIn;

  const CreateCheckInBookingPayload({
    required this.propertyId,
    required this.roomId,
    required this.bedId,
    required this.checkInDate,
    this.expectedCheckOutDate,
    required this.monthlyRent,
    required this.securityDeposit,
    required this.advancePaid,
    required this.tenantName,
    required this.tenantPhone,
    this.tenantEmail,
    this.emergencyContact,
    this.aadhaarNumber,
    this.kycFilePath,
    this.kycFileBytesData,
    this.kycFileName,
    this.kycFileBytes,
    this.consentAccepted = true,
    this.immediateCheckIn = true,
    this.bookingType = 'Monthly',
    this.existingBookingId,
    this.existingBookingCode,
    this.existingSessionId,
    this.skipKycUpload = false,
    this.skipBookingCheckIn = false,
  });

  int get stayNights {
    if (expectedCheckOutDate == null) return 1;
    final diff = expectedCheckOutDate!
        .difference(DateTime(checkInDate.year, checkInDate.month, checkInDate.day))
        .inDays;
    return diff > 0 ? diff : 1;
  }

  double get computedTariffTotal =>
      bookingType == 'Monthly' ? monthlyRent : monthlyRent * stayNights;

  static String _toSqlDate(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  /// Exact SQL Server `OPENJSON` payload matching `dbo.App_InsertBooking`
  /// (including `$.items` array and `$.occupant` object for Hostel/PG).
  Map<String, dynamic> toInsertBookingMap() {
    final normalizedAadhaar = aadhaarNumber != null
        ? AadhaarPrivacyHelper.forTransmission(
            aadhaarNumber!,
            govtIdType: 'Aadhaar',
          )
        : '';
    final effectiveCheckOut =
        expectedCheckOutDate ?? checkInDate.add(const Duration(days: 30));
    final tariffTotal = computedTariffTotal;
    final payStatus = advancePaid >= tariffTotal && tariffTotal > 0
        ? 'Paid'
        : (advancePaid > 0 ? 'Partial' : 'Pending');

    return <String, dynamic>{
      'propertyId': propertyId,
      'roomId': roomId,
      'bedId': bedId,
      'checkInDate': _toSqlDate(checkInDate),
      'checkOutDate': _toSqlDate(effectiveCheckOut),
      'monthlyRent': monthlyRent,
      'nightlyRate': monthlyRent,
      'nights': stayNights,
      'securityDeposit': securityDeposit,
      'advancePaid': advancePaid,
      'totalAmount': tariffTotal + securityDeposit,
      'paymentStatus': payStatus,
      'bookedBy': tenantName.trim(),
      'guestName': tenantName.trim(),
      'tenantName': tenantName.trim(),
      'contactPhone': tenantPhone.trim(),
      'mobile': tenantPhone.trim(),
      'contactEmail': tenantEmail?.trim() ?? '',
      'bookingSource': 'App',
      'bookingMode': 'Manual',
      'remarks': '',
      'userId': 0,
      if (emergencyContact != null && emergencyContact!.trim().isNotEmpty)
        'emergencyContact': emergencyContact!.trim(),
      if (normalizedAadhaar.isNotEmpty) 'govtId': normalizedAadhaar,
      if (normalizedAadhaar.isNotEmpty) 'govtIdType': 'Aadhaar',
      'dpdpConsentAccepted': consentAccepted,
      'bookingType': bookingType,
      'items': <Map<String, dynamic>>[
        <String, dynamic>{
          'roomId': roomId,
          if (bedId > 0) 'bedId': bedId,
          'price': tariffTotal,
        },
      ],
      'occupant': <String, dynamic>{
        'fullName': tenantName.trim(),
        'mobile': tenantPhone.trim(),
        'email': tenantEmail?.trim() ?? '',
        if (normalizedAadhaar.isNotEmpty) 'govtId': normalizedAadhaar,
        if (normalizedAadhaar.isNotEmpty) 'govtIdType': 'Aadhaar',
        'profession': 'Resident',
        'remarks': '',
      },
    };
  }
}

class CheckoutBookingPayload {
  final int propertyId;
  final int bookingId;
  final int? roomId;
  final int? bedId;
  final DateTime checkOutDate;
  final double securityDepositHeld;
  final double pendingRentDues;
  final double electricityExtraCharges;
  final double damagesDeductions;
  final String? deductionNotes;
  final bool isEmergencyCheckout;
  final String? emergencyReason;

  const CheckoutBookingPayload({
    required this.propertyId,
    required this.bookingId,
    this.roomId,
    this.bedId,
    required this.checkOutDate,
    required this.securityDepositHeld,
    required this.pendingRentDues,
    this.electricityExtraCharges = 0.0,
    this.damagesDeductions = 0.0,
    this.deductionNotes,
    this.isEmergencyCheckout = false,
    this.emergencyReason,
  });

  DepositSettlementSummary get settlement =>
      DepositSettlementCalculator.calculate(
        securityDepositHeld: securityDepositHeld,
        pendingRentDues: pendingRentDues,
        electricityExtraCharges: electricityExtraCharges,
        damagesDeductions: damagesDeductions,
      );

  Map<String, dynamic> toApiMap() {
    final s = settlement;
    final dateOnly =
        '${checkOutDate.year.toString().padLeft(4, '0')}-${checkOutDate.month.toString().padLeft(2, '0')}-${checkOutDate.day.toString().padLeft(2, '0')}';
    return <String, dynamic>{
      'propertyId': propertyId,
      'bookingId': bookingId,
      'roomId': ?roomId,
      'bedId': ?bedId,
      'checkoutDate': dateOnly,
      'checkOutDate': checkOutDate.toIso8601String(),
      'balanceAmountPaid': s.payableByTenantAmount,
      'paymentMode': 'Cash',
      'paymentStatus': 'Paid',
      'refundSecurityDeposit': s.refundableAmount > 0,
      'securityDepositHeld': s.securityDepositHeld,
      'pendingRentDues': s.pendingRentDues,
      'electricityCharges': s.electricityExtraCharges,
      'damageCharges': s.damagesDeductions,
      'totalDeductions': s.totalDeductions,
      'refundableAmount': s.refundableAmount,
      'balancePayable': s.payableByTenantAmount,
      'remarks': (deductionNotes ?? emergencyReason ?? '').trim(),
      if (deductionNotes != null && deductionNotes!.trim().isNotEmpty)
        'deductionNotes': deductionNotes!.trim(),
      if (isEmergencyCheckout) 'isEmergency': true,
      if (emergencyReason != null && emergencyReason!.trim().isNotEmpty)
        'reason': emergencyReason!.trim(),
    };
  }
}

class ExtendBookingPayload {
  final int propertyId;
  final int bookingId;
  final DateTime newCheckOutDate;
  final double? revisedMonthlyRent;
  final String? notes;

  const ExtendBookingPayload({
    required this.propertyId,
    required this.bookingId,
    required this.newCheckOutDate,
    this.revisedMonthlyRent,
    this.notes,
  });

  Map<String, dynamic> toApiMap() {
    return <String, dynamic>{
      'propertyId': propertyId,
      'bookingId': bookingId,
      'newCheckOutDate': newCheckOutDate.toIso8601String(),
      'extendedDate': newCheckOutDate.toIso8601String(),
      'monthlyRent': ?revisedMonthlyRent,
      if (notes != null && notes!.trim().isNotEmpty) 'remarks': notes!.trim(),
    };
  }
}

class AddBookingPaymentPayload {
  final int propertyId;
  final int bookingId;
  final double amount;
  final String paymentMode;
  final String? referenceNumber;
  final String? notes;

  const AddBookingPaymentPayload({
    required this.propertyId,
    required this.bookingId,
    required this.amount,
    this.paymentMode = 'UPI',
    this.referenceNumber,
    this.notes,
  });

  Map<String, dynamic> toApiMap() {
    final ref = referenceNumber?.trim();
    return <String, dynamic>{
      'propertyId': propertyId,
      'bookingId': bookingId,
      'amount': amount,
      'paymentMode': paymentMode,
      'paymentStatus': 'Paid',
      'paidOn': DateTime.now().toIso8601String(),
      if (ref != null && ref.isNotEmpty) 'transactionRef': ref,
      if (ref != null && ref.isNotEmpty) 'transactionReference': ref,
      if (notes != null && notes!.trim().isNotEmpty) 'remarks': notes!.trim(),
    };
  }
}
