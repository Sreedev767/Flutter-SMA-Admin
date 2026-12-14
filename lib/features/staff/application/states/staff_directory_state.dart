import 'package:equatable/equatable.dart';
import '../../domain/entities/staff_member.dart';

class StaffDirectoryState extends Equatable {
  final bool isLoading;
  final String? errorMessage;
  final List<StaffMember> staffMembers;
  final String searchQuery;
  final String? selectedRoleFilter;

  const StaffDirectoryState({
    this.isLoading = false,
    this.errorMessage,
    this.staffMembers = const [],
    this.searchQuery = '',
    this.selectedRoleFilter,
  });

  List<StaffMember> get filteredStaffMembers {
    return staffMembers.where((staff) {
      final matchesQuery = searchQuery.isEmpty ||
          staff.fullName.toLowerCase().contains(searchQuery.toLowerCase()) ||
          staff.mobile.contains(searchQuery) ||
          staff.email.toLowerCase().contains(searchQuery.toLowerCase()) ||
          staff.role.toLowerCase().contains(searchQuery.toLowerCase());

      final matchesRole = selectedRoleFilter == null ||
          selectedRoleFilter!.isEmpty ||
          staff.role.toLowerCase() == selectedRoleFilter!.toLowerCase();

      return matchesQuery && matchesRole;
    }).toList();
  }

  StaffDirectoryState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<StaffMember>? staffMembers,
    String? searchQuery,
    String? selectedRoleFilter,
  }) {
    return StaffDirectoryState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      staffMembers: staffMembers ?? this.staffMembers,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedRoleFilter: selectedRoleFilter ?? this.selectedRoleFilter,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        errorMessage,
        staffMembers,
        searchQuery,
        selectedRoleFilter,
      ];
}
