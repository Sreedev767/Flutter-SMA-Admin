import 'package:equatable/equatable.dart';

class AccountInfo extends Equatable {
  final int userId;
  final String username;
  final String role;
  final String fullName;
  final String email;
  final String? mobile;
  final String? profileImage;
  final int propertyId;
  final bool isAdmin;
  final bool isStaff;
  final bool isSuperAdmin;
  final bool? isSuperSuperAdmin;
  final bool isActive;
  final DateTime? lastLoggedIn;
  final String? createdBy;
  final DateTime? createdOn;
  final String? updatedBy;
  final DateTime? updatedOn;
  final String propertyName;
  final String address;
  final String city;

  const AccountInfo({
    required this.userId,
    required this.username,
    required this.role,
    required this.fullName,
    required this.email,
    this.mobile,
    this.profileImage,
    required this.propertyId,
    required this.isAdmin,
    required this.isStaff,
    required this.isSuperAdmin,
    this.isSuperSuperAdmin,
    required this.isActive,
    this.lastLoggedIn,
    this.createdBy,
    this.createdOn,
    this.updatedBy,
    this.updatedOn,
    required this.propertyName,
    required this.address,
    required this.city,
  });

  const AccountInfo.empty()
      : userId = 0,
        username = '',
        role = 'Admin',
        fullName = '',
        email = '',
        mobile = null,
        profileImage = null,
        propertyId = 0,
        isAdmin = true,
        isStaff = false,
        isSuperAdmin = false,
        isSuperSuperAdmin = false,
        isActive = true,
        lastLoggedIn = null,
        createdBy = null,
        createdOn = null,
        updatedBy = null,
        updatedOn = null,
        propertyName = '',
        address = '',
        city = '';

