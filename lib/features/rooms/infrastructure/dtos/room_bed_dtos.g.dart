// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_bed_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FloorDto _$FloorDtoFromJson(Map<String, dynamic> json) => _FloorDto(
  floorId: (json['floorId'] as num).toInt(),
  floorName: json['floorName'] as String,
  floorNumber: (json['floorNumber'] as num?)?.toInt() ?? 0,
  propertyId: (json['propertyId'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$FloorDtoToJson(_FloorDto instance) => <String, dynamic>{
  'floorId': instance.floorId,
  'floorName': instance.floorName,
  'floorNumber': instance.floorNumber,
  'propertyId': instance.propertyId,
};

_RoomTypeDto _$RoomTypeDtoFromJson(Map<String, dynamic> json) => _RoomTypeDto(
  roomTypeId: (json['roomTypeId'] as num).toInt(),
  roomTypeName: json['roomTypeName'] as String,
  capacity: (json['capacity'] as num?)?.toInt() ?? 1,
  defaultRent: (json['defaultRent'] as num?)?.toDouble() ?? 0.0,
  isAc: json['isAc'] as bool? ?? false,
);

Map<String, dynamic> _$RoomTypeDtoToJson(_RoomTypeDto instance) =>
    <String, dynamic>{
      'roomTypeId': instance.roomTypeId,
      'roomTypeName': instance.roomTypeName,
      'capacity': instance.capacity,
      'defaultRent': instance.defaultRent,
      'isAc': instance.isAc,
    };

_BedTypeDto _$BedTypeDtoFromJson(Map<String, dynamic> json) => _BedTypeDto(
  bedTypeId: (json['bedTypeId'] as num).toInt(),
  bedTypeName: json['bedTypeName'] as String,
);

Map<String, dynamic> _$BedTypeDtoToJson(_BedTypeDto instance) =>
    <String, dynamic>{
      'bedTypeId': instance.bedTypeId,
      'bedTypeName': instance.bedTypeName,
    };

_RoomPriceDto _$RoomPriceDtoFromJson(Map<String, dynamic> json) =>
    _RoomPriceDto(
      priceId: (json['priceId'] as num?)?.toInt() ?? 0,
      roomTypeId: (json['roomTypeId'] as num?)?.toInt() ?? 0,
      bedTypeId: (json['bedTypeId'] as num?)?.toInt() ?? 0,
      monthlyRent: (json['monthlyRent'] as num?)?.toDouble() ?? 0.0,
      dailyRent: (json['dailyRent'] as num?)?.toDouble() ?? 0.0,
      securityDeposit: (json['securityDeposit'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$RoomPriceDtoToJson(_RoomPriceDto instance) =>
    <String, dynamic>{
      'priceId': instance.priceId,
      'roomTypeId': instance.roomTypeId,
      'bedTypeId': instance.bedTypeId,
      'monthlyRent': instance.monthlyRent,
      'dailyRent': instance.dailyRent,
      'securityDeposit': instance.securityDeposit,
    };

_BedItemDto _$BedItemDtoFromJson(Map<String, dynamic> json) => _BedItemDto(
  bedId: (json['bedId'] as num).toInt(),
  roomId: (json['roomId'] as num).toInt(),
  propertyId: (json['propertyId'] as num?)?.toInt() ?? 0,
  bedNumber: json['bedNumber'] as String,
  bedTypeId: (json['bedTypeId'] as num?)?.toInt(),
  bedTypeName: json['bedTypeName'] as String? ?? 'Single Bed',
  monthlyRent: (json['monthlyRent'] as num?)?.toDouble() ?? 0.0,
  status:
      $enumDecodeNullable(_$BedStatusEnumMap, json['status']) ??
      BedStatus.vacant,
  occupantName: json['occupantName'] as String?,
  occupantPhone: json['occupantPhone'] as String?,
  bookingId: (json['bookingId'] as num?)?.toInt(),
  vacateDate: json['vacateDate'] as String?,
  rentStatus: json['rentStatus'] as String?,
  notes: json['notes'] as String?,
  isActive: json['isActive'] as bool? ?? true,
);

Map<String, dynamic> _$BedItemDtoToJson(_BedItemDto instance) =>
    <String, dynamic>{
      'bedId': instance.bedId,
      'roomId': instance.roomId,
      'propertyId': instance.propertyId,
      'bedNumber': instance.bedNumber,
      'bedTypeId': instance.bedTypeId,
      'bedTypeName': instance.bedTypeName,
      'monthlyRent': instance.monthlyRent,
      'status': _$BedStatusEnumMap[instance.status]!,
      'occupantName': instance.occupantName,
      'occupantPhone': instance.occupantPhone,
      'bookingId': instance.bookingId,
      'vacateDate': instance.vacateDate,
      'rentStatus': instance.rentStatus,
      'notes': instance.notes,
      'isActive': instance.isActive,
    };

const _$BedStatusEnumMap = {
  BedStatus.vacant: 'vacant',
  BedStatus.occupied: 'occupied',
  BedStatus.notice: 'notice',
  BedStatus.maintenance: 'maintenance',
};

_RoomItemDto _$RoomItemDtoFromJson(Map<String, dynamic> json) => _RoomItemDto(
  roomId: (json['roomId'] as num).toInt(),
  propertyId: (json['propertyId'] as num?)?.toInt() ?? 0,
  roomNumber: json['roomNumber'] as String,
  floorId: (json['floorId'] as num?)?.toInt(),
  floorName: json['floorName'] as String? ?? 'Ground Floor',
  roomTypeId: (json['roomTypeId'] as num?)?.toInt(),
  roomTypeName: json['roomTypeName'] as String? ?? 'Standard',
  isAc: json['isAc'] as bool? ?? false,
  isAttachedBathroom: json['isAttachedBathroom'] as bool? ?? false,
  monthlyRent: (json['monthlyRent'] as num?)?.toDouble() ?? 0.0,
  securityDeposit: (json['securityDeposit'] as num?)?.toDouble() ?? 0.0,
  capacity: (json['capacity'] as num?)?.toInt() ?? 1,
  description: json['description'] as String?,
  isActive: json['isActive'] as bool? ?? true,
  beds:
      (json['beds'] as List<dynamic>?)
          ?.map((e) => BedItemDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <BedItemDto>[],
);

Map<String, dynamic> _$RoomItemDtoToJson(_RoomItemDto instance) =>
    <String, dynamic>{
      'roomId': instance.roomId,
      'propertyId': instance.propertyId,
      'roomNumber': instance.roomNumber,
      'floorId': instance.floorId,
      'floorName': instance.floorName,
      'roomTypeId': instance.roomTypeId,
      'roomTypeName': instance.roomTypeName,
      'isAc': instance.isAc,
      'isAttachedBathroom': instance.isAttachedBathroom,
      'monthlyRent': instance.monthlyRent,
      'securityDeposit': instance.securityDeposit,
      'capacity': instance.capacity,
      'description': instance.description,
      'isActive': instance.isActive,
      'beds': instance.beds,
    };

_RoomImageDto _$RoomImageDtoFromJson(Map<String, dynamic> json) =>
    _RoomImageDto(
      fileName: json['fileName'] as String,
      url: json['url'] as String,
      uploadedAt: json['uploadedAt'] as String?,
    );

Map<String, dynamic> _$RoomImageDtoToJson(_RoomImageDto instance) =>
    <String, dynamic>{
      'fileName': instance.fileName,
      'url': instance.url,
      'uploadedAt': instance.uploadedAt,
    };

_RoomCleaningLogDto _$RoomCleaningLogDtoFromJson(Map<String, dynamic> json) =>
    _RoomCleaningLogDto(
      cleaningId: (json['cleaningId'] as num?)?.toInt() ?? 0,
      roomId: (json['roomId'] as num?)?.toInt() ?? 0,
      cleanedAt: json['cleanedAt'] as String,
      cleanedBy: json['cleanedBy'] as String,
      status: json['status'] as String? ?? 'Completed',
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$RoomCleaningLogDtoToJson(_RoomCleaningLogDto instance) =>
    <String, dynamic>{
      'cleaningId': instance.cleaningId,
      'roomId': instance.roomId,
      'cleanedAt': instance.cleanedAt,
      'cleanedBy': instance.cleanedBy,
      'status': instance.status,
      'notes': instance.notes,
    };
