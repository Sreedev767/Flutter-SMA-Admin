// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BookingItemDto _$BookingItemDtoFromJson(Map<String, dynamic> json) =>
    _BookingItemDto(
      bookingId: (json['bookingId'] as num).toInt(),
      bookingCode: json['bookingCode'] as String? ?? '',
      propertyId: (json['propertyId'] as num?)?.toInt() ?? 0,
      roomId: (json['roomId'] as num?)?.toInt(),
      roomNumber: json['roomNumber'] as String? ?? '',
      bedId: (json['bedId'] as num?)?.toInt(),
      bedNumber: json['bedNumber'] as String? ?? '',
      floorName: json['floorName'] as String? ?? '',
      tenantName: json['tenantName'] as String,
      tenantPhone: json['tenantPhone'] as String? ?? '',
      tenantEmail: json['tenantEmail'] as String?,
      emergencyContact: json['emergencyContact'] as String?,
      maskedAadhaar: json['maskedAadhaar'] as String?,
      kycPublicId: json['kycPublicId'] as String?,
      kycDocumentType: json['kycDocumentType'] as String? ?? 'Aadhaar',
      checkInDate: json['checkInDate'] as String? ?? '',
      checkOutDate: json['checkOutDate'] as String? ?? '',
      monthlyRent: (json['monthlyRent'] as num?)?.toDouble() ?? 0.0,
      securityDeposit: (json['securityDeposit'] as num?)?.toDouble() ?? 0.0,
      advancePaid: (json['advancePaid'] as num?)?.toDouble() ?? 0.0,
      pendingDues: (json['pendingDues'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      status:
          $enumDecodeNullable(_$BookingStatusEnumMap, json['status']) ??
          BookingStatus.upcoming,
      paymentStatus: json['paymentStatus'] as String? ?? 'Pending',
      depositStatus: json['depositStatus'] as String? ?? 'Held',
      sessionId: json['sessionId'] as String?,
      qrLink: json['qrLink'] as String?,
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$BookingItemDtoToJson(_BookingItemDto instance) =>
    <String, dynamic>{
      'bookingId': instance.bookingId,
      'bookingCode': instance.bookingCode,
      'propertyId': instance.propertyId,
      'roomId': instance.roomId,
      'roomNumber': instance.roomNumber,
      'bedId': instance.bedId,
      'bedNumber': instance.bedNumber,
      'floorName': instance.floorName,
      'tenantName': instance.tenantName,
      'tenantPhone': instance.tenantPhone,
      'tenantEmail': instance.tenantEmail,
      'emergencyContact': instance.emergencyContact,
      'maskedAadhaar': instance.maskedAadhaar,
      'kycPublicId': instance.kycPublicId,
      'kycDocumentType': instance.kycDocumentType,
      'checkInDate': instance.checkInDate,
      'checkOutDate': instance.checkOutDate,
      'monthlyRent': instance.monthlyRent,
      'securityDeposit': instance.securityDeposit,
      'advancePaid': instance.advancePaid,
      'pendingDues': instance.pendingDues,
      'totalAmount': instance.totalAmount,
      'status': _$BookingStatusEnumMap[instance.status]!,
      'paymentStatus': instance.paymentStatus,
      'depositStatus': instance.depositStatus,
      'sessionId': instance.sessionId,
      'qrLink': instance.qrLink,
      'notes': instance.notes,
    };

const _$BookingStatusEnumMap = {
  BookingStatus.active: 'active',
  BookingStatus.upcoming: 'upcoming',
  BookingStatus.notice: 'notice',
  BookingStatus.checkedOut: 'checkedOut',
  BookingStatus.cancelled: 'cancelled',
};

_BookingCreateResultDto _$BookingCreateResultDtoFromJson(
  Map<String, dynamic> json,
) => _BookingCreateResultDto(
  bookingId: (json['bookingId'] as num).toInt(),
  bookingStatus: json['bookingStatus'] as String? ?? 'Confirmed',
  qrCode: json['qrCode'] as String?,
  qrLink: json['qrLink'] as String?,
  sessionId: json['sessionId'] as String?,
  message: json['message'] as String?,
);

Map<String, dynamic> _$BookingCreateResultDtoToJson(
  _BookingCreateResultDto instance,
) => <String, dynamic>{
  'bookingId': instance.bookingId,
  'bookingStatus': instance.bookingStatus,
  'qrCode': instance.qrCode,
  'qrLink': instance.qrLink,
  'sessionId': instance.sessionId,
  'message': instance.message,
};

_BookingBillLineDto _$BookingBillLineDtoFromJson(Map<String, dynamic> json) =>
    _BookingBillLineDto(
      label: json['label'] as String,
      category: json['category'] as String? ?? 'Charge',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      date: json['date'] as String?,
    );

Map<String, dynamic> _$BookingBillLineDtoToJson(_BookingBillLineDto instance) =>
    <String, dynamic>{
      'label': instance.label,
      'category': instance.category,
      'amount': instance.amount,
      'date': instance.date,
    };

_BookingFullBillDto _$BookingFullBillDtoFromJson(Map<String, dynamic> json) =>
    _BookingFullBillDto(
      bookingId: (json['bookingId'] as num).toInt(),
      invoiceNumber: json['invoiceNumber'] as String? ?? '',
      tenantName: json['tenantName'] as String? ?? '',
      roomNumber: json['roomNumber'] as String? ?? '',
      bedNumber: json['bedNumber'] as String? ?? '',
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0.0,
      balanceDue: (json['balanceDue'] as num?)?.toDouble() ?? 0.0,
      securityDeposit: (json['securityDeposit'] as num?)?.toDouble() ?? 0.0,
      lineItems:
          (json['lineItems'] as List<dynamic>?)
              ?.map(
                (e) => BookingBillLineDto.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <BookingBillLineDto>[],
    );

Map<String, dynamic> _$BookingFullBillDtoToJson(_BookingFullBillDto instance) =>
    <String, dynamic>{
      'bookingId': instance.bookingId,
      'invoiceNumber': instance.invoiceNumber,
      'tenantName': instance.tenantName,
      'roomNumber': instance.roomNumber,
      'bedNumber': instance.bedNumber,
      'subtotal': instance.subtotal,
      'taxAmount': instance.taxAmount,
      'totalAmount': instance.totalAmount,
      'paidAmount': instance.paidAmount,
      'balanceDue': instance.balanceDue,
      'securityDeposit': instance.securityDeposit,
      'lineItems': instance.lineItems,
    };

_SignedKycUrlDto _$SignedKycUrlDtoFromJson(Map<String, dynamic> json) =>
    _SignedKycUrlDto(
      publicId: json['publicId'] as String,
      signedUrl: json['signedUrl'] as String,
      expiresInSeconds: (json['expiresInSeconds'] as num?)?.toInt() ?? 120,
      expiresAtUtc: json['expiresAtUtc'] == null
          ? null
          : DateTime.parse(json['expiresAtUtc'] as String),
    );

Map<String, dynamic> _$SignedKycUrlDtoToJson(_SignedKycUrlDto instance) =>
    <String, dynamic>{
      'publicId': instance.publicId,
      'signedUrl': instance.signedUrl,
      'expiresInSeconds': instance.expiresInSeconds,
      'expiresAtUtc': instance.expiresAtUtc?.toIso8601String(),
    };
