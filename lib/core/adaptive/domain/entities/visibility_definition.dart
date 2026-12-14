import 'package:equatable/equatable.dart';
import 'adaptive_enums.dart';

class VisibilityDefinition extends Equatable {
  final List<RoleType> allowedRoles;
  final List<PropertyType> allowedPropertyTypes;
  final List<String> requiredPermissions;
  final List<String> requiredFeatureFlags;

  const VisibilityDefinition({
    this.allowedRoles = const [],
    this.allowedPropertyTypes = const [],
    this.requiredPermissions = const [],
    this.requiredFeatureFlags = const [],
  });

  const VisibilityDefinition.alwaysVisible()
      : allowedRoles = const [],
        allowedPropertyTypes = const [],
        requiredPermissions = const [],
        requiredFeatureFlags = const [];

  @override
  List<Object?> get props => [
        allowedRoles,
        allowedPropertyTypes,
        requiredPermissions,
        requiredFeatureFlags,
      ];
}
