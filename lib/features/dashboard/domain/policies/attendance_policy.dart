import '../entities/attendance_info.dart';

class AttendancePolicy {
  const AttendancePolicy();

  bool canCheckIn(AttendanceInfo attendance) {
    return attendance.status == AttendanceStatus.notCheckedIn;
  }

  bool canCheckOut(AttendanceInfo attendance) {
    return attendance.status == AttendanceStatus.checkedIn;
  }

  AttendanceInfo processCheckIn(AttendanceInfo attendance, DateTime checkInTime) {
    if (!canCheckIn(attendance)) return attendance;
    return attendance.copyWith(
      status: AttendanceStatus.checkedIn,
      checkInTime: checkInTime,
    );
  }

  AttendanceInfo processCheckOut(AttendanceInfo attendance, DateTime checkOutTime) {
    if (!canCheckOut(attendance)) return attendance;
    return attendance.copyWith(
      status: AttendanceStatus.completed,
      checkOutTime: checkOutTime,
    );
  }

  Duration computeWorkingHours(AttendanceInfo attendance, DateTime currentTime) {
    if (attendance.checkInTime == null) return Duration.zero;
    final endTime = attendance.checkOutTime ?? currentTime;
    if (endTime.isBefore(attendance.checkInTime!)) return Duration.zero;
    return endTime.difference(attendance.checkInTime!);
  }

  String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '${hours}h ${minutes}m';
  }
}
