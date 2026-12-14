import 'package:equatable/equatable.dart';

/// Represents a menu permission item returned by `/api/Staff/GetStaffMenuPermissions`
/// for an authenticated user (`userId`).
class StaffMenuPermission extends Equatable {
  final int menuId;
  final String menuName;
  final String menuKey;
  final int sortOrder;
  final String routeUrl;
  final String icon;
  final bool canView;
  final bool canAdd;
  final bool canEdit;
  final bool canDelete;
  final List<StaffMenuPermission> children;

  const StaffMenuPermission({
    required this.menuId,
    required this.menuName,
    required this.menuKey,
    this.sortOrder = 0,
    this.routeUrl = '',
    this.icon = '',
    this.canView = false,
    this.canAdd = false,
    this.canEdit = false,
    this.canDelete = false,
    this.children = const [],
  });

  @override
  List<Object?> get props => [
    menuId,
    menuName,
    menuKey,
    sortOrder,
    routeUrl,
    icon,
    canView,
    canAdd,
    canEdit,
    canDelete,
    children,
  ];
}
