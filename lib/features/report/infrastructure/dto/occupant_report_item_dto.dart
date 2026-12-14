class OccupantReportItemDto {
  final int? rowNo;
  final int? occupantId;
  final String? fullName;
  final String? mobile;
  final String? email;
  final String? govtId;
  final String? govtIdType;
  final String? checkInDate;
  final String? checkOutDate;
  final bool? isActive;
  final bool? isCheckedOut;
  final int? bookingId;
  final int? roomId;
  final String? roomNumber;
  final int? propertyId;
  final String? propertyName;
  final String? remarks;

  OccupantReportItemDto({
    this.rowNo,
    this.occupantId,
    this.fullName,
    this.mobile,
    this.email,
    this.govtId,
    this.govtIdType,
    this.checkInDate,
    this.checkOutDate,
    this.isActive,
    this.isCheckedOut,
    this.bookingId,
    this.roomId,
    this.roomNumber,
    this.propertyId,
    this.propertyName,
    this.remarks,
  });

  factory OccupantReportItemDto.fromJson(Map<String, dynamic> json) {
    return OccupantReportItemDto(
      rowNo: json['rowNo'] as int? ?? json['RowNo'] as int?,
      occupantId: json['occupantId'] as int? ?? json['OccupantId'] as int?,
      fullName: json['fullName'] as String? ?? json['FullName'] as String?,
      mobile: json['mobile'] as String? ?? json['Mobile'] as String?,
      email: json['email'] as String? ?? json['Email'] as String?,
      govtId: json['govtId'] as String? ?? json['GovtId'] as String?,
      govtIdType: json['govtIdType'] as String? ?? json['GovtIdType'] as String?,
      checkInDate: json['checkInDate'] as String? ?? json['CheckInDate'] as String?,
      checkOutDate: json['checkOutDate'] as String? ?? json['CheckOutDate'] as String?,
      isActive: json['isActive'] as bool? ?? json['IsActive'] as bool?,
      isCheckedOut: json['isCheckedOut'] as bool? ?? json['IsCheckedOut'] as bool?,
      bookingId: json['bookingId'] as int? ?? json['BookingId'] as int?,
      roomId: json['roomId'] as int? ?? json['RoomId'] as int?,
      roomNumber: json['roomNumber'] as String? ?? json['RoomNumber'] as String?,
      propertyId: json['propertyId'] as int? ?? json['PropertyId'] as int?,
      propertyName: json['propertyName'] as String? ?? json['PropertyName'] as String?,
      remarks: json['remarks'] as String? ?? json['Remarks'] as String?,
    );
  }
}
