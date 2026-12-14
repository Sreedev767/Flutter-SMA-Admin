import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';

import '../../../../core/network/sp_result_parser.dart';
import '../../domain/repositories/i_rooms_repository.dart';
import '../dtos/room_bed_dtos.dart';

abstract class IRoomsRemoteDataSource {
  Future<List<RoomItemDto>> getRooms({required int propertyId});
  Future<List<RoomItemDto>> getAvailableRooms({required int propertyId});
  Future<RoomItemDto?> getRoomDetails({
    required int propertyId,
    required int roomId,
  });
  Future<void> insertRoom(UpsertRoomPayload payload);
  Future<void> updateRoom(UpsertRoomPayload payload);
  Future<void> deleteRoom({required int propertyId, required int roomId});

  Future<List<BedItemDto>> getBeds({required int propertyId, int? roomId});
  Future<void> insertBed(UpsertBedPayload payload);
  Future<void> updateBed(UpsertBedPayload payload);
  Future<void> deleteBed({required int propertyId, required int bedId});

  Future<List<FloorDto>> listFloors({required int propertyId});
  Future<List<RoomTypeDto>> listRoomTypes({required int propertyId});
  Future<List<BedTypeDto>> listBedTypes({required int propertyId});
  Future<List<RoomPriceDto>> listRoomPrices({required int propertyId});
  Future<List<FeeTypeDto>> listFeeTypes({required int propertyId});
  Future<void> setFloors({
    required int propertyId,
    required int userId,
    required List<String> floorNames,
  });
  Future<int?> insertRoomType({
    required int propertyId,
    required String roomTypeName,
    required int createdBy,
  });

  Future<List<RoomImageDto>> listRoomImages({
    required int propertyId,
    required int roomId,
  });
  Future<void> uploadRoomImage({
    required int roomId,
    required Uint8List fileBytes,
    required String fileName,
    int? byteLength,
  });
  Future<void> deleteRoomImages({
    required int roomId,
    required List<String> fileNames,
  });

  Future<List<RoomCleaningLogDto>> getRoomCleaningHistory({
    required int propertyId,
    required int roomId,
  });
}

/// Live `.NET C#` Rooms, Beds, Master Lookups & Media API data source matching
/// `Flutter/Dorm-Api/API_CONTRACT_SUMMARY.md`.
class RoomsRemoteDataSource implements IRoomsRemoteDataSource {
  final Dio dio;

  RoomsRemoteDataSource({required this.dio});

  Map<String, dynamic> _buildPayload(Map<String, dynamic> params) {
    return <String, dynamic>{
      'BusinessUnit': 'DormIn',
      'Parameter': jsonEncode(params),
    };
  }

  /// Unwraps ASP.NET Core `List<ResultEntity>` (`[{rowNo, result: "<json>"}]`),
  /// chunked SQL `FOR JSON`, `{ data: ... }` envelopes, or direct JSON maps/lists
  /// via the single shared [SpResultParser].
  static dynamic extractData(dynamic responseData) =>
      SpResultParser.extractData(responseData);

  static List<Map<String, dynamic>> extractMapList(dynamic responseData) =>
      SpResultParser.extractMapList(responseData);

  static List<String> _extractStringList(dynamic responseData) {
    final extracted = extractData(responseData);
    if (extracted is List) {
      return extracted.whereType<String>().toList();
    }
    if (extracted is Map) {
      final map = Map<String, dynamic>.from(extracted);
      for (final key in const ['images', 'Images', 'urls', 'files']) {
        if (map[key] is List) {
          return (map[key] as List).whereType<String>().toList();
        }
      }
    }
    return const <String>[];
  }

  @override
  Future<List<RoomItemDto>> getRooms({required int propertyId}) async {
    final response = await dio.post(
      '/api/Room/GetRooms',
      data: _buildPayload({'propertyId': propertyId}),
    );
    final rows = extractMapList(response.data);
    return rows
        .map((m) => RoomItemDto.fromApiMap(m, fallbackPropertyId: propertyId))
        .where((r) => r.roomId > 0)
        .toList();
  }

