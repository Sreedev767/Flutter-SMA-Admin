import 'dart:convert';
import 'package:dio/dio.dart';
import '../../../../core/network/sp_result_parser.dart';
import '../dtos/dashboard_dtos.dart';

abstract class IDashboardRemoteDataSource {
  Future<DashboardOverviewDto> getDashboardOverview({required int propertyId});

  Future<List<RevenueTrendPointDto>> getDashboardRevenueTrends({
    required int propertyId,
    String period = '6M',
  });

  Future<OccupancyAnalyticsDto> getDashboardOccupancyAnalytics({
    required int propertyId,
  });

  Future<GuestAnalyticsDto> getDashboardGuestAnalytics({
    required int propertyId,
  });

  Future<DashboardOperationsDto> getDashboardOperations({
    required int propertyId,
  });

  Future<List<DashboardAlertItemDto>> getDashboardAlerts({
    required int propertyId,
  });
}

/// Live `.NET C#` Dashboard API client matching all 6 frozen endpoints in
/// `Flutter/Dorm-Api/API_CONTRACT_SUMMARY.md`:
/// - `POST /api/Dashboard/GetDashboardOverview`
/// - `POST /api/Dashboard/GetDashboardRevenueTrends`
/// - `POST /api/Dashboard/GetDashboardOccupancyAnalytics`
/// - `POST /api/Dashboard/GetDashboardGuestAnalytics`
/// - `POST /api/Dashboard/GetDashboardOperations`
/// - `POST /api/Dashboard/GetDashboardAlerts`
class DashboardRemoteDataSource implements IDashboardRemoteDataSource {
  final Dio dio;

  DashboardRemoteDataSource({required this.dio});

  Map<String, dynamic> _buildPayload(Map<String, dynamic> params) {
    return {'BusinessUnit': 'DormIn', 'Parameter': jsonEncode(params)};
  }

  Map<String, dynamic> _extractSingleMap(dynamic responseData) {
    return SpResultParser.extractSingleMap(responseData) ??
        const <String, dynamic>{};
  }

  List<Map<String, dynamic>> _extractMapList(dynamic responseData) {
    return SpResultParser.extractMapList(responseData);
  }

  @override
  Future<DashboardOverviewDto> getDashboardOverview({
    required int propertyId,
  }) async {
    final response = await dio.post(
      '/api/Dashboard/GetDashboardOverview',
      data: _buildPayload({'propertyId': propertyId}),
    );
    final map = _extractSingleMap(response.data);
    return DashboardOverviewDto.fromApiMap(map);
  }

  @override
  Future<List<RevenueTrendPointDto>> getDashboardRevenueTrends({
    required int propertyId,
    String period = '6M',
  }) async {
    final response = await dio.post(
      '/api/Dashboard/GetDashboardRevenueTrends',
      data: _buildPayload({'propertyId': propertyId, 'period': period}),
    );
    final list = _extractMapList(response.data);
    return list.map(RevenueTrendPointDto.fromApiMap).toList();
  }

  @override
  Future<OccupancyAnalyticsDto> getDashboardOccupancyAnalytics({
    required int propertyId,
  }) async {
    final response = await dio.post(
      '/api/Dashboard/GetDashboardOccupancyAnalytics',
      data: _buildPayload({'propertyId': propertyId}),
    );
    final extracted = SpResultParser.extractData(response.data);
    if (extracted is List && extracted.isNotEmpty) {
      // SP may return room-type breakdown rows directly
      final rows = extracted
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      if (rows.length == 1 &&
          (rows.first.containsKey('overallOccupancyRate') ||
              rows.first.containsKey('roomTypeBreakdown') ||
              rows.first.containsKey('RoomTypeBreakdown'))) {
        return OccupancyAnalyticsDto.fromApiMap(rows.first);
      }
      final breakdown = rows
          .map(OccupancyBreakdownItemDto.fromApiMap)
          .toList();
      final totalBeds = breakdown.fold<int>(0, (sum, i) => sum + i.total);
      final occupiedBeds = breakdown.fold<int>(0, (sum, i) => sum + i.occupied);
      return OccupancyAnalyticsDto(
        overallOccupancyRate: totalBeds > 0
            ? (occupiedBeds / totalBeds) * 100.0
            : 0.0,
        totalBeds: totalBeds,
        occupiedBeds: occupiedBeds,
        vacantBeds: totalBeds > occupiedBeds ? totalBeds - occupiedBeds : 0,
        roomTypeBreakdown: breakdown,
      );
    }
    return OccupancyAnalyticsDto.fromApiMap(_extractSingleMap(response.data));
  }

  @override
  Future<GuestAnalyticsDto> getDashboardGuestAnalytics({
    required int propertyId,
  }) async {
    final response = await dio.post(
      '/api/Dashboard/GetDashboardGuestAnalytics',
      data: _buildPayload({'propertyId': propertyId}),
    );
    final map = _extractSingleMap(response.data);
    return GuestAnalyticsDto.fromApiMap(map);
  }

  @override
  Future<DashboardOperationsDto> getDashboardOperations({
    required int propertyId,
  }) async {
    final response = await dio.post(
      '/api/Dashboard/GetDashboardOperations',
      data: _buildPayload({'propertyId': propertyId}),
    );
    final extracted = SpResultParser.extractData(response.data);
    if (extracted is List) {
      final rows = extracted
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      if (rows.length == 1 &&
          (rows.first.containsKey('activities') ||
              rows.first.containsKey('upcomingBookings') ||
              rows.first.containsKey('todayCheckInsCount'))) {
        return DashboardOperationsDto.fromApiMap(rows.first);
      }
      // If SP returns flat rows of operational activities/bookings
      final activities = rows
          .map(DashboardActivityItemDto.fromApiMap)
          .toList();
      final bookings = rows
          .where(
            (r) =>
                r.containsKey('bookingId') ||
                r.containsKey('BookingId') ||
                r.containsKey('guestName') ||
                r.containsKey('GuestName'),
          )
          .map(DashboardBookingPreviewDto.fromApiMap)
          .toList();
      return DashboardOperationsDto(
        todayCheckInsCount: activities
            .where((a) => a.category.toLowerCase().contains('check'))
            .length,
        activities: activities,
        upcomingBookings: bookings,
      );
    }
    return DashboardOperationsDto.fromApiMap(_extractSingleMap(response.data));
  }

  @override
  Future<List<DashboardAlertItemDto>> getDashboardAlerts({
    required int propertyId,
  }) async {
    final response = await dio.post(
      '/api/Dashboard/GetDashboardAlerts',
      data: _buildPayload({'propertyId': propertyId}),
    );
    final list = _extractMapList(response.data);
    return list.map(DashboardAlertItemDto.fromApiMap).toList();
  }
}
