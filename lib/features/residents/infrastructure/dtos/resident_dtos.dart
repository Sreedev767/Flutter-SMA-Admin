import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../bookings/domain/services/deposit_settlement_calculator.dart';

part 'resident_dtos.freezed.dart';
part 'resident_dtos.g.dart';

enum ResidentFilter { all, rentDue, onLeave, paid }

extension ResidentFilterX on ResidentFilter {
  String get label => switch (this) {
    ResidentFilter.all => 'All',
    ResidentFilter.rentDue => 'Rent Due',
    ResidentFilter.onLeave => 'On Leave',
    ResidentFilter.paid => 'Paid',
  };
}

dynamic _ci(Map<String, dynamic> map, String key) {
  if (map.containsKey(key)) return map[key];
  final lower = key.toLowerCase();
  for (final entry in map.entries) {
    if (entry.key.toLowerCase() == lower) return entry.value;
  }
  return null;
}

int _readInt(Map<String, dynamic> map, List<String> keys, {int fallback = 0}) {
  for (final k in keys) {
    final v = _ci(map, k);
    if (v == null) continue;
    if (v is int) return v;
    if (v is num) return v.toInt();
    final parsed = int.tryParse(v.toString().trim());
    if (parsed != null) return parsed;
  }
  return fallback;
}

