/// Strongly-typed live Subscription Plan, Feature Quota, and Usage models
/// hydrated directly from `Dorm-Api` `/api/Subscription/*` endpoints.
library;

class SubscriptionPlanFeatureItem {
  final int planFeatureId;
  final int planId;
  final String featureCode;
  final String featureName;
  final String featureValue;
  final bool isEnabled;

  const SubscriptionPlanFeatureItem({
    this.planFeatureId = 0,
    this.planId = 0,
    required this.featureCode,
    required this.featureName,
    this.featureValue = '',
    this.isEnabled = true,
  });

  int? get numericLimit {
    if (!isEnabled) return 0;
    final trimmed = featureValue.trim();
    if (trimmed.isEmpty) return null;
    final parsed = int.tryParse(trimmed);
    if (parsed != null) return parsed;
    final d = double.tryParse(trimmed);
    return d?.toInt();
  }

  factory SubscriptionPlanFeatureItem.fromApiMap(Map<String, dynamic> map) {
    final code = _readString(map, const ['FeatureCode', 'featureCode', 'code']);
    final name = _readString(
      map,
      const ['FeatureName', 'featureName', 'name'],
      fallback: code,
    );
    final value = _readString(map, const [
      'FeatureValue',
      'featureValue',
      'value',
    ]);
    final enabled = _readBool(
      map,
      const ['IsEnabled', 'isEnabled', 'enabled'],
      fallback: value != '0' && value.toLowerCase() != 'false',
    );
    return SubscriptionPlanFeatureItem(
      planFeatureId: _readInt(map, const ['PlanFeatureId', 'planFeatureId']),
      planId: _readInt(map, const ['PlanId', 'planId']),
      featureCode: code.toUpperCase(),
      featureName: name,
      featureValue: value,
      isEnabled: enabled,
    );
  }
}

class SubscriptionPlanOption {
  final int planId;
  final String planName;
  final String planTier;
  final String description;
  final double monthlyCost;
  final double yearlyCost;
  final bool isActive;
  final int? maxUsers;
  final int? maxRooms;
  final int? maxBeds;
  final int? maxStaff;
  final int? maxProperties;
  final List<SubscriptionPlanFeatureItem> features;

  const SubscriptionPlanOption({
    required this.planId,
    required this.planName,
    this.planTier = 'STANDARD',
    this.description = '',
    this.monthlyCost = 0,
    this.yearlyCost = 0,
    this.isActive = true,
    this.maxUsers,
    this.maxRooms,
    this.maxBeds,
    this.maxStaff,
    this.maxProperties,
    this.features = const <SubscriptionPlanFeatureItem>[],
  });

  bool get isTrial =>
      planName.toLowerCase().contains('trial') ||
      planTier.toUpperCase() == 'TRIAL';

  SubscriptionPlanOption copyWithFeatures(
    List<SubscriptionPlanFeatureItem> planFeatures,
  ) {
    int? featureLimit(List<String> codes) {
      for (final code in codes) {
        for (final f in planFeatures) {
          if (f.featureCode.toUpperCase() == code && f.isEnabled) {
            final v = f.numericLimit;
            if (v != null && v > 0) return v;
          }
        }
      }
      return null;
    }

    return SubscriptionPlanOption(
      planId: planId,
      planName: planName,
      planTier: planTier,
      description: description,
      monthlyCost: monthlyCost,
      yearlyCost: yearlyCost,
      isActive: isActive,
      maxUsers: maxUsers,
      maxRooms: featureLimit(const ['MAX_ROOMS', 'ROOM_LIMIT']) ?? maxRooms,
      maxBeds: featureLimit(const ['MAX_BEDS', 'BED_LIMIT']) ?? maxBeds,
      maxStaff:
          featureLimit(const ['MAX_STAFFS', 'MAX_STAFF', 'STAFF_LIMIT']) ??
          maxStaff,
      maxProperties:
          featureLimit(const ['MAX_PROPERTIES', 'PROPERTY_LIMIT']) ??
          maxProperties,
      features: planFeatures,
    );
  }

