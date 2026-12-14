// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'property_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PropertyTypeDto {

 int get propertyTypeId; String get propertyTypeName; String? get description;
/// Create a copy of PropertyTypeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PropertyTypeDtoCopyWith<PropertyTypeDto> get copyWith => _$PropertyTypeDtoCopyWithImpl<PropertyTypeDto>(this as PropertyTypeDto, _$identity);

  /// Serializes this PropertyTypeDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PropertyTypeDto&&(identical(other.propertyTypeId, propertyTypeId) || other.propertyTypeId == propertyTypeId)&&(identical(other.propertyTypeName, propertyTypeName) || other.propertyTypeName == propertyTypeName)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,propertyTypeId,propertyTypeName,description);

@override
String toString() {
  return 'PropertyTypeDto(propertyTypeId: $propertyTypeId, propertyTypeName: $propertyTypeName, description: $description)';
}


}

/// @nodoc
abstract mixin class $PropertyTypeDtoCopyWith<$Res>  {
  factory $PropertyTypeDtoCopyWith(PropertyTypeDto value, $Res Function(PropertyTypeDto) _then) = _$PropertyTypeDtoCopyWithImpl;
@useResult
$Res call({
 int propertyTypeId, String propertyTypeName, String? description
});




}
/// @nodoc
class _$PropertyTypeDtoCopyWithImpl<$Res>
    implements $PropertyTypeDtoCopyWith<$Res> {
  _$PropertyTypeDtoCopyWithImpl(this._self, this._then);

  final PropertyTypeDto _self;
  final $Res Function(PropertyTypeDto) _then;

/// Create a copy of PropertyTypeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? propertyTypeId = null,Object? propertyTypeName = null,Object? description = freezed,}) {
  return _then(_self.copyWith(
propertyTypeId: null == propertyTypeId ? _self.propertyTypeId : propertyTypeId // ignore: cast_nullable_to_non_nullable
as int,propertyTypeName: null == propertyTypeName ? _self.propertyTypeName : propertyTypeName // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PropertyTypeDto].
extension PropertyTypeDtoPatterns on PropertyTypeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PropertyTypeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PropertyTypeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PropertyTypeDto value)  $default,){
final _that = this;
switch (_that) {
case _PropertyTypeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PropertyTypeDto value)?  $default,){
final _that = this;
switch (_that) {
case _PropertyTypeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int propertyTypeId,  String propertyTypeName,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PropertyTypeDto() when $default != null:
return $default(_that.propertyTypeId,_that.propertyTypeName,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int propertyTypeId,  String propertyTypeName,  String? description)  $default,) {final _that = this;
switch (_that) {
case _PropertyTypeDto():
return $default(_that.propertyTypeId,_that.propertyTypeName,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int propertyTypeId,  String propertyTypeName,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _PropertyTypeDto() when $default != null:
return $default(_that.propertyTypeId,_that.propertyTypeName,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PropertyTypeDto implements PropertyTypeDto {
  const _PropertyTypeDto({required this.propertyTypeId, required this.propertyTypeName, this.description});
  factory _PropertyTypeDto.fromJson(Map<String, dynamic> json) => _$PropertyTypeDtoFromJson(json);

@override final  int propertyTypeId;
@override final  String propertyTypeName;
@override final  String? description;

/// Create a copy of PropertyTypeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PropertyTypeDtoCopyWith<_PropertyTypeDto> get copyWith => __$PropertyTypeDtoCopyWithImpl<_PropertyTypeDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PropertyTypeDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PropertyTypeDto&&(identical(other.propertyTypeId, propertyTypeId) || other.propertyTypeId == propertyTypeId)&&(identical(other.propertyTypeName, propertyTypeName) || other.propertyTypeName == propertyTypeName)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,propertyTypeId,propertyTypeName,description);

@override
String toString() {
  return 'PropertyTypeDto(propertyTypeId: $propertyTypeId, propertyTypeName: $propertyTypeName, description: $description)';
}


}

/// @nodoc
abstract mixin class _$PropertyTypeDtoCopyWith<$Res> implements $PropertyTypeDtoCopyWith<$Res> {
  factory _$PropertyTypeDtoCopyWith(_PropertyTypeDto value, $Res Function(_PropertyTypeDto) _then) = __$PropertyTypeDtoCopyWithImpl;
@override @useResult
$Res call({
 int propertyTypeId, String propertyTypeName, String? description
});




}
/// @nodoc
class __$PropertyTypeDtoCopyWithImpl<$Res>
    implements _$PropertyTypeDtoCopyWith<$Res> {
  __$PropertyTypeDtoCopyWithImpl(this._self, this._then);

  final _PropertyTypeDto _self;
  final $Res Function(_PropertyTypeDto) _then;

/// Create a copy of PropertyTypeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? propertyTypeId = null,Object? propertyTypeName = null,Object? description = freezed,}) {
  return _then(_PropertyTypeDto(
propertyTypeId: null == propertyTypeId ? _self.propertyTypeId : propertyTypeId // ignore: cast_nullable_to_non_nullable
as int,propertyTypeName: null == propertyTypeName ? _self.propertyTypeName : propertyTypeName // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PropertyItemDto {

 int get propertyId; String get propertyName; int? get propertyTypeId; String get propertyTypeName; String? get address; String? get city; String? get state; String? get contactNumber; String? get email; String? get houseRules; int get defaultNoticePeriodDays; String? get gstin; int get totalRooms; int get totalBeds; bool get isActive;
/// Create a copy of PropertyItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PropertyItemDtoCopyWith<PropertyItemDto> get copyWith => _$PropertyItemDtoCopyWithImpl<PropertyItemDto>(this as PropertyItemDto, _$identity);

  /// Serializes this PropertyItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PropertyItemDto&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.propertyName, propertyName) || other.propertyName == propertyName)&&(identical(other.propertyTypeId, propertyTypeId) || other.propertyTypeId == propertyTypeId)&&(identical(other.propertyTypeName, propertyTypeName) || other.propertyTypeName == propertyTypeName)&&(identical(other.address, address) || other.address == address)&&(identical(other.city, city) || other.city == city)&&(identical(other.state, state) || other.state == state)&&(identical(other.contactNumber, contactNumber) || other.contactNumber == contactNumber)&&(identical(other.email, email) || other.email == email)&&(identical(other.houseRules, houseRules) || other.houseRules == houseRules)&&(identical(other.defaultNoticePeriodDays, defaultNoticePeriodDays) || other.defaultNoticePeriodDays == defaultNoticePeriodDays)&&(identical(other.gstin, gstin) || other.gstin == gstin)&&(identical(other.totalRooms, totalRooms) || other.totalRooms == totalRooms)&&(identical(other.totalBeds, totalBeds) || other.totalBeds == totalBeds)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,propertyId,propertyName,propertyTypeId,propertyTypeName,address,city,state,contactNumber,email,houseRules,defaultNoticePeriodDays,gstin,totalRooms,totalBeds,isActive);

@override
String toString() {
  return 'PropertyItemDto(propertyId: $propertyId, propertyName: $propertyName, propertyTypeId: $propertyTypeId, propertyTypeName: $propertyTypeName, address: $address, city: $city, state: $state, contactNumber: $contactNumber, email: $email, houseRules: $houseRules, defaultNoticePeriodDays: $defaultNoticePeriodDays, gstin: $gstin, totalRooms: $totalRooms, totalBeds: $totalBeds, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class $PropertyItemDtoCopyWith<$Res>  {
  factory $PropertyItemDtoCopyWith(PropertyItemDto value, $Res Function(PropertyItemDto) _then) = _$PropertyItemDtoCopyWithImpl;
@useResult
$Res call({
 int propertyId, String propertyName, int? propertyTypeId, String propertyTypeName, String? address, String? city, String? state, String? contactNumber, String? email, String? houseRules, int defaultNoticePeriodDays, String? gstin, int totalRooms, int totalBeds, bool isActive
});




}
/// @nodoc
class _$PropertyItemDtoCopyWithImpl<$Res>
    implements $PropertyItemDtoCopyWith<$Res> {
  _$PropertyItemDtoCopyWithImpl(this._self, this._then);

  final PropertyItemDto _self;
  final $Res Function(PropertyItemDto) _then;

/// Create a copy of PropertyItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? propertyId = null,Object? propertyName = null,Object? propertyTypeId = freezed,Object? propertyTypeName = null,Object? address = freezed,Object? city = freezed,Object? state = freezed,Object? contactNumber = freezed,Object? email = freezed,Object? houseRules = freezed,Object? defaultNoticePeriodDays = null,Object? gstin = freezed,Object? totalRooms = null,Object? totalBeds = null,Object? isActive = null,}) {
  return _then(_self.copyWith(
propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as int,propertyName: null == propertyName ? _self.propertyName : propertyName // ignore: cast_nullable_to_non_nullable
as String,propertyTypeId: freezed == propertyTypeId ? _self.propertyTypeId : propertyTypeId // ignore: cast_nullable_to_non_nullable
as int?,propertyTypeName: null == propertyTypeName ? _self.propertyTypeName : propertyTypeName // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,state: freezed == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String?,contactNumber: freezed == contactNumber ? _self.contactNumber : contactNumber // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,houseRules: freezed == houseRules ? _self.houseRules : houseRules // ignore: cast_nullable_to_non_nullable
as String?,defaultNoticePeriodDays: null == defaultNoticePeriodDays ? _self.defaultNoticePeriodDays : defaultNoticePeriodDays // ignore: cast_nullable_to_non_nullable
as int,gstin: freezed == gstin ? _self.gstin : gstin // ignore: cast_nullable_to_non_nullable
as String?,totalRooms: null == totalRooms ? _self.totalRooms : totalRooms // ignore: cast_nullable_to_non_nullable
as int,totalBeds: null == totalBeds ? _self.totalBeds : totalBeds // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PropertyItemDto].
extension PropertyItemDtoPatterns on PropertyItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PropertyItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PropertyItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PropertyItemDto value)  $default,){
final _that = this;
switch (_that) {
case _PropertyItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PropertyItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _PropertyItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int propertyId,  String propertyName,  int? propertyTypeId,  String propertyTypeName,  String? address,  String? city,  String? state,  String? contactNumber,  String? email,  String? houseRules,  int defaultNoticePeriodDays,  String? gstin,  int totalRooms,  int totalBeds,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PropertyItemDto() when $default != null:
return $default(_that.propertyId,_that.propertyName,_that.propertyTypeId,_that.propertyTypeName,_that.address,_that.city,_that.state,_that.contactNumber,_that.email,_that.houseRules,_that.defaultNoticePeriodDays,_that.gstin,_that.totalRooms,_that.totalBeds,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int propertyId,  String propertyName,  int? propertyTypeId,  String propertyTypeName,  String? address,  String? city,  String? state,  String? contactNumber,  String? email,  String? houseRules,  int defaultNoticePeriodDays,  String? gstin,  int totalRooms,  int totalBeds,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _PropertyItemDto():
return $default(_that.propertyId,_that.propertyName,_that.propertyTypeId,_that.propertyTypeName,_that.address,_that.city,_that.state,_that.contactNumber,_that.email,_that.houseRules,_that.defaultNoticePeriodDays,_that.gstin,_that.totalRooms,_that.totalBeds,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int propertyId,  String propertyName,  int? propertyTypeId,  String propertyTypeName,  String? address,  String? city,  String? state,  String? contactNumber,  String? email,  String? houseRules,  int defaultNoticePeriodDays,  String? gstin,  int totalRooms,  int totalBeds,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _PropertyItemDto() when $default != null:
return $default(_that.propertyId,_that.propertyName,_that.propertyTypeId,_that.propertyTypeName,_that.address,_that.city,_that.state,_that.contactNumber,_that.email,_that.houseRules,_that.defaultNoticePeriodDays,_that.gstin,_that.totalRooms,_that.totalBeds,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PropertyItemDto implements PropertyItemDto {
  const _PropertyItemDto({required this.propertyId, required this.propertyName, this.propertyTypeId, this.propertyTypeName = 'PG / Hostel', this.address, this.city, this.state, this.contactNumber, this.email, this.houseRules, this.defaultNoticePeriodDays = 30, this.gstin, this.totalRooms = 0, this.totalBeds = 0, this.isActive = true});
  factory _PropertyItemDto.fromJson(Map<String, dynamic> json) => _$PropertyItemDtoFromJson(json);

@override final  int propertyId;
@override final  String propertyName;
@override final  int? propertyTypeId;
@override@JsonKey() final  String propertyTypeName;
@override final  String? address;
@override final  String? city;
@override final  String? state;
@override final  String? contactNumber;
@override final  String? email;
@override final  String? houseRules;
@override@JsonKey() final  int defaultNoticePeriodDays;
@override final  String? gstin;
@override@JsonKey() final  int totalRooms;
@override@JsonKey() final  int totalBeds;
@override@JsonKey() final  bool isActive;

/// Create a copy of PropertyItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PropertyItemDtoCopyWith<_PropertyItemDto> get copyWith => __$PropertyItemDtoCopyWithImpl<_PropertyItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PropertyItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PropertyItemDto&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.propertyName, propertyName) || other.propertyName == propertyName)&&(identical(other.propertyTypeId, propertyTypeId) || other.propertyTypeId == propertyTypeId)&&(identical(other.propertyTypeName, propertyTypeName) || other.propertyTypeName == propertyTypeName)&&(identical(other.address, address) || other.address == address)&&(identical(other.city, city) || other.city == city)&&(identical(other.state, state) || other.state == state)&&(identical(other.contactNumber, contactNumber) || other.contactNumber == contactNumber)&&(identical(other.email, email) || other.email == email)&&(identical(other.houseRules, houseRules) || other.houseRules == houseRules)&&(identical(other.defaultNoticePeriodDays, defaultNoticePeriodDays) || other.defaultNoticePeriodDays == defaultNoticePeriodDays)&&(identical(other.gstin, gstin) || other.gstin == gstin)&&(identical(other.totalRooms, totalRooms) || other.totalRooms == totalRooms)&&(identical(other.totalBeds, totalBeds) || other.totalBeds == totalBeds)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,propertyId,propertyName,propertyTypeId,propertyTypeName,address,city,state,contactNumber,email,houseRules,defaultNoticePeriodDays,gstin,totalRooms,totalBeds,isActive);

@override
String toString() {
  return 'PropertyItemDto(propertyId: $propertyId, propertyName: $propertyName, propertyTypeId: $propertyTypeId, propertyTypeName: $propertyTypeName, address: $address, city: $city, state: $state, contactNumber: $contactNumber, email: $email, houseRules: $houseRules, defaultNoticePeriodDays: $defaultNoticePeriodDays, gstin: $gstin, totalRooms: $totalRooms, totalBeds: $totalBeds, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$PropertyItemDtoCopyWith<$Res> implements $PropertyItemDtoCopyWith<$Res> {
  factory _$PropertyItemDtoCopyWith(_PropertyItemDto value, $Res Function(_PropertyItemDto) _then) = __$PropertyItemDtoCopyWithImpl;
@override @useResult
$Res call({
 int propertyId, String propertyName, int? propertyTypeId, String propertyTypeName, String? address, String? city, String? state, String? contactNumber, String? email, String? houseRules, int defaultNoticePeriodDays, String? gstin, int totalRooms, int totalBeds, bool isActive
});




}
/// @nodoc
class __$PropertyItemDtoCopyWithImpl<$Res>
    implements _$PropertyItemDtoCopyWith<$Res> {
  __$PropertyItemDtoCopyWithImpl(this._self, this._then);

  final _PropertyItemDto _self;
  final $Res Function(_PropertyItemDto) _then;

/// Create a copy of PropertyItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? propertyId = null,Object? propertyName = null,Object? propertyTypeId = freezed,Object? propertyTypeName = null,Object? address = freezed,Object? city = freezed,Object? state = freezed,Object? contactNumber = freezed,Object? email = freezed,Object? houseRules = freezed,Object? defaultNoticePeriodDays = null,Object? gstin = freezed,Object? totalRooms = null,Object? totalBeds = null,Object? isActive = null,}) {
  return _then(_PropertyItemDto(
propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as int,propertyName: null == propertyName ? _self.propertyName : propertyName // ignore: cast_nullable_to_non_nullable
as String,propertyTypeId: freezed == propertyTypeId ? _self.propertyTypeId : propertyTypeId // ignore: cast_nullable_to_non_nullable
as int?,propertyTypeName: null == propertyTypeName ? _self.propertyTypeName : propertyTypeName // ignore: cast_nullable_to_non_nullable
as String,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,state: freezed == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String?,contactNumber: freezed == contactNumber ? _self.contactNumber : contactNumber // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,houseRules: freezed == houseRules ? _self.houseRules : houseRules // ignore: cast_nullable_to_non_nullable
as String?,defaultNoticePeriodDays: null == defaultNoticePeriodDays ? _self.defaultNoticePeriodDays : defaultNoticePeriodDays // ignore: cast_nullable_to_non_nullable
as int,gstin: freezed == gstin ? _self.gstin : gstin // ignore: cast_nullable_to_non_nullable
as String?,totalRooms: null == totalRooms ? _self.totalRooms : totalRooms // ignore: cast_nullable_to_non_nullable
as int,totalBeds: null == totalBeds ? _self.totalBeds : totalBeds // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
