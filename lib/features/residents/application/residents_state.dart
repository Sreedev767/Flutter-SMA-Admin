import 'package:equatable/equatable.dart';

import '../infrastructure/dtos/resident_dtos.dart';

class ResidentActionOutcome {
  final bool isSuccess;
  final String? message;
  final String? errorMessage;

  const ResidentActionOutcome._({
    required this.isSuccess,
    this.message,
    this.errorMessage,
  });

  const ResidentActionOutcome.success([String? message])
    : this._(isSuccess: true, message: message);

  const ResidentActionOutcome.failure(String errorMessage)
    : this._(isSuccess: false, errorMessage: errorMessage);
}

class ResidentsState extends Equatable {
  final int activePropertyId;
  final List<ResidentItemDto> residents;
  final List<ActiveLeaveDto> activeLeaves;
  final ResidentFilter selectedFilter;
  final String searchQuery;
  final bool isLoading;
  final bool isSubmitting;
  final bool hasLoaded;
  final String? errorMessage;

  const ResidentsState({
    this.activePropertyId = 0,
    this.residents = const [],
    this.activeLeaves = const [],
    this.selectedFilter = ResidentFilter.all,
    this.searchQuery = '',
    this.isLoading = false,
    this.isSubmitting = false,
    this.hasLoaded = false,
    this.errorMessage,
  });

  int get totalCount => residents.length;

  int get dueCount => residents.where((r) => r.hasRentDue).length;

  int get onLeaveCount => residents.where((r) => r.isOnLeave).length;

  int get paidCount => residents.where((r) => !r.hasRentDue).length;

  double get totalPendingAmount =>
      residents.fold<double>(0.0, (sum, r) => sum + r.pendingFee);

  int countForFilter(ResidentFilter filter) => switch (filter) {
    ResidentFilter.all => totalCount,
    ResidentFilter.rentDue => dueCount,
    ResidentFilter.onLeave => onLeaveCount,
    ResidentFilter.paid => paidCount,
  };

  List<ResidentItemDto> get filteredResidents {
    final query = searchQuery.trim().toLowerCase();
    return residents.where((resident) {
      final matchesFilter = switch (selectedFilter) {
        ResidentFilter.all => true,
        ResidentFilter.rentDue => resident.hasRentDue,
        ResidentFilter.onLeave => resident.isOnLeave,
        ResidentFilter.paid => !resident.hasRentDue,
      };
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;
      return resident.fullName.toLowerCase().contains(query) ||
          resident.mobile.toLowerCase().contains(query) ||
          resident.roomNumber.toLowerCase().contains(query) ||
          resident.bedNumber.toLowerCase().contains(query) ||
          (resident.profession?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  ResidentsState copyWith({
    int? activePropertyId,
    List<ResidentItemDto>? residents,
    List<ActiveLeaveDto>? activeLeaves,
    ResidentFilter? selectedFilter,
    String? searchQuery,
    bool? isLoading,
    bool? isSubmitting,
    bool? hasLoaded,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ResidentsState(
      activePropertyId: activePropertyId ?? this.activePropertyId,
      residents: residents ?? this.residents,
      activeLeaves: activeLeaves ?? this.activeLeaves,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    activePropertyId,
    residents,
    activeLeaves,
    selectedFilter,
    searchQuery,
    isLoading,
    isSubmitting,
    hasLoaded,
    errorMessage,
  ];
}
