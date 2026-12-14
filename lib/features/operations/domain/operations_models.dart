enum HousekeepingStatus {
  clean('Clean'),
  dirty('Dirty'),
  occupied('Occupied'),
  underInspection('Under Inspection');

  final String apiValue;
  const HousekeepingStatus(this.apiValue);

  static HousekeepingStatus fromApi(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    return switch (normalized) {
      'dirty' => HousekeepingStatus.dirty,
      'occupied' => HousekeepingStatus.occupied,
      'under inspection' || 'inspection' => HousekeepingStatus.underInspection,
      _ => HousekeepingStatus.clean,
    };
  }
}

class HousekeepingRoomItem {
  final int roomId;
  final String roomNo;
  final String floorName;
  final HousekeepingStatus status;
  final String? notes;

  const HousekeepingRoomItem({
    required this.roomId,
    required this.roomNo,
    required this.floorName,
    required this.status,
    this.notes,
  });

  factory HousekeepingRoomItem.fromJson(Map<String, dynamic> json) {
    return HousekeepingRoomItem(
      roomId: _toInt(json['roomId'] ?? json['RoomId']),
      roomNo: (json['roomNo'] ?? json['RoomNo'] ?? '').toString(),
      floorName: (json['floorName'] ?? json['FloorName'] ?? 'Ground').toString(),
      status: HousekeepingStatus.fromApi((json['status'] ?? json['Status'])?.toString()),
      notes: (json['notes'] ?? json['Notes'])?.toString(),
    );
  }

  HousekeepingRoomItem copyWith({HousekeepingStatus? status, String? notes}) {
    return HousekeepingRoomItem(
      roomId: roomId,
      roomNo: roomNo,
      floorName: floorName,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }
}

class MaintenanceTicketItem {
  final int ticketId;
  final int propertyId;
  final int? roomId;
  final String title;
  final String description;
  final String priority;
  final String status;
  final String? createdAt;

  const MaintenanceTicketItem({
    required this.ticketId,
    required this.propertyId,
    this.roomId,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    this.createdAt,
  });

  factory MaintenanceTicketItem.fromJson(Map<String, dynamic> json) {
    return MaintenanceTicketItem(
      ticketId: _toInt(json['requestId'] ?? json['maintenanceId'] ?? json['id']),
      propertyId: _toInt(json['propertyId'] ?? json['PropertyId']),
      roomId: json['roomId'] != null ? _toInt(json['roomId']) : null,
      title: (json['title'] ?? json['issueTitle'] ?? json['category'] ?? 'Maintenance Request').toString(),
      description: (json['description'] ?? json['notes'] ?? '').toString(),
      priority: (json['priority'] ?? 'Normal').toString(),
      status: (json['status'] ?? 'Open').toString(),
      createdAt: (json['createdAt'] ?? json['createdAtUtc'])?.toString(),
    );
  }
}

class KitchenForecastSummary {
  final int activeResidentsCount;
  final int residentsOnLeaveCount;
  final int expectedHeadcount;
  final int breakfastCheckedOff;
  final int lunchCheckedOff;
  final int dinnerCheckedOff;

  const KitchenForecastSummary({
    this.activeResidentsCount = 0,
    this.residentsOnLeaveCount = 0,
    this.expectedHeadcount = 0,
    this.breakfastCheckedOff = 0,
    this.lunchCheckedOff = 0,
    this.dinnerCheckedOff = 0,
  });

  factory KitchenForecastSummary.fromJson(Map<String, dynamic> json) {
    return KitchenForecastSummary(
      activeResidentsCount: _toInt(json['activeResidentsCount']),
      residentsOnLeaveCount: _toInt(json['residentsOnLeaveCount']),
      expectedHeadcount: _toInt(json['expectedHeadcount']),
      breakfastCheckedOff: _toInt(json['breakfastCheckedOff']),
      lunchCheckedOff: _toInt(json['lunchCheckedOff']),
      dinnerCheckedOff: _toInt(json['dinnerCheckedOff']),
    );
  }
}

class PropertyTaxSettings {
  final int propertyId;
  final bool isTaxEnabled;
  final String taxMode; // PERCENT | FLAT
  final double taxRatePercent;
  final double flatTaxAmount;
  final String applyScope; // PER_BOOKING | PER_NIGHT | MONTHLY_RENT
  final String gstin;

