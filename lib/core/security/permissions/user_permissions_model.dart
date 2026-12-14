import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_permissions_model.freezed.dart';
part 'user_permissions_model.g.dart';

enum PermissionActionType { view, create, edit, delete }

@freezed
abstract class AccessiblePropertyItem with _$AccessiblePropertyItem {
  const factory AccessiblePropertyItem({
    @Default(0) int propertyId,
    @Default('') String propertyName,
    @Default('') String propertyType,
    String? city,
    String? address,
    @Default(false) bool isDefault,
    @Default(true) bool isSubscriptionActive,
  }) = _AccessiblePropertyItem;

  factory AccessiblePropertyItem.fromJson(Map<String, dynamic> json) =>
      _$AccessiblePropertyItemFromJson(json);
}

@freezed
abstract class MenuPermissionItem with _$MenuPermissionItem {
  const MenuPermissionItem._();

  const factory MenuPermissionItem({
    @Default('') String menuKey,
    @Default('') String menuName,
    @Default(false) bool canView,
    @Default(false) bool canCreate,
    @Default(false) bool canEdit,
    @Default(false) bool canDelete,
  }) = _MenuPermissionItem;

  bool allows(PermissionActionType action) {
    return switch (action) {
      PermissionActionType.view => canView,
      PermissionActionType.create => canCreate,
      PermissionActionType.edit => canEdit,
      PermissionActionType.delete => canDelete,
    };
  }

  factory MenuPermissionItem.fromJson(Map<String, dynamic> json) =>
      _$MenuPermissionItemFromJson(json);
}

@freezed
abstract class SubscriptionStatusInfo with _$SubscriptionStatusInfo {
  const factory SubscriptionStatusInfo({
    @Default('Standard') String planName,
    @Default('STANDARD') String planTier,
    @Default(false) bool isPremium,
    @Default(true) bool isActive,
    DateTime? expiresAtUtc,
    @Default(<String>[]) List<String> enabledFeatures,
  }) = _SubscriptionStatusInfo;

  factory SubscriptionStatusInfo.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionStatusInfoFromJson(json);
}

@freezed
abstract class LockedCapabilityItem with _$LockedCapabilityItem {
  const factory LockedCapabilityItem({
    @Default('') String capability,
    @Default('PREMIUM_PLAN_REQUIRED') String errorCode,
    @Default('') String reason,
    String? requiredFeature,
  }) = _LockedCapabilityItem;

  factory LockedCapabilityItem.fromJson(Map<String, dynamic> json) =>
      _$LockedCapabilityItemFromJson(json);
}

@freezed
abstract class UserPermissionsSummary with _$UserPermissionsSummary {
  const UserPermissionsSummary._();

  const factory UserPermissionsSummary({
    @Default(0) int userId,
    /// Optional linked `Staffs.StaffId` returned by `/api/Auth/me/permissions`
    /// (`Decision #7`). Strictly `null` when unlinked — never synthesized.
    int? staffId,
    @Default('') String role,
    @Default(false) bool isOwner,
    @Default(<AccessiblePropertyItem>[])
    List<AccessiblePropertyItem> accessibleProperties,
    @Default(<MenuPermissionItem>[]) List<MenuPermissionItem> menuPermissions,
    @Default(SubscriptionStatusInfo()) SubscriptionStatusInfo subscription,
    @Default(<LockedCapabilityItem>[])
    List<LockedCapabilityItem> lockedCapabilities,
  }) = _UserPermissionsSummary;

  bool hasMenuPermission(
    String menuKey, {
    PermissionActionType action = PermissionActionType.view,
  }) {
    if (isOwner) return true;
    final normalized = menuKey.trim().toLowerCase();
    for (final perm in menuPermissions) {
      final key = perm.menuKey.trim().toLowerCase();
      final name = perm.menuName.trim().toLowerCase();
      if (key == normalized ||
          name == normalized ||
          key.endsWith('.$normalized') ||
          normalized.endsWith('.$key')) {
        return perm.allows(action);
      }
    }
    return false;
  }

  LockedCapabilityItem? findLockForCapability(String capability) {
    final normalized = capability.trim().toUpperCase();
    for (final lock in lockedCapabilities) {
      if (lock.capability.trim().toUpperCase() == normalized ||
          (lock.requiredFeature?.trim().toUpperCase() == normalized)) {
        return lock;
      }
    }
    return null;
  }

  bool hasCapability(String capability) =>
      findLockForCapability(capability) == null;

  factory UserPermissionsSummary.fromJson(Map<String, dynamic> json) =>
      _$UserPermissionsSummaryFromJson(json);
}
