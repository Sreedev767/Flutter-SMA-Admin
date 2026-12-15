import 'dart:convert';

import 'adaptive_enums.dart';

/// Granular property sub-type distinguishing Hostel vs PG/Co-Living vs Hotel vs Tourist Stay.
/// Used to drive Uber-style 3D property visuals and distinct Super Admin module presets.
enum PropertySubType {
  hostel,
  pg,
  hotel,
  stay;

  static PropertySubType fromString(String? type) {
    final normalized = (type ?? '').toLowerCase().trim();
    if (normalized.isEmpty) return PropertySubType.hostel;

    if (normalized.contains('pg') ||
        normalized.contains('co-living') ||
        normalized.contains('coliving') ||
        normalized.contains('paying guest')) {
      return PropertySubType.pg;
    }

    if (normalized.contains('hostel') || normalized.contains('dorm')) {
      return PropertySubType.hostel;
    }

    if (normalized.contains('stay') ||
        normalized.contains('tent') ||
        normalized.contains('resort') ||
        normalized.contains('camp') ||
        normalized.contains('homestay') ||
        normalized.contains('villa') ||
        normalized.contains('cabin') ||
        normalized.contains('glamp') ||
        normalized.contains('cottage')) {
      return PropertySubType.stay;
    }

    if (normalized.contains('hotel') ||
        normalized.contains('lodge') ||
        normalized.contains('motel') ||
        normalized.contains('inn')) {
      return PropertySubType.hotel;
    }

    return PropertySubType.hotel;
  }

  PropertyType get archetype => switch (this) {
    PropertySubType.hostel => PropertyType.hostel,
    PropertySubType.pg => PropertyType.hostel,
    PropertySubType.hotel => PropertyType.hotel,
    PropertySubType.stay => PropertyType.stay,
  };

  String get displayLabel => switch (this) {
    PropertySubType.hostel => 'Hostel',
    PropertySubType.pg => 'PG / Co-Living',
    PropertySubType.hotel => 'Hotel',
    PropertySubType.stay => 'Tourist Stay',
  };

  String get shortTagline => switch (this) {
    PropertySubType.hostel => 'Bed Map · Monthly Rent · Mess & Leave',
    PropertySubType.pg => 'Bed Map · Monthly Rent · Flexible Notice',
    PropertySubType.hotel => 'Whole Rooms · Nightly · GST Billing',
    PropertySubType.stay => 'Whole Units · Stays & Camp Add-ons',
  };

  /// Transparent isometric architectural illustration matching this property sub-type.
  String get asset3dPath => switch (this) {
    PropertySubType.hostel => 'assets/images/property/hostel_3d.png',
    PropertySubType.pg => 'assets/images/property/pg_3d.png',
    PropertySubType.hotel => 'assets/images/property/hotel_3d.png',
    PropertySubType.stay => 'assets/images/property/stay_3d.png',
  };
}

/// Super Admin controllable module & widget policy for a property.
/// Parsed from backend `FeatureConfigJson` (migration 005) with safe archetype defaults.
class PropertyFeatureConfig {
  final PropertySubType subType;
  final bool bedMap;
  final bool wholeRoomBoard;
  final bool monthlyRent;
  final bool nightlyBookings;
  final bool leaveTracker;
  final bool messFood;
  final bool housekeeping;
  final bool securityDeposit;
  final bool gstInvoices;
  final bool activityAddons;
  final bool whatsappReminders;
  final bool staffTasks;

  const PropertyFeatureConfig({
    required this.subType,
    required this.bedMap,
    required this.wholeRoomBoard,
    required this.monthlyRent,
    required this.nightlyBookings,
    required this.leaveTracker,
    required this.messFood,
    required this.housekeeping,
    required this.securityDeposit,
    required this.gstInvoices,
    required this.activityAddons,
    required this.whatsappReminders,
    required this.staffTasks,
  });

