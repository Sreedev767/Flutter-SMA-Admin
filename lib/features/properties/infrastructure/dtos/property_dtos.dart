import 'package:freezed_annotation/freezed_annotation.dart';

part 'property_dtos.freezed.dart';
part 'property_dtos.g.dart';

dynamic _lookupCI(Map<String, dynamic> map, String key) {
  if (map.containsKey(key)) return map[key];
  final lower = key.toLowerCase();
  for (final entry in map.entries) {
    if (entry.key.toLowerCase() == lower) return entry.value;
  }
  return null;
}

int _readInt(Map<String, dynamic> map, List<String> keys, {int fallback = 0}) {
  for (final key in keys) {
    final v = _lookupCI(map, key);
    if (v == null) continue;
    if (v is int) return v;
    if (v is num) return v.toInt();
    final parsed = int.tryParse(v.toString().trim());
    if (parsed != null) return parsed;
  }
  return fallback;
}

int? _readNullableInt(Map<String, dynamic> map, List<String> keys) {
  for (final key in keys) {
    final v = _lookupCI(map, key);
    if (v == null) continue;
    if (v is int) return v;
    if (v is num) return v.toInt();
    final parsed = int.tryParse(v.toString().trim());
    if (parsed != null) return parsed;
  }
  return null;
}

String _readString(
  Map<String, dynamic> map,
  List<String> keys, {
  String fallback = '',
}) {
  for (final key in keys) {
    final v = _lookupCI(map, key);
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
  bool fallback = true,
}) {
  for (final key in keys) {
    final v = _lookupCI(map, key);
    if (v == null) continue;
    if (v is bool) return v;
    if (v is num) return v != 0;
    final s = v.toString().trim().toLowerCase();
    if (s == 'true' || s == '1' || s == 'yes') return true;
    if (s == 'false' || s == '0' || s == 'no') return false;
  }
  return fallback;
}

@freezed
abstract class PropertyTypeDto with _$PropertyTypeDto {
  const factory PropertyTypeDto({
    required int propertyTypeId,
    required String propertyTypeName,
    String? description,
  }) = _PropertyTypeDto;

  factory PropertyTypeDto.fromJson(Map<String, dynamic> json) =>
      _$PropertyTypeDtoFromJson(json);

  factory PropertyTypeDto.fromApiMap(Map<String, dynamic> map) {
    return PropertyTypeDto(
      propertyTypeId: _readInt(map, [
        'propertyTypeId',
        'PropertyTypeId',
        'id',
        'Id',
      ]),
      propertyTypeName: _readString(map, [
        'propertyTypeName',
        'PropertyTypeName',
        'typeName',
        'name',
        'Name',
      ], fallback: 'PG / Hostel'),
      description: _readNullableString(map, ['description', 'Description']),
    );
  }
}

@freezed
abstract class PropertyItemDto with _$PropertyItemDto {
  const factory PropertyItemDto({
    required int propertyId,
    required String propertyName,
    int? propertyTypeId,
    @Default('PG / Hostel') String propertyTypeName,
    String? address,
    String? city,
    String? state,
    String? contactNumber,
    String? email,
    String? houseRules,
    @Default(30) int defaultNoticePeriodDays,
    String? gstin,
    @Default(0) int totalRooms,
    @Default(0) int totalBeds,
    @Default(true) bool isActive,
  }) = _PropertyItemDto;

  factory PropertyItemDto.fromJson(Map<String, dynamic> json) =>
      _$PropertyItemDtoFromJson(json);

