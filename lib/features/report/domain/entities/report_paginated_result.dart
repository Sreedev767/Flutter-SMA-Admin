import 'package:equatable/equatable.dart';

class ReportPaginatedResult<T> extends Equatable {
  final List<T> items;
  final int totalCount;
  final int page;
  final int pageSize;
  final bool hasMore;

  const ReportPaginatedResult({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.pageSize,
    required this.hasMore,
  });

  factory ReportPaginatedResult.fromList(List<T> items, int page, int pageSize) {
    // Basic client-side windowing fallback if server returns full array
    final totalCount = items.length;
    final startIndex = (page - 1) * pageSize;
    if (startIndex >= items.length) {
      return ReportPaginatedResult(
        items: const [],
        totalCount: totalCount,
        page: page,
        pageSize: pageSize,
        hasMore: false,
      );
    }
    final endIndex = (startIndex + pageSize) > items.length ? items.length : (startIndex + pageSize);
    final pagedItems = items.sublist(startIndex, endIndex);
    final hasMore = endIndex < items.length;

    return ReportPaginatedResult(
      items: pagedItems,
      totalCount: totalCount,
      page: page,
      pageSize: pageSize,
      hasMore: hasMore,
    );
  }

  @override
  List<Object?> get props => [items, totalCount, page, pageSize, hasMore];
}
