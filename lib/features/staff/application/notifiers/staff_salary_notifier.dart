import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../core/adaptive/domain/policies/permission_policy.dart';
import '../../domain/repositories/i_staff_repository.dart';
import '../states/staff_salary_state.dart';

class StaffSalaryNotifier extends StateNotifier<StaffSalaryState> {
  final IStaffRepository repository;
  final int propertyId;
  final int staffId;
  final RoleType activeRole;

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  StaffSalaryNotifier({
    required this.repository,
    required this.propertyId,
    required this.staffId,
    this.activeRole = RoleType.staff,
  }) : super(const StaffSalaryState()) {
    loadSalaries();
  }

  Future<void> loadSalaries({int? month, int? year}) async {
    final m = month ?? state.selectedMonth;
    final y = year ?? state.selectedYear;
    if (staffId <= 0) {
      state = state.copyWith(
        isLoading: false,
        salaries: const [],
        selectedMonth: m,
        selectedYear: y,
        errorMessage:
            'Invalid staff identifier: A valid staffId (> 0) is required to view salary records.',
      );
      return;
    }

    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      selectedMonth: m,
      selectedYear: y,
    );

    try {
      final list = await repository.listStaffSalary(
        propertyId: propertyId,
        staffId: staffId,
        month: m,
        year: y,
      );
      if (!mounted) return;
      state = state.copyWith(isLoading: false, salaries: list);
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load salary list: ${e.toString()}',
      );
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<bool> addSalary({
    required double amount,
    int? month,
    int? year,
    String category = 'StaffSalary',
    String paymentType = 'Expense',
  }) async {
    if (!PermissionPolicy.canManageStaffSalary(activeRole)) {
      state = state.copyWith(
        isAddingSalary: false,
        errorMessage:
            'Unauthorized: Your role (${activeRole.name}) is not permitted to disburse staff salary.',
      );
      return false;
    }

    if (staffId <= 0) {
      state = state.copyWith(
        isAddingSalary: false,
        errorMessage:
            'Invalid staff identifier: A valid staffId (> 0) is required to record salary disbursements.',
      );
      return false;
    }

    if (propertyId <= 0) {
      state = state.copyWith(
        isAddingSalary: false,
        errorMessage:
            'Invalid property identifier: A valid propertyId (> 0) is required to record salary disbursements.',
      );
      return false;
    }

    if (amount.isNaN || amount.isInfinite || amount <= 0) {
      state = state.copyWith(
        isAddingSalary: false,
        errorMessage: 'Please enter a valid salary amount greater than zero.',
      );
      return false;
    }

    final m = month ?? state.selectedMonth;
    final y = year ?? state.selectedYear;

    if (m < 1 || m > 12) {
      state = state.copyWith(
        isAddingSalary: false,
        errorMessage: 'Please select a valid salary month (1–12).',
      );
      return false;
    }

    if (y < 2000 || y > 2100) {
      state = state.copyWith(
        isAddingSalary: false,
        errorMessage: 'Please select a valid salary year.',
      );
      return false;
    }

    final monthName = _monthNames[m - 1];
    final hasDuplicatePaidForPeriod = state.salaries.any((record) {
      final matchesStaff = record.staffId <= 0 || record.staffId == staffId;
      final matchesMonth =
          record.salaryMonth.trim().toLowerCase() == monthName.toLowerCase() ||
          record.salaryMonth.trim() == m.toString() ||
          record.salaryPaidMonth.toLowerCase().contains(
            monthName.toLowerCase(),
          );
      final matchesYear =
          record.salaryYear == y ||
          record.salaryPaidMonth.contains(y.toString());
      final isPaid = record.status.trim().toLowerCase() == 'paid';
      return matchesStaff && matchesMonth && matchesYear && isPaid;
    });

    if (hasDuplicatePaidForPeriod) {
      state = state.copyWith(
        isAddingSalary: false,
        errorMessage:
            'Salary for $monthName $y is already recorded as paid for this employee.',
      );
      return false;
    }

    state = state.copyWith(
      isAddingSalary: true,
      errorMessage: null,
      successMessage: null,
    );

    try {
      final result = await repository.addStaffSalary(
        staffId: staffId,
        propertyId: propertyId,
        amount: amount,
        month: m,
        year: y,
        category: category,
        paymentType: paymentType,
      );
      if (!mounted) return true;
      state = state.copyWith(isAddingSalary: false, successMessage: result);
      await loadSalaries(month: m, year: y);
      return true;
    } catch (e) {
      if (!mounted) return false;
      state = state.copyWith(
        isAddingSalary: false,
        errorMessage: 'Failed to add salary: ${e.toString()}',
      );
      return false;
    }
  }
}
