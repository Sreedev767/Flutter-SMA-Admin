import 'package:freezed_annotation/freezed_annotation.dart';

part 'dashboard_dtos.freezed.dart';
part 'dashboard_dtos.g.dart';

double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is num) return value.toDouble();
  if (value is String) {
    final cleaned = value.replaceAll(',', '').replaceAll('₹', '').trim();
    return double.tryParse(cleaned) ?? 0.0;
  }
  return 0.0;
}

int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}

String _toStr(dynamic value, [String fallback = '']) {
  if (value == null) return fallback;
  final s = value.toString().trim();
  return s.isEmpty ? fallback : s;
}

dynamic _pick(Map<String, dynamic> map, List<String> keys) {
  for (final k in keys) {
    if (map.containsKey(k) && map[k] != null) return map[k];
  }
  final lowerMap = <String, dynamic>{
    for (final e in map.entries) e.key.toLowerCase(): e.value,
  };
  for (final k in keys) {
    final val = lowerMap[k.toLowerCase()];
    if (val != null) return val;
  }
  return null;
}

/// 1. Overview DTO matching `POST /api/Dashboard/GetDashboardOverview` -> `App_GetDashboardOverview`.
@freezed
abstract class DashboardOverviewDto with _$DashboardOverviewDto {
  const DashboardOverviewDto._();

  const factory DashboardOverviewDto({
    @Default(0) int totalBeds,
    @Default(0) int occupiedBeds,
    @Default(0) int vacantBeds,
    @Default(0) int noticeBeds,
    @Default(0.0) double occupancyPercentage,
    @Default(0) int totalRooms,
    @Default(0) int totalFloors,
    @Default(0) int activeBookings,
    @Default(0) int activeGuests,
    @Default(0.0) double todayRevenue,
    @Default(0.0) double monthlyRevenue,
    @Default(0.0) double pendingDues,
    @Default(0.0) double totalExpenses,
    @Default(0) int todayCheckIns,
    @Default(0) int todayCheckOuts,
    @Default(0) int pendingTasks,
  }) = _DashboardOverviewDto;

  double get computedOccupancyPercent {
    if (occupancyPercentage > 0) {
      return occupancyPercentage.clamp(0.0, 100.0);
    }
    if (totalBeds <= 0) return 0.0;
    return ((occupiedBeds / totalBeds) * 100.0).clamp(0.0, 100.0);
  }

  factory DashboardOverviewDto.fromJson(Map<String, dynamic> json) =>
      _$DashboardOverviewDtoFromJson(json);

