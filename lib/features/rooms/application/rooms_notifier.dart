import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/permissions/permissions_provider.dart';
import '../../../core/security/subscription/property_subscription_provider.dart';
import '../../authentication/application/auth_notifier.dart';
import '../domain/repositories/i_rooms_repository.dart';
import '../infrastructure/datasources/rooms_remote_data_source.dart';
import '../infrastructure/dtos/room_bed_dtos.dart';
import '../infrastructure/repositories/rooms_repository_impl.dart';
import 'rooms_state.dart';

final Provider<IRoomsRemoteDataSource> roomsRemoteDataSourceProvider =
    Provider<IRoomsRemoteDataSource>((ref) {
      return RoomsRemoteDataSource(dio: ref.watch(dioProvider));
    });

final Provider<IRoomsRepository> roomsRepositoryProvider =
    Provider<IRoomsRepository>((ref) {
      return RoomsRepositoryImpl(
        remoteDataSource: ref.watch(roomsRemoteDataSourceProvider),
      );
    });

final StateNotifierProvider<RoomsNotifier, RoomsState> roomsNotifierProvider =
    StateNotifierProvider<RoomsNotifier, RoomsState>((ref) {
      final repository = ref.watch(roomsRepositoryProvider);
      final subscriptionRepo = ref.watch(
        propertySubscriptionRepositoryProvider,
      );
      final notifier = RoomsNotifier(
        repository: repository,
        subscriptionRepository: subscriptionRepo,
        onSubscriptionUsageChanged: () {
          ref.invalidate(propertySubscriptionProvider);
        },
        onFloorsLoaded: (propertyId, floorCount) {
          final current = ref.read(propertyFloorCountCacheProvider);
          if (current[propertyId] != floorCount) {
            ref.read(propertyFloorCountCacheProvider.notifier).state = {
              ...current,
              propertyId: floorCount,
            };
          }
        },
      );

      final initialPropId = ref.read(activePropertyIdProvider);
      if (initialPropId != null && initialPropId > 0) {
        Future.microtask(() => notifier.loadBoard(propertyId: initialPropId));
      }

      ref.listen<int?>(activePropertyIdProvider, (previous, next) {
        if (next != null && next > 0 && next != previous) {
          notifier.loadBoard(propertyId: next);
        }
      });

      return notifier;
    });

final AutoDisposeStateNotifierProviderFamily<
  RoomDetailsNotifier,
  RoomDetailsState,
  int
>
roomDetailsNotifierProvider =
    StateNotifierProvider.autoDispose.family<
      RoomDetailsNotifier,
      RoomDetailsState,
      int
    >((ref, roomId) {
      final repository = ref.watch(roomsRepositoryProvider);
      final subscriptionRepo = ref.watch(
        propertySubscriptionRepositoryProvider,
      );
      final propertyId = ref.watch(activePropertyIdProvider) ?? 0;
      RoomItemDto? cachedRoom;
      for (final r in ref.read(roomsNotifierProvider).rooms) {
        if (r.roomId == roomId) {
          cachedRoom = r;
          break;
        }
      }
      final notifier = RoomDetailsNotifier(
        repository: repository,
        subscriptionRepository: subscriptionRepo,
        roomId: roomId,
        propertyId: propertyId,
        initialRoom: cachedRoom,
        onBoardChanged: () {
          if (propertyId > 0) {
            ref
                .read(roomsNotifierProvider.notifier)
                .loadBoard(propertyId: propertyId, isRefresh: true);
          }
        },
        onSubscriptionUsageChanged: () {
          ref.invalidate(propertySubscriptionProvider);
        },
      );
      if (propertyId > 0) {
        Future.microtask(notifier.loadDetails);
      }
      return notifier;
    });

String _extractFriendlyError(Object error) {
  if (error is FormatException) return error.message;
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map) {
      final msg =
          data['message'] ?? data['detail'] ?? data['title'] ?? data['error'];
      if (msg != null && msg.toString().trim().isNotEmpty) {
        return msg.toString().trim();
      }
    }
    if (error.response?.statusCode == 403) {
      return 'You do not have permission to perform this action on this property.';
    }
    return error.message ?? 'Network request failed. Please try again.';
  }
  return error.toString().replaceFirst('Exception: ', '');
}

