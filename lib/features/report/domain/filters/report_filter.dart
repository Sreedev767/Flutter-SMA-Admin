import 'package:equatable/equatable.dart';

enum DateRangePreset {
  today,
  yesterday,
  currentWeek,
  currentMonth,
  lastMonth,
  last3Months,
  lastFinancialYear,
  custom,
}

class ReportFilter extends Equatable {
  final int propertyId;
  final DateTime? fromDate;
  final DateTime? toDate;
  final String search;
  final int page;
  final int pageSize;
  final String? sortBy;
  final String? sortDirection;
  final DateRangePreset preset;

  const ReportFilter({
    this.propertyId = 0,
    this.fromDate,
    this.toDate,
    this.search = '',
    this.page = 1,
    this.pageSize = 20,
    this.sortBy,
    this.sortDirection,
    this.preset = DateRangePreset.currentMonth,
  });

  ReportFilter copyWith({
    int? propertyId,
    DateTime? fromDate,
    DateTime? toDate,
    String? search,
    int? page,
    int? pageSize,
    String? sortBy,
    String? sortDirection,
    DateRangePreset? preset,
  }) {
    return ReportFilter(
      propertyId: propertyId ?? this.propertyId,
      fromDate: fromDate ?? this.fromDate,
      toDate: toDate ?? this.toDate,
      search: search ?? this.search,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      sortBy: sortBy ?? this.sortBy,
      sortDirection: sortDirection ?? this.sortDirection,
      preset: preset ?? this.preset,
    );
  }

  String get cacheKey =>
      '$propertyId|${fromDate?.toIso8601String()}|${toDate?.toIso8601String()}|$search|$page|$pageSize|$sortBy|$sortDirection';

  @override
  List<Object?> get props => [
        propertyId,
        fromDate,
        toDate,
        search,
        page,
        pageSize,
        sortBy,
        sortDirection,
        preset,
      ];
}
