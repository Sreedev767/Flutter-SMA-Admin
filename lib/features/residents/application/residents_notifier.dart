import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/permissions/permissions_provider.dart';
import '../../authentication/application/auth_notifier.dart';
import '../domain/exceptions/residents_exceptions.dart';
import '../domain/repositories/i_residents_repository.dart';
import '../infrastructure/datasources/residents_remote_data_source.dart';
import '../infrastructure/dtos/resident_dtos.dart';
import '../infrastructure/repositories/residents_repository_impl.dart';
import 'residents_state.dart';

final residentsRemoteDataSourceProvider = Provider<IResidentsRemoteDataSource>((
  ref,
) {
  final dio = ref.watch(dioProvider);
  return ResidentsRemoteDataSource(dio: dio);
});

final residentsRepositoryProvider = Provider<IResidentsRepository>((ref) {
  final remote = ref.watch(residentsRemoteDataSourceProvider);
  return ResidentsRepositoryImpl(remoteDataSource: remote);
});

class ResidentsNotifier extends StateNotifier<ResidentsState> {
  final IResidentsRepository repository;
  int _loadSequence = 0;

  ResidentsNotifier({required this.repository}) : super(const ResidentsState());

  Future<void> loadResidents({
    required int propertyId,
    bool isRefresh = false,
  }) async {
    if (propertyId <= 0) {
      state = const ResidentsState(hasLoaded: true);
      return;
    }

    final seq = ++_loadSequence;
    state = state.copyWith(
      activePropertyId: propertyId,
      isLoading: !isRefresh || !state.hasLoaded,
      clearError: true,
    );

    try {
      final residentsFuture = repository.getResidents(propertyId: propertyId);
      final leavesFuture = repository
          .getActiveLeaves(propertyId: propertyId)
          .catchError((_) => const <ActiveLeaveDto>[]);

      final results = await Future.wait<Object>([
        residentsFuture,
        leavesFuture,
      ]);

      if (!mounted || seq != _loadSequence) return;

      final rawResidents = results[0] as List<ResidentItemDto>;
      final activeLeaves = results[1] as List<ActiveLeaveDto>;
      final merged = mergeResidentsWithActiveLeaves(rawResidents, activeLeaves);

      state = state.copyWith(
        activePropertyId: propertyId,
        residents: merged,
        activeLeaves: activeLeaves,
        isLoading: false,
        hasLoaded: true,
        clearError: true,
      );
    } catch (e) {
      if (!mounted || seq != _loadSequence) return;
      state = state.copyWith(
        isLoading: false,
        hasLoaded: true,
        errorMessage: extractResidentError(e),
      );
    }
  }

  void selectFilter(ResidentFilter filter) {
    state = state.copyWith(selectedFilter: filter);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<ResidentActionOutcome> admitResident(
    CreateResidentPayload payload,
  ) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final msg = await repository.admitResident(payload);
      if (!mounted) return ResidentActionOutcome.success(msg);
      state = state.copyWith(isSubmitting: false);
      await loadResidents(propertyId: payload.propertyId, isRefresh: true);
      return ResidentActionOutcome.success(msg);
    } catch (e) {
      if (mounted) {
        state = state.copyWith(isSubmitting: false);
      }
      return ResidentActionOutcome.failure(extractResidentError(e));
    }
  }

  Future<ResidentActionOutcome> markFeeAsPaid(
    MarkFeePaidPayload payload,
  ) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final msg = await repository.markFeeAsPaid(payload);
      if (!mounted) return ResidentActionOutcome.success(msg);
      state = state.copyWith(isSubmitting: false);
      await loadResidents(propertyId: payload.propertyId, isRefresh: true);
      return ResidentActionOutcome.success(msg);
    } catch (e) {
      if (mounted) {
        state = state.copyWith(isSubmitting: false);
      }
      return ResidentActionOutcome.failure(extractResidentError(e));
    }
  }

  Future<ResidentActionOutcome> sendFeeReminder({
    required int propertyId,
    required int occupantId,
    double? dueAmount,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final msg = await repository.sendFeeReminder(
        propertyId: propertyId,
        occupantId: occupantId,
        dueAmount: dueAmount,
      );
      if (!mounted) return ResidentActionOutcome.success(msg);
      state = state.copyWith(isSubmitting: false);
      return ResidentActionOutcome.success(msg);
    } catch (e) {
      if (mounted) {
        state = state.copyWith(isSubmitting: false);
      }
      return ResidentActionOutcome.failure(extractResidentError(e));
    }
  }

  Future<ResidentActionOutcome> sendWhatsAppReminder({
    required String mobile,
    required String message,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      await repository.sendWhatsAppReminder(mobile: mobile, message: message);
      if (!mounted) {
        return const ResidentActionOutcome.success(
          'WhatsApp rent reminder dispatched.',
        );
      }
      state = state.copyWith(isSubmitting: false);
      return const ResidentActionOutcome.success(
        'WhatsApp rent reminder dispatched.',
      );
    } catch (e) {
      if (mounted) {
        state = state.copyWith(isSubmitting: false);
      }
      return ResidentActionOutcome.failure(extractResidentError(e));
    }
  }

  Future<ResidentActionOutcome> createLeaveRequest(
    LeaveRequestPayload payload,
  ) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final msg = await repository.createLeaveRequest(payload);
      if (!mounted) return ResidentActionOutcome.success(msg);
      state = state.copyWith(isSubmitting: false);
      await loadResidents(propertyId: payload.propertyId, isRefresh: true);
      return ResidentActionOutcome.success(msg);
    } catch (e) {
      if (mounted) {
        state = state.copyWith(isSubmitting: false);
      }
      return ResidentActionOutcome.failure(extractResidentError(e));
    }
  }

  Future<ResidentActionOutcome> markLeaveReturn({
    required int propertyId,
    required int occupantId,
    int? leaveId,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final msg = await repository.markLeaveReturn(
        propertyId: propertyId,
        occupantId: occupantId,
        leaveId: leaveId,
      );
      if (!mounted) return ResidentActionOutcome.success(msg);
      state = state.copyWith(isSubmitting: false);
      await loadResidents(propertyId: propertyId, isRefresh: true);
      return ResidentActionOutcome.success(msg);
    } catch (e) {
      if (mounted) {
        state = state.copyWith(isSubmitting: false);
      }
      return ResidentActionOutcome.failure(extractResidentError(e));
    }
  }

  Future<ResidentActionOutcome> checkoutResident(
    CheckoutResidentPayload payload,
  ) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final msg = await repository.checkoutResident(payload);
      if (!mounted) return ResidentActionOutcome.success(msg);
      state = state.copyWith(isSubmitting: false);
      await loadResidents(propertyId: payload.propertyId, isRefresh: true);
      return ResidentActionOutcome.success(msg);
    } catch (e) {
      if (mounted) {
        state = state.copyWith(isSubmitting: false);
      }
      return ResidentActionOutcome.failure(extractResidentError(e));
    }
  }
}

final residentsNotifierProvider =
    StateNotifierProvider<ResidentsNotifier, ResidentsState>((ref) {
      final repo = ref.watch(residentsRepositoryProvider);
      final notifier = ResidentsNotifier(repository: repo);

      final initialPropertyId = ref.read(activePropertyIdProvider);
      if (initialPropertyId != null && initialPropertyId > 0) {
        notifier.loadResidents(propertyId: initialPropertyId);
      }

      ref.listen<int?>(activePropertyIdProvider, (previous, next) {
        if (next != null && next > 0 && next != previous) {
          notifier.loadResidents(propertyId: next);
        }
      });

      return notifier;
    });