class RoomsNotifier extends StateNotifier<RoomsState> {
  final IRoomsRepository repository;
  final IPropertySubscriptionRepository? subscriptionRepository;
  final void Function()? onSubscriptionUsageChanged;
  final void Function(int propertyId, int floorCount)? onFloorsLoaded;

  int? _inFlightPropertyId;
  Future<void>? _inFlightLoad;

  RoomsNotifier({
    required this.repository,
    this.subscriptionRepository,
    this.onSubscriptionUsageChanged,
    this.onFloorsLoaded,
  }) : super(const RoomsState());

  Future<void> loadBoard({
    required int propertyId,
    bool isRefresh = false,
    bool reloadLookups = true,
  }) async {
    if (propertyId <= 0) return;

    // Deduplicate identical concurrent board loads so provider rebuilds never
    // trigger duplicate bursts of GetRooms/GetBeds/ListFloors/ListRoomType.
    if (_inFlightLoad != null &&
        _inFlightPropertyId == propertyId &&
        !isRefresh) {
      return _inFlightLoad;
    }

    final propertyChanged =
        state.propertyId != null && state.propertyId != propertyId;

    final reuseLookups =
        !propertyChanged &&
        !reloadLookups &&
        state.hasLoaded &&
        state.lookups.floors.isNotEmpty &&
        state.lookups.roomTypes.isNotEmpty;

    state = state.copyWith(
      propertyId: propertyId,
      isLoading: !isRefresh || propertyChanged,
      isRefreshing: isRefresh && !propertyChanged,
      clearSelectedFloor: propertyChanged,
      clearSelectedStatus: propertyChanged,
      searchQuery: propertyChanged ? '' : state.searchQuery,
      clearError: true,
    );

    final future = () async {
      try {
        final bundle = await repository.loadRoomsBoard(
          propertyId: propertyId,
          cachedLookups: reuseLookups ? state.lookups : null,
        );
        if (!mounted) return;
        state = state.copyWith(
          propertyId: propertyId,
          rooms: bundle.rooms,
          lookups: bundle.lookups,
          isLoading: false,
          isRefreshing: false,
          hasLoaded: true,
          clearError: true,
        );
        onFloorsLoaded?.call(propertyId, bundle.lookups.floors.length);
      } catch (e) {
        if (!mounted) return;
        state = state.copyWith(
          isLoading: false,
          isRefreshing: false,
          errorMessage: _extractFriendlyError(e),
        );
      } finally {
        if (_inFlightPropertyId == propertyId) {
          _inFlightPropertyId = null;
          _inFlightLoad = null;
        }
      }
    }();

    _inFlightPropertyId = propertyId;
    _inFlightLoad = future;
    return future;
  }

  /// Guarantees that master lookups (floors, room types, bed types, fee types)
  /// are freshly loaded for [propertyId] before opening the Add/Edit Room or
  /// Property Setup sheets. Awaits any in-flight board load, retries
  /// `getMasterLookups` if floors or room types are still empty, and falls back
  /// to valid `floorId > 0` entries already present on loaded rooms.
  Future<RoomMasterLookupsDto> ensureLookupsLoaded({
    required int propertyId,
    bool forceRefresh = false,
  }) async {
    if (propertyId <= 0) return state.lookups;

    if (_inFlightLoad != null && _inFlightPropertyId == propertyId) {
      await _inFlightLoad;
      if (!mounted) return state.lookups;
    }

    if (state.propertyId != propertyId || !state.hasLoaded) {
      await loadBoard(propertyId: propertyId, isRefresh: state.hasLoaded);
      if (!mounted) return state.lookups;
    }

    if (forceRefresh ||
        state.lookups.floors.isEmpty ||
        state.lookups.roomTypes.isEmpty) {
      try {
        final fresh = await repository.getMasterLookups(propertyId: propertyId);
        if (!mounted) return state.lookups;
        final merged = RoomMasterLookupsDto(
          floors: fresh.floors.isNotEmpty ? fresh.floors : state.lookups.floors,
          roomTypes: fresh.roomTypes.isNotEmpty
              ? fresh.roomTypes
              : state.lookups.roomTypes,
          bedTypes: fresh.bedTypes.isNotEmpty
              ? fresh.bedTypes
              : state.lookups.bedTypes,
          roomPrices: fresh.roomPrices.isNotEmpty
              ? fresh.roomPrices
              : state.lookups.roomPrices,
          feeTypes: fresh.feeTypes.isNotEmpty
              ? fresh.feeTypes
              : state.lookups.feeTypes,
        );
        state = state.copyWith(propertyId: propertyId, lookups: merged);
        if (merged.floors.isNotEmpty) {
          onFloorsLoaded?.call(propertyId, merged.floors.length);
        }
      } catch (_) {
        // Keep any existing lookups; fall back to room-derived floor IDs below.
      }
    }

    if (state.lookups.floors.isNotEmpty) return state.lookups;

    final derivedFloors = state.effectiveFloors
        .where((f) => f.floorId > 0)
        .toList();
    if (derivedFloors.isEmpty) return state.lookups;
    return state.lookups.copyWith(floors: derivedFloors);
  }

