import 'package:freezed_annotation/freezed_annotation.dart';

part 'room_bed_dtos.freezed.dart';
part 'room_bed_dtos.g.dart';

enum BedStatus { vacant, occupied, notice, maintenance }

extension BedStatusX on BedStatus {
  String get label => switch (this) {
    BedStatus.vacant => 'Vacant',
    BedStatus.occupied => 'Occupied',
    BedStatus.notice => 'Notice',
    BedStatus.maintenance => 'Maintenance',
  };

  String get apiValue => switch (this) {
    BedStatus.vacant => 'Vacant',
    BedStatus.occupied => 'Occupied',
    BedStatus.notice => 'Notice',
    BedStatus.maintenance => 'Maintenance',
  };
}

BedStatus parseBedStatus(
  dynamic raw, {
  bool isOccupiedFlag = false,
  bool isNoticeFlag = false,
  bool isMaintenanceFlag = false,
  String? occupantName,
  String? vacateDate,
}) {
  if (isMaintenanceFlag) return BedStatus.maintenance;
  if (isNoticeFlag) return BedStatus.notice;

  final normalized = (raw ?? '').toString().trim().toLowerCase();
  if (normalized.contains('maint') ||
      normalized.contains('repair') ||
      normalized.contains('block') ||
      normalized.contains('out of service')) {
    return BedStatus.maintenance;
  }
  if (normalized.contains('notice') ||
      normalized.contains('vacat') ||
      normalized.contains('leaving')) {
    return BedStatus.notice;
  }
  if (normalized.contains('occup') ||
      normalized.contains('book') ||
      normalized.contains('assign') ||
      normalized.contains('active') ||
      normalized.contains('filled') ||
      normalized == '1' ||
      normalized == 'true') {
    if (vacateDate != null && vacateDate.trim().isNotEmpty) {
      return BedStatus.notice;
    }
    return BedStatus.occupied;
  }
  if (normalized.contains('vacant') ||
      normalized.contains('avail') ||
      normalized.contains('free') ||
      normalized.contains('empty') ||
      normalized == '0' ||
      normalized == 'false') {
    return BedStatus.vacant;
  }

  if (vacateDate != null && vacateDate.trim().isNotEmpty) {
    return BedStatus.notice;
  }
  if (isOccupiedFlag || (occupantName != null && occupantName.trim().isNotEmpty)) {
    return BedStatus.occupied;
  }
  return BedStatus.vacant;
}

int _readInt(Map<String, dynamic> map, List<String> keys, {int fallback = 0}) {
  for (final key in keys) {
    final v = _lookupCaseInsensitive(map, key);
    if (v == null) continue;
    if (v is int) return v;
    if (v is num) return v.toInt();
    final parsed = int.tryParse(v.toString().trim());
    if (parsed != null) return parsed;
    final parsedDouble = double.tryParse(v.toString().trim());
    if (parsedDouble != null) return parsedDouble.toInt();
  }
  return fallback;
}

int? _readNullableInt(Map<String, dynamic> map, List<String> keys) {
  for (final key in keys) {
    final v = _lookupCaseInsensitive(map, key);
    if (v == null) continue;
    if (v is int) return v;
    if (v is num) return v.toInt();
    final parsed = int.tryParse(v.toString().trim());
    if (parsed != null) return parsed;
  }
  return null;
}

double _readDouble(
  Map<String, dynamic> map,
  List<String> keys, {
  double fallback = 0.0,
}) {
  for (final key in keys) {
    final v = _lookupCaseInsensitive(map, key);
    if (v == null) continue;
    if (v is num) return v.toDouble();
    final parsed = double.tryParse(v.toString().replaceAll(',', '').trim());
    if (parsed != null) return parsed;
  }
  return fallback;
}

String _readString(
  Map<String, dynamic> map,
  List<String> keys, {
  String fallback = '',
}) {
  for (final key in keys) {
    final v = _lookupCaseInsensitive(map, key);
    if (v == null) continue;
    final s = v.toString().trim();
    if (s.isNotEmpty && s.toLowerCase() != 'null') return s;
  }
  return fallback;
}

