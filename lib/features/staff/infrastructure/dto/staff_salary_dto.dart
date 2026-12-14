class StaffSalaryDto {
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

  StaffSalaryDto({
    required this.staffId,
    required this.staffName,
    required this.departmentName,
    required this.amount,
    required this.propertyId,
    required this.paidDate,
    required this.status,
    required this.salaryMonth,
    required this.salaryYear,
    required this.salaryPaidMonth,
  });

  factory StaffSalaryDto.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic val, [int fallback = 0]) {
      if (val == null) return fallback;
      if (val is int) return val;
      if (val is String) return int.tryParse(val) ?? fallback;
      return fallback;
    }

    double parseDouble(dynamic val, [double fallback = 0.0]) {
      if (val == null) return fallback;
      if (val is double) return val;
      if (val is int) return val.toDouble();
      if (val is String) return double.tryParse(val) ?? fallback;
      return fallback;
    }

    return StaffSalaryDto(
      staffId: parseInt(json['staffId'] ?? json['StaffId']),
      staffName: json['staffName']?.toString() ?? json['StaffName']?.toString() ?? '',
      departmentName: json['departmentName']?.toString() ?? json['DepartmentName']?.toString() ?? 'HouseKeeping',
      amount: parseDouble(json['amount'] ?? json['Amount']),
      propertyId: parseInt(json['propertyId'] ?? json['PropertyId'], 0),
      paidDate: json['paidDate']?.toString() ?? json['PaidDate']?.toString() ?? '',
      status: json['status']?.toString() ?? json['Status']?.toString() ?? 'Pending',
      salaryMonth: json['salaryMonth']?.toString() ?? json['SalaryMonth']?.toString() ?? 'July',
      salaryYear: parseInt(json['salaryYear'] ?? json['SalaryYear'], 2026),
      salaryPaidMonth: json['salaryPaidMonth']?.toString() ?? json['SalaryPaidMonth']?.toString() ?? '',
    );
  }
}