  factory PropertyFeatureConfig.defaultsForSubType(PropertySubType subType) {
    return switch (subType) {
      PropertySubType.hostel => const PropertyFeatureConfig(
        subType: PropertySubType.hostel,
        bedMap: true,
        wholeRoomBoard: false,
        monthlyRent: true,
        nightlyBookings: false,
        leaveTracker: true,
        messFood: true,
        housekeeping: false,
        securityDeposit: true,
        gstInvoices: false,
        activityAddons: false,
        whatsappReminders: true,
        staffTasks: true,
      ),
      PropertySubType.pg => const PropertyFeatureConfig(
        subType: PropertySubType.pg,
        bedMap: true,
        wholeRoomBoard: false,
        monthlyRent: true,
        nightlyBookings: false,
        leaveTracker: true,
        messFood: false,
        housekeeping: true,
        securityDeposit: true,
        gstInvoices: false,
        activityAddons: false,
        whatsappReminders: true,
        staffTasks: true,
      ),
      PropertySubType.hotel => const PropertyFeatureConfig(
        subType: PropertySubType.hotel,
        bedMap: false,
        wholeRoomBoard: true,
        monthlyRent: false,
        nightlyBookings: true,
        leaveTracker: false,
        messFood: false,
        housekeeping: true,
        securityDeposit: false,
        gstInvoices: true,
        activityAddons: false,
        whatsappReminders: true,
        staffTasks: true,
      ),
      PropertySubType.stay => const PropertyFeatureConfig(
        subType: PropertySubType.stay,
        bedMap: false,
        wholeRoomBoard: true,
        monthlyRent: false,
        nightlyBookings: true,
        leaveTracker: false,
        messFood: false,
        housekeeping: true,
        securityDeposit: false,
        gstInvoices: true,
        activityAddons: true,
        whatsappReminders: true,
        staffTasks: true,
      ),
    };
  }

  factory PropertyFeatureConfig.defaultsForType(String? typeName) {
    return PropertyFeatureConfig.defaultsForSubType(
      PropertySubType.fromString(typeName),
    );
  }

  factory PropertyFeatureConfig.fromJsonString(
    String? rawJson, {
    String? fallbackTypeName,
  }) {
    final fallback = PropertyFeatureConfig.defaultsForType(fallbackTypeName);
    if (rawJson == null || rawJson.trim().isEmpty) return fallback;

    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) return fallback;

      final resolvedSubType = decoded['subType'] is String
          ? PropertySubType.fromString(decoded['subType'] as String)
          : fallback.subType;
      final base = PropertyFeatureConfig.defaultsForSubType(resolvedSubType);

      bool readBool(String key, bool defaultVal) {
        final v = decoded[key];
        if (v is bool) return v;
        if (v is num) return v != 0;
        if (v is String) {
          final lower = v.toLowerCase().trim();
          if (lower == 'true' || lower == '1') return true;
          if (lower == 'false' || lower == '0') return false;
        }
        return defaultVal;
      }

      return PropertyFeatureConfig(
        subType: resolvedSubType,
        bedMap: readBool('bedMap', base.bedMap),
        wholeRoomBoard: readBool('wholeRoomBoard', base.wholeRoomBoard),
        monthlyRent: readBool('monthlyRent', base.monthlyRent),
        nightlyBookings: readBool('nightlyBookings', base.nightlyBookings),
        leaveTracker: readBool('leaveTracker', base.leaveTracker),
        messFood: readBool('messFood', base.messFood),
        housekeeping: readBool('housekeeping', base.housekeeping),
        securityDeposit: readBool('securityDeposit', base.securityDeposit),
        gstInvoices: readBool('gstInvoices', base.gstInvoices),
        activityAddons: readBool('activityAddons', base.activityAddons),
        whatsappReminders: readBool('whatsappReminders', base.whatsappReminders),
        staffTasks: readBool('staffTasks', base.staffTasks),
      );
    } catch (_) {
      return fallback;
    }
  }

  Map<String, dynamic> toJson() => {
    'subType': subType.name,
    'bedMap': bedMap,
    'wholeRoomBoard': wholeRoomBoard,
    'monthlyRent': monthlyRent,
    'nightlyBookings': nightlyBookings,
    'leaveTracker': leaveTracker,
    'messFood': messFood,
    'housekeeping': housekeeping,
    'securityDeposit': securityDeposit,
    'gstInvoices': gstInvoices,
    'activityAddons': activityAddons,
    'whatsappReminders': whatsappReminders,
    'staffTasks': staffTasks,
  };

  List<String> get enabledModuleLabels => [
    if (bedMap) 'Bed Map',
    if (wholeRoomBoard) subType == PropertySubType.stay ? 'Unit Map' : 'Room Board',
    if (monthlyRent) 'Monthly Rent',
    if (nightlyBookings) 'Nightly Stays',
    if (messFood) 'Mess & Food',
    if (leaveTracker) 'Leave Tracker',
    if (housekeeping) 'Housekeeping',
    if (gstInvoices) 'GST Billing',
    if (activityAddons) 'Experiences',
  ];
}