  const PropertyTaxSettings({
    required this.propertyId,
    this.isTaxEnabled = false,
    this.taxMode = 'PERCENT',
    this.taxRatePercent = 12.0,
    this.flatTaxAmount = 0.0,
    this.applyScope = 'PER_BOOKING',
    this.gstin = '',
  });

  factory PropertyTaxSettings.fromJson(Map<String, dynamic> json, int fallbackPropertyId) {
    return PropertyTaxSettings(
      propertyId: _toInt(json['propertyId'], fallback: fallbackPropertyId),
      isTaxEnabled: json['isTaxEnabled'] == true,
      taxMode: (json['taxMode'] ?? 'PERCENT').toString(),
      taxRatePercent: _toDouble(json['taxRatePercent'], fallback: 12.0),
      flatTaxAmount: _toDouble(json['flatTaxAmount']),
      applyScope: (json['applyScope'] ?? 'PER_BOOKING').toString(),
      gstin: (json['gstin'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'propertyId': propertyId,
    'isTaxEnabled': isTaxEnabled,
    'taxMode': taxMode,
    'taxRatePercent': taxRatePercent,
    'flatTaxAmount': flatTaxAmount,
    'applyScope': applyScope,
    'gstin': gstin.isEmpty ? null : gstin,
  };

  PropertyTaxSettings copyWith({
    bool? isTaxEnabled,
    String? taxMode,
    double? taxRatePercent,
    double? flatTaxAmount,
    String? applyScope,
    String? gstin,
  }) {
    return PropertyTaxSettings(
      propertyId: propertyId,
      isTaxEnabled: isTaxEnabled ?? this.isTaxEnabled,
      taxMode: taxMode ?? this.taxMode,
      taxRatePercent: taxRatePercent ?? this.taxRatePercent,
      flatTaxAmount: flatTaxAmount ?? this.flatTaxAmount,
      applyScope: applyScope ?? this.applyScope,
      gstin: gstin ?? this.gstin,
    );
  }
}

class AnnualTaxSummary {
  final int fiscalYear;
  final double totalTaxableRevenue;
  final double estimatedTaxLiability;
  final int taxableTransactionCount;

  const AnnualTaxSummary({
    required this.fiscalYear,
    this.totalTaxableRevenue = 0,
    this.estimatedTaxLiability = 0,
    this.taxableTransactionCount = 0,
  });

  factory AnnualTaxSummary.fromJson(Map<String, dynamic> json) {
    return AnnualTaxSummary(
      fiscalYear: _toInt(json['fiscalYear'], fallback: DateTime.now().year),
      totalTaxableRevenue: _toDouble(json['totalTaxableRevenue']),
      estimatedTaxLiability: _toDouble(json['estimatedTaxLiability']),
      taxableTransactionCount: _toInt(json['taxableTransactionCount']),
    );
  }
}

class PortfolioPropertyMetric {
  final int propertyId;
  final String propertyName;
  final String propertyTypeName;
  final String subscriptionTier;
  final int totalRooms;
  final int totalBeds;
  final int occupiedBeds;
  final int dirtyRooms;
  final int openTickets;

  const PortfolioPropertyMetric({
    required this.propertyId,
    required this.propertyName,
    required this.propertyTypeName,
    this.subscriptionTier = 'BASIC',
    this.totalRooms = 0,
    this.totalBeds = 0,
    this.occupiedBeds = 0,
    this.dirtyRooms = 0,
    this.openTickets = 0,
  });

  double get occupancyPercent => totalBeds > 0 ? (occupiedBeds * 100.0 / totalBeds) : 0.0;

  factory PortfolioPropertyMetric.fromJson(Map<String, dynamic> json) {
    return PortfolioPropertyMetric(
      propertyId: _toInt(json['propertyId']),
      propertyName: (json['propertyName'] ?? 'Property').toString(),
      propertyTypeName: (json['propertyTypeName'] ?? 'Hostel').toString(),
      subscriptionTier: (json['subscriptionTier'] ?? 'BASIC').toString(),
      totalRooms: _toInt(json['totalRooms']),
      totalBeds: _toInt(json['totalBeds']),
      occupiedBeds: _toInt(json['occupiedBeds']),
      dirtyRooms: _toInt(json['dirtyRooms']),
      openTickets: _toInt(json['openTickets']),
    );
  }
}

class MasterPortfolioSummary {
  final int totalProperties;
  final int totalRooms;
  final int totalBeds;
  final int occupiedBeds;
  final double overallOccupancyPercent;
  final int openMaintenanceTickets;
  final int dirtyRoomsCount;
  final List<PortfolioPropertyMetric> properties;

  const MasterPortfolioSummary({
    this.totalProperties = 0,
    this.totalRooms = 0,
    this.totalBeds = 0,
    this.occupiedBeds = 0,
    this.overallOccupancyPercent = 0,
    this.openMaintenanceTickets = 0,
    this.dirtyRoomsCount = 0,
    this.properties = const [],
  });

  factory MasterPortfolioSummary.fromJson(Map<String, dynamic> json) {
    final rawList = (json['properties'] as List?) ?? const [];
    return MasterPortfolioSummary(
      totalProperties: _toInt(json['totalProperties']),
      totalRooms: _toInt(json['totalRooms']),
      totalBeds: _toInt(json['totalBeds']),
      occupiedBeds: _toInt(json['occupiedBeds']),
      overallOccupancyPercent: _toDouble(json['overallOccupancyPercent']),
      openMaintenanceTickets: _toInt(json['openMaintenanceTickets']),
      dirtyRoomsCount: _toInt(json['dirtyRoomsCount']),
      properties: rawList
          .whereType<Map<String, dynamic>>()
          .map(PortfolioPropertyMetric.fromJson)
          .toList(),
    );
  }
}

class PriorityAlertItem {
  final int notificationId;
  final int tier; // 1 = Critical (unmutable), 2 = High, 3 = Standard
  final String eventType;
  final String title;
  final String body;
  final String? routeTarget;
  final bool isRead;
  final String createdAt;

  const PriorityAlertItem({
    required this.notificationId,
    required this.tier,
    required this.eventType,
    required this.title,
    required this.body,
    this.routeTarget,
    required this.isRead,
    required this.createdAt,
  });

  bool get isCritical => tier == 1;
  bool get canMute => tier > 1;

  String get tierLabel => switch (tier) {
    1 => 'Tier 1 · Critical',
    2 => 'Tier 2 · High',
    _ => 'Tier 3 · Standard',
  };

  factory PriorityAlertItem.fromJson(Map<String, dynamic> json) {
    return PriorityAlertItem(
      notificationId: _toInt(json['notificationId'] ?? json['id']),
      tier: _toInt(json['tier'], fallback: 3),
      eventType: (json['eventType'] ?? 'NOTICE').toString(),
      title: (json['title'] ?? 'Notification').toString(),
      body: (json['body'] ?? json['message'] ?? '').toString(),
      routeTarget: (json['routeTarget'])?.toString(),
      isRead: json['isRead'] == true || json['readAtUtc'] != null,
      createdAt: (json['createdAtUtc'] ?? json['createdAt'] ?? '').toString(),
    );
  }

  PriorityAlertItem copyWith({bool? isRead}) {
    return PriorityAlertItem(
      notificationId: notificationId,
      tier: tier,
      eventType: eventType,
      title: title,
      body: body,
      routeTarget: routeTarget,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }
}

/// Pure Dynamic Pricing & Nodal Split-Payment calculation engine (PDF §§5, 8).
class PricingAndSplitCalculator {
  static double computeDynamicRate({
    required double baseRate,
    required double occupancyPercent,
    required int stayNights,
    bool isPeakSeason = false,
  }) {
    var rate = baseRate;
    if (occupancyPercent >= 85) {
      rate *= 1.15; // +15% high demand surge
    } else if (occupancyPercent < 40) {
      rate *= 0.90; // -10% low occupancy boost
    }
    if (isPeakSeason) {
      rate *= 1.10; // +10% seasonal adjustment
    }
    if (stayNights >= 7) {
      rate *= 0.92; // -8% extended stay discount
    }
    return double.parse(rate.toStringAsFixed(2));
  }

  static ({double gross, double tax, double commission, double ownerNet}) computeNodalSplit({
    required double subtotal,
    required bool taxEnabled,
    required double taxRatePercent,
    required double commissionPercent,
  }) {
    final tax = taxEnabled ? double.parse((subtotal * taxRatePercent / 100.0).toStringAsFixed(2)) : 0.0;
    final gross = double.parse((subtotal + tax).toStringAsFixed(2));
    final commission = double.parse((subtotal * commissionPercent / 100.0).toStringAsFixed(2));
    final ownerNet = double.parse((gross - commission).clamp(0.0, double.infinity).toStringAsFixed(2));
    return (gross: gross, tax: tax, commission: commission, ownerNet: ownerNet);
  }
}

class RoomServiceItem {
  final int requestId;
  final int propertyId;
  final int? roomId;
  final String category;
  final String description;
  final String priority;
  final String status;

  const RoomServiceItem({
    required this.requestId,
    required this.propertyId,
    this.roomId,
    required this.category,
    required this.description,
    required this.priority,
    required this.status,
  });

  factory RoomServiceItem.fromJson(Map<String, dynamic> json) {
    return RoomServiceItem(
      requestId: _toInt(json['requestId']),
      propertyId: _toInt(json['propertyId']),
      roomId: json['roomId'] != null ? _toInt(json['roomId']) : null,
      category: (json['category'] ?? 'Service').toString(),
      description: (json['description'] ?? '').toString(),
      priority: (json['priority'] ?? 'Normal').toString(),
      status: (json['status'] ?? 'Open').toString(),
    );
  }
}

class DynamicPricingRuleItem {
  final int ruleId;
  final int propertyId;
  final String ruleName;
  final String triggerType;
  final int? minOccupancyPercent;
  final int? minStayNights;
  final String adjustmentType;
  final double adjustmentValue;
  final bool isActive;

  const DynamicPricingRuleItem({
    required this.ruleId,
    required this.propertyId,
    required this.ruleName,
    required this.triggerType,
    this.minOccupancyPercent,
    this.minStayNights,
    required this.adjustmentType,
    required this.adjustmentValue,
    this.isActive = true,
  });

  factory DynamicPricingRuleItem.fromJson(Map<String, dynamic> json) {
    return DynamicPricingRuleItem(
      ruleId: _toInt(json['ruleId']),
      propertyId: _toInt(json['propertyId']),
      ruleName: (json['ruleName'] ?? 'Pricing Rule').toString(),
      triggerType: (json['triggerType'] ?? 'OCCUPANCY').toString(),
      minOccupancyPercent: json['minOccupancyPercent'] != null
          ? _toInt(json['minOccupancyPercent'])
          : null,
      minStayNights: json['minStayNights'] != null
          ? _toInt(json['minStayNights'])
          : null,
      adjustmentType: (json['adjustmentType'] ?? 'PERCENT').toString(),
      adjustmentValue: _toDouble(json['adjustmentValue']),
      isActive: json['isActive'] != false,
    );
  }
}

class DigiLockerStatusModel {
  final int propertyId;
  final int userId;
  final bool isVerified;
  final String? verifiedFullName;
  final String? issuerReferenceToken;
  final String status;

  const DigiLockerStatusModel({
    required this.propertyId,
    required this.userId,
    this.isVerified = false,
    this.verifiedFullName,
    this.issuerReferenceToken,
    this.status = 'PENDING',
  });

  factory DigiLockerStatusModel.fromJson(Map<String, dynamic> json) {
    return DigiLockerStatusModel(
      propertyId: _toInt(json['propertyId']),
      userId: _toInt(json['userId']),
      isVerified: json['isDigiLockerVerified'] == true,
      verifiedFullName: json['verifiedFullName']?.toString(),
      issuerReferenceToken: json['issuerReferenceToken']?.toString(),
      status: (json['status'] ?? 'PENDING').toString(),
    );
  }
}

class HostLinkedAccountModel {
  final int propertyId;
  final String provider;
  final String linkedAccountId;
  final String onboardingStatus;
  final double commissionPercent;

  const HostLinkedAccountModel({
    required this.propertyId,
    this.provider = 'RAZORPAY_ROUTE',
    this.linkedAccountId = '',
    this.onboardingStatus = 'PENDING',
    this.commissionPercent = 5.0,
  });

  bool get isLinked => linkedAccountId.trim().isNotEmpty;

  factory HostLinkedAccountModel.fromJson(Map<String, dynamic> json, int fallbackPropId) {
    return HostLinkedAccountModel(
      propertyId: _toInt(json['propertyId'], fallback: fallbackPropId),
      provider: (json['provider'] ?? 'RAZORPAY_ROUTE').toString(),
      linkedAccountId: (json['linkedAccountId'] ?? '').toString(),
      onboardingStatus: (json['onboardingStatus'] ?? 'PENDING').toString(),
      commissionPercent: _toDouble(json['commissionPercent'], fallback: 5.0),
    );
  }
}

class SplitSettlementItem {
  final int paymentOrderId;
  final int propertyId;
  final String gatewayOrderId;
  final String linkedAccountId;
  final double grossAmount;
  final double taxAmount;
  final double platformCommission;
  final double ownerNetAmount;
  final String orderStatus;
  final String transferStatus;
  final String createdAt;

  const SplitSettlementItem({
    required this.paymentOrderId,
    required this.propertyId,
    required this.gatewayOrderId,
    required this.linkedAccountId,
    required this.grossAmount,
    required this.taxAmount,
    required this.platformCommission,
    required this.ownerNetAmount,
    required this.orderStatus,
    required this.transferStatus,
    required this.createdAt,
  });

  bool get canRefund =>
      orderStatus.toUpperCase() == 'CAPTURED' ||
      orderStatus.toUpperCase() == 'CREATED';

  factory SplitSettlementItem.fromJson(Map<String, dynamic> json) {
    return SplitSettlementItem(
      paymentOrderId: _toInt(json['paymentOrderId']),
      propertyId: _toInt(json['propertyId']),
      gatewayOrderId: (json['gatewayOrderId'] ?? '').toString(),
      linkedAccountId: (json['linkedAccountId'] ?? '').toString(),
      grossAmount: _toDouble(json['grossAmount']),
      taxAmount: _toDouble(json['taxAmount']),
      platformCommission: _toDouble(json['platformCommission']),
      ownerNetAmount: _toDouble(json['ownerNetAmount']),
      orderStatus: (json['orderStatus'] ?? 'CREATED').toString(),
      transferStatus: (json['transferStatus'] ?? 'PENDING').toString(),
      createdAt: (json['createdAtUtc'] ?? '').toString(),
    );
  }
}

class AiRoomAllocationItem {
  final int roomId;
  final String roomNo;
  final String floorName;
  final int vacantBeds;
  final int totalBeds;
  final String housekeepingStatus;
  final int fitScore;
  final String recommendationTag;
  final String rationale;

  const AiRoomAllocationItem({
    required this.roomId,
    required this.roomNo,
    required this.floorName,
    required this.vacantBeds,
    required this.totalBeds,
    required this.housekeepingStatus,
    required this.fitScore,
    required this.recommendationTag,
    required this.rationale,
  });

  factory AiRoomAllocationItem.fromJson(Map<String, dynamic> json) {
    return AiRoomAllocationItem(
      roomId: _toInt(json['roomId']),
      roomNo: (json['roomNo'] ?? '').toString(),
      floorName: (json['floorName'] ?? 'Ground').toString(),
      vacantBeds: _toInt(json['vacantBeds']),
      totalBeds: _toInt(json['totalBeds']),
      housekeepingStatus: (json['housekeepingStatus'] ?? 'Clean').toString(),
      fitScore: _toInt(json['fitScore']),
      recommendationTag: (json['recommendationTag'] ?? 'Good Fit').toString(),
      rationale: (json['rationale'] ?? '').toString(),
    );
  }
}

class OccupantRiskProfileItem {
  final int occupantId;
  final String occupantName;
  final String roomNo;
  final double overdueAmount;
  final bool isDigiLockerVerified;
  final int riskScore;
  final String riskBand;
  final List<String> riskFactors;
  final String recommendedAction;

  const OccupantRiskProfileItem({
    required this.occupantId,
    required this.occupantName,
    required this.roomNo,
    required this.overdueAmount,
    required this.isDigiLockerVerified,
    required this.riskScore,
    required this.riskBand,
    required this.riskFactors,
    required this.recommendedAction,
  });

  factory OccupantRiskProfileItem.fromJson(Map<String, dynamic> json) {
    final factors = (json['riskFactors'] as List?)?.map((e) => e.toString()).toList() ?? const [];
    return OccupantRiskProfileItem(
      occupantId: _toInt(json['occupantId']),
      occupantName: (json['occupantName'] ?? 'Resident').toString(),
      roomNo: (json['roomNo'] ?? '-').toString(),
      overdueAmount: _toDouble(json['overdueAmount']),
      isDigiLockerVerified: json['isDigiLockerVerified'] == true,
      riskScore: _toInt(json['riskScore']),
      riskBand: (json['riskBand'] ?? 'LOW').toString(),
      riskFactors: factors,
      recommendedAction: (json['recommendedAction'] ?? '').toString(),
    );
  }
}

class SmartTaskRoutingItem {
  final int taskId;
  final String taskType;
  final String title;
  final String roomNo;
  final String priority;
  final String recommendedStaffName;
  final String recommendedStaffRole;
  final int slaMinutes;
  final String routingReason;

  const SmartTaskRoutingItem({
    required this.taskId,
    required this.taskType,
    required this.title,
    required this.roomNo,
    required this.priority,
    required this.recommendedStaffName,
    required this.recommendedStaffRole,
    required this.slaMinutes,
    required this.routingReason,
  });

  factory SmartTaskRoutingItem.fromJson(Map<String, dynamic> json) {
    return SmartTaskRoutingItem(
      taskId: _toInt(json['taskId']),
      taskType: (json['taskType'] ?? 'Operations').toString(),
      title: (json['title'] ?? '').toString(),
      roomNo: (json['roomNo'] ?? '-').toString(),
      priority: (json['priority'] ?? 'Normal').toString(),
      recommendedStaffName: (json['recommendedStaffName'] ?? 'Staff').toString(),
      recommendedStaffRole: (json['recommendedStaffRole'] ?? 'Operations').toString(),
      slaMinutes: _toInt(json['slaMinutes'], fallback: 60),
      routingReason: (json['routingReason'] ?? '').toString(),
    );
  }
}

class PremiumIntelligenceOverview {
  final bool isUpgradeRequired;
  final String subscriptionTier;
  final List<AiRoomAllocationItem> roomAllocations;
  final List<OccupantRiskProfileItem> riskProfiles;
  final List<SmartTaskRoutingItem> taskRouting;

  const PremiumIntelligenceOverview({
    this.isUpgradeRequired = false,
    this.subscriptionTier = 'BASIC',
    this.roomAllocations = const [],
    this.riskProfiles = const [],
    this.taskRouting = const [],
  });

  factory PremiumIntelligenceOverview.fromJson(Map<String, dynamic> json) {
    return PremiumIntelligenceOverview(
      isUpgradeRequired: false,
      subscriptionTier: (json['subscriptionTier'] ?? 'PREMIUM').toString(),
      roomAllocations: ((json['roomAllocations'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(AiRoomAllocationItem.fromJson)
          .toList(),
      riskProfiles: ((json['riskProfiles'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(OccupantRiskProfileItem.fromJson)
          .toList(),
      taskRouting: ((json['taskRouting'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SmartTaskRoutingItem.fromJson)
          .toList(),
    );
  }
}

/// Pure helper enforcing PDF §§5, 9 DigiLocker check-in gate & PDF §6 Premium tier guard.
class ComplianceAndTierGuard {
  static bool canActivatePhysicalCheckIn({
    required bool digiLockerGateEnabled,
    required bool isDigiLockerVerified,
  }) {
    if (!digiLockerGateEnabled) return true;
    return isDigiLockerVerified;
  }

  static bool canAccessOwnerPayouts({required bool isOwner}) => isOwner;

  static bool isPremiumTier(String? tier) =>
      (tier ?? '').trim().toUpperCase() == 'PREMIUM';
}

int _toInt(dynamic val, {int fallback = 0}) {
  if (val is int) return val;
  if (val is num) return val.toInt();
  return int.tryParse(val?.toString() ?? '') ?? fallback;
}

double _toDouble(dynamic val, {double fallback = 0.0}) {
  if (val is double) return val;
  if (val is num) return val.toDouble();
  return double.tryParse(val?.toString() ?? '') ?? fallback;
}
