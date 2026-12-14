import 'package:equatable/equatable.dart';

class PaymentLog extends Equatable {
  final int paymentLogId;
  final int? bookingId;
  final int propertyId;
  final double amount;
  final String? paymentMode;
  final String? transactionRef;
  final DateTime? paidOn;
  final String paymentStatus;
  final String? remarks;

  const PaymentLog({
    required this.paymentLogId,
    this.bookingId,
    required this.propertyId,
    required this.amount,
    this.paymentMode,
    this.transactionRef,
    this.paidOn,
    required this.paymentStatus,
    this.remarks,
  });

  @override
  List<Object?> get props => [
        paymentLogId,
        bookingId,
        propertyId,
        amount,
        paymentMode,
        transactionRef,
        paidOn,
        paymentStatus,
        remarks,
      ];
}
