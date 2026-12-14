import 'package:equatable/equatable.dart';
import '../../domain/entities/staff_salary.dart';

class StaffSalaryState extends Equatable {
  final bool isLoading;
  final bool isAddingSalary;
  final String? errorMessage;
  final String? successMessage;
  final List<StaffSalary> salaries;
  final int selectedMonth;
  final int selectedYear;
  final String searchQuery;

  const StaffSalaryState({
    this.isLoading = false,
    this.isAddingSalary = false,
    this.errorMessage,
    this.successMessage,
    this.salaries = const [],
    this.selectedMonth = 8,
    this.selectedYear = 2026,
    this.searchQuery = '',
  });

  List<StaffSalary> get filteredSalaries {
    return salaries.where((s) {
      if (searchQuery.isEmpty) return true;
      final q = searchQuery.toLowerCase();
      return s.staffName.toLowerCase().contains(q) ||
          s.amount.toString().contains(q) ||
          s.status.toLowerCase().contains(q) ||
          s.salaryMonth.toLowerCase().contains(q);
    }).toList();
  }

  StaffSalaryState copyWith({
    bool? isLoading,
    bool? isAddingSalary,
    String? errorMessage,
    String? successMessage,
    List<StaffSalary>? salaries,
    int? selectedMonth,
    int? selectedYear,
    String? searchQuery,
  }) {
    return StaffSalaryState(
      isLoading: isLoading ?? this.isLoading,
      isAddingSalary: isAddingSalary ?? this.isAddingSalary,
      errorMessage: errorMessage,
      successMessage: successMessage,
      salaries: salaries ?? this.salaries,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      selectedYear: selectedYear ?? this.selectedYear,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isAddingSalary,
        errorMessage,
        successMessage,
        salaries,
        selectedMonth,
        selectedYear,
        searchQuery,
      ];
}
