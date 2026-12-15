// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dashboard_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DashboardOverviewDto {

 int get totalBeds; int get occupiedBeds; int get vacantBeds; int get noticeBeds; double get occupancyPercentage; int get totalRooms; int get totalFloors; int get activeBookings; int get activeGuests; double get todayRevenue; double get monthlyRevenue; double get pendingDues; double get totalExpenses; int get todayCheckIns; int get todayCheckOuts; int get pendingTasks;
/// Create a copy of DashboardOverviewDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardOverviewDtoCopyWith<DashboardOverviewDto> get copyWith => _$DashboardOverviewDtoCopyWithImpl<DashboardOverviewDto>(this as DashboardOverviewDto, _$identity);

  /// Serializes this DashboardOverviewDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardOverviewDto&&(identical(other.totalBeds, totalBeds) || other.totalBeds == totalBeds)&&(identical(other.occupiedBeds, occupiedBeds) || other.occupiedBeds == occupiedBeds)&&(identical(other.vacantBeds, vacantBeds) || other.vacantBeds == vacantBeds)&&(identical(other.noticeBeds, noticeBeds) || other.noticeBeds == noticeBeds)&&(identical(other.occupancyPercentage, occupancyPercentage) || other.occupancyPercentage == occupancyPercentage)&&(identical(other.totalRooms, totalRooms) || other.totalRooms == totalRooms)&&(identical(other.totalFloors, totalFloors) || other.totalFloors == totalFloors)&&(identical(other.activeBookings, activeBookings) || other.activeBookings == activeBookings)&&(identical(other.activeGuests, activeGuests) || other.activeGuests == activeGuests)&&(identical(other.todayRevenue, todayRevenue) || other.todayRevenue == todayRevenue)&&(identical(other.monthlyRevenue, monthlyRevenue) || other.monthlyRevenue == monthlyRevenue)&&(identical(other.pendingDues, pendingDues) || other.pendingDues == pendingDues)&&(identical(other.totalExpenses, totalExpenses) || other.totalExpenses == totalExpenses)&&(identical(other.todayCheckIns, todayCheckIns) || other.todayCheckIns == todayCheckIns)&&(identical(other.todayCheckOuts, todayCheckOuts) || other.todayCheckOuts == todayCheckOuts)&&(identical(other.pendingTasks, pendingTasks) || other.pendingTasks == pendingTasks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,totalBeds,occupiedBeds,vacantBeds,noticeBeds,occupancyPercentage,totalRooms,totalFloors,activeBookings,activeGuests,todayRevenue,monthlyRevenue,pendingDues,totalExpenses,todayCheckIns,todayCheckOuts,pendingTasks);

@override
String toString() {
  return 'DashboardOverviewDto(totalBeds: $totalBeds, occupiedBeds: $occupiedBeds, vacantBeds: $vacantBeds, noticeBeds: $noticeBeds, occupancyPercentage: $occupancyPercentage, totalRooms: $totalRooms, totalFloors: $totalFloors, activeBookings: $activeBookings, activeGuests: $activeGuests, todayRevenue: $todayRevenue, monthlyRevenue: $monthlyRevenue, pendingDues: $pendingDues, totalExpenses: $totalExpenses, todayCheckIns: $todayCheckIns, todayCheckOuts: $todayCheckOuts, pendingTasks: $pendingTasks)';
}


}

