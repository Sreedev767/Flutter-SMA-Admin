import 'package:equatable/equatable.dart';

class OutstandingAdvance extends Equatable {
  final int bookingId;
  final int propertyId;
  final double totalAmount;
  final double paidAmount;
  final double outstandingAmount;

  const OutstandingAdvance({
    required this.bookingId,
    required this.propertyId,
    required this.totalAmount,
    required this.paidAmount,
    required this.outstandingAmount,
  });

  @override
  List<Object?> get props => [
        bookingId,
        propertyId,
        totalAmount,
        paidAmount,
        outstandingAmount,
      ];
}
