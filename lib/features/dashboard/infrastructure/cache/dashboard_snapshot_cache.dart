import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/dashboard_section_result.dart';
import '../dtos/dashboard_dtos.dart';

/// Non-PII stale-while-revalidate snapshot cache for Home dashboard aggregates
/// (`P0-2`).
///
/// Security boundary:
/// - Stores ONLY aggregate numeric KPIs and chart bucket totals keyed by
///   `(userId, propertyId)` with a short TTL (`maxAge`).
/// - NEVER persists resident/guest names, phones, emails, KYC identifiers,
///   activity feeds, alert messages, booking records, or auth tokens.
/// - Cleared automatically on logout / session expiration.
class DashboardSnapshotCache {
  static const String _keyPrefix = 'dormin_dash_agg_v1_';
  static const Duration defaultMaxAge = Duration(hours: 6);

  final Duration maxAge;
  final DateTime Function() _now;

  DashboardSnapshotCache({
    this.maxAge = defaultMaxAge,
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  static String _keyFor(int userId, int propertyId) =>
      '$_keyPrefix${userId}_$propertyId';

  Future<DashboardLiveData?> readSnapshot({
    required int userId,
    required int propertyId,
  }) async {
    if (userId <= 0 || propertyId <= 0) return null;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_keyFor(userId, propertyId));
      if (raw == null || raw.isEmpty) return null;

      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final map = Map<String, dynamic>.from(decoded);

      final savedAtMs = map['savedAtMs'];
      if (savedAtMs is! int) return null;
      final age = _now().difference(
        DateTime.fromMillisecondsSinceEpoch(savedAtMs),
      );
      if (age.isNegative || age > maxAge) {
        await prefs.remove(_keyFor(userId, propertyId));
        return null;
      }

      DashboardSectionResult<DashboardOverviewDto> overview =
          const DashboardSectionResult.idle();
      if (map['overview'] is Map) {
        overview = DashboardSectionResult.loaded(
          DashboardOverviewDto.fromJson(
            Map<String, dynamic>.from(map['overview'] as Map),
          ),
        );
      }

      DashboardSectionResult<List<RevenueTrendPointDto>> revenueTrends =
          const DashboardSectionResult.idle();
      if (map['revenueTrends'] is List) {
        final list = (map['revenueTrends'] as List)
            .whereType<Map>()
            .map((m) => RevenueTrendPointDto.fromJson(Map<String, dynamic>.from(m)))
            .toList();
        revenueTrends = DashboardSectionResult.loaded(list);
      }

      DashboardSectionResult<OccupancyAnalyticsDto> occupancy =
          const DashboardSectionResult.idle();
      if (map['occupancy'] is Map) {
        final occMap = Map<String, dynamic>.from(map['occupancy'] as Map);
        occupancy = DashboardSectionResult.loaded(
          OccupancyAnalyticsDto(
            overallOccupancyRate:
                (occMap['overallOccupancyRate'] as num?)?.toDouble() ?? 0.0,
            totalBeds: (occMap['totalBeds'] as num?)?.toInt() ?? 0,
            occupiedBeds: (occMap['occupiedBeds'] as num?)?.toInt() ?? 0,
            vacantBeds: (occMap['vacantBeds'] as num?)?.toInt() ?? 0,
            noticeBeds: (occMap['noticeBeds'] as num?)?.toInt() ?? 0,
            maintenanceBeds: (occMap['maintenanceBeds'] as num?)?.toInt() ?? 0,
          ),
        );
      }

      DashboardSectionResult<GuestAnalyticsDto> guest =
          const DashboardSectionResult.idle();
      if (map['guest'] is Map) {
        final gMap = Map<String, dynamic>.from(map['guest'] as Map);
        guest = DashboardSectionResult.loaded(
          GuestAnalyticsDto(
            totalGuests: (gMap['totalGuests'] as num?)?.toInt() ?? 0,
            newGuestsThisMonth:
                (gMap['newGuestsThisMonth'] as num?)?.toInt() ?? 0,
            averageStayDays:
                (gMap['averageStayDays'] as num?)?.toDouble() ?? 0.0,
            noticePeriodGuests:
                (gMap['noticePeriodGuests'] as num?)?.toInt() ?? 0,
          ),
        );
      }

      final hydrated = DashboardLiveData(
        overview: overview,
        revenueTrends: revenueTrends,
        occupancyAnalytics: occupancy,
        guestAnalytics: guest,
      );
      return hydrated.hasAnyData ? hydrated : null;
    } catch (_) {
      return null;
    }
  }

  /// Persists ONLY non-PII aggregate metrics for `(userId, propertyId)`.
  Future<void> writeSnapshot({
    required int userId,
    required int propertyId,
    required DashboardLiveData liveData,
  }) async {
    if (userId <= 0 || propertyId <= 0) return;
    final payload = <String, dynamic>{
      'savedAtMs': _now().millisecondsSinceEpoch,
    };

    final ov = liveData.overview.data;
    if (ov != null) {
      payload['overview'] = ov.toJson();
    }

    final trends = liveData.revenueTrends.data;
    if (trends != null && !liveData.revenueTrends.isRestricted) {
      payload['revenueTrends'] = trends
          .map(
            (p) => <String, dynamic>{
              'label': p.label,
              'revenue': p.revenue,
              'collected': p.collected,
              'expenses': p.expenses,
              'pending': p.pending,
            },
          )
          .toList();
    }

    final occ = liveData.occupancyAnalytics.data;
    if (occ != null && !liveData.occupancyAnalytics.isRestricted) {
      payload['occupancy'] = <String, dynamic>{
        'overallOccupancyRate': occ.overallOccupancyRate,
        'totalBeds': occ.totalBeds,
        'occupiedBeds': occ.occupiedBeds,
        'vacantBeds': occ.vacantBeds,
        'noticeBeds': occ.noticeBeds,
        'maintenanceBeds': occ.maintenanceBeds,
      };
    }

    final guest = liveData.guestAnalytics.data;
    if (guest != null && !liveData.guestAnalytics.isRestricted) {
      payload['guest'] = <String, dynamic>{
        'totalGuests': guest.totalGuests,
        'newGuestsThisMonth': guest.newGuestsThisMonth,
        'averageStayDays': guest.averageStayDays,
        'noticePeriodGuests': guest.noticePeriodGuests,
      };
    }

    // Nothing non-PII to persist yet.
    if (payload.length <= 1) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyFor(userId, propertyId), jsonEncode(payload));
    } catch (_) {
      // Cache persistence is best-effort and must never fail live loads.
    }
  }

  static Future<void> clearAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs
          .getKeys()
          .where((k) => k.startsWith(_keyPrefix))
          .toList();
      for (final k in keys) {
        await prefs.remove(k);
      }
    } catch (_) {}
  }
}
