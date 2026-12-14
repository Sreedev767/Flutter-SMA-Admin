// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_permissions_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AccessiblePropertyItem {

 int get propertyId; String get propertyName; String get propertyType; String? get city; String? get address; bool get isDefault; bool get isSubscriptionActive;
/// Create a copy of AccessiblePropertyItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccessiblePropertyItemCopyWith<AccessiblePropertyItem> get copyWith => _$AccessiblePropertyItemCopyWithImpl<AccessiblePropertyItem>(this as AccessiblePropertyItem, _$identity);

  /// Serializes this AccessiblePropertyItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccessiblePropertyItem&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.propertyName, propertyName) || other.propertyName == propertyName)&&(identical(other.propertyType, propertyType) || other.propertyType == propertyType)&&(identical(other.city, city) || other.city == city)&&(identical(other.address, address) || other.address == address)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault)&&(identical(other.isSubscriptionActive, isSubscriptionActive) || other.isSubscriptionActive == isSubscriptionActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,propertyId,propertyName,propertyType,city,address,isDefault,isSubscriptionActive);

@override
String toString() {
  return 'AccessiblePropertyItem(propertyId: $propertyId, propertyName: $propertyName, propertyType: $propertyType, city: $city, address: $address, isDefault: $isDefault, isSubscriptionActive: $isSubscriptionActive)';
}


}