  Future<String?> saveFloors({
    required int propertyId,
    required int userId,
    required List<String> floorNames,
  }) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      // App_SetFloor deletes and re-inserts floor rows for this property.
      // Always verify live room inventory before calling setFloors so existing
      // rooms can never be orphaned (`BUG-08`), failing CLOSED on any error.
      List<RoomItemDto> verifiedRooms;
      if (state.hasLoaded &&
          state.propertyId == propertyId &&
          state.errorMessage == null) {
        verifiedRooms = state.rooms;
      } else {
        final bundle = await repository.loadRoomsBoard(
          propertyId: propertyId,
          cachedLookups: state.lookups,
        );
        verifiedRooms = bundle.rooms;
      }

      if (verifiedRooms.isNotEmpty) {
        const lockMessage =
            'Floors are locked while rooms exist on this property to preserve room-floor links.';
        if (mounted) {
          state = state.copyWith(
            isMutating: false,
            errorMessage: lockMessage,
          );
        }
        return lockMessage;
      }

      await repository.setFloors(
        propertyId: propertyId,
        userId: userId,
        floorNames: floorNames,
      );
      if (!mounted) return null;
      final freshLookups = await repository.getMasterLookups(
        propertyId: propertyId,
      );
      if (!mounted) return null;
      state = state.copyWith(isMutating: false, lookups: freshLookups);
      onFloorsLoaded?.call(propertyId, freshLookups.floors.length);
      return null;
    } catch (e) {
      final msg = _extractFriendlyError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return msg;
    }
  }

  Future<({int? roomTypeId, String? error})> createRoomType({
    required int propertyId,
    required String roomTypeName,
    required int createdBy,
  }) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      final createdId = await repository.insertRoomType(
        propertyId: propertyId,
        roomTypeName: roomTypeName,
        createdBy: createdBy,
      );
      if (!mounted) return (roomTypeId: createdId, error: null);
      final freshLookups = await repository.getMasterLookups(
        propertyId: propertyId,
      );
      if (!mounted) return (roomTypeId: createdId, error: null);
      state = state.copyWith(isMutating: false, lookups: freshLookups);
      return (roomTypeId: createdId, error: null);
    } catch (e) {
      final msg = _extractFriendlyError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return (roomTypeId: null, error: msg);
    }
  }

  void selectFloor(FloorDto? floor) {
    if (floor == null) {
      state = state.copyWith(clearSelectedFloor: true);
    } else {
      state = state.copyWith(
        selectedFloorId: floor.floorId > 0 ? floor.floorId : null,
        selectedFloorName: floor.floorName,
      );
    }
  }

  void selectStatus(BedStatus? status) {
    if (status == null || state.selectedStatus == status) {
      state = state.copyWith(clearSelectedStatus: true);
    } else {
      state = state.copyWith(selectedStatus: status);
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<String?> saveRoom(UpsertRoomPayload payload) async {
    final isCreate = payload.roomId == null || payload.roomId! <= 0;
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      if (isCreate && subscriptionRepository != null) {
        final check = await subscriptionRepository!.validateFeatureLimit(
          propertyId: payload.propertyId,
          featureCode: 'MAX_ROOMS',
          requestedUsage: 1,
        );
        if (!check.allowed) {
          final reason = check.message.isNotEmpty
              ? check.message
              : 'Room limit reached for your current subscription plan. Please upgrade to add more rooms.';
          if (mounted) {
            state = state.copyWith(isMutating: false, errorMessage: reason);
          }
          return reason;
        }
      }

      if (!isCreate) {
        await repository.updateRoom(payload);
      } else {
        await repository.insertRoom(payload);
      }
      if (!mounted) return null;
      state = state.copyWith(isMutating: false);
      await loadBoard(
        propertyId: payload.propertyId,
        isRefresh: true,
        reloadLookups: false,
      );
      onSubscriptionUsageChanged?.call();
      return null;
    } catch (e) {
      final msg = _extractFriendlyError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return msg;
    }
  }

  Future<String?> deleteRoom({
    required int propertyId,
    required int roomId,
  }) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      await repository.deleteRoom(propertyId: propertyId, roomId: roomId);
      if (!mounted) return null;
      state = state.copyWith(isMutating: false);
      await loadBoard(
        propertyId: propertyId,
        isRefresh: true,
        reloadLookups: false,
      );
      onSubscriptionUsageChanged?.call();
      return null;
    } catch (e) {
      final msg = _extractFriendlyError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return msg;
    }
  }

  Future<String?> saveBed(UpsertBedPayload payload) async {
    final isCreate = payload.bedId == null || payload.bedId! <= 0;
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      if (isCreate && subscriptionRepository != null) {
        final check = await subscriptionRepository!.validateFeatureLimit(
          propertyId: payload.propertyId,
          featureCode: 'MAX_BEDS',
          requestedUsage: 1,
        );
        if (!check.allowed) {
          final reason = check.message.isNotEmpty
              ? check.message
              : 'Bed limit reached for your current subscription plan. Please upgrade to add more beds.';
          if (mounted) {
            state = state.copyWith(isMutating: false, errorMessage: reason);
          }
          return reason;
        }
      }

      if (!isCreate) {
        await repository.updateBed(payload);
      } else {
        await repository.insertBed(payload);
      }
      if (!mounted) return null;
      state = state.copyWith(isMutating: false);
      await loadBoard(
        propertyId: payload.propertyId,
        isRefresh: true,
        reloadLookups: false,
      );
      onSubscriptionUsageChanged?.call();
      return null;
    } catch (e) {
      final msg = _extractFriendlyError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return msg;
    }
  }

  Future<String?> deleteBed({
    required int propertyId,
    required int bedId,
  }) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      await repository.deleteBed(propertyId: propertyId, bedId: bedId);
      if (!mounted) return null;
      state = state.copyWith(isMutating: false);
      await loadBoard(
        propertyId: propertyId,
        isRefresh: true,
        reloadLookups: false,
      );
      onSubscriptionUsageChanged?.call();
      return null;
    } catch (e) {
      final msg = _extractFriendlyError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return msg;
    }
  }
}

