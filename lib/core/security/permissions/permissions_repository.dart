import 'package:dio/dio.dart';
import 'user_permissions_model.dart';

abstract class IPermissionsRepository {
  Future<UserPermissionsSummary> fetchPermissions({int? propertyId});
}

class PermissionsRepository implements IPermissionsRepository {
  final Dio _dio;

  PermissionsRepository(this._dio);

  @override
  Future<UserPermissionsSummary> fetchPermissions({int? propertyId}) async {
    final response = await _dio.get(
      '/api/Auth/me/permissions',
      queryParameters: {
        if (propertyId != null && propertyId > 0) 'propertyId': propertyId,
      },
    );

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      final data = raw['data'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(raw['data'] as Map)
          : raw;
      return _parseNormalizedSummary(data);
    }

    throw DioException(
      requestOptions: response.requestOptions,
      response: response,
      error: 'Invalid permissions response payload',
    );
  }

  UserPermissionsSummary _parseNormalizedSummary(Map<String, dynamic> json) {
    final rawProps = json['accessibleProperties'] ?? json['properties'];
    final propsRaw = rawProps is List ? rawProps : const [];
    final accessibleProperties = propsRaw.whereType<Map>().map((item) {
      final m = Map<String, dynamic>.from(item);
      return AccessiblePropertyItem(
        propertyId: _asInt(m['propertyId'] ?? m['PropertyId']),
        propertyName:
            (m['propertyName'] ?? m['PropertyName'] ?? m['name'] ?? '')
                .toString(),
        propertyType:
            (m['propertyType'] ??
                    m['PropertyType'] ??
                    m['propertyTypeName'] ??
                    m['PropertyTypeName'] ??
                    m['typeName'] ??
                    m['TypeName'] ??
                    '')
                .toString(),
        city: (m['city'] ?? m['City'])?.toString(),
        address: (m['address'] ?? m['Address'])?.toString(),
        isDefault: _asBool(m['isDefault'] ?? m['IsDefault']),
        isSubscriptionActive:
            m.containsKey('isSubscriptionActive') ||
                m.containsKey('IsSubscriptionActive')
            ? _asBool(m['isSubscriptionActive'] ?? m['IsSubscriptionActive'])
            : true,
      );
    }).toList();

    final rawPerms = json['menuPermissions'] ?? json['permissions'];
    final permsRaw = rawPerms is List ? rawPerms : const [];
    final menuPermissions = permsRaw.whereType<Map>().map((item) {
      final m = Map<String, dynamic>.from(item);
      return MenuPermissionItem(
        menuKey: (m['menuKey'] ?? m['MenuKey'] ?? m['key'] ?? '').toString(),
        menuName: (m['menuName'] ?? m['MenuName'] ?? m['name'] ?? '').toString(),
        canView: _asBool(m['canView'] ?? m['CanView']),
        canCreate: _asBool(
          m['canCreate'] ?? m['CanCreate'] ?? m['canAdd'] ?? m['CanAdd'],
        ),
        canEdit: _asBool(m['canEdit'] ?? m['CanEdit']),
        canDelete: _asBool(m['canDelete'] ?? m['CanDelete']),
      );
    }).toList();

    final subMap = json['subscription'] is Map
        ? Map<String, dynamic>.from(json['subscription'] as Map)
        : const <String, dynamic>{};
    final planName = (subMap['planName'] ?? subMap['PlanName'] ?? 'Standard')
        .toString();
    final planTier =
        (subMap['planTier'] ??
                subMap['PlanTier'] ??
                subMap['planCode'] ??
                subMap['PlanCode'] ??
                planName.toUpperCase())
            .toString();
    final isPremium =
        _asBool(subMap['isPremium'] ?? subMap['IsPremium']) ||
        planTier.toUpperCase().contains('PREMIUM') ||
        planName.toUpperCase().contains('PREMIUM');

    // Backend `/api/Auth/me/permissions` returns `subscription.features` as a
    // JSON Map (`Dictionary<string, SubscriptionFeatureDto>`), whereas older
    // payloads may send a List<String>. Handle both without throwing TypeError.
    final dynamic rawFeatures =
        subMap['enabledFeatures'] ??
        subMap['EnabledFeatures'] ??
        subMap['features'] ??
        subMap['Features'];
    final enabledFeatures = <String>[];
    if (rawFeatures is List) {
      for (final item in rawFeatures) {
        if (item != null && item.toString().trim().isNotEmpty) {
          enabledFeatures.add(item.toString().trim());
        }
      }
    } else if (rawFeatures is Map) {
      rawFeatures.forEach((key, value) {
        final k = key.toString().trim();
        if (k.isEmpty) return;
        if (value is Map) {
          if (_asBool(value['enabled'] ?? value['Enabled'])) {
            enabledFeatures.add(k);
          }
        } else if (_asBool(value)) {
          enabledFeatures.add(k);
        }
      });
    }

    final statusStr = (subMap['status'] ?? subMap['Status'] ?? '')
        .toString()
        .trim()
        .toLowerCase();
    final isActive = subMap.containsKey('isActive') ||
            subMap.containsKey('IsActive')
        ? _asBool(subMap['isActive'] ?? subMap['IsActive'])
        : (statusStr.isEmpty ||
              (statusStr != 'expired' &&
                  statusStr != 'inactive' &&
                  statusStr != 'cancelled' &&
                  statusStr != 'suspended'));

    final subscription = SubscriptionStatusInfo(
      planName: planName,
      planTier: planTier,
      isPremium: isPremium,
      isActive: isActive,
      expiresAtUtc: subMap['expiresAtUtc'] != null
          ? DateTime.tryParse(subMap['expiresAtUtc'].toString())
          : null,
      enabledFeatures: enabledFeatures,
    );

    final rawLocked = json['lockedCapabilities'] ?? json['LockedCapabilities'];
    final lockedRaw = rawLocked is List ? rawLocked : const [];
    final lockedCapabilities = lockedRaw.map((item) {
      if (item is String) {
        return LockedCapabilityItem(
          capability: item,
          errorCode: 'PREMIUM_PLAN_REQUIRED',
          reason: 'Upgrade to Premium to unlock $item.',
          requiredFeature: item,
        );
      }
      final m = Map<String, dynamic>.from(item as Map);
      final explicitCode = (m['errorCode'] ?? m['ErrorCode'] ?? '')
          .toString()
          .trim();
      final rawReason = (m['reason'] ?? m['Reason'] ?? '').toString().trim();
      final rawMessage = (m['message'] ?? m['Message'] ?? '').toString().trim();
      final reasonLooksLikeCode =
          rawReason.isNotEmpty &&
          RegExp(r'^[A-Z0-9_]+$').hasMatch(rawReason);

      final resolvedCode = explicitCode.isNotEmpty
          ? explicitCode
          : (reasonLooksLikeCode ? rawReason : 'PREMIUM_PLAN_REQUIRED');
      final resolvedReason = rawMessage.isNotEmpty
          ? rawMessage
          : (!reasonLooksLikeCode && rawReason.isNotEmpty
                ? rawReason
                : 'This feature requires an upgraded plan or owner access.');

      return LockedCapabilityItem(
        capability:
            (m['capability'] ?? m['Capability'] ?? m['feature'] ?? '')
                .toString(),
        errorCode: resolvedCode,
        reason: resolvedReason,
        requiredFeature: (m['requiredFeature'] ?? m['RequiredFeature'])
            ?.toString(),
      );
    }).toList();

    final roleStr = (json['role'] ?? json['Role'] ?? '').toString();
    final hasExplicitOwner =
        json.containsKey('isOwner') || json.containsKey('IsOwner');
    final lowerRole = roleStr.trim().toLowerCase();
    final isOwner = hasExplicitOwner
        ? _asBool(json['isOwner'] ?? json['IsOwner'])
        : (lowerRole.contains('owner') || lowerRole.contains('admin'));

    final rawStaffId = _asInt(json['staffId'] ?? json['StaffId']);
    return UserPermissionsSummary(
      userId: _asInt(json['userId'] ?? json['UserId']),
      staffId: rawStaffId > 0 ? rawStaffId : null,
      role: roleStr,
      isOwner: isOwner,
      accessibleProperties: accessibleProperties,
      menuPermissions: menuPermissions,
      subscription: subscription,
      lockedCapabilities: lockedCapabilities,
    );
  }

  int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  bool _asBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final lower = value.trim().toLowerCase();
      return lower == 'true' || lower == '1' || lower == 'yes';
    }
    return false;
  }
}
