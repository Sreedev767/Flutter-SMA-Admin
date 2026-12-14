import 'package:equatable/equatable.dart';

class TrafficMetric extends Equatable {
  final String id;
  final String title;
  final int count;
  final String assetPath;
  final bool isCheckIn;

  const TrafficMetric({
    required this.id,
    required this.title,
    required this.count,
    required this.assetPath,
    required this.isCheckIn,
  });

  @override
  List<Object?> get props => [id, title, count, assetPath, isCheckIn];
}
