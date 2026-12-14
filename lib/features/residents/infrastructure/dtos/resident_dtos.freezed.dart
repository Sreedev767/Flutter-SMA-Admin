// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'resident_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ActiveLeaveDto {

 int get leaveId; int get occupantId; String get occupantName; String get roomNumber; String get bedNumber; String get fromDate; String get toDate; String get reason; String get status;
/// Create a copy of ActiveLeaveDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActiveLeaveDtoCopyWith<ActiveLeaveDto> get copyWith => _$ActiveLeaveDtoCopyWithImpl<ActiveLeaveDto>(this as ActiveLeaveDto, _$identity);

  /// Serializes this ActiveLeaveDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActiveLeaveDto&&(identical(other.leaveId, leaveId) || other.leaveId == leaveId)&&(identical(other.occupantId, occupantId) || other.occupantId == occupantId)&&(identical(other.occupantName, occupantName) || other.occupantName == occupantName)&&(identical(other.roomNumber, roomNumber) || other.roomNumber == roomNumber)&&(identical(other.bedNumber, bedNumber) || other.bedNumber == bedNumber)&&(identical(other.fromDate, fromDate) || other.fromDate == fromDate)&&(identical(other.toDate, toDate) || other.toDate == toDate)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,leaveId,occupantId,occupantName,roomNumber,bedNumber,fromDate,toDate,reason,status);

@override
String toString() {
  return 'ActiveLeaveDto(leaveId: $leaveId, occupantId: $occupantId, occupantName: $occupantName, roomNumber: $roomNumber, bedNumber: $bedNumber, fromDate: $fromDate, toDate: $toDate, reason: $reason, status: $status)';
}


}