  @override
  Future<List<RoomItemDto>> getAvailableRooms({required int propertyId}) async {
    final response = await dio.post(
      '/api/Room/GetAvailableRooms',
      data: _buildPayload({'propertyId': propertyId}),
    );
    final rows = extractMapList(response.data);
    return rows
        .map((m) => RoomItemDto.fromApiMap(m, fallbackPropertyId: propertyId))
        .where((r) => r.roomId > 0)
        .toList();
  }

  @override
  Future<RoomItemDto?> getRoomDetails({
    required int propertyId,
    required int roomId,
  }) async {
    final response = await dio.post(
      '/api/Room/GetRoomDetails',
      data: _buildPayload({'propertyId': propertyId, 'roomId': roomId}),
    );
    final rows = extractMapList(response.data);
    if (rows.isEmpty) return null;
    final room = RoomItemDto.fromApiMap(
      rows.first,
      fallbackPropertyId: propertyId,
    );
    return room.roomId > 0 ? room : room.copyWith(roomId: roomId);
  }

  @override
  Future<void> insertRoom(UpsertRoomPayload payload) async {
    final response = await dio.post(
      '/api/Room/InsertRoom',
      data: _buildPayload(payload.toApiMap()),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Unable to create room.',
    );
  }

  @override
  Future<void> updateRoom(UpsertRoomPayload payload) async {
    final response = await dio.post(
      '/api/Room/UpdateRoom',
      data: _buildPayload(payload.toApiMap()),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Unable to update room.',
    );
  }

  @override
  Future<void> deleteRoom({required int propertyId, required int roomId}) async {
    final response = await dio.post(
      '/api/Room/DeleteRoom',
      data: _buildPayload({'propertyId': propertyId, 'roomId': roomId}),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Unable to archive room.',
    );
  }

  @override
  Future<List<BedItemDto>> getBeds({
    required int propertyId,
    int? roomId,
  }) async {
    final response = await dio.post(
      '/api/Bed/GetBeds',
      data: _buildPayload({
        'propertyId': propertyId,
        if (roomId != null && roomId > 0) 'roomId': roomId,
      }),
    );
    final rows = extractMapList(response.data);
    return rows
        .map(
          (m) => BedItemDto.fromApiMap(
            m,
            fallbackRoomId: roomId ?? 0,
            fallbackPropertyId: propertyId,
          ),
        )
        .where((b) => b.bedId > 0)
        .toList();
  }

  @override
  Future<void> insertBed(UpsertBedPayload payload) async {
    final response = await dio.post(
      '/api/Bed/InsertBed',
      data: _buildPayload(payload.toApiMap()),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Unable to create bed.',
    );
  }

  @override
  Future<void> updateBed(UpsertBedPayload payload) async {
    final response = await dio.post(
      '/api/Bed/UpdateBed',
      data: _buildPayload(payload.toApiMap()),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Unable to update bed.',
    );
  }

  @override
  Future<void> deleteBed({required int propertyId, required int bedId}) async {
    final response = await dio.post(
      '/api/Bed/DeleteBed',
      data: _buildPayload({'propertyId': propertyId, 'bedId': bedId}),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Unable to archive bed.',
    );
  }

  @override
  Future<List<FloorDto>> listFloors({required int propertyId}) async {
    final response = await dio.post(
      '/api/AdminConfig/ListFloors',
      data: _buildPayload({'propertyId': propertyId}),
    );
    return extractMapList(
      response.data,
    ).map(FloorDto.fromApiMap).where((f) => f.floorId > 0 || f.floorName.isNotEmpty).toList();
  }

  @override
  Future<List<RoomTypeDto>> listRoomTypes({required int propertyId}) async {
    final response = await dio.post(
      '/api/AdminConfig/ListRoomType',
      data: _buildPayload({'propertyId': propertyId}),
    );
    return extractMapList(
      response.data,
    ).map(RoomTypeDto.fromApiMap).where((r) => r.roomTypeId > 0).toList();
  }

  @override
  Future<List<BedTypeDto>> listBedTypes({required int propertyId}) async {
    final response = await dio.post(
      '/api/AdminConfig/ListBedTypes',
      data: _buildPayload({'propertyId': propertyId}),
    );
    return extractMapList(
      response.data,
    ).map(BedTypeDto.fromApiMap).where((b) => b.bedTypeId > 0).toList();
  }

