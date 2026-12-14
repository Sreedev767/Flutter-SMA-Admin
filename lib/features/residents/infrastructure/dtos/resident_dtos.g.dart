// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resident_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ActiveLeaveDto _$ActiveLeaveDtoFromJson(Map<String, dynamic> json) =>
    _ActiveLeaveDto(
      leaveId: (json['leaveId'] as num).toInt(),
      occupantId: (json['occupantId'] as num).toInt(),
      occupantName: json['occupantName'] as String? ?? '',
      roomNumber: json['roomNumber'] as String? ?? '',
      bedNumber: json['bedNumber'] as String? ?? '',
      fromDate: json['fromDate'] as String? ?? '',
      toDate: json['toDate'] as String? ?? '',
      reason: json['reason'] as String? ?? '',
      status: json['status'] as String? ?? 'OnLeave',
    );

Map<String, dynamic> _$ActiveLeaveDtoToJson(_ActiveLeaveDto instance) =>
    <String, dynamic>{
      'leaveId': instance.leaveId,
      'occupantId': instance.occupantId,
      'occupantName': instance.occupantName,
      'roomNumber': instance.roomNumber,
      'bedNumber': instance.bedNumber,
      'fromDate': instance.fromDate,
      'toDate': instance.toDate,
      'reason': instance.reason,
      'status': instance.status,
    };

_ResidentItemDto _$ResidentItemDtoFromJson(Map<String, dynamic> json) =>
    _ResidentItemDto(
      occupantId: (json['occupantId'] as num).toInt(),
      bookingId: (json['bookingId'] as num?)?.toInt() ?? 0,
      propertyId: (json['propertyId'] as num?)?.toInt() ?? 0,
      roomId: (json['roomId'] as num?)?.toInt() ?? 0,
      bedId: (json['bedId'] as num?)?.toInt() ?? 0,
      fullName: json['fullName'] as String,
      mobile: json['mobile'] as String? ?? '',
      email: json['email'] as String?,
      profession: json['profession'] as String?,
      roomNumber: json['roomNumber'] as String? ?? '',
      bedNumber: json['bedNumber'] as String? ?? '',
      floorName: json['floorName'] as String? ?? '',
      checkInDate: json['checkInDate'] as String? ?? '',
      checkOutDate: json['checkOutDate'] as String?,
      monthlyRent: (json['monthlyRent'] as num?)?.toDouble() ?? 0.0,
      pendingFee: (json['pendingFee'] as num?)?.toDouble() ?? 0.0,
      feeStatus: json['feeStatus'] as String? ?? 'Paid',
      isActive: json['isActive'] as bool? ?? true,
      isOnLeave: json['isOnLeave'] as bool? ?? false,
      activeLeave: json['activeLeave'] == null
          ? null
          : ActiveLeaveDto.fromJson(
              json['activeLeave'] as Map<String, dynamic>,
            ),
      maskedGovtId: json['maskedGovtId'] as String?,
      govtIdType: json['govtIdType'] as String?,
      idImagePublicId: json['idImagePublicId'] as String?,
    );

Map<String, dynamic> _$ResidentItemDtoToJson(_ResidentItemDto instance) =>
    <String, dynamic>{
      'occupantId': instance.occupantId,
      'bookingId': instance.bookingId,
      'propertyId': instance.propertyId,
      'roomId': instance.roomId,
      'bedId': instance.bedId,
      'fullName': instance.fullName,
      'mobile': instance.mobile,
      'email': instance.email,
      'profession': instance.profession,
      'roomNumber': instance.roomNumber,
      'bedNumber': instance.bedNumber,
      'floorName': instance.floorName,
      'checkInDate': instance.checkInDate,
      'checkOutDate': instance.checkOutDate,
      'monthlyRent': instance.monthlyRent,
      'pendingFee': instance.pendingFee,
      'feeStatus': instance.feeStatus,
      'isActive': instance.isActive,
      'isOnLeave': instance.isOnLeave,
      'activeLeave': instance.activeLeave,
      'maskedGovtId': instance.maskedGovtId,
      'govtIdType': instance.govtIdType,
      'idImagePublicId': instance.idImagePublicId,
    };
