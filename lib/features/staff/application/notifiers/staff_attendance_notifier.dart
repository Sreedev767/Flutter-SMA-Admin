import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/i_staff_repository.dart';
import '../states/staff_attendance_state.dart';

class StaffAttendanceNotifier extends StateNotifier<StaffAttendanceState> {
  final IStaffRepository repository;
  final int propertyId;
  final int staffId;

  StaffAttendanceNotifier({
    required this.repository,
    required this.propertyId,
    required this.staffId,
  }) : super(
         StaffAttendanceState(
           selectedMonth: DateTime.now().month,
           selectedYear: DateTime.now().year,
         ),
       ) {
    if (staffId > 0) {
      loadAttendance();
    }
  }

  Future<void> loadAttendance({int? month, int? year}) async {
    if (staffId <= 0) return;

    final targetMonth = month ?? state.selectedMonth;
    final targetYear = year ?? state.selectedYear;

    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      selectedMonth: targetMonth,
      selectedYear: targetYear,
    );

    try {
      final results = await Future.wait([
        repository.listAttendance(
          propertyId: propertyId,
          staffId: staffId,
          month: targetMonth.toString(),
          year: targetYear.toString(),
        ),
        repository.checkTodaysAttendance(staffId: staffId),
      ]);

      if (!mounted) return;
      final records = results[0] as List;
      final todayStatus = results[1] as String;

      state = state.copyWith(
        isLoading: false,
        records: List.from(records),
        todayStatus: todayStatus,
        successMessage: state.successMessage,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load attendance: ${e.toString()}',
      );
    }
  }

  Future<bool> markAttendance({required bool isPresent}) async {
    if (staffId <= 0) return false;

    state = state.copyWith(
      isMarking: true,
      errorMessage: null,
      successMessage: null,
    );

    try {
      final result = await repository.insertStaffAttendance(
        propertyId: propertyId,
        staffId: staffId,
        isPresent: isPresent,
      );

      if (!mounted) return true;
      state = state.copyWith(
        isMarking: false,
        successMessage: result,
        lastSubmittedIsPresent: isPresent,
      );

      await loadAttendance();
      return true;
    } catch (e) {
      if (!mounted) return false;
      state = state.copyWith(
        isMarking: false,
        errorMessage: 'Failed to mark attendance: ${e.toString()}',
      );
      return false;
    }
  }
}
