import 'package:equatable/equatable.dart';

class SecurityDepositReportItem extends Equatable {
  final int bookingId;
  final String? bookingCode;
  final String propertyName;
  final String? roomNumber;
  final DateTime? checkInDate;
  final DateTime? checkOutDate;
  final double securityDeposit;
  final bool? isSDRefund;
  final String? refundStatus;
  final String fullName;
  final String? mobile;
  final String? email;
  final String? govtId;
  final String? govtIdType;
  final String? profession;
  final double totalAmount;
  final double? advancePaid;
  final double? remainingAmount;
  final String bookingStatus;

  const SecurityDepositReportItem({
    required this.bookingId,
    this.bookingCode,
    required this.propertyName,
    this.roomNumber,
    this.checkInDate,
    this.checkOutDate,
    required this.securityDeposit,
    this.isSDRefund,
    this.refundStatus,
    required this.fullName,
    this.mobile,
    this.email,
    this.govtId,
    this.govtIdType,
    this.profession,
    required this.totalAmount,
    this.advancePaid,
    this.remainingAmount,
    required this.bookingStatus,
  });

  @override
  List<Object?> get props => [
        bookingId,
        bookingCode,
        propertyName,
        roomNumber,
        checkInDate,
        checkOutDate,
        securityDeposit,
        isSDRefund,
        refundStatus,
        fullName,
        mobile,
        email,
        govtId,
        govtIdType,
        profession,
        totalAmount,
        advancePaid,
        remainingAmount,
        bookingStatus,
      ];
}
