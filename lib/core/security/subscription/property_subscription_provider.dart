import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/authentication/application/auth_notifier.dart';
import '../../network/sp_result_parser.dart';
import '../permissions/permissions_provider.dart';
import '../permissions/user_permissions_model.dart';
import 'property_subscription_model.dart';

abstract class IPropertySubscriptionRepository {
  Future<PropertySubscriptionSnapshot> fetchPropertySubscription({
    required int propertyId,
    SubscriptionStatusInfo? fallbackFromPermissions,
  });

  Future<SubscriptionFeatureValidationResult> validateFeatureLimit({
    required int propertyId,
    required String featureCode,
    int requestedUsage = 1,
  });
}

/// Live client for `Dorm-Api` `/api/Subscription/*` endpoints:
/// - `POST /api/Subscription/GetPropertySubscriptionDetails`
/// - `POST /api/Subscription/GetActivePropertySubscription`
/// - `POST /api/Subscription/ListSubscriptionPlans`
/// - `POST /api/Subscription/GetSubscriptionPlanFeatures`
/// - `POST /api/Subscription/ValidateSubscriptionFeature`
class PropertySubscriptionRepository implements IPropertySubscriptionRepository {
  final Dio _dio;
  List<SubscriptionPlanOption>? _cachedPlans;

  PropertySubscriptionRepository(this._dio);

  Map<String, dynamic> _envelope(Map<String, dynamic> params) => {
    'BusinessUnit': 'DormIn',
    'Parameter': jsonEncode(params),
  };

