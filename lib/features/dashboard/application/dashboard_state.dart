import 'package:equatable/equatable.dart';
import '../../../core/adaptive/domain/entities/application_configuration.dart';
import '../../../core/adaptive/domain/entities/workspace_context.dart';
import '../domain/entities/action_needed_item.dart';
import '../domain/entities/attendance_info.dart';
import '../domain/entities/dashboard_section_result.dart';
import '../domain/entities/kpi_metric.dart';
import '../domain/entities/quick_action.dart';
import '../domain/entities/traffic_metric.dart';
import '../infrastructure/dtos/dashboard_dtos.dart';

class DashboardState extends Equatable {
  final bool isLoading;
  final bool isRefreshing;
  final bool isRevalidating;
  final bool isShowingCachedData;
  final bool isServerWakingUp;
  final int? activePropertyId;
  final DateTime? lastUpdatedAt;
  final String? errorMessage;

  /// Live data loaded from the 6 `.NET` Dashboard API endpoints.
  final DashboardLiveData liveData;

  final WorkspaceContext workspaceContext;
  final ApplicationConfiguration? configuration;
  final AttendanceInfo attendance;
  final String greeting;

  final String propertyName;
  final String avatarInitials;
  final int notificationCount;
  final String performanceBannerText;
  final int performancePercentage;

  final List<KpiMetric> kpis;
  final int activeKpiIndex;

  final List<QuickActionItem> quickActions;
  final List<QuickActionItem> heroQuickActions;
  final List<QuickActionItem> gridQuickActions;
  final List<ActionNeededItem> actionNeededItems;
  final List<TrafficMetric> trafficMetrics;

  DashboardState({
    this.isLoading = false,
    this.isRefreshing = false,
    this.isRevalidating = false,
    this.isShowingCachedData = false,
    this.isServerWakingUp = false,
    this.activePropertyId,
    this.lastUpdatedAt,
    this.errorMessage,
    this.liveData = const DashboardLiveData(),
    WorkspaceContext? workspaceContext,
    this.configuration,
    AttendanceInfo? attendance,
    this.greeting = '',
    this.propertyName = '',
    this.avatarInitials = '',
    this.notificationCount = 0,
    this.performanceBannerText = '',
    this.performancePercentage = 0,
    this.kpis = const [],
    this.activeKpiIndex = 0,
    this.quickActions = const [],
    this.heroQuickActions = const [],
    this.gridQuickActions = const [],
    this.actionNeededItems = const [],
    this.trafficMetrics = const [],
  }) : workspaceContext = workspaceContext ?? WorkspaceContext.empty(),
       attendance = attendance ?? AttendanceInfo.initial();

  DashboardOverviewDto? get overview => liveData.overview.data;
  List<RevenueTrendPointDto> get revenueTrends =>
      liveData.revenueTrends.data ?? const [];
  OccupancyAnalyticsDto? get occupancyAnalytics =>
      liveData.occupancyAnalytics.data;
  GuestAnalyticsDto? get guestAnalytics => liveData.guestAnalytics.data;
  DashboardOperationsDto? get operations => liveData.operations.data;
  List<DashboardAlertItemDto> get alerts => liveData.alerts.data ?? const [];

  int get liveAlertCount {
    final alertList = alerts;
    if (alertList.isEmpty) return 0;
    final summed = alertList.fold<int>(
      0,
      (sum, item) => sum + (item.count > 0 ? item.count : 1),
    );
    return summed;
  }

  bool get hasAnyLoadedData =>
      liveData.overview.hasData ||
      liveData.operations.hasData ||
      liveData.alerts.hasData ||
      liveData.revenueTrends.hasData;

  DashboardState copyWith({
    bool? isLoading,
    bool? isRefreshing,
    bool? isRevalidating,
    bool? isShowingCachedData,
    bool? isServerWakingUp,
    int? activePropertyId,
    bool clearActivePropertyId = false,
    DateTime? lastUpdatedAt,
    String? errorMessage,
    bool clearError = false,
    DashboardLiveData? liveData,
    WorkspaceContext? workspaceContext,
    ApplicationConfiguration? configuration,
    AttendanceInfo? attendance,
    String? greeting,
    String? propertyName,
    String? avatarInitials,
    int? notificationCount,
    String? performanceBannerText,
    int? performancePercentage,
    List<KpiMetric>? kpis,
    int? activeKpiIndex,
    List<QuickActionItem>? quickActions,
    List<QuickActionItem>? heroQuickActions,
    List<QuickActionItem>? gridQuickActions,
    List<ActionNeededItem>? actionNeededItems,
    List<TrafficMetric>? trafficMetrics,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isRevalidating: isRevalidating ?? this.isRevalidating,
      isShowingCachedData: isShowingCachedData ?? this.isShowingCachedData,
      isServerWakingUp: isServerWakingUp ?? this.isServerWakingUp,
      activePropertyId: clearActivePropertyId
          ? null
          : (activePropertyId ?? this.activePropertyId),
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      liveData: liveData ?? this.liveData,
      workspaceContext: workspaceContext ?? this.workspaceContext,
      configuration: configuration ?? this.configuration,
      attendance: attendance ?? this.attendance,
      greeting: greeting ?? this.greeting,
      propertyName: propertyName ?? this.propertyName,
      avatarInitials: avatarInitials ?? this.avatarInitials,
      notificationCount: notificationCount ?? this.notificationCount,
      performanceBannerText:
          performanceBannerText ?? this.performanceBannerText,
      performancePercentage:
          performancePercentage ?? this.performancePercentage,
      kpis: kpis ?? this.kpis,
      activeKpiIndex: activeKpiIndex ?? this.activeKpiIndex,
      quickActions: quickActions ?? this.quickActions,
      heroQuickActions: heroQuickActions ?? this.heroQuickActions,
      gridQuickActions: gridQuickActions ?? this.gridQuickActions,
      actionNeededItems: actionNeededItems ?? this.actionNeededItems,
      trafficMetrics: trafficMetrics ?? this.trafficMetrics,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isRefreshing,
    isRevalidating,
    isShowingCachedData,
    isServerWakingUp,
    activePropertyId,
    lastUpdatedAt,
    errorMessage,
    liveData,
    workspaceContext,
    configuration,
    attendance,
    greeting,
    propertyName,
    avatarInitials,
    notificationCount,
    performanceBannerText,
    performancePercentage,
    kpis,
    activeKpiIndex,
    quickActions,
    heroQuickActions,
    gridQuickActions,
    actionNeededItems,
    trafficMetrics,
  ];
}
