// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_permissions_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AccessiblePropertyItem _$AccessiblePropertyItemFromJson(
  Map<String, dynamic> json,
) => _AccessiblePropertyItem(
  propertyId: (json['propertyId'] as num?)?.toInt() ?? 0,
  propertyName: json['propertyName'] as String? ?? '',
  propertyType: json['propertyType'] as String? ?? '',
  city: json['city'] as String?,
  address: json['address'] as String?,
  isDefault: json['isDefault'] as bool? ?? false,
  isSubscriptionActive: json['isSubscriptionActive'] as bool? ?? true,
);

Map<String, dynamic> _$AccessiblePropertyItemToJson(
  _AccessiblePropertyItem instance,
) => <String, dynamic>{
  'propertyId': instance.propertyId,
  'propertyName': instance.propertyName,
  'propertyType': instance.propertyType,
  'city': instance.city,
  'address': instance.address,
  'isDefault': instance.isDefault,
  'isSubscriptionActive': instance.isSubscriptionActive,
};

_MenuPermissionItem _$MenuPermissionItemFromJson(Map<String, dynamic> json) =>
    _MenuPermissionItem(
      menuKey: json['menuKey'] as String? ?? '',
      menuName: json['menuName'] as String? ?? '',
      canView: json['canView'] as bool? ?? false,
      canCreate: json['canCreate'] as bool? ?? false,
      canEdit: json['canEdit'] as bool? ?? false,
      canDelete: json['canDelete'] as bool? ?? false,
    );

Map<String, dynamic> _$MenuPermissionItemToJson(_MenuPermissionItem instance) =>
    <String, dynamic>{
      'menuKey': instance.menuKey,
      'menuName': instance.menuName,
      'canView': instance.canView,
      'canCreate': instance.canCreate,
      'canEdit': instance.canEdit,
      'canDelete': instance.canDelete,
    };

_SubscriptionStatusInfo _$SubscriptionStatusInfoFromJson(
  Map<String, dynamic> json,
) => _SubscriptionStatusInfo(
  planName: json['planName'] as String? ?? 'Standard',
  planTier: json['planTier'] as String? ?? 'STANDARD',
  isPremium: json['isPremium'] as bool? ?? false,
  isActive: json['isActive'] as bool? ?? true,
  expiresAtUtc: json['expiresAtUtc'] == null
      ? null
      : DateTime.parse(json['expiresAtUtc'] as String),
  enabledFeatures:
      (json['enabledFeatures'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
);

Map<String, dynamic> _$SubscriptionStatusInfoToJson(
  _SubscriptionStatusInfo instance,
) => <String, dynamic>{
  'planName': instance.planName,
  'planTier': instance.planTier,
  'isPremium': instance.isPremium,
  'isActive': instance.isActive,
  'expiresAtUtc': instance.expiresAtUtc?.toIso8601String(),
  'enabledFeatures': instance.enabledFeatures,
};

_LockedCapabilityItem _$LockedCapabilityItemFromJson(
  Map<String, dynamic> json,
) => _LockedCapabilityItem(
  capability: json['capability'] as String? ?? '',
  errorCode: json['errorCode'] as String? ?? 'PREMIUM_PLAN_REQUIRED',
  reason: json['reason'] as String? ?? '',
  requiredFeature: json['requiredFeature'] as String?,
);

Map<String, dynamic> _$LockedCapabilityItemToJson(
  _LockedCapabilityItem instance,
) => <String, dynamic>{
  'capability': instance.capability,
  'errorCode': instance.errorCode,
  'reason': instance.reason,
  'requiredFeature': instance.requiredFeature,
};

_UserPermissionsSummary _$UserPermissionsSummaryFromJson(
  Map<String, dynamic> json,
) => _UserPermissionsSummary(
  userId: (json['userId'] as num?)?.toInt() ?? 0,
  staffId: (json['staffId'] as num?)?.toInt(),
  role: json['role'] as String? ?? '',
  isOwner: json['isOwner'] as bool? ?? false,
  accessibleProperties:
      (json['accessibleProperties'] as List<dynamic>?)
          ?.map(
            (e) => AccessiblePropertyItem.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <AccessiblePropertyItem>[],
  menuPermissions:
      (json['menuPermissions'] as List<dynamic>?)
          ?.map((e) => MenuPermissionItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <MenuPermissionItem>[],
  subscription: json['subscription'] == null
      ? const SubscriptionStatusInfo()
      : SubscriptionStatusInfo.fromJson(
          json['subscription'] as Map<String, dynamic>,
        ),
  lockedCapabilities:
      (json['lockedCapabilities'] as List<dynamic>?)
          ?.map((e) => LockedCapabilityItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <LockedCapabilityItem>[],
);

Map<String, dynamic> _$UserPermissionsSummaryToJson(
  _UserPermissionsSummary instance,
) => <String, dynamic>{
  'userId': instance.userId,
  'staffId': instance.staffId,
  'role': instance.role,
  'isOwner': instance.isOwner,
  'accessibleProperties': instance.accessibleProperties,
  'menuPermissions': instance.menuPermissions,
  'subscription': instance.subscription,
  'lockedCapabilities': instance.lockedCapabilities,
};
