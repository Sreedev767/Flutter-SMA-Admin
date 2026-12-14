import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/report_paginated_result.dart';
import '../../domain/entities/report_registry.dart';
import '../../domain/entities/revenue_summary.dart';
import '../../domain/filters/report_filter.dart';
import '../../presentation/components/export_service.dart';
import '../state/report_state.dart';
import '../usecases/export_report_usecase.dart';
import '../usecases/get_report_usecase.dart';

class ReportNotifier<T> extends StateNotifier<ReportState<T>> {
  final ReportType reportType;
  final GetReportUseCase getReportUseCase;
  final ExportReportUseCase exportReportUseCase;
  Timer? _debounceTimer;

  ReportNotifier({
    required this.reportType,
    required this.getReportUseCase,
    required this.exportReportUseCase,
    required int propertyId,
    int pageSize = 20,
  }) : super(
         ReportState.initial(
           ReportFilter(propertyId: propertyId, pageSize: pageSize),
         ),
       ) {
    fetchReport();
  }

  Future<void> fetchReport({
    bool isRefresh = false,
    bool isSearching = false,
  }) async {
    if (isRefresh) {
      state = state.copyWith(isRefreshing: true, clearFailure: true);
    } else if (isSearching) {
      state = state.copyWith(isSearching: true, clearFailure: true);
    } else {
      state = state.copyWith(isInitialLoading: true, clearFailure: true);
    }

    final result = await getReportUseCase.execute(reportType, state.filter);
    if (!mounted) return;

    result.fold(
      (failure) {
        state = state.copyWith(
          isInitialLoading: false,
          isRefreshing: false,
          isSearching: false,
          failure: failure,
        );
      },
      (data) {
        if (data is RevenueSummary) {
          state = state.copyWith(
            summaryData: data as T,
            isInitialLoading: false,
            isRefreshing: false,
            isSearching: false,
            clearFailure: true,
          );
        } else if (data is ReportPaginatedResult) {
          state = state.copyWith(
            items: List<T>.from(data.items),
            totalCount: data.totalCount,
            hasMore: data.hasMore,
            isInitialLoading: false,
            isRefreshing: false,
            isSearching: false,
            clearFailure: true,
          );
        }
      },
    );
  }

  Future<void> refresh() async {
    final resetFilter = state.filter.copyWith(page: 1);
    state = state.copyWith(filter: resetFilter);
    await fetchReport(isRefresh: true);
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore || state.isInitialLoading) return;

    final nextPage = state.filter.page + 1;
    final nextFilter = state.filter.copyWith(page: nextPage);
    state = state.copyWith(filter: nextFilter, isLoadingMore: true);

    final result = await getReportUseCase.execute(reportType, nextFilter);
    if (!mounted) return;

    result.fold(
      (failure) {
        state = state.copyWith(isLoadingMore: false, failure: failure);
      },
      (data) {
        if (data is ReportPaginatedResult) {
          final newItems = List<T>.from(state.items)..addAll(List<T>.from(data.items));
          state = state.copyWith(
            items: newItems,
            totalCount: data.totalCount,
            hasMore: data.hasMore,
            isLoadingMore: false,
            clearFailure: true,
          );
        }
      },
    );
  }

  void setSearch(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      final updatedFilter = state.filter.copyWith(search: query, page: 1);
      state = state.copyWith(filter: updatedFilter);
      fetchReport(isSearching: true);
    });
  }

  void setDateRange({
    DateTime? fromDate,
    DateTime? toDate,
    DateRangePreset? preset,
    int? pageSize,
  }) {
    final updatedFilter = state.filter.copyWith(
      fromDate: fromDate,
      toDate: toDate,
      preset: preset ?? DateRangePreset.custom,
      page: 1,
      pageSize: pageSize ?? state.filter.pageSize,
    );
    state = state.copyWith(filter: updatedFilter);
    fetchReport();
  }

  void setPropertyId(int propertyId) {
    if (state.filter.propertyId == propertyId) return;
    final updatedFilter = state.filter.copyWith(propertyId: propertyId, page: 1);
    state = state.copyWith(filter: updatedFilter);
    fetchReport();
  }

  Future<String?> export(ExportType exportType) async {
    state = state.copyWith(isExporting: true);
    try {
      final path = await exportReportUseCase.execute(
        reportType: reportType,
        exportType: exportType,
        items: state.items,
        filter: state.filter,
      );
      if (!mounted) return path;
      state = state.copyWith(isExporting: false);
      return path;
    } catch (_) {
      if (mounted) {
        state = state.copyWith(isExporting: false);
      }
      return null;
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
