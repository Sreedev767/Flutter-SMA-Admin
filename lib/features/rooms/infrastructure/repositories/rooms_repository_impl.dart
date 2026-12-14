import 'dart:typed_data';

import '../../domain/repositories/i_rooms_repository.dart';
import '../datasources/rooms_remote_data_source.dart';
import '../dtos/room_bed_dtos.dart';

class RoomsRepositoryImpl implements IRoomsRepository {
  final IRoomsRemoteDataSource remoteDataSource;

  RoomsRepositoryImpl({required this.remoteDataSource});

  Future<T> _safeLookup<T>(Future<T> Function() loader, T fallback) async {
    try {
      return await loader();
    } catch (_) {
      return fallback;
    }
  }

  @override
  Future<RoomMasterLookupsDto> getMasterLookups({
    required int propertyId,
  }) async {
    final results = await Future.wait<dynamic>([
      _safeLookup(
        () => remoteDataSource.listFloors(propertyId: propertyId),
        const <FloorDto>[],
      ),
      _safeLookup(
        () => remoteDataSource.listRoomTypes(propertyId: propertyId),
        const <RoomTypeDto>[],
      ),
      _safeLookup(
        () => remoteDataSource.listBedTypes(propertyId: propertyId),
        const <BedTypeDto>[],
      ),
      _safeLookup(
        () => remoteDataSource.listRoomPrices(propertyId: propertyId),
        const <RoomPriceDto>[],
      ),
      _safeLookup(
        () => remoteDataSource.listFeeTypes(propertyId: propertyId),
        const <FeeTypeDto>[],
      ),
    ]);

    final floors = List<FloorDto>.from(results[0] as List<FloorDto>)
      ..sort((a, b) => a.floorNumber.compareTo(b.floorNumber));

    return RoomMasterLookupsDto(
      floors: floors,
      roomTypes: results[1] as List<RoomTypeDto>,
      bedTypes: results[2] as List<BedTypeDto>,
      roomPrices: results[3] as List<RoomPriceDto>,
      feeTypes: results[4] as List<FeeTypeDto>,
    );
  }

  @override
  Future<void> setFloors({
    required int propertyId,
    required int userId,
    required List<String> floorNames,
  }) {
    return remoteDataSource.setFloors(
      propertyId: propertyId,
      userId: userId,
      floorNames: floorNames,
    );
  }

  @override
  Future<int?> insertRoomType({
    required int propertyId,
    required String roomTypeName,
    required int createdBy,
  }) {
    return remoteDataSource.insertRoomType(
      propertyId: propertyId,
      roomTypeName: roomTypeName,
      createdBy: createdBy,
    );
  }

  @override
  Future<RoomsBoardBundle> loadRoomsBoard({
    required int propertyId,
    RoomMasterLookupsDto? cachedLookups,
  }) async {
    final results = await Future.wait<dynamic>([
      remoteDataSource.getRooms(propertyId: propertyId),
      _safeLookup(
        () => remoteDataSource.getBeds(propertyId: propertyId),
        const <BedItemDto>[],
      ),
      if (cachedLookups != null)
        Future<RoomMasterLookupsDto>.value(cachedLookups)
      else
        getMasterLookups(propertyId: propertyId),
    ]);

    final rawRooms = results[0] as List<RoomItemDto>;
    final rawBeds = results[1] as List<BedItemDto>;
    final lookups = results[2] as RoomMasterLookupsDto;

    final floorMap = <int, FloorDto>{
      for (final f in lookups.floors) f.floorId: f,
    };
    final floorByName = <String, FloorDto>{
      for (final f in lookups.floors) f.floorName.trim().toLowerCase(): f,
    };
    final roomTypeMap = <int, RoomTypeDto>{
      for (final rt in lookups.roomTypes) rt.roomTypeId: rt,
    };
    final bedTypeMap = <int, BedTypeDto>{
      for (final bt in lookups.bedTypes) bt.bedTypeId: bt,
    };
    final priceByRoomType = <int, double>{
      for (final p in lookups.roomPrices)
        if (p.roomTypeId > 0 && p.monthlyRent > 0) p.roomTypeId: p.monthlyRent,
    };

    // Group flat beds by roomId
    final bedsByRoom = <int, List<BedItemDto>>{};
    for (final bed in rawBeds.where((b) => b.isActive)) {
      final enrichedBed = bed.bedTypeId != null &&
              bedTypeMap.containsKey(bed.bedTypeId)
          ? bed.copyWith(bedTypeName: bedTypeMap[bed.bedTypeId]!.bedTypeName)
          : bed;
      bedsByRoom.putIfAbsent(bed.roomId, () => <BedItemDto>[]).add(enrichedBed);
    }

    final mergedRooms = rawRooms.where((r) => r.isActive).map((room) {
      final floor = (room.floorId != null ? floorMap[room.floorId] : null) ??
          floorByName[room.floorName.trim().toLowerCase()];
      final roomType =
          room.roomTypeId != null ? roomTypeMap[room.roomTypeId] : null;
      final attachedBeds = bedsByRoom[room.roomId] ?? room.beds;
      attachedBeds.sort((a, b) => a.bedNumber.compareTo(b.bedNumber));

      final resolvedRent = room.monthlyRent > 0
          ? room.monthlyRent
          : (room.roomTypeId != null &&
                  priceByRoomType.containsKey(room.roomTypeId)
              ? priceByRoomType[room.roomTypeId]!
              : (roomType?.defaultRent ?? 0.0));

      return room.copyWith(
        floorId: room.floorId ?? floor?.floorId,
        floorName: floor?.floorName ?? room.floorName,
        roomTypeName: roomType?.roomTypeName ?? room.roomTypeName,
        isAc: room.isAc || (roomType?.isAc ?? false),
        monthlyRent: resolvedRent,
        beds: attachedBeds
            .map(
              (b) => b.monthlyRent > 0
                  ? b
                  : b.copyWith(monthlyRent: resolvedRent),
            )
            .toList(),
      );
    }).toList()
      ..sort((a, b) => a.roomNumber.compareTo(b.roomNumber));

    return RoomsBoardBundle(rooms: mergedRooms, lookups: lookups);
  }