/// @nodoc
abstract mixin class $AccessiblePropertyItemCopyWith<$Res>  {
  factory $AccessiblePropertyItemCopyWith(AccessiblePropertyItem value, $Res Function(AccessiblePropertyItem) _then) = _$AccessiblePropertyItemCopyWithImpl;
@useResult
$Res call({
 int propertyId, String propertyName, String propertyType, String? city, String? address, bool isDefault, bool isSubscriptionActive
});




}
/// @nodoc
class _$AccessiblePropertyItemCopyWithImpl<$Res>
    implements $AccessiblePropertyItemCopyWith<$Res> {
  _$AccessiblePropertyItemCopyWithImpl(this._self, this._then);

  final AccessiblePropertyItem _self;
  final $Res Function(AccessiblePropertyItem) _then;

/// Create a copy of AccessiblePropertyItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? propertyId = null,Object? propertyName = null,Object? propertyType = null,Object? city = freezed,Object? address = freezed,Object? isDefault = null,Object? isSubscriptionActive = null,}) {
  return _then(_self.copyWith(
propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as int,propertyName: null == propertyName ? _self.propertyName : propertyName // ignore: cast_nullable_to_non_nullable
as String,propertyType: null == propertyType ? _self.propertyType : propertyType // ignore: cast_nullable_to_non_nullable
as String,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,isSubscriptionActive: null == isSubscriptionActive ? _self.isSubscriptionActive : isSubscriptionActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AccessiblePropertyItem].
extension AccessiblePropertyItemPatterns on AccessiblePropertyItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccessiblePropertyItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccessiblePropertyItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccessiblePropertyItem value)  $default,){
final _that = this;
switch (_that) {
case _AccessiblePropertyItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccessiblePropertyItem value)?  $default,){
final _that = this;
switch (_that) {
case _AccessiblePropertyItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int propertyId,  String propertyName,  String propertyType,  String? city,  String? address,  bool isDefault,  bool isSubscriptionActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccessiblePropertyItem() when $default != null:
return $default(_that.propertyId,_that.propertyName,_that.propertyType,_that.city,_that.address,_that.isDefault,_that.isSubscriptionActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int propertyId,  String propertyName,  String propertyType,  String? city,  String? address,  bool isDefault,  bool isSubscriptionActive)  $default,) {final _that = this;
switch (_that) {
case _AccessiblePropertyItem():
return $default(_that.propertyId,_that.propertyName,_that.propertyType,_that.city,_that.address,_that.isDefault,_that.isSubscriptionActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int propertyId,  String propertyName,  String propertyType,  String? city,  String? address,  bool isDefault,  bool isSubscriptionActive)?  $default,) {final _that = this;
switch (_that) {
case _AccessiblePropertyItem() when $default != null:
return $default(_that.propertyId,_that.propertyName,_that.propertyType,_that.city,_that.address,_that.isDefault,_that.isSubscriptionActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AccessiblePropertyItem implements AccessiblePropertyItem {
  const _AccessiblePropertyItem({this.propertyId = 0, this.propertyName = '', this.propertyType = '', this.city, this.address, this.isDefault = false, this.isSubscriptionActive = true});
  factory _AccessiblePropertyItem.fromJson(Map<String, dynamic> json) => _$AccessiblePropertyItemFromJson(json);

@override@JsonKey() final  int propertyId;
@override@JsonKey() final  String propertyName;
@override@JsonKey() final  String propertyType;
@override final  String? city;
@override final  String? address;
@override@JsonKey() final  bool isDefault;
@override@JsonKey() final  bool isSubscriptionActive;

/// Create a copy of AccessiblePropertyItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccessiblePropertyItemCopyWith<_AccessiblePropertyItem> get copyWith => __$AccessiblePropertyItemCopyWithImpl<_AccessiblePropertyItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AccessiblePropertyItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccessiblePropertyItem&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.propertyName, propertyName) || other.propertyName == propertyName)&&(identical(other.propertyType, propertyType) || other.propertyType == propertyType)&&(identical(other.city, city) || other.city == city)&&(identical(other.address, address) || other.address == address)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault)&&(identical(other.isSubscriptionActive, isSubscriptionActive) || other.isSubscriptionActive == isSubscriptionActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,propertyId,propertyName,propertyType,city,address,isDefault,isSubscriptionActive);

@override
String toString() {
  return 'AccessiblePropertyItem(propertyId: $propertyId, propertyName: $propertyName, propertyType: $propertyType, city: $city, address: $address, isDefault: $isDefault, isSubscriptionActive: $isSubscriptionActive)';
}


}

/// @nodoc
abstract mixin class _$AccessiblePropertyItemCopyWith<$Res> implements $AccessiblePropertyItemCopyWith<$Res> {
  factory _$AccessiblePropertyItemCopyWith(_AccessiblePropertyItem value, $Res Function(_AccessiblePropertyItem) _then) = __$AccessiblePropertyItemCopyWithImpl;
@override @useResult
$Res call({
 int propertyId, String propertyName, String propertyType, String? city, String? address, bool isDefault, bool isSubscriptionActive
});




}
/// @nodoc
class __$AccessiblePropertyItemCopyWithImpl<$Res>
    implements _$AccessiblePropertyItemCopyWith<$Res> {
  __$AccessiblePropertyItemCopyWithImpl(this._self, this._then);

  final _AccessiblePropertyItem _self;
  final $Res Function(_AccessiblePropertyItem) _then;

/// Create a copy of AccessiblePropertyItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? propertyId = null,Object? propertyName = null,Object? propertyType = null,Object? city = freezed,Object? address = freezed,Object? isDefault = null,Object? isSubscriptionActive = null,}) {
  return _then(_AccessiblePropertyItem(
propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as int,propertyName: null == propertyName ? _self.propertyName : propertyName // ignore: cast_nullable_to_non_nullable
as String,propertyType: null == propertyType ? _self.propertyType : propertyType // ignore: cast_nullable_to_non_nullable
as String,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,isSubscriptionActive: null == isSubscriptionActive ? _self.isSubscriptionActive : isSubscriptionActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$MenuPermissionItem {

 String get menuKey; String get menuName; bool get canView; bool get canCreate; bool get canEdit; bool get canDelete;
/// Create a copy of MenuPermissionItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MenuPermissionItemCopyWith<MenuPermissionItem> get copyWith => _$MenuPermissionItemCopyWithImpl<MenuPermissionItem>(this as MenuPermissionItem, _$identity);

  /// Serializes this MenuPermissionItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MenuPermissionItem&&(identical(other.menuKey, menuKey) || other.menuKey == menuKey)&&(identical(other.menuName, menuName) || other.menuName == menuName)&&(identical(other.canView, canView) || other.canView == canView)&&(identical(other.canCreate, canCreate) || other.canCreate == canCreate)&&(identical(other.canEdit, canEdit) || other.canEdit == canEdit)&&(identical(other.canDelete, canDelete) || other.canDelete == canDelete));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,menuKey,menuName,canView,canCreate,canEdit,canDelete);

@override
String toString() {
  return 'MenuPermissionItem(menuKey: $menuKey, menuName: $menuName, canView: $canView, canCreate: $canCreate, canEdit: $canEdit, canDelete: $canDelete)';
}


}

/// @nodoc
abstract mixin class $MenuPermissionItemCopyWith<$Res>  {
  factory $MenuPermissionItemCopyWith(MenuPermissionItem value, $Res Function(MenuPermissionItem) _then) = _$MenuPermissionItemCopyWithImpl;
@useResult
$Res call({
 String menuKey, String menuName, bool canView, bool canCreate, bool canEdit, bool canDelete
});




}
/// @nodoc
class _$MenuPermissionItemCopyWithImpl<$Res>
    implements $MenuPermissionItemCopyWith<$Res> {
  _$MenuPermissionItemCopyWithImpl(this._self, this._then);

  final MenuPermissionItem _self;
  final $Res Function(MenuPermissionItem) _then;

/// Create a copy of MenuPermissionItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? menuKey = null,Object? menuName = null,Object? canView = null,Object? canCreate = null,Object? canEdit = null,Object? canDelete = null,}) {
  return _then(_self.copyWith(
menuKey: null == menuKey ? _self.menuKey : menuKey // ignore: cast_nullable_to_non_nullable
as String,menuName: null == menuName ? _self.menuName : menuName // ignore: cast_nullable_to_non_nullable
as String,canView: null == canView ? _self.canView : canView // ignore: cast_nullable_to_non_nullable
as bool,canCreate: null == canCreate ? _self.canCreate : canCreate // ignore: cast_nullable_to_non_nullable
as bool,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,canDelete: null == canDelete ? _self.canDelete : canDelete // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MenuPermissionItem].
extension MenuPermissionItemPatterns on MenuPermissionItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MenuPermissionItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MenuPermissionItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MenuPermissionItem value)  $default,){
final _that = this;
switch (_that) {
case _MenuPermissionItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MenuPermissionItem value)?  $default,){
final _that = this;
switch (_that) {
case _MenuPermissionItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String menuKey,  String menuName,  bool canView,  bool canCreate,  bool canEdit,  bool canDelete)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MenuPermissionItem() when $default != null:
return $default(_that.menuKey,_that.menuName,_that.canView,_that.canCreate,_that.canEdit,_that.canDelete);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String menuKey,  String menuName,  bool canView,  bool canCreate,  bool canEdit,  bool canDelete)  $default,) {final _that = this;
switch (_that) {
case _MenuPermissionItem():
return $default(_that.menuKey,_that.menuName,_that.canView,_that.canCreate,_that.canEdit,_that.canDelete);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String menuKey,  String menuName,  bool canView,  bool canCreate,  bool canEdit,  bool canDelete)?  $default,) {final _that = this;
switch (_that) {
case _MenuPermissionItem() when $default != null:
return $default(_that.menuKey,_that.menuName,_that.canView,_that.canCreate,_that.canEdit,_that.canDelete);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MenuPermissionItem extends MenuPermissionItem {
  const _MenuPermissionItem({this.menuKey = '', this.menuName = '', this.canView = false, this.canCreate = false, this.canEdit = false, this.canDelete = false}): super._();
  factory _MenuPermissionItem.fromJson(Map<String, dynamic> json) => _$MenuPermissionItemFromJson(json);

@override@JsonKey() final  String menuKey;
@override@JsonKey() final  String menuName;
@override@JsonKey() final  bool canView;
@override@JsonKey() final  bool canCreate;
@override@JsonKey() final  bool canEdit;
@override@JsonKey() final  bool canDelete;

/// Create a copy of MenuPermissionItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MenuPermissionItemCopyWith<_MenuPermissionItem> get copyWith => __$MenuPermissionItemCopyWithImpl<_MenuPermissionItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MenuPermissionItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MenuPermissionItem&&(identical(other.menuKey, menuKey) || other.menuKey == menuKey)&&(identical(other.menuName, menuName) || other.menuName == menuName)&&(identical(other.canView, canView) || other.canView == canView)&&(identical(other.canCreate, canCreate) || other.canCreate == canCreate)&&(identical(other.canEdit, canEdit) || other.canEdit == canEdit)&&(identical(other.canDelete, canDelete) || other.canDelete == canDelete));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,menuKey,menuName,canView,canCreate,canEdit,canDelete);

@override
String toString() {
  return 'MenuPermissionItem(menuKey: $menuKey, menuName: $menuName, canView: $canView, canCreate: $canCreate, canEdit: $canEdit, canDelete: $canDelete)';
}


}

/// @nodoc
abstract mixin class _$MenuPermissionItemCopyWith<$Res> implements $MenuPermissionItemCopyWith<$Res> {
  factory _$MenuPermissionItemCopyWith(_MenuPermissionItem value, $Res Function(_MenuPermissionItem) _then) = __$MenuPermissionItemCopyWithImpl;
@override @useResult
$Res call({
 String menuKey, String menuName, bool canView, bool canCreate, bool canEdit, bool canDelete
});




}
/// @nodoc
class __$MenuPermissionItemCopyWithImpl<$Res>
    implements _$MenuPermissionItemCopyWith<$Res> {
  __$MenuPermissionItemCopyWithImpl(this._self, this._then);

  final _MenuPermissionItem _self;
  final $Res Function(_MenuPermissionItem) _then;

/// Create a copy of MenuPermissionItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? menuKey = null,Object? menuName = null,Object? canView = null,Object? canCreate = null,Object? canEdit = null,Object? canDelete = null,}) {
  return _then(_MenuPermissionItem(
menuKey: null == menuKey ? _self.menuKey : menuKey // ignore: cast_nullable_to_non_nullable
as String,menuName: null == menuName ? _self.menuName : menuName // ignore: cast_nullable_to_non_nullable
as String,canView: null == canView ? _self.canView : canView // ignore: cast_nullable_to_non_nullable
as bool,canCreate: null == canCreate ? _self.canCreate : canCreate // ignore: cast_nullable_to_non_nullable
as bool,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,canDelete: null == canDelete ? _self.canDelete : canDelete // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$SubscriptionStatusInfo {

 String get planName; String get planTier; bool get isPremium; bool get isActive; DateTime? get expiresAtUtc; List<String> get enabledFeatures;
/// Create a copy of SubscriptionStatusInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubscriptionStatusInfoCopyWith<SubscriptionStatusInfo> get copyWith => _$SubscriptionStatusInfoCopyWithImpl<SubscriptionStatusInfo>(this as SubscriptionStatusInfo, _$identity);

  /// Serializes this SubscriptionStatusInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubscriptionStatusInfo&&(identical(other.planName, planName) || other.planName == planName)&&(identical(other.planTier, planTier) || other.planTier == planTier)&&(identical(other.isPremium, isPremium) || other.isPremium == isPremium)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.expiresAtUtc, expiresAtUtc) || other.expiresAtUtc == expiresAtUtc)&&const DeepCollectionEquality().equals(other.enabledFeatures, enabledFeatures));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,planName,planTier,isPremium,isActive,expiresAtUtc,const DeepCollectionEquality().hash(enabledFeatures));

@override
String toString() {
  return 'SubscriptionStatusInfo(planName: $planName, planTier: $planTier, isPremium: $isPremium, isActive: $isActive, expiresAtUtc: $expiresAtUtc, enabledFeatures: $enabledFeatures)';
}


}

/// @nodoc
abstract mixin class $SubscriptionStatusInfoCopyWith<$Res>  {
  factory $SubscriptionStatusInfoCopyWith(SubscriptionStatusInfo value, $Res Function(SubscriptionStatusInfo) _then) = _$SubscriptionStatusInfoCopyWithImpl;
@useResult
$Res call({
 String planName, String planTier, bool isPremium, bool isActive, DateTime? expiresAtUtc, List<String> enabledFeatures
});




}
/// @nodoc
class _$SubscriptionStatusInfoCopyWithImpl<$Res>
    implements $SubscriptionStatusInfoCopyWith<$Res> {
  _$SubscriptionStatusInfoCopyWithImpl(this._self, this._then);

  final SubscriptionStatusInfo _self;
  final $Res Function(SubscriptionStatusInfo) _then;

/// Create a copy of SubscriptionStatusInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? planName = null,Object? planTier = null,Object? isPremium = null,Object? isActive = null,Object? expiresAtUtc = freezed,Object? enabledFeatures = null,}) {
  return _then(_self.copyWith(
planName: null == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String,planTier: null == planTier ? _self.planTier : planTier // ignore: cast_nullable_to_non_nullable
as String,isPremium: null == isPremium ? _self.isPremium : isPremium // ignore: cast_nullable_to_non_nullable
as bool,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,expiresAtUtc: freezed == expiresAtUtc ? _self.expiresAtUtc : expiresAtUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,enabledFeatures: null == enabledFeatures ? _self.enabledFeatures : enabledFeatures // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [SubscriptionStatusInfo].
extension SubscriptionStatusInfoPatterns on SubscriptionStatusInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubscriptionStatusInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubscriptionStatusInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubscriptionStatusInfo value)  $default,){
final _that = this;
switch (_that) {
case _SubscriptionStatusInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubscriptionStatusInfo value)?  $default,){
final _that = this;
switch (_that) {
case _SubscriptionStatusInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String planName,  String planTier,  bool isPremium,  bool isActive,  DateTime? expiresAtUtc,  List<String> enabledFeatures)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubscriptionStatusInfo() when $default != null:
return $default(_that.planName,_that.planTier,_that.isPremium,_that.isActive,_that.expiresAtUtc,_that.enabledFeatures);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String planName,  String planTier,  bool isPremium,  bool isActive,  DateTime? expiresAtUtc,  List<String> enabledFeatures)  $default,) {final _that = this;
switch (_that) {
case _SubscriptionStatusInfo():
return $default(_that.planName,_that.planTier,_that.isPremium,_that.isActive,_that.expiresAtUtc,_that.enabledFeatures);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String planName,  String planTier,  bool isPremium,  bool isActive,  DateTime? expiresAtUtc,  List<String> enabledFeatures)?  $default,) {final _that = this;
switch (_that) {
case _SubscriptionStatusInfo() when $default != null:
return $default(_that.planName,_that.planTier,_that.isPremium,_that.isActive,_that.expiresAtUtc,_that.enabledFeatures);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SubscriptionStatusInfo implements SubscriptionStatusInfo {
  const _SubscriptionStatusInfo({this.planName = 'Standard', this.planTier = 'STANDARD', this.isPremium = false, this.isActive = true, this.expiresAtUtc, final  List<String> enabledFeatures = const <String>[]}): _enabledFeatures = enabledFeatures;
  factory _SubscriptionStatusInfo.fromJson(Map<String, dynamic> json) => _$SubscriptionStatusInfoFromJson(json);

@override@JsonKey() final  String planName;
@override@JsonKey() final  String planTier;
@override@JsonKey() final  bool isPremium;
@override@JsonKey() final  bool isActive;
@override final  DateTime? expiresAtUtc;
 final  List<String> _enabledFeatures;
@override@JsonKey() List<String> get enabledFeatures {
  if (_enabledFeatures is EqualUnmodifiableListView) return _enabledFeatures;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_enabledFeatures);
}


/// Create a copy of SubscriptionStatusInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubscriptionStatusInfoCopyWith<_SubscriptionStatusInfo> get copyWith => __$SubscriptionStatusInfoCopyWithImpl<_SubscriptionStatusInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubscriptionStatusInfoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubscriptionStatusInfo&&(identical(other.planName, planName) || other.planName == planName)&&(identical(other.planTier, planTier) || other.planTier == planTier)&&(identical(other.isPremium, isPremium) || other.isPremium == isPremium)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.expiresAtUtc, expiresAtUtc) || other.expiresAtUtc == expiresAtUtc)&&const DeepCollectionEquality().equals(other._enabledFeatures, _enabledFeatures));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,planName,planTier,isPremium,isActive,expiresAtUtc,const DeepCollectionEquality().hash(_enabledFeatures));

@override
String toString() {
  return 'SubscriptionStatusInfo(planName: $planName, planTier: $planTier, isPremium: $isPremium, isActive: $isActive, expiresAtUtc: $expiresAtUtc, enabledFeatures: $enabledFeatures)';
}


}

/// @nodoc
abstract mixin class _$SubscriptionStatusInfoCopyWith<$Res> implements $SubscriptionStatusInfoCopyWith<$Res> {
  factory _$SubscriptionStatusInfoCopyWith(_SubscriptionStatusInfo value, $Res Function(_SubscriptionStatusInfo) _then) = __$SubscriptionStatusInfoCopyWithImpl;
@override @useResult
$Res call({
 String planName, String planTier, bool isPremium, bool isActive, DateTime? expiresAtUtc, List<String> enabledFeatures
});




}
/// @nodoc
class __$SubscriptionStatusInfoCopyWithImpl<$Res>
    implements _$SubscriptionStatusInfoCopyWith<$Res> {
  __$SubscriptionStatusInfoCopyWithImpl(this._self, this._then);

  final _SubscriptionStatusInfo _self;
  final $Res Function(_SubscriptionStatusInfo) _then;

/// Create a copy of SubscriptionStatusInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? planName = null,Object? planTier = null,Object? isPremium = null,Object? isActive = null,Object? expiresAtUtc = freezed,Object? enabledFeatures = null,}) {
  return _then(_SubscriptionStatusInfo(
planName: null == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String,planTier: null == planTier ? _self.planTier : planTier // ignore: cast_nullable_to_non_nullable
as String,isPremium: null == isPremium ? _self.isPremium : isPremium // ignore: cast_nullable_to_non_nullable
as bool,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,expiresAtUtc: freezed == expiresAtUtc ? _self.expiresAtUtc : expiresAtUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,enabledFeatures: null == enabledFeatures ? _self._enabledFeatures : enabledFeatures // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$LockedCapabilityItem {

 String get capability; String get errorCode; String get reason; String? get requiredFeature;
/// Create a copy of LockedCapabilityItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LockedCapabilityItemCopyWith<LockedCapabilityItem> get copyWith => _$LockedCapabilityItemCopyWithImpl<LockedCapabilityItem>(this as LockedCapabilityItem, _$identity);

  /// Serializes this LockedCapabilityItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LockedCapabilityItem&&(identical(other.capability, capability) || other.capability == capability)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.requiredFeature, requiredFeature) || other.requiredFeature == requiredFeature));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,capability,errorCode,reason,requiredFeature);

@override
String toString() {
  return 'LockedCapabilityItem(capability: $capability, errorCode: $errorCode, reason: $reason, requiredFeature: $requiredFeature)';
}


}

/// @nodoc
abstract mixin class $LockedCapabilityItemCopyWith<$Res>  {
  factory $LockedCapabilityItemCopyWith(LockedCapabilityItem value, $Res Function(LockedCapabilityItem) _then) = _$LockedCapabilityItemCopyWithImpl;
@useResult
$Res call({
 String capability, String errorCode, String reason, String? requiredFeature
});




}
/// @nodoc
class _$LockedCapabilityItemCopyWithImpl<$Res>
    implements $LockedCapabilityItemCopyWith<$Res> {
  _$LockedCapabilityItemCopyWithImpl(this._self, this._then);

  final LockedCapabilityItem _self;
  final $Res Function(LockedCapabilityItem) _then;

/// Create a copy of LockedCapabilityItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? capability = null,Object? errorCode = null,Object? reason = null,Object? requiredFeature = freezed,}) {
  return _then(_self.copyWith(
capability: null == capability ? _self.capability : capability // ignore: cast_nullable_to_non_nullable
as String,errorCode: null == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,requiredFeature: freezed == requiredFeature ? _self.requiredFeature : requiredFeature // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [LockedCapabilityItem].
extension LockedCapabilityItemPatterns on LockedCapabilityItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LockedCapabilityItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LockedCapabilityItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LockedCapabilityItem value)  $default,){
final _that = this;
switch (_that) {
case _LockedCapabilityItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LockedCapabilityItem value)?  $default,){
final _that = this;
switch (_that) {
case _LockedCapabilityItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String capability,  String errorCode,  String reason,  String? requiredFeature)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LockedCapabilityItem() when $default != null:
return $default(_that.capability,_that.errorCode,_that.reason,_that.requiredFeature);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String capability,  String errorCode,  String reason,  String? requiredFeature)  $default,) {final _that = this;
switch (_that) {
case _LockedCapabilityItem():
return $default(_that.capability,_that.errorCode,_that.reason,_that.requiredFeature);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String capability,  String errorCode,  String reason,  String? requiredFeature)?  $default,) {final _that = this;
switch (_that) {
case _LockedCapabilityItem() when $default != null:
return $default(_that.capability,_that.errorCode,_that.reason,_that.requiredFeature);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LockedCapabilityItem implements LockedCapabilityItem {
  const _LockedCapabilityItem({this.capability = '', this.errorCode = 'PREMIUM_PLAN_REQUIRED', this.reason = '', this.requiredFeature});
  factory _LockedCapabilityItem.fromJson(Map<String, dynamic> json) => _$LockedCapabilityItemFromJson(json);

@override@JsonKey() final  String capability;
@override@JsonKey() final  String errorCode;
@override@JsonKey() final  String reason;
@override final  String? requiredFeature;

/// Create a copy of LockedCapabilityItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LockedCapabilityItemCopyWith<_LockedCapabilityItem> get copyWith => __$LockedCapabilityItemCopyWithImpl<_LockedCapabilityItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LockedCapabilityItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LockedCapabilityItem&&(identical(other.capability, capability) || other.capability == capability)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.requiredFeature, requiredFeature) || other.requiredFeature == requiredFeature));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,capability,errorCode,reason,requiredFeature);

@override
String toString() {
  return 'LockedCapabilityItem(capability: $capability, errorCode: $errorCode, reason: $reason, requiredFeature: $requiredFeature)';
}


}

/// @nodoc
abstract mixin class _$LockedCapabilityItemCopyWith<$Res> implements $LockedCapabilityItemCopyWith<$Res> {
  factory _$LockedCapabilityItemCopyWith(_LockedCapabilityItem value, $Res Function(_LockedCapabilityItem) _then) = __$LockedCapabilityItemCopyWithImpl;
@override @useResult
$Res call({
 String capability, String errorCode, String reason, String? requiredFeature
});




}
/// @nodoc
class __$LockedCapabilityItemCopyWithImpl<$Res>
    implements _$LockedCapabilityItemCopyWith<$Res> {
  __$LockedCapabilityItemCopyWithImpl(this._self, this._then);

  final _LockedCapabilityItem _self;
  final $Res Function(_LockedCapabilityItem) _then;

/// Create a copy of LockedCapabilityItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? capability = null,Object? errorCode = null,Object? reason = null,Object? requiredFeature = freezed,}) {
  return _then(_LockedCapabilityItem(
capability: null == capability ? _self.capability : capability // ignore: cast_nullable_to_non_nullable
as String,errorCode: null == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,requiredFeature: freezed == requiredFeature ? _self.requiredFeature : requiredFeature // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$UserPermissionsSummary {

 int get userId;/// Optional linked `Staffs.StaffId` returned by `/api/Auth/me/permissions`
/// (`Decision #7`). Strictly `null` when unlinked — never synthesized.
 int? get staffId; String get role; bool get isOwner; List<AccessiblePropertyItem> get accessibleProperties; List<MenuPermissionItem> get menuPermissions; SubscriptionStatusInfo get subscription; List<LockedCapabilityItem> get lockedCapabilities;
/// Create a copy of UserPermissionsSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserPermissionsSummaryCopyWith<UserPermissionsSummary> get copyWith => _$UserPermissionsSummaryCopyWithImpl<UserPermissionsSummary>(this as UserPermissionsSummary, _$identity);

  /// Serializes this UserPermissionsSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserPermissionsSummary&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.staffId, staffId) || other.staffId == staffId)&&(identical(other.role, role) || other.role == role)&&(identical(other.isOwner, isOwner) || other.isOwner == isOwner)&&const DeepCollectionEquality().equals(other.accessibleProperties, accessibleProperties)&&const DeepCollectionEquality().equals(other.menuPermissions, menuPermissions)&&(identical(other.subscription, subscription) || other.subscription == subscription)&&const DeepCollectionEquality().equals(other.lockedCapabilities, lockedCapabilities));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,staffId,role,isOwner,const DeepCollectionEquality().hash(accessibleProperties),const DeepCollectionEquality().hash(menuPermissions),subscription,const DeepCollectionEquality().hash(lockedCapabilities));

@override
String toString() {
  return 'UserPermissionsSummary(userId: $userId, staffId: $staffId, role: $role, isOwner: $isOwner, accessibleProperties: $accessibleProperties, menuPermissions: $menuPermissions, subscription: $subscription, lockedCapabilities: $lockedCapabilities)';
}


}

/// @nodoc
abstract mixin class $UserPermissionsSummaryCopyWith<$Res>  {
  factory $UserPermissionsSummaryCopyWith(UserPermissionsSummary value, $Res Function(UserPermissionsSummary) _then) = _$UserPermissionsSummaryCopyWithImpl;
@useResult
$Res call({
 int userId, int? staffId, String role, bool isOwner, List<AccessiblePropertyItem> accessibleProperties, List<MenuPermissionItem> menuPermissions, SubscriptionStatusInfo subscription, List<LockedCapabilityItem> lockedCapabilities
});


$SubscriptionStatusInfoCopyWith<$Res> get subscription;

}
/// @nodoc
class _$UserPermissionsSummaryCopyWithImpl<$Res>
    implements $UserPermissionsSummaryCopyWith<$Res> {
  _$UserPermissionsSummaryCopyWithImpl(this._self, this._then);

  final UserPermissionsSummary _self;
  final $Res Function(UserPermissionsSummary) _then;

/// Create a copy of UserPermissionsSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? staffId = freezed,Object? role = null,Object? isOwner = null,Object? accessibleProperties = null,Object? menuPermissions = null,Object? subscription = null,Object? lockedCapabilities = null,}) {
  return _then(_self.copyWith(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int,staffId: freezed == staffId ? _self.staffId : staffId // ignore: cast_nullable_to_non_nullable
as int?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,isOwner: null == isOwner ? _self.isOwner : isOwner // ignore: cast_nullable_to_non_nullable
as bool,accessibleProperties: null == accessibleProperties ? _self.accessibleProperties : accessibleProperties // ignore: cast_nullable_to_non_nullable
as List<AccessiblePropertyItem>,menuPermissions: null == menuPermissions ? _self.menuPermissions : menuPermissions // ignore: cast_nullable_to_non_nullable
as List<MenuPermissionItem>,subscription: null == subscription ? _self.subscription : subscription // ignore: cast_nullable_to_non_nullable
as SubscriptionStatusInfo,lockedCapabilities: null == lockedCapabilities ? _self.lockedCapabilities : lockedCapabilities // ignore: cast_nullable_to_non_nullable
as List<LockedCapabilityItem>,
  ));
}
/// Create a copy of UserPermissionsSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubscriptionStatusInfoCopyWith<$Res> get subscription {
  
  return $SubscriptionStatusInfoCopyWith<$Res>(_self.subscription, (value) {
    return _then(_self.copyWith(subscription: value));
  });
}
}


/// Adds pattern-matching-related methods to [UserPermissionsSummary].
extension UserPermissionsSummaryPatterns on UserPermissionsSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserPermissionsSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserPermissionsSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserPermissionsSummary value)  $default,){
final _that = this;
switch (_that) {
case _UserPermissionsSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserPermissionsSummary value)?  $default,){
final _that = this;
switch (_that) {
case _UserPermissionsSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int userId,  int? staffId,  String role,  bool isOwner,  List<AccessiblePropertyItem> accessibleProperties,  List<MenuPermissionItem> menuPermissions,  SubscriptionStatusInfo subscription,  List<LockedCapabilityItem> lockedCapabilities)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserPermissionsSummary() when $default != null:
return $default(_that.userId,_that.staffId,_that.role,_that.isOwner,_that.accessibleProperties,_that.menuPermissions,_that.subscription,_that.lockedCapabilities);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int userId,  int? staffId,  String role,  bool isOwner,  List<AccessiblePropertyItem> accessibleProperties,  List<MenuPermissionItem> menuPermissions,  SubscriptionStatusInfo subscription,  List<LockedCapabilityItem> lockedCapabilities)  $default,) {final _that = this;
switch (_that) {
case _UserPermissionsSummary():
return $default(_that.userId,_that.staffId,_that.role,_that.isOwner,_that.accessibleProperties,_that.menuPermissions,_that.subscription,_that.lockedCapabilities);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int userId,  int? staffId,  String role,  bool isOwner,  List<AccessiblePropertyItem> accessibleProperties,  List<MenuPermissionItem> menuPermissions,  SubscriptionStatusInfo subscription,  List<LockedCapabilityItem> lockedCapabilities)?  $default,) {final _that = this;
switch (_that) {
case _UserPermissionsSummary() when $default != null:
return $default(_that.userId,_that.staffId,_that.role,_that.isOwner,_that.accessibleProperties,_that.menuPermissions,_that.subscription,_that.lockedCapabilities);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserPermissionsSummary extends UserPermissionsSummary {
  const _UserPermissionsSummary({this.userId = 0, this.staffId, this.role = '', this.isOwner = false, final  List<AccessiblePropertyItem> accessibleProperties = const <AccessiblePropertyItem>[], final  List<MenuPermissionItem> menuPermissions = const <MenuPermissionItem>[], this.subscription = const SubscriptionStatusInfo(), final  List<LockedCapabilityItem> lockedCapabilities = const <LockedCapabilityItem>[]}): _accessibleProperties = accessibleProperties,_menuPermissions = menuPermissions,_lockedCapabilities = lockedCapabilities,super._();
  factory _UserPermissionsSummary.fromJson(Map<String, dynamic> json) => _$UserPermissionsSummaryFromJson(json);

@override@JsonKey() final  int userId;
/// Optional linked `Staffs.StaffId` returned by `/api/Auth/me/permissions`
/// (`Decision #7`). Strictly `null` when unlinked — never synthesized.
@override final  int? staffId;
@override@JsonKey() final  String role;
@override@JsonKey() final  bool isOwner;
 final  List<AccessiblePropertyItem> _accessibleProperties;
@override@JsonKey() List<AccessiblePropertyItem> get accessibleProperties {
  if (_accessibleProperties is EqualUnmodifiableListView) return _accessibleProperties;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_accessibleProperties);
}

 final  List<MenuPermissionItem> _menuPermissions;
@override@JsonKey() List<MenuPermissionItem> get menuPermissions {
  if (_menuPermissions is EqualUnmodifiableListView) return _menuPermissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_menuPermissions);
}

@override@JsonKey() final  SubscriptionStatusInfo subscription;
 final  List<LockedCapabilityItem> _lockedCapabilities;
@override@JsonKey() List<LockedCapabilityItem> get lockedCapabilities {
  if (_lockedCapabilities is EqualUnmodifiableListView) return _lockedCapabilities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lockedCapabilities);
}


/// Create a copy of UserPermissionsSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserPermissionsSummaryCopyWith<_UserPermissionsSummary> get copyWith => __$UserPermissionsSummaryCopyWithImpl<_UserPermissionsSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserPermissionsSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserPermissionsSummary&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.staffId, staffId) || other.staffId == staffId)&&(identical(other.role, role) || other.role == role)&&(identical(other.isOwner, isOwner) || other.isOwner == isOwner)&&const DeepCollectionEquality().equals(other._accessibleProperties, _accessibleProperties)&&const DeepCollectionEquality().equals(other._menuPermissions, _menuPermissions)&&(identical(other.subscription, subscription) || other.subscription == subscription)&&const DeepCollectionEquality().equals(other._lockedCapabilities, _lockedCapabilities));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,staffId,role,isOwner,const DeepCollectionEquality().hash(_accessibleProperties),const DeepCollectionEquality().hash(_menuPermissions),subscription,const DeepCollectionEquality().hash(_lockedCapabilities));

@override
String toString() {
  return 'UserPermissionsSummary(userId: $userId, staffId: $staffId, role: $role, isOwner: $isOwner, accessibleProperties: $accessibleProperties, menuPermissions: $menuPermissions, subscription: $subscription, lockedCapabilities: $lockedCapabilities)';
}


}

/// @nodoc
abstract mixin class _$UserPermissionsSummaryCopyWith<$Res> implements $UserPermissionsSummaryCopyWith<$Res> {
  factory _$UserPermissionsSummaryCopyWith(_UserPermissionsSummary value, $Res Function(_UserPermissionsSummary) _then) = __$UserPermissionsSummaryCopyWithImpl;
@override @useResult
$Res call({
 int userId, int? staffId, String role, bool isOwner, List<AccessiblePropertyItem> accessibleProperties, List<MenuPermissionItem> menuPermissions, SubscriptionStatusInfo subscription, List<LockedCapabilityItem> lockedCapabilities
});


@override $SubscriptionStatusInfoCopyWith<$Res> get subscription;

}
/// @nodoc
class __$UserPermissionsSummaryCopyWithImpl<$Res>
    implements _$UserPermissionsSummaryCopyWith<$Res> {
  __$UserPermissionsSummaryCopyWithImpl(this._self, this._then);

  final _UserPermissionsSummary _self;
  final $Res Function(_UserPermissionsSummary) _then;

/// Create a copy of UserPermissionsSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? staffId = freezed,Object? role = null,Object? isOwner = null,Object? accessibleProperties = null,Object? menuPermissions = null,Object? subscription = null,Object? lockedCapabilities = null,}) {
  return _then(_UserPermissionsSummary(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int,staffId: freezed == staffId ? _self.staffId : staffId // ignore: cast_nullable_to_non_nullable
as int?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,isOwner: null == isOwner ? _self.isOwner : isOwner // ignore: cast_nullable_to_non_nullable
as bool,accessibleProperties: null == accessibleProperties ? _self._accessibleProperties : accessibleProperties // ignore: cast_nullable_to_non_nullable
as List<AccessiblePropertyItem>,menuPermissions: null == menuPermissions ? _self._menuPermissions : menuPermissions // ignore: cast_nullable_to_non_nullable
as List<MenuPermissionItem>,subscription: null == subscription ? _self.subscription : subscription // ignore: cast_nullable_to_non_nullable
as SubscriptionStatusInfo,lockedCapabilities: null == lockedCapabilities ? _self._lockedCapabilities : lockedCapabilities // ignore: cast_nullable_to_non_nullable
as List<LockedCapabilityItem>,
  ));
}

/// Create a copy of UserPermissionsSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubscriptionStatusInfoCopyWith<$Res> get subscription {
  
  return $SubscriptionStatusInfoCopyWith<$Res>(_self.subscription, (value) {
    return _then(_self.copyWith(subscription: value));
  });
}
}

// dart format on
