/// Domain entities for DormIn's Hybrid Subscription Plan Engine,
/// Single vs Multi-Property Workspace Entitlements, and Property Floor/Category Structure.
enum PlanScope { single, multi }

enum PricingModel { bedBracket, perBed }

class PropertyRoomCategory {
  final String categoryId;
  final String name;
  final int capacity;
  final double baseRateInr;
  final bool isAc;
  final String? amenities;

  const PropertyRoomCategory({
    required this.categoryId,
    required this.name,
    required this.capacity,
    required this.baseRateInr,
    required this.isAc,
    this.amenities,
  });

  factory PropertyRoomCategory.fromJson(Map<String, dynamic> json) {
    return PropertyRoomCategory(
      categoryId: (json['categoryId'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      capacity: (json['capacity'] as num?)?.toInt() ?? 1,
      baseRateInr: (json['baseRateInr'] as num?)?.toDouble() ?? 3000,
      isAc: json['isAc'] == true,
      amenities: json['amenities']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'categoryId': categoryId,
    'name': name,
    'capacity': capacity,
    'baseRateInr': baseRateInr,
    'isAc': isAc,
    if (amenities != null) 'amenities': amenities,
  };
}

class OwnerPlanEntitlement {
  final int planId;
  final String planName;
  final PlanScope planScope;
  final bool multiPropertyEnabled;
  final PricingModel pricingModel;
  final double basePriceInr;
  final double perBedPriceInr;
  final double estimatedMonthlyInr;
  final int maxProperties;
  final int maxStaff;
  final int maxBeds;
  final int currentProperties;
  final int currentStaff;
  final int currentBeds;

  const OwnerPlanEntitlement({
    required this.planId,
    required this.planName,
    required this.planScope,
    required this.multiPropertyEnabled,
    required this.pricingModel,
    required this.basePriceInr,
    required this.perBedPriceInr,
    required this.estimatedMonthlyInr,
    required this.maxProperties,
    required this.maxStaff,
    required this.maxBeds,
    required this.currentProperties,
    required this.currentStaff,
    required this.currentBeds,
  });

  factory OwnerPlanEntitlement.fromJson(Map<String, dynamic> json) {
    final scopeStr = (json['planScope'] ?? 'single').toString().toLowerCase();
    final modelStr = (json['pricingModel'] ?? 'bed_bracket')
        .toString()
        .toLowerCase();
    return OwnerPlanEntitlement(
      planId: (json['planId'] as num?)?.toInt() ?? 1,
      planName: (json['planName'] ?? 'Single Property Starter').toString(),
      planScope: scopeStr == 'multi' ? PlanScope.multi : PlanScope.single,
      multiPropertyEnabled: json['multiPropertyEnabled'] == true,
      pricingModel: modelStr == 'per_bed'
          ? PricingModel.perBed
          : PricingModel.bedBracket,
      basePriceInr: (json['basePriceInr'] as num?)?.toDouble() ?? 999,
      perBedPriceInr: (json['perBedPriceInr'] as num?)?.toDouble() ?? 0,
      estimatedMonthlyInr:
          (json['estimatedMonthlyInr'] as num?)?.toDouble() ?? 999,
      maxProperties: (json['maxProperties'] as num?)?.toInt() ?? 1,
      maxStaff: (json['maxStaff'] as num?)?.toInt() ?? 3,
      maxBeds: (json['maxBeds'] as num?)?.toInt() ?? 30,
      currentProperties: (json['currentProperties'] as num?)?.toInt() ?? 0,
      currentStaff: (json['currentStaff'] as num?)?.toInt() ?? 0,
      currentBeds: (json['currentBeds'] as num?)?.toInt() ?? 0,
    );
  }

  /// Calculates estimated monthly subscription cost for hybrid bed-bracket or per-bed plans.
  static double calculateMonthlyInr({
    required double basePriceInr,
    required PricingModel pricingModel,
    required double perBedPriceInr,
    required PlanScope planScope,
    required int bedCount,
    int propertyCount = 1,
  }) {
    final safeBeds = bedCount < 0 ? 0 : bedCount;
    final safeProps = propertyCount < 1 ? 1 : propertyCount;
    final bedUsage = pricingModel == PricingModel.perBed
        ? safeBeds * perBedPriceInr
        : 0.0;
    final multiAddon =
        planScope == PlanScope.multi &&
            pricingModel == PricingModel.perBed &&
            safeProps > 1
        ? (safeProps - 1) * 499.0
        : 0.0;
    return basePriceInr + bedUsage + multiAddon;
  }
}

List<String> generateDefaultFloorLabels(int floorCount) {
  final safe = floorCount.clamp(1, 12);
  return List<String>.generate(
    safe,
    (idx) => idx == 0 ? 'Ground Floor' : 'Floor $idx',
  );
}
