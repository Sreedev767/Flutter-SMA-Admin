class RevenueSummaryDto {
  final num? roomRevenue;
  final num? foodRevenue;
  final num? miscRevenue;
  final num? totalReceived;
  final num? outstanding;

  RevenueSummaryDto({
    this.roomRevenue,
    this.foodRevenue,
    this.miscRevenue,
    this.totalReceived,
    this.outstanding,
  });

  factory RevenueSummaryDto.fromJson(Map<String, dynamic> json) {
    return RevenueSummaryDto(
      roomRevenue: json['roomRevenue'] as num? ?? json['RoomRevenue'] as num?,
      foodRevenue: json['foodRevenue'] as num? ?? json['FoodRevenue'] as num?,
      miscRevenue: json['miscRevenue'] as num? ?? json['MiscRevenue'] as num?,
      totalReceived: json['totalReceived'] as num? ?? json['TotalReceived'] as num?,
      outstanding: json['outstanding'] as num? ?? json['Outstanding'] as num?,
    );
  }
}
