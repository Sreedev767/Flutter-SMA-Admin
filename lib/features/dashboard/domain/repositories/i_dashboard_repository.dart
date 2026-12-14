import '../entities/dashboard_section_result.dart';
import '../../infrastructure/dtos/dashboard_dtos.dart';

abstract class IDashboardRepository {
  Future<DashboardSectionResult<DashboardOverviewDto>> getOverview({
    required int propertyId,
  });

  Future<DashboardSectionResult<List<RevenueTrendPointDto>>> getRevenueTrends({
    required int propertyId,
    String period = '6M',
  });

  Future<DashboardSectionResult<OccupancyAnalyticsDto>> getOccupancyAnalytics({
    required int propertyId,
  });

  Future<DashboardSectionResult<GuestAnalyticsDto>> getGuestAnalytics({
    required int propertyId,
  });

  Future<DashboardSectionResult<DashboardOperationsDto>> getOperations({
    required int propertyId,
  });

  Future<DashboardSectionResult<List<DashboardAlertItemDto>>> getAlerts({
    required int propertyId,
  });
}
