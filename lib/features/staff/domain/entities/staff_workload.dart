import 'package:equatable/equatable.dart';

class StaffWorkload extends Equatable {
  final int? cleaningId;
  final int staffId;
  final String fullName;
  final String mobile;
  final int pendingTasks;

  const StaffWorkload({
    this.cleaningId,
    required this.staffId,
    required this.fullName,
    this.mobile = '',
    this.pendingTasks = 0,
  });

  @override
  List<Object?> get props => [
        cleaningId,
        staffId,
        fullName,
        mobile,
        pendingTasks,
      ];
}