/// @nodoc
abstract mixin class $DashboardOverviewDtoCopyWith<$Res>  {
  factory $DashboardOverviewDtoCopyWith(DashboardOverviewDto value, $Res Function(DashboardOverviewDto) _then) = _$DashboardOverviewDtoCopyWithImpl;
@useResult
$Res call({
 int totalBeds, int occupiedBeds, int vacantBeds, int noticeBeds, double occupancyPercentage, int totalRooms, int totalFloors, int activeBookings, int activeGuests, double todayRevenue, double monthlyRevenue, double pendingDues, double totalExpenses, int todayCheckIns, int todayCheckOuts, int pendingTasks
});




}
/// @nodoc
class _$DashboardOverviewDtoCopyWithImpl<$Res>
    implements $DashboardOverviewDtoCopyWith<$Res> {
  _$DashboardOverviewDtoCopyWithImpl(this._self, this._then);

  final DashboardOverviewDto _self;
  final $Res Function(DashboardOverviewDto) _then;

/// Create a copy of DashboardOverviewDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalBeds = null,Object? occupiedBeds = null,Object? vacantBeds = null,Object? noticeBeds = null,Object? occupancyPercentage = null,Object? totalRooms = null,Object? totalFloors = null,Object? activeBookings = null,Object? activeGuests = null,Object? todayRevenue = null,Object? monthlyRevenue = null,Object? pendingDues = null,Object? totalExpenses = null,Object? todayCheckIns = null,Object? todayCheckOuts = null,Object? pendingTasks = null,}) {
  return _then(_self.copyWith(
totalBeds: null == totalBeds ? _self.totalBeds : totalBeds // ignore: cast_nullable_to_non_nullable
as int,occupiedBeds: null == occupiedBeds ? _self.occupiedBeds : occupiedBeds // ignore: cast_nullable_to_non_nullable
as int,vacantBeds: null == vacantBeds ? _self.vacantBeds : vacantBeds // ignore: cast_nullable_to_non_nullable
as int,noticeBeds: null == noticeBeds ? _self.noticeBeds : noticeBeds // ignore: cast_nullable_to_non_nullable
as int,occupancyPercentage: null == occupancyPercentage ? _self.occupancyPercentage : occupancyPercentage // ignore: cast_nullable_to_non_nullable
as double,totalRooms: null == totalRooms ? _self.totalRooms : totalRooms // ignore: cast_nullable_to_non_nullable
as int,totalFloors: null == totalFloors ? _self.totalFloors : totalFloors // ignore: cast_nullable_to_non_nullable
as int,activeBookings: null == activeBookings ? _self.activeBookings : activeBookings // ignore: cast_nullable_to_non_nullable
as int,activeGuests: null == activeGuests ? _self.activeGuests : activeGuests // ignore: cast_nullable_to_non_nullable
as int,todayRevenue: null == todayRevenue ? _self.todayRevenue : todayRevenue // ignore: cast_nullable_to_non_nullable
as double,monthlyRevenue: null == monthlyRevenue ? _self.monthlyRevenue : monthlyRevenue // ignore: cast_nullable_to_non_nullable
as double,pendingDues: null == pendingDues ? _self.pendingDues : pendingDues // ignore: cast_nullable_to_non_nullable
as double,totalExpenses: null == totalExpenses ? _self.totalExpenses : totalExpenses // ignore: cast_nullable_to_non_nullable
as double,todayCheckIns: null == todayCheckIns ? _self.todayCheckIns : todayCheckIns // ignore: cast_nullable_to_non_nullable
as int,todayCheckOuts: null == todayCheckOuts ? _self.todayCheckOuts : todayCheckOuts // ignore: cast_nullable_to_non_nullable
as int,pendingTasks: null == pendingTasks ? _self.pendingTasks : pendingTasks // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardOverviewDto].
extension DashboardOverviewDtoPatterns on DashboardOverviewDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardOverviewDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardOverviewDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardOverviewDto value)  $default,){
final _that = this;
switch (_that) {
case _DashboardOverviewDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardOverviewDto value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardOverviewDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int totalBeds,  int occupiedBeds,  int vacantBeds,  int noticeBeds,  double occupancyPercentage,  int totalRooms,  int totalFloors,  int activeBookings,  int activeGuests,  double todayRevenue,  double monthlyRevenue,  double pendingDues,  double totalExpenses,  int todayCheckIns,  int todayCheckOuts,  int pendingTasks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardOverviewDto() when $default != null:
return $default(_that.totalBeds,_that.occupiedBeds,_that.vacantBeds,_that.noticeBeds,_that.occupancyPercentage,_that.totalRooms,_that.totalFloors,_that.activeBookings,_that.activeGuests,_that.todayRevenue,_that.monthlyRevenue,_that.pendingDues,_that.totalExpenses,_that.todayCheckIns,_that.todayCheckOuts,_that.pendingTasks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int totalBeds,  int occupiedBeds,  int vacantBeds,  int noticeBeds,  double occupancyPercentage,  int totalRooms,  int totalFloors,  int activeBookings,  int activeGuests,  double todayRevenue,  double monthlyRevenue,  double pendingDues,  double totalExpenses,  int todayCheckIns,  int todayCheckOuts,  int pendingTasks)  $default,) {final _that = this;
switch (_that) {
case _DashboardOverviewDto():
return $default(_that.totalBeds,_that.occupiedBeds,_that.vacantBeds,_that.noticeBeds,_that.occupancyPercentage,_that.totalRooms,_that.totalFloors,_that.activeBookings,_that.activeGuests,_that.todayRevenue,_that.monthlyRevenue,_that.pendingDues,_that.totalExpenses,_that.todayCheckIns,_that.todayCheckOuts,_that.pendingTasks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int totalBeds,  int occupiedBeds,  int vacantBeds,  int noticeBeds,  double occupancyPercentage,  int totalRooms,  int totalFloors,  int activeBookings,  int activeGuests,  double todayRevenue,  double monthlyRevenue,  double pendingDues,  double totalExpenses,  int todayCheckIns,  int todayCheckOuts,  int pendingTasks)?  $default,) {final _that = this;
switch (_that) {
case _DashboardOverviewDto() when $default != null:
return $default(_that.totalBeds,_that.occupiedBeds,_that.vacantBeds,_that.noticeBeds,_that.occupancyPercentage,_that.totalRooms,_that.totalFloors,_that.activeBookings,_that.activeGuests,_that.todayRevenue,_that.monthlyRevenue,_that.pendingDues,_that.totalExpenses,_that.todayCheckIns,_that.todayCheckOuts,_that.pendingTasks);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashboardOverviewDto extends DashboardOverviewDto {
  const _DashboardOverviewDto({this.totalBeds = 0, this.occupiedBeds = 0, this.vacantBeds = 0, this.noticeBeds = 0, this.occupancyPercentage = 0.0, this.totalRooms = 0, this.totalFloors = 0, this.activeBookings = 0, this.activeGuests = 0, this.todayRevenue = 0.0, this.monthlyRevenue = 0.0, this.pendingDues = 0.0, this.totalExpenses = 0.0, this.todayCheckIns = 0, this.todayCheckOuts = 0, this.pendingTasks = 0}): super._();
  factory _DashboardOverviewDto.fromJson(Map<String, dynamic> json) => _$DashboardOverviewDtoFromJson(json);

@override@JsonKey() final  int totalBeds;
@override@JsonKey() final  int occupiedBeds;
@override@JsonKey() final  int vacantBeds;
@override@JsonKey() final  int noticeBeds;
@override@JsonKey() final  double occupancyPercentage;
@override@JsonKey() final  int totalRooms;
@override@JsonKey() final  int totalFloors;
@override@JsonKey() final  int activeBookings;
@override@JsonKey() final  int activeGuests;
@override@JsonKey() final  double todayRevenue;
@override@JsonKey() final  double monthlyRevenue;
@override@JsonKey() final  double pendingDues;
@override@JsonKey() final  double totalExpenses;
@override@JsonKey() final  int todayCheckIns;
@override@JsonKey() final  int todayCheckOuts;
@override@JsonKey() final  int pendingTasks;

/// Create a copy of DashboardOverviewDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardOverviewDtoCopyWith<_DashboardOverviewDto> get copyWith => __$DashboardOverviewDtoCopyWithImpl<_DashboardOverviewDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashboardOverviewDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardOverviewDto&&(identical(other.totalBeds, totalBeds) || other.totalBeds == totalBeds)&&(identical(other.occupiedBeds, occupiedBeds) || other.occupiedBeds == occupiedBeds)&&(identical(other.vacantBeds, vacantBeds) || other.vacantBeds == vacantBeds)&&(identical(other.noticeBeds, noticeBeds) || other.noticeBeds == noticeBeds)&&(identical(other.occupancyPercentage, occupancyPercentage) || other.occupancyPercentage == occupancyPercentage)&&(identical(other.totalRooms, totalRooms) || other.totalRooms == totalRooms)&&(identical(other.totalFloors, totalFloors) || other.totalFloors == totalFloors)&&(identical(other.activeBookings, activeBookings) || other.activeBookings == activeBookings)&&(identical(other.activeGuests, activeGuests) || other.activeGuests == activeGuests)&&(identical(other.todayRevenue, todayRevenue) || other.todayRevenue == todayRevenue)&&(identical(other.monthlyRevenue, monthlyRevenue) || other.monthlyRevenue == monthlyRevenue)&&(identical(other.pendingDues, pendingDues) || other.pendingDues == pendingDues)&&(identical(other.totalExpenses, totalExpenses) || other.totalExpenses == totalExpenses)&&(identical(other.todayCheckIns, todayCheckIns) || other.todayCheckIns == todayCheckIns)&&(identical(other.todayCheckOuts, todayCheckOuts) || other.todayCheckOuts == todayCheckOuts)&&(identical(other.pendingTasks, pendingTasks) || other.pendingTasks == pendingTasks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,totalBeds,occupiedBeds,vacantBeds,noticeBeds,occupancyPercentage,totalRooms,totalFloors,activeBookings,activeGuests,todayRevenue,monthlyRevenue,pendingDues,totalExpenses,todayCheckIns,todayCheckOuts,pendingTasks);

@override
String toString() {
  return 'DashboardOverviewDto(totalBeds: $totalBeds, occupiedBeds: $occupiedBeds, vacantBeds: $vacantBeds, noticeBeds: $noticeBeds, occupancyPercentage: $occupancyPercentage, totalRooms: $totalRooms, totalFloors: $totalFloors, activeBookings: $activeBookings, activeGuests: $activeGuests, todayRevenue: $todayRevenue, monthlyRevenue: $monthlyRevenue, pendingDues: $pendingDues, totalExpenses: $totalExpenses, todayCheckIns: $todayCheckIns, todayCheckOuts: $todayCheckOuts, pendingTasks: $pendingTasks)';
}


}

/// @nodoc
abstract mixin class _$DashboardOverviewDtoCopyWith<$Res> implements $DashboardOverviewDtoCopyWith<$Res> {
  factory _$DashboardOverviewDtoCopyWith(_DashboardOverviewDto value, $Res Function(_DashboardOverviewDto) _then) = __$DashboardOverviewDtoCopyWithImpl;
@override @useResult
$Res call({
 int totalBeds, int occupiedBeds, int vacantBeds, int noticeBeds, double occupancyPercentage, int totalRooms, int totalFloors, int activeBookings, int activeGuests, double todayRevenue, double monthlyRevenue, double pendingDues, double totalExpenses, int todayCheckIns, int todayCheckOuts, int pendingTasks
});




}
/// @nodoc
class __$DashboardOverviewDtoCopyWithImpl<$Res>
    implements _$DashboardOverviewDtoCopyWith<$Res> {
  __$DashboardOverviewDtoCopyWithImpl(this._self, this._then);

  final _DashboardOverviewDto _self;
  final $Res Function(_DashboardOverviewDto) _then;

/// Create a copy of DashboardOverviewDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalBeds = null,Object? occupiedBeds = null,Object? vacantBeds = null,Object? noticeBeds = null,Object? occupancyPercentage = null,Object? totalRooms = null,Object? totalFloors = null,Object? activeBookings = null,Object? activeGuests = null,Object? todayRevenue = null,Object? monthlyRevenue = null,Object? pendingDues = null,Object? totalExpenses = null,Object? todayCheckIns = null,Object? todayCheckOuts = null,Object? pendingTasks = null,}) {
  return _then(_DashboardOverviewDto(
totalBeds: null == totalBeds ? _self.totalBeds : totalBeds // ignore: cast_nullable_to_non_nullable
as int,occupiedBeds: null == occupiedBeds ? _self.occupiedBeds : occupiedBeds // ignore: cast_nullable_to_non_nullable
as int,vacantBeds: null == vacantBeds ? _self.vacantBeds : vacantBeds // ignore: cast_nullable_to_non_nullable
as int,noticeBeds: null == noticeBeds ? _self.noticeBeds : noticeBeds // ignore: cast_nullable_to_non_nullable
as int,occupancyPercentage: null == occupancyPercentage ? _self.occupancyPercentage : occupancyPercentage // ignore: cast_nullable_to_non_nullable
as double,totalRooms: null == totalRooms ? _self.totalRooms : totalRooms // ignore: cast_nullable_to_non_nullable
as int,totalFloors: null == totalFloors ? _self.totalFloors : totalFloors // ignore: cast_nullable_to_non_nullable
as int,activeBookings: null == activeBookings ? _self.activeBookings : activeBookings // ignore: cast_nullable_to_non_nullable
as int,activeGuests: null == activeGuests ? _self.activeGuests : activeGuests // ignore: cast_nullable_to_non_nullable
as int,todayRevenue: null == todayRevenue ? _self.todayRevenue : todayRevenue // ignore: cast_nullable_to_non_nullable
as double,monthlyRevenue: null == monthlyRevenue ? _self.monthlyRevenue : monthlyRevenue // ignore: cast_nullable_to_non_nullable
as double,pendingDues: null == pendingDues ? _self.pendingDues : pendingDues // ignore: cast_nullable_to_non_nullable
as double,totalExpenses: null == totalExpenses ? _self.totalExpenses : totalExpenses // ignore: cast_nullable_to_non_nullable
as double,todayCheckIns: null == todayCheckIns ? _self.todayCheckIns : todayCheckIns // ignore: cast_nullable_to_non_nullable
as int,todayCheckOuts: null == todayCheckOuts ? _self.todayCheckOuts : todayCheckOuts // ignore: cast_nullable_to_non_nullable
as int,pendingTasks: null == pendingTasks ? _self.pendingTasks : pendingTasks // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$RevenueTrendPointDto {

 String get label; double get revenue; double get collected; double get expenses; double get pending;
/// Create a copy of RevenueTrendPointDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RevenueTrendPointDtoCopyWith<RevenueTrendPointDto> get copyWith => _$RevenueTrendPointDtoCopyWithImpl<RevenueTrendPointDto>(this as RevenueTrendPointDto, _$identity);

  /// Serializes this RevenueTrendPointDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RevenueTrendPointDto&&(identical(other.label, label) || other.label == label)&&(identical(other.revenue, revenue) || other.revenue == revenue)&&(identical(other.collected, collected) || other.collected == collected)&&(identical(other.expenses, expenses) || other.expenses == expenses)&&(identical(other.pending, pending) || other.pending == pending));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,label,revenue,collected,expenses,pending);

@override
String toString() {
  return 'RevenueTrendPointDto(label: $label, revenue: $revenue, collected: $collected, expenses: $expenses, pending: $pending)';
}


}

/// @nodoc
abstract mixin class $RevenueTrendPointDtoCopyWith<$Res>  {
  factory $RevenueTrendPointDtoCopyWith(RevenueTrendPointDto value, $Res Function(RevenueTrendPointDto) _then) = _$RevenueTrendPointDtoCopyWithImpl;
@useResult
$Res call({
 String label, double revenue, double collected, double expenses, double pending
});




}
/// @nodoc
class _$RevenueTrendPointDtoCopyWithImpl<$Res>
    implements $RevenueTrendPointDtoCopyWith<$Res> {
  _$RevenueTrendPointDtoCopyWithImpl(this._self, this._then);

  final RevenueTrendPointDto _self;
  final $Res Function(RevenueTrendPointDto) _then;

/// Create a copy of RevenueTrendPointDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? revenue = null,Object? collected = null,Object? expenses = null,Object? pending = null,}) {
  return _then(_self.copyWith(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,revenue: null == revenue ? _self.revenue : revenue // ignore: cast_nullable_to_non_nullable
as double,collected: null == collected ? _self.collected : collected // ignore: cast_nullable_to_non_nullable
as double,expenses: null == expenses ? _self.expenses : expenses // ignore: cast_nullable_to_non_nullable
as double,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [RevenueTrendPointDto].
extension RevenueTrendPointDtoPatterns on RevenueTrendPointDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RevenueTrendPointDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RevenueTrendPointDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RevenueTrendPointDto value)  $default,){
final _that = this;
switch (_that) {
case _RevenueTrendPointDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RevenueTrendPointDto value)?  $default,){
final _that = this;
switch (_that) {
case _RevenueTrendPointDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String label,  double revenue,  double collected,  double expenses,  double pending)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RevenueTrendPointDto() when $default != null:
return $default(_that.label,_that.revenue,_that.collected,_that.expenses,_that.pending);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String label,  double revenue,  double collected,  double expenses,  double pending)  $default,) {final _that = this;
switch (_that) {
case _RevenueTrendPointDto():
return $default(_that.label,_that.revenue,_that.collected,_that.expenses,_that.pending);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String label,  double revenue,  double collected,  double expenses,  double pending)?  $default,) {final _that = this;
switch (_that) {
case _RevenueTrendPointDto() when $default != null:
return $default(_that.label,_that.revenue,_that.collected,_that.expenses,_that.pending);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RevenueTrendPointDto implements RevenueTrendPointDto {
  const _RevenueTrendPointDto({this.label = '', this.revenue = 0.0, this.collected = 0.0, this.expenses = 0.0, this.pending = 0.0});
  factory _RevenueTrendPointDto.fromJson(Map<String, dynamic> json) => _$RevenueTrendPointDtoFromJson(json);

@override@JsonKey() final  String label;
@override@JsonKey() final  double revenue;
@override@JsonKey() final  double collected;
@override@JsonKey() final  double expenses;
@override@JsonKey() final  double pending;

/// Create a copy of RevenueTrendPointDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RevenueTrendPointDtoCopyWith<_RevenueTrendPointDto> get copyWith => __$RevenueTrendPointDtoCopyWithImpl<_RevenueTrendPointDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RevenueTrendPointDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RevenueTrendPointDto&&(identical(other.label, label) || other.label == label)&&(identical(other.revenue, revenue) || other.revenue == revenue)&&(identical(other.collected, collected) || other.collected == collected)&&(identical(other.expenses, expenses) || other.expenses == expenses)&&(identical(other.pending, pending) || other.pending == pending));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,label,revenue,collected,expenses,pending);

@override
String toString() {
  return 'RevenueTrendPointDto(label: $label, revenue: $revenue, collected: $collected, expenses: $expenses, pending: $pending)';
}


}

/// @nodoc
abstract mixin class _$RevenueTrendPointDtoCopyWith<$Res> implements $RevenueTrendPointDtoCopyWith<$Res> {
  factory _$RevenueTrendPointDtoCopyWith(_RevenueTrendPointDto value, $Res Function(_RevenueTrendPointDto) _then) = __$RevenueTrendPointDtoCopyWithImpl;
@override @useResult
$Res call({
 String label, double revenue, double collected, double expenses, double pending
});




}
/// @nodoc
class __$RevenueTrendPointDtoCopyWithImpl<$Res>
    implements _$RevenueTrendPointDtoCopyWith<$Res> {
  __$RevenueTrendPointDtoCopyWithImpl(this._self, this._then);

  final _RevenueTrendPointDto _self;
  final $Res Function(_RevenueTrendPointDto) _then;

/// Create a copy of RevenueTrendPointDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? revenue = null,Object? collected = null,Object? expenses = null,Object? pending = null,}) {
  return _then(_RevenueTrendPointDto(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,revenue: null == revenue ? _self.revenue : revenue // ignore: cast_nullable_to_non_nullable
as double,collected: null == collected ? _self.collected : collected // ignore: cast_nullable_to_non_nullable
as double,expenses: null == expenses ? _self.expenses : expenses // ignore: cast_nullable_to_non_nullable
as double,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$OccupancyBreakdownItemDto {

 String get label; int get total; int get occupied; double get occupancyPercent;
/// Create a copy of OccupancyBreakdownItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OccupancyBreakdownItemDtoCopyWith<OccupancyBreakdownItemDto> get copyWith => _$OccupancyBreakdownItemDtoCopyWithImpl<OccupancyBreakdownItemDto>(this as OccupancyBreakdownItemDto, _$identity);

  /// Serializes this OccupancyBreakdownItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OccupancyBreakdownItemDto&&(identical(other.label, label) || other.label == label)&&(identical(other.total, total) || other.total == total)&&(identical(other.occupied, occupied) || other.occupied == occupied)&&(identical(other.occupancyPercent, occupancyPercent) || other.occupancyPercent == occupancyPercent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,label,total,occupied,occupancyPercent);

@override
String toString() {
  return 'OccupancyBreakdownItemDto(label: $label, total: $total, occupied: $occupied, occupancyPercent: $occupancyPercent)';
}


}

/// @nodoc
abstract mixin class $OccupancyBreakdownItemDtoCopyWith<$Res>  {
  factory $OccupancyBreakdownItemDtoCopyWith(OccupancyBreakdownItemDto value, $Res Function(OccupancyBreakdownItemDto) _then) = _$OccupancyBreakdownItemDtoCopyWithImpl;
@useResult
$Res call({
 String label, int total, int occupied, double occupancyPercent
});




}
/// @nodoc
class _$OccupancyBreakdownItemDtoCopyWithImpl<$Res>
    implements $OccupancyBreakdownItemDtoCopyWith<$Res> {
  _$OccupancyBreakdownItemDtoCopyWithImpl(this._self, this._then);

  final OccupancyBreakdownItemDto _self;
  final $Res Function(OccupancyBreakdownItemDto) _then;

/// Create a copy of OccupancyBreakdownItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? total = null,Object? occupied = null,Object? occupancyPercent = null,}) {
  return _then(_self.copyWith(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,occupied: null == occupied ? _self.occupied : occupied // ignore: cast_nullable_to_non_nullable
as int,occupancyPercent: null == occupancyPercent ? _self.occupancyPercent : occupancyPercent // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [OccupancyBreakdownItemDto].
extension OccupancyBreakdownItemDtoPatterns on OccupancyBreakdownItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OccupancyBreakdownItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OccupancyBreakdownItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OccupancyBreakdownItemDto value)  $default,){
final _that = this;
switch (_that) {
case _OccupancyBreakdownItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OccupancyBreakdownItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _OccupancyBreakdownItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String label,  int total,  int occupied,  double occupancyPercent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OccupancyBreakdownItemDto() when $default != null:
return $default(_that.label,_that.total,_that.occupied,_that.occupancyPercent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String label,  int total,  int occupied,  double occupancyPercent)  $default,) {final _that = this;
switch (_that) {
case _OccupancyBreakdownItemDto():
return $default(_that.label,_that.total,_that.occupied,_that.occupancyPercent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String label,  int total,  int occupied,  double occupancyPercent)?  $default,) {final _that = this;
switch (_that) {
case _OccupancyBreakdownItemDto() when $default != null:
return $default(_that.label,_that.total,_that.occupied,_that.occupancyPercent);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OccupancyBreakdownItemDto implements OccupancyBreakdownItemDto {
  const _OccupancyBreakdownItemDto({this.label = '', this.total = 0, this.occupied = 0, this.occupancyPercent = 0.0});
  factory _OccupancyBreakdownItemDto.fromJson(Map<String, dynamic> json) => _$OccupancyBreakdownItemDtoFromJson(json);

@override@JsonKey() final  String label;
@override@JsonKey() final  int total;
@override@JsonKey() final  int occupied;
@override@JsonKey() final  double occupancyPercent;

/// Create a copy of OccupancyBreakdownItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OccupancyBreakdownItemDtoCopyWith<_OccupancyBreakdownItemDto> get copyWith => __$OccupancyBreakdownItemDtoCopyWithImpl<_OccupancyBreakdownItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OccupancyBreakdownItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OccupancyBreakdownItemDto&&(identical(other.label, label) || other.label == label)&&(identical(other.total, total) || other.total == total)&&(identical(other.occupied, occupied) || other.occupied == occupied)&&(identical(other.occupancyPercent, occupancyPercent) || other.occupancyPercent == occupancyPercent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,label,total,occupied,occupancyPercent);

@override
String toString() {
  return 'OccupancyBreakdownItemDto(label: $label, total: $total, occupied: $occupied, occupancyPercent: $occupancyPercent)';
}


}

/// @nodoc
abstract mixin class _$OccupancyBreakdownItemDtoCopyWith<$Res> implements $OccupancyBreakdownItemDtoCopyWith<$Res> {
  factory _$OccupancyBreakdownItemDtoCopyWith(_OccupancyBreakdownItemDto value, $Res Function(_OccupancyBreakdownItemDto) _then) = __$OccupancyBreakdownItemDtoCopyWithImpl;
@override @useResult
$Res call({
 String label, int total, int occupied, double occupancyPercent
});




}
/// @nodoc
class __$OccupancyBreakdownItemDtoCopyWithImpl<$Res>
    implements _$OccupancyBreakdownItemDtoCopyWith<$Res> {
  __$OccupancyBreakdownItemDtoCopyWithImpl(this._self, this._then);

  final _OccupancyBreakdownItemDto _self;
  final $Res Function(_OccupancyBreakdownItemDto) _then;

/// Create a copy of OccupancyBreakdownItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? total = null,Object? occupied = null,Object? occupancyPercent = null,}) {
  return _then(_OccupancyBreakdownItemDto(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,occupied: null == occupied ? _self.occupied : occupied // ignore: cast_nullable_to_non_nullable
as int,occupancyPercent: null == occupancyPercent ? _self.occupancyPercent : occupancyPercent // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$OccupancyAnalyticsDto {

 double get overallOccupancyRate; int get totalBeds; int get occupiedBeds; int get vacantBeds; int get noticeBeds; int get maintenanceBeds; List<OccupancyBreakdownItemDto> get roomTypeBreakdown;
/// Create a copy of OccupancyAnalyticsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OccupancyAnalyticsDtoCopyWith<OccupancyAnalyticsDto> get copyWith => _$OccupancyAnalyticsDtoCopyWithImpl<OccupancyAnalyticsDto>(this as OccupancyAnalyticsDto, _$identity);

  /// Serializes this OccupancyAnalyticsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OccupancyAnalyticsDto&&(identical(other.overallOccupancyRate, overallOccupancyRate) || other.overallOccupancyRate == overallOccupancyRate)&&(identical(other.totalBeds, totalBeds) || other.totalBeds == totalBeds)&&(identical(other.occupiedBeds, occupiedBeds) || other.occupiedBeds == occupiedBeds)&&(identical(other.vacantBeds, vacantBeds) || other.vacantBeds == vacantBeds)&&(identical(other.noticeBeds, noticeBeds) || other.noticeBeds == noticeBeds)&&(identical(other.maintenanceBeds, maintenanceBeds) || other.maintenanceBeds == maintenanceBeds)&&const DeepCollectionEquality().equals(other.roomTypeBreakdown, roomTypeBreakdown));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,overallOccupancyRate,totalBeds,occupiedBeds,vacantBeds,noticeBeds,maintenanceBeds,const DeepCollectionEquality().hash(roomTypeBreakdown));

@override
String toString() {
  return 'OccupancyAnalyticsDto(overallOccupancyRate: $overallOccupancyRate, totalBeds: $totalBeds, occupiedBeds: $occupiedBeds, vacantBeds: $vacantBeds, noticeBeds: $noticeBeds, maintenanceBeds: $maintenanceBeds, roomTypeBreakdown: $roomTypeBreakdown)';
}


}

/// @nodoc
abstract mixin class $OccupancyAnalyticsDtoCopyWith<$Res>  {
  factory $OccupancyAnalyticsDtoCopyWith(OccupancyAnalyticsDto value, $Res Function(OccupancyAnalyticsDto) _then) = _$OccupancyAnalyticsDtoCopyWithImpl;
@useResult
$Res call({
 double overallOccupancyRate, int totalBeds, int occupiedBeds, int vacantBeds, int noticeBeds, int maintenanceBeds, List<OccupancyBreakdownItemDto> roomTypeBreakdown
});




}
/// @nodoc
class _$OccupancyAnalyticsDtoCopyWithImpl<$Res>
    implements $OccupancyAnalyticsDtoCopyWith<$Res> {
  _$OccupancyAnalyticsDtoCopyWithImpl(this._self, this._then);

  final OccupancyAnalyticsDto _self;
  final $Res Function(OccupancyAnalyticsDto) _then;

/// Create a copy of OccupancyAnalyticsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? overallOccupancyRate = null,Object? totalBeds = null,Object? occupiedBeds = null,Object? vacantBeds = null,Object? noticeBeds = null,Object? maintenanceBeds = null,Object? roomTypeBreakdown = null,}) {
  return _then(_self.copyWith(
overallOccupancyRate: null == overallOccupancyRate ? _self.overallOccupancyRate : overallOccupancyRate // ignore: cast_nullable_to_non_nullable
as double,totalBeds: null == totalBeds ? _self.totalBeds : totalBeds // ignore: cast_nullable_to_non_nullable
as int,occupiedBeds: null == occupiedBeds ? _self.occupiedBeds : occupiedBeds // ignore: cast_nullable_to_non_nullable
as int,vacantBeds: null == vacantBeds ? _self.vacantBeds : vacantBeds // ignore: cast_nullable_to_non_nullable
as int,noticeBeds: null == noticeBeds ? _self.noticeBeds : noticeBeds // ignore: cast_nullable_to_non_nullable
as int,maintenanceBeds: null == maintenanceBeds ? _self.maintenanceBeds : maintenanceBeds // ignore: cast_nullable_to_non_nullable
as int,roomTypeBreakdown: null == roomTypeBreakdown ? _self.roomTypeBreakdown : roomTypeBreakdown // ignore: cast_nullable_to_non_nullable
as List<OccupancyBreakdownItemDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [OccupancyAnalyticsDto].
extension OccupancyAnalyticsDtoPatterns on OccupancyAnalyticsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OccupancyAnalyticsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OccupancyAnalyticsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OccupancyAnalyticsDto value)  $default,){
final _that = this;
switch (_that) {
case _OccupancyAnalyticsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OccupancyAnalyticsDto value)?  $default,){
final _that = this;
switch (_that) {
case _OccupancyAnalyticsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double overallOccupancyRate,  int totalBeds,  int occupiedBeds,  int vacantBeds,  int noticeBeds,  int maintenanceBeds,  List<OccupancyBreakdownItemDto> roomTypeBreakdown)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OccupancyAnalyticsDto() when $default != null:
return $default(_that.overallOccupancyRate,_that.totalBeds,_that.occupiedBeds,_that.vacantBeds,_that.noticeBeds,_that.maintenanceBeds,_that.roomTypeBreakdown);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double overallOccupancyRate,  int totalBeds,  int occupiedBeds,  int vacantBeds,  int noticeBeds,  int maintenanceBeds,  List<OccupancyBreakdownItemDto> roomTypeBreakdown)  $default,) {final _that = this;
switch (_that) {
case _OccupancyAnalyticsDto():
return $default(_that.overallOccupancyRate,_that.totalBeds,_that.occupiedBeds,_that.vacantBeds,_that.noticeBeds,_that.maintenanceBeds,_that.roomTypeBreakdown);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double overallOccupancyRate,  int totalBeds,  int occupiedBeds,  int vacantBeds,  int noticeBeds,  int maintenanceBeds,  List<OccupancyBreakdownItemDto> roomTypeBreakdown)?  $default,) {final _that = this;
switch (_that) {
case _OccupancyAnalyticsDto() when $default != null:
return $default(_that.overallOccupancyRate,_that.totalBeds,_that.occupiedBeds,_that.vacantBeds,_that.noticeBeds,_that.maintenanceBeds,_that.roomTypeBreakdown);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OccupancyAnalyticsDto implements OccupancyAnalyticsDto {
  const _OccupancyAnalyticsDto({this.overallOccupancyRate = 0.0, this.totalBeds = 0, this.occupiedBeds = 0, this.vacantBeds = 0, this.noticeBeds = 0, this.maintenanceBeds = 0, final  List<OccupancyBreakdownItemDto> roomTypeBreakdown = const <OccupancyBreakdownItemDto>[]}): _roomTypeBreakdown = roomTypeBreakdown;
  factory _OccupancyAnalyticsDto.fromJson(Map<String, dynamic> json) => _$OccupancyAnalyticsDtoFromJson(json);

@override@JsonKey() final  double overallOccupancyRate;
@override@JsonKey() final  int totalBeds;
@override@JsonKey() final  int occupiedBeds;
@override@JsonKey() final  int vacantBeds;
@override@JsonKey() final  int noticeBeds;
@override@JsonKey() final  int maintenanceBeds;
 final  List<OccupancyBreakdownItemDto> _roomTypeBreakdown;
@override@JsonKey() List<OccupancyBreakdownItemDto> get roomTypeBreakdown {
  if (_roomTypeBreakdown is EqualUnmodifiableListView) return _roomTypeBreakdown;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_roomTypeBreakdown);
}


/// Create a copy of OccupancyAnalyticsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OccupancyAnalyticsDtoCopyWith<_OccupancyAnalyticsDto> get copyWith => __$OccupancyAnalyticsDtoCopyWithImpl<_OccupancyAnalyticsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OccupancyAnalyticsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OccupancyAnalyticsDto&&(identical(other.overallOccupancyRate, overallOccupancyRate) || other.overallOccupancyRate == overallOccupancyRate)&&(identical(other.totalBeds, totalBeds) || other.totalBeds == totalBeds)&&(identical(other.occupiedBeds, occupiedBeds) || other.occupiedBeds == occupiedBeds)&&(identical(other.vacantBeds, vacantBeds) || other.vacantBeds == vacantBeds)&&(identical(other.noticeBeds, noticeBeds) || other.noticeBeds == noticeBeds)&&(identical(other.maintenanceBeds, maintenanceBeds) || other.maintenanceBeds == maintenanceBeds)&&const DeepCollectionEquality().equals(other._roomTypeBreakdown, _roomTypeBreakdown));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,overallOccupancyRate,totalBeds,occupiedBeds,vacantBeds,noticeBeds,maintenanceBeds,const DeepCollectionEquality().hash(_roomTypeBreakdown));

@override
String toString() {
  return 'OccupancyAnalyticsDto(overallOccupancyRate: $overallOccupancyRate, totalBeds: $totalBeds, occupiedBeds: $occupiedBeds, vacantBeds: $vacantBeds, noticeBeds: $noticeBeds, maintenanceBeds: $maintenanceBeds, roomTypeBreakdown: $roomTypeBreakdown)';
}


}

/// @nodoc
abstract mixin class _$OccupancyAnalyticsDtoCopyWith<$Res> implements $OccupancyAnalyticsDtoCopyWith<$Res> {
  factory _$OccupancyAnalyticsDtoCopyWith(_OccupancyAnalyticsDto value, $Res Function(_OccupancyAnalyticsDto) _then) = __$OccupancyAnalyticsDtoCopyWithImpl;
@override @useResult
$Res call({
 double overallOccupancyRate, int totalBeds, int occupiedBeds, int vacantBeds, int noticeBeds, int maintenanceBeds, List<OccupancyBreakdownItemDto> roomTypeBreakdown
});




}
/// @nodoc
class __$OccupancyAnalyticsDtoCopyWithImpl<$Res>
    implements _$OccupancyAnalyticsDtoCopyWith<$Res> {
  __$OccupancyAnalyticsDtoCopyWithImpl(this._self, this._then);

  final _OccupancyAnalyticsDto _self;
  final $Res Function(_OccupancyAnalyticsDto) _then;

/// Create a copy of OccupancyAnalyticsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? overallOccupancyRate = null,Object? totalBeds = null,Object? occupiedBeds = null,Object? vacantBeds = null,Object? noticeBeds = null,Object? maintenanceBeds = null,Object? roomTypeBreakdown = null,}) {
  return _then(_OccupancyAnalyticsDto(
overallOccupancyRate: null == overallOccupancyRate ? _self.overallOccupancyRate : overallOccupancyRate // ignore: cast_nullable_to_non_nullable
as double,totalBeds: null == totalBeds ? _self.totalBeds : totalBeds // ignore: cast_nullable_to_non_nullable
as int,occupiedBeds: null == occupiedBeds ? _self.occupiedBeds : occupiedBeds // ignore: cast_nullable_to_non_nullable
as int,vacantBeds: null == vacantBeds ? _self.vacantBeds : vacantBeds // ignore: cast_nullable_to_non_nullable
as int,noticeBeds: null == noticeBeds ? _self.noticeBeds : noticeBeds // ignore: cast_nullable_to_non_nullable
as int,maintenanceBeds: null == maintenanceBeds ? _self.maintenanceBeds : maintenanceBeds // ignore: cast_nullable_to_non_nullable
as int,roomTypeBreakdown: null == roomTypeBreakdown ? _self._roomTypeBreakdown : roomTypeBreakdown // ignore: cast_nullable_to_non_nullable
as List<OccupancyBreakdownItemDto>,
  ));
}


}


/// @nodoc
mixin _$GuestAnalyticsDto {

 int get totalGuests; int get newGuestsThisMonth; int get returningGuests; double get averageStayDays; int get noticePeriodGuests; int get upcomingCheckouts;
/// Create a copy of GuestAnalyticsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GuestAnalyticsDtoCopyWith<GuestAnalyticsDto> get copyWith => _$GuestAnalyticsDtoCopyWithImpl<GuestAnalyticsDto>(this as GuestAnalyticsDto, _$identity);

  /// Serializes this GuestAnalyticsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GuestAnalyticsDto&&(identical(other.totalGuests, totalGuests) || other.totalGuests == totalGuests)&&(identical(other.newGuestsThisMonth, newGuestsThisMonth) || other.newGuestsThisMonth == newGuestsThisMonth)&&(identical(other.returningGuests, returningGuests) || other.returningGuests == returningGuests)&&(identical(other.averageStayDays, averageStayDays) || other.averageStayDays == averageStayDays)&&(identical(other.noticePeriodGuests, noticePeriodGuests) || other.noticePeriodGuests == noticePeriodGuests)&&(identical(other.upcomingCheckouts, upcomingCheckouts) || other.upcomingCheckouts == upcomingCheckouts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,totalGuests,newGuestsThisMonth,returningGuests,averageStayDays,noticePeriodGuests,upcomingCheckouts);

@override
String toString() {
  return 'GuestAnalyticsDto(totalGuests: $totalGuests, newGuestsThisMonth: $newGuestsThisMonth, returningGuests: $returningGuests, averageStayDays: $averageStayDays, noticePeriodGuests: $noticePeriodGuests, upcomingCheckouts: $upcomingCheckouts)';
}


}

/// @nodoc
abstract mixin class $GuestAnalyticsDtoCopyWith<$Res>  {
  factory $GuestAnalyticsDtoCopyWith(GuestAnalyticsDto value, $Res Function(GuestAnalyticsDto) _then) = _$GuestAnalyticsDtoCopyWithImpl;
@useResult
$Res call({
 int totalGuests, int newGuestsThisMonth, int returningGuests, double averageStayDays, int noticePeriodGuests, int upcomingCheckouts
});




}
/// @nodoc
class _$GuestAnalyticsDtoCopyWithImpl<$Res>
    implements $GuestAnalyticsDtoCopyWith<$Res> {
  _$GuestAnalyticsDtoCopyWithImpl(this._self, this._then);

  final GuestAnalyticsDto _self;
  final $Res Function(GuestAnalyticsDto) _then;

/// Create a copy of GuestAnalyticsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalGuests = null,Object? newGuestsThisMonth = null,Object? returningGuests = null,Object? averageStayDays = null,Object? noticePeriodGuests = null,Object? upcomingCheckouts = null,}) {
  return _then(_self.copyWith(
totalGuests: null == totalGuests ? _self.totalGuests : totalGuests // ignore: cast_nullable_to_non_nullable
as int,newGuestsThisMonth: null == newGuestsThisMonth ? _self.newGuestsThisMonth : newGuestsThisMonth // ignore: cast_nullable_to_non_nullable
as int,returningGuests: null == returningGuests ? _self.returningGuests : returningGuests // ignore: cast_nullable_to_non_nullable
as int,averageStayDays: null == averageStayDays ? _self.averageStayDays : averageStayDays // ignore: cast_nullable_to_non_nullable
as double,noticePeriodGuests: null == noticePeriodGuests ? _self.noticePeriodGuests : noticePeriodGuests // ignore: cast_nullable_to_non_nullable
as int,upcomingCheckouts: null == upcomingCheckouts ? _self.upcomingCheckouts : upcomingCheckouts // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [GuestAnalyticsDto].
extension GuestAnalyticsDtoPatterns on GuestAnalyticsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GuestAnalyticsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GuestAnalyticsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GuestAnalyticsDto value)  $default,){
final _that = this;
switch (_that) {
case _GuestAnalyticsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GuestAnalyticsDto value)?  $default,){
final _that = this;
switch (_that) {
case _GuestAnalyticsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int totalGuests,  int newGuestsThisMonth,  int returningGuests,  double averageStayDays,  int noticePeriodGuests,  int upcomingCheckouts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GuestAnalyticsDto() when $default != null:
return $default(_that.totalGuests,_that.newGuestsThisMonth,_that.returningGuests,_that.averageStayDays,_that.noticePeriodGuests,_that.upcomingCheckouts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int totalGuests,  int newGuestsThisMonth,  int returningGuests,  double averageStayDays,  int noticePeriodGuests,  int upcomingCheckouts)  $default,) {final _that = this;
switch (_that) {
case _GuestAnalyticsDto():
return $default(_that.totalGuests,_that.newGuestsThisMonth,_that.returningGuests,_that.averageStayDays,_that.noticePeriodGuests,_that.upcomingCheckouts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int totalGuests,  int newGuestsThisMonth,  int returningGuests,  double averageStayDays,  int noticePeriodGuests,  int upcomingCheckouts)?  $default,) {final _that = this;
switch (_that) {
case _GuestAnalyticsDto() when $default != null:
return $default(_that.totalGuests,_that.newGuestsThisMonth,_that.returningGuests,_that.averageStayDays,_that.noticePeriodGuests,_that.upcomingCheckouts);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GuestAnalyticsDto implements GuestAnalyticsDto {
  const _GuestAnalyticsDto({this.totalGuests = 0, this.newGuestsThisMonth = 0, this.returningGuests = 0, this.averageStayDays = 0.0, this.noticePeriodGuests = 0, this.upcomingCheckouts = 0});
  factory _GuestAnalyticsDto.fromJson(Map<String, dynamic> json) => _$GuestAnalyticsDtoFromJson(json);

@override@JsonKey() final  int totalGuests;
@override@JsonKey() final  int newGuestsThisMonth;
@override@JsonKey() final  int returningGuests;
@override@JsonKey() final  double averageStayDays;
@override@JsonKey() final  int noticePeriodGuests;
@override@JsonKey() final  int upcomingCheckouts;

/// Create a copy of GuestAnalyticsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GuestAnalyticsDtoCopyWith<_GuestAnalyticsDto> get copyWith => __$GuestAnalyticsDtoCopyWithImpl<_GuestAnalyticsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GuestAnalyticsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GuestAnalyticsDto&&(identical(other.totalGuests, totalGuests) || other.totalGuests == totalGuests)&&(identical(other.newGuestsThisMonth, newGuestsThisMonth) || other.newGuestsThisMonth == newGuestsThisMonth)&&(identical(other.returningGuests, returningGuests) || other.returningGuests == returningGuests)&&(identical(other.averageStayDays, averageStayDays) || other.averageStayDays == averageStayDays)&&(identical(other.noticePeriodGuests, noticePeriodGuests) || other.noticePeriodGuests == noticePeriodGuests)&&(identical(other.upcomingCheckouts, upcomingCheckouts) || other.upcomingCheckouts == upcomingCheckouts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,totalGuests,newGuestsThisMonth,returningGuests,averageStayDays,noticePeriodGuests,upcomingCheckouts);

@override
String toString() {
  return 'GuestAnalyticsDto(totalGuests: $totalGuests, newGuestsThisMonth: $newGuestsThisMonth, returningGuests: $returningGuests, averageStayDays: $averageStayDays, noticePeriodGuests: $noticePeriodGuests, upcomingCheckouts: $upcomingCheckouts)';
}


}

/// @nodoc
abstract mixin class _$GuestAnalyticsDtoCopyWith<$Res> implements $GuestAnalyticsDtoCopyWith<$Res> {
  factory _$GuestAnalyticsDtoCopyWith(_GuestAnalyticsDto value, $Res Function(_GuestAnalyticsDto) _then) = __$GuestAnalyticsDtoCopyWithImpl;
@override @useResult
$Res call({
 int totalGuests, int newGuestsThisMonth, int returningGuests, double averageStayDays, int noticePeriodGuests, int upcomingCheckouts
});




}
/// @nodoc
class __$GuestAnalyticsDtoCopyWithImpl<$Res>
    implements _$GuestAnalyticsDtoCopyWith<$Res> {
  __$GuestAnalyticsDtoCopyWithImpl(this._self, this._then);

  final _GuestAnalyticsDto _self;
  final $Res Function(_GuestAnalyticsDto) _then;

/// Create a copy of GuestAnalyticsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalGuests = null,Object? newGuestsThisMonth = null,Object? returningGuests = null,Object? averageStayDays = null,Object? noticePeriodGuests = null,Object? upcomingCheckouts = null,}) {
  return _then(_GuestAnalyticsDto(
totalGuests: null == totalGuests ? _self.totalGuests : totalGuests // ignore: cast_nullable_to_non_nullable
as int,newGuestsThisMonth: null == newGuestsThisMonth ? _self.newGuestsThisMonth : newGuestsThisMonth // ignore: cast_nullable_to_non_nullable
as int,returningGuests: null == returningGuests ? _self.returningGuests : returningGuests // ignore: cast_nullable_to_non_nullable
as int,averageStayDays: null == averageStayDays ? _self.averageStayDays : averageStayDays // ignore: cast_nullable_to_non_nullable
as double,noticePeriodGuests: null == noticePeriodGuests ? _self.noticePeriodGuests : noticePeriodGuests // ignore: cast_nullable_to_non_nullable
as int,upcomingCheckouts: null == upcomingCheckouts ? _self.upcomingCheckouts : upcomingCheckouts // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$DashboardActivityItemDto {

 String get id; String get title; String get subtitle; String get category; String get status; String get timestamp; String? get route; int? get bookingId; String? get roomLabel;
/// Create a copy of DashboardActivityItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardActivityItemDtoCopyWith<DashboardActivityItemDto> get copyWith => _$DashboardActivityItemDtoCopyWithImpl<DashboardActivityItemDto>(this as DashboardActivityItemDto, _$identity);

  /// Serializes this DashboardActivityItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardActivityItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.category, category) || other.category == category)&&(identical(other.status, status) || other.status == status)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.route, route) || other.route == route)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.roomLabel, roomLabel) || other.roomLabel == roomLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,subtitle,category,status,timestamp,route,bookingId,roomLabel);

@override
String toString() {
  return 'DashboardActivityItemDto(id: $id, title: $title, subtitle: $subtitle, category: $category, status: $status, timestamp: $timestamp, route: $route, bookingId: $bookingId, roomLabel: $roomLabel)';
}


}

/// @nodoc
abstract mixin class $DashboardActivityItemDtoCopyWith<$Res>  {
  factory $DashboardActivityItemDtoCopyWith(DashboardActivityItemDto value, $Res Function(DashboardActivityItemDto) _then) = _$DashboardActivityItemDtoCopyWithImpl;
@useResult
$Res call({
 String id, String title, String subtitle, String category, String status, String timestamp, String? route, int? bookingId, String? roomLabel
});




}
/// @nodoc
class _$DashboardActivityItemDtoCopyWithImpl<$Res>
    implements $DashboardActivityItemDtoCopyWith<$Res> {
  _$DashboardActivityItemDtoCopyWithImpl(this._self, this._then);

  final DashboardActivityItemDto _self;
  final $Res Function(DashboardActivityItemDto) _then;

/// Create a copy of DashboardActivityItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? subtitle = null,Object? category = null,Object? status = null,Object? timestamp = null,Object? route = freezed,Object? bookingId = freezed,Object? roomLabel = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as String,route: freezed == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as String?,bookingId: freezed == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as int?,roomLabel: freezed == roomLabel ? _self.roomLabel : roomLabel // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardActivityItemDto].
extension DashboardActivityItemDtoPatterns on DashboardActivityItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardActivityItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardActivityItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardActivityItemDto value)  $default,){
final _that = this;
switch (_that) {
case _DashboardActivityItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardActivityItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardActivityItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String subtitle,  String category,  String status,  String timestamp,  String? route,  int? bookingId,  String? roomLabel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardActivityItemDto() when $default != null:
return $default(_that.id,_that.title,_that.subtitle,_that.category,_that.status,_that.timestamp,_that.route,_that.bookingId,_that.roomLabel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String subtitle,  String category,  String status,  String timestamp,  String? route,  int? bookingId,  String? roomLabel)  $default,) {final _that = this;
switch (_that) {
case _DashboardActivityItemDto():
return $default(_that.id,_that.title,_that.subtitle,_that.category,_that.status,_that.timestamp,_that.route,_that.bookingId,_that.roomLabel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String subtitle,  String category,  String status,  String timestamp,  String? route,  int? bookingId,  String? roomLabel)?  $default,) {final _that = this;
switch (_that) {
case _DashboardActivityItemDto() when $default != null:
return $default(_that.id,_that.title,_that.subtitle,_that.category,_that.status,_that.timestamp,_that.route,_that.bookingId,_that.roomLabel);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashboardActivityItemDto implements DashboardActivityItemDto {
  const _DashboardActivityItemDto({this.id = '', this.title = '', this.subtitle = '', this.category = 'operation', this.status = 'pending', this.timestamp = '', this.route, this.bookingId, this.roomLabel});
  factory _DashboardActivityItemDto.fromJson(Map<String, dynamic> json) => _$DashboardActivityItemDtoFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey() final  String title;
@override@JsonKey() final  String subtitle;
@override@JsonKey() final  String category;
@override@JsonKey() final  String status;
@override@JsonKey() final  String timestamp;
@override final  String? route;
@override final  int? bookingId;
@override final  String? roomLabel;

/// Create a copy of DashboardActivityItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardActivityItemDtoCopyWith<_DashboardActivityItemDto> get copyWith => __$DashboardActivityItemDtoCopyWithImpl<_DashboardActivityItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashboardActivityItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardActivityItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.category, category) || other.category == category)&&(identical(other.status, status) || other.status == status)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.route, route) || other.route == route)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.roomLabel, roomLabel) || other.roomLabel == roomLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,subtitle,category,status,timestamp,route,bookingId,roomLabel);

@override
String toString() {
  return 'DashboardActivityItemDto(id: $id, title: $title, subtitle: $subtitle, category: $category, status: $status, timestamp: $timestamp, route: $route, bookingId: $bookingId, roomLabel: $roomLabel)';
}


}

/// @nodoc
abstract mixin class _$DashboardActivityItemDtoCopyWith<$Res> implements $DashboardActivityItemDtoCopyWith<$Res> {
  factory _$DashboardActivityItemDtoCopyWith(_DashboardActivityItemDto value, $Res Function(_DashboardActivityItemDto) _then) = __$DashboardActivityItemDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String subtitle, String category, String status, String timestamp, String? route, int? bookingId, String? roomLabel
});




}
/// @nodoc
class __$DashboardActivityItemDtoCopyWithImpl<$Res>
    implements _$DashboardActivityItemDtoCopyWith<$Res> {
  __$DashboardActivityItemDtoCopyWithImpl(this._self, this._then);

  final _DashboardActivityItemDto _self;
  final $Res Function(_DashboardActivityItemDto) _then;

/// Create a copy of DashboardActivityItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? subtitle = null,Object? category = null,Object? status = null,Object? timestamp = null,Object? route = freezed,Object? bookingId = freezed,Object? roomLabel = freezed,}) {
  return _then(_DashboardActivityItemDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as String,route: freezed == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as String?,bookingId: freezed == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as int?,roomLabel: freezed == roomLabel ? _self.roomLabel : roomLabel // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$DashboardBookingPreviewDto {

 int get bookingId; String get guestName; String get roomNumber; String get bedNumber; String get status; String get checkInDate; String get checkOutDate; double get dueAmount;
/// Create a copy of DashboardBookingPreviewDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardBookingPreviewDtoCopyWith<DashboardBookingPreviewDto> get copyWith => _$DashboardBookingPreviewDtoCopyWithImpl<DashboardBookingPreviewDto>(this as DashboardBookingPreviewDto, _$identity);

  /// Serializes this DashboardBookingPreviewDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardBookingPreviewDto&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.guestName, guestName) || other.guestName == guestName)&&(identical(other.roomNumber, roomNumber) || other.roomNumber == roomNumber)&&(identical(other.bedNumber, bedNumber) || other.bedNumber == bedNumber)&&(identical(other.status, status) || other.status == status)&&(identical(other.checkInDate, checkInDate) || other.checkInDate == checkInDate)&&(identical(other.checkOutDate, checkOutDate) || other.checkOutDate == checkOutDate)&&(identical(other.dueAmount, dueAmount) || other.dueAmount == dueAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bookingId,guestName,roomNumber,bedNumber,status,checkInDate,checkOutDate,dueAmount);

@override
String toString() {
  return 'DashboardBookingPreviewDto(bookingId: $bookingId, guestName: $guestName, roomNumber: $roomNumber, bedNumber: $bedNumber, status: $status, checkInDate: $checkInDate, checkOutDate: $checkOutDate, dueAmount: $dueAmount)';
}


}

/// @nodoc
abstract mixin class $DashboardBookingPreviewDtoCopyWith<$Res>  {
  factory $DashboardBookingPreviewDtoCopyWith(DashboardBookingPreviewDto value, $Res Function(DashboardBookingPreviewDto) _then) = _$DashboardBookingPreviewDtoCopyWithImpl;
@useResult
$Res call({
 int bookingId, String guestName, String roomNumber, String bedNumber, String status, String checkInDate, String checkOutDate, double dueAmount
});




}
/// @nodoc
class _$DashboardBookingPreviewDtoCopyWithImpl<$Res>
    implements $DashboardBookingPreviewDtoCopyWith<$Res> {
  _$DashboardBookingPreviewDtoCopyWithImpl(this._self, this._then);

  final DashboardBookingPreviewDto _self;
  final $Res Function(DashboardBookingPreviewDto) _then;

/// Create a copy of DashboardBookingPreviewDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bookingId = null,Object? guestName = null,Object? roomNumber = null,Object? bedNumber = null,Object? status = null,Object? checkInDate = null,Object? checkOutDate = null,Object? dueAmount = null,}) {
  return _then(_self.copyWith(
bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as int,guestName: null == guestName ? _self.guestName : guestName // ignore: cast_nullable_to_non_nullable
as String,roomNumber: null == roomNumber ? _self.roomNumber : roomNumber // ignore: cast_nullable_to_non_nullable
as String,bedNumber: null == bedNumber ? _self.bedNumber : bedNumber // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,checkInDate: null == checkInDate ? _self.checkInDate : checkInDate // ignore: cast_nullable_to_non_nullable
as String,checkOutDate: null == checkOutDate ? _self.checkOutDate : checkOutDate // ignore: cast_nullable_to_non_nullable
as String,dueAmount: null == dueAmount ? _self.dueAmount : dueAmount // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardBookingPreviewDto].
extension DashboardBookingPreviewDtoPatterns on DashboardBookingPreviewDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardBookingPreviewDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardBookingPreviewDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardBookingPreviewDto value)  $default,){
final _that = this;
switch (_that) {
case _DashboardBookingPreviewDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardBookingPreviewDto value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardBookingPreviewDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int bookingId,  String guestName,  String roomNumber,  String bedNumber,  String status,  String checkInDate,  String checkOutDate,  double dueAmount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardBookingPreviewDto() when $default != null:
return $default(_that.bookingId,_that.guestName,_that.roomNumber,_that.bedNumber,_that.status,_that.checkInDate,_that.checkOutDate,_that.dueAmount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int bookingId,  String guestName,  String roomNumber,  String bedNumber,  String status,  String checkInDate,  String checkOutDate,  double dueAmount)  $default,) {final _that = this;
switch (_that) {
case _DashboardBookingPreviewDto():
return $default(_that.bookingId,_that.guestName,_that.roomNumber,_that.bedNumber,_that.status,_that.checkInDate,_that.checkOutDate,_that.dueAmount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int bookingId,  String guestName,  String roomNumber,  String bedNumber,  String status,  String checkInDate,  String checkOutDate,  double dueAmount)?  $default,) {final _that = this;
switch (_that) {
case _DashboardBookingPreviewDto() when $default != null:
return $default(_that.bookingId,_that.guestName,_that.roomNumber,_that.bedNumber,_that.status,_that.checkInDate,_that.checkOutDate,_that.dueAmount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashboardBookingPreviewDto implements DashboardBookingPreviewDto {
  const _DashboardBookingPreviewDto({this.bookingId = 0, this.guestName = '', this.roomNumber = '', this.bedNumber = '', this.status = 'Active', this.checkInDate = '', this.checkOutDate = '', this.dueAmount = 0.0});
  factory _DashboardBookingPreviewDto.fromJson(Map<String, dynamic> json) => _$DashboardBookingPreviewDtoFromJson(json);

@override@JsonKey() final  int bookingId;
@override@JsonKey() final  String guestName;
@override@JsonKey() final  String roomNumber;
@override@JsonKey() final  String bedNumber;
@override@JsonKey() final  String status;
@override@JsonKey() final  String checkInDate;
@override@JsonKey() final  String checkOutDate;
@override@JsonKey() final  double dueAmount;

/// Create a copy of DashboardBookingPreviewDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardBookingPreviewDtoCopyWith<_DashboardBookingPreviewDto> get copyWith => __$DashboardBookingPreviewDtoCopyWithImpl<_DashboardBookingPreviewDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashboardBookingPreviewDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardBookingPreviewDto&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.guestName, guestName) || other.guestName == guestName)&&(identical(other.roomNumber, roomNumber) || other.roomNumber == roomNumber)&&(identical(other.bedNumber, bedNumber) || other.bedNumber == bedNumber)&&(identical(other.status, status) || other.status == status)&&(identical(other.checkInDate, checkInDate) || other.checkInDate == checkInDate)&&(identical(other.checkOutDate, checkOutDate) || other.checkOutDate == checkOutDate)&&(identical(other.dueAmount, dueAmount) || other.dueAmount == dueAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bookingId,guestName,roomNumber,bedNumber,status,checkInDate,checkOutDate,dueAmount);

@override
String toString() {
  return 'DashboardBookingPreviewDto(bookingId: $bookingId, guestName: $guestName, roomNumber: $roomNumber, bedNumber: $bedNumber, status: $status, checkInDate: $checkInDate, checkOutDate: $checkOutDate, dueAmount: $dueAmount)';
}


}

/// @nodoc
abstract mixin class _$DashboardBookingPreviewDtoCopyWith<$Res> implements $DashboardBookingPreviewDtoCopyWith<$Res> {
  factory _$DashboardBookingPreviewDtoCopyWith(_DashboardBookingPreviewDto value, $Res Function(_DashboardBookingPreviewDto) _then) = __$DashboardBookingPreviewDtoCopyWithImpl;
@override @useResult
$Res call({
 int bookingId, String guestName, String roomNumber, String bedNumber, String status, String checkInDate, String checkOutDate, double dueAmount
});




}
/// @nodoc
class __$DashboardBookingPreviewDtoCopyWithImpl<$Res>
    implements _$DashboardBookingPreviewDtoCopyWith<$Res> {
  __$DashboardBookingPreviewDtoCopyWithImpl(this._self, this._then);

  final _DashboardBookingPreviewDto _self;
  final $Res Function(_DashboardBookingPreviewDto) _then;

/// Create a copy of DashboardBookingPreviewDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bookingId = null,Object? guestName = null,Object? roomNumber = null,Object? bedNumber = null,Object? status = null,Object? checkInDate = null,Object? checkOutDate = null,Object? dueAmount = null,}) {
  return _then(_DashboardBookingPreviewDto(
bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as int,guestName: null == guestName ? _self.guestName : guestName // ignore: cast_nullable_to_non_nullable
as String,roomNumber: null == roomNumber ? _self.roomNumber : roomNumber // ignore: cast_nullable_to_non_nullable
as String,bedNumber: null == bedNumber ? _self.bedNumber : bedNumber // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,checkInDate: null == checkInDate ? _self.checkInDate : checkInDate // ignore: cast_nullable_to_non_nullable
as String,checkOutDate: null == checkOutDate ? _self.checkOutDate : checkOutDate // ignore: cast_nullable_to_non_nullable
as String,dueAmount: null == dueAmount ? _self.dueAmount : dueAmount // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$DashboardOperationsDto {

 int get todayCheckInsCount; int get todayCheckOutsCount; int get pendingCleaningTasks; int get openMaintenanceTickets; List<DashboardActivityItemDto> get activities; List<DashboardBookingPreviewDto> get upcomingBookings;
/// Create a copy of DashboardOperationsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardOperationsDtoCopyWith<DashboardOperationsDto> get copyWith => _$DashboardOperationsDtoCopyWithImpl<DashboardOperationsDto>(this as DashboardOperationsDto, _$identity);

  /// Serializes this DashboardOperationsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardOperationsDto&&(identical(other.todayCheckInsCount, todayCheckInsCount) || other.todayCheckInsCount == todayCheckInsCount)&&(identical(other.todayCheckOutsCount, todayCheckOutsCount) || other.todayCheckOutsCount == todayCheckOutsCount)&&(identical(other.pendingCleaningTasks, pendingCleaningTasks) || other.pendingCleaningTasks == pendingCleaningTasks)&&(identical(other.openMaintenanceTickets, openMaintenanceTickets) || other.openMaintenanceTickets == openMaintenanceTickets)&&const DeepCollectionEquality().equals(other.activities, activities)&&const DeepCollectionEquality().equals(other.upcomingBookings, upcomingBookings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,todayCheckInsCount,todayCheckOutsCount,pendingCleaningTasks,openMaintenanceTickets,const DeepCollectionEquality().hash(activities),const DeepCollectionEquality().hash(upcomingBookings));

@override
String toString() {
  return 'DashboardOperationsDto(todayCheckInsCount: $todayCheckInsCount, todayCheckOutsCount: $todayCheckOutsCount, pendingCleaningTasks: $pendingCleaningTasks, openMaintenanceTickets: $openMaintenanceTickets, activities: $activities, upcomingBookings: $upcomingBookings)';
}


}

/// @nodoc
abstract mixin class $DashboardOperationsDtoCopyWith<$Res>  {
  factory $DashboardOperationsDtoCopyWith(DashboardOperationsDto value, $Res Function(DashboardOperationsDto) _then) = _$DashboardOperationsDtoCopyWithImpl;
@useResult
$Res call({
 int todayCheckInsCount, int todayCheckOutsCount, int pendingCleaningTasks, int openMaintenanceTickets, List<DashboardActivityItemDto> activities, List<DashboardBookingPreviewDto> upcomingBookings
});




}
/// @nodoc
class _$DashboardOperationsDtoCopyWithImpl<$Res>
    implements $DashboardOperationsDtoCopyWith<$Res> {
  _$DashboardOperationsDtoCopyWithImpl(this._self, this._then);

  final DashboardOperationsDto _self;
  final $Res Function(DashboardOperationsDto) _then;

/// Create a copy of DashboardOperationsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? todayCheckInsCount = null,Object? todayCheckOutsCount = null,Object? pendingCleaningTasks = null,Object? openMaintenanceTickets = null,Object? activities = null,Object? upcomingBookings = null,}) {
  return _then(_self.copyWith(
todayCheckInsCount: null == todayCheckInsCount ? _self.todayCheckInsCount : todayCheckInsCount // ignore: cast_nullable_to_non_nullable
as int,todayCheckOutsCount: null == todayCheckOutsCount ? _self.todayCheckOutsCount : todayCheckOutsCount // ignore: cast_nullable_to_non_nullable
as int,pendingCleaningTasks: null == pendingCleaningTasks ? _self.pendingCleaningTasks : pendingCleaningTasks // ignore: cast_nullable_to_non_nullable
as int,openMaintenanceTickets: null == openMaintenanceTickets ? _self.openMaintenanceTickets : openMaintenanceTickets // ignore: cast_nullable_to_non_nullable
as int,activities: null == activities ? _self.activities : activities // ignore: cast_nullable_to_non_nullable
as List<DashboardActivityItemDto>,upcomingBookings: null == upcomingBookings ? _self.upcomingBookings : upcomingBookings // ignore: cast_nullable_to_non_nullable
as List<DashboardBookingPreviewDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardOperationsDto].
extension DashboardOperationsDtoPatterns on DashboardOperationsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardOperationsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardOperationsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardOperationsDto value)  $default,){
final _that = this;
switch (_that) {
case _DashboardOperationsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardOperationsDto value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardOperationsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int todayCheckInsCount,  int todayCheckOutsCount,  int pendingCleaningTasks,  int openMaintenanceTickets,  List<DashboardActivityItemDto> activities,  List<DashboardBookingPreviewDto> upcomingBookings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardOperationsDto() when $default != null:
return $default(_that.todayCheckInsCount,_that.todayCheckOutsCount,_that.pendingCleaningTasks,_that.openMaintenanceTickets,_that.activities,_that.upcomingBookings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int todayCheckInsCount,  int todayCheckOutsCount,  int pendingCleaningTasks,  int openMaintenanceTickets,  List<DashboardActivityItemDto> activities,  List<DashboardBookingPreviewDto> upcomingBookings)  $default,) {final _that = this;
switch (_that) {
case _DashboardOperationsDto():
return $default(_that.todayCheckInsCount,_that.todayCheckOutsCount,_that.pendingCleaningTasks,_that.openMaintenanceTickets,_that.activities,_that.upcomingBookings);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int todayCheckInsCount,  int todayCheckOutsCount,  int pendingCleaningTasks,  int openMaintenanceTickets,  List<DashboardActivityItemDto> activities,  List<DashboardBookingPreviewDto> upcomingBookings)?  $default,) {final _that = this;
switch (_that) {
case _DashboardOperationsDto() when $default != null:
return $default(_that.todayCheckInsCount,_that.todayCheckOutsCount,_that.pendingCleaningTasks,_that.openMaintenanceTickets,_that.activities,_that.upcomingBookings);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashboardOperationsDto implements DashboardOperationsDto {
  const _DashboardOperationsDto({this.todayCheckInsCount = 0, this.todayCheckOutsCount = 0, this.pendingCleaningTasks = 0, this.openMaintenanceTickets = 0, final  List<DashboardActivityItemDto> activities = const <DashboardActivityItemDto>[], final  List<DashboardBookingPreviewDto> upcomingBookings = const <DashboardBookingPreviewDto>[]}): _activities = activities,_upcomingBookings = upcomingBookings;
  factory _DashboardOperationsDto.fromJson(Map<String, dynamic> json) => _$DashboardOperationsDtoFromJson(json);

@override@JsonKey() final  int todayCheckInsCount;
@override@JsonKey() final  int todayCheckOutsCount;
@override@JsonKey() final  int pendingCleaningTasks;
@override@JsonKey() final  int openMaintenanceTickets;
 final  List<DashboardActivityItemDto> _activities;
@override@JsonKey() List<DashboardActivityItemDto> get activities {
  if (_activities is EqualUnmodifiableListView) return _activities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_activities);
}

 final  List<DashboardBookingPreviewDto> _upcomingBookings;
@override@JsonKey() List<DashboardBookingPreviewDto> get upcomingBookings {
  if (_upcomingBookings is EqualUnmodifiableListView) return _upcomingBookings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_upcomingBookings);
}


/// Create a copy of DashboardOperationsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardOperationsDtoCopyWith<_DashboardOperationsDto> get copyWith => __$DashboardOperationsDtoCopyWithImpl<_DashboardOperationsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashboardOperationsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardOperationsDto&&(identical(other.todayCheckInsCount, todayCheckInsCount) || other.todayCheckInsCount == todayCheckInsCount)&&(identical(other.todayCheckOutsCount, todayCheckOutsCount) || other.todayCheckOutsCount == todayCheckOutsCount)&&(identical(other.pendingCleaningTasks, pendingCleaningTasks) || other.pendingCleaningTasks == pendingCleaningTasks)&&(identical(other.openMaintenanceTickets, openMaintenanceTickets) || other.openMaintenanceTickets == openMaintenanceTickets)&&const DeepCollectionEquality().equals(other._activities, _activities)&&const DeepCollectionEquality().equals(other._upcomingBookings, _upcomingBookings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,todayCheckInsCount,todayCheckOutsCount,pendingCleaningTasks,openMaintenanceTickets,const DeepCollectionEquality().hash(_activities),const DeepCollectionEquality().hash(_upcomingBookings));

@override
String toString() {
  return 'DashboardOperationsDto(todayCheckInsCount: $todayCheckInsCount, todayCheckOutsCount: $todayCheckOutsCount, pendingCleaningTasks: $pendingCleaningTasks, openMaintenanceTickets: $openMaintenanceTickets, activities: $activities, upcomingBookings: $upcomingBookings)';
}


}

/// @nodoc
abstract mixin class _$DashboardOperationsDtoCopyWith<$Res> implements $DashboardOperationsDtoCopyWith<$Res> {
  factory _$DashboardOperationsDtoCopyWith(_DashboardOperationsDto value, $Res Function(_DashboardOperationsDto) _then) = __$DashboardOperationsDtoCopyWithImpl;
@override @useResult
$Res call({
 int todayCheckInsCount, int todayCheckOutsCount, int pendingCleaningTasks, int openMaintenanceTickets, List<DashboardActivityItemDto> activities, List<DashboardBookingPreviewDto> upcomingBookings
});




}
/// @nodoc
class __$DashboardOperationsDtoCopyWithImpl<$Res>
    implements _$DashboardOperationsDtoCopyWith<$Res> {
  __$DashboardOperationsDtoCopyWithImpl(this._self, this._then);

  final _DashboardOperationsDto _self;
  final $Res Function(_DashboardOperationsDto) _then;

/// Create a copy of DashboardOperationsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? todayCheckInsCount = null,Object? todayCheckOutsCount = null,Object? pendingCleaningTasks = null,Object? openMaintenanceTickets = null,Object? activities = null,Object? upcomingBookings = null,}) {
  return _then(_DashboardOperationsDto(
todayCheckInsCount: null == todayCheckInsCount ? _self.todayCheckInsCount : todayCheckInsCount // ignore: cast_nullable_to_non_nullable
as int,todayCheckOutsCount: null == todayCheckOutsCount ? _self.todayCheckOutsCount : todayCheckOutsCount // ignore: cast_nullable_to_non_nullable
as int,pendingCleaningTasks: null == pendingCleaningTasks ? _self.pendingCleaningTasks : pendingCleaningTasks // ignore: cast_nullable_to_non_nullable
as int,openMaintenanceTickets: null == openMaintenanceTickets ? _self.openMaintenanceTickets : openMaintenanceTickets // ignore: cast_nullable_to_non_nullable
as int,activities: null == activities ? _self._activities : activities // ignore: cast_nullable_to_non_nullable
as List<DashboardActivityItemDto>,upcomingBookings: null == upcomingBookings ? _self._upcomingBookings : upcomingBookings // ignore: cast_nullable_to_non_nullable
as List<DashboardBookingPreviewDto>,
  ));
}


}


/// @nodoc
mixin _$DashboardAlertItemDto {

 String get id; String get title; String get message; String get severity; String get category; int get count; String get createdAt; String? get route;
/// Create a copy of DashboardAlertItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardAlertItemDtoCopyWith<DashboardAlertItemDto> get copyWith => _$DashboardAlertItemDtoCopyWithImpl<DashboardAlertItemDto>(this as DashboardAlertItemDto, _$identity);

  /// Serializes this DashboardAlertItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardAlertItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.message, message) || other.message == message)&&(identical(other.severity, severity) || other.severity == severity)&&(identical(other.category, category) || other.category == category)&&(identical(other.count, count) || other.count == count)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.route, route) || other.route == route));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,message,severity,category,count,createdAt,route);

@override
String toString() {
  return 'DashboardAlertItemDto(id: $id, title: $title, message: $message, severity: $severity, category: $category, count: $count, createdAt: $createdAt, route: $route)';
}


}

/// @nodoc
abstract mixin class $DashboardAlertItemDtoCopyWith<$Res>  {
  factory $DashboardAlertItemDtoCopyWith(DashboardAlertItemDto value, $Res Function(DashboardAlertItemDto) _then) = _$DashboardAlertItemDtoCopyWithImpl;
@useResult
$Res call({
 String id, String title, String message, String severity, String category, int count, String createdAt, String? route
});




}
/// @nodoc
class _$DashboardAlertItemDtoCopyWithImpl<$Res>
    implements $DashboardAlertItemDtoCopyWith<$Res> {
  _$DashboardAlertItemDtoCopyWithImpl(this._self, this._then);

  final DashboardAlertItemDto _self;
  final $Res Function(DashboardAlertItemDto) _then;

/// Create a copy of DashboardAlertItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? message = null,Object? severity = null,Object? category = null,Object? count = null,Object? createdAt = null,Object? route = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,route: freezed == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardAlertItemDto].
extension DashboardAlertItemDtoPatterns on DashboardAlertItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardAlertItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardAlertItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardAlertItemDto value)  $default,){
final _that = this;
switch (_that) {
case _DashboardAlertItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardAlertItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardAlertItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String message,  String severity,  String category,  int count,  String createdAt,  String? route)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardAlertItemDto() when $default != null:
return $default(_that.id,_that.title,_that.message,_that.severity,_that.category,_that.count,_that.createdAt,_that.route);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String message,  String severity,  String category,  int count,  String createdAt,  String? route)  $default,) {final _that = this;
switch (_that) {
case _DashboardAlertItemDto():
return $default(_that.id,_that.title,_that.message,_that.severity,_that.category,_that.count,_that.createdAt,_that.route);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String message,  String severity,  String category,  int count,  String createdAt,  String? route)?  $default,) {final _that = this;
switch (_that) {
case _DashboardAlertItemDto() when $default != null:
return $default(_that.id,_that.title,_that.message,_that.severity,_that.category,_that.count,_that.createdAt,_that.route);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashboardAlertItemDto implements DashboardAlertItemDto {
  const _DashboardAlertItemDto({this.id = '', this.title = '', this.message = '', this.severity = 'medium', this.category = 'general', this.count = 0, this.createdAt = '', this.route});
  factory _DashboardAlertItemDto.fromJson(Map<String, dynamic> json) => _$DashboardAlertItemDtoFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey() final  String title;
@override@JsonKey() final  String message;
@override@JsonKey() final  String severity;
@override@JsonKey() final  String category;
@override@JsonKey() final  int count;
@override@JsonKey() final  String createdAt;
@override final  String? route;

/// Create a copy of DashboardAlertItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardAlertItemDtoCopyWith<_DashboardAlertItemDto> get copyWith => __$DashboardAlertItemDtoCopyWithImpl<_DashboardAlertItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashboardAlertItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardAlertItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.message, message) || other.message == message)&&(identical(other.severity, severity) || other.severity == severity)&&(identical(other.category, category) || other.category == category)&&(identical(other.count, count) || other.count == count)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.route, route) || other.route == route));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,message,severity,category,count,createdAt,route);

@override
String toString() {
  return 'DashboardAlertItemDto(id: $id, title: $title, message: $message, severity: $severity, category: $category, count: $count, createdAt: $createdAt, route: $route)';
}


}

/// @nodoc
abstract mixin class _$DashboardAlertItemDtoCopyWith<$Res> implements $DashboardAlertItemDtoCopyWith<$Res> {
  factory _$DashboardAlertItemDtoCopyWith(_DashboardAlertItemDto value, $Res Function(_DashboardAlertItemDto) _then) = __$DashboardAlertItemDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String message, String severity, String category, int count, String createdAt, String? route
});




}
/// @nodoc
class __$DashboardAlertItemDtoCopyWithImpl<$Res>
    implements _$DashboardAlertItemDtoCopyWith<$Res> {
  __$DashboardAlertItemDtoCopyWithImpl(this._self, this._then);

  final _DashboardAlertItemDto _self;
  final $Res Function(_DashboardAlertItemDto) _then;

/// Create a copy of DashboardAlertItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? message = null,Object? severity = null,Object? category = null,Object? count = null,Object? createdAt = null,Object? route = freezed,}) {
  return _then(_DashboardAlertItemDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,route: freezed == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
