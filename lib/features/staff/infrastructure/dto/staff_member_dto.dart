class StaffMemberDto {
  final int staffId;
  final String fullName;
  final String mobile;
  final String email;
  final String role;
  final int staffDeptId;
  final String govtIdType;
  final String joiningDate;
  final bool isActive;
  final int propertyId;
  final String? govtIdFilePath;

  StaffMemberDto({
    required this.staffId,
    required this.fullName,
    required this.mobile,
    required this.email,
    required this.role,
    required this.staffDeptId,
    required this.govtIdType,
    required this.joiningDate,
    required this.isActive,
    required this.propertyId,
    this.govtIdFilePath,
  });

  factory StaffMemberDto.fromJson(Map<String, dynamic> json) {
    bool parseBool(dynamic val) {
      if (val == null) return true;
      if (val is bool) return val;
      if (val is num) return val == 1;
      if (val is String) {
        final lower = val.toLowerCase().trim();
        return lower == 'true' || lower == '1' || lower == 'yes';
      }
      return true;
    }

    int parseInt(dynamic val, [int fallback = 0]) {
      if (val == null) return fallback;
      if (val is int) return val;
      if (val is double) return val.toInt();
      if (val is String) return int.tryParse(val) ?? fallback;
      return fallback;
    }

    return StaffMemberDto(
      staffId: parseInt(json['staffId'] ?? json['StaffId']),
      fullName:
          json['fullName']?.toString() ??
          json['FullName']?.toString() ??
          json['staffName']?.toString() ??
          '',
      mobile: json['mobile']?.toString() ?? json['Mobile']?.toString() ?? '',
      email: json['email']?.toString() ?? json['Email']?.toString() ?? '',
      role:
          json['role']?.toString() ??
          json['Role']?.toString() ??
          json['departmentName']?.toString() ??
          'HouseKeeping',
      staffDeptId: parseInt(
        json['staffDeptID'] ?? json['staffDeptId'] ?? json['StaffDeptId'],
        0,
      ),
      govtIdType:
          json['govtIdType']?.toString() ??
          json['GovtIdType']?.toString() ??
          'Aadhaar',
      joiningDate:
          json['joiningDate']?.toString() ??
          json['JoiningDate']?.toString() ??
          '',
      isActive: parseBool(json['isActive'] ?? json['IsActive']),
      propertyId: parseInt(json['propertyId'] ?? json['PropertyId'], 0),
      govtIdFilePath:
          json['govtIdFile']?.toString() ?? json['GovtIdFile']?.toString(),
    );
  }
}
