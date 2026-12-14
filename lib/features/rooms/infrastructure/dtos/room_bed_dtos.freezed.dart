// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'room_bed_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FloorDto {

 int get floorId; String get floorName; int get floorNumber; int get propertyId;
/// Create a copy of FloorDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FloorDtoCopyWith<FloorDto> get copyWith => _$FloorDtoCopyWithImpl<FloorDto>(this as FloorDto, _$identity);

  /// Serializes this FloorDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FloorDto&&(identical(other.floorId, floorId) || other.floorId == floorId)&&(identical(other.floorName, floorName) || other.floorName == floorName)&&(identical(other.floorNumber, floorNumber) || other.floorNumber == floorNumber)&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,floorId,floorName,floorNumber,propertyId);

@override
String toString() {
  return 'FloorDto(floorId: $floorId, floorName: $floorName, floorNumber: $floorNumber, propertyId: $propertyId)';
}


}

/// @nodoc
abstract mixin class $FloorDtoCopyWith<$Res>  {
  factory $FloorDtoCopyWith(FloorDto value, $Res Function(FloorDto) _then) = _$FloorDtoCopyWithImpl;
@useResult
$Res call({
 int floorId, String floorName, int floorNumber, int propertyId
});




}
/// @nodoc
class _$FloorDtoCopyWithImpl<$Res>
    implements $FloorDtoCopyWith<$Res> {
  _$FloorDtoCopyWithImpl(this._self, this._then);

  final FloorDto _self;
  final $Res Function(FloorDto) _then;

/// Create a copy of FloorDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? floorId = null,Object? floorName = null,Object? floorNumber = null,Object? propertyId = null,}) {
  return _then(_self.copyWith(
floorId: null == floorId ? _self.floorId : floorId // ignore: cast_nullable_to_non_nullable
as int,floorName: null == floorName ? _self.floorName : floorName // ignore: cast_nullable_to_non_nullable
as String,floorNumber: null == floorNumber ? _self.floorNumber : floorNumber // ignore: cast_nullable_to_non_nullable
as int,propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [FloorDto].
extension FloorDtoPatterns on FloorDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FloorDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FloorDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FloorDto value)  $default,){
final _that = this;
switch (_that) {
case _FloorDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FloorDto value)?  $default,){
final _that = this;
switch (_that) {
case _FloorDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int floorId,  String floorName,  int floorNumber,  int propertyId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FloorDto() when $default != null:
return $default(_that.floorId,_that.floorName,_that.floorNumber,_that.propertyId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int floorId,  String floorName,  int floorNumber,  int propertyId)  $default,) {final _that = this;
switch (_that) {
case _FloorDto():
return $default(_that.floorId,_that.floorName,_that.floorNumber,_that.propertyId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int floorId,  String floorName,  int floorNumber,  int propertyId)?  $default,) {final _that = this;
switch (_that) {
case _FloorDto() when $default != null:
return $default(_that.floorId,_that.floorName,_that.floorNumber,_that.propertyId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FloorDto implements FloorDto {
  const _FloorDto({required this.floorId, required this.floorName, this.floorNumber = 0, this.propertyId = 0});
  factory _FloorDto.fromJson(Map<String, dynamic> json) => _$FloorDtoFromJson(json);

@override final  int floorId;
@override final  String floorName;
@override@JsonKey() final  int floorNumber;
@override@JsonKey() final  int propertyId;

/// Create a copy of FloorDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FloorDtoCopyWith<_FloorDto> get copyWith => __$FloorDtoCopyWithImpl<_FloorDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FloorDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FloorDto&&(identical(other.floorId, floorId) || other.floorId == floorId)&&(identical(other.floorName, floorName) || other.floorName == floorName)&&(identical(other.floorNumber, floorNumber) || other.floorNumber == floorNumber)&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,floorId,floorName,floorNumber,propertyId);

@override
String toString() {
  return 'FloorDto(floorId: $floorId, floorName: $floorName, floorNumber: $floorNumber, propertyId: $propertyId)';
}


}

/// @nodoc
abstract mixin class _$FloorDtoCopyWith<$Res> implements $FloorDtoCopyWith<$Res> {
  factory _$FloorDtoCopyWith(_FloorDto value, $Res Function(_FloorDto) _then) = __$FloorDtoCopyWithImpl;
@override @useResult
$Res call({
 int floorId, String floorName, int floorNumber, int propertyId
});




}
/// @nodoc
class __$FloorDtoCopyWithImpl<$Res>
    implements _$FloorDtoCopyWith<$Res> {
  __$FloorDtoCopyWithImpl(this._self, this._then);

  final _FloorDto _self;
  final $Res Function(_FloorDto) _then;

/// Create a copy of FloorDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? floorId = null,Object? floorName = null,Object? floorNumber = null,Object? propertyId = null,}) {
  return _then(_FloorDto(
floorId: null == floorId ? _self.floorId : floorId // ignore: cast_nullable_to_non_nullable
as int,floorName: null == floorName ? _self.floorName : floorName // ignore: cast_nullable_to_non_nullable
as String,floorNumber: null == floorNumber ? _self.floorNumber : floorNumber // ignore: cast_nullable_to_non_nullable
as int,propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$RoomTypeDto {

 int get roomTypeId; String get roomTypeName; int get capacity; double get defaultRent; bool get isAc;
/// Create a copy of RoomTypeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomTypeDtoCopyWith<RoomTypeDto> get copyWith => _$RoomTypeDtoCopyWithImpl<RoomTypeDto>(this as RoomTypeDto, _$identity);

  /// Serializes this RoomTypeDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomTypeDto&&(identical(other.roomTypeId, roomTypeId) || other.roomTypeId == roomTypeId)&&(identical(other.roomTypeName, roomTypeName) || other.roomTypeName == roomTypeName)&&(identical(other.capacity, capacity) || other.capacity == capacity)&&(identical(other.defaultRent, defaultRent) || other.defaultRent == defaultRent)&&(identical(other.isAc, isAc) || other.isAc == isAc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,roomTypeId,roomTypeName,capacity,defaultRent,isAc);

@override
String toString() {
  return 'RoomTypeDto(roomTypeId: $roomTypeId, roomTypeName: $roomTypeName, capacity: $capacity, defaultRent: $defaultRent, isAc: $isAc)';
}


}

/// @nodoc
abstract mixin class $RoomTypeDtoCopyWith<$Res>  {
  factory $RoomTypeDtoCopyWith(RoomTypeDto value, $Res Function(RoomTypeDto) _then) = _$RoomTypeDtoCopyWithImpl;
@useResult
$Res call({
 int roomTypeId, String roomTypeName, int capacity, double defaultRent, bool isAc
});




}
/// @nodoc
class _$RoomTypeDtoCopyWithImpl<$Res>
    implements $RoomTypeDtoCopyWith<$Res> {
  _$RoomTypeDtoCopyWithImpl(this._self, this._then);

  final RoomTypeDto _self;
  final $Res Function(RoomTypeDto) _then;

/// Create a copy of RoomTypeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roomTypeId = null,Object? roomTypeName = null,Object? capacity = null,Object? defaultRent = null,Object? isAc = null,}) {
  return _then(_self.copyWith(
roomTypeId: null == roomTypeId ? _self.roomTypeId : roomTypeId // ignore: cast_nullable_to_non_nullable
as int,roomTypeName: null == roomTypeName ? _self.roomTypeName : roomTypeName // ignore: cast_nullable_to_non_nullable
as String,capacity: null == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int,defaultRent: null == defaultRent ? _self.defaultRent : defaultRent // ignore: cast_nullable_to_non_nullable
as double,isAc: null == isAc ? _self.isAc : isAc // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [RoomTypeDto].
extension RoomTypeDtoPatterns on RoomTypeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoomTypeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoomTypeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoomTypeDto value)  $default,){
final _that = this;
switch (_that) {
case _RoomTypeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoomTypeDto value)?  $default,){
final _that = this;
switch (_that) {
case _RoomTypeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int roomTypeId,  String roomTypeName,  int capacity,  double defaultRent,  bool isAc)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoomTypeDto() when $default != null:
return $default(_that.roomTypeId,_that.roomTypeName,_that.capacity,_that.defaultRent,_that.isAc);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int roomTypeId,  String roomTypeName,  int capacity,  double defaultRent,  bool isAc)  $default,) {final _that = this;
switch (_that) {
case _RoomTypeDto():
return $default(_that.roomTypeId,_that.roomTypeName,_that.capacity,_that.defaultRent,_that.isAc);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int roomTypeId,  String roomTypeName,  int capacity,  double defaultRent,  bool isAc)?  $default,) {final _that = this;
switch (_that) {
case _RoomTypeDto() when $default != null:
return $default(_that.roomTypeId,_that.roomTypeName,_that.capacity,_that.defaultRent,_that.isAc);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RoomTypeDto implements RoomTypeDto {
  const _RoomTypeDto({required this.roomTypeId, required this.roomTypeName, this.capacity = 1, this.defaultRent = 0.0, this.isAc = false});
  factory _RoomTypeDto.fromJson(Map<String, dynamic> json) => _$RoomTypeDtoFromJson(json);

@override final  int roomTypeId;
@override final  String roomTypeName;
@override@JsonKey() final  int capacity;
@override@JsonKey() final  double defaultRent;
@override@JsonKey() final  bool isAc;

/// Create a copy of RoomTypeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoomTypeDtoCopyWith<_RoomTypeDto> get copyWith => __$RoomTypeDtoCopyWithImpl<_RoomTypeDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RoomTypeDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoomTypeDto&&(identical(other.roomTypeId, roomTypeId) || other.roomTypeId == roomTypeId)&&(identical(other.roomTypeName, roomTypeName) || other.roomTypeName == roomTypeName)&&(identical(other.capacity, capacity) || other.capacity == capacity)&&(identical(other.defaultRent, defaultRent) || other.defaultRent == defaultRent)&&(identical(other.isAc, isAc) || other.isAc == isAc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,roomTypeId,roomTypeName,capacity,defaultRent,isAc);

@override
String toString() {
  return 'RoomTypeDto(roomTypeId: $roomTypeId, roomTypeName: $roomTypeName, capacity: $capacity, defaultRent: $defaultRent, isAc: $isAc)';
}


}

/// @nodoc
abstract mixin class _$RoomTypeDtoCopyWith<$Res> implements $RoomTypeDtoCopyWith<$Res> {
  factory _$RoomTypeDtoCopyWith(_RoomTypeDto value, $Res Function(_RoomTypeDto) _then) = __$RoomTypeDtoCopyWithImpl;
@override @useResult
$Res call({
 int roomTypeId, String roomTypeName, int capacity, double defaultRent, bool isAc
});




}
/// @nodoc
class __$RoomTypeDtoCopyWithImpl<$Res>
    implements _$RoomTypeDtoCopyWith<$Res> {
  __$RoomTypeDtoCopyWithImpl(this._self, this._then);

  final _RoomTypeDto _self;
  final $Res Function(_RoomTypeDto) _then;

/// Create a copy of RoomTypeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? roomTypeId = null,Object? roomTypeName = null,Object? capacity = null,Object? defaultRent = null,Object? isAc = null,}) {
  return _then(_RoomTypeDto(
roomTypeId: null == roomTypeId ? _self.roomTypeId : roomTypeId // ignore: cast_nullable_to_non_nullable
as int,roomTypeName: null == roomTypeName ? _self.roomTypeName : roomTypeName // ignore: cast_nullable_to_non_nullable
as String,capacity: null == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int,defaultRent: null == defaultRent ? _self.defaultRent : defaultRent // ignore: cast_nullable_to_non_nullable
as double,isAc: null == isAc ? _self.isAc : isAc // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$BedTypeDto {

 int get bedTypeId; String get bedTypeName;
/// Create a copy of BedTypeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BedTypeDtoCopyWith<BedTypeDto> get copyWith => _$BedTypeDtoCopyWithImpl<BedTypeDto>(this as BedTypeDto, _$identity);

  /// Serializes this BedTypeDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BedTypeDto&&(identical(other.bedTypeId, bedTypeId) || other.bedTypeId == bedTypeId)&&(identical(other.bedTypeName, bedTypeName) || other.bedTypeName == bedTypeName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bedTypeId,bedTypeName);

@override
String toString() {
  return 'BedTypeDto(bedTypeId: $bedTypeId, bedTypeName: $bedTypeName)';
}


}

/// @nodoc
abstract mixin class $BedTypeDtoCopyWith<$Res>  {
  factory $BedTypeDtoCopyWith(BedTypeDto value, $Res Function(BedTypeDto) _then) = _$BedTypeDtoCopyWithImpl;
@useResult
$Res call({
 int bedTypeId, String bedTypeName
});




}
/// @nodoc
class _$BedTypeDtoCopyWithImpl<$Res>
    implements $BedTypeDtoCopyWith<$Res> {
  _$BedTypeDtoCopyWithImpl(this._self, this._then);

  final BedTypeDto _self;
  final $Res Function(BedTypeDto) _then;

/// Create a copy of BedTypeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bedTypeId = null,Object? bedTypeName = null,}) {
  return _then(_self.copyWith(
bedTypeId: null == bedTypeId ? _self.bedTypeId : bedTypeId // ignore: cast_nullable_to_non_nullable
as int,bedTypeName: null == bedTypeName ? _self.bedTypeName : bedTypeName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BedTypeDto].
extension BedTypeDtoPatterns on BedTypeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BedTypeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BedTypeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BedTypeDto value)  $default,){
final _that = this;
switch (_that) {
case _BedTypeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BedTypeDto value)?  $default,){
final _that = this;
switch (_that) {
case _BedTypeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int bedTypeId,  String bedTypeName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BedTypeDto() when $default != null:
return $default(_that.bedTypeId,_that.bedTypeName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int bedTypeId,  String bedTypeName)  $default,) {final _that = this;
switch (_that) {
case _BedTypeDto():
return $default(_that.bedTypeId,_that.bedTypeName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int bedTypeId,  String bedTypeName)?  $default,) {final _that = this;
switch (_that) {
case _BedTypeDto() when $default != null:
return $default(_that.bedTypeId,_that.bedTypeName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BedTypeDto implements BedTypeDto {
  const _BedTypeDto({required this.bedTypeId, required this.bedTypeName});
  factory _BedTypeDto.fromJson(Map<String, dynamic> json) => _$BedTypeDtoFromJson(json);

@override final  int bedTypeId;
@override final  String bedTypeName;

/// Create a copy of BedTypeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BedTypeDtoCopyWith<_BedTypeDto> get copyWith => __$BedTypeDtoCopyWithImpl<_BedTypeDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BedTypeDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BedTypeDto&&(identical(other.bedTypeId, bedTypeId) || other.bedTypeId == bedTypeId)&&(identical(other.bedTypeName, bedTypeName) || other.bedTypeName == bedTypeName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bedTypeId,bedTypeName);

@override
String toString() {
  return 'BedTypeDto(bedTypeId: $bedTypeId, bedTypeName: $bedTypeName)';
}


}

/// @nodoc
abstract mixin class _$BedTypeDtoCopyWith<$Res> implements $BedTypeDtoCopyWith<$Res> {
  factory _$BedTypeDtoCopyWith(_BedTypeDto value, $Res Function(_BedTypeDto) _then) = __$BedTypeDtoCopyWithImpl;
@override @useResult
$Res call({
 int bedTypeId, String bedTypeName
});




}
/// @nodoc
class __$BedTypeDtoCopyWithImpl<$Res>
    implements _$BedTypeDtoCopyWith<$Res> {
  __$BedTypeDtoCopyWithImpl(this._self, this._then);

  final _BedTypeDto _self;
  final $Res Function(_BedTypeDto) _then;

/// Create a copy of BedTypeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bedTypeId = null,Object? bedTypeName = null,}) {
  return _then(_BedTypeDto(
bedTypeId: null == bedTypeId ? _self.bedTypeId : bedTypeId // ignore: cast_nullable_to_non_nullable
as int,bedTypeName: null == bedTypeName ? _self.bedTypeName : bedTypeName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$RoomPriceDto {

 int get priceId; int get roomTypeId; int get bedTypeId; double get monthlyRent; double get dailyRent; double get securityDeposit;
/// Create a copy of RoomPriceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomPriceDtoCopyWith<RoomPriceDto> get copyWith => _$RoomPriceDtoCopyWithImpl<RoomPriceDto>(this as RoomPriceDto, _$identity);

  /// Serializes this RoomPriceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomPriceDto&&(identical(other.priceId, priceId) || other.priceId == priceId)&&(identical(other.roomTypeId, roomTypeId) || other.roomTypeId == roomTypeId)&&(identical(other.bedTypeId, bedTypeId) || other.bedTypeId == bedTypeId)&&(identical(other.monthlyRent, monthlyRent) || other.monthlyRent == monthlyRent)&&(identical(other.dailyRent, dailyRent) || other.dailyRent == dailyRent)&&(identical(other.securityDeposit, securityDeposit) || other.securityDeposit == securityDeposit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,priceId,roomTypeId,bedTypeId,monthlyRent,dailyRent,securityDeposit);

@override
String toString() {
  return 'RoomPriceDto(priceId: $priceId, roomTypeId: $roomTypeId, bedTypeId: $bedTypeId, monthlyRent: $monthlyRent, dailyRent: $dailyRent, securityDeposit: $securityDeposit)';
}


}

/// @nodoc
abstract mixin class $RoomPriceDtoCopyWith<$Res>  {
  factory $RoomPriceDtoCopyWith(RoomPriceDto value, $Res Function(RoomPriceDto) _then) = _$RoomPriceDtoCopyWithImpl;
@useResult
$Res call({
 int priceId, int roomTypeId, int bedTypeId, double monthlyRent, double dailyRent, double securityDeposit
});




}
/// @nodoc
class _$RoomPriceDtoCopyWithImpl<$Res>
    implements $RoomPriceDtoCopyWith<$Res> {
  _$RoomPriceDtoCopyWithImpl(this._self, this._then);

  final RoomPriceDto _self;
  final $Res Function(RoomPriceDto) _then;

/// Create a copy of RoomPriceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? priceId = null,Object? roomTypeId = null,Object? bedTypeId = null,Object? monthlyRent = null,Object? dailyRent = null,Object? securityDeposit = null,}) {
  return _then(_self.copyWith(
priceId: null == priceId ? _self.priceId : priceId // ignore: cast_nullable_to_non_nullable
as int,roomTypeId: null == roomTypeId ? _self.roomTypeId : roomTypeId // ignore: cast_nullable_to_non_nullable
as int,bedTypeId: null == bedTypeId ? _self.bedTypeId : bedTypeId // ignore: cast_nullable_to_non_nullable
as int,monthlyRent: null == monthlyRent ? _self.monthlyRent : monthlyRent // ignore: cast_nullable_to_non_nullable
as double,dailyRent: null == dailyRent ? _self.dailyRent : dailyRent // ignore: cast_nullable_to_non_nullable
as double,securityDeposit: null == securityDeposit ? _self.securityDeposit : securityDeposit // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [RoomPriceDto].
extension RoomPriceDtoPatterns on RoomPriceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoomPriceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoomPriceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoomPriceDto value)  $default,){
final _that = this;
switch (_that) {
case _RoomPriceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoomPriceDto value)?  $default,){
final _that = this;
switch (_that) {
case _RoomPriceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int priceId,  int roomTypeId,  int bedTypeId,  double monthlyRent,  double dailyRent,  double securityDeposit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoomPriceDto() when $default != null:
return $default(_that.priceId,_that.roomTypeId,_that.bedTypeId,_that.monthlyRent,_that.dailyRent,_that.securityDeposit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int priceId,  int roomTypeId,  int bedTypeId,  double monthlyRent,  double dailyRent,  double securityDeposit)  $default,) {final _that = this;
switch (_that) {
case _RoomPriceDto():
return $default(_that.priceId,_that.roomTypeId,_that.bedTypeId,_that.monthlyRent,_that.dailyRent,_that.securityDeposit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int priceId,  int roomTypeId,  int bedTypeId,  double monthlyRent,  double dailyRent,  double securityDeposit)?  $default,) {final _that = this;
switch (_that) {
case _RoomPriceDto() when $default != null:
return $default(_that.priceId,_that.roomTypeId,_that.bedTypeId,_that.monthlyRent,_that.dailyRent,_that.securityDeposit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RoomPriceDto implements RoomPriceDto {
  const _RoomPriceDto({this.priceId = 0, this.roomTypeId = 0, this.bedTypeId = 0, this.monthlyRent = 0.0, this.dailyRent = 0.0, this.securityDeposit = 0.0});
  factory _RoomPriceDto.fromJson(Map<String, dynamic> json) => _$RoomPriceDtoFromJson(json);

@override@JsonKey() final  int priceId;
@override@JsonKey() final  int roomTypeId;
@override@JsonKey() final  int bedTypeId;
@override@JsonKey() final  double monthlyRent;
@override@JsonKey() final  double dailyRent;
@override@JsonKey() final  double securityDeposit;

/// Create a copy of RoomPriceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoomPriceDtoCopyWith<_RoomPriceDto> get copyWith => __$RoomPriceDtoCopyWithImpl<_RoomPriceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RoomPriceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoomPriceDto&&(identical(other.priceId, priceId) || other.priceId == priceId)&&(identical(other.roomTypeId, roomTypeId) || other.roomTypeId == roomTypeId)&&(identical(other.bedTypeId, bedTypeId) || other.bedTypeId == bedTypeId)&&(identical(other.monthlyRent, monthlyRent) || other.monthlyRent == monthlyRent)&&(identical(other.dailyRent, dailyRent) || other.dailyRent == dailyRent)&&(identical(other.securityDeposit, securityDeposit) || other.securityDeposit == securityDeposit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,priceId,roomTypeId,bedTypeId,monthlyRent,dailyRent,securityDeposit);

@override
String toString() {
  return 'RoomPriceDto(priceId: $priceId, roomTypeId: $roomTypeId, bedTypeId: $bedTypeId, monthlyRent: $monthlyRent, dailyRent: $dailyRent, securityDeposit: $securityDeposit)';
}


}

/// @nodoc
abstract mixin class _$RoomPriceDtoCopyWith<$Res> implements $RoomPriceDtoCopyWith<$Res> {
  factory _$RoomPriceDtoCopyWith(_RoomPriceDto value, $Res Function(_RoomPriceDto) _then) = __$RoomPriceDtoCopyWithImpl;
@override @useResult
$Res call({
 int priceId, int roomTypeId, int bedTypeId, double monthlyRent, double dailyRent, double securityDeposit
});




}
/// @nodoc
class __$RoomPriceDtoCopyWithImpl<$Res>
    implements _$RoomPriceDtoCopyWith<$Res> {
  __$RoomPriceDtoCopyWithImpl(this._self, this._then);

  final _RoomPriceDto _self;
  final $Res Function(_RoomPriceDto) _then;

/// Create a copy of RoomPriceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? priceId = null,Object? roomTypeId = null,Object? bedTypeId = null,Object? monthlyRent = null,Object? dailyRent = null,Object? securityDeposit = null,}) {
  return _then(_RoomPriceDto(
priceId: null == priceId ? _self.priceId : priceId // ignore: cast_nullable_to_non_nullable
as int,roomTypeId: null == roomTypeId ? _self.roomTypeId : roomTypeId // ignore: cast_nullable_to_non_nullable
as int,bedTypeId: null == bedTypeId ? _self.bedTypeId : bedTypeId // ignore: cast_nullable_to_non_nullable
as int,monthlyRent: null == monthlyRent ? _self.monthlyRent : monthlyRent // ignore: cast_nullable_to_non_nullable
as double,dailyRent: null == dailyRent ? _self.dailyRent : dailyRent // ignore: cast_nullable_to_non_nullable
as double,securityDeposit: null == securityDeposit ? _self.securityDeposit : securityDeposit // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$BedItemDto {

 int get bedId; int get roomId; int get propertyId; String get bedNumber; int? get bedTypeId; String get bedTypeName; double get monthlyRent; BedStatus get status; String? get occupantName; String? get occupantPhone; int? get bookingId; String? get vacateDate; String? get rentStatus; String? get notes; bool get isActive;
/// Create a copy of BedItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BedItemDtoCopyWith<BedItemDto> get copyWith => _$BedItemDtoCopyWithImpl<BedItemDto>(this as BedItemDto, _$identity);

  /// Serializes this BedItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BedItemDto&&(identical(other.bedId, bedId) || other.bedId == bedId)&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.bedNumber, bedNumber) || other.bedNumber == bedNumber)&&(identical(other.bedTypeId, bedTypeId) || other.bedTypeId == bedTypeId)&&(identical(other.bedTypeName, bedTypeName) || other.bedTypeName == bedTypeName)&&(identical(other.monthlyRent, monthlyRent) || other.monthlyRent == monthlyRent)&&(identical(other.status, status) || other.status == status)&&(identical(other.occupantName, occupantName) || other.occupantName == occupantName)&&(identical(other.occupantPhone, occupantPhone) || other.occupantPhone == occupantPhone)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.vacateDate, vacateDate) || other.vacateDate == vacateDate)&&(identical(other.rentStatus, rentStatus) || other.rentStatus == rentStatus)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bedId,roomId,propertyId,bedNumber,bedTypeId,bedTypeName,monthlyRent,status,occupantName,occupantPhone,bookingId,vacateDate,rentStatus,notes,isActive);

@override
String toString() {
  return 'BedItemDto(bedId: $bedId, roomId: $roomId, propertyId: $propertyId, bedNumber: $bedNumber, bedTypeId: $bedTypeId, bedTypeName: $bedTypeName, monthlyRent: $monthlyRent, status: $status, occupantName: $occupantName, occupantPhone: $occupantPhone, bookingId: $bookingId, vacateDate: $vacateDate, rentStatus: $rentStatus, notes: $notes, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $BedItemDtoCopyWith<$Res>  {
  factory $BedItemDtoCopyWith(BedItemDto value, $Res Function(BedItemDto) _then) = _$BedItemDtoCopyWithImpl;
@useResult
$Res call({
 int bedId, int roomId, int propertyId, String bedNumber, int? bedTypeId, String bedTypeName, double monthlyRent, BedStatus status, String? occupantName, String? occupantPhone, int? bookingId, String? vacateDate, String? rentStatus, String? notes, bool isActive
});




}
/// @nodoc
class _$BedItemDtoCopyWithImpl<$Res>
    implements $BedItemDtoCopyWith<$Res> {
  _$BedItemDtoCopyWithImpl(this._self, this._then);

  final BedItemDto _self;
  final $Res Function(BedItemDto) _then;

/// Create a copy of BedItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bedId = null,Object? roomId = null,Object? propertyId = null,Object? bedNumber = null,Object? bedTypeId = freezed,Object? bedTypeName = null,Object? monthlyRent = null,Object? status = null,Object? occupantName = freezed,Object? occupantPhone = freezed,Object? bookingId = freezed,Object? vacateDate = freezed,Object? rentStatus = freezed,Object? notes = freezed,Object? isActive = null,}) {
  return _then(_self.copyWith(
bedId: null == bedId ? _self.bedId : bedId // ignore: cast_nullable_to_non_nullable
as int,roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as int,propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as int,bedNumber: null == bedNumber ? _self.bedNumber : bedNumber // ignore: cast_nullable_to_non_nullable
as String,bedTypeId: freezed == bedTypeId ? _self.bedTypeId : bedTypeId // ignore: cast_nullable_to_non_nullable
as int?,bedTypeName: null == bedTypeName ? _self.bedTypeName : bedTypeName // ignore: cast_nullable_to_non_nullable
as String,monthlyRent: null == monthlyRent ? _self.monthlyRent : monthlyRent // ignore: cast_nullable_to_non_nullable
as double,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BedStatus,occupantName: freezed == occupantName ? _self.occupantName : occupantName // ignore: cast_nullable_to_non_nullable
as String?,occupantPhone: freezed == occupantPhone ? _self.occupantPhone : occupantPhone // ignore: cast_nullable_to_non_nullable
as String?,bookingId: freezed == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as int?,vacateDate: freezed == vacateDate ? _self.vacateDate : vacateDate // ignore: cast_nullable_to_non_nullable
as String?,rentStatus: freezed == rentStatus ? _self.rentStatus : rentStatus // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BedItemDto].
extension BedItemDtoPatterns on BedItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BedItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BedItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BedItemDto value)  $default,){
final _that = this;
switch (_that) {
case _BedItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BedItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _BedItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int bedId,  int roomId,  int propertyId,  String bedNumber,  int? bedTypeId,  String bedTypeName,  double monthlyRent,  BedStatus status,  String? occupantName,  String? occupantPhone,  int? bookingId,  String? vacateDate,  String? rentStatus,  String? notes,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BedItemDto() when $default != null:
return $default(_that.bedId,_that.roomId,_that.propertyId,_that.bedNumber,_that.bedTypeId,_that.bedTypeName,_that.monthlyRent,_that.status,_that.occupantName,_that.occupantPhone,_that.bookingId,_that.vacateDate,_that.rentStatus,_that.notes,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int bedId,  int roomId,  int propertyId,  String bedNumber,  int? bedTypeId,  String bedTypeName,  double monthlyRent,  BedStatus status,  String? occupantName,  String? occupantPhone,  int? bookingId,  String? vacateDate,  String? rentStatus,  String? notes,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _BedItemDto():
return $default(_that.bedId,_that.roomId,_that.propertyId,_that.bedNumber,_that.bedTypeId,_that.bedTypeName,_that.monthlyRent,_that.status,_that.occupantName,_that.occupantPhone,_that.bookingId,_that.vacateDate,_that.rentStatus,_that.notes,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int bedId,  int roomId,  int propertyId,  String bedNumber,  int? bedTypeId,  String bedTypeName,  double monthlyRent,  BedStatus status,  String? occupantName,  String? occupantPhone,  int? bookingId,  String? vacateDate,  String? rentStatus,  String? notes,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _BedItemDto() when $default != null:
return $default(_that.bedId,_that.roomId,_that.propertyId,_that.bedNumber,_that.bedTypeId,_that.bedTypeName,_that.monthlyRent,_that.status,_that.occupantName,_that.occupantPhone,_that.bookingId,_that.vacateDate,_that.rentStatus,_that.notes,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BedItemDto extends BedItemDto {
  const _BedItemDto({required this.bedId, required this.roomId, this.propertyId = 0, required this.bedNumber, this.bedTypeId, this.bedTypeName = 'Single Bed', this.monthlyRent = 0.0, this.status = BedStatus.vacant, this.occupantName, this.occupantPhone, this.bookingId, this.vacateDate, this.rentStatus, this.notes, this.isActive = true}): super._();
  factory _BedItemDto.fromJson(Map<String, dynamic> json) => _$BedItemDtoFromJson(json);

@override final  int bedId;
@override final  int roomId;
@override@JsonKey() final  int propertyId;
@override final  String bedNumber;
@override final  int? bedTypeId;
@override@JsonKey() final  String bedTypeName;
@override@JsonKey() final  double monthlyRent;
@override@JsonKey() final  BedStatus status;
@override final  String? occupantName;
@override final  String? occupantPhone;
@override final  int? bookingId;
@override final  String? vacateDate;
@override final  String? rentStatus;
@override final  String? notes;
@override@JsonKey() final  bool isActive;

/// Create a copy of BedItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BedItemDtoCopyWith<_BedItemDto> get copyWith => __$BedItemDtoCopyWithImpl<_BedItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BedItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BedItemDto&&(identical(other.bedId, bedId) || other.bedId == bedId)&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.bedNumber, bedNumber) || other.bedNumber == bedNumber)&&(identical(other.bedTypeId, bedTypeId) || other.bedTypeId == bedTypeId)&&(identical(other.bedTypeName, bedTypeName) || other.bedTypeName == bedTypeName)&&(identical(other.monthlyRent, monthlyRent) || other.monthlyRent == monthlyRent)&&(identical(other.status, status) || other.status == status)&&(identical(other.occupantName, occupantName) || other.occupantName == occupantName)&&(identical(other.occupantPhone, occupantPhone) || other.occupantPhone == occupantPhone)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.vacateDate, vacateDate) || other.vacateDate == vacateDate)&&(identical(other.rentStatus, rentStatus) || other.rentStatus == rentStatus)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bedId,roomId,propertyId,bedNumber,bedTypeId,bedTypeName,monthlyRent,status,occupantName,occupantPhone,bookingId,vacateDate,rentStatus,notes,isActive);

@override
String toString() {
  return 'BedItemDto(bedId: $bedId, roomId: $roomId, propertyId: $propertyId, bedNumber: $bedNumber, bedTypeId: $bedTypeId, bedTypeName: $bedTypeName, monthlyRent: $monthlyRent, status: $status, occupantName: $occupantName, occupantPhone: $occupantPhone, bookingId: $bookingId, vacateDate: $vacateDate, rentStatus: $rentStatus, notes: $notes, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$BedItemDtoCopyWith<$Res> implements $BedItemDtoCopyWith<$Res> {
  factory _$BedItemDtoCopyWith(_BedItemDto value, $Res Function(_BedItemDto) _then) = __$BedItemDtoCopyWithImpl;
@override @useResult
$Res call({
 int bedId, int roomId, int propertyId, String bedNumber, int? bedTypeId, String bedTypeName, double monthlyRent, BedStatus status, String? occupantName, String? occupantPhone, int? bookingId, String? vacateDate, String? rentStatus, String? notes, bool isActive
});




}
/// @nodoc
class __$BedItemDtoCopyWithImpl<$Res>
    implements _$BedItemDtoCopyWith<$Res> {
  __$BedItemDtoCopyWithImpl(this._self, this._then);

  final _BedItemDto _self;
  final $Res Function(_BedItemDto) _then;

/// Create a copy of BedItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bedId = null,Object? roomId = null,Object? propertyId = null,Object? bedNumber = null,Object? bedTypeId = freezed,Object? bedTypeName = null,Object? monthlyRent = null,Object? status = null,Object? occupantName = freezed,Object? occupantPhone = freezed,Object? bookingId = freezed,Object? vacateDate = freezed,Object? rentStatus = freezed,Object? notes = freezed,Object? isActive = null,}) {
  return _then(_BedItemDto(
bedId: null == bedId ? _self.bedId : bedId // ignore: cast_nullable_to_non_nullable
as int,roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as int,propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as int,bedNumber: null == bedNumber ? _self.bedNumber : bedNumber // ignore: cast_nullable_to_non_nullable
as String,bedTypeId: freezed == bedTypeId ? _self.bedTypeId : bedTypeId // ignore: cast_nullable_to_non_nullable
as int?,bedTypeName: null == bedTypeName ? _self.bedTypeName : bedTypeName // ignore: cast_nullable_to_non_nullable
as String,monthlyRent: null == monthlyRent ? _self.monthlyRent : monthlyRent // ignore: cast_nullable_to_non_nullable
as double,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BedStatus,occupantName: freezed == occupantName ? _self.occupantName : occupantName // ignore: cast_nullable_to_non_nullable
as String?,occupantPhone: freezed == occupantPhone ? _self.occupantPhone : occupantPhone // ignore: cast_nullable_to_non_nullable
as String?,bookingId: freezed == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as int?,vacateDate: freezed == vacateDate ? _self.vacateDate : vacateDate // ignore: cast_nullable_to_non_nullable
as String?,rentStatus: freezed == rentStatus ? _self.rentStatus : rentStatus // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$RoomItemDto {

 int get roomId; int get propertyId; String get roomNumber; int? get floorId; String get floorName; int? get roomTypeId; String get roomTypeName; bool get isAc; bool get isAttachedBathroom; double get monthlyRent; double get securityDeposit; int get capacity; String? get description; bool get isActive; List<BedItemDto> get beds;
/// Create a copy of RoomItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomItemDtoCopyWith<RoomItemDto> get copyWith => _$RoomItemDtoCopyWithImpl<RoomItemDto>(this as RoomItemDto, _$identity);

  /// Serializes this RoomItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomItemDto&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.roomNumber, roomNumber) || other.roomNumber == roomNumber)&&(identical(other.floorId, floorId) || other.floorId == floorId)&&(identical(other.floorName, floorName) || other.floorName == floorName)&&(identical(other.roomTypeId, roomTypeId) || other.roomTypeId == roomTypeId)&&(identical(other.roomTypeName, roomTypeName) || other.roomTypeName == roomTypeName)&&(identical(other.isAc, isAc) || other.isAc == isAc)&&(identical(other.isAttachedBathroom, isAttachedBathroom) || other.isAttachedBathroom == isAttachedBathroom)&&(identical(other.monthlyRent, monthlyRent) || other.monthlyRent == monthlyRent)&&(identical(other.securityDeposit, securityDeposit) || other.securityDeposit == securityDeposit)&&(identical(other.capacity, capacity) || other.capacity == capacity)&&(identical(other.description, description) || other.description == description)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&const DeepCollectionEquality().equals(other.beds, beds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,roomId,propertyId,roomNumber,floorId,floorName,roomTypeId,roomTypeName,isAc,isAttachedBathroom,monthlyRent,securityDeposit,capacity,description,isActive,const DeepCollectionEquality().hash(beds));

@override
String toString() {
  return 'RoomItemDto(roomId: $roomId, propertyId: $propertyId, roomNumber: $roomNumber, floorId: $floorId, floorName: $floorName, roomTypeId: $roomTypeId, roomTypeName: $roomTypeName, isAc: $isAc, isAttachedBathroom: $isAttachedBathroom, monthlyRent: $monthlyRent, securityDeposit: $securityDeposit, capacity: $capacity, description: $description, isActive: $isActive, beds: $beds)';
}


}

/// @nodoc
abstract mixin class $RoomItemDtoCopyWith<$Res>  {
  factory $RoomItemDtoCopyWith(RoomItemDto value, $Res Function(RoomItemDto) _then) = _$RoomItemDtoCopyWithImpl;
@useResult
$Res call({
 int roomId, int propertyId, String roomNumber, int? floorId, String floorName, int? roomTypeId, String roomTypeName, bool isAc, bool isAttachedBathroom, double monthlyRent, double securityDeposit, int capacity, String? description, bool isActive, List<BedItemDto> beds
});




}
/// @nodoc
class _$RoomItemDtoCopyWithImpl<$Res>
    implements $RoomItemDtoCopyWith<$Res> {
  _$RoomItemDtoCopyWithImpl(this._self, this._then);

  final RoomItemDto _self;
  final $Res Function(RoomItemDto) _then;

/// Create a copy of RoomItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roomId = null,Object? propertyId = null,Object? roomNumber = null,Object? floorId = freezed,Object? floorName = null,Object? roomTypeId = freezed,Object? roomTypeName = null,Object? isAc = null,Object? isAttachedBathroom = null,Object? monthlyRent = null,Object? securityDeposit = null,Object? capacity = null,Object? description = freezed,Object? isActive = null,Object? beds = null,}) {
  return _then(_self.copyWith(
roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as int,propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as int,roomNumber: null == roomNumber ? _self.roomNumber : roomNumber // ignore: cast_nullable_to_non_nullable
as String,floorId: freezed == floorId ? _self.floorId : floorId // ignore: cast_nullable_to_non_nullable
as int?,floorName: null == floorName ? _self.floorName : floorName // ignore: cast_nullable_to_non_nullable
as String,roomTypeId: freezed == roomTypeId ? _self.roomTypeId : roomTypeId // ignore: cast_nullable_to_non_nullable
as int?,roomTypeName: null == roomTypeName ? _self.roomTypeName : roomTypeName // ignore: cast_nullable_to_non_nullable
as String,isAc: null == isAc ? _self.isAc : isAc // ignore: cast_nullable_to_non_nullable
as bool,isAttachedBathroom: null == isAttachedBathroom ? _self.isAttachedBathroom : isAttachedBathroom // ignore: cast_nullable_to_non_nullable
as bool,monthlyRent: null == monthlyRent ? _self.monthlyRent : monthlyRent // ignore: cast_nullable_to_non_nullable
as double,securityDeposit: null == securityDeposit ? _self.securityDeposit : securityDeposit // ignore: cast_nullable_to_non_nullable
as double,capacity: null == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,beds: null == beds ? _self.beds : beds // ignore: cast_nullable_to_non_nullable
as List<BedItemDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [RoomItemDto].
extension RoomItemDtoPatterns on RoomItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoomItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoomItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoomItemDto value)  $default,){
final _that = this;
switch (_that) {
case _RoomItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoomItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _RoomItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int roomId,  int propertyId,  String roomNumber,  int? floorId,  String floorName,  int? roomTypeId,  String roomTypeName,  bool isAc,  bool isAttachedBathroom,  double monthlyRent,  double securityDeposit,  int capacity,  String? description,  bool isActive,  List<BedItemDto> beds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoomItemDto() when $default != null:
return $default(_that.roomId,_that.propertyId,_that.roomNumber,_that.floorId,_that.floorName,_that.roomTypeId,_that.roomTypeName,_that.isAc,_that.isAttachedBathroom,_that.monthlyRent,_that.securityDeposit,_that.capacity,_that.description,_that.isActive,_that.beds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int roomId,  int propertyId,  String roomNumber,  int? floorId,  String floorName,  int? roomTypeId,  String roomTypeName,  bool isAc,  bool isAttachedBathroom,  double monthlyRent,  double securityDeposit,  int capacity,  String? description,  bool isActive,  List<BedItemDto> beds)  $default,) {final _that = this;
switch (_that) {
case _RoomItemDto():
return $default(_that.roomId,_that.propertyId,_that.roomNumber,_that.floorId,_that.floorName,_that.roomTypeId,_that.roomTypeName,_that.isAc,_that.isAttachedBathroom,_that.monthlyRent,_that.securityDeposit,_that.capacity,_that.description,_that.isActive,_that.beds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int roomId,  int propertyId,  String roomNumber,  int? floorId,  String floorName,  int? roomTypeId,  String roomTypeName,  bool isAc,  bool isAttachedBathroom,  double monthlyRent,  double securityDeposit,  int capacity,  String? description,  bool isActive,  List<BedItemDto> beds)?  $default,) {final _that = this;
switch (_that) {
case _RoomItemDto() when $default != null:
return $default(_that.roomId,_that.propertyId,_that.roomNumber,_that.floorId,_that.floorName,_that.roomTypeId,_that.roomTypeName,_that.isAc,_that.isAttachedBathroom,_that.monthlyRent,_that.securityDeposit,_that.capacity,_that.description,_that.isActive,_that.beds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RoomItemDto extends RoomItemDto {
  const _RoomItemDto({required this.roomId, this.propertyId = 0, required this.roomNumber, this.floorId, this.floorName = 'Ground Floor', this.roomTypeId, this.roomTypeName = 'Standard', this.isAc = false, this.isAttachedBathroom = false, this.monthlyRent = 0.0, this.securityDeposit = 0.0, this.capacity = 1, this.description, this.isActive = true, final  List<BedItemDto> beds = const <BedItemDto>[]}): _beds = beds,super._();
  factory _RoomItemDto.fromJson(Map<String, dynamic> json) => _$RoomItemDtoFromJson(json);

@override final  int roomId;
@override@JsonKey() final  int propertyId;
@override final  String roomNumber;
@override final  int? floorId;
@override@JsonKey() final  String floorName;
@override final  int? roomTypeId;
@override@JsonKey() final  String roomTypeName;
@override@JsonKey() final  bool isAc;
@override@JsonKey() final  bool isAttachedBathroom;
@override@JsonKey() final  double monthlyRent;
@override@JsonKey() final  double securityDeposit;
@override@JsonKey() final  int capacity;
@override final  String? description;
@override@JsonKey() final  bool isActive;
 final  List<BedItemDto> _beds;
@override@JsonKey() List<BedItemDto> get beds {
  if (_beds is EqualUnmodifiableListView) return _beds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_beds);
}


/// Create a copy of RoomItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoomItemDtoCopyWith<_RoomItemDto> get copyWith => __$RoomItemDtoCopyWithImpl<_RoomItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RoomItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoomItemDto&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.roomNumber, roomNumber) || other.roomNumber == roomNumber)&&(identical(other.floorId, floorId) || other.floorId == floorId)&&(identical(other.floorName, floorName) || other.floorName == floorName)&&(identical(other.roomTypeId, roomTypeId) || other.roomTypeId == roomTypeId)&&(identical(other.roomTypeName, roomTypeName) || other.roomTypeName == roomTypeName)&&(identical(other.isAc, isAc) || other.isAc == isAc)&&(identical(other.isAttachedBathroom, isAttachedBathroom) || other.isAttachedBathroom == isAttachedBathroom)&&(identical(other.monthlyRent, monthlyRent) || other.monthlyRent == monthlyRent)&&(identical(other.securityDeposit, securityDeposit) || other.securityDeposit == securityDeposit)&&(identical(other.capacity, capacity) || other.capacity == capacity)&&(identical(other.description, description) || other.description == description)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&const DeepCollectionEquality().equals(other._beds, _beds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,roomId,propertyId,roomNumber,floorId,floorName,roomTypeId,roomTypeName,isAc,isAttachedBathroom,monthlyRent,securityDeposit,capacity,description,isActive,const DeepCollectionEquality().hash(_beds));

@override
String toString() {
  return 'RoomItemDto(roomId: $roomId, propertyId: $propertyId, roomNumber: $roomNumber, floorId: $floorId, floorName: $floorName, roomTypeId: $roomTypeId, roomTypeName: $roomTypeName, isAc: $isAc, isAttachedBathroom: $isAttachedBathroom, monthlyRent: $monthlyRent, securityDeposit: $securityDeposit, capacity: $capacity, description: $description, isActive: $isActive, beds: $beds)';
}


}

/// @nodoc
abstract mixin class _$RoomItemDtoCopyWith<$Res> implements $RoomItemDtoCopyWith<$Res> {
  factory _$RoomItemDtoCopyWith(_RoomItemDto value, $Res Function(_RoomItemDto) _then) = __$RoomItemDtoCopyWithImpl;
@override @useResult
$Res call({
 int roomId, int propertyId, String roomNumber, int? floorId, String floorName, int? roomTypeId, String roomTypeName, bool isAc, bool isAttachedBathroom, double monthlyRent, double securityDeposit, int capacity, String? description, bool isActive, List<BedItemDto> beds
});




}
/// @nodoc
class __$RoomItemDtoCopyWithImpl<$Res>
    implements _$RoomItemDtoCopyWith<$Res> {
  __$RoomItemDtoCopyWithImpl(this._self, this._then);

  final _RoomItemDto _self;
  final $Res Function(_RoomItemDto) _then;

/// Create a copy of RoomItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? roomId = null,Object? propertyId = null,Object? roomNumber = null,Object? floorId = freezed,Object? floorName = null,Object? roomTypeId = freezed,Object? roomTypeName = null,Object? isAc = null,Object? isAttachedBathroom = null,Object? monthlyRent = null,Object? securityDeposit = null,Object? capacity = null,Object? description = freezed,Object? isActive = null,Object? beds = null,}) {
  return _then(_RoomItemDto(
roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as int,propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as int,roomNumber: null == roomNumber ? _self.roomNumber : roomNumber // ignore: cast_nullable_to_non_nullable
as String,floorId: freezed == floorId ? _self.floorId : floorId // ignore: cast_nullable_to_non_nullable
as int?,floorName: null == floorName ? _self.floorName : floorName // ignore: cast_nullable_to_non_nullable
as String,roomTypeId: freezed == roomTypeId ? _self.roomTypeId : roomTypeId // ignore: cast_nullable_to_non_nullable
as int?,roomTypeName: null == roomTypeName ? _self.roomTypeName : roomTypeName // ignore: cast_nullable_to_non_nullable
as String,isAc: null == isAc ? _self.isAc : isAc // ignore: cast_nullable_to_non_nullable
as bool,isAttachedBathroom: null == isAttachedBathroom ? _self.isAttachedBathroom : isAttachedBathroom // ignore: cast_nullable_to_non_nullable
as bool,monthlyRent: null == monthlyRent ? _self.monthlyRent : monthlyRent // ignore: cast_nullable_to_non_nullable
as double,securityDeposit: null == securityDeposit ? _self.securityDeposit : securityDeposit // ignore: cast_nullable_to_non_nullable
as double,capacity: null == capacity ? _self.capacity : capacity // ignore: cast_nullable_to_non_nullable
as int,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,beds: null == beds ? _self._beds : beds // ignore: cast_nullable_to_non_nullable
as List<BedItemDto>,
  ));
}


}


/// @nodoc
mixin _$RoomImageDto {

 String get fileName; String get url; String? get uploadedAt;
/// Create a copy of RoomImageDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomImageDtoCopyWith<RoomImageDto> get copyWith => _$RoomImageDtoCopyWithImpl<RoomImageDto>(this as RoomImageDto, _$identity);

  /// Serializes this RoomImageDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomImageDto&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.url, url) || other.url == url)&&(identical(other.uploadedAt, uploadedAt) || other.uploadedAt == uploadedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fileName,url,uploadedAt);

@override
String toString() {
  return 'RoomImageDto(fileName: $fileName, url: $url, uploadedAt: $uploadedAt)';
}


}

/// @nodoc
abstract mixin class $RoomImageDtoCopyWith<$Res>  {
  factory $RoomImageDtoCopyWith(RoomImageDto value, $Res Function(RoomImageDto) _then) = _$RoomImageDtoCopyWithImpl;
@useResult
$Res call({
 String fileName, String url, String? uploadedAt
});




}
/// @nodoc
class _$RoomImageDtoCopyWithImpl<$Res>
    implements $RoomImageDtoCopyWith<$Res> {
  _$RoomImageDtoCopyWithImpl(this._self, this._then);

  final RoomImageDto _self;
  final $Res Function(RoomImageDto) _then;

/// Create a copy of RoomImageDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fileName = null,Object? url = null,Object? uploadedAt = freezed,}) {
  return _then(_self.copyWith(
fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,uploadedAt: freezed == uploadedAt ? _self.uploadedAt : uploadedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RoomImageDto].
extension RoomImageDtoPatterns on RoomImageDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoomImageDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoomImageDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoomImageDto value)  $default,){
final _that = this;
switch (_that) {
case _RoomImageDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoomImageDto value)?  $default,){
final _that = this;
switch (_that) {
case _RoomImageDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fileName,  String url,  String? uploadedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoomImageDto() when $default != null:
return $default(_that.fileName,_that.url,_that.uploadedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fileName,  String url,  String? uploadedAt)  $default,) {final _that = this;
switch (_that) {
case _RoomImageDto():
return $default(_that.fileName,_that.url,_that.uploadedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fileName,  String url,  String? uploadedAt)?  $default,) {final _that = this;
switch (_that) {
case _RoomImageDto() when $default != null:
return $default(_that.fileName,_that.url,_that.uploadedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RoomImageDto implements RoomImageDto {
  const _RoomImageDto({required this.fileName, required this.url, this.uploadedAt});
  factory _RoomImageDto.fromJson(Map<String, dynamic> json) => _$RoomImageDtoFromJson(json);

@override final  String fileName;
@override final  String url;
@override final  String? uploadedAt;

/// Create a copy of RoomImageDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoomImageDtoCopyWith<_RoomImageDto> get copyWith => __$RoomImageDtoCopyWithImpl<_RoomImageDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RoomImageDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoomImageDto&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.url, url) || other.url == url)&&(identical(other.uploadedAt, uploadedAt) || other.uploadedAt == uploadedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fileName,url,uploadedAt);

@override
String toString() {
  return 'RoomImageDto(fileName: $fileName, url: $url, uploadedAt: $uploadedAt)';
}


}

/// @nodoc
abstract mixin class _$RoomImageDtoCopyWith<$Res> implements $RoomImageDtoCopyWith<$Res> {
  factory _$RoomImageDtoCopyWith(_RoomImageDto value, $Res Function(_RoomImageDto) _then) = __$RoomImageDtoCopyWithImpl;
@override @useResult
$Res call({
 String fileName, String url, String? uploadedAt
});




}
/// @nodoc
class __$RoomImageDtoCopyWithImpl<$Res>
    implements _$RoomImageDtoCopyWith<$Res> {
  __$RoomImageDtoCopyWithImpl(this._self, this._then);

  final _RoomImageDto _self;
  final $Res Function(_RoomImageDto) _then;

/// Create a copy of RoomImageDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fileName = null,Object? url = null,Object? uploadedAt = freezed,}) {
  return _then(_RoomImageDto(
fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,uploadedAt: freezed == uploadedAt ? _self.uploadedAt : uploadedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$RoomCleaningLogDto {

 int get cleaningId; int get roomId; String get cleanedAt; String get cleanedBy; String get status; String? get notes;
/// Create a copy of RoomCleaningLogDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomCleaningLogDtoCopyWith<RoomCleaningLogDto> get copyWith => _$RoomCleaningLogDtoCopyWithImpl<RoomCleaningLogDto>(this as RoomCleaningLogDto, _$identity);

  /// Serializes this RoomCleaningLogDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RoomCleaningLogDto&&(identical(other.cleaningId, cleaningId) || other.cleaningId == cleaningId)&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.cleanedAt, cleanedAt) || other.cleanedAt == cleanedAt)&&(identical(other.cleanedBy, cleanedBy) || other.cleanedBy == cleanedBy)&&(identical(other.status, status) || other.status == status)&&(identical(other.notes, notes) || other.notes == notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,cleaningId,roomId,cleanedAt,cleanedBy,status,notes);

@override
String toString() {
  return 'RoomCleaningLogDto(cleaningId: $cleaningId, roomId: $roomId, cleanedAt: $cleanedAt, cleanedBy: $cleanedBy, status: $status, notes: $notes)';
}


}

/// @nodoc
abstract mixin class $RoomCleaningLogDtoCopyWith<$Res>  {
  factory $RoomCleaningLogDtoCopyWith(RoomCleaningLogDto value, $Res Function(RoomCleaningLogDto) _then) = _$RoomCleaningLogDtoCopyWithImpl;
@useResult
$Res call({
 int cleaningId, int roomId, String cleanedAt, String cleanedBy, String status, String? notes
});




}
/// @nodoc
class _$RoomCleaningLogDtoCopyWithImpl<$Res>
    implements $RoomCleaningLogDtoCopyWith<$Res> {
  _$RoomCleaningLogDtoCopyWithImpl(this._self, this._then);

  final RoomCleaningLogDto _self;
  final $Res Function(RoomCleaningLogDto) _then;

/// Create a copy of RoomCleaningLogDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cleaningId = null,Object? roomId = null,Object? cleanedAt = null,Object? cleanedBy = null,Object? status = null,Object? notes = freezed,}) {
  return _then(_self.copyWith(
cleaningId: null == cleaningId ? _self.cleaningId : cleaningId // ignore: cast_nullable_to_non_nullable
as int,roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as int,cleanedAt: null == cleanedAt ? _self.cleanedAt : cleanedAt // ignore: cast_nullable_to_non_nullable
as String,cleanedBy: null == cleanedBy ? _self.cleanedBy : cleanedBy // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RoomCleaningLogDto].
extension RoomCleaningLogDtoPatterns on RoomCleaningLogDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RoomCleaningLogDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RoomCleaningLogDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RoomCleaningLogDto value)  $default,){
final _that = this;
switch (_that) {
case _RoomCleaningLogDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RoomCleaningLogDto value)?  $default,){
final _that = this;
switch (_that) {
case _RoomCleaningLogDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int cleaningId,  int roomId,  String cleanedAt,  String cleanedBy,  String status,  String? notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RoomCleaningLogDto() when $default != null:
return $default(_that.cleaningId,_that.roomId,_that.cleanedAt,_that.cleanedBy,_that.status,_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int cleaningId,  int roomId,  String cleanedAt,  String cleanedBy,  String status,  String? notes)  $default,) {final _that = this;
switch (_that) {
case _RoomCleaningLogDto():
return $default(_that.cleaningId,_that.roomId,_that.cleanedAt,_that.cleanedBy,_that.status,_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int cleaningId,  int roomId,  String cleanedAt,  String cleanedBy,  String status,  String? notes)?  $default,) {final _that = this;
switch (_that) {
case _RoomCleaningLogDto() when $default != null:
return $default(_that.cleaningId,_that.roomId,_that.cleanedAt,_that.cleanedBy,_that.status,_that.notes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RoomCleaningLogDto implements RoomCleaningLogDto {
  const _RoomCleaningLogDto({this.cleaningId = 0, this.roomId = 0, required this.cleanedAt, required this.cleanedBy, this.status = 'Completed', this.notes});
  factory _RoomCleaningLogDto.fromJson(Map<String, dynamic> json) => _$RoomCleaningLogDtoFromJson(json);

@override@JsonKey() final  int cleaningId;
@override@JsonKey() final  int roomId;
@override final  String cleanedAt;
@override final  String cleanedBy;
@override@JsonKey() final  String status;
@override final  String? notes;

/// Create a copy of RoomCleaningLogDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoomCleaningLogDtoCopyWith<_RoomCleaningLogDto> get copyWith => __$RoomCleaningLogDtoCopyWithImpl<_RoomCleaningLogDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RoomCleaningLogDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RoomCleaningLogDto&&(identical(other.cleaningId, cleaningId) || other.cleaningId == cleaningId)&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.cleanedAt, cleanedAt) || other.cleanedAt == cleanedAt)&&(identical(other.cleanedBy, cleanedBy) || other.cleanedBy == cleanedBy)&&(identical(other.status, status) || other.status == status)&&(identical(other.notes, notes) || other.notes == notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,cleaningId,roomId,cleanedAt,cleanedBy,status,notes);

@override
String toString() {
  return 'RoomCleaningLogDto(cleaningId: $cleaningId, roomId: $roomId, cleanedAt: $cleanedAt, cleanedBy: $cleanedBy, status: $status, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$RoomCleaningLogDtoCopyWith<$Res> implements $RoomCleaningLogDtoCopyWith<$Res> {
  factory _$RoomCleaningLogDtoCopyWith(_RoomCleaningLogDto value, $Res Function(_RoomCleaningLogDto) _then) = __$RoomCleaningLogDtoCopyWithImpl;
@override @useResult
$Res call({
 int cleaningId, int roomId, String cleanedAt, String cleanedBy, String status, String? notes
});




}
/// @nodoc
class __$RoomCleaningLogDtoCopyWithImpl<$Res>
    implements _$RoomCleaningLogDtoCopyWith<$Res> {
  __$RoomCleaningLogDtoCopyWithImpl(this._self, this._then);

  final _RoomCleaningLogDto _self;
  final $Res Function(_RoomCleaningLogDto) _then;

/// Create a copy of RoomCleaningLogDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cleaningId = null,Object? roomId = null,Object? cleanedAt = null,Object? cleanedBy = null,Object? status = null,Object? notes = freezed,}) {
  return _then(_RoomCleaningLogDto(
cleaningId: null == cleaningId ? _self.cleaningId : cleaningId // ignore: cast_nullable_to_non_nullable
as int,roomId: null == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as int,cleanedAt: null == cleanedAt ? _self.cleanedAt : cleanedAt // ignore: cast_nullable_to_non_nullable
as String,cleanedBy: null == cleanedBy ? _self.cleanedBy : cleanedBy // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
