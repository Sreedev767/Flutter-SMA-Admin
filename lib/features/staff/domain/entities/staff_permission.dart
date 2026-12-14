import 'package:equatable/equatable.dart';

class StaffPermission extends Equatable {
  final int permissionId;
  final int menuId;
  final String menuName;
  final String menuKey;
  final String staffName;
  final bool canView;
  final bool canAdd;
  final bool canEdit;
  final bool canDelete;
  final List<StaffPermission> children;

  const StaffPermission({
    this.permissionId = 0,
    required this.menuId,
    required this.menuName,
    required this.menuKey,
    this.staffName = '',
    this.canView = false,
    this.canAdd = false,
    this.canEdit = false,
    this.canDelete = false,
    this.children = const [],
  });

  bool get isAllSelected => canView && canAdd && canEdit && canDelete;

  StaffPermission copyWith({
    int? permissionId,
    int? menuId,
    String? menuName,
    String? menuKey,
    String? staffName,
    bool? canView,
    bool? canAdd,
    bool? canEdit,
    bool? canDelete,
    List<StaffPermission>? children,
  }) {
    return StaffPermission(
      permissionId: permissionId ?? this.permissionId,
      menuId: menuId ?? this.menuId,
      menuName: menuName ?? this.menuName,
      menuKey: menuKey ?? this.menuKey,
      staffName: staffName ?? this.staffName,
      canView: canView ?? this.canView,
      canAdd: canAdd ?? this.canAdd,
      canEdit: canEdit ?? this.canEdit,
      canDelete: canDelete ?? this.canDelete,
      children: children ?? this.children,
    );
  }

  StaffPermission toggleAll(bool value) {
    return copyWith(
      canView: value,
      canAdd: value,
      canEdit: value,
      canDelete: value,
      children: children.map((child) => child.toggleAll(value)).toList(),
    );
  }

  @override
  List<Object?> get props => [
        permissionId,
        menuId,
        menuName,
        menuKey,
        staffName,
        canView,
        canAdd,
        canEdit,
        canDelete,
        children,
      ];
}
