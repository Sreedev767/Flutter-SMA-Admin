import 'package:equatable/equatable.dart';

class StaffMember extends Equatable {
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

  const StaffMember({
    this.staffId = 0,
    required this.fullName,
    required this.mobile,
    this.email = '',
    this.role = 'HouseKeeping',
    this.staffDeptId = 0,
    this.govtIdType = 'Aadhaar',
    this.joiningDate = '',
    this.isActive = true,
    this.propertyId = 0,
    this.govtIdFilePath,
  });

  String get initials {
    if (fullName.isEmpty) return 'ST';
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return fullName.substring(0, fullName.length >= 2 ? 2 : 1).toUpperCase();
  }

  /// Human-readable department label when `staffDeptId` or `role` is supplied.
  String get departmentLabel {
    switch (staffDeptId) {
      case 1:
        return 'Administration';
      case 2:
        return 'Housekeeping';
      case 3:
        return 'Front Desk / Reception';
      case 4:
        return 'Food & Beverage';
      case 5:
        return 'Security';
      default:
        return role.isNotEmpty ? role : 'General Operations';
    }
  }

  StaffMember copyWith({
    int? staffId,
    String? fullName,
    String? mobile,
    String? email,
    String? role,
    int? staffDeptId,
    String? govtIdType,
    String? joiningDate,
    bool? isActive,
    int? propertyId,
    String? govtIdFilePath,
  }) {
    return StaffMember(
      staffId: staffId ?? this.staffId,
      fullName: fullName ?? this.fullName,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      role: role ?? this.role,
      staffDeptId: staffDeptId ?? this.staffDeptId,
      govtIdType: govtIdType ?? this.govtIdType,
      joiningDate: joiningDate ?? this.joiningDate,
      isActive: isActive ?? this.isActive,
      propertyId: propertyId ?? this.propertyId,
      govtIdFilePath: govtIdFilePath ?? this.govtIdFilePath,
    );
  }

  @override
  List<Object?> get props => [
    staffId,
    fullName,
    mobile,
    email,
    role,
    staffDeptId,
    govtIdType,
    joiningDate,
    isActive,
    propertyId,
    govtIdFilePath,
  ];
}
