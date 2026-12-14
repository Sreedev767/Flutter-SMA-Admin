import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/staff_member.dart';
import '../../domain/repositories/i_staff_repository.dart';
import '../states/staff_directory_state.dart';

class StaffDirectoryNotifier extends StateNotifier<StaffDirectoryState> {
  final IStaffRepository repository;
  final int propertyId;
  final Map<int, StaffMember> _knownDetailsByStaffId = {};

  StaffDirectoryNotifier({required this.repository, required this.propertyId})
    : super(const StaffDirectoryState()) {
    loadStaff();
  }

  /// Caches known staff fields (such as `email`, `joiningDate`, `staffDeptId`)
  /// submitted during session updates so they are not lost when `/api/Staff/GetStaff`
  /// omits those fields.
  void cacheKnownStaffDetails(StaffMember member) {
    if (member.staffId > 0) {
      _knownDetailsByStaffId[member.staffId] = member;
    }
  }

  Future<void> loadStaff() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final list = await repository.getStaff(
        propertyId: propertyId,
        staffId: 0,
      );
      if (!mounted) return;
      final merged = list.map((member) {
        final cached = _knownDetailsByStaffId[member.staffId];
        if (cached == null) return member;
        return member.copyWith(
          email: member.email.isNotEmpty ? member.email : cached.email,
          joiningDate: member.joiningDate.isNotEmpty
              ? member.joiningDate
              : cached.joiningDate,
          staffDeptId: member.staffDeptId > 0
              ? member.staffDeptId
              : cached.staffDeptId,
        );
      }).toList();

      state = state.copyWith(isLoading: false, staffMembers: merged);
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load staff directory: ${e.toString()}',
      );
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setRoleFilter(String? role) {
    state = state.copyWith(selectedRoleFilter: role);
  }
}
