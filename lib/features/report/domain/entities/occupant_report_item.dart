import 'package:equatable/equatable.dart';

class OccupantReportItem extends Equatable {
  final int rowNo;
  final int occupantId;
  final String fullName;
  final String? mobile;
  final String? email;
  final String? govtId;
  final String? govtIdType;
  final DateTime? checkInDate;
  final DateTime? checkOutDate;
  final bool isActive;
  final bool isCheckedOut;
  final int? bookingId;
  final int? roomId;
  final String? roomNumber;
  final int propertyId;
  final String propertyName;
  final String? remarks;

  const OccupantReportItem({
    required this.rowNo,
    required this.occupantId,
    required this.fullName,
    this.mobile,
    this.email,
    this.govtId,
    this.govtIdType,
    this.checkInDate,
    this.checkOutDate,
    required this.isActive,
    required this.isCheckedOut,
    this.bookingId,
    this.roomId,
    this.roomNumber,
    required this.propertyId,
    required this.propertyName,
    this.remarks,
  });

  @override
  List<Object?> get props => [
        rowNo,
        occupantId,
        fullName,
        mobile,
        email,
        govtId,
        govtIdType,
        checkInDate,
        checkOutDate,
        isActive,
        isCheckedOut,
        bookingId,
        roomId,
        roomNumber,
        propertyId,
        propertyName,
        remarks,
      ];
}
