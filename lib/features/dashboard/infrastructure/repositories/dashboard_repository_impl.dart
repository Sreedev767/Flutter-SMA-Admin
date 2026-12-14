import 'package:dio/dio.dart';
import '../../domain/entities/dashboard_section_result.dart';
import '../../domain/repositories/i_dashboard_repository.dart';
import '../datasources/dashboard_remote_data_source.dart';
import '../dtos/dashboard_dtos.dart';

class DashboardRepositoryImpl implements IDashboardRepository {
  final IDashboardRemoteDataSource remoteDataSource;

  DashboardRepositoryImpl({required this.remoteDataSource});

  Future<DashboardSectionResult<T>> _guardCall<T>(
    Future<T> Function() action, {
    String? fallbackFeature,
  }) async {
    try {
      final data = await action();
      return DashboardSectionResult.loaded(data);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      if (statusCode == 403) {
        final body = e.response?.data;
        String errorCode = 'PERMISSION_DENIED';
        String message =
            'This dashboard section is restricted for your current role or plan.';
        String? requiredFeature = fallbackFeature;

        if (body is Map) {
          final map = Map<String, dynamic>.from(body);
          if (map['errorCode'] != null) {
            errorCode = map['errorCode'].toString();
          }
          if (map['message'] != null &&
              map['message'].toString().trim().isNotEmpty) {
            message = map['message'].toString();
          }
          if (map['requiredFeature'] != null) {
            requiredFeature = map['requiredFeature'].toString();
          }
        }

        return DashboardSectionResult.restricted(
          errorCode: errorCode,
          message: message,
          requiredFeature: requiredFeature,
        );
      }

      final msg = _extractErrorMessage(e);
      return DashboardSectionResult.error(msg);
    } catch (e) {
      return DashboardSectionResult.error(e.toString());
    }
  }

  String _extractErrorMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return 'Unable to reach DormIn servers. Pull down to retry.';
    }
    return e.message ?? 'Failed to load dashboard data.';
  }

  @override
  Future<DashboardSectionResult<DashboardOverviewDto>> getOverview({
    required int propertyId,
  }) => _guardCall(
    () => remoteDataSource.getDashboardOverview(propertyId: propertyId),
  );

  @override
  Future<DashboardSectionResult<List<RevenueTrendPointDto>>> getRevenueTrends({
    required int propertyId,
    String period = '6M',
  }) => _guardCall(
    () => remoteDataSource.getDashboardRevenueTrends(
      propertyId: propertyId,
      period: period,
    ),
    fallbackFeature: 'OWNER_ANALYTICS',
  );

  @override
  Future<DashboardSectionResult<OccupancyAnalyticsDto>> getOccupancyAnalytics({
    required int propertyId,
  }) => _guardCall(
    () =>
        remoteDataSource.getDashboardOccupancyAnalytics(propertyId: propertyId),
    fallbackFeature: 'OWNER_ANALYTICS',
  );

  @override
  Future<DashboardSectionResult<GuestAnalyticsDto>> getGuestAnalytics({
    required int propertyId,
  }) => _guardCall(
    () => remoteDataSource.getDashboardGuestAnalytics(propertyId: propertyId),
    fallbackFeature: 'OWNER_ANALYTICS',
  );

  @override
  Future<DashboardSectionResult<DashboardOperationsDto>> getOperations({
    required int propertyId,
  }) => _guardCall(
    () => remoteDataSource.getDashboardOperations(propertyId: propertyId),
  );

  @override
  Future<DashboardSectionResult<List<DashboardAlertItemDto>>> getAlerts({
    required int propertyId,
  }) => _guardCall(
    () => remoteDataSource.getDashboardAlerts(propertyId: propertyId),
  );
}