  @override
  Future<PropertySubscriptionSnapshot> fetchPropertySubscription({
    required int propertyId,
    SubscriptionStatusInfo? fallbackFromPermissions,
  }) async {
    if (propertyId <= 0) {
      return PropertySubscriptionSnapshot(propertyId: propertyId);
    }

    final results = await Future.wait<dynamic>([
      _fetchDetailsMap(propertyId),
      _fetchPlansCatalog(),
    ]);

    var details = results[0] as Map<String, dynamic>?;
    final catalog = results[1] as List<SubscriptionPlanOption>;

    // Fallback to GetActivePropertySubscription if details SP returned empty.
    if (details == null || details.isEmpty) {
      details = await _fetchActiveSubscriptionMap(propertyId);
    }

    if (details == null || details.isEmpty) {
      final permSub = fallbackFromPermissions;
      if (permSub != null && permSub.planName.trim().isNotEmpty) {
        final matched = _matchPlanByName(catalog, permSub.planName);
        return PropertySubscriptionSnapshot(
          propertyId: propertyId,
          planId: matched?.planId,
          planName: permSub.planName,
          planTier: permSub.planTier,
          planDescription: matched?.description ?? '',
          subscriptionStatus: permSub.isActive ? 'Active' : 'Inactive',
          expiryStatus: permSub.isActive ? 'Active' : 'Inactive',
          expiryDate: permSub.expiresAtUtc,
          monthlyCost: matched?.monthlyCost ?? 0,
          yearlyCost: matched?.yearlyCost ?? 0,
          hasActiveSubscription: permSub.isActive,
          maxRooms: matched?.maxRooms,
          maxBeds: matched?.maxBeds,
          maxStaff: matched?.maxStaff,
          maxProperties: matched?.maxProperties,
          planFeatures: matched?.features ?? const [],
          allPlans: catalog,
          isVerifiedFromServer: true,
        );
      }

      return PropertySubscriptionSnapshot(
        propertyId: propertyId,
        planName: 'No Active Plan',
        planTier: 'UNASSIGNED',
        subscriptionStatus: 'No Active Plan',
        expiryStatus: 'Inactive',
        hasActiveSubscription: false,
        allPlans: catalog,
        isVerifiedFromServer: true,
      );
    }

    // Parse embedded PlanFeatures & CurrentUsage arrays from GetPropertySubscriptionDetails.
    final rawFeatures = _decodeNestedList(
      details['PlanFeatures'] ?? details['planFeatures'],
    );
    var features = rawFeatures
        .map(SubscriptionPlanFeatureItem.fromApiMap)
        .where((f) => f.featureCode.isNotEmpty)
        .toList();

    final planId = _readInt(details, const ['PlanId', 'planId']);
    final planName = _readString(
      details,
      const ['PlanName', 'planName'],
      fallback: fallbackFromPermissions?.planName ?? 'Active Plan',
    );

    // Match against full catalog plan to fill in MaxBeds / MaxStaff / Features if missing.
    final catalogPlan = _matchPlan(catalog, planId: planId, planName: planName);
    if (features.isEmpty && catalogPlan != null && catalogPlan.features.isNotEmpty) {
      features = catalogPlan.features;
    } else if (features.isEmpty && planId > 0) {
      features = await _fetchFeaturesForPlan(planId);
    }

    final rawUsage = _decodeNestedList(
      details['CurrentUsage'] ?? details['currentUsage'],
    );
    final usageMap = <String, int>{};
    for (final row in rawUsage) {
      final code = _readString(row, const ['FeatureCode', 'featureCode']);
      if (code.isNotEmpty) {
        usageMap[code.toUpperCase()] = _readInt(row, const [
          'CurrentUsage',
          'currentUsage',
        ]);
      }
    }

    int? resolveLimit(List<String> codes, int? directColumn) {
      for (final code in codes) {
        for (final f in features) {
          if (f.featureCode.toUpperCase() == code && f.isEnabled) {
            final v = f.numericLimit;
            if (v != null && v > 0) return v;
          }
        }
      }
      return directColumn != null && directColumn > 0 ? directColumn : null;
    }

    final subStatus = _readString(
      details,
      const ['SubscriptionStatus', 'subscriptionStatus'],
      fallback: 'Active',
    );
    final expiryStatus = _readString(
      details,
      const ['ExpiryStatus', 'expiryStatus'],
      fallback: subStatus,
    );
    final expiryDate = _readDate(details, const ['ExpiryDate', 'expiryDate']);
    final startDate = _readDate(details, const ['StartDate', 'startDate']);
    final daysRemaining =
        _readNullableInt(details, const ['DaysRemaining', 'daysRemaining']) ??
        expiryDate?.difference(DateTime.now()).inDays;

    final isExpired =
        expiryStatus.toLowerCase().contains('expired') ||
        subStatus.toLowerCase().contains('expired') ||
        (daysRemaining != null && daysRemaining < 0);
    final hasActive =
        !isExpired &&
        subStatus.toLowerCase() != 'inactive' &&
        subStatus.toLowerCase() != 'cancelled' &&
        subStatus.toLowerCase() != 'suspended';

    final maxRooms = resolveLimit(
      const ['MAX_ROOMS', 'ROOM_LIMIT'],
      catalogPlan?.maxRooms,
    );
    final maxBeds = resolveLimit(
      const ['MAX_BEDS', 'BED_LIMIT'],
      catalogPlan?.maxBeds,
    );
    final maxStaff = resolveLimit(
      const ['MAX_STAFFS', 'MAX_STAFF', 'STAFF_LIMIT'],
      catalogPlan?.maxStaff,
    );
    final maxProperties = resolveLimit(
      const ['MAX_PROPERTIES', 'PROPERTY_LIMIT'],
      catalogPlan?.maxProperties,
    );

    return PropertySubscriptionSnapshot(
      propertyId: propertyId,
      propertyName: _readString(details, const ['PropertyName', 'propertyName']),
      subscriptionId: _readNullablePositiveInt(details, const [
        'SubscriptionId',
        'subscriptionId',
      ]),
      planId: planId > 0 ? planId : catalogPlan?.planId,
      planName: planName,
      planTier: catalogPlan?.planTier ?? _inferTierFromName(planName),
      planDescription: _readString(
        details,
        const ['PlanDescription', 'planDescription', 'Description'],
        fallback: catalogPlan?.description ?? '',
      ),
      subscriptionStatus: subStatus,
      expiryStatus: expiryStatus,
      billingCycle: _readString(details, const ['BillingCycle', 'billingCycle']),
      startDate: startDate,
      expiryDate: expiryDate,
      daysRemaining: daysRemaining,
      monthlyCost: _readDouble(
        details,
        const ['MonthlyCost', 'monthlyCost'],
        fallback: catalogPlan?.monthlyCost ?? 0,
      ),
      yearlyCost: _readDouble(
        details,
        const ['YearlyCost', 'yearlyCost'],
        fallback: catalogPlan?.yearlyCost ?? 0,
      ),
      hasActiveSubscription: hasActive,
      maxRooms: maxRooms,
      maxBeds: maxBeds,
      maxStaff: maxStaff,
      maxProperties: maxProperties,
      serverFeatureUsage: usageMap,
      planFeatures: features,
      allPlans: catalog,
      isVerifiedFromServer: true,
    );
  }

