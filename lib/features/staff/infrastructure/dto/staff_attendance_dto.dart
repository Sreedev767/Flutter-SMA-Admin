/// Data Transfer Object for `/api/Staff/ListAttendance`.
///
/// Backend Contract Note:
/// The documented `/api/Staff/ListAttendance` response currently returns only
/// `attendanceId`, `staffId`, `staffName`, `attendanceDate`, and `remarks`
/// without an explicit `isPresent` field. When `isPresent` is absent from the
/// JSON payload, [isPresent] remains `null` (`AttendancePresenceStatus.unknown`)
/// rather than defaulting to `true`.
///
/// Required Backend Enhancement:
/// `/api/Staff/ListAttendance` and `/api/Staff/CheckTodaysAttandance` should
/// include an explicit `"isPresent": 1 | 0` (or boolean `true | false`) field
/// so the client can independently confirm Present vs Absent records.
class StaffAttendanceDto {
  final int attendanceId;
  final int staffId;
  final String staffName;
  final String attendanceDate;
  final String remarks;
  final bool? isPresent;

  StaffAttendanceDto({
    required this.attendanceId,
    required this.staffId,
    required this.staffName,
    required this.attendanceDate,
    required this.remarks,
    required this.isPresent,
  });

  factory StaffAttendanceDto.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic val, [int fallback = 0]) {
      if (val == null) return fallback;
      if (val is int) return val;
      if (val is String) return int.tryParse(val) ?? fallback;
      return fallback;
    }

    bool? parseNullableBool(dynamic val) {
      if (val == null) return null;
      if (val is bool) return val;
      if (val is num) {
        if (val == 1) return true;
        if (val == 0) return false;
        return null;
      }
      if (val is String) {
        final lower = val.toLowerCase().trim();
        if (lower == 'true' ||
            lower == '1' ||
            lower == 'yes' ||
            lower == 'present') {
          return true;
        }
        if (lower == 'false' ||
            lower == '0' ||
            lower == 'no' ||
            lower == 'absent') {
          return false;
        }
      }
      return null;
    }

    return StaffAttendanceDto(
      attendanceId: parseInt(json['attendanceId'] ?? json['AttendanceId']),
      staffId: parseInt(json['staffId'] ?? json['StaffId']),
      staffName:
          json['staffName']?.toString() ?? json['StaffName']?.toString() ?? '',
      attendanceDate:
          json['attendanceDate']?.toString() ??
          json['AttendanceDate']?.toString() ??
          '',
      remarks:
          json['remarks']?.toString() ?? json['Remarks']?.toString() ?? 'NA',
      isPresent: parseNullableBool(
        json['isPresent'] ?? json['IsPresent'] ?? json['isPresentToday'],
      ),
    );
  }
}
