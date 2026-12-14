import 'package:equatable/equatable.dart';

class KpiMetric extends Equatable {
  final String id;
  final String title;
  final String value;
  final String assetPath;
  final bool isRevenue;
  final String? subtitle;

  const KpiMetric({
    required this.id,
    required this.title,
    required this.value,
    required this.assetPath,
    this.isRevenue = false,
    this.subtitle,
  });

  @override
  List<Object?> get props => [id, title, value, assetPath, isRevenue, subtitle];
}