class RoomDetailsNotifier extends StateNotifier<RoomDetailsState> {
  final IRoomsRepository repository;
  final IPropertySubscriptionRepository? subscriptionRepository;
  final int roomId;
  final int propertyId;
  final void Function()? onBoardChanged;
  final void Function()? onSubscriptionUsageChanged;

  RoomDetailsNotifier({
    required this.repository,
    this.subscriptionRepository,
    required this.roomId,
    required this.propertyId,
    RoomItemDto? initialRoom,
    this.onBoardChanged,
    this.onSubscriptionUsageChanged,
  }) : super(RoomDetailsState(roomId: roomId, room: initialRoom));

  Future<void> loadDetails() async {
    if (propertyId <= 0 || roomId <= 0) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final results = await Future.wait<dynamic>([
        repository
            .getRoomDetails(propertyId: propertyId, roomId: roomId)
            .catchError((_) => state.room),
        repository
            .listRoomImages(propertyId: propertyId, roomId: roomId)
            .catchError((_) => const <RoomImageDto>[]),
        repository
            .getRoomCleaningHistory(propertyId: propertyId, roomId: roomId)
            .catchError((_) => const <RoomCleaningLogDto>[]),
      ]);

      if (!mounted) return;
      final fetchedRoom = results[0] as RoomItemDto?;
      // Trust authoritative room/beds response even when empty (e.g. last bed archived) (`BUG-13`).
      final resolvedRoom = fetchedRoom ?? state.room;

      state = state.copyWith(
        room: resolvedRoom,
        images: results[1] as List<RoomImageDto>,
        cleaningHistory: results[2] as List<RoomCleaningLogDto>,
        isLoading: false,
        clearError: true,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: _extractFriendlyError(e),
      );
    }
  }

  Future<String?> uploadPhoto({
    required Uint8List fileBytes,
    required String fileName,
    int? byteLength,
  }) async {
    final resolvedLength = byteLength ?? fileBytes.length;
    final validation = validateRoomImageFile(
      fileName: fileName,
      byteLength: resolvedLength,
    );
    if (!validation.isValid) {
      return validation.errorMessage;
    }

    state = state.copyWith(isUploadingImage: true, clearError: true);
    try {
      await repository.uploadRoomImage(
        roomId: roomId,
        fileBytes: fileBytes,
        fileName: fileName,
        byteLength: resolvedLength,
      );
      if (!mounted) return null;
      final images = await repository.listRoomImages(
        propertyId: propertyId,
        roomId: roomId,
      );
      if (!mounted) return null;
      state = state.copyWith(images: images, isUploadingImage: false);
      return null;
    } catch (e) {
      final msg = _extractFriendlyError(e);
      if (mounted) {
        state = state.copyWith(isUploadingImage: false, errorMessage: msg);
      }
      return msg;
    }
  }

  Future<String?> deletePhoto(String fileName) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      await repository.deleteRoomImage(roomId: roomId, fileName: fileName);
      if (!mounted) return null;
      final updated = state.images
          .where((img) => img.fileName != fileName)
          .toList();
      state = state.copyWith(images: updated, isMutating: false);
      return null;
    } catch (e) {
      final msg = _extractFriendlyError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return msg;
    }
  }

  Future<String?> saveRoom(UpsertRoomPayload payload) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      await repository.updateRoom(payload);
      if (!mounted) return null;
      state = state.copyWith(isMutating: false);
      await loadDetails();
      onBoardChanged?.call();
      return null;
    } catch (e) {
      final msg = _extractFriendlyError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return msg;
    }
  }

  Future<String?> archiveRoom() async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      await repository.deleteRoom(propertyId: propertyId, roomId: roomId);
      if (!mounted) return null;
      state = state.copyWith(isMutating: false);
      onBoardChanged?.call();
      onSubscriptionUsageChanged?.call();
      return null;
    } catch (e) {
      final msg = _extractFriendlyError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return msg;
    }
  }

  Future<String?> saveBed(UpsertBedPayload payload) async {
    final isCreate = payload.bedId == null || payload.bedId! <= 0;
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      if (isCreate && subscriptionRepository != null) {
        final check = await subscriptionRepository!.validateFeatureLimit(
          propertyId: payload.propertyId,
          featureCode: 'MAX_BEDS',
          requestedUsage: 1,
        );
        if (!check.allowed) {
          final reason = check.message.isNotEmpty
              ? check.message
              : 'Bed limit reached for your current subscription plan. Please upgrade to add more beds.';
          if (mounted) {
            state = state.copyWith(isMutating: false, errorMessage: reason);
          }
          return reason;
        }
      }

      if (!isCreate) {
        await repository.updateBed(payload);
      } else {
        await repository.insertBed(payload);
      }
      if (!mounted) return null;
      state = state.copyWith(isMutating: false);
      await loadDetails();
      onBoardChanged?.call();
      onSubscriptionUsageChanged?.call();
      return null;
    } catch (e) {
      final msg = _extractFriendlyError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return msg;
    }
  }

  Future<String?> archiveBed(int bedId) async {
    state = state.copyWith(isMutating: true, clearError: true);
    try {
      await repository.deleteBed(propertyId: propertyId, bedId: bedId);
      if (!mounted) return null;
      state = state.copyWith(isMutating: false);
      await loadDetails();
      onBoardChanged?.call();
      onSubscriptionUsageChanged?.call();
      return null;
    } catch (e) {
      final msg = _extractFriendlyError(e);
      if (mounted) {
        state = state.copyWith(isMutating: false, errorMessage: msg);
      }
      return msg;
    }
  }
}