  factory SubscriptionPlanOption.fromApiMap(Map<String, dynamic> map) {
    final name = _readString(
      map,
      const ['PlanName', 'planName', 'name'],
      fallback: 'Plan',
    );
    final monthly = _readDouble(map, const [
      'MonthlyCost',
      'monthlyCost',
      'Price',
      'price',
    ]);
    final yearly = _readDouble(map, const ['YearlyCost', 'yearlyCost']);
    final tier = _readString(
      map,
      const ['Tier', 'tier', 'PlanTier', 'planTier'],
      fallback: _inferTier(name),
    );
    return SubscriptionPlanOption(
      planId: _readInt(map, const ['PlanId', 'planId', 'id']),
      planName: name,
      planTier: tier.toUpperCase(),
      description: _readString(map, const ['Description', 'description']),
      monthlyCost: monthly,
      yearlyCost: yearly,
      isActive: _readBool(map, const ['IsActive', 'isActive'], fallback: true),
      maxUsers: _readNullablePositiveInt(map, const ['MaxUsers', 'maxUsers']),
      maxRooms: _readNullablePositiveInt(map, const ['MaxRooms', 'maxRooms']),
      maxBeds: _readNullablePositiveInt(map, const ['MaxBeds', 'maxBeds']),
      maxStaff: _readNullablePositiveInt(map, const ['MaxStaff', 'maxStaff']),
      maxProperties: _readNullablePositiveInt(map, const [
        'MaxProperties',
        'maxProperties',
      ]),
    );
  }

  static String _inferTier(String planName) {
    final lower = planName.toLowerCase();
    if (lower.contains('enterprise')) return 'ENTERPRISE';
    if (lower.contains('premium') || lower.contains('pro')) return 'PREMIUM';
    if (lower.contains('mid') || lower.contains('growth')) return 'MID';
    if (lower.contains('trial')) return 'TRIAL';
    if (lower.contains('basic') || lower.contains('starter')) return 'BASIC';
    return 'STANDARD';
  }
}

class SubscriptionFeatureValidationResult {
  final bool allowed;
  final String message;
  final int? limit;
  final int? currentUsage;

  const SubscriptionFeatureValidationResult({
    required this.allowed,
    this.message = '',
    this.limit,
    this.currentUsage,
  });
}

/// Complete live subscription snapshot for the currently selected property.
class PropertySubscriptionSnapshot {
  final int propertyId;
  final String propertyName;
  final int? subscriptionId;
  final int? planId;
  final String planName;
  final String planTier;
  final String planDescription;
  final String subscriptionStatus;
  final String expiryStatus;
  final String billingCycle;
  final DateTime? startDate;
  final DateTime? expiryDate;
  final int? daysRemaining;
  final double monthlyCost;
  final double yearlyCost;
  final bool hasActiveSubscription;
  final int? maxRooms;
  final int? maxBeds;
  final int? maxStaff;
  final int? maxProperties;
  final Map<String, int> serverFeatureUsage;
  final List<SubscriptionPlanFeatureItem> planFeatures;
  final List<SubscriptionPlanOption> allPlans;
  final bool isVerifiedFromServer;

  const PropertySubscriptionSnapshot({
    required this.propertyId,
    this.propertyName = '',
    this.subscriptionId,
    this.planId,
    this.planName = 'No Active Plan',
    this.planTier = 'UNASSIGNED',
    this.planDescription = '',
    this.subscriptionStatus = 'Inactive',
    this.expiryStatus = 'Inactive',
    this.billingCycle = '',
    this.startDate,
    this.expiryDate,
    this.daysRemaining,
    this.monthlyCost = 0,
    this.yearlyCost = 0,
    this.hasActiveSubscription = false,
    this.maxRooms,
    this.maxBeds,
    this.maxStaff,
    this.maxProperties,
    this.serverFeatureUsage = const <String, int>{},
    this.planFeatures = const <SubscriptionPlanFeatureItem>[],
    this.allPlans = const <SubscriptionPlanOption>[],
    this.isVerifiedFromServer = false,
  });

  bool get isExpired {
    final s = expiryStatus.toLowerCase();
    final sub = subscriptionStatus.toLowerCase();
    if (s.contains('expired') || sub.contains('expired')) return true;
    if (daysRemaining != null && daysRemaining! < 0) return true;
    if (expiryDate != null && expiryDate!.isBefore(DateTime.now())) return true;
    return false;
  }

  bool get isExpiringSoon =>
      hasActiveSubscription &&
      !isExpired &&
      (expiryStatus.toLowerCase().contains('soon') ||
          (daysRemaining != null && daysRemaining! <= 7));

  int effectiveRoomUsage(int liveRoomCount) {
    final serverCount = serverFeatureUsage['MAX_ROOMS'] ?? 0;
    return liveRoomCount > 0 ? liveRoomCount : serverCount;
  }

  int effectiveBedUsage(int liveBedCount) {
    final serverCount = serverFeatureUsage['MAX_BEDS'] ?? 0;
    return liveBedCount > 0 ? liveBedCount : serverCount;
  }

  int? remainingRooms(int liveRoomCount) {
    if (maxRooms == null || maxRooms! <= 0) return null;
    final rem = maxRooms! - effectiveRoomUsage(liveRoomCount);
    return rem < 0 ? 0 : rem;
  }

