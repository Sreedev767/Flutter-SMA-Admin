import 'package:equatable/equatable.dart';
import 'adaptive_enums.dart';

class WorkspaceContext extends Equatable {
  final int userId;
  final String userFullName;
  final String propertyName;
  final PropertyType propertyType;
  final RoleType role;
  final Set<String> permissions;
  final Map<String, bool> featureFlags;
  final DateTime currentDateTime;

  const WorkspaceContext({
    required this.userId,
    required this.userFullName,
    required this.propertyName,
    required this.propertyType,
    required this.role,
    required this.permissions,
    required this.featureFlags,
    required this.currentDateTime,
  });

  factory WorkspaceContext.empty() {
    return WorkspaceContext(
      userId: 0,
      userFullName: '',
      propertyName: 'Default Property',
      propertyType: PropertyType.hotel,
      role: RoleType.staff,
      permissions: const {},
      featureFlags: const {},
      currentDateTime: DateTime.now(),
    );
  }

  bool hasPermission(String permission) => permissions.contains(permission);
  bool isFeatureEnabled(String flagKey) => featureFlags[flagKey] ?? false;

  WorkspaceContext copyWith({
    int? userId,
    String? userFullName,
    String? propertyName,
    PropertyType? propertyType,
    RoleType? role,
    Set<String>? permissions,
    Map<String, bool>? featureFlags,
    DateTime? currentDateTime,
  }) {
    return WorkspaceContext(
      userId: userId ?? this.userId,
      userFullName: userFullName ?? this.userFullName,
      propertyName: propertyName ?? this.propertyName,
      propertyType: propertyType ?? this.propertyType,
      role: role ?? this.role,
      permissions: permissions ?? this.permissions,
      featureFlags: featureFlags ?? this.featureFlags,
      currentDateTime: currentDateTime ?? this.currentDateTime,
    );
  }

  @override
  List<Object?> get props => [
        userId,
        userFullName,
        propertyName,
        propertyType,
        role,
        permissions,
        featureFlags,
        currentDateTime,
      ];
}
