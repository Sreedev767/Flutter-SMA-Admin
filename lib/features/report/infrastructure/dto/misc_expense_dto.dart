class MiscExpenseDto {
  final int? paymentId;
  final int? bookingId;
  final int? propertyId;
  final String? paymentMode;
  final String? category;
  final String? referenceNo;
  final num? amount;
  final String? description;
  final String? receiptImage;
  final int? staffId;
  final String? createdBy;
  final String? createdDate;

  MiscExpenseDto({
    this.paymentId,
    this.bookingId,
    this.propertyId,
    this.paymentMode,
    this.category,
    this.referenceNo,
    this.amount,
    this.description,
    this.receiptImage,
    this.staffId,
    this.createdBy,
    this.createdDate,
  });

  factory MiscExpenseDto.fromJson(Map<String, dynamic> json) {
    return MiscExpenseDto(
      paymentId: json['paymentId'] as int? ?? json['PaymentId'] as int?,
      bookingId: json['bookingId'] as int? ?? json['BookingId'] as int?,
      propertyId: json['propertyId'] as int? ?? json['PropertyId'] as int?,
      paymentMode: json['paymentMode'] as String? ?? json['PaymentMode'] as String?,
      category: json['category'] as String? ?? json['Category'] as String?,
      referenceNo: json['referenceNo'] as String? ?? json['ReferenceNo'] as String?,
      amount: json['amount'] as num? ?? json['Amount'] as num?,
      description: json['description'] as String? ?? json['Description'] as String?,
      receiptImage: json['receiptImage'] as String? ?? json['ReceiptImage'] as String?,
      staffId: json['staffId'] as int? ?? json['StaffId'] as int?,
      createdBy: json['createdBy'] as String? ?? json['CreatedBy'] as String?,
      createdDate: json['createdDate'] as String? ?? json['CreatedDate'] as String?,
    );
  }
}