  factory PropertyItemDto.fromApiMap(Map<String, dynamic> map) {
    final id = _readInt(map, ['propertyId', 'PropertyId', 'id', 'Id']);
    return PropertyItemDto(
      propertyId: id,
      propertyName: _readString(map, [
        'propertyName',
        'PropertyName',
        'name',
        'Name',
      ], fallback: 'Property #$id'),
      propertyTypeId: _readNullableInt(map, [
        'propertyTypeId',
        'PropertyTypeId',
      ]),
      propertyTypeName: _readString(map, [
        'propertyTypeName',
        'PropertyTypeName',
        'propertyType',
        'PropertyType',
        'typeName',
      ], fallback: 'PG / Hostel'),
      address: _readNullableString(map, [
        'address',
        'Address',
        'propertyAddress',
        'PropertyAddress',
      ]),
      city: _readNullableString(map, ['city', 'City']),
      state: _readNullableString(map, ['state', 'State']),
      contactNumber: _readNullableString(map, [
        'contactNumber',
        'ContactNumber',
        'phone',
        'mobileNumber',
      ]),
      email: _readNullableString(map, ['email', 'Email']),
      houseRules: _readNullableString(map, [
        'houseRules',
        'HouseRules',
        'rules',
      ]),
      defaultNoticePeriodDays: _readInt(map, [
        'defaultNoticePeriodDays',
        'DefaultNoticePeriodDays',
        'noticePeriodDays',
      ], fallback: 30),
      gstin: _readNullableString(map, ['gstin', 'GSTIN', 'Gstin']),
      totalRooms: _readInt(map, ['totalRooms', 'TotalRooms', 'roomCount']),
      totalBeds: _readInt(map, ['totalBeds', 'TotalBeds', 'bedCount']),
      isActive: _readBool(map, ['isActive', 'IsActive'], fallback: true),
    );
  }
}

class CreatePropertyPayload {
  final String propertyName;
  final int? propertyTypeId;
  final String? address;
  final String? city;
  final String? state;
  final String? contactNumber;
  final String? email;
  final String? houseRules;
  final int defaultNoticePeriodDays;
  final String? gstin;

  const CreatePropertyPayload({
    required this.propertyName,
    this.propertyTypeId,
    this.address,
    this.city,
    this.state,
    this.contactNumber,
    this.email,
    this.houseRules,
    this.defaultNoticePeriodDays = 30,
    this.gstin,
  });

  Map<String, dynamic> toApiMap() {
    return <String, dynamic>{
      'propertyName': propertyName.trim(),
      if (propertyTypeId != null && propertyTypeId! > 0)
        'propertyTypeId': propertyTypeId,
      if (address != null && address!.trim().isNotEmpty)
        'address': address!.trim(),
      if (city != null && city!.trim().isNotEmpty) 'city': city!.trim(),
      if (state != null && state!.trim().isNotEmpty) 'state': state!.trim(),
      if (contactNumber != null && contactNumber!.trim().isNotEmpty)
        'contactNumber': contactNumber!.trim(),
      if (email != null && email!.trim().isNotEmpty) 'email': email!.trim(),
      if (houseRules != null && houseRules!.trim().isNotEmpty)
        'houseRules': houseRules!.trim(),
      'defaultNoticePeriodDays': defaultNoticePeriodDays,
      if (gstin != null && gstin!.trim().isNotEmpty)
        'gstin': gstin!.trim().toUpperCase(),
    };
  }
}

/// Direct JSON body matching `.NET` `UpdatePropertyRequest` for
/// `PUT /api/Property/UpdateProperty`.
class UpdatePropertyPayload {
  final int propertyId;
  final String propertyName;
  final int? propertyTypeId;
  final String? address;
  final String? city;
  final String? state;
  final String? contactNumber;
  final String? email;
  final String? houseRules;
  final int? defaultNoticePeriodDays;
  final String? gstin;

  const UpdatePropertyPayload({
    required this.propertyId,
    required this.propertyName,
    this.propertyTypeId,
    this.address,
    this.city,
    this.state,
    this.contactNumber,
    this.email,
    this.houseRules,
    this.defaultNoticePeriodDays,
    this.gstin,
  });

  Map<String, dynamic> toRequestJson() {
    return <String, dynamic>{
      'propertyId': propertyId,
      'propertyName': propertyName.trim(),
      if (propertyTypeId != null && propertyTypeId! > 0)
        'propertyTypeId': propertyTypeId,
      if (address != null) 'address': address!.trim(),
      if (city != null && city!.trim().isNotEmpty) 'city': city!.trim(),
      if (state != null && state!.trim().isNotEmpty) 'state': state!.trim(),
      if (contactNumber != null && contactNumber!.trim().isNotEmpty)
        'contactNumber': contactNumber!.trim(),
      if (email != null && email!.trim().isNotEmpty) 'email': email!.trim(),
      if (houseRules != null) 'houseRules': houseRules!.trim(),
      if (defaultNoticePeriodDays != null)
        'defaultNoticePeriodDays': defaultNoticePeriodDays,
      if (gstin != null) 'gstin': gstin!.trim().toUpperCase(),
    };
  }
}