  String get initials {
    if (fullName.trim().isEmpty) {
      if (username.trim().isNotEmpty) {
        return username.substring(0, username.length.clamp(0, 2)).toUpperCase();
      }
      return 'AD';
    }
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0].substring(0, parts[0].length.clamp(0, 2)).toUpperCase();
    }
    return 'AD';
  }

  factory AccountInfo.fromJson(Map<String, dynamic> json) {
    dynamic readKey(List<String> keys) {
      for (final key in keys) {
        if (json.containsKey(key)) return json[key];
      }
      final lowerMap = <String, dynamic>{
        for (final entry in json.entries) entry.key.toLowerCase(): entry.value,
      };
      for (final key in keys) {
        final lower = key.toLowerCase();
        if (lowerMap.containsKey(lower)) return lowerMap[lower];
      }
      return null;
    }

    int parseInt(dynamic val, {int fallback = 0}) {
      if (val == null) return fallback;
      if (val is int) return val;
      if (val is num) return val.toInt();
      return int.tryParse(val.toString().trim()) ?? fallback;
    }

    String parseString(dynamic val, {String fallback = ''}) {
      if (val == null) return fallback;
      final str = val.toString();
      return str.isEmpty ? fallback : str;
    }

    String? parseNullableString(dynamic val) {
      if (val == null) return null;
      final str = val.toString();
      return str.isEmpty ? null : str;
    }

    bool parseBool(dynamic val, {bool fallback = false}) {
      if (val == null) return fallback;
      if (val is bool) return val;
      if (val is num) return val != 0;
      if (val is String) {
        final lower = val.trim().toLowerCase();
        return lower == 'true' || lower == '1';
      }
      return fallback;
    }

    DateTime? parseDateTime(dynamic val) {
      if (val == null || val.toString().trim().isEmpty) return null;
      try {
        return DateTime.parse(val.toString().trim());
      } catch (_) {
        return null;
      }
    }

    final rawSuperSuper = readKey(const ['isSuperSuperAdmin']);

    return AccountInfo(
      userId: parseInt(readKey(const ['userId', 'id'])),
      username: parseString(readKey(const ['username', 'userName'])),
      role: parseString(readKey(const ['role']), fallback: 'Admin'),
      fullName: parseString(readKey(const ['fullName', 'name'])),
      email: parseString(readKey(const ['email'])),
      mobile: parseNullableString(readKey(const ['mobile', 'phone'])),
      profileImage: parseNullableString(readKey(const ['profileImage'])),
      propertyId: parseInt(readKey(const ['propertyId'])),
      isAdmin: parseBool(readKey(const ['isAdmin'])),
      isStaff: parseBool(readKey(const ['isStaff'])),
      isSuperAdmin: parseBool(readKey(const ['isSuperAdmin'])),
      isSuperSuperAdmin: rawSuperSuper != null ? parseBool(rawSuperSuper) : null,
      isActive: parseBool(readKey(const ['isActive']), fallback: true),
      lastLoggedIn: parseDateTime(readKey(const ['lastLoggedIn'])),
      createdBy: parseNullableString(readKey(const ['createdBy'])),
      createdOn: parseDateTime(readKey(const ['createdOn'])),
      updatedBy: parseNullableString(readKey(const ['updatedBy'])),
      updatedOn: parseDateTime(readKey(const ['updatedOn'])),
      propertyName: parseString(readKey(const ['propertyName'])),
      address: parseString(readKey(const ['address'])),
      city: parseString(readKey(const ['city'])),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'username': username,
      'role': role,
      'fullName': fullName,
      'email': email,
      'mobile': mobile,
      'profileImage': profileImage,
      'propertyId': propertyId,
      'isAdmin': isAdmin,
      'isStaff': isStaff,
      'isSuperAdmin': isSuperAdmin,
      'isSuperSuperAdmin': isSuperSuperAdmin,
      'isActive': isActive,
      'lastLoggedIn': lastLoggedIn?.toIso8601String(),
      'createdBy': createdBy,
      'createdOn': createdOn?.toIso8601String(),
      'updatedBy': updatedBy,
      'updatedOn': updatedOn?.toIso8601String(),
      'propertyName': propertyName,
      'address': address,
      'city': city,
    };
  }

  AccountInfo copyWith({
    int? userId,
    String? username,
    String? role,
    String? fullName,
    String? email,
    String? mobile,
    String? profileImage,
    int? propertyId,
    bool? isAdmin,
    bool? isStaff,
    bool? isSuperAdmin,
    bool? isSuperSuperAdmin,
    bool? isActive,
    DateTime? lastLoggedIn,
    String? createdBy,
    DateTime? createdOn,
    String? updatedBy,
    DateTime? updatedOn,
    String? propertyName,
    String? address,
    String? city,
  }) {
    return AccountInfo(
      userId: userId ?? this.userId,
      username: username ?? this.username,
      role: role ?? this.role,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
      profileImage: profileImage ?? this.profileImage,
      propertyId: propertyId ?? this.propertyId,
      isAdmin: isAdmin ?? this.isAdmin,
      isStaff: isStaff ?? this.isStaff,
      isSuperAdmin: isSuperAdmin ?? this.isSuperAdmin,
      isSuperSuperAdmin: isSuperSuperAdmin ?? this.isSuperSuperAdmin,
      isActive: isActive ?? this.isActive,
      lastLoggedIn: lastLoggedIn ?? this.lastLoggedIn,
      createdBy: createdBy ?? this.createdBy,
      createdOn: createdOn ?? this.createdOn,
      updatedBy: updatedBy ?? this.updatedBy,
      updatedOn: updatedOn ?? this.updatedOn,
      propertyName: propertyName ?? this.propertyName,
      address: address ?? this.address,
      city: city ?? this.city,
    );
  }

  @override
  List<Object?> get props => [
        userId,
        username,
        role,
        fullName,
        email,
        mobile,
        profileImage,
        propertyId,
        isAdmin,
        isStaff,
        isSuperAdmin,
        isSuperSuperAdmin,
        isActive,
        lastLoggedIn,
        createdBy,
        createdOn,
        updatedBy,
        updatedOn,
        propertyName,
        address,
        city,
      ];
}
