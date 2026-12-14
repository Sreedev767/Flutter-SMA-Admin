import 'package:equatable/equatable.dart';

class StaffSalary extends Equatable {
  final int staffId;
  final String staffName;
  final String departmentName;
  final double amount;
  final int propertyId;
  final String paidDate;
  final String status;
  final String salaryMonth;
  final int salaryYear;
  final String salaryPaidMonth;

  const StaffSalary({
    required this.staffId,
    this.staffName = '',
    this.departmentName = 'HouseKeeping',
    required this.amount,
    required this.propertyId,
    this.paidDate = '',
    this.status = 'Pending',
    this.salaryMonth = 'July',
    this.salaryYear = 2026,
    this.salaryPaidMonth = '',
  });

  @override
  List<Object?> get props => [
        staffId,
        staffName,
        departmentName,
        amount,
        propertyId,
        paidDate,
        status,
        salaryMonth,
        salaryYear,
        salaryPaidMonth,
      ];
}
