import 'package:equatable/equatable.dart';

class RevenueSummary extends Equatable {
  final double roomRevenue;
  final double foodRevenue;
  final double miscRevenue;
  final double totalReceived;
  final double outstanding;

  const RevenueSummary({
    required this.roomRevenue,
    required this.foodRevenue,
    required this.miscRevenue,
    required this.totalReceived,
    required this.outstanding,
  });

  double get grossRevenue => roomRevenue + foodRevenue + miscRevenue;

  @override
  List<Object?> get props => [
        roomRevenue,
        foodRevenue,
        miscRevenue,
        totalReceived,
        outstanding,
      ];
}
