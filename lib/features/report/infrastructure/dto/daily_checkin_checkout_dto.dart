class DailyCheckinCheckoutDto {
  final int? rowNo;
  final int? bookingId;
  final int? propertyId;
  final String? propertyName;
  final int? roomId;
  final String? roomNumber;
  final int? bedId;
  final String? bedNumber;
  final String? checkInDate;
  final String? checkOutDate;
  final String? bookingStatus;
  final String? occupants;

  DailyCheckinCheckoutDto({
    this.rowNo,
    this.bookingId,
    this.propertyId,
    this.propertyName,
    this.roomId,
    this.roomNumber,
    this.bedId,
    this.bedNumber,
    this.checkInDate,
    this.checkOutDate,
    this.bookingStatus,
    this.occupants,
  });

  factory DailyCheckinCheckoutDto.fromJson(Map<String, dynamic> json) {
    return DailyCheckinCheckoutDto(
      rowNo: json['rowNo'] as int? ?? json['RowNo'] as int?,
      bookingId: json['bookingId'] as int? ?? json['BookingId'] as int?,
      propertyId: json['propertyId'] as int? ?? json['PropertyId'] as int?,
      propertyName: json['propertyName'] as String? ?? json['PropertyName'] as String?,
      roomId: json['roomId'] as int? ?? json['RoomId'] as int?,
      roomNumber: json['roomNumber'] as String? ?? json['RoomNumber'] as String?,
      bedId: json['bedId'] as int? ?? json['BedId'] as int?,
      bedNumber: json['bedNumber'] as String? ?? json['BedNumber'] as String?,
      checkInDate: json['checkInDate'] as String? ?? json['CheckInDate'] as String?,
      checkOutDate: json['checkOutDate'] as String? ?? json['CheckOutDate'] as String?,
      bookingStatus: json['bookingStatus'] as String? ?? json['BookingStatus'] as String?,
      occupants: json['occupants'] as String? ?? json['Occupants'] as String?,
    );
  }
}
