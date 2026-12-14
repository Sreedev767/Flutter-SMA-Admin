class StaffMenuPermissionDto {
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
  final List<StaffMenuPermissionDto> children;

  const StaffMenuPermissionDto({
    required this.menuId,
    required this.menuName,
    required this.menuKey,
    required this.sortOrder,
    required this.routeUrl,
    required this.icon,
    required this.canView,
    required this.canAdd,
    required this.canEdit,
    required this.canDelete,
    required this.children,
  });

  factory StaffMenuPermissionDto.fromJson(Map<String, dynamic> json) {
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

    final childrenRaw = json['Children'] ?? json['children'];
    List<StaffMenuPermissionDto> childrenList = [];
    if (childrenRaw is List) {
      childrenList = childrenRaw
          .whereType<Map>()
          .map(
            (c) =>
                StaffMenuPermissionDto.fromJson(Map<String, dynamic>.from(c)),
          )
          .toList();
    }

    return StaffMenuPermissionDto(
      menuId: parseInt(json['MenuId'] ?? json['menuId']),
      menuName:
          json['MenuName']?.toString() ?? json['menuName']?.toString() ?? '',
      menuKey: json['MenuKey']?.toString() ?? json['menuKey']?.toString() ?? '',
      sortOrder: parseInt(json['SortOrder'] ?? json['sortOrder']),
      routeUrl:
          json['RouteUrl']?.toString() ?? json['routeUrl']?.toString() ?? '',
      icon: json['Icon']?.toString() ?? json['icon']?.toString() ?? '',
      canView: parseBool(json['CanView'] ?? json['canView']),
      canAdd: parseBool(json['CanAdd'] ?? json['canAdd']),
      canEdit: parseBool(json['CanEdit'] ?? json['canEdit']),
      canDelete: parseBool(json['CanDelete'] ?? json['canDelete']),
      children: childrenList,
    );
  }
}