  factory DashboardOverviewDto.fromApiMap(Map<String, dynamic> map) {
    final totalBeds = _toInt(
      _pick(map, ['totalBeds', 'TotalBeds', 'bedCount', 'TotalCapacity']),
    );
    final occupiedBeds = _toInt(
      _pick(map, [
        'occupiedBeds',
        'OccupiedBeds',
        'activeBeds',
        'BookedBeds',
        'OccupiedCount',
      ]),
    );
    final noticeBeds = _toInt(
      _pick(map, [
        'noticeBeds',
        'NoticeBeds',
        'noticePeriodBeds',
        'NoticeCount',
        'OnNoticeBeds',
      ]),
    );
    final rawVacant = _pick(map, [
      'vacantBeds',
      'VacantBeds',
      'availableBeds',
      'AvailableBeds',
      'VacantCount',
    ]);
    final vacantBeds = rawVacant != null
        ? _toInt(rawVacant)
        : (totalBeds > occupiedBeds ? totalBeds - occupiedBeds : 0);

    final occPct = _toDouble(
      _pick(map, [
        'occupancyPercentage',
        'OccupancyPercentage',
        'occupancyRate',
        'OccupancyRate',
        'occupancyPercent',
      ]),
    );

    return DashboardOverviewDto(
      totalBeds: totalBeds,
      occupiedBeds: occupiedBeds,
      vacantBeds: vacantBeds,
      noticeBeds: noticeBeds,
      occupancyPercentage: occPct > 0
          ? occPct
          : (totalBeds > 0 ? (occupiedBeds / totalBeds) * 100.0 : 0.0),
      totalRooms: _toInt(_pick(map, ['totalRooms', 'TotalRooms', 'roomCount'])),
      totalFloors: _toInt(
        _pick(map, [
          'totalFloors',
          'TotalFloors',
          'floorCount',
          'FloorCount',
          'floorsCount',
          'FloorsCount',
        ]),
      ),
      activeBookings: _toInt(
        _pick(map, [
          'activeBookings',
          'ActiveBookings',
          'totalBookings',
          'TotalBookings',
        ]),
      ),
      activeGuests: _toInt(
        _pick(map, [
          'activeGuests',
          'ActiveGuests',
          'activeOccupants',
          'TotalOccupants',
          'totalGuests',
        ]),
      ),
      todayRevenue: _toDouble(
        _pick(map, [
          'todayRevenue',
          'TodayRevenue',
          'todayCollection',
          'TodayCollection',
          'todayCollected',
          'CollectedToday',
        ]),
      ),
      monthlyRevenue: _toDouble(
        _pick(map, [
          'monthlyRevenue',
          'MonthlyRevenue',
          'totalRevenue',
          'TotalRevenue',
          'monthRevenue',
        ]),
      ),
      pendingDues: _toDouble(
        _pick(map, [
          'pendingDues',
          'PendingDues',
          'pendingAmount',
          'PendingAmount',
          'outstandingAmount',
          'OutstandingAmount',
          'totalPending',
        ]),
      ),
      totalExpenses: _toDouble(
        _pick(map, [
          'totalExpenses',
          'TotalExpenses',
          'monthlyExpenses',
          'Expenses',
        ]),
      ),
      todayCheckIns: _toInt(
        _pick(map, [
          'todayCheckIns',
          'TodayCheckIns',
          'checkInsToday',
          'ArrivalsToday',
        ]),
      ),
      todayCheckOuts: _toInt(
        _pick(map, [
          'todayCheckOuts',
          'TodayCheckOuts',
          'checkOutsToday',
          'DeparturesToday',
        ]),
      ),
      pendingTasks: _toInt(
        _pick(map, ['pendingTasks', 'PendingTasks', 'openTasks', 'OpenTasks']),
      ),
    );
  }
}

/// 2. Revenue Trend Point DTO matching `POST /api/Dashboard/GetDashboardRevenueTrends`.
@freezed
abstract class RevenueTrendPointDto with _$RevenueTrendPointDto {
  const factory RevenueTrendPointDto({
    @Default('') String label,
    @Default(0.0) double revenue,
    @Default(0.0) double collected,
    @Default(0.0) double expenses,
    @Default(0.0) double pending,
  }) = _RevenueTrendPointDto;

  factory RevenueTrendPointDto.fromJson(Map<String, dynamic> json) =>
      _$RevenueTrendPointDtoFromJson(json);

  factory RevenueTrendPointDto.fromApiMap(Map<String, dynamic> map) {
    final rev = _toDouble(
      _pick(map, [
        'revenue',
        'Revenue',
        'totalRevenue',
        'TotalRevenue',
        'amount',
        'Amount',
        'billedAmount',
      ]),
    );
    final coll = _toDouble(
      _pick(map, [
        'collected',
        'Collected',
        'totalCollected',
        'TotalReceived',
        'received',
        'paidAmount',
      ]),
    );
    return RevenueTrendPointDto(
      label: _toStr(
        _pick(map, [
          'label',
          'Label',
          'period',
          'Period',
          'month',
          'Month',
          'monthName',
          'MonthName',
          'date',
          'Date',
          'day',
        ]),
        'Period',
      ),
      revenue: rev > 0 ? rev : coll,
      collected: coll > 0 ? coll : rev,
      expenses: _toDouble(
        _pick(map, ['expenses', 'Expenses', 'totalExpenses', 'expense']),
      ),
      pending: _toDouble(
        _pick(map, ['pending', 'Pending', 'pendingDues', 'outstanding']),
      ),
    );
  }
}