String? _readNullableString(Map<String, dynamic> map, List<String> keys) {
  final s = _readString(map, keys);
  return s.isEmpty ? null : s;
}

bool _readBool(
  Map<String, dynamic> map,
  List<String> keys, {
  bool fallback = false,
}) {
  for (final key in keys) {
    final v = _lookupCaseInsensitive(map, key);
    if (v == null) continue;
    if (v is bool) return v;
    if (v is num) return v != 0;
    final s = v.toString().trim().toLowerCase();
    if (s == 'true' || s == '1' || s == 'yes' || s == 'y' || s == 'ac') {
      return true;
    }
    if (s == 'false' || s == '0' || s == 'no' || s == 'n' || s == 'non-ac') {
      return false;
    }
  }
  return fallback;
}

dynamic _lookupCaseInsensitive(Map<String, dynamic> map, String key) {
  if (map.containsKey(key)) return map[key];
  final lower = key.toLowerCase();
  for (final entry in map.entries) {
    if (entry.key.toLowerCase() == lower) {
      return entry.value;
    }
  }
  return null;
}

@freezed
abstract class FloorDto with _$FloorDto {
  const factory FloorDto({
    required int floorId,
    required String floorName,
    @Default(0) int floorNumber,
    @Default(0) int propertyId,
  }) = _FloorDto;

  factory FloorDto.fromJson(Map<String, dynamic> json) =>
      _$FloorDtoFromJson(json);

  factory FloorDto.fromApiMap(Map<String, dynamic> map) {
    final id = _readInt(map, ['floorId', 'FloorId', 'id', 'Id']);
    final number = _readInt(map, [
      'floorNumber',
      'FloorNumber',
      'floorNo',
      'FloorNo',
      'sortOrder',
    ], fallback: id);
    final name = _readString(map, [
      'floorName',
      'FloorName',
      'name',
      'Name',
      'title',
    ], fallback: number == 0 ? 'Ground Floor' : 'Floor $number');
    return FloorDto(
      floorId: id,
      floorName: name,
      floorNumber: number,
      propertyId: _readInt(map, ['propertyId', 'PropertyId']),
    );
  }
}

@freezed
abstract class RoomTypeDto with _$RoomTypeDto {
  const factory RoomTypeDto({
    required int roomTypeId,
    required String roomTypeName,
    @Default(1) int capacity,
    @Default(0.0) double defaultRent,
    @Default(false) bool isAc,
  }) = _RoomTypeDto;

  factory RoomTypeDto.fromJson(Map<String, dynamic> json) =>
      _$RoomTypeDtoFromJson(json);

  factory RoomTypeDto.fromApiMap(Map<String, dynamic> map) {
    final name = _readString(map, [
      'roomTypeName',
      'RoomTypeName',
      'roomType',
      'RoomType',
      'name',
      'Name',
    ], fallback: 'Standard');
    final isAc = _readBool(
      map,
      ['isAc', 'IsAC', 'isAC', 'hasAc', 'acType'],
      fallback: name.toLowerCase().contains('ac') &&
          !name.toLowerCase().contains('non-ac') &&
          !name.toLowerCase().contains('non ac'),
    );
    return RoomTypeDto(
      roomTypeId: _readInt(map, ['roomTypeId', 'RoomTypeId', 'id', 'Id']),
      roomTypeName: name,
      capacity: _readInt(map, [
        'capacity',
        'Capacity',
        'sharingCount',
        'bedCount',
        'maxBeds',
      ], fallback: 1),
      defaultRent: _readDouble(map, [
        'defaultRent',
        'monthlyRent',
        'MonthlyRent',
        'price',
        'Price',
        'rent',
      ]),
      isAc: isAc,
    );
  }
}

@freezed
abstract class BedTypeDto with _$BedTypeDto {
  const factory BedTypeDto({
    required int bedTypeId,
    required String bedTypeName,
  }) = _BedTypeDto;

  factory BedTypeDto.fromJson(Map<String, dynamic> json) =>
      _$BedTypeDtoFromJson(json);

