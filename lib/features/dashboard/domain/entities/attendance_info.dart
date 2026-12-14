import 'package:equatable/equatable.dart';

enum AttendanceStatus {
  notCheckedIn,
  checkedIn,
  checkedOut,
  completed;
}

class AttendanceInfo extends Equatable {
  final AttendanceStatus status;
  final String shiftName;
  final String shiftTimeRange;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;

  const AttendanceInfo({
    required this.status,
    required this.shiftName,
    required this.shiftTimeRange,
    this.checkInTime,
    this.checkOutTime,
  });

  factory AttendanceInfo.initial() {
    return const AttendanceInfo(
      status: AttendanceStatus.notCheckedIn,
      shiftName: 'Morning Shift',
      shiftTimeRange: '09:00 AM - 05:00 PM',
      checkInTime: null,
      checkOutTime: null,
    );
  }

  AttendanceInfo copyWith({
    AttendanceStatus? status,
    String? shiftName,
    String? shiftTimeRange,
    DateTime? checkInTime,
    DateTime? checkOutTime,
  }) {
    return AttendanceInfo(
      status: status ?? this.status,
      shiftName: shiftName ?? this.shiftName,
      shiftTimeRange: shiftTimeRange ?? this.shiftTimeRange,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
    );
  }

  @override
  List<Object?> get props => [
        status,
        shiftName,
        shiftTimeRange,
        checkInTime,
        checkOutTime,
      ];
}
