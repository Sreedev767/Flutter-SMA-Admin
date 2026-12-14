import 'dart:typed_data';

import '../../infrastructure/dtos/room_bed_dtos.dart';

/// Client-side upload validation result enforcing DormApi media rules:
/// max 5 MB and allowed formats JPEG / PNG / WebP.
class RoomImageValidationResult {
  final bool isValid;
  final String? errorMessage;
  final String? mimeType;

  const RoomImageValidationResult._({
    required this.isValid,
    this.errorMessage,
    this.mimeType,
  });

  const RoomImageValidationResult.valid(String mimeType)
    : this._(isValid: true, mimeType: mimeType);

  const RoomImageValidationResult.invalid(String errorMessage)
    : this._(isValid: false, errorMessage: errorMessage);
}

const int kMaxRoomImageBytes = 5 * 1024 * 1024; // 5 MB

RoomImageValidationResult validateRoomImageFile({
  required String fileName,
  required int byteLength,
}) {
  if (byteLength <= 0) {
    return const RoomImageValidationResult.invalid(
      'Selected image file is empty. Please choose another photo.',
    );
  }
  if (byteLength > kMaxRoomImageBytes) {
    final sizeMb = (byteLength / (1024 * 1024)).toStringAsFixed(1);
    return RoomImageValidationResult.invalid(
      'Image is $sizeMb MB. Maximum allowed photo size is 5.0 MB.',
    );
  }

  final lower = fileName.trim().toLowerCase();
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) {
    return const RoomImageValidationResult.valid('image/jpeg');
  }
  if (lower.endsWith('.png')) {
    return const RoomImageValidationResult.valid('image/png');
  }
  if (lower.endsWith('.webp')) {
    return const RoomImageValidationResult.valid('image/webp');
  }

  return const RoomImageValidationResult.invalid(
    'Unsupported format. Please upload a JPEG, PNG, or WebP photo.',
  );
}

abstract class IRoomsRepository {
  Future<RoomsBoardBundle> loadRoomsBoard({
    required int propertyId,
    RoomMasterLookupsDto? cachedLookups,
  });

  Future<RoomMasterLookupsDto> getMasterLookups({required int propertyId});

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

  Future<List<RoomItemDto>> getAvailableRooms({required int propertyId});

  Future<RoomItemDto?> getRoomDetails({
    required int propertyId,
    required int roomId,
  });

  Future<List<BedItemDto>> getBedsForRoom({
    required int propertyId,
    required int roomId,
  });

  Future<void> insertRoom(UpsertRoomPayload payload);

  Future<void> updateRoom(UpsertRoomPayload payload);

  Future<void> deleteRoom({required int propertyId, required int roomId});

  Future<void> insertBed(UpsertBedPayload payload);

  Future<void> updateBed(UpsertBedPayload payload);

  Future<void> deleteBed({required int propertyId, required int bedId});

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

  Future<void> deleteRoomImage({
    required int roomId,
    required String fileName,
  });

  Future<List<RoomCleaningLogDto>> getRoomCleaningHistory({
    required int propertyId,
    required int roomId,
  });
}