  factory BedTypeDto.fromApiMap(Map<String, dynamic> map) {
    return BedTypeDto(
      bedTypeId: _readInt(map, ['bedTypeId', 'BedTypeId', 'id', 'Id']),
      bedTypeName: _readString(map, [
        'bedTypeName',
        'BedTypeName',
        'bedType',
        'BedType',
        'name',
        'Name',
      ], fallback: 'Single Bed'),
    );
  }
}

@freezed
abstract class RoomPriceDto with _$RoomPriceDto {
  const factory RoomPriceDto({
    @Default(0) int priceId,
    @Default(0) int roomTypeId,
    @Default(0) int bedTypeId,
    @Default(0.0) double monthlyRent,
    @Default(0.0) double dailyRent,
    @Default(0.0) double securityDeposit,
  }) = _RoomPriceDto;

  factory RoomPriceDto.fromJson(Map<String, dynamic> json) =>
      _$RoomPriceDtoFromJson(json);

  factory RoomPriceDto.fromApiMap(Map<String, dynamic> map) {
    return RoomPriceDto(
      priceId: _readInt(map, ['priceId', 'PriceId', 'roomPriceId', 'id']),
      roomTypeId: _readInt(map, ['roomTypeId', 'RoomTypeId']),
      bedTypeId: _readInt(map, ['bedTypeId', 'BedTypeId']),
      monthlyRent: _readDouble(map, [
        'monthlyRent',
        'MonthlyRent',
        'monthlyPrice',
        'price',
        'Price',
        'rent',
      ]),
      dailyRent: _readDouble(map, ['dailyRent', 'DailyRent', 'dailyPrice']),
      securityDeposit: _readDouble(map, [
        'securityDeposit',
        'SecurityDeposit',
        'deposit',
      ]),
    );
  }
}

@freezed
abstract class BedItemDto with _$BedItemDto {
  const BedItemDto._();

  const factory BedItemDto({
    required int bedId,
    required int roomId,
    @Default(0) int propertyId,
    required String bedNumber,
    int? bedTypeId,
    @Default('Single Bed') String bedTypeName,
    @Default(0.0) double monthlyRent,
    @Default(BedStatus.vacant) BedStatus status,
    String? occupantName,
    String? occupantPhone,
    int? bookingId,
    String? vacateDate,
    String? rentStatus,
    String? notes,
    @Default(true) bool isActive,
  }) = _BedItemDto;

  factory BedItemDto.fromJson(Map<String, dynamic> json) =>
      _$BedItemDtoFromJson(json);

