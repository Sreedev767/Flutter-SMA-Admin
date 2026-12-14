import 'package:equatable/equatable.dart';
import '../../domain/entities/cleaning_task.dart';
import '../../domain/entities/staff_workload.dart';

class StaffTasksState extends Equatable {
  final bool isLoading;
  final bool isActionInProgress;
  final String? errorMessage;
  final String? successMessage;
  final List<CleaningTask> tasks;
  final List<StaffWorkload> workloads;
  final String searchQuery;
  final String? selectedStatusFilter;

  const StaffTasksState({
    this.isLoading = false,
    this.isActionInProgress = false,
    this.errorMessage,
    this.successMessage,
    this.tasks = const [],
    this.workloads = const [],
    this.searchQuery = '',
    this.selectedStatusFilter,
  });

  List<CleaningTask> get filteredTasks {
    return tasks.where((t) {
      final matchesQuery = searchQuery.isEmpty ||
          t.roomNumber.toLowerCase().contains(searchQuery.toLowerCase()) ||
          t.staffName.toLowerCase().contains(searchQuery.toLowerCase()) ||
          t.status.toLowerCase().contains(searchQuery.toLowerCase()) ||
          t.assignedDate.toLowerCase().contains(searchQuery.toLowerCase());

      final matchesStatus = selectedStatusFilter == null ||
          selectedStatusFilter!.isEmpty ||
          t.status.toLowerCase() == selectedStatusFilter!.toLowerCase();

      return matchesQuery && matchesStatus;
    }).toList();
  }

  StaffTasksState copyWith({
    bool? isLoading,
    bool? isActionInProgress,
    String? errorMessage,
    String? successMessage,
    List<CleaningTask>? tasks,
    List<StaffWorkload>? workloads,
    String? searchQuery,
    String? selectedStatusFilter,
  }) {
    return StaffTasksState(
      isLoading: isLoading ?? this.isLoading,
      isActionInProgress: isActionInProgress ?? this.isActionInProgress,
      errorMessage: errorMessage,
      successMessage: successMessage,
      tasks: tasks ?? this.tasks,
      workloads: workloads ?? this.workloads,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedStatusFilter: selectedStatusFilter ?? this.selectedStatusFilter,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isActionInProgress,
        errorMessage,
        successMessage,
        tasks,
        workloads,
        searchQuery,
        selectedStatusFilter,
      ];
}