/// Breakdown row inside `OccupancyAnalyticsDto`.
@freezed
abstract class OccupancyBreakdownItemDto with _$OccupancyBreakdownItemDto {
  const factory OccupancyBreakdownItemDto({
    @Default('') String label,
    @Default(0) int total,
    @Default(0) int occupied,
    @Default(0.0) double occupancyPercent,
  }) = _OccupancyBreakdownItemDto;

  factory OccupancyBreakdownItemDto.fromJson(Map<String, dynamic> json) =>
      _$OccupancyBreakdownItemDtoFromJson(json);

  factory OccupancyBreakdownItemDto.fromApiMap(Map<String, dynamic> map) {
    final total = _toInt(
      _pick(map, ['total', 'Total', 'totalBeds', 'TotalBeds', 'capacity']),
    );
    final occupied = _toInt(
      _pick(map, ['occupied', 'Occupied', 'occupiedBeds', 'OccupiedBeds']),
    );
    final pct = _toDouble(
      _pick(map, [
        'occupancyPercent',
        'OccupancyPercent',
        'occupancyRate',
        'OccupancyRate',
        'percentage',
      ]),
    );
    return OccupancyBreakdownItemDto(
      label: _toStr(
        _pick(map, [
          'label',
          'Label',
          'roomType',
          'RoomType',
          'roomTypeName',
          'floorName',
          'category',
          'name',
        ]),
        'General',
      ),
      total: total,
      occupied: occupied,
      occupancyPercent: pct > 0
          ? pct
          : (total > 0 ? (occupied / total) * 100.0 : 0.0),
    );
  }
}

/// 3. Occupancy Analytics DTO matching `POST /api/Dashboard/GetDashboardOccupancyAnalytics`.
@freezed
abstract class OccupancyAnalyticsDto with _$OccupancyAnalyticsDto {
  const factory OccupancyAnalyticsDto({
    @Default(0.0) double overallOccupancyRate,
    @Default(0) int totalBeds,
    @Default(0) int occupiedBeds,
    @Default(0) int vacantBeds,
    @Default(0) int noticeBeds,
    @Default(0) int maintenanceBeds,
    @Default(<OccupancyBreakdownItemDto>[])
    List<OccupancyBreakdownItemDto> roomTypeBreakdown,
  }) = _OccupancyAnalyticsDto;

  factory OccupancyAnalyticsDto.fromJson(Map<String, dynamic> json) =>
      _$OccupancyAnalyticsDtoFromJson(json);

  factory OccupancyAnalyticsDto.fromApiMap(Map<String, dynamic> map) {
    final rawBreakdown = _pick(map, [
      'roomTypeBreakdown',
      'RoomTypeBreakdown',
      'breakdown',
      'Breakdown',
      'byRoomType',
      'floors',
    ]);
    final breakdown = <OccupancyBreakdownItemDto>[];
    if (rawBreakdown is List) {
      for (final item in rawBreakdown) {
        if (item is Map) {
          breakdown.add(
            OccupancyBreakdownItemDto.fromApiMap(
              Map<String, dynamic>.from(item),
            ),
          );
        }
      }
    }

    final totalBeds = _toInt(_pick(map, ['totalBeds', 'TotalBeds']));
    final occupiedBeds = _toInt(_pick(map, ['occupiedBeds', 'OccupiedBeds']));
    final rate = _toDouble(
      _pick(map, [
        'overallOccupancyRate',
        'OverallOccupancyRate',
        'occupancyRate',
        'OccupancyRate',
        'occupancyPercentage',
      ]),
    );

    return OccupancyAnalyticsDto(
      overallOccupancyRate: rate > 0
          ? rate
          : (totalBeds > 0 ? (occupiedBeds / totalBeds) * 100.0 : 0.0),
      totalBeds: totalBeds,
      occupiedBeds: occupiedBeds,
      vacantBeds: _toInt(
        _pick(map, ['vacantBeds', 'VacantBeds', 'availableBeds']),
      ),
      noticeBeds: _toInt(_pick(map, ['noticeBeds', 'NoticeBeds'])),
      maintenanceBeds: _toInt(
        _pick(map, ['maintenanceBeds', 'MaintenanceBeds', 'blockedBeds']),
      ),
      roomTypeBreakdown: breakdown,
    );
  }
}

