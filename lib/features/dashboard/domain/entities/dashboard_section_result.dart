import 'package:equatable/equatable.dart';
import '../../infrastructure/dtos/dashboard_dtos.dart';

enum DashboardSectionStatus { idle, loading, loaded, restricted, error }

enum DashboardSectionKey {
  overview,
  revenueTrends,
  occupancyAnalytics,
  guestAnalytics,
  operations,
  alerts,
}

/// Typed per-section load outcome so partial `403 Forbidden` or transient
/// failures on one endpoint never crash or blank out permitted dashboard sections.
class DashboardSectionResult<T> extends Equatable {
  final DashboardSectionStatus status;
  final T? data;
  final String? restrictionCode;
  final String? restrictionMessage;
  final String? requiredFeature;
  final String? errorMessage;

  const DashboardSectionResult._({
    required this.status,
    this.data,
    this.restrictionCode,
    this.restrictionMessage,
    this.requiredFeature,
    this.errorMessage,
  });

  const DashboardSectionResult.idle()
    : this._(status: DashboardSectionStatus.idle);

  const DashboardSectionResult.loading({T? staleData})
    : this._(status: DashboardSectionStatus.loading, data: staleData);

  const DashboardSectionResult.loaded(T data)
    : this._(status: DashboardSectionStatus.loaded, data: data);

  const DashboardSectionResult.restricted({
    String errorCode = 'PERMISSION_DENIED',
    String message =
        'You do not have permission to view this analytics section.',
    String? requiredFeature,
  }) : this._(
         status: DashboardSectionStatus.restricted,
         restrictionCode: errorCode,
         restrictionMessage: message,
         requiredFeature: requiredFeature,
       );

  const DashboardSectionResult.error(String message)
    : this._(status: DashboardSectionStatus.error, errorMessage: message);

  bool get isIdle => status == DashboardSectionStatus.idle;
  bool get isLoading => status == DashboardSectionStatus.loading;
  bool get hasData => data != null;
  bool get isLoaded => status == DashboardSectionStatus.loaded && data != null;
  bool get isRestricted => status == DashboardSectionStatus.restricted;
  bool get hasError => status == DashboardSectionStatus.error;

  @override
  List<Object?> get props => [
    status,
    data,
    restrictionCode,
    restrictionMessage,
    requiredFeature,
    errorMessage,
  ];
}

/// Complete live payload across all 6 `.NET` Dashboard endpoints for one property.
class DashboardLiveData extends Equatable {
  final DashboardSectionResult<DashboardOverviewDto> overview;
  final DashboardSectionResult<List<RevenueTrendPointDto>> revenueTrends;
  final DashboardSectionResult<OccupancyAnalyticsDto> occupancyAnalytics;
  final DashboardSectionResult<GuestAnalyticsDto> guestAnalytics;
  final DashboardSectionResult<DashboardOperationsDto> operations;
  final DashboardSectionResult<List<DashboardAlertItemDto>> alerts;

  const DashboardLiveData({
    this.overview = const DashboardSectionResult.idle(),
    this.revenueTrends = const DashboardSectionResult.idle(),
    this.occupancyAnalytics = const DashboardSectionResult.idle(),
    this.guestAnalytics = const DashboardSectionResult.idle(),
    this.operations = const DashboardSectionResult.idle(),
    this.alerts = const DashboardSectionResult.idle(),
  });

  bool get isOwnerAnalyticsRestricted =>
      revenueTrends.isRestricted &&
      occupancyAnalytics.isRestricted &&
      guestAnalytics.isRestricted;

  bool get hasAnyData =>
      overview.hasData ||
      operations.hasData ||
      alerts.hasData ||
      revenueTrends.hasData ||
      occupancyAnalytics.hasData ||
      guestAnalytics.hasData;

  bool get isAnySectionLoading =>
      overview.isLoading ||
      operations.isLoading ||
      alerts.isLoading ||
      revenueTrends.isLoading ||
      occupancyAnalytics.isLoading ||
      guestAnalytics.isLoading;

  DashboardLiveData copyWith({
    DashboardSectionResult<DashboardOverviewDto>? overview,
    DashboardSectionResult<List<RevenueTrendPointDto>>? revenueTrends,
    DashboardSectionResult<OccupancyAnalyticsDto>? occupancyAnalytics,
    DashboardSectionResult<GuestAnalyticsDto>? guestAnalytics,
    DashboardSectionResult<DashboardOperationsDto>? operations,
    DashboardSectionResult<List<DashboardAlertItemDto>>? alerts,
  }) {
    return DashboardLiveData(
      overview: overview ?? this.overview,
      revenueTrends: revenueTrends ?? this.revenueTrends,
      occupancyAnalytics: occupancyAnalytics ?? this.occupancyAnalytics,
      guestAnalytics: guestAnalytics ?? this.guestAnalytics,
      operations: operations ?? this.operations,
      alerts: alerts ?? this.alerts,
    );
  }

  @override
  List<Object?> get props => [
    overview,
    revenueTrends,
    occupancyAnalytics,
    guestAnalytics,
    operations,
    alerts,
  ];
}
