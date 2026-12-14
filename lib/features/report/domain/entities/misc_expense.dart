import 'package:equatable/equatable.dart';

class MiscExpense extends Equatable {
  final int paymentId;
  final int? bookingId;
  final int propertyId;
  final String? paymentMode;
  final String category;
  final String? referenceNo;
  final double amount;
  final String? description;
  final String? receiptImage;
  final int? staffId;
  final String? createdBy;
  final DateTime? createdDate;

  const MiscExpense({
    required this.paymentId,
    this.bookingId,
    required this.propertyId,
    this.paymentMode,
    required this.category,
    this.referenceNo,
    required this.amount,
    this.description,
    this.receiptImage,
    this.staffId,
    this.createdBy,
    this.createdDate,
  });

  @override
  List<Object?> get props => [
        paymentId,
        bookingId,
        propertyId,
        paymentMode,
        category,
        referenceNo,
        amount,
        description,
        receiptImage,
        staffId,
        createdBy,
        createdDate,
      ];
}