/// 4. Guest Analytics DTO matching `POST /api/Dashboard/GetDashboardGuestAnalytics`.
@freezed
abstract class GuestAnalyticsDto with _$GuestAnalyticsDto {
  const factory GuestAnalyticsDto({
    @Default(0) int totalGuests,
    @Default(0) int newGuestsThisMonth,
    @Default(0) int returningGuests,
    @Default(0.0) double averageStayDays,
    @Default(0) int noticePeriodGuests,
    @Default(0) int upcomingCheckouts,
  }) = _GuestAnalyticsDto;

  factory GuestAnalyticsDto.fromJson(Map<String, dynamic> json) =>
      _$GuestAnalyticsDtoFromJson(json);

  factory GuestAnalyticsDto.fromApiMap(Map<String, dynamic> map) {
    return GuestAnalyticsDto(
      totalGuests: _toInt(
        _pick(map, [
          'totalGuests',
          'TotalGuests',
          'activeGuests',
          'ActiveGuests',
          'totalOccupants',
        ]),
      ),
      newGuestsThisMonth: _toInt(
        _pick(map, [
          'newGuestsThisMonth',
          'NewGuestsThisMonth',
          'newGuests',
          'NewGuests',
          'newAdmissions',
        ]),
      ),
      returningGuests: _toInt(
        _pick(map, [
          'returningGuests',
          'ReturningGuests',
          'repeatGuests',
          'RepeatGuests',
        ]),
      ),
      averageStayDays: _toDouble(
        _pick(map, [
          'averageStayDays',
          'AverageStayDays',
          'avgStayDays',
          'AvgStayDuration',
        ]),
      ),
      noticePeriodGuests: _toInt(
        _pick(map, [
          'noticePeriodGuests',
          'NoticePeriodGuests',
          'onNotice',
          'noticeCount',
        ]),
      ),
      upcomingCheckouts: _toInt(
        _pick(map, [
          'upcomingCheckouts',
          'UpcomingCheckouts',
          'scheduledCheckouts',
        ]),
      ),
    );
  }
}

/// Single live operational feed row inside `DashboardOperationsDto`.
@freezed
abstract class DashboardActivityItemDto with _$DashboardActivityItemDto {
  const factory DashboardActivityItemDto({
    @Default('') String id,
    @Default('') String title,
    @Default('') String subtitle,
    @Default('operation') String category,
    @Default('pending') String status,
    @Default('') String timestamp,
    String? route,
    int? bookingId,
    String? roomLabel,
  }) = _DashboardActivityItemDto;

  factory DashboardActivityItemDto.fromJson(Map<String, dynamic> json) =>
      _$DashboardActivityItemDtoFromJson(json);