  factory BedItemDto.fromApiMap(
    Map<String, dynamic> map, {
    int fallbackRoomId = 0,
    int fallbackPropertyId = 0,
  }) {
    final occupant = _readNullableString(map, [
      'occupantName',
      'OccupantName',
      'guestName',
      'GuestName',
      'tenantName',
      'TenantName',
      'customerName',
    ]);
    final vacateDate = _readNullableString(map, [
      'vacateDate',
      'VacateDate',
      'noticeDate',
      'NoticeDate',
      'expectedCheckOutDate',
      'checkOutDate',
    ]);
    final status = parseBedStatus(
      _lookupCaseInsensitive(map, 'bedStatus') ??
          _lookupCaseInsensitive(map, 'status') ??
          _lookupCaseInsensitive(map, 'occupancyStatus') ??
          _lookupCaseInsensitive(map, 'availabilityStatus'),
      isOccupiedFlag: _readBool(map, ['isOccupied', 'IsOccupied']),
      isNoticeFlag: _readBool(map, ['isOnNotice', 'IsOnNotice', 'onNotice']),
      isMaintenanceFlag: _readBool(map, [
        'isUnderMaintenance',
        'IsUnderMaintenance',
        'inMaintenance',
      ]),
      occupantName: occupant,
      vacateDate: vacateDate,
    );

    final bedId = _readInt(map, ['bedId', 'BedId', 'id', 'Id']);
    return BedItemDto(
      bedId: bedId,
      roomId: _readInt(
        map,
        ['roomId', 'RoomId'],
        fallback: fallbackRoomId,
      ),
      propertyId: _readInt(
        map,
        ['propertyId', 'PropertyId'],
        fallback: fallbackPropertyId,
      ),
      bedNumber: _readString(map, [
        'bedNumber',
        'BedNumber',
        'bedCode',
        'BedCode',
        'bedName',
        'BedName',
        'name',
      ], fallback: 'B$bedId'),
      bedTypeId: _readNullableInt(map, ['bedTypeId', 'BedTypeId']),
      bedTypeName: _readString(map, [
        'bedTypeName',
        'BedTypeName',
        'bedType',
        'BedType',
      ], fallback: 'Single Bed'),
      monthlyRent: _readDouble(map, [
        'monthlyRent',
        'MonthlyRent',
        'rent',
        'Rent',
        'price',
        'Price',
        'tariff',
      ]),
      status: status,
      occupantName: occupant,
      occupantPhone: _readNullableString(map, [
        'occupantPhone',
        'guestPhone',
        'tenantPhone',
        'mobileNumber',
        'phone',
      ]),
      bookingId: _readNullableInt(map, ['bookingId', 'BookingId', 'activeBookingId']),
      vacateDate: vacateDate,
      rentStatus: _readNullableString(map, [
        'rentStatus',
        'RentStatus',
        'paymentStatus',
        'PaymentStatus',
      ]),
      notes: _readNullableString(map, ['notes', 'Notes', 'remarks', 'description']),
      isActive: _readBool(map, ['isActive', 'IsActive'], fallback: true),
    );
  }

