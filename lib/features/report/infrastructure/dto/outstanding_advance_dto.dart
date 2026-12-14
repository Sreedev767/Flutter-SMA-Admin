class OutstandingAdvanceDto {
  final int? bookingId;
  final int? propertyId;
  final num? totalAmount;
  final num? paidAmount;
  final num? outstandingAmount;

  OutstandingAdvanceDto({
    this.bookingId,
    this.propertyId,
    this.totalAmount,
    this.paidAmount,
    this.outstandingAmount,
  });

  factory OutstandingAdvanceDto.fromJson(Map<String, dynamic> json) {
    return OutstandingAdvanceDto(
      bookingId: json['bookingId'] as int? ?? json['BookingId'] as int?,
      propertyId: json['propertyId'] as int? ?? json['PropertyId'] as int?,
      totalAmount: json['totalAmount'] as num? ?? json['TotalAmount'] as num?,
      paidAmount: json['paidAmount'] as num? ?? json['PaidAmount'] as num?,
      outstandingAmount: json['outstandingAmount'] as num? ?? json['OutstandingAmount'] as num?,
    );
  }
}
