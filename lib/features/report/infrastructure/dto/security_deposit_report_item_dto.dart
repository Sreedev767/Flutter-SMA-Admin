class SecurityDepositReportItemDto {
  final int? bookingId;
  final String? bookingCode;
  final String? propertyName;
  final String? roomNumber;
  final String? checkInDate;
  final String? checkOutDate;
  final num? securityDeposit;
  final bool? isSDRefund;
  final String? refundStatus;
  final String? fullName;
  final String? mobile;
  final String? email;
  final String? govtId;
  final String? govtIdType;
  final String? profession;
  final num? totalAmount;
  final num? advancePaid;
  final num? remainingAmount;
  final String? bookingStatus;

  SecurityDepositReportItemDto({
    this.bookingId,
    this.bookingCode,
    this.propertyName,
    this.roomNumber,
    this.checkInDate,
    this.checkOutDate,
    this.securityDeposit,
    this.isSDRefund,
    this.refundStatus,
    this.fullName,
    this.mobile,
    this.email,
    this.govtId,
    this.govtIdType,
    this.profession,
    this.totalAmount,
    this.advancePaid,
    this.remainingAmount,
    this.bookingStatus,
  });

  factory SecurityDepositReportItemDto.fromJson(Map<String, dynamic> json) {
    return SecurityDepositReportItemDto(
      bookingId: json['bookingId'] as int? ?? json['BookingId'] as int?,
      bookingCode: json['bookingCode'] as String? ?? json['BookingCode'] as String?,
      propertyName: json['propertyName'] as String? ?? json['PropertyName'] as String?,
      roomNumber: json['roomNumber'] as String? ?? json['RoomNumber'] as String?,
      checkInDate: json['checkInDate'] as String? ?? json['CheckInDate'] as String?,
      checkOutDate: json['checkOutDate'] as String? ?? json['CheckOutDate'] as String?,
      securityDeposit: json['securityDeposit'] as num? ?? json['SecurityDeposit'] as num?,
      isSDRefund: json['isSDRefund'] as bool? ?? json['IsSDRefund'] as bool?,
      refundStatus: json['refundStatus'] as String? ?? json['RefundStatus'] as String?,
      fullName: json['fullName'] as String? ?? json['FullName'] as String?,
      mobile: json['mobile'] as String? ?? json['Mobile'] as String?,
      email: json['email'] as String? ?? json['Email'] as String?,
      govtId: json['govtId'] as String? ?? json['GovtId'] as String?,
      govtIdType: json['govtIdType'] as String? ?? json['GovtIdType'] as String?,
      profession: json['profession'] as String? ?? json['Profession'] as String?,
      totalAmount: json['totalAmount'] as num? ?? json['TotalAmount'] as num?,
      advancePaid: json['advancePaid'] as num? ?? json['AdvancePaid'] as num?,
      remainingAmount: json['remainingAmount'] as num? ?? json['RemainingAmount'] as num?,
      bookingStatus: json['bookingStatus'] as String? ?? json['BookingStatus'] as String?,
    );
  }
}