  /// Short occupant initials (e.g. "Aarav Sharma" -> "AS") for compact bed tile.
  String get occupantInitials {
    final name = occupantName?.trim() ?? '';
    if (name.isEmpty) return '';
    final parts = name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) {
      return parts.first.length >= 2
          ? parts.first.substring(0, 2).toUpperCase()
          : parts.first.toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

@freezed
abstract class RoomItemDto with _$RoomItemDto {
  const RoomItemDto._();

  const factory RoomItemDto({
    required int roomId,
    @Default(0) int propertyId,
    required String roomNumber,
    int? floorId,
    @Default('Ground Floor') String floorName,
    int? roomTypeId,
    @Default('Standard') String roomTypeName,
    @Default(false) bool isAc,
    @Default(false) bool isAttachedBathroom,
    @Default(0.0) double monthlyRent,
    @Default(0.0) double securityDeposit,
    @Default(1) int capacity,
    String? description,
    @Default(true) bool isActive,
    @Default(<BedItemDto>[]) List<BedItemDto> beds,
  }) = _RoomItemDto;

  factory RoomItemDto.fromJson(Map<String, dynamic> json) =>
      _$RoomItemDtoFromJson(json);

  factory RoomItemDto.fromApiMap(
    Map<String, dynamic> map, {
    int fallbackPropertyId = 0,
  }) {
    final roomId = _readInt(map, ['roomId', 'RoomId', 'id', 'Id']);
    final propId = _readInt(
      map,
      ['propertyId', 'PropertyId'],
      fallback: fallbackPropertyId,
    );
    final roomTypeName = _readString(map, [
      'roomTypeName',
      'RoomTypeName',
      'roomType',
      'RoomType',
      'typeName',
    ], fallback: 'Standard');

    final rawBeds =
        _lookupCaseInsensitive(map, 'beds') ??
        _lookupCaseInsensitive(map, 'bedList');
    final parsedBeds = <BedItemDto>[];
    if (rawBeds is List) {
      for (final item in rawBeds) {
        if (item is Map) {
          parsedBeds.add(
            BedItemDto.fromApiMap(
              Map<String, dynamic>.from(item),
              fallbackRoomId: roomId,
              fallbackPropertyId: propId,
            ),
          );
        }
      }
    }

    final isAc = _readBool(
      map,
      ['isAc', 'IsAC', 'isAC', 'hasAc', 'acAvailable'],
      fallback: roomTypeName.toLowerCase().contains('ac') &&
          !roomTypeName.toLowerCase().contains('non-ac') &&
          !roomTypeName.toLowerCase().contains('non ac'),
    );

    final floorId = _readNullableInt(map, ['floorId', 'FloorId', 'floorNo']);
    final floorName = _readString(map, [
      'floorName',
      'FloorName',
      'floor',
      'Floor',
    ], fallback: floorId != null ? 'Floor $floorId' : 'Ground Floor');

    return RoomItemDto(
      roomId: roomId,
      propertyId: propId,
      roomNumber: _readString(map, [
        'roomNumber',
        'RoomNumber',
        'roomNo',
        'RoomNo',
        'roomName',
        'RoomName',
        'name',
      ], fallback: 'Room $roomId'),
      floorId: floorId,
      floorName: floorName,
      roomTypeId: _readNullableInt(map, ['roomTypeId', 'RoomTypeId']),
      roomTypeName: roomTypeName,
      isAc: isAc,
      isAttachedBathroom: _readBool(map, [
        'isAttachedBathroom',
        'IsAttachedBathroom',
        'attachedBathroom',
        'AttachedBathroom',
        'hasAttachedBathroom',
      ]),
      monthlyRent: _readDouble(map, [
        'monthlyRent',
        'MonthlyRent',
        'totalPrice',
        'TotalPrice',
        'rent',
        'Rent',
        'price',
        'Price',
        'tariff',
        'basePrice',
      ]),
      securityDeposit: _readDouble(map, [
        'securityDeposit',
        'SecurityDeposit',
        'deposit',
        'Deposit',
        'advanceDeposit',
      ]),
      capacity: _readInt(map, [
        'occupancy',
        'Occupancy',
        'capacity',
        'Capacity',
        'bedCount',
        'totalBeds',
        'TotalBeds',
        'maxOccupancy',
      ], fallback: parsedBeds.isNotEmpty ? parsedBeds.length : 1),
      description: _readNullableString(map, [
        'description',
        'Description',
        'remarks',
        'notes',
      ]),
      isActive: _readBool(map, ['isActive', 'IsActive'], fallback: true),
      beds: parsedBeds,
    );
  }

  int get vacantCount => beds.where((b) => b.status == BedStatus.vacant).length;
  int get occupiedCount =>
      beds.where((b) => b.status == BedStatus.occupied).length;
  int get noticeCount => beds.where((b) => b.status == BedStatus.notice).length;
  int get maintenanceCount =>
      beds.where((b) => b.status == BedStatus.maintenance).length;
}

@freezed
abstract class RoomImageDto with _$RoomImageDto {
  const factory RoomImageDto({
    required String fileName,
    required String url,
    String? uploadedAt,
  }) = _RoomImageDto;

  factory RoomImageDto.fromJson(Map<String, dynamic> json) =>
      _$RoomImageDtoFromJson(json);

  factory RoomImageDto.fromApiMap(Map<String, dynamic> map) {
    final url = _readString(map, [
      'url',
      'Url',
      'imageUrl',
      'ImageUrl',
      'signedUrl',
      'filePath',
      'path',
    ]);
    final name = _readString(map, [
      'fileName',
      'FileName',
      'name',
      'Name',
      'imageName',
    ], fallback: url.split('/').last);
    return RoomImageDto(
      fileName: name,
      url: url,
      uploadedAt: _readNullableString(map, [
        'uploadedAt',
        'createdAt',
        'CreatedDate',
        'uploadedDate',
      ]),
    );
  }
}

@freezed
abstract class RoomCleaningLogDto with _$RoomCleaningLogDto {
  const factory RoomCleaningLogDto({
    @Default(0) int cleaningId,
    @Default(0) int roomId,
    required String cleanedAt,
    required String cleanedBy,
    @Default('Completed') String status,
    String? notes,
  }) = _RoomCleaningLogDto;

  factory RoomCleaningLogDto.fromJson(Map<String, dynamic> json) =>
      _$RoomCleaningLogDtoFromJson(json);

  factory RoomCleaningLogDto.fromApiMap(Map<String, dynamic> map) {
    return RoomCleaningLogDto(
      cleaningId: _readInt(map, [
        'cleaningId',
        'CleaningId',
        'historyId',
        'id',
      ]),
      roomId: _readInt(map, ['roomId', 'RoomId']),
      cleanedAt: _readString(map, [
        'cleanedAt',
        'CleanedAt',
        'cleaningDate',
        'CleaningDate',
        'completedAt',
        'createdAt',
        'date',
      ], fallback: 'Recent'),
      cleanedBy: _readString(map, [
        'cleanedBy',
        'CleanedBy',
        'staffName',
        'StaffName',
        'assignedTo',
        'housekeeper',
      ], fallback: 'Housekeeping Staff'),
      status: _readString(map, [
        'status',
        'Status',
        'cleaningStatus',
      ], fallback: 'Completed'),
      notes: _readNullableString(map, [
        'notes',
        'Notes',
        'remarks',
        'Remarks',
        'comments',
      ]),
    );
  }
}

class FeeTypeDto {
  final int feeTypeId;
  final String feeTypeName;
  final int propertyId;

  const FeeTypeDto({
    required this.feeTypeId,
    required this.feeTypeName,
    this.propertyId = 0,
  });

  factory FeeTypeDto.fromApiMap(Map<String, dynamic> map) {
    return FeeTypeDto(
      feeTypeId: _readInt(map, ['feeTypeId', 'FeeTypeId', 'id', 'Id']),
      feeTypeName: _readString(map, [
        'feeTypeName',
        'FeeTypeName',
        'name',
        'Name',
      ]),
      propertyId: _readInt(map, ['propertyId', 'PropertyId', 'PropertyID']),
    );
  }
}

class RoomMasterLookupsDto {
  final List<FloorDto> floors;
  final List<RoomTypeDto> roomTypes;
  final List<BedTypeDto> bedTypes;
  final List<RoomPriceDto> roomPrices;
  final List<FeeTypeDto> feeTypes;

  const RoomMasterLookupsDto({
    this.floors = const <FloorDto>[],
    this.roomTypes = const <RoomTypeDto>[],
    this.bedTypes = const <BedTypeDto>[],
    this.roomPrices = const <RoomPriceDto>[],
    this.feeTypes = const <FeeTypeDto>[],
  });

  int? get monthlyFeeTypeId {
    for (final f in feeTypes) {
      if (f.feeTypeName.toLowerCase().contains('month')) return f.feeTypeId;
    }
    return feeTypes.isNotEmpty ? feeTypes.first.feeTypeId : null;
  }

  int? get dailyFeeTypeId {
    for (final f in feeTypes) {
      if (f.feeTypeName.toLowerCase().contains('day') ||
          f.feeTypeName.toLowerCase().contains('daily')) {
        return f.feeTypeId;
      }
    }
    return null;
  }

  RoomMasterLookupsDto copyWith({
    List<FloorDto>? floors,
    List<RoomTypeDto>? roomTypes,
    List<BedTypeDto>? bedTypes,
    List<RoomPriceDto>? roomPrices,
    List<FeeTypeDto>? feeTypes,
  }) {
    return RoomMasterLookupsDto(
      floors: floors ?? this.floors,
      roomTypes: roomTypes ?? this.roomTypes,
      bedTypes: bedTypes ?? this.bedTypes,
      roomPrices: roomPrices ?? this.roomPrices,
      feeTypes: feeTypes ?? this.feeTypes,
    );
  }
}

class RoomsBoardBundle {
  final List<RoomItemDto> rooms;
  final RoomMasterLookupsDto lookups;

  const RoomsBoardBundle({
    required this.rooms,
    required this.lookups,
  });
}

class UpsertRoomPayload {
  final int? roomId;
  final int propertyId;
  final String roomNumber;
  final int? floorId;
  final int? roomTypeId;
  final bool isAc;
  final bool isAttachedBathroom;
  final bool isAvailable;
  final double monthlyRent;
  final double securityDeposit;
  final int capacity;
  final String? description;
  final int? createdBy;
  final int? monthlyFeeTypeId;

  const UpsertRoomPayload({
    this.roomId,
    required this.propertyId,
    required this.roomNumber,
    this.floorId,
    this.roomTypeId,
    this.isAc = false,
    this.isAttachedBathroom = false,
    this.isAvailable = true,
    required this.monthlyRent,
    this.securityDeposit = 0,
    this.capacity = 1,
    this.description,
    this.createdBy,
    this.monthlyFeeTypeId,
  });

  /// Exact SQL Server `OPENJSON` payload matching both `dbo.App_InsertRoom`
  /// and `dbo.App_UpdateRoom` (`$.propertyId`, `$.roomNumber`, `$.floor`,
  /// `$.occupancy`, `$.roomType`, `$.isAttachedBathroom`, `$.isAvailable`,
  /// `$.isAc`, `$.fees`, `$.securityDeposit`, `$.createdBy`, `$.RoomPrice`).
  Map<String, dynamic> toApiMap() {
    final safeOccupancy = capacity > 0 ? capacity : 1;
    final roomPrices = <Map<String, dynamic>>[];
    if (monthlyRent > 0 && monthlyFeeTypeId != null && monthlyFeeTypeId! > 0) {
      roomPrices.add(<String, dynamic>{
        'feeTypeId': monthlyFeeTypeId,
        'feeTypeName': 'Monthly',
        'price': monthlyRent.toStringAsFixed(2),
        'startDate': '1900-01-01',
        'endDate': '1900-01-01',
      });
    }

    return <String, dynamic>{
      'roomId': (roomId != null && roomId! > 0) ? roomId : 0,
      'propertyId': propertyId,
      'roomNumber': roomNumber.trim(),
      if (floorId != null && floorId! > 0) 'floor': floorId.toString(),
      if (floorId != null && floorId! > 0) 'floorId': floorId,
      if (roomTypeId != null && roomTypeId! > 0) 'roomType': roomTypeId,
      if (roomTypeId != null && roomTypeId! > 0) 'roomTypeId': roomTypeId,
      'occupancy': safeOccupancy,
      'capacity': safeOccupancy,
      'isAttachedBathroom': isAttachedBathroom,
      'isAvailable': isAvailable,
      'isAc': isAc,
      'isAC': isAc,
      'fees': monthlyRent,
      'monthlyRent': monthlyRent,
      'securityDeposit': securityDeposit,
      'createdBy': createdBy ?? 0,
      if (description != null && description!.trim().isNotEmpty)
        'description': description!.trim(),
      if (roomPrices.isNotEmpty) 'RoomPrice': roomPrices,
    };
  }
}

class UpsertBedPayload {
  final int? bedId;
  final int propertyId;
  final int roomId;
  final String bedNumber;
  final int? bedTypeId;
  final double monthlyRent;
  final BedStatus status;
  final String? notes;

  const UpsertBedPayload({
    this.bedId,
    required this.propertyId,
    required this.roomId,
    required this.bedNumber,
    this.bedTypeId,
    required this.monthlyRent,
    this.status = BedStatus.vacant,
    this.notes,
  });

  /// Exact SQL Server `OPENJSON` payload matching both `dbo.App_InsertBed`
  /// (`$.roomId`, `$.bedNumber`, `$.isActive`) and `dbo.App_UpdateBed`
  /// (`$.bedId`, `$.roomId`, `$.bedNumber`, `$.isAvailable`).
  Map<String, dynamic> toApiMap() {
    final available = status != BedStatus.maintenance;
    return <String, dynamic>{
      if (bedId != null && bedId! > 0) 'bedId': bedId,
      'propertyId': propertyId,
      'roomId': roomId,
      'bedNumber': bedNumber.trim(),
      if (bedTypeId != null) 'bedTypeId': bedTypeId,
      'monthlyRent': monthlyRent,
      'isActive': available,
      'isAvailable': available,
      'status': status.apiValue,
      'isUnderMaintenance': status == BedStatus.maintenance,
      if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
    };
  }
}