  @override
  Future<SubscriptionFeatureValidationResult> validateFeatureLimit({
    required int propertyId,
    required String featureCode,
    int requestedUsage = 1,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        '/api/Subscription/ValidateSubscriptionFeature',
        data: _envelope({
          'propertyId': propertyId,
          'featureCode': featureCode,
          'requestedUsage': requestedUsage,
        }),
      );
      final raw = response.data;
      if (raw is List && raw.isNotEmpty && raw.first is Map) {
        final first = Map<String, dynamic>.from(raw.first as Map);
        final rowNo = _readInt(first, const ['rowNo', 'RowNo'], fallback: 1);
        final resultStr =
            (first['result'] ?? first['Result'])?.toString().trim() ?? '';
        if (rowNo == 0) {
          final lower = resultStr.toLowerCase();
          // If the numeric cap feature code isn't configured on this plan
          // (`App_CheckSubscriptionAccess` returns `Feature not available in plan`
          // when e.g. `MAX_BEDS` or `MAX_ROOMS` has no row in SubscriptionPlanFeatures),
          // do not falsely block valid room/bed creation.
          if (lower.contains('not configured') ||
              lower.contains('feature not available in plan')) {
            return const SubscriptionFeatureValidationResult(allowed: true);
          }
          return SubscriptionFeatureValidationResult(
            allowed: false,
            message: resultStr
                .replaceFirst(RegExp(r'^ERROR\|', caseSensitive: false), '')
                .trim(),
          );
        }
        final rows = SpResultParser.extractMapList(raw);
        if (rows.isNotEmpty) {
          final m = rows.first;
          return SubscriptionFeatureValidationResult(
            allowed: true,
            limit: int.tryParse(
              _readString(m, const ['FeatureValue', 'featureValue']),
            ),
            currentUsage: _readInt(m, const ['CurrentUsage', 'currentUsage']),
          );
        }
      }
      return const SubscriptionFeatureValidationResult(allowed: true);
    } catch (_) {
      // Fail open on transient network error; server mutation itself enforces constraints.
      return const SubscriptionFeatureValidationResult(allowed: true);
    }
  }

  Future<Map<String, dynamic>?> _fetchDetailsMap(int propertyId) async {
    try {
      final response = await _dio.post<dynamic>(
        '/api/Subscription/GetPropertySubscriptionDetails',
        data: _envelope({'propertyId': propertyId}),
      );
      final rows = SpResultParser.extractMapList(response.data);
      if (rows.isEmpty) return null;
      final first = rows.first;
      if (first.isEmpty) return null;
      return first;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> _fetchActiveSubscriptionMap(
    int propertyId,
  ) async {
    try {
      final response = await _dio.post<dynamic>(
        '/api/Subscription/GetActivePropertySubscription',
        data: _envelope({'propertyId': propertyId}),
      );
      final rows = SpResultParser.extractMapList(response.data);
      if (rows.isEmpty) return null;
      return rows.first;
    } catch (_) {
      return null;
    }
  }

  Future<List<SubscriptionPlanOption>> _fetchPlansCatalog() async {
    if (_cachedPlans != null && _cachedPlans!.isNotEmpty) {
      return _cachedPlans!;
    }
    try {
      final response = await _dio.post<dynamic>(
        '/api/Subscription/ListSubscriptionPlans',
        data: _envelope(const <String, dynamic>{}),
      );
      final rows = SpResultParser.extractMapList(response.data);
      final rawPlans = rows
          .map(SubscriptionPlanOption.fromApiMap)
          .where((p) => p.planId > 0)
          .toList();

      // Fetch per-plan feature quotas in parallel so upgrade comparisons show
      // real SQL-configured MAX_ROOMS, MAX_BEDS, MAX_STAFFS limits.
      final enriched = await Future.wait<SubscriptionPlanOption>(
        rawPlans.map((plan) async {
          if (!plan.isActive) return plan;
          final features = await _fetchFeaturesForPlan(plan.planId);
          return features.isNotEmpty ? plan.copyWithFeatures(features) : plan;
        }),
      );

      _cachedPlans = enriched;
      return enriched;
    } catch (_) {
      return const <SubscriptionPlanOption>[];
    }
  }

  Future<List<SubscriptionPlanFeatureItem>> _fetchFeaturesForPlan(
    int planId,
  ) async {
    if (planId <= 0) return const [];
    try {
      final response = await _dio.post<dynamic>(
        '/api/Subscription/GetSubscriptionPlanFeatures',
        data: _envelope({'planId': planId}),
      );
      final rows = SpResultParser.extractMapList(response.data);
      return rows
          .map(SubscriptionPlanFeatureItem.fromApiMap)
          .where((f) => f.featureCode.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  SubscriptionPlanOption? _matchPlan(
    List<SubscriptionPlanOption> plans, {
    int? planId,
    String? planName,
  }) {
    if (planId != null && planId > 0) {
      for (final p in plans) {
        if (p.planId == planId) return p;
      }
    }
    if (planName != null && planName.trim().isNotEmpty) {
      return _matchPlanByName(plans, planName);
    }
    return null;
  }

  SubscriptionPlanOption? _matchPlanByName(
    List<SubscriptionPlanOption> plans,
    String name,
  ) {
    final target = name.trim().toLowerCase();
    for (final p in plans) {
      if (p.planName.trim().toLowerCase() == target) return p;
    }
    return null;
  }

  List<Map<String, dynamic>> _decodeNestedList(dynamic raw) {
    if (raw == null) return const [];
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        return _decodeNestedList(jsonDecode(raw));
      } catch (_) {
        return const [];
      }
    }
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return const [];
  }

  static String _inferTierFromName(String planName) {
    final lower = planName.toLowerCase();
    if (lower.contains('enterprise')) return 'ENTERPRISE';
    if (lower.contains('premium') || lower.contains('pro')) return 'PREMIUM';
    if (lower.contains('mid') || lower.contains('growth')) return 'MID';
    if (lower.contains('trial')) return 'TRIAL';
    if (lower.contains('basic')) return 'BASIC';
    return 'STANDARD';
  }
}

final propertySubscriptionRepositoryProvider =
    Provider<IPropertySubscriptionRepository>((ref) {
      return PropertySubscriptionRepository(ref.watch(dioProvider));
    });

/// Live verified subscription details & upgrade comparison for the active property.
final propertySubscriptionProvider =
    FutureProvider<PropertySubscriptionSnapshot?>((ref) async {
      final propertyId = ref.watch(activePropertyIdProvider);
      if (propertyId == null || propertyId <= 0) return null;
      final permSub = ref.read(permissionsProvider).valueOrNull?.subscription;
      final repo = ref.watch(propertySubscriptionRepositoryProvider);
      return repo.fetchPropertySubscription(
        propertyId: propertyId,
        fallbackFromPermissions: permSub,
      );
    });

int _readInt(Map<String, dynamic> map, List<String> keys, {int fallback = 0}) {
  for (final k in keys) {
    final v = _ci(map, k);
    if (v == null) continue;
    if (v is int) return v;
    if (v is num) return v.toInt();
    final parsed = int.tryParse(v.toString().trim());
    if (parsed != null) return parsed;
  }
  return fallback;
}

int? _readNullableInt(Map<String, dynamic> map, List<String> keys) {
  for (final k in keys) {
    final v = _ci(map, k);
    if (v == null) continue;
    if (v is int) return v;
    if (v is num) return v.toInt();
    final parsed = int.tryParse(v.toString().trim());
    if (parsed != null) return parsed;
  }
  return null;
}

int? _readNullablePositiveInt(Map<String, dynamic> map, List<String> keys) {
  final v = _readNullableInt(map, keys);
  return (v != null && v > 0) ? v : null;
}

double _readDouble(
  Map<String, dynamic> map,
  List<String> keys, {
  double fallback = 0.0,
}) {
  for (final k in keys) {
    final v = _ci(map, k);
    if (v == null) continue;
    if (v is num) return v.toDouble();
    final parsed = double.tryParse(v.toString().replaceAll(',', '').trim());
    if (parsed != null) return parsed;
  }
  return fallback;
}

String _readString(
  Map<String, dynamic> map,
  List<String> keys, {
  String fallback = '',
}) {
  for (final k in keys) {
    final v = _ci(map, k);
    if (v == null) continue;
    final s = v.toString().trim();
    if (s.isNotEmpty && s.toLowerCase() != 'null') return s;
  }
  return fallback;
}

DateTime? _readDate(Map<String, dynamic> map, List<String> keys) {
  for (final k in keys) {
    final v = _ci(map, k);
    if (v == null) continue;
    if (v is DateTime) return v;
    final parsed = DateTime.tryParse(v.toString().trim());
    if (parsed != null) return parsed;
  }
  return null;
}

dynamic _ci(Map<String, dynamic> map, String key) {
  if (map.containsKey(key)) return map[key];
  final lower = key.toLowerCase();
  for (final e in map.entries) {
    if (e.key.toLowerCase() == lower) return e.value;
  }
  return null;
}
