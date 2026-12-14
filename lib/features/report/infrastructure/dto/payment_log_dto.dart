class PaymentLogDto {
  final int? paymentLogId;
  final int? bookingId;
  final int? propertyId;
  final num? amount;
  final String? paymentMode;
  final String? transactionRef;
  final String? paidOn;
  final String? paymentStatus;
  final String? remarks;

  PaymentLogDto({
    this.paymentLogId,
    this.bookingId,
    this.propertyId,
    this.amount,
    this.paymentMode,
    this.transactionRef,
    this.paidOn,
    this.paymentStatus,
    this.remarks,
  });

  factory PaymentLogDto.fromJson(Map<String, dynamic> json) {
    return PaymentLogDto(
      paymentLogId: json['paymentLogId'] as int? ?? json['PaymentLogId'] as int?,
      bookingId: json['bookingId'] as int? ?? json['BookingId'] as int?,
      propertyId: json['propertyId'] as int? ?? json['PropertyId'] as int?,
      amount: json['amount'] as num? ?? json['Amount'] as num?,
      paymentMode: json['paymentMode'] as String? ?? json['PaymentMode'] as String?,
      transactionRef: json['transactionRef'] as String? ?? json['TransactionRef'] as String?,
      paidOn: json['paidOn'] as String? ?? json['PaidOn'] as String?,
      paymentStatus: json['paymentStatus'] as String? ?? json['PaymentStatus'] as String?,
      remarks: json['remarks'] as String? ?? json['Remarks'] as String?,
    );
  }
}
