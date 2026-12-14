import 'package:equatable/equatable.dart';

class ActiveBooking extends Equatable {
  final int rowNo;
  final int bookingId;
  final int propertyId;
  final String propertyName;
  final int? roomId;
  final String? roomNumber;
  final int? bedId;
  final String? bedNumber;
  final DateTime? checkInDate;
  final DateTime? checkOutDate;
  final double totalAmount;
  final String paymentStatus;
  final String bookingStatus;
  final String? occupants;

  const ActiveBooking({
    required this.rowNo,
    required this.bookingId,
    required this.propertyId,
    required this.propertyName,
    this.roomId,
    this.roomNumber,
    this.bedId,
    this.bedNumber,
    this.checkInDate,
    this.checkOutDate,
    required this.totalAmount,
    required this.paymentStatus,
    required this.bookingStatus,
    this.occupants,
  });

  @override
  List<Object?> get props => [
        rowNo,
        bookingId,
        propertyId,
        propertyName,
        roomId,
        roomNumber,
        bedId,
        bedNumber,
        checkInDate,
        checkOutDate,
        totalAmount,
        paymentStatus,
        bookingStatus,
        occupants,
      ];
}