  @override
  Future<List<RoomPriceDto>> listRoomPrices({required int propertyId}) async {
    final response = await dio.post(
      '/api/AdminConfig/ListRoomPrices',
      data: _buildPayload({'propertyId': propertyId}),
    );
    return extractMapList(response.data).map(RoomPriceDto.fromApiMap).toList();
  }

  @override
  Future<List<FeeTypeDto>> listFeeTypes({required int propertyId}) async {
    final response = await dio.post(
      '/api/AdminConfig/ListFeeTypes',
      data: _buildPayload({'propertyId': propertyId}),
    );
    return extractMapList(
      response.data,
    ).map(FeeTypeDto.fromApiMap).where((f) => f.feeTypeId > 0).toList();
  }

  @override
  Future<void> setFloors({
    required int propertyId,
    required int userId,
    required List<String> floorNames,
  }) async {
    final cleaned = floorNames
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (cleaned.isEmpty) {
      throw const FormatException('Please add at least one floor name.');
    }
    final response = await dio.post(
      '/api/AdminConfig/SetFloor',
      data: _buildPayload({
        'propertyId': propertyId,
        'userId': userId,
        'floors': cleaned
            .map((name) => <String, dynamic>{'floorName': name, 'isActive': true})
            .toList(),
      }),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Unable to save floors.',
    );
  }

  @override
  Future<int?> insertRoomType({
    required int propertyId,
    required String roomTypeName,
    required int createdBy,
  }) async {
    final trimmed = roomTypeName.trim();
    if (trimmed.isEmpty) {
      throw const FormatException('Please enter a room type name.');
    }
    final response = await dio.post(
      '/api/AdminConfig/InsertRoomType',
      data: _buildPayload({
        'propertyId': propertyId,
        'roomType': trimmed,
        'isActive': true,
        'createdBy': createdBy,
      }),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Unable to create room type.',
    );
    return SpResultParser.extractTaggedId(response.data, 'RoomTypeId');
  }

  @override
  Future<List<RoomImageDto>> listRoomImages({
    required int propertyId,
    required int roomId,
  }) async {
    final response = await dio.post(
      '/api/Media/ListRoomImages',
      data: _buildPayload({'propertyId': propertyId, 'roomId': roomId}),
    );
    final mapList = extractMapList(response.data);
    if (mapList.isNotEmpty) {
      return mapList
          .map(RoomImageDto.fromApiMap)
          .where((img) => img.url.isNotEmpty || img.fileName.isNotEmpty)
          .toList();
    }
    final urls = _extractStringList(response.data);
    return urls
        .where((u) => u.trim().isNotEmpty)
        .map(
          (u) => RoomImageDto(
            fileName: u.split('/').last.split('?').first,
            url: u,
          ),
        )
        .toList();
  }

  @override
  Future<void> uploadRoomImage({
    required int roomId,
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
      throw FormatException(
        validation.errorMessage ?? 'Invalid room photo file.',
      );
    }

    final formData = FormData.fromMap(<String, dynamic>{
      'roomId': roomId,
      'File': MultipartFile.fromBytes(
        fileBytes,
        filename: fileName,
      ),
    });

    final response = await dio.post(
      '/api/Media/UploadRoomImage',
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Failed to upload room photo.',
    );
  }

  @override
  Future<void> deleteRoomImages({
    required int roomId,
    required List<String> fileNames,
  }) async {
    final response = await dio.post(
      '/api/Media/DeleteRoomImages',
      data: _buildPayload({'roomId': roomId, 'fileNames': fileNames}),
    );
    SpResultParser.assertMutationSuccess(
      response.data,
      fallbackMessage: 'Failed to delete room photo.',
    );
  }

  @override
  Future<List<RoomCleaningLogDto>> getRoomCleaningHistory({
    required int propertyId,
    required int roomId,
  }) async {
    final response = await dio.post(
      '/api/Room/GetRoomCleaningHistory',
      data: _buildPayload({'propertyId': propertyId, 'roomId': roomId}),
    );
    return extractMapList(response.data)
        .map(RoomCleaningLogDto.fromApiMap)
        .where((c) => c.cleanedAt.isNotEmpty || c.cleanedBy.isNotEmpty)
        .toList();
  }
}
