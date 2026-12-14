import 'package:equatable/equatable.dart';
import '../../domain/failures/report_failure.dart';
import '../../domain/filters/report_filter.dart';

class ReportState<T> extends Equatable {
  final List<T> items;
  final T? summaryData; // For single summary objects like RevenueSummary
  final int totalCount;
  final bool hasMore;
  final ReportFilter filter;
  final bool isInitialLoading;
  final bool isRefreshing;
  final bool isLoadingMore;
  final bool isSearching;
  final bool isExporting;
  final ReportFailure? failure;

  const ReportState({
    this.items = const [],
    this.summaryData,
    this.totalCount = 0,
    this.hasMore = false,
    required this.filter,
    this.isInitialLoading = false,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.isSearching = false,
    this.isExporting = false,
    this.failure,
  });

  factory ReportState.initial(ReportFilter filter) {
    return ReportState(
      filter: filter,
      isInitialLoading: true,
    );
  }

  ReportState<T> copyWith({
    List<T>? items,
    T? summaryData,
    int? totalCount,
    bool? hasMore,
    ReportFilter? filter,
    bool? isInitialLoading,
    bool? isRefreshing,
    bool? isLoadingMore,
    bool? isSearching,
    bool? isExporting,
    ReportFailure? failure,
    bool clearFailure = false,
  }) {
    return ReportState<T>(
      items: items ?? this.items,
      summaryData: summaryData ?? this.summaryData,
      totalCount: totalCount ?? this.totalCount,
      hasMore: hasMore ?? this.hasMore,
      filter: filter ?? this.filter,
      isInitialLoading: isInitialLoading ?? this.isInitialLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isSearching: isSearching ?? this.isSearching,
      isExporting: isExporting ?? this.isExporting,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [
        items,
        summaryData,
        totalCount,
        hasMore,
        filter,
        isInitialLoading,
        isRefreshing,
        isLoadingMore,
        isSearching,
        isExporting,
        failure,
      ];
}