/// @nodoc
abstract mixin class $ActiveLeaveDtoCopyWith<$Res>  {
  factory $ActiveLeaveDtoCopyWith(ActiveLeaveDto value, $Res Function(ActiveLeaveDto) _then) = _$ActiveLeaveDtoCopyWithImpl;
@useResult
$Res call({
 int leaveId, int occupantId, String occupantName, String roomNumber, String bedNumber, String fromDate, String toDate, String reason, String status
});




}
/// @nodoc
class _$ActiveLeaveDtoCopyWithImpl<$Res>
    implements $ActiveLeaveDtoCopyWith<$Res> {
  _$ActiveLeaveDtoCopyWithImpl(this._self, this._then);

  final ActiveLeaveDto _self;
  final $Res Function(ActiveLeaveDto) _then;

/// Create a copy of ActiveLeaveDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? leaveId = null,Object? occupantId = null,Object? occupantName = null,Object? roomNumber = null,Object? bedNumber = null,Object? fromDate = null,Object? toDate = null,Object? reason = null,Object? status = null,}) {
  return _then(_self.copyWith(
leaveId: null == leaveId ? _self.leaveId : leaveId // ignore: cast_nullable_to_non_nullable
as int,occupantId: null == occupantId ? _self.occupantId : occupantId // ignore: cast_nullable_to_non_nullable
as int,occupantName: null == occupantName ? _self.occupantName : occupantName // ignore: cast_nullable_to_non_nullable
as String,roomNumber: null == roomNumber ? _self.roomNumber : roomNumber // ignore: cast_nullable_to_non_nullable
as String,bedNumber: null == bedNumber ? _self.bedNumber : bedNumber // ignore: cast_nullable_to_non_nullable
as String,fromDate: null == fromDate ? _self.fromDate : fromDate // ignore: cast_nullable_to_non_nullable
as String,toDate: null == toDate ? _self.toDate : toDate // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ActiveLeaveDto].
extension ActiveLeaveDtoPatterns on ActiveLeaveDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActiveLeaveDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActiveLeaveDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActiveLeaveDto value)  $default,){
final _that = this;
switch (_that) {
case _ActiveLeaveDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActiveLeaveDto value)?  $default,){
final _that = this;
switch (_that) {
case _ActiveLeaveDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int leaveId,  int occupantId,  String occupantName,  String roomNumber,  String bedNumber,  String fromDate,  String toDate,  String reason,  String status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActiveLeaveDto() when $default != null:
return $default(_that.leaveId,_that.occupantId,_that.occupantName,_that.roomNumber,_that.bedNumber,_that.fromDate,_that.toDate,_that.reason,_that.status);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int leaveId,  int occupantId,  String occupantName,  String roomNumber,  String bedNumber,  String fromDate,  String toDate,  String reason,  String status)  $default,) {final _that = this;
switch (_that) {
case _ActiveLeaveDto():
return $default(_that.leaveId,_that.occupantId,_that.occupantName,_that.roomNumber,_that.bedNumber,_that.fromDate,_that.toDate,_that.reason,_that.status);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int leaveId,  int occupantId,  String occupantName,  String roomNumber,  String bedNumber,  String fromDate,  String toDate,  String reason,  String status)?  $default,) {final _that = this;
switch (_that) {
case _ActiveLeaveDto() when $default != null:
return $default(_that.leaveId,_that.occupantId,_that.occupantName,_that.roomNumber,_that.bedNumber,_that.fromDate,_that.toDate,_that.reason,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ActiveLeaveDto extends ActiveLeaveDto {
  const _ActiveLeaveDto({required this.leaveId, required this.occupantId, this.occupantName = '', this.roomNumber = '', this.bedNumber = '', this.fromDate = '', this.toDate = '', this.reason = '', this.status = 'OnLeave'}): super._();
  factory _ActiveLeaveDto.fromJson(Map<String, dynamic> json) => _$ActiveLeaveDtoFromJson(json);

@override final  int leaveId;
@override final  int occupantId;
@override@JsonKey() final  String occupantName;
@override@JsonKey() final  String roomNumber;
@override@JsonKey() final  String bedNumber;
@override@JsonKey() final  String fromDate;
@override@JsonKey() final  String toDate;
@override@JsonKey() final  String reason;
@override@JsonKey() final  String status;

/// Create a copy of ActiveLeaveDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActiveLeaveDtoCopyWith<_ActiveLeaveDto> get copyWith => __$ActiveLeaveDtoCopyWithImpl<_ActiveLeaveDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ActiveLeaveDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActiveLeaveDto&&(identical(other.leaveId, leaveId) || other.leaveId == leaveId)&&(identical(other.occupantId, occupantId) || other.occupantId == occupantId)&&(identical(other.occupantName, occupantName) || other.occupantName == occupantName)&&(identical(other.roomNumber, roomNumber) || other.roomNumber == roomNumber)&&(identical(other.bedNumber, bedNumber) || other.bedNumber == bedNumber)&&(identical(other.fromDate, fromDate) || other.fromDate == fromDate)&&(identical(other.toDate, toDate) || other.toDate == toDate)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,leaveId,occupantId,occupantName,roomNumber,bedNumber,fromDate,toDate,reason,status);

@override
String toString() {
  return 'ActiveLeaveDto(leaveId: $leaveId, occupantId: $occupantId, occupantName: $occupantName, roomNumber: $roomNumber, bedNumber: $bedNumber, fromDate: $fromDate, toDate: $toDate, reason: $reason, status: $status)';
}


}

/// @nodoc
abstract mixin class _$ActiveLeaveDtoCopyWith<$Res> implements $ActiveLeaveDtoCopyWith<$Res> {
  factory _$ActiveLeaveDtoCopyWith(_ActiveLeaveDto value, $Res Function(_ActiveLeaveDto) _then) = __$ActiveLeaveDtoCopyWithImpl;
@override @useResult
$Res call({
 int leaveId, int occupantId, String occupantName, String roomNumber, String bedNumber, String fromDate, String toDate, String reason, String status
});




}
/// @nodoc
class __$ActiveLeaveDtoCopyWithImpl<$Res>
    implements _$ActiveLeaveDtoCopyWith<$Res> {
  __$ActiveLeaveDtoCopyWithImpl(this._self, this._then);

  final _ActiveLeaveDto _self;
  final $Res Function(_ActiveLeaveDto) _then;

/// Create a copy of ActiveLeaveDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? leaveId = null,Object? occupantId = null,Object? occupantName = null,Object? roomNumber = null,Object? bedNumber = null,Object? fromDate = null,Object? toDate = null,Object? reason = null,Object? status = null,}) {
  return _then(_ActiveLeaveDto(
leaveId: null == leaveId ? _self.leaveId : leaveId // ignore: cast_nullable_to_non_nullable
as int,occupantId: null == occupantId ? _self.occupantId : occupantId // ignore: cast_nullable_to_non_nullable
as int,occupantName: null == occupantName ? _self.occupantName : occupantName // ignore: cast_nullable_to_non_nullable
as String,roomNumber: null == roomNumber ? _self.roomNumber : roomNumber // ignore: cast_nullable_to_non_nullable
as String,bedNumber: null == bedNumber ? _self.bedNumber : bedNumber // ignore: cast_nullable_to_non_nullable
as String,fromDate: null == fromDate ? _self.fromDate : fromDate // ignore: cast_nullable_to_non_nullable
as String,toDate: null == toDate ? _self.toDate : toDate // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ResidentItemDto {

 int get occupantId; int get bookingId; int get propertyId; int get roomId; int get bedId; String get fullName; String get mobile; String? get email; String? get profession; String get roomNumber; String get bedNumber; String get floorName; String get checkInDate; String? get checkOutDate; double get monthlyRent; double get pendingFee; String get feeStatus; bool get isActive; bool get isOnLeave; ActiveLeaveDto? get activeLeave; String? get maskedGovtId; String? get govtIdType; String? get idImagePublicId;
/// Create a copy of ResidentItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResidentItemDtoCopyWith<ResidentItemDto> get copyWith => _$ResidentItemDtoCopyWithImpl<ResidentItemDto>(this as ResidentItemDto, _$identity);

  /// Serializes this ResidentItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResidentItemDto&&(identical(other.occupantId, occupantId) || other.occupantId == occupantId)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.bedId, bedId) || other.bedId == bedId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.mobile, mobile) || other.mobile == mobile)&&(identical(other.email, email) || other.email == email)&&(identical(other.profession, profession) || other.profession == profession)&&(identical(other.roomNumber, roomNumber) || other.roomNumber == roomNumber)&&(identical(other.bedNumber, bedNumber) || other.bedNumber == bedNumber)&&(identical(other.floorName, floorName) || other.floorName == floorName)&&(identical(other.checkInDate, checkInDate) || other.checkInDate == checkInDate)&&(identical(other.checkOutDate, checkOutDate) || other.checkOutDate == checkOutDate)&&(identical(other.monthlyRent, monthlyRent) || other.monthlyRent == monthlyRent)&&(identical(other.pendingFee, pendingFee) || other.pendingFee == pendingFee)&&(identical(other.feeStatus, feeStatus) || other.feeStatus == feeStatus)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.isOnLeave, isOnLeave) || other.isOnLeave == isOnLeave)&&(identical(other.activeLeave, activeLeave) || other.activeLeave == activeLeave)&&(identical(other.maskedGovtId, maskedGovtId) || other.maskedGovtId == maskedGovtId)&&(identical(other.govtIdType, govtIdType) || other.govtIdType == govtIdType)&&(identical(other.idImagePublicId, idImagePublicId) || other.idImagePublicId == idImagePublicId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,occupantId,bookingId,propertyId,roomId,bedId,fullName,mobile,email,profession,roomNumber,bedNumber,floorName,checkInDate,checkOutDate,monthlyRent,pendingFee,feeStatus,isActive,isOnLeave,activeLeave,maskedGovtId,govtIdType,idImagePublicId]);

@override
String toString() {
  return 'ResidentItemDto(occupantId: $occupantId, bookingId: $bookingId, propertyId: $propertyId, roomId: $roomId, bedId: $bedId, fullName: $fullName, mobile: $mobile, email: $email, profession: $profession, roomNumber: $roomNumber, bedNumber: $bedNumber, floorName: $floorName, checkInDate: $checkInDate, checkOutDate: $checkOutDate, monthlyRent: $monthlyRent, pendingFee: $pendingFee, feeStatus: $feeStatus, isActive: $isActive, isOnLeave: $isOnLeave, activeLeave: $activeLeave, maskedGovtId: $maskedGovtId, govtIdType: $govtIdType, idImagePublicId: $idImagePublicId)';
}


}

/// @nodoc
abstract mixin class $ResidentItemDtoCopyWith<$Res>  {
  factory $ResidentItemDtoCopyWith(ResidentItemDto value, $Res Function(ResidentItemDto) _then) = _$ResidentItemDtoCopyWithImpl;
@useResult
$Res call({
 int occupantId, int bookingId, int propertyId, int roomId, int bedId, String fullName, String mobile, String? email, String? profession, String roomNumber, String bedNumber, String floorName, String checkInDate, String? checkOutDate, double monthlyRent, double pendingFee, String feeStatus, bool isActive, bool isOnLeave, ActiveLeaveDto? activeLeave, String? maskedGovtId, String? govtIdType, String? idImagePublicId
});


$ActiveLeaveDtoCopyWith<$Res>? get activeLeave;

}
/// @nodoc
class _$ResidentItemDtoCopyWithImpl<$Res>
    implements $ResidentItemDtoCopyWith<$Res> {
  _$ResidentItemDtoCopyWithImpl(this._self, this._then);

  final ResidentItemDto _self;
  final $Res Function(ResidentItemDto) _then;

/// Create a copy of ResidentItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? occupantId = null,Object? bookingId = null,Object? propertyId = null,Object? roomId = null,Object? bedId = null,Object? fullName = null,Object? mobile = null,Object? email = freezed,Object? profession = freezed,Object? roomNumber = null,Object? bedNumber = null,Object? floorName = null,Object? checkInDate = null,Object? checkOutDate = freezed,Object? monthlyRent = null,Object? pendingFee = null,Object? feeStatus = null,Object? isActive = null,Object? isOnLeave = null,Object? activeLeave = freezed,Object? maskedGovtId = freezed,Object? govtIdType = freezed,Object? idImagePublicId = freezed,}) {
  return _then(_self.copyWith(
occupantId: null == occupantId ? _self.occupantId : occupantId // ignore: cast_nullable_to_non_nullable
as int,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as int,propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as int,roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as int,bedId: null == bedId ? _self.bedId : bedId // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,mobile: null == mobile ? _self.mobile : mobile // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,profession: freezed == profession ? _self.profession : profession // ignore: cast_nullable_to_non_nullable
as String?,roomNumber: null == roomNumber ? _self.roomNumber : roomNumber // ignore: cast_nullable_to_non_nullable
as String,bedNumber: null == bedNumber ? _self.bedNumber : bedNumber // ignore: cast_nullable_to_non_nullable
as String,floorName: null == floorName ? _self.floorName : floorName // ignore: cast_nullable_to_non_nullable
as String,checkInDate: null == checkInDate ? _self.checkInDate : checkInDate // ignore: cast_nullable_to_non_nullable
as String,checkOutDate: freezed == checkOutDate ? _self.checkOutDate : checkOutDate // ignore: cast_nullable_to_non_nullable
as String?,monthlyRent: null == monthlyRent ? _self.monthlyRent : monthlyRent // ignore: cast_nullable_to_non_nullable
as double,pendingFee: null == pendingFee ? _self.pendingFee : pendingFee // ignore: cast_nullable_to_non_nullable
as double,feeStatus: null == feeStatus ? _self.feeStatus : feeStatus // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,isOnLeave: null == isOnLeave ? _self.isOnLeave : isOnLeave // ignore: cast_nullable_to_non_nullable
as bool,activeLeave: freezed == activeLeave ? _self.activeLeave : activeLeave // ignore: cast_nullable_to_non_nullable
as ActiveLeaveDto?,maskedGovtId: freezed == maskedGovtId ? _self.maskedGovtId : maskedGovtId // ignore: cast_nullable_to_non_nullable
as String?,govtIdType: freezed == govtIdType ? _self.govtIdType : govtIdType // ignore: cast_nullable_to_non_nullable
as String?,idImagePublicId: freezed == idImagePublicId ? _self.idImagePublicId : idImagePublicId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of ResidentItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ActiveLeaveDtoCopyWith<$Res>? get activeLeave {
    if (_self.activeLeave == null) {
    return null;
  }

  return $ActiveLeaveDtoCopyWith<$Res>(_self.activeLeave!, (value) {
    return _then(_self.copyWith(activeLeave: value));
  });
}
}


/// Adds pattern-matching-related methods to [ResidentItemDto].
extension ResidentItemDtoPatterns on ResidentItemDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ResidentItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ResidentItemDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ResidentItemDto value)  $default,){
final _that = this;
switch (_that) {
case _ResidentItemDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ResidentItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _ResidentItemDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int occupantId,  int bookingId,  int propertyId,  int roomId,  int bedId,  String fullName,  String mobile,  String? email,  String? profession,  String roomNumber,  String bedNumber,  String floorName,  String checkInDate,  String? checkOutDate,  double monthlyRent,  double pendingFee,  String feeStatus,  bool isActive,  bool isOnLeave,  ActiveLeaveDto? activeLeave,  String? maskedGovtId,  String? govtIdType,  String? idImagePublicId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ResidentItemDto() when $default != null:
return $default(_that.occupantId,_that.bookingId,_that.propertyId,_that.roomId,_that.bedId,_that.fullName,_that.mobile,_that.email,_that.profession,_that.roomNumber,_that.bedNumber,_that.floorName,_that.checkInDate,_that.checkOutDate,_that.monthlyRent,_that.pendingFee,_that.feeStatus,_that.isActive,_that.isOnLeave,_that.activeLeave,_that.maskedGovtId,_that.govtIdType,_that.idImagePublicId);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int occupantId,  int bookingId,  int propertyId,  int roomId,  int bedId,  String fullName,  String mobile,  String? email,  String? profession,  String roomNumber,  String bedNumber,  String floorName,  String checkInDate,  String? checkOutDate,  double monthlyRent,  double pendingFee,  String feeStatus,  bool isActive,  bool isOnLeave,  ActiveLeaveDto? activeLeave,  String? maskedGovtId,  String? govtIdType,  String? idImagePublicId)  $default,) {final _that = this;
switch (_that) {
case _ResidentItemDto():
return $default(_that.occupantId,_that.bookingId,_that.propertyId,_that.roomId,_that.bedId,_that.fullName,_that.mobile,_that.email,_that.profession,_that.roomNumber,_that.bedNumber,_that.floorName,_that.checkInDate,_that.checkOutDate,_that.monthlyRent,_that.pendingFee,_that.feeStatus,_that.isActive,_that.isOnLeave,_that.activeLeave,_that.maskedGovtId,_that.govtIdType,_that.idImagePublicId);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int occupantId,  int bookingId,  int propertyId,  int roomId,  int bedId,  String fullName,  String mobile,  String? email,  String? profession,  String roomNumber,  String bedNumber,  String floorName,  String checkInDate,  String? checkOutDate,  double monthlyRent,  double pendingFee,  String feeStatus,  bool isActive,  bool isOnLeave,  ActiveLeaveDto? activeLeave,  String? maskedGovtId,  String? govtIdType,  String? idImagePublicId)?  $default,) {final _that = this;
switch (_that) {
case _ResidentItemDto() when $default != null:
return $default(_that.occupantId,_that.bookingId,_that.propertyId,_that.roomId,_that.bedId,_that.fullName,_that.mobile,_that.email,_that.profession,_that.roomNumber,_that.bedNumber,_that.floorName,_that.checkInDate,_that.checkOutDate,_that.monthlyRent,_that.pendingFee,_that.feeStatus,_that.isActive,_that.isOnLeave,_that.activeLeave,_that.maskedGovtId,_that.govtIdType,_that.idImagePublicId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ResidentItemDto extends ResidentItemDto {
  const _ResidentItemDto({required this.occupantId, this.bookingId = 0, this.propertyId = 0, this.roomId = 0, this.bedId = 0, required this.fullName, this.mobile = '', this.email, this.profession, this.roomNumber = '', this.bedNumber = '', this.floorName = '', this.checkInDate = '', this.checkOutDate, this.monthlyRent = 0.0, this.pendingFee = 0.0, this.feeStatus = 'Paid', this.isActive = true, this.isOnLeave = false, this.activeLeave, this.maskedGovtId, this.govtIdType, this.idImagePublicId}): super._();
  factory _ResidentItemDto.fromJson(Map<String, dynamic> json) => _$ResidentItemDtoFromJson(json);

@override final  int occupantId;
@override@JsonKey() final  int bookingId;
@override@JsonKey() final  int propertyId;
@override@JsonKey() final  int roomId;
@override@JsonKey() final  int bedId;
@override final  String fullName;
@override@JsonKey() final  String mobile;
@override final  String? email;
@override final  String? profession;
@override@JsonKey() final  String roomNumber;
@override@JsonKey() final  String bedNumber;
@override@JsonKey() final  String floorName;
@override@JsonKey() final  String checkInDate;
@override final  String? checkOutDate;
@override@JsonKey() final  double monthlyRent;
@override@JsonKey() final  double pendingFee;
@override@JsonKey() final  String feeStatus;
@override@JsonKey() final  bool isActive;
@override@JsonKey() final  bool isOnLeave;
@override final  ActiveLeaveDto? activeLeave;
@override final  String? maskedGovtId;
@override final  String? govtIdType;
@override final  String? idImagePublicId;

/// Create a copy of ResidentItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ResidentItemDtoCopyWith<_ResidentItemDto> get copyWith => __$ResidentItemDtoCopyWithImpl<_ResidentItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ResidentItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ResidentItemDto&&(identical(other.occupantId, occupantId) || other.occupantId == occupantId)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.bedId, bedId) || other.bedId == bedId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.mobile, mobile) || other.mobile == mobile)&&(identical(other.email, email) || other.email == email)&&(identical(other.profession, profession) || other.profession == profession)&&(identical(other.roomNumber, roomNumber) || other.roomNumber == roomNumber)&&(identical(other.bedNumber, bedNumber) || other.bedNumber == bedNumber)&&(identical(other.floorName, floorName) || other.floorName == floorName)&&(identical(other.checkInDate, checkInDate) || other.checkInDate == checkInDate)&&(identical(other.checkOutDate, checkOutDate) || other.checkOutDate == checkOutDate)&&(identical(other.monthlyRent, monthlyRent) || other.monthlyRent == monthlyRent)&&(identical(other.pendingFee, pendingFee) || other.pendingFee == pendingFee)&&(identical(other.feeStatus, feeStatus) || other.feeStatus == feeStatus)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.isOnLeave, isOnLeave) || other.isOnLeave == isOnLeave)&&(identical(other.activeLeave, activeLeave) || other.activeLeave == activeLeave)&&(identical(other.maskedGovtId, maskedGovtId) || other.maskedGovtId == maskedGovtId)&&(identical(other.govtIdType, govtIdType) || other.govtIdType == govtIdType)&&(identical(other.idImagePublicId, idImagePublicId) || other.idImagePublicId == idImagePublicId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,occupantId,bookingId,propertyId,roomId,bedId,fullName,mobile,email,profession,roomNumber,bedNumber,floorName,checkInDate,checkOutDate,monthlyRent,pendingFee,feeStatus,isActive,isOnLeave,activeLeave,maskedGovtId,govtIdType,idImagePublicId]);

@override
String toString() {
  return 'ResidentItemDto(occupantId: $occupantId, bookingId: $bookingId, propertyId: $propertyId, roomId: $roomId, bedId: $bedId, fullName: $fullName, mobile: $mobile, email: $email, profession: $profession, roomNumber: $roomNumber, bedNumber: $bedNumber, floorName: $floorName, checkInDate: $checkInDate, checkOutDate: $checkOutDate, monthlyRent: $monthlyRent, pendingFee: $pendingFee, feeStatus: $feeStatus, isActive: $isActive, isOnLeave: $isOnLeave, activeLeave: $activeLeave, maskedGovtId: $maskedGovtId, govtIdType: $govtIdType, idImagePublicId: $idImagePublicId)';
}


}

/// @nodoc
abstract mixin class _$ResidentItemDtoCopyWith<$Res> implements $ResidentItemDtoCopyWith<$Res> {
  factory _$ResidentItemDtoCopyWith(_ResidentItemDto value, $Res Function(_ResidentItemDto) _then) = __$ResidentItemDtoCopyWithImpl;
@override @useResult
$Res call({
 int occupantId, int bookingId, int propertyId, int roomId, int bedId, String fullName, String mobile, String? email, String? profession, String roomNumber, String bedNumber, String floorName, String checkInDate, String? checkOutDate, double monthlyRent, double pendingFee, String feeStatus, bool isActive, bool isOnLeave, ActiveLeaveDto? activeLeave, String? maskedGovtId, String? govtIdType, String? idImagePublicId
});


@override $ActiveLeaveDtoCopyWith<$Res>? get activeLeave;

}
/// @nodoc
class __$ResidentItemDtoCopyWithImpl<$Res>
    implements _$ResidentItemDtoCopyWith<$Res> {
  __$ResidentItemDtoCopyWithImpl(this._self, this._then);

  final _ResidentItemDto _self;
  final $Res Function(_ResidentItemDto) _then;

/// Create a copy of ResidentItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? occupantId = null,Object? bookingId = null,Object? propertyId = null,Object? roomId = null,Object? bedId = null,Object? fullName = null,Object? mobile = null,Object? email = freezed,Object? profession = freezed,Object? roomNumber = null,Object? bedNumber = null,Object? floorName = null,Object? checkInDate = null,Object? checkOutDate = freezed,Object? monthlyRent = null,Object? pendingFee = null,Object? feeStatus = null,Object? isActive = null,Object? isOnLeave = null,Object? activeLeave = freezed,Object? maskedGovtId = freezed,Object? govtIdType = freezed,Object? idImagePublicId = freezed,}) {
  return _then(_ResidentItemDto(
occupantId: null == occupantId ? _self.occupantId : occupantId // ignore: cast_nullable_to_non_nullable
as int,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as int,propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as int,roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as int,bedId: null == bedId ? _self.bedId : bedId // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,mobile: null == mobile ? _self.mobile : mobile // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,profession: freezed == profession ? _self.profession : profession // ignore: cast_nullable_to_non_nullable
as String?,roomNumber: null == roomNumber ? _self.roomNumber : roomNumber // ignore: cast_nullable_to_non_nullable
as String,bedNumber: null == bedNumber ? _self.bedNumber : bedNumber // ignore: cast_nullable_to_non_nullable
as String,floorName: null == floorName ? _self.floorName : floorName // ignore: cast_nullable_to_non_nullable
as String,checkInDate: null == checkInDate ? _self.checkInDate : checkInDate // ignore: cast_nullable_to_non_nullable
as String,checkOutDate: freezed == checkOutDate ? _self.checkOutDate : checkOutDate // ignore: cast_nullable_to_non_nullable
as String?,monthlyRent: null == monthlyRent ? _self.monthlyRent : monthlyRent // ignore: cast_nullable_to_non_nullable
as double,pendingFee: null == pendingFee ? _self.pendingFee : pendingFee // ignore: cast_nullable_to_non_nullable
as double,feeStatus: null == feeStatus ? _self.feeStatus : feeStatus // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,isOnLeave: null == isOnLeave ? _self.isOnLeave : isOnLeave // ignore: cast_nullable_to_non_nullable
as bool,activeLeave: freezed == activeLeave ? _self.activeLeave : activeLeave // ignore: cast_nullable_to_non_nullable
as ActiveLeaveDto?,maskedGovtId: freezed == maskedGovtId ? _self.maskedGovtId : maskedGovtId // ignore: cast_nullable_to_non_nullable
as String?,govtIdType: freezed == govtIdType ? _self.govtIdType : govtIdType // ignore: cast_nullable_to_non_nullable
as String?,idImagePublicId: freezed == idImagePublicId ? _self.idImagePublicId : idImagePublicId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ResidentItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ActiveLeaveDtoCopyWith<$Res>? get activeLeave {
    if (_self.activeLeave == null) {
    return null;
  }

  return $ActiveLeaveDtoCopyWith<$Res>(_self.activeLeave!, (value) {
    return _then(_self.copyWith(activeLeave: value));
  });
}
}

// dart format on