int? _readNullableInt(Map<String, dynamic> map, List<String> keys) {
  for (final k in keys) {
    final v = _ci(map, k);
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
  for (final k in keys) {
    final v = _ci(map, k);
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
  for (final k in keys) {
    final v = _ci(map, k);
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
  for (final k in keys) {
    final v = _ci(map, k);
    if (v == null) continue;
    if (v is bool) return v;
    if (v is num) return v != 0;
    final s = v.toString().trim().toLowerCase();
    if (s == 'true' || s == '1' || s == 'yes') return true;
    if (s == 'false' || s == '0' || s == 'no') return false;
  }
  return fallback;
}

String formatResidentDateOnly(String? raw) {
  if (raw == null || raw.trim().isEmpty) return '—';
  final dt = DateTime.tryParse(raw.trim());
  if (dt == null) return raw.trim();
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
}

@freezed
abstract class ActiveLeaveDto with _$ActiveLeaveDto {
  const ActiveLeaveDto._();

  const factory ActiveLeaveDto({
    required int leaveId,
    required int occupantId,
    @Default('') String occupantName,
    @Default('') String roomNumber,
    @Default('') String bedNumber,
    @Default('') String fromDate,
    @Default('') String toDate,
    @Default('') String reason,
    @Default('OnLeave') String status,
  }) = _ActiveLeaveDto;

  factory ActiveLeaveDto.fromJson(Map<String, dynamic> json) =>
      _$ActiveLeaveDtoFromJson(json);

  factory ActiveLeaveDto.fromApiMap(Map<String, dynamic> map) {
    return ActiveLeaveDto(
      leaveId: _readInt(map, ['leaveId', 'LeaveId', 'id', 'Id']),
      occupantId: _readInt(map, ['occupantId', 'OccupantId', 'residentId']),
      occupantName: _readString(map, [
        'occupantName',
        'fullName',
        'FullName',
        'name',
        'Name',
      ]),
      roomNumber: _readString(map, ['roomNumber', 'RoomNumber', 'roomNo']),
      bedNumber: _readString(map, ['bedNumber', 'BedNumber', 'bedNo']),
      fromDate: _readString(map, [
        'fromDate',
        'FromDate',
        'leaveFrom',
        'startDate',
      ]),
      toDate: _readString(map, ['toDate', 'ToDate', 'leaveTo', 'endDate']),
      reason: _readString(map, ['reason', 'Reason', 'leaveReason', 'notes']),
      status: _readString(
        map,
        ['status', 'Status', 'leaveStatus'],
        fallback: 'OnLeave',
      ),
    );
  }

  String get formattedDateRange =>
      '${formatResidentDateOnly(fromDate)} → ${formatResidentDateOnly(toDate)}';
}

@freezed
abstract class ResidentItemDto with _$ResidentItemDto {
  const ResidentItemDto._();

  const factory ResidentItemDto({
    required int occupantId,
    @Default(0) int bookingId,
    @Default(0) int propertyId,
    @Default(0) int roomId,
    @Default(0) int bedId,
    required String fullName,
    @Default('') String mobile,
    String? email,
    String? profession,
    @Default('') String roomNumber,
    @Default('') String bedNumber,
    @Default('') String floorName,
    @Default('') String checkInDate,
    String? checkOutDate,
    @Default(0.0) double monthlyRent,
    @Default(0.0) double pendingFee,
    @Default('Paid') String feeStatus,
    @Default(true) bool isActive,
    @Default(false) bool isOnLeave,
    ActiveLeaveDto? activeLeave,
    String? maskedGovtId,
    String? govtIdType,
    String? idImagePublicId,
  }) = _ResidentItemDto;

  factory ResidentItemDto.fromJson(Map<String, dynamic> json) =>
      _$ResidentItemDtoFromJson(json);

  factory ResidentItemDto.fromApiMap(Map<String, dynamic> map) {
    final rawGovtId = _readNullableString(map, [
      'maskedGovtId',
      'govtId',
      'GovtId',
      'aadhaarNumber',
      'idNumber',
    ]);
    final maskedId = rawGovtId != null && rawGovtId.isNotEmpty
        ? AadhaarPrivacyHelper.mask(rawGovtId)
        : null;

    final pending = _readDouble(map, [
      'pendingFee',
      'PendingFee',
      'pendingAmount',
      'PendingAmount',
      'dueAmount',
      'DueAmount',
      'balanceDue',
      'balanceAmount',
    ]);
    final rawFeeStatus = _readString(map, [
      'feeStatus',
      'FeeStatus',
      'paymentStatus',
      'PaymentStatus',
      'rentStatus',
    ]);
    final normalizedFeeStatus = rawFeeStatus.isNotEmpty
        ? rawFeeStatus
        : (pending > 0 ? 'Due' : 'Paid');

    return ResidentItemDto(
      occupantId: _readInt(map, ['occupantId', 'OccupantId', 'id', 'Id']),
      bookingId: _readInt(map, ['bookingId', 'BookingId']),
      propertyId: _readInt(map, ['propertyId', 'PropertyId']),
      roomId: _readInt(map, ['roomId', 'RoomId']),
      bedId: _readInt(map, ['bedId', 'BedId']),
      fullName: _readString(
        map,
        ['fullName', 'FullName', 'occupantName', 'name', 'Name', 'tenantName'],
        fallback: 'Resident',
      ),
      mobile: _readString(map, [
        'mobile',
        'Mobile',
        'phone',
        'Phone',
        'contactPhone',
      ]),
      email: _readNullableString(map, ['email', 'Email', 'contactEmail']),
      profession: _readNullableString(map, [
        'profession',
        'Profession',
        'occupation',
      ]),
      roomNumber: _readString(map, ['roomNumber', 'RoomNumber', 'roomNo']),
      bedNumber: _readString(map, ['bedNumber', 'BedNumber', 'bedNo']),
      floorName: _readString(map, ['floorName', 'FloorName', 'floor']),
      checkInDate: _readString(map, [
        'checkInDate',
        'CheckInDate',
        'checkinDate',
        'joiningDate',
      ]),
      checkOutDate: _readNullableString(map, [
        'checkOutDate',
        'CheckOutDate',
        'checkoutDate',
        'vacateDate',
      ]),
      monthlyRent: _readDouble(map, [
        'monthlyRent',
        'MonthlyRent',
        'rentAmount',
        'RentAmount',
        'feeAmount',
        'tariff',
      ]),
      pendingFee: pending,
      feeStatus: normalizedFeeStatus,
      isActive: _readBool(map, ['isActive', 'IsActive'], fallback: true),
      isOnLeave: _readBool(map, ['isOnLeave', 'IsOnLeave', 'onLeave']),
      maskedGovtId: maskedId,
      govtIdType: _readNullableString(map, ['govtIdType', 'GovtIdType']),
      idImagePublicId: _readNullableString(map, [
        'publicId',
        'PublicId',
        'idImagePublicId',
        'kycPublicId',
      ]),
    );
  }

  bool get hasRentDue {
    if (pendingFee > 0) return true;
    final lower = feeStatus.toLowerCase();
    return lower.contains('due') ||
        lower.contains('pending') ||
        lower.contains('unpaid') ||
        lower.contains('overdue');
  }

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'R';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get unitLabel {
    final parts = <String>[];
    if (roomNumber.isNotEmpty) parts.add('Room $roomNumber');
    if (bedNumber.isNotEmpty) parts.add('Bed $bedNumber');
    if (parts.isEmpty) {
      if (roomId > 0) parts.add('Room #$roomId');
      if (bedId > 0) parts.add('Bed #$bedId');
    }
    return parts.isEmpty ? 'Unassigned' : parts.join(' · ');
  }

  String get formattedCheckInDate => formatResidentDateOnly(checkInDate);
}

class CreateResidentPayload {
  final int propertyId;
  final int roomId;
  final int bedId;
  final int bookingId;
  final String fullName;
  final String mobile;
  final String? email;
  final String? profession;
  final String? govtId;
  final String govtIdType;
  final DateTime checkInDate;
  final DateTime? checkOutDate;
  final String? sessionId;
  final String? kycFilePath;
  final Uint8List? kycFileBytesData;
  final String? kycFileName;
  final int? kycFileBytes;

  const CreateResidentPayload({
    required this.propertyId,
    required this.roomId,
    required this.bedId,
    this.bookingId = 0,
    required this.fullName,
    required this.mobile,
    this.email,
    this.profession,
    this.govtId,
    this.govtIdType = 'Aadhaar',
    required this.checkInDate,
    this.checkOutDate,
    this.sessionId,
    this.kycFilePath,
    this.kycFileBytesData,
    this.kycFileName,
    this.kycFileBytes,
  });
}

class UpdateResidentPayload {
  final int occupantId;
  final String fullName;
  final String mobile;
  final String? email;
  final String? govtId;
  final String? govtIdType;
  final DateTime? checkInDate;
  final DateTime? checkOutDate;
  final bool isActive;
  final String? kycFilePath;
  final Uint8List? kycFileBytesData;
  final String? kycFileName;
  final int? kycFileBytes;

  const UpdateResidentPayload({
    required this.occupantId,
    required this.fullName,
    required this.mobile,
    this.email,
    this.govtId,
    this.govtIdType,
    this.checkInDate,
    this.checkOutDate,
    this.isActive = true,
    this.kycFilePath,
    this.kycFileBytesData,
    this.kycFileName,
    this.kycFileBytes,
  });
}

class LeaveRequestPayload {
  final int propertyId;
  final int occupantId;
  final DateTime fromDate;
  final DateTime toDate;
  final String reason;

  const LeaveRequestPayload({
    required this.propertyId,
    required this.occupantId,
    required this.fromDate,
    required this.toDate,
    required this.reason,
  });

  Map<String, dynamic> toApiMap() => <String, dynamic>{
    'propertyId': propertyId,
    'occupantId': occupantId,
    'fromDate': fromDate.toIso8601String(),
    'toDate': toDate.toIso8601String(),
    'reason': reason.trim(),
  };
}

class MarkFeePaidPayload {
  final int propertyId;
  final int occupantId;
  final int? bookingId;
  final double amount;
  final String paymentMode;
  final String? remarks;
  final DateTime paidDate;

  const MarkFeePaidPayload({
    required this.propertyId,
    required this.occupantId,
    this.bookingId,
    required this.amount,
    required this.paymentMode,
    this.remarks,
    required this.paidDate,
  });

  Map<String, dynamic> toApiMap() => <String, dynamic>{
    'propertyId': propertyId,
    'occupantId': occupantId,
    if (bookingId != null && bookingId! > 0) 'bookingId': bookingId,
    'amount': amount,
    'paymentMode': paymentMode,
    'paidDate': paidDate.toIso8601String(),
    if (remarks != null && remarks!.trim().isNotEmpty)
      'remarks': remarks!.trim(),
  };
}

class CheckoutResidentPayload {
  final int propertyId;
  final int occupantId;
  final int? roomId;
  final int? bedId;
  final DateTime checkOutDate;
  final String? notes;

  const CheckoutResidentPayload({
    required this.propertyId,
    required this.occupantId,
    this.roomId,
    this.bedId,
    required this.checkOutDate,
    this.notes,
  });

  Map<String, dynamic> toApiMap() => <String, dynamic>{
    'propertyId': propertyId,
    'occupantId': occupantId,
    if (roomId != null && roomId! > 0) 'roomId': roomId,
    if (bedId != null && bedId! > 0) 'bedId': bedId,
    'checkOutDate': checkOutDate.toIso8601String(),
    if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
  };
}

/// Pure helper to merge active leave records onto residents list deterministically.
List<ResidentItemDto> mergeResidentsWithActiveLeaves(
  List<ResidentItemDto> residents,
  List<ActiveLeaveDto> activeLeaves,
) {
  if (activeLeaves.isEmpty) return residents;
  final leaveByOccupant = <int, ActiveLeaveDto>{};
  for (final leave in activeLeaves) {
    if (leave.occupantId > 0) {
      leaveByOccupant[leave.occupantId] = leave;
    }
  }
  return residents.map((r) {
    final leave = leaveByOccupant[r.occupantId];
    if (leave == null) return r;
    return r.copyWith(isOnLeave: true, activeLeave: leave);
  }).toList();
}

/// Helper to read optional nullable int safely from external maps if needed.
int? parseOptionalInt(Map<String, dynamic> map, List<String> keys) =>
    _readNullableInt(map, keys);
