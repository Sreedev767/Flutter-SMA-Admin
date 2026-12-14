// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'property_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PropertyTypeDto _$PropertyTypeDtoFromJson(Map<String, dynamic> json) =>
    _PropertyTypeDto(
      propertyTypeId: (json['propertyTypeId'] as num).toInt(),
      propertyTypeName: json['propertyTypeName'] as String,
      description: json['description'] as String?,
    );

Map<String, dynamic> _$PropertyTypeDtoToJson(_PropertyTypeDto instance) =>
    <String, dynamic>{
      'propertyTypeId': instance.propertyTypeId,
      'propertyTypeName': instance.propertyTypeName,
      'description': instance.description,
    };

_PropertyItemDto _$PropertyItemDtoFromJson(Map<String, dynamic> json) =>
    _PropertyItemDto(
      propertyId: (json['propertyId'] as num).toInt(),
      propertyName: json['propertyName'] as String,
      propertyTypeId: (json['propertyTypeId'] as num?)?.toInt(),
      propertyTypeName: json['propertyTypeName'] as String? ?? 'PG / Hostel',
      address: json['address'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      contactNumber: json['contactNumber'] as String?,
      email: json['email'] as String?,
      houseRules: json['houseRules'] as String?,
      defaultNoticePeriodDays:
          (json['defaultNoticePeriodDays'] as num?)?.toInt() ?? 30,
      gstin: json['gstin'] as String?,
      totalRooms: (json['totalRooms'] as num?)?.toInt() ?? 0,
      totalBeds: (json['totalBeds'] as num?)?.toInt() ?? 0,
      isActive: json['isActive'] as bool? ?? true,
    );

Map<String, dynamic> _$PropertyItemDtoToJson(_PropertyItemDto instance) =>
    <String, dynamic>{
      'propertyId': instance.propertyId,
      'propertyName': instance.propertyName,
      'propertyTypeId': instance.propertyTypeId,
      'propertyTypeName': instance.propertyTypeName,
      'address': instance.address,
      'city': instance.city,
      'state': instance.state,
      'contactNumber': instance.contactNumber,
      'email': instance.email,
      'houseRules': instance.houseRules,
      'defaultNoticePeriodDays': instance.defaultNoticePeriodDays,
      'gstin': instance.gstin,
      'totalRooms': instance.totalRooms,
      'totalBeds': instance.totalBeds,
      'isActive': instance.isActive,
    };
