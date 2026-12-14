import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';

class QuickActionItem extends Equatable {
  final String id;
  final String title;
  final IconData icon;
  final String? assetPath;
  final String? badgeText;
  final int? badgeCount;
  final bool isNew;
  final bool isDisabled;
  final String routeName;
  final List<RoleType> allowedRoles;
  final List<PropertyType> allowedPropertyTypes;
  final List<String> requiredPermissions;

  const QuickActionItem({
    required this.id,
    required this.title,
    required this.icon,
    this.assetPath,
    this.badgeText,
    this.badgeCount,
    this.isNew = false,
    this.isDisabled = false,
    this.routeName = '',
    this.allowedRoles = const [],
    this.allowedPropertyTypes = const [],
    this.requiredPermissions = const [],
  });

  @override
  List<Object?> get props => [
        id,
        title,
        icon,
        assetPath,
        badgeText,
        badgeCount,
        isNew,
        isDisabled,
        routeName,
        allowedRoles,
        allowedPropertyTypes,
        requiredPermissions,
      ];
}