  @override
  Future<List<RoomItemDto>> getAvailableRooms({required int propertyId}) {
    return remoteDataSource.getAvailableRooms(propertyId: propertyId);
  }

  @override
  Future<RoomItemDto?> getRoomDetails({
    required int propertyId,
    required int roomId,
  }) async {
    var bedsLoaded = false;
    final results = await Future.wait<dynamic>([
      remoteDataSource.getRoomDetails(propertyId: propertyId, roomId: roomId),
      (() async {
        try {
          final fetched = await remoteDataSource.getBeds(
            propertyId: propertyId,
            roomId: roomId,
          );
          bedsLoaded = true;
          return fetched;
        } catch (_) {
          return const <BedItemDto>[];
        }
      })(),
    ]);

    final room = results[0] as RoomItemDto?;
    final beds = (results[1] as List<BedItemDto>)
        .where((b) => b.isActive && (b.roomId == 0 || b.roomId == roomId))
        .toList()
      ..sort((a, b) => a.bedNumber.compareTo(b.bedNumber));

    if (room == null) return null;
    // Trust authoritative getBeds() even when empty (e.g. last bed archived) (`BUG-13`).
    return bedsLoaded ? room.copyWith(beds: beds) : room;
  }

  @override
  Future<List<BedItemDto>> getBedsForRoom({
    required int propertyId,
    required int roomId,
  }) async {
    final beds = await remoteDataSource.getBeds(
      propertyId: propertyId,
      roomId: roomId,
    );
    return beds.where((b) => b.isActive).toList()
      ..sort((a, b) => a.bedNumber.compareTo(b.bedNumber));
  }

  @override
  Future<void> insertRoom(UpsertRoomPayload payload) {
    return remoteDataSource.insertRoom(payload);
  }

  @override
  Future<void> updateRoom(UpsertRoomPayload payload) {
    return remoteDataSource.updateRoom(payload);
  }

  @override
  Future<void> deleteRoom({required int propertyId, required int roomId}) {
    return remoteDataSource.deleteRoom(propertyId: propertyId, roomId: roomId);
  }

  @override
  Future<void> insertBed(UpsertBedPayload payload) {
    return remoteDataSource.insertBed(payload);
  }

  @override
  Future<void> updateBed(UpsertBedPayload payload) {
    return remoteDataSource.updateBed(payload);
  }

  @override
  Future<void> deleteBed({required int propertyId, required int bedId}) {
    return remoteDataSource.deleteBed(propertyId: propertyId, bedId: bedId);
  }

  @override
  Future<List<RoomImageDto>> listRoomImages({
    required int propertyId,
    required int roomId,
  }) {
    return remoteDataSource.listRoomImages(
      propertyId: propertyId,
      roomId: roomId,
    );
  }

  @override
  Future<void> uploadRoomImage({
    required int roomId,
    required Uint8List fileBytes,
    required String fileName,
    int? byteLength,
  }) {
    return remoteDataSource.uploadRoomImage(
      roomId: roomId,
      fileBytes: fileBytes,
      fileName: fileName,
      byteLength: byteLength ?? fileBytes.length,
    );
  }

  @override
  Future<void> deleteRoomImage({
    required int roomId,
    required String fileName,
  }) {
    return remoteDataSource.deleteRoomImages(
      roomId: roomId,
      fileNames: <String>[fileName],
    );
  }

  @override
  Future<List<RoomCleaningLogDto>> getRoomCleaningHistory({
    required int propertyId,
    required int roomId,
  }) {
    return remoteDataSource.getRoomCleaningHistory(
      propertyId: propertyId,
      roomId: roomId,
    );
  }
}