  factory DashboardActivityItemDto.fromApiMap(Map<String, dynamic> map) {
    final category = _toStr(
      _pick(map, ['category', 'Category', 'type', 'Type', 'eventType']),
      'operation',
    );
    final status = _toStr(
      _pick(map, ['status', 'Status', 'bookingStatus', 'taskStatus']),
      'pending',
    );
    final guestName = _toStr(
      _pick(map, ['guestName', 'GuestName', 'occupantName', 'fullName']),
    );
    final roomLabel = _toStr(
      _pick(map, ['roomLabel', 'roomNumber', 'RoomNumber', 'roomName']),
    );
    final rawTitle = _toStr(
      _pick(map, ['title', 'Title', 'taskTitle', 'activityTitle']),
    );

    final resolvedTitle = rawTitle.isNotEmpty
        ? rawTitle
        : (guestName.isNotEmpty
              ? '$guestName${roomLabel.isNotEmpty ? ' • Room $roomLabel' : ''}'
              : 'Operational Update');

    final rawSubtitle = _toStr(
      _pick(map, ['subtitle', 'Subtitle', 'description', 'Description', 'note']),
    );
    final resolvedSubtitle = rawSubtitle.isNotEmpty
        ? rawSubtitle
        : '${category.toUpperCase()} • $status';

    return DashboardActivityItemDto(
      id: _toStr(
        _pick(map, ['id', 'Id', 'taskId', 'bookingId', 'activityId']),
        '${resolvedTitle.hashCode}',
      ),
      title: resolvedTitle,
      subtitle: resolvedSubtitle,
      category: category,
      status: status,
      timestamp: _toStr(
        _pick(map, [
          'timestamp',
          'Timestamp',
          'time',
          'scheduledAt',
          'createdAt',
          'checkInDate',
        ]),
      ),
      route: _pick(map, ['route', 'Route'])?.toString(),
      bookingId: _pick(map, ['bookingId', 'BookingId']) != null
          ? _toInt(_pick(map, ['bookingId', 'BookingId']))
          : null,
      roomLabel: roomLabel.isEmpty ? null : roomLabel,
    );
  }
}

/// Booking preview card inside `DashboardOperationsDto`.
@freezed
abstract class DashboardBookingPreviewDto with _$DashboardBookingPreviewDto {
  const factory DashboardBookingPreviewDto({
    @Default(0) int bookingId,
    @Default('') String guestName,
    @Default('') String roomNumber,
    @Default('') String bedNumber,
    @Default('Active') String status,
    @Default('') String checkInDate,
    @Default('') String checkOutDate,
    @Default(0.0) double dueAmount,
  }) = _DashboardBookingPreviewDto;

  factory DashboardBookingPreviewDto.fromJson(Map<String, dynamic> json) =>
      _$DashboardBookingPreviewDtoFromJson(json);

  factory DashboardBookingPreviewDto.fromApiMap(Map<String, dynamic> map) {
    return DashboardBookingPreviewDto(
      bookingId: _toInt(_pick(map, ['bookingId', 'BookingId', 'id', 'Id'])),
      guestName: _toStr(
        _pick(map, [
          'guestName',
          'GuestName',
          'occupantName',
          'OccupantName',
          'fullName',
          'FullName',
          'name',
        ]),
        'Resident',
      ),
      roomNumber: _toStr(
        _pick(map, ['roomNumber', 'RoomNumber', 'roomName', 'RoomName']),
      ),
      bedNumber: _toStr(
        _pick(map, ['bedNumber', 'BedNumber', 'bedName', 'BedName']),
      ),
      status: _toStr(
        _pick(map, ['status', 'Status', 'bookingStatus', 'BookingStatus']),
        'Active',
      ),
      checkInDate: _toStr(
        _pick(map, ['checkInDate', 'CheckInDate', 'checkIn', 'startDate']),
      ),
      checkOutDate: _toStr(
        _pick(map, ['checkOutDate', 'CheckOutDate', 'checkOut', 'endDate']),
      ),
      dueAmount: _toDouble(
        _pick(map, [
          'dueAmount',
          'DueAmount',
          'pendingAmount',
          'balanceAmount',
          'outstanding',
        ]),
      ),
    );
  }
}

/// 5. Operations DTO matching `POST /api/Dashboard/GetDashboardOperations`.
@freezed
abstract class DashboardOperationsDto with _$DashboardOperationsDto {
  const factory DashboardOperationsDto({
    @Default(0) int todayCheckInsCount,
    @Default(0) int todayCheckOutsCount,
    @Default(0) int pendingCleaningTasks,
    @Default(0) int openMaintenanceTickets,
    @Default(<DashboardActivityItemDto>[])
    List<DashboardActivityItemDto> activities,
    @Default(<DashboardBookingPreviewDto>[])
    List<DashboardBookingPreviewDto> upcomingBookings,
  }) = _DashboardOperationsDto;

  factory DashboardOperationsDto.fromJson(Map<String, dynamic> json) =>
      _$DashboardOperationsDtoFromJson(json);

