import 'package:equatable/equatable.dart';
import '../../domain/entities/staff_attendance.dart';

const Object _sentinel = Object();

class StaffAttendanceState extends Equatable {
  final bool isLoading;
  final bool isMarking;
  final String? errorMessage;
  final String? successMessage;
  final List<StaffAttendance> records;
  final String todayStatus;
  final int selectedMonth;
  final int selectedYear;

  /// Tracks the most recent attendance action (`true` = Mark Present, `false` = Mark Absent)
  /// submitted during this session. Kept distinct from [todayConfirmedStatus] so a
  /// submitted request is never confused with backend-confirmed attendance status.
  final bool? lastSubmittedIsPresent;

  const StaffAttendanceState({
    this.isLoading = false,
    this.isMarking = false,
    this.errorMessage,
    this.successMessage,
    this.records = const [],
    this.todayStatus = '',
    required this.selectedMonth,
    required this.selectedYear,
    this.lastSubmittedIsPresent,
  });

  /// Client-side filtered records for [selectedMonth] and [selectedYear],
  /// because `/api/Staff/ListAttendance` returns rows outside the requested month/year.
  List<StaffAttendance> get recordsForSelectedMonth {
    return records
        .where((r) => r.matchesMonthYear(selectedMonth, selectedYear))
        .toList();
  }

  /// Number of distinct logged dates in [selectedMonth]/[selectedYear]
  /// (regardless of whether `isPresent` is Present, Absent, or Unknown).
  int get loggedDaysInSelectedMonth {
    final uniqueDates = <String>{};
    for (final record in recordsForSelectedMonth) {
      if (record.attendanceDate.trim().isNotEmpty) {
        uniqueDates.add(record.attendanceDate.trim());
      }
    }
    return uniqueDates.length;
  }

  /// Total distinct logged dates across all returned records.
  int get totalLoggedDays {
    final uniqueDates = <String>{};
    for (final record in records) {
      if (record.attendanceDate.trim().isNotEmpty) {
        uniqueDates.add(record.attendanceDate.trim());
      }
    }
    return uniqueDates.length;
  }

  /// Number of distinct dates in [selectedMonth]/[selectedYear] where the
  /// backend explicitly confirmed [AttendancePresenceStatus.present].
  int get presentDaysInSelectedMonth {
    final uniqueDates = <String>{};
    for (final record in recordsForSelectedMonth) {
      if (record.isConfirmedPresent &&
          record.attendanceDate.trim().isNotEmpty) {
        uniqueDates.add(record.attendanceDate.trim());
      }
    }
    return uniqueDates.length;
  }

  /// Number of distinct dates in [selectedMonth]/[selectedYear] where the
  /// backend explicitly confirmed [AttendancePresenceStatus.absent].
  int get absentDaysInSelectedMonth {
    final uniqueDates = <String>{};
    for (final record in recordsForSelectedMonth) {
      if (record.isConfirmedAbsent && record.attendanceDate.trim().isNotEmpty) {
        uniqueDates.add(record.attendanceDate.trim());
      }
    }
    return uniqueDates.length;
  }

  /// Total distinct dates across all returned records where the backend
  /// explicitly confirmed [AttendancePresenceStatus.present].
  int get totalPresentDays {
    final uniqueDates = <String>{};
    for (final record in records) {
      if (record.isConfirmedPresent &&
          record.attendanceDate.trim().isNotEmpty) {
        uniqueDates.add(record.attendanceDate.trim());
      }
    }
    return uniqueDates.length;
  }

  /// Today's attendance status as independently confirmed by explicit backend
  /// fields on [records].
  ///
  /// Does NOT infer presence from missing `isPresent` fields ([AttendancePresenceStatus.unknown])
  /// or from ambiguous `CheckTodaysAttandance` message strings.
  AttendancePresenceStatus get todayConfirmedStatus {
    final todayIso = DateTime.now().toIso8601String().substring(0, 10);
    for (final record in records) {
      if (record.attendanceDate.trim().startsWith(todayIso)) {
        if (record.status != AttendancePresenceStatus.unknown) {
          return record.status;
        }
      }
    }
    return AttendancePresenceStatus.unknown;
  }

  /// Only `true` when today's attendance is explicitly confirmed as
  /// [AttendancePresenceStatus.present] by the backend.
  bool get isMarkedPresentToday =>
      todayConfirmedStatus == AttendancePresenceStatus.present;

  StaffAttendanceState copyWith({
    bool? isLoading,
    bool? isMarking,
    String? errorMessage,
    String? successMessage,
    List<StaffAttendance>? records,
    String? todayStatus,
    int? selectedMonth,
    int? selectedYear,
    Object? lastSubmittedIsPresent = _sentinel,
  }) {
    return StaffAttendanceState(
      isLoading: isLoading ?? this.isLoading,
      isMarking: isMarking ?? this.isMarking,
      errorMessage: errorMessage,
      successMessage: successMessage,
      records: records ?? this.records,
      todayStatus: todayStatus ?? this.todayStatus,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      selectedYear: selectedYear ?? this.selectedYear,
      lastSubmittedIsPresent: identical(lastSubmittedIsPresent, _sentinel)
          ? this.lastSubmittedIsPresent
          : lastSubmittedIsPresent as bool?,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isMarking,
    errorMessage,
    successMessage,
    records,
    todayStatus,
    selectedMonth,
    selectedYear,
    lastSubmittedIsPresent,
  ];
}
