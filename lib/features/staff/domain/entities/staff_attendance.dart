import 'package:equatable/equatable.dart';

/// Represents the backend-confirmed presence state for an attendance record.
///
/// Because `/api/Staff/ListAttendance` currently omits `isPresent` in its
/// response payload, missing values must map to [AttendancePresenceStatus.unknown]
/// rather than assuming [AttendancePresenceStatus.present].
enum AttendancePresenceStatus { present, absent, unknown }

class StaffAttendance extends Equatable {
  final int attendanceId;
  final int staffId;
  final String staffName;
  final String attendanceDate;
  final String remarks;
  final AttendancePresenceStatus status;

  const StaffAttendance({
    this.attendanceId = 0,
    required this.staffId,
    this.staffName = '',
    required this.attendanceDate,
    this.remarks = 'NA',
    AttendancePresenceStatus? status,
    bool? isPresent,
  }) : status =
           status ??
           (isPresent == true
               ? AttendancePresenceStatus.present
               : (isPresent == false
                     ? AttendancePresenceStatus.absent
                     : AttendancePresenceStatus.unknown));

  /// Nullable boolean representation of [status]:
  /// - `true` when explicitly [AttendancePresenceStatus.present]
  /// - `false` when explicitly [AttendancePresenceStatus.absent]
  /// - `null` when [AttendancePresenceStatus.unknown] (missing from backend payload)
  bool? get isPresent {
    switch (status) {
      case AttendancePresenceStatus.present:
        return true;
      case AttendancePresenceStatus.absent:
        return false;
      case AttendancePresenceStatus.unknown:
        return null;
    }
  }

  bool get isConfirmedPresent => status == AttendancePresenceStatus.present;
  bool get isConfirmedAbsent => status == AttendancePresenceStatus.absent;
  bool get isStatusUnknown => status == AttendancePresenceStatus.unknown;

  DateTime? get parsedDate {
    final trimmed = attendanceDate.trim();
    if (trimmed.isEmpty) return null;
    return DateTime.tryParse(trimmed) ??
        DateTime.tryParse(trimmed.replaceAll('/', '-'));
  }

  /// Checks whether this attendance record belongs to [month] (1-12) and [year].
  /// Used for client-side filtering because `/api/Staff/ListAttendance` can return
  /// historical rows outside the requested month/year parameters.
  bool matchesMonthYear(int month, int year) {
    final dt = parsedDate;
    if (dt == null) return false;
    return dt.month == month && dt.year == year;
  }

  @override
  List<Object?> get props => [
    attendanceId,
    staffId,
    staffName,
    attendanceDate,
    remarks,
    status,
  ];
}