  factory DashboardOperationsDto.fromApiMap(Map<String, dynamic> map) {
    final activities = <DashboardActivityItemDto>[];
    final rawActivities = _pick(map, [
      'activities',
      'Activities',
      'todayActivities',
      'recentActivities',
      'tasks',
      'operations',
    ]);
    if (rawActivities is List) {
      for (final item in rawActivities) {
        if (item is Map) {
          activities.add(
            DashboardActivityItemDto.fromApiMap(
              Map<String, dynamic>.from(item),
            ),
          );
        }
      }
    }

    final bookings = <DashboardBookingPreviewDto>[];
    final rawBookings = _pick(map, [
      'upcomingBookings',
      'UpcomingBookings',
      'activeBookings',
      'ActiveBookings',
      'todayCheckIns',
      'checkIns',
      'bookings',
    ]);
    if (rawBookings is List) {
      for (final item in rawBookings) {
        if (item is Map) {
          bookings.add(
            DashboardBookingPreviewDto.fromApiMap(
              Map<String, dynamic>.from(item),
            ),
          );
        }
      }
    }

    return DashboardOperationsDto(
      todayCheckInsCount: _toInt(
        _pick(map, [
          'todayCheckInsCount',
          'TodayCheckInsCount',
          'checkInsToday',
          'todayCheckIns',
          'arrivalsCount',
        ]),
      ),
      todayCheckOutsCount: _toInt(
        _pick(map, [
          'todayCheckOutsCount',
          'TodayCheckOutsCount',
          'checkOutsToday',
          'todayCheckOuts',
          'departuresCount',
        ]),
      ),
      pendingCleaningTasks: _toInt(
        _pick(map, [
          'pendingCleaningTasks',
          'PendingCleaningTasks',
          'cleaningTasks',
          'pendingTasks',
        ]),
      ),
      openMaintenanceTickets: _toInt(
        _pick(map, [
          'openMaintenanceTickets',
          'OpenMaintenanceTickets',
          'maintenanceTickets',
          'openTickets',
        ]),
      ),
      activities: activities,
      upcomingBookings: bookings,
    );
  }
}

/// 6. Alerts DTO matching `POST /api/Dashboard/GetDashboardAlerts`.
@freezed
abstract class DashboardAlertItemDto with _$DashboardAlertItemDto {
  const factory DashboardAlertItemDto({
    @Default('') String id,
    @Default('') String title,
    @Default('') String message,
    @Default('medium') String severity,
    @Default('general') String category,
    @Default(0) int count,
    @Default('') String createdAt,
    String? route,
  }) = _DashboardAlertItemDto;

  factory DashboardAlertItemDto.fromJson(Map<String, dynamic> json) =>
      _$DashboardAlertItemDtoFromJson(json);

  factory DashboardAlertItemDto.fromApiMap(Map<String, dynamic> map) {
    final category = _toStr(
      _pick(map, ['category', 'Category', 'alertType', 'AlertType', 'type']),
      'general',
    );
    return DashboardAlertItemDto(
      id: _toStr(
        _pick(map, ['id', 'Id', 'alertId', 'AlertId']),
        '${category}_${map.hashCode}',
      ),
      title: _toStr(
        _pick(map, ['title', 'Title', 'alertTitle', 'AlertTitle', 'heading']),
        'Property Alert',
      ),
      message: _toStr(
        _pick(map, [
          'message',
          'Message',
          'description',
          'Description',
          'details',
          'subtitle',
        ]),
      ),
      severity: _toStr(
        _pick(map, ['severity', 'Severity', 'priority', 'Priority', 'level']),
        'medium',
      ).toLowerCase(),
      category: category.toLowerCase(),
      count: _toInt(_pick(map, ['count', 'Count', 'itemCount', 'totalCount'])),
      createdAt: _toStr(
        _pick(map, ['createdAt', 'CreatedAt', 'timestamp', 'date']),
      ),
      route: _pick(map, ['route', 'Route'])?.toString(),
    );
  }
}
