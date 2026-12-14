class StaffPermissionDto {
  final int permissionId;
  final int menuId;
  final String menuName;
  final String menuKey;
  final String staffName;
  final bool canView;
  final bool canAdd;
  final bool canEdit;
  final bool canDelete;
  final List<StaffPermissionDto> children;

  StaffPermissionDto({
    required this.permissionId,
    required this.menuId,
    required this.menuName,
    required this.menuKey,
    required this.staffName,
    required this.canView,
    required this.canAdd,
    required this.canEdit,
    required this.canDelete,
    required this.children,
  });

  factory StaffPermissionDto.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic val, [int fallback = 0]) {
      if (val == null) return fallback;
      if (val is int) return val;
      if (val is String) return int.tryParse(val) ?? fallback;
      return fallback;
    }

    bool parseBool(dynamic val) {
      if (val == null) return false;
      if (val is bool) return val;
      if (val is num) return val == 1;
      if (val is String) {
        final str = val.trim().toUpperCase();
        return str == 'YES' || str == 'TRUE' || str == '1';
      }
      return false;
    }

    final childrenRaw = json['children'] ?? json['Children'];
    List<StaffPermissionDto> childrenList = [];
    if (childrenRaw is List) {
      childrenList = childrenRaw
          .whereType<Map>()
          .map((c) => StaffPermissionDto.fromJson(Map<String, dynamic>.from(c)))
          .toList();
    }

    return StaffPermissionDto(
      permissionId: parseInt(json['permissionId'] ?? json['PermissionId']),
      menuId: parseInt(json['menuId'] ?? json['MenuId']),
      menuName:
          json['menuName']?.toString() ?? json['MenuName']?.toString() ?? '',
      menuKey: json['menuKey']?.toString() ?? json['MenuKey']?.toString() ?? '',
      staffName:
          json['staffName']?.toString() ?? json['StaffName']?.toString() ?? '',
      canView: parseBool(json['canView'] ?? json['CanView']),
      canAdd: parseBool(json['canAdd'] ?? json['CanAdd']),
      canEdit: parseBool(json['canEdit'] ?? json['CanEdit']),
      canDelete: parseBool(json['canDelete'] ?? json['CanDelete']),
      children: childrenList,
    );
  }

  /// Serializes this single permission item without nested `children` keys,
  /// matching the flat object contract expected by `/api/Staff/StaffPermissionsSave`.
  Map<String, dynamic> toFlatSaveJson({bool? overrideCanView}) {
    return {
      'permissionId': permissionId,
      'menuId': menuId,
      'menuName': menuName,
      'menuKey': menuKey,
      'staffName': staffName,
      'canView': overrideCanView ?? canView,
      'canAdd': canAdd,
      'canEdit': canEdit,
      'canDelete': canDelete,
    };
  }

  /// Flattens parent and child permissions into a single root-level list of maps
  /// as required by `/api/Staff/StaffPermissionsSave`, ensuring parent `canView`
  /// is enabled whenever any child menu is viewable.
  List<Map<String, dynamic>> toFlattenedSaveList() {
    if (children.isEmpty) {
      return [toFlatSaveJson()];
    }
    final anyChildCanView = children.any(
      (c) => c.canView || c.canAdd || c.canEdit || c.canDelete,
    );
    return [
      toFlatSaveJson(overrideCanView: canView || anyChildCanView),
      ...children.expand((c) => c.toFlattenedSaveList()),
    ];
  }

  Map<String, dynamic> toJson() {
    return {
      'permissionId': permissionId,
      'menuId': menuId,
      'menuName': menuName,
      'menuKey': menuKey,
      'staffName': staffName,
      'canView': canView,
      'canAdd': canAdd,
      'canEdit': canEdit,
      'canDelete': canDelete,
      if (children.isNotEmpty)
        'children': children.map((c) => c.toJson()).toList(),
    };
  }
}
