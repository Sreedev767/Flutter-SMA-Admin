import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final int userId;
  /// Linked `Staffs.StaffId` when the authenticated user has a verified staff
  /// profile (`Decision #7`). Strictly `null` when unlinked — never falls back
  /// to `userId` or a synthetic ID.
  final int? staffId;
  final String fullName;
  final String email;
  final String role;
  final String propertyType;
  final int propertyId;
  final bool isAdmin;
  final bool isStaff;
  final bool isSuperSuperAdmin;
  final bool isSuperAdmin;
  final bool subscriptionStatus;
  final bool subscriptionExpiry;

  const UserModel({
    required this.userId,
    this.staffId,
    required this.fullName,
    required this.email,
    required this.role,
    required this.propertyType,
    required this.propertyId,
    required this.isAdmin,
    required this.isStaff,
    required this.isSuperSuperAdmin,
    required this.isSuperAdmin,
    required this.subscriptionStatus,
    required this.subscriptionExpiry,
  });

  const UserModel.empty()
      : userId = 0,
        staffId = null,
        fullName = '',
        email = '',
        role = '',
        propertyType = '',
        propertyId = 0,
        isAdmin = false,
        isStaff = false,
        isSuperSuperAdmin = false,
        isSuperAdmin = false,
        subscriptionStatus = false,
        subscriptionExpiry = false;

  Map<String, dynamic> toJson() => {
        'userId': userId,
        if (staffId != null && staffId! > 0) 'staffId': staffId,
        'fullName': fullName,
        'email': email,
        'role': role,
        'propertyType': propertyType,
        'propertyId': propertyId,
        'isAdmin': isAdmin,
        'isStaff': isStaff,
        'isSuperSuperAdmin': isSuperSuperAdmin,
        'isSuperAdmin': isSuperAdmin,
        'subscriptionStatus': subscriptionStatus,
        'subscriptionExpiry': subscriptionExpiry,
      };

  static int? _parseNullableStaffId(dynamic raw) {
    if (raw == null) return null;
    final parsed = raw is int
        ? raw
        : (raw is num ? raw.toInt() : int.tryParse(raw.toString().trim()));
    return (parsed != null && parsed > 0) ? parsed : null;
  }

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        userId: json['userId'] as int? ?? 0,
        staffId: _parseNullableStaffId(json['staffId'] ?? json['StaffId']),
        fullName: json['fullName'] as String? ?? '',
        email: json['email'] as String? ?? '',
        role: json['role'] as String? ?? '',
        propertyType: json['propertyType'] as String? ?? '',
        propertyId: json['propertyId'] as int? ?? 0,
        isAdmin: json['isAdmin'] as bool? ?? false,
        isStaff: json['isStaff'] as bool? ?? false,
        isSuperSuperAdmin: json['isSuperSuperAdmin'] as bool? ?? false,
        isSuperAdmin: json['isSuperAdmin'] as bool? ?? false,
        subscriptionStatus: json['subscriptionStatus'] as bool? ?? false,
        subscriptionExpiry: json['subscriptionExpiry'] as bool? ?? false,
      );

  @override
  List<Object?> get props => [
        userId,
        staffId,
        fullName,
        email,
        role,
        propertyType,
        propertyId,
        isAdmin,
        isStaff,
        isSuperSuperAdmin,
        isSuperAdmin,
        subscriptionStatus,
        subscriptionExpiry,
      ];
}
