import 'package:equatable/equatable.dart';

import '../infrastructure/dtos/room_bed_dtos.dart';

class RoomsState extends Equatable {
  final int? propertyId;
  final List<RoomItemDto> rooms;
  final RoomMasterLookupsDto lookups;
  final int? selectedFloorId;
  final String? selectedFloorName;
  final BedStatus? selectedStatus;
  final String searchQuery;
  final bool isLoading;
  final bool isRefreshing;
  final bool isMutating;
  final bool hasLoaded;
  final String? errorMessage;

  const RoomsState({
    this.propertyId,
    this.rooms = const <RoomItemDto>[],
    this.lookups = const RoomMasterLookupsDto(),
    this.selectedFloorId,
    this.selectedFloorName,
    this.selectedStatus,
    this.searchQuery = '',
    this.isLoading = false,
    this.isRefreshing = false,
    this.isMutating = false,
    this.hasLoaded = false,
    this.errorMessage,
  });

  List<BedItemDto> get allBeds =>
      rooms.expand((r) => r.beds).toList(growable: false);

  int get totalBedsCount => allBeds.length;
  int get vacantBedsCount =>
      allBeds.where((b) => b.status == BedStatus.vacant).length;
  int get occupiedBedsCount =>
      allBeds.where((b) => b.status == BedStatus.occupied).length;
  int get noticeBedsCount =>
      allBeds.where((b) => b.status == BedStatus.notice).length;
  int get maintenanceBedsCount =>
      allBeds.where((b) => b.status == BedStatus.maintenance).length;

  /// Dynamic list of floors: prefers `AdminConfig/ListFloors` and supplements
  /// any distinct floor present on rooms so floor tabs never go empty.
  List<FloorDto> get effectiveFloors {
    final map = <String, FloorDto>{};
    for (final f in lookups.floors) {
      map[f.floorId > 0 ? 'id:${f.floorId}' : 'name:${f.floorName}'] = f;
    }
    for (final r in rooms) {
      final key = r.floorId != null && r.floorId! > 0
          ? 'id:${r.floorId}'
          : 'name:${r.floorName}';
      if (!map.containsKey(key)) {
        map[key] = FloorDto(
          floorId: r.floorId ?? 0,
          floorName: r.floorName,
          floorNumber: r.floorId ?? 0,
          propertyId: r.propertyId,
        );
      }
    }
    final list = map.values.toList()
      ..sort((a, b) {
        final cmp = a.floorNumber.compareTo(b.floorNumber);
        return cmp != 0 ? cmp : a.floorName.compareTo(b.floorName);
      });
    return list;
  }

  /// Applies floor tab, status chip, and search query filters cleanly.
  List<RoomItemDto> get filteredRooms {
    final query = searchQuery.trim().toLowerCase();

    return rooms
        .where((room) {
          // 1. Floor filter
          if (selectedFloorId != null && selectedFloorId! > 0) {
            if (room.floorId != selectedFloorId &&
                (selectedFloorName == null ||
                    room.floorName.toLowerCase() !=
                        selectedFloorName!.toLowerCase())) {
              return false;
            }
          } else if (selectedFloorName != null &&
              selectedFloorName!.isNotEmpty) {
            if (room.floorName.toLowerCase() !=
                selectedFloorName!.toLowerCase()) {
              return false;
            }
          }

          // 2. Search filter (matches room number, type, floor, bed number, or occupant)
          if (query.isNotEmpty) {
            final roomMatches =
                room.roomNumber.toLowerCase().contains(query) ||
                room.roomTypeName.toLowerCase().contains(query) ||
                room.floorName.toLowerCase().contains(query);
            final bedMatches = room.beds.any(
              (b) =>
                  b.bedNumber.toLowerCase().contains(query) ||
                  (b.occupantName?.toLowerCase().contains(query) ?? false),
            );
            if (!roomMatches && !bedMatches) return false;
          }

          // 3. Bed status filter
          if (selectedStatus != null) {
            final hasMatchingBed = room.beds.any(
              (b) => b.status == selectedStatus,
            );
            if (!hasMatchingBed) return false;
          }

          return true;
        })
        .map((room) {
          if (selectedStatus == null) return room;
          return room.copyWith(
            beds: room.beds.where((b) => b.status == selectedStatus).toList(),
          );
        })
        .toList(growable: false);
  }

  RoomsState copyWith({
    int? propertyId,
    List<RoomItemDto>? rooms,
    RoomMasterLookupsDto? lookups,
    int? selectedFloorId,
    bool clearSelectedFloor = false,
    String? selectedFloorName,
    BedStatus? selectedStatus,
    bool clearSelectedStatus = false,
    String? searchQuery,
    bool? isLoading,
    bool? isRefreshing,
    bool? isMutating,
    bool? hasLoaded,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RoomsState(
      propertyId: propertyId ?? this.propertyId,
      rooms: rooms ?? this.rooms,
      lookups: lookups ?? this.lookups,
      selectedFloorId: clearSelectedFloor
          ? null
          : (selectedFloorId ?? this.selectedFloorId),
      selectedFloorName: clearSelectedFloor
          ? null
          : (selectedFloorName ?? this.selectedFloorName),
      selectedStatus: clearSelectedStatus
          ? null
          : (selectedStatus ?? this.selectedStatus),
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isMutating: isMutating ?? this.isMutating,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    propertyId,
    rooms,
    selectedFloorId,
    selectedFloorName,
    selectedStatus,
    searchQuery,
    isLoading,
    isRefreshing,
    isMutating,
    hasLoaded,
    errorMessage,
  ];
}

class RoomDetailsState extends Equatable {
  final int roomId;
  final RoomItemDto? room;
  final List<RoomImageDto> images;
  final List<RoomCleaningLogDto> cleaningHistory;
  final bool isLoading;
  final bool isUploadingImage;
  final bool isMutating;
  final String? errorMessage;

  const RoomDetailsState({
    required this.roomId,
    this.room,
    this.images = const <RoomImageDto>[],
    this.cleaningHistory = const <RoomCleaningLogDto>[],
    this.isLoading = false,
    this.isUploadingImage = false,
    this.isMutating = false,
    this.errorMessage,
  });

  RoomDetailsState copyWith({
    RoomItemDto? room,
    List<RoomImageDto>? images,
    List<RoomCleaningLogDto>? cleaningHistory,
    bool? isLoading,
    bool? isUploadingImage,
    bool? isMutating,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RoomDetailsState(
      roomId: roomId,
      room: room ?? this.room,
      images: images ?? this.images,
      cleaningHistory: cleaningHistory ?? this.cleaningHistory,
      isLoading: isLoading ?? this.isLoading,
      isUploadingImage: isUploadingImage ?? this.isUploadingImage,
      isMutating: isMutating ?? this.isMutating,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    roomId,
    room,
    images,
    cleaningHistory,
    isLoading,
    isUploadingImage,
    isMutating,
    errorMessage,
  ];
}
