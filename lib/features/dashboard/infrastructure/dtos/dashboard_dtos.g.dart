// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DashboardOverviewDto _$DashboardOverviewDtoFromJson(
  Map<String, dynamic> json,
) => _DashboardOverviewDto(
  totalBeds: (json['totalBeds'] as num?)?.toInt() ?? 0,
  occupiedBeds: (json['occupiedBeds'] as num?)?.toInt() ?? 0,
  vacantBeds: (json['vacantBeds'] as num?)?.toInt() ?? 0,
  noticeBeds: (json['noticeBeds'] as num?)?.toInt() ?? 0,
  occupancyPercentage: (json['occupancyPercentage'] as num?)?.toDouble() ?? 0.0,
  totalRooms: (json['totalRooms'] as num?)?.toInt() ?? 0,
  totalFloors: (json['totalFloors'] as num?)?.toInt() ?? 0,
  activeBookings: (json['activeBookings'] as num?)?.toInt() ?? 0,
  activeGuests: (json['activeGuests'] as num?)?.toInt() ?? 0,
  todayRevenue: (json['todayRevenue'] as num?)?.toDouble() ?? 0.0,
  monthlyRevenue: (json['monthlyRevenue'] as num?)?.toDouble() ?? 0.0,
  pendingDues: (json['pendingDues'] as num?)?.toDouble() ?? 0.0,
  totalExpenses: (json['totalExpenses'] as num?)?.toDouble() ?? 0.0,
  todayCheckIns: (json['todayCheckIns'] as num?)?.toInt() ?? 0,
  todayCheckOuts: (json['todayCheckOuts'] as num?)?.toInt() ?? 0,
  pendingTasks: (json['pendingTasks'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$DashboardOverviewDtoToJson(
  _DashboardOverviewDto instance,
) => <String, dynamic>{
  'totalBeds': instance.totalBeds,
  'occupiedBeds': instance.occupiedBeds,
  'vacantBeds': instance.vacantBeds,
  'noticeBeds': instance.noticeBeds,
  'occupancyPercentage': instance.occupancyPercentage,
  'totalRooms': instance.totalRooms,
  'totalFloors': instance.totalFloors,
  'activeBookings': instance.activeBookings,
  'activeGuests': instance.activeGuests,
  'todayRevenue': instance.todayRevenue,
  'monthlyRevenue': instance.monthlyRevenue,
  'pendingDues': instance.pendingDues,
  'totalExpenses': instance.totalExpenses,
  'todayCheckIns': instance.todayCheckIns,
  'todayCheckOuts': instance.todayCheckOuts,
  'pendingTasks': instance.pendingTasks,
};

_RevenueTrendPointDto _$RevenueTrendPointDtoFromJson(
  Map<String, dynamic> json,
) => _RevenueTrendPointDto(
  label: json['label'] as String? ?? '',
  revenue: (json['revenue'] as num?)?.toDouble() ?? 0.0,
  collected: (json['collected'] as num?)?.toDouble() ?? 0.0,
  expenses: (json['expenses'] as num?)?.toDouble() ?? 0.0,
  pending: (json['pending'] as num?)?.toDouble() ?? 0.0,
);

Map<String, dynamic> _$RevenueTrendPointDtoToJson(
  _RevenueTrendPointDto instance,
) => <String, dynamic>{
  'label': instance.label,
  'revenue': instance.revenue,
  'collected': instance.collected,
  'expenses': instance.expenses,
  'pending': instance.pending,
};

_OccupancyBreakdownItemDto _$OccupancyBreakdownItemDtoFromJson(
  Map<String, dynamic> json,
) => _OccupancyBreakdownItemDto(
  label: json['label'] as String? ?? '',
  total: (json['total'] as num?)?.toInt() ?? 0,
  occupied: (json['occupied'] as num?)?.toInt() ?? 0,
  occupancyPercent: (json['occupancyPercent'] as num?)?.toDouble() ?? 0.0,
);

Map<String, dynamic> _$OccupancyBreakdownItemDtoToJson(
  _OccupancyBreakdownItemDto instance,
) => <String, dynamic>{
  'label': instance.label,
  'total': instance.total,
  'occupied': instance.occupied,
  'occupancyPercent': instance.occupancyPercent,
};

_OccupancyAnalyticsDto _$OccupancyAnalyticsDtoFromJson(
  Map<String, dynamic> json,
) => _OccupancyAnalyticsDto(
  overallOccupancyRate:
      (json['overallOccupancyRate'] as num?)?.toDouble() ?? 0.0,
  totalBeds: (json['totalBeds'] as num?)?.toInt() ?? 0,
  occupiedBeds: (json['occupiedBeds'] as num?)?.toInt() ?? 0,
  vacantBeds: (json['vacantBeds'] as num?)?.toInt() ?? 0,
  noticeBeds: (json['noticeBeds'] as num?)?.toInt() ?? 0,
  maintenanceBeds: (json['maintenanceBeds'] as num?)?.toInt() ?? 0,
  roomTypeBreakdown:
      (json['roomTypeBreakdown'] as List<dynamic>?)
          ?.map(
            (e) =>
                OccupancyBreakdownItemDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <OccupancyBreakdownItemDto>[],
);

Map<String, dynamic> _$OccupancyAnalyticsDtoToJson(
  _OccupancyAnalyticsDto instance,
) => <String, dynamic>{
  'overallOccupancyRate': instance.overallOccupancyRate,
  'totalBeds': instance.totalBeds,
  'occupiedBeds': instance.occupiedBeds,
  'vacantBeds': instance.vacantBeds,
  'noticeBeds': instance.noticeBeds,
  'maintenanceBeds': instance.maintenanceBeds,
  'roomTypeBreakdown': instance.roomTypeBreakdown,
};

_GuestAnalyticsDto _$GuestAnalyticsDtoFromJson(Map<String, dynamic> json) =>
    _GuestAnalyticsDto(
      totalGuests: (json['totalGuests'] as num?)?.toInt() ?? 0,
      newGuestsThisMonth: (json['newGuestsThisMonth'] as num?)?.toInt() ?? 0,
      returningGuests: (json['returningGuests'] as num?)?.toInt() ?? 0,
      averageStayDays: (json['averageStayDays'] as num?)?.toDouble() ?? 0.0,
      noticePeriodGuests: (json['noticePeriodGuests'] as num?)?.toInt() ?? 0,
      upcomingCheckouts: (json['upcomingCheckouts'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$GuestAnalyticsDtoToJson(_GuestAnalyticsDto instance) =>
    <String, dynamic>{
      'totalGuests': instance.totalGuests,
      'newGuestsThisMonth': instance.newGuestsThisMonth,
      'returningGuests': instance.returningGuests,
      'averageStayDays': instance.averageStayDays,
      'noticePeriodGuests': instance.noticePeriodGuests,
      'upcomingCheckouts': instance.upcomingCheckouts,
    };

_DashboardActivityItemDto _$DashboardActivityItemDtoFromJson(
  Map<String, dynamic> json,
) => _DashboardActivityItemDto(
  id: json['id'] as String? ?? '',
  title: json['title'] as String? ?? '',
  subtitle: json['subtitle'] as String? ?? '',
  category: json['category'] as String? ?? 'operation',
  status: json['status'] as String? ?? 'pending',
  timestamp: json['timestamp'] as String? ?? '',
  route: json['route'] as String?,
  bookingId: (json['bookingId'] as num?)?.toInt(),
  roomLabel: json['roomLabel'] as String?,
);

Map<String, dynamic> _$DashboardActivityItemDtoToJson(
  _DashboardActivityItemDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'subtitle': instance.subtitle,
  'category': instance.category,
  'status': instance.status,
  'timestamp': instance.timestamp,
  'route': instance.route,
  'bookingId': instance.bookingId,
  'roomLabel': instance.roomLabel,
};

_DashboardBookingPreviewDto _$DashboardBookingPreviewDtoFromJson(
  Map<String, dynamic> json,
) => _DashboardBookingPreviewDto(
  bookingId: (json['bookingId'] as num?)?.toInt() ?? 0,
  guestName: json['guestName'] as String? ?? '',
  roomNumber: json['roomNumber'] as String? ?? '',
  bedNumber: json['bedNumber'] as String? ?? '',
  status: json['status'] as String? ?? 'Active',
  checkInDate: json['checkInDate'] as String? ?? '',
  checkOutDate: json['checkOutDate'] as String? ?? '',
  dueAmount: (json['dueAmount'] as num?)?.toDouble() ?? 0.0,
);

Map<String, dynamic> _$DashboardBookingPreviewDtoToJson(
  _DashboardBookingPreviewDto instance,
) => <String, dynamic>{
  'bookingId': instance.bookingId,
  'guestName': instance.guestName,
  'roomNumber': instance.roomNumber,
  'bedNumber': instance.bedNumber,
  'status': instance.status,
  'checkInDate': instance.checkInDate,
  'checkOutDate': instance.checkOutDate,
  'dueAmount': instance.dueAmount,
};

_DashboardOperationsDto _$DashboardOperationsDtoFromJson(
  Map<String, dynamic> json,
) => _DashboardOperationsDto(
  todayCheckInsCount: (json['todayCheckInsCount'] as num?)?.toInt() ?? 0,
  todayCheckOutsCount: (json['todayCheckOutsCount'] as num?)?.toInt() ?? 0,
  pendingCleaningTasks: (json['pendingCleaningTasks'] as num?)?.toInt() ?? 0,
  openMaintenanceTickets:
      (json['openMaintenanceTickets'] as num?)?.toInt() ?? 0,
  activities:
      (json['activities'] as List<dynamic>?)
          ?.map(
            (e) => DashboardActivityItemDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <DashboardActivityItemDto>[],
  upcomingBookings:
      (json['upcomingBookings'] as List<dynamic>?)
          ?.map(
            (e) =>
                DashboardBookingPreviewDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <DashboardBookingPreviewDto>[],
);

Map<String, dynamic> _$DashboardOperationsDtoToJson(
  _DashboardOperationsDto instance,
) => <String, dynamic>{
  'todayCheckInsCount': instance.todayCheckInsCount,
  'todayCheckOutsCount': instance.todayCheckOutsCount,
  'pendingCleaningTasks': instance.pendingCleaningTasks,
  'openMaintenanceTickets': instance.openMaintenanceTickets,
  'activities': instance.activities,
  'upcomingBookings': instance.upcomingBookings,
};

_DashboardAlertItemDto _$DashboardAlertItemDtoFromJson(
  Map<String, dynamic> json,
) => _DashboardAlertItemDto(
  id: json['id'] as String? ?? '',
  title: json['title'] as String? ?? '',
  message: json['message'] as String? ?? '',
  severity: json['severity'] as String? ?? 'medium',
  category: json['category'] as String? ?? 'general',
  count: (json['count'] as num?)?.toInt() ?? 0,
  createdAt: json['createdAt'] as String? ?? '',
  route: json['route'] as String?,
);

Map<String, dynamic> _$DashboardAlertItemDtoToJson(
  _DashboardAlertItemDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'message': instance.message,
  'severity': instance.severity,
  'category': instance.category,
  'count': instance.count,
  'createdAt': instance.createdAt,
  'route': instance.route,
};