  int? remainingBeds(int liveBedCount) {
    if (maxBeds == null || maxBeds! <= 0) return null;
    final rem = maxBeds! - effectiveBedUsage(liveBedCount);
    return rem < 0 ? 0 : rem;
  }

  bool isAtRoomLimit(int liveRoomCount) {
    if (maxRooms == null || maxRooms! <= 0) return false;
    return effectiveRoomUsage(liveRoomCount) >= maxRooms!;
  }

  bool isAtBedLimit(int liveBedCount) {
    if (maxBeds == null || maxBeds! <= 0) return false;
    return effectiveBedUsage(liveBedCount) >= maxBeds!;
  }

  double roomUsageRatio(int liveRoomCount) {
    if (maxRooms == null || maxRooms! <= 0) return 0.0;
    return (effectiveRoomUsage(liveRoomCount) / maxRooms!).clamp(0.0, 1.0);
  }

  double bedUsageRatio(int liveBedCount) {
    if (maxBeds == null || maxBeds! <= 0) return 0.0;
    return (effectiveBedUsage(liveBedCount) / maxBeds!).clamp(0.0, 1.0);
  }

  /// Active catalog plans sorted from entry tier up to top tier (excluding
  /// test/duplicate trials when real paid plans exist).
  List<SubscriptionPlanOption> get sortedCatalogPlans {
    final active = allPlans.where((p) => p.isActive).toList();
    active.sort((a, b) {
      final priceCmp = a.monthlyCost.compareTo(b.monthlyCost);
      if (priceCmp != 0) return priceCmp;
      final roomCmp = (a.maxRooms ?? 0).compareTo(b.maxRooms ?? 0);
      if (roomCmp != 0) return roomCmp;
      return a.planId.compareTo(b.planId);
    });
    return active;
  }

  /// Higher plans strictly above the current plan (by room/bed capacity or price).
  List<SubscriptionPlanOption> get upgradePlans {
    final currentRooms = maxRooms ?? 0;
    final currentBeds = maxBeds ?? 0;
    return sortedCatalogPlans.where((plan) {
      if (plan.planId == planId) return false;
      if (plan.isTrial && hasActiveSubscription && monthlyCost > plan.monthlyCost) {
        return false;
      }
      final moreRooms = (plan.maxRooms ?? 0) > currentRooms;
      final moreBeds = (plan.maxBeds ?? 0) > currentBeds;
      final higherTierCost = plan.monthlyCost > monthlyCost;
      return moreRooms || moreBeds || higherTierCost;
    }).toList();
  }

  /// The immediate next upgrade tier for this property, if any.
  SubscriptionPlanOption? get nextUpgradePlan {
    final candidates = upgradePlans;
    if (candidates.isEmpty) return null;
    // Prefer non-trial paid upgrades first.
    final nonTrial = candidates.where((p) => !p.isTrial).toList();
    return nonTrial.isNotEmpty ? nonTrial.first : candidates.first;
  }

  /// Concise one-line upgrade hint explaining extra room/bed headroom.
  String? nextUpgradeHeadline() {
    final next = nextUpgradePlan;
    if (next == null) return null;
    final parts = <String>[];
    if (next.maxRooms != null && next.maxRooms! > 0) {
      parts.add('up to ${next.maxRooms} rooms');
    }
    if (next.maxBeds != null && next.maxBeds! > 0) {
      parts.add('up to ${next.maxBeds} beds');
    }
    if (next.maxStaff != null && next.maxStaff! > 0 && parts.length < 2) {
      parts.add('${next.maxStaff} staff');
    }
    final perks = parts.isNotEmpty ? ' (${parts.join(' · ')})' : '';
    final price = next.monthlyCost > 0
        ? ' · ₹${next.monthlyCost.round()}/mo'
        : '';
    return 'Next plan: ${next.planName}$perks$price';
  }
}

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

int? _readNullablePositiveInt(Map<String, dynamic> map, List<String> keys) {
  final v = _readInt(map, keys, fallback: -1);
  return v > 0 ? v : null;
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

bool _readBool(
  Map<String, dynamic> map,
  List<String> keys, {
  bool fallback = false,
}) {
  for (final k in keys) {
    final v = _ci(map, k);
    if (v == null) continue;
    if (v is bool) return v;
    if (v is num) return v != 0;
    final lower = v.toString().trim().toLowerCase();
    if (lower == 'true' || lower == '1' || lower == 'yes') return true;
    if (lower == 'false' || lower == '0' || lower == 'no') return false;
  }
  return fallback;
}

dynamic _ci(Map<String, dynamic> map, String key) {
  if (map.containsKey(key)) return map[key];
  final lower = key.toLowerCase();
  for (final e in map.entries) {
    if (e.key.toLowerCase() == lower) return e.value;
  }
  return null;
}
