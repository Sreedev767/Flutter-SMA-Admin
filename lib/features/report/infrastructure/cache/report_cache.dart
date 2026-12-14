import '../../domain/entities/report_registry.dart';

class CacheEntry<T> {
  final T data;
  final DateTime cachedAt;

  CacheEntry(this.data) : cachedAt = DateTime.now();

  bool isExpired(Duration ttl) {
    return DateTime.now().difference(cachedAt) > ttl;
  }
}

class ReportCache {
  final Map<String, CacheEntry<dynamic>> _storage = {};
  final Duration defaultTtl;

  ReportCache({this.defaultTtl = const Duration(minutes: 5)});

  String _buildKey(ReportType reportType, String filterKey) {
    return '${reportType.name}:$filterKey';
  }

  void put<T>(ReportType reportType, String filterKey, T data) {
    final key = _buildKey(reportType, filterKey);
    _storage[key] = CacheEntry<T>(data);
  }

  T? get<T>(ReportType reportType, String filterKey) {
    final key = _buildKey(reportType, filterKey);
    final entry = _storage[key];
    if (entry == null) return null;
    if (entry.isExpired(defaultTtl)) {
      _storage.remove(key);
      return null;
    }
    return entry.data as T?;
  }

  void invalidateReport(ReportType reportType) {
    final prefix = '${reportType.name}:';
    _storage.removeWhere((key, value) => key.startsWith(prefix));
  }

  void clearAll() {
    _storage.clear();
  }
}
