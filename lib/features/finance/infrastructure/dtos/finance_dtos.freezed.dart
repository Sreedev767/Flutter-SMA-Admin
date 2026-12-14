// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'finance_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FinanceSummaryDto {

 double get totalCollected; double get pendingDues; double get totalExpenses; double get netProfit; double get cashTotal; double get upiTotal; double get bankTotal; double get cardTotal; String get periodLabel;
/// Create a copy of FinanceSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FinanceSummaryDtoCopyWith<FinanceSummaryDto> get copyWith => _$FinanceSummaryDtoCopyWithImpl<FinanceSummaryDto>(this as FinanceSummaryDto, _$identity);

  /// Serializes this FinanceSummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FinanceSummaryDto&&(identical(other.totalCollected, totalCollected) || other.totalCollected == totalCollected)&&(identical(other.pendingDues, pendingDues) || other.pendingDues == pendingDues)&&(identical(other.totalExpenses, totalExpenses) || other.totalExpenses == totalExpenses)&&(identical(other.netProfit, netProfit) || other.netProfit == netProfit)&&(identical(other.cashTotal, cashTotal) || other.cashTotal == cashTotal)&&(identical(other.upiTotal, upiTotal) || other.upiTotal == upiTotal)&&(identical(other.bankTotal, bankTotal) || other.bankTotal == bankTotal)&&(identical(other.cardTotal, cardTotal) || other.cardTotal == cardTotal)&&(identical(other.periodLabel, periodLabel) || other.periodLabel == periodLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,totalCollected,pendingDues,totalExpenses,netProfit,cashTotal,upiTotal,bankTotal,cardTotal,periodLabel);

@override
String toString() {
  return 'FinanceSummaryDto(totalCollected: $totalCollected, pendingDues: $pendingDues, totalExpenses: $totalExpenses, netProfit: $netProfit, cashTotal: $cashTotal, upiTotal: $upiTotal, bankTotal: $bankTotal, cardTotal: $cardTotal, periodLabel: $periodLabel)';
}


}

/// @nodoc
abstract mixin class $FinanceSummaryDtoCopyWith<$Res>  {
  factory $FinanceSummaryDtoCopyWith(FinanceSummaryDto value, $Res Function(FinanceSummaryDto) _then) = _$FinanceSummaryDtoCopyWithImpl;
@useResult
$Res call({
 double totalCollected, double pendingDues, double totalExpenses, double netProfit, double cashTotal, double upiTotal, double bankTotal, double cardTotal, String periodLabel
});




}
/// @nodoc
class _$FinanceSummaryDtoCopyWithImpl<$Res>
    implements $FinanceSummaryDtoCopyWith<$Res> {
  _$FinanceSummaryDtoCopyWithImpl(this._self, this._then);

  final FinanceSummaryDto _self;
  final $Res Function(FinanceSummaryDto) _then;

/// Create a copy of FinanceSummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalCollected = null,Object? pendingDues = null,Object? totalExpenses = null,Object? netProfit = null,Object? cashTotal = null,Object? upiTotal = null,Object? bankTotal = null,Object? cardTotal = null,Object? periodLabel = null,}) {
  return _then(_self.copyWith(
totalCollected: null == totalCollected ? _self.totalCollected : totalCollected // ignore: cast_nullable_to_non_nullable
as double,pendingDues: null == pendingDues ? _self.pendingDues : pendingDues // ignore: cast_nullable_to_non_nullable
as double,totalExpenses: null == totalExpenses ? _self.totalExpenses : totalExpenses // ignore: cast_nullable_to_non_nullable
as double,netProfit: null == netProfit ? _self.netProfit : netProfit // ignore: cast_nullable_to_non_nullable
as double,cashTotal: null == cashTotal ? _self.cashTotal : cashTotal // ignore: cast_nullable_to_non_nullable
as double,upiTotal: null == upiTotal ? _self.upiTotal : upiTotal // ignore: cast_nullable_to_non_nullable
as double,bankTotal: null == bankTotal ? _self.bankTotal : bankTotal // ignore: cast_nullable_to_non_nullable
as double,cardTotal: null == cardTotal ? _self.cardTotal : cardTotal // ignore: cast_nullable_to_non_nullable
as double,periodLabel: null == periodLabel ? _self.periodLabel : periodLabel // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [FinanceSummaryDto].
extension FinanceSummaryDtoPatterns on FinanceSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FinanceSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FinanceSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FinanceSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _FinanceSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FinanceSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _FinanceSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double totalCollected,  double pendingDues,  double totalExpenses,  double netProfit,  double cashTotal,  double upiTotal,  double bankTotal,  double cardTotal,  String periodLabel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FinanceSummaryDto() when $default != null:
return $default(_that.totalCollected,_that.pendingDues,_that.totalExpenses,_that.netProfit,_that.cashTotal,_that.upiTotal,_that.bankTotal,_that.cardTotal,_that.periodLabel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double totalCollected,  double pendingDues,  double totalExpenses,  double netProfit,  double cashTotal,  double upiTotal,  double bankTotal,  double cardTotal,  String periodLabel)  $default,) {final _that = this;
switch (_that) {
case _FinanceSummaryDto():
return $default(_that.totalCollected,_that.pendingDues,_that.totalExpenses,_that.netProfit,_that.cashTotal,_that.upiTotal,_that.bankTotal,_that.cardTotal,_that.periodLabel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double totalCollected,  double pendingDues,  double totalExpenses,  double netProfit,  double cashTotal,  double upiTotal,  double bankTotal,  double cardTotal,  String periodLabel)?  $default,) {final _that = this;
switch (_that) {
case _FinanceSummaryDto() when $default != null:
return $default(_that.totalCollected,_that.pendingDues,_that.totalExpenses,_that.netProfit,_that.cashTotal,_that.upiTotal,_that.bankTotal,_that.cardTotal,_that.periodLabel);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FinanceSummaryDto extends FinanceSummaryDto {
  const _FinanceSummaryDto({this.totalCollected = 0.0, this.pendingDues = 0.0, this.totalExpenses = 0.0, this.netProfit = 0.0, this.cashTotal = 0.0, this.upiTotal = 0.0, this.bankTotal = 0.0, this.cardTotal = 0.0, this.periodLabel = ''}): super._();
  factory _FinanceSummaryDto.fromJson(Map<String, dynamic> json) => _$FinanceSummaryDtoFromJson(json);

@override@JsonKey() final  double totalCollected;
@override@JsonKey() final  double pendingDues;
@override@JsonKey() final  double totalExpenses;
@override@JsonKey() final  double netProfit;
@override@JsonKey() final  double cashTotal;
@override@JsonKey() final  double upiTotal;
@override@JsonKey() final  double bankTotal;
@override@JsonKey() final  double cardTotal;
@override@JsonKey() final  String periodLabel;

/// Create a copy of FinanceSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FinanceSummaryDtoCopyWith<_FinanceSummaryDto> get copyWith => __$FinanceSummaryDtoCopyWithImpl<_FinanceSummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FinanceSummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FinanceSummaryDto&&(identical(other.totalCollected, totalCollected) || other.totalCollected == totalCollected)&&(identical(other.pendingDues, pendingDues) || other.pendingDues == pendingDues)&&(identical(other.totalExpenses, totalExpenses) || other.totalExpenses == totalExpenses)&&(identical(other.netProfit, netProfit) || other.netProfit == netProfit)&&(identical(other.cashTotal, cashTotal) || other.cashTotal == cashTotal)&&(identical(other.upiTotal, upiTotal) || other.upiTotal == upiTotal)&&(identical(other.bankTotal, bankTotal) || other.bankTotal == bankTotal)&&(identical(other.cardTotal, cardTotal) || other.cardTotal == cardTotal)&&(identical(other.periodLabel, periodLabel) || other.periodLabel == periodLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,totalCollected,pendingDues,totalExpenses,netProfit,cashTotal,upiTotal,bankTotal,cardTotal,periodLabel);

@override
String toString() {
  return 'FinanceSummaryDto(totalCollected: $totalCollected, pendingDues: $pendingDues, totalExpenses: $totalExpenses, netProfit: $netProfit, cashTotal: $cashTotal, upiTotal: $upiTotal, bankTotal: $bankTotal, cardTotal: $cardTotal, periodLabel: $periodLabel)';
}


}

/// @nodoc
abstract mixin class _$FinanceSummaryDtoCopyWith<$Res> implements $FinanceSummaryDtoCopyWith<$Res> {
  factory _$FinanceSummaryDtoCopyWith(_FinanceSummaryDto value, $Res Function(_FinanceSummaryDto) _then) = __$FinanceSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 double totalCollected, double pendingDues, double totalExpenses, double netProfit, double cashTotal, double upiTotal, double bankTotal, double cardTotal, String periodLabel
});




}
/// @nodoc
class __$FinanceSummaryDtoCopyWithImpl<$Res>
    implements _$FinanceSummaryDtoCopyWith<$Res> {
  __$FinanceSummaryDtoCopyWithImpl(this._self, this._then);

  final _FinanceSummaryDto _self;
  final $Res Function(_FinanceSummaryDto) _then;

/// Create a copy of FinanceSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalCollected = null,Object? pendingDues = null,Object? totalExpenses = null,Object? netProfit = null,Object? cashTotal = null,Object? upiTotal = null,Object? bankTotal = null,Object? cardTotal = null,Object? periodLabel = null,}) {
  return _then(_FinanceSummaryDto(
totalCollected: null == totalCollected ? _self.totalCollected : totalCollected // ignore: cast_nullable_to_non_nullable
as double,pendingDues: null == pendingDues ? _self.pendingDues : pendingDues // ignore: cast_nullable_to_non_nullable
as double,totalExpenses: null == totalExpenses ? _self.totalExpenses : totalExpenses // ignore: cast_nullable_to_non_nullable
as double,netProfit: null == netProfit ? _self.netProfit : netProfit // ignore: cast_nullable_to_non_nullable
as double,cashTotal: null == cashTotal ? _self.cashTotal : cashTotal // ignore: cast_nullable_to_non_nullable
as double,upiTotal: null == upiTotal ? _self.upiTotal : upiTotal // ignore: cast_nullable_to_non_nullable
as double,bankTotal: null == bankTotal ? _self.bankTotal : bankTotal // ignore: cast_nullable_to_non_nullable
as double,cardTotal: null == cardTotal ? _self.cardTotal : cardTotal // ignore: cast_nullable_to_non_nullable
as double,periodLabel: null == periodLabel ? _self.periodLabel : periodLabel // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$MonthlyProfitLossPointDto {

 String get monthLabel; double get income; double get expense; double get netProfit;
/// Create a copy of MonthlyProfitLossPointDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MonthlyProfitLossPointDtoCopyWith<MonthlyProfitLossPointDto> get copyWith => _$MonthlyProfitLossPointDtoCopyWithImpl<MonthlyProfitLossPointDto>(this as MonthlyProfitLossPointDto, _$identity);

  /// Serializes this MonthlyProfitLossPointDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MonthlyProfitLossPointDto&&(identical(other.monthLabel, monthLabel) || other.monthLabel == monthLabel)&&(identical(other.income, income) || other.income == income)&&(identical(other.expense, expense) || other.expense == expense)&&(identical(other.netProfit, netProfit) || other.netProfit == netProfit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,monthLabel,income,expense,netProfit);

@override
String toString() {
  return 'MonthlyProfitLossPointDto(monthLabel: $monthLabel, income: $income, expense: $expense, netProfit: $netProfit)';
}


}

/// @nodoc
abstract mixin class $MonthlyProfitLossPointDtoCopyWith<$Res>  {
  factory $MonthlyProfitLossPointDtoCopyWith(MonthlyProfitLossPointDto value, $Res Function(MonthlyProfitLossPointDto) _then) = _$MonthlyProfitLossPointDtoCopyWithImpl;
@useResult
$Res call({
 String monthLabel, double income, double expense, double netProfit
});




}
/// @nodoc
class _$MonthlyProfitLossPointDtoCopyWithImpl<$Res>
    implements $MonthlyProfitLossPointDtoCopyWith<$Res> {
  _$MonthlyProfitLossPointDtoCopyWithImpl(this._self, this._then);

  final MonthlyProfitLossPointDto _self;
  final $Res Function(MonthlyProfitLossPointDto) _then;

/// Create a copy of MonthlyProfitLossPointDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? monthLabel = null,Object? income = null,Object? expense = null,Object? netProfit = null,}) {
  return _then(_self.copyWith(
monthLabel: null == monthLabel ? _self.monthLabel : monthLabel // ignore: cast_nullable_to_non_nullable
as String,income: null == income ? _self.income : income // ignore: cast_nullable_to_non_nullable
as double,expense: null == expense ? _self.expense : expense // ignore: cast_nullable_to_non_nullable
as double,netProfit: null == netProfit ? _self.netProfit : netProfit // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [MonthlyProfitLossPointDto].
extension MonthlyProfitLossPointDtoPatterns on MonthlyProfitLossPointDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MonthlyProfitLossPointDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MonthlyProfitLossPointDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MonthlyProfitLossPointDto value)  $default,){
final _that = this;
switch (_that) {
case _MonthlyProfitLossPointDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MonthlyProfitLossPointDto value)?  $default,){
final _that = this;
switch (_that) {
case _MonthlyProfitLossPointDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String monthLabel,  double income,  double expense,  double netProfit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MonthlyProfitLossPointDto() when $default != null:
return $default(_that.monthLabel,_that.income,_that.expense,_that.netProfit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String monthLabel,  double income,  double expense,  double netProfit)  $default,) {final _that = this;
switch (_that) {
case _MonthlyProfitLossPointDto():
return $default(_that.monthLabel,_that.income,_that.expense,_that.netProfit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String monthLabel,  double income,  double expense,  double netProfit)?  $default,) {final _that = this;
switch (_that) {
case _MonthlyProfitLossPointDto() when $default != null:
return $default(_that.monthLabel,_that.income,_that.expense,_that.netProfit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MonthlyProfitLossPointDto extends MonthlyProfitLossPointDto {
  const _MonthlyProfitLossPointDto({required this.monthLabel, this.income = 0.0, this.expense = 0.0, this.netProfit = 0.0}): super._();
  factory _MonthlyProfitLossPointDto.fromJson(Map<String, dynamic> json) => _$MonthlyProfitLossPointDtoFromJson(json);

@override final  String monthLabel;
@override@JsonKey() final  double income;
@override@JsonKey() final  double expense;
@override@JsonKey() final  double netProfit;

/// Create a copy of MonthlyProfitLossPointDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MonthlyProfitLossPointDtoCopyWith<_MonthlyProfitLossPointDto> get copyWith => __$MonthlyProfitLossPointDtoCopyWithImpl<_MonthlyProfitLossPointDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MonthlyProfitLossPointDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MonthlyProfitLossPointDto&&(identical(other.monthLabel, monthLabel) || other.monthLabel == monthLabel)&&(identical(other.income, income) || other.income == income)&&(identical(other.expense, expense) || other.expense == expense)&&(identical(other.netProfit, netProfit) || other.netProfit == netProfit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,monthLabel,income,expense,netProfit);

@override
String toString() {
  return 'MonthlyProfitLossPointDto(monthLabel: $monthLabel, income: $income, expense: $expense, netProfit: $netProfit)';
}


}

/// @nodoc
abstract mixin class _$MonthlyProfitLossPointDtoCopyWith<$Res> implements $MonthlyProfitLossPointDtoCopyWith<$Res> {
  factory _$MonthlyProfitLossPointDtoCopyWith(_MonthlyProfitLossPointDto value, $Res Function(_MonthlyProfitLossPointDto) _then) = __$MonthlyProfitLossPointDtoCopyWithImpl;
@override @useResult
$Res call({
 String monthLabel, double income, double expense, double netProfit
});




}
/// @nodoc
class __$MonthlyProfitLossPointDtoCopyWithImpl<$Res>
    implements _$MonthlyProfitLossPointDtoCopyWith<$Res> {
  __$MonthlyProfitLossPointDtoCopyWithImpl(this._self, this._then);

  final _MonthlyProfitLossPointDto _self;
  final $Res Function(_MonthlyProfitLossPointDto) _then;

/// Create a copy of MonthlyProfitLossPointDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? monthLabel = null,Object? income = null,Object? expense = null,Object? netProfit = null,}) {
  return _then(_MonthlyProfitLossPointDto(
monthLabel: null == monthLabel ? _self.monthLabel : monthLabel // ignore: cast_nullable_to_non_nullable
as String,income: null == income ? _self.income : income // ignore: cast_nullable_to_non_nullable
as double,expense: null == expense ? _self.expense : expense // ignore: cast_nullable_to_non_nullable
as double,netProfit: null == netProfit ? _self.netProfit : netProfit // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$PaymentCategorySummaryDto {

 String get category; double get amount; double get percentage; int get transactionCount;
/// Create a copy of PaymentCategorySummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentCategorySummaryDtoCopyWith<PaymentCategorySummaryDto> get copyWith => _$PaymentCategorySummaryDtoCopyWithImpl<PaymentCategorySummaryDto>(this as PaymentCategorySummaryDto, _$identity);

  /// Serializes this PaymentCategorySummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentCategorySummaryDto&&(identical(other.category, category) || other.category == category)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.percentage, percentage) || other.percentage == percentage)&&(identical(other.transactionCount, transactionCount) || other.transactionCount == transactionCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,category,amount,percentage,transactionCount);

@override
String toString() {
  return 'PaymentCategorySummaryDto(category: $category, amount: $amount, percentage: $percentage, transactionCount: $transactionCount)';
}


}

/// @nodoc
abstract mixin class $PaymentCategorySummaryDtoCopyWith<$Res>  {
  factory $PaymentCategorySummaryDtoCopyWith(PaymentCategorySummaryDto value, $Res Function(PaymentCategorySummaryDto) _then) = _$PaymentCategorySummaryDtoCopyWithImpl;
@useResult
$Res call({
 String category, double amount, double percentage, int transactionCount
});




}
/// @nodoc
class _$PaymentCategorySummaryDtoCopyWithImpl<$Res>
    implements $PaymentCategorySummaryDtoCopyWith<$Res> {
  _$PaymentCategorySummaryDtoCopyWithImpl(this._self, this._then);

  final PaymentCategorySummaryDto _self;
  final $Res Function(PaymentCategorySummaryDto) _then;

/// Create a copy of PaymentCategorySummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? category = null,Object? amount = null,Object? percentage = null,Object? transactionCount = null,}) {
  return _then(_self.copyWith(
category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,percentage: null == percentage ? _self.percentage : percentage // ignore: cast_nullable_to_non_nullable
as double,transactionCount: null == transactionCount ? _self.transactionCount : transactionCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PaymentCategorySummaryDto].
extension PaymentCategorySummaryDtoPatterns on PaymentCategorySummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentCategorySummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentCategorySummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentCategorySummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _PaymentCategorySummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentCategorySummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentCategorySummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String category,  double amount,  double percentage,  int transactionCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentCategorySummaryDto() when $default != null:
return $default(_that.category,_that.amount,_that.percentage,_that.transactionCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String category,  double amount,  double percentage,  int transactionCount)  $default,) {final _that = this;
switch (_that) {
case _PaymentCategorySummaryDto():
return $default(_that.category,_that.amount,_that.percentage,_that.transactionCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String category,  double amount,  double percentage,  int transactionCount)?  $default,) {final _that = this;
switch (_that) {
case _PaymentCategorySummaryDto() when $default != null:
return $default(_that.category,_that.amount,_that.percentage,_that.transactionCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PaymentCategorySummaryDto implements PaymentCategorySummaryDto {
  const _PaymentCategorySummaryDto({required this.category, this.amount = 0.0, this.percentage = 0.0, this.transactionCount = 0});
  factory _PaymentCategorySummaryDto.fromJson(Map<String, dynamic> json) => _$PaymentCategorySummaryDtoFromJson(json);

@override final  String category;
@override@JsonKey() final  double amount;
@override@JsonKey() final  double percentage;
@override@JsonKey() final  int transactionCount;

/// Create a copy of PaymentCategorySummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentCategorySummaryDtoCopyWith<_PaymentCategorySummaryDto> get copyWith => __$PaymentCategorySummaryDtoCopyWithImpl<_PaymentCategorySummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaymentCategorySummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentCategorySummaryDto&&(identical(other.category, category) || other.category == category)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.percentage, percentage) || other.percentage == percentage)&&(identical(other.transactionCount, transactionCount) || other.transactionCount == transactionCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,category,amount,percentage,transactionCount);

@override
String toString() {
  return 'PaymentCategorySummaryDto(category: $category, amount: $amount, percentage: $percentage, transactionCount: $transactionCount)';
}


}

/// @nodoc
abstract mixin class _$PaymentCategorySummaryDtoCopyWith<$Res> implements $PaymentCategorySummaryDtoCopyWith<$Res> {
  factory _$PaymentCategorySummaryDtoCopyWith(_PaymentCategorySummaryDto value, $Res Function(_PaymentCategorySummaryDto) _then) = __$PaymentCategorySummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 String category, double amount, double percentage, int transactionCount
});




}
/// @nodoc
class __$PaymentCategorySummaryDtoCopyWithImpl<$Res>
    implements _$PaymentCategorySummaryDtoCopyWith<$Res> {
  __$PaymentCategorySummaryDtoCopyWithImpl(this._self, this._then);

  final _PaymentCategorySummaryDto _self;
  final $Res Function(_PaymentCategorySummaryDto) _then;

/// Create a copy of PaymentCategorySummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? category = null,Object? amount = null,Object? percentage = null,Object? transactionCount = null,}) {
  return _then(_PaymentCategorySummaryDto(
category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,percentage: null == percentage ? _self.percentage : percentage // ignore: cast_nullable_to_non_nullable
as double,transactionCount: null == transactionCount ? _self.transactionCount : transactionCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PaymentLedgerItemDto {

 int get paymentId; String get receiptNumber; int get propertyId; int? get bookingId; String get tenantName; String get tenantPhone; String get roomNumber; String get bedNumber; double get amount; String get paymentMode; String get paymentType; String get category; String get status; String get transactionRef; DateTime? get paymentDate; String get notes; bool get isReversed; int? get originalPaymentId; String get invoiceNumber; String get gstNumber; double get gstAmount; bool get queuedOffline;
/// Create a copy of PaymentLedgerItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentLedgerItemDtoCopyWith<PaymentLedgerItemDto> get copyWith => _$PaymentLedgerItemDtoCopyWithImpl<PaymentLedgerItemDto>(this as PaymentLedgerItemDto, _$identity);

  /// Serializes this PaymentLedgerItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentLedgerItemDto&&(identical(other.paymentId, paymentId) || other.paymentId == paymentId)&&(identical(other.receiptNumber, receiptNumber) || other.receiptNumber == receiptNumber)&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.tenantName, tenantName) || other.tenantName == tenantName)&&(identical(other.tenantPhone, tenantPhone) || other.tenantPhone == tenantPhone)&&(identical(other.roomNumber, roomNumber) || other.roomNumber == roomNumber)&&(identical(other.bedNumber, bedNumber) || other.bedNumber == bedNumber)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.paymentMode, paymentMode) || other.paymentMode == paymentMode)&&(identical(other.paymentType, paymentType) || other.paymentType == paymentType)&&(identical(other.category, category) || other.category == category)&&(identical(other.status, status) || other.status == status)&&(identical(other.transactionRef, transactionRef) || other.transactionRef == transactionRef)&&(identical(other.paymentDate, paymentDate) || other.paymentDate == paymentDate)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.isReversed, isReversed) || other.isReversed == isReversed)&&(identical(other.originalPaymentId, originalPaymentId) || other.originalPaymentId == originalPaymentId)&&(identical(other.invoiceNumber, invoiceNumber) || other.invoiceNumber == invoiceNumber)&&(identical(other.gstNumber, gstNumber) || other.gstNumber == gstNumber)&&(identical(other.gstAmount, gstAmount) || other.gstAmount == gstAmount)&&(identical(other.queuedOffline, queuedOffline) || other.queuedOffline == queuedOffline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,paymentId,receiptNumber,propertyId,bookingId,tenantName,tenantPhone,roomNumber,bedNumber,amount,paymentMode,paymentType,category,status,transactionRef,paymentDate,notes,isReversed,originalPaymentId,invoiceNumber,gstNumber,gstAmount,queuedOffline]);

@override
String toString() {
  return 'PaymentLedgerItemDto(paymentId: $paymentId, receiptNumber: $receiptNumber, propertyId: $propertyId, bookingId: $bookingId, tenantName: $tenantName, tenantPhone: $tenantPhone, roomNumber: $roomNumber, bedNumber: $bedNumber, amount: $amount, paymentMode: $paymentMode, paymentType: $paymentType, category: $category, status: $status, transactionRef: $transactionRef, paymentDate: $paymentDate, notes: $notes, isReversed: $isReversed, originalPaymentId: $originalPaymentId, invoiceNumber: $invoiceNumber, gstNumber: $gstNumber, gstAmount: $gstAmount, queuedOffline: $queuedOffline)';
}


}

/// @nodoc
abstract mixin class $PaymentLedgerItemDtoCopyWith<$Res>  {
  factory $PaymentLedgerItemDtoCopyWith(PaymentLedgerItemDto value, $Res Function(PaymentLedgerItemDto) _then) = _$PaymentLedgerItemDtoCopyWithImpl;
@useResult
$Res call({
 int paymentId, String receiptNumber, int propertyId, int? bookingId, String tenantName, String tenantPhone, String roomNumber, String bedNumber, double amount, String paymentMode, String paymentType, String category, String status, String transactionRef, DateTime? paymentDate, String notes, bool isReversed, int? originalPaymentId, String invoiceNumber, String gstNumber, double gstAmount, bool queuedOffline
});




}
/// @nodoc
class _$PaymentLedgerItemDtoCopyWithImpl<$Res>
    implements $PaymentLedgerItemDtoCopyWith<$Res> {
  _$PaymentLedgerItemDtoCopyWithImpl(this._self, this._then);

  final PaymentLedgerItemDto _self;
  final $Res Function(PaymentLedgerItemDto) _then;

/// Create a copy of PaymentLedgerItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? paymentId = null,Object? receiptNumber = null,Object? propertyId = null,Object? bookingId = freezed,Object? tenantName = null,Object? tenantPhone = null,Object? roomNumber = null,Object? bedNumber = null,Object? amount = null,Object? paymentMode = null,Object? paymentType = null,Object? category = null,Object? status = null,Object? transactionRef = null,Object? paymentDate = freezed,Object? notes = null,Object? isReversed = null,Object? originalPaymentId = freezed,Object? invoiceNumber = null,Object? gstNumber = null,Object? gstAmount = null,Object? queuedOffline = null,}) {
  return _then(_self.copyWith(
paymentId: null == paymentId ? _self.paymentId : paymentId // ignore: cast_nullable_to_non_nullable
as int,receiptNumber: null == receiptNumber ? _self.receiptNumber : receiptNumber // ignore: cast_nullable_to_non_nullable
as String,propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as int,bookingId: freezed == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as int?,tenantName: null == tenantName ? _self.tenantName : tenantName // ignore: cast_nullable_to_non_nullable
as String,tenantPhone: null == tenantPhone ? _self.tenantPhone : tenantPhone // ignore: cast_nullable_to_non_nullable
as String,roomNumber: null == roomNumber ? _self.roomNumber : roomNumber // ignore: cast_nullable_to_non_nullable
as String,bedNumber: null == bedNumber ? _self.bedNumber : bedNumber // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,paymentMode: null == paymentMode ? _self.paymentMode : paymentMode // ignore: cast_nullable_to_non_nullable
as String,paymentType: null == paymentType ? _self.paymentType : paymentType // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,transactionRef: null == transactionRef ? _self.transactionRef : transactionRef // ignore: cast_nullable_to_non_nullable
as String,paymentDate: freezed == paymentDate ? _self.paymentDate : paymentDate // ignore: cast_nullable_to_non_nullable
as DateTime?,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,isReversed: null == isReversed ? _self.isReversed : isReversed // ignore: cast_nullable_to_non_nullable
as bool,originalPaymentId: freezed == originalPaymentId ? _self.originalPaymentId : originalPaymentId // ignore: cast_nullable_to_non_nullable
as int?,invoiceNumber: null == invoiceNumber ? _self.invoiceNumber : invoiceNumber // ignore: cast_nullable_to_non_nullable
as String,gstNumber: null == gstNumber ? _self.gstNumber : gstNumber // ignore: cast_nullable_to_non_nullable
as String,gstAmount: null == gstAmount ? _self.gstAmount : gstAmount // ignore: cast_nullable_to_non_nullable
as double,queuedOffline: null == queuedOffline ? _self.queuedOffline : queuedOffline // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PaymentLedgerItemDto].
extension PaymentLedgerItemDtoPatterns on PaymentLedgerItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentLedgerItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentLedgerItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentLedgerItemDto value)  $default,){
final _that = this;
switch (_that) {
case _PaymentLedgerItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentLedgerItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentLedgerItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int paymentId,  String receiptNumber,  int propertyId,  int? bookingId,  String tenantName,  String tenantPhone,  String roomNumber,  String bedNumber,  double amount,  String paymentMode,  String paymentType,  String category,  String status,  String transactionRef,  DateTime? paymentDate,  String notes,  bool isReversed,  int? originalPaymentId,  String invoiceNumber,  String gstNumber,  double gstAmount,  bool queuedOffline)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentLedgerItemDto() when $default != null:
return $default(_that.paymentId,_that.receiptNumber,_that.propertyId,_that.bookingId,_that.tenantName,_that.tenantPhone,_that.roomNumber,_that.bedNumber,_that.amount,_that.paymentMode,_that.paymentType,_that.category,_that.status,_that.transactionRef,_that.paymentDate,_that.notes,_that.isReversed,_that.originalPaymentId,_that.invoiceNumber,_that.gstNumber,_that.gstAmount,_that.queuedOffline);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int paymentId,  String receiptNumber,  int propertyId,  int? bookingId,  String tenantName,  String tenantPhone,  String roomNumber,  String bedNumber,  double amount,  String paymentMode,  String paymentType,  String category,  String status,  String transactionRef,  DateTime? paymentDate,  String notes,  bool isReversed,  int? originalPaymentId,  String invoiceNumber,  String gstNumber,  double gstAmount,  bool queuedOffline)  $default,) {final _that = this;
switch (_that) {
case _PaymentLedgerItemDto():
return $default(_that.paymentId,_that.receiptNumber,_that.propertyId,_that.bookingId,_that.tenantName,_that.tenantPhone,_that.roomNumber,_that.bedNumber,_that.amount,_that.paymentMode,_that.paymentType,_that.category,_that.status,_that.transactionRef,_that.paymentDate,_that.notes,_that.isReversed,_that.originalPaymentId,_that.invoiceNumber,_that.gstNumber,_that.gstAmount,_that.queuedOffline);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int paymentId,  String receiptNumber,  int propertyId,  int? bookingId,  String tenantName,  String tenantPhone,  String roomNumber,  String bedNumber,  double amount,  String paymentMode,  String paymentType,  String category,  String status,  String transactionRef,  DateTime? paymentDate,  String notes,  bool isReversed,  int? originalPaymentId,  String invoiceNumber,  String gstNumber,  double gstAmount,  bool queuedOffline)?  $default,) {final _that = this;
switch (_that) {
case _PaymentLedgerItemDto() when $default != null:
return $default(_that.paymentId,_that.receiptNumber,_that.propertyId,_that.bookingId,_that.tenantName,_that.tenantPhone,_that.roomNumber,_that.bedNumber,_that.amount,_that.paymentMode,_that.paymentType,_that.category,_that.status,_that.transactionRef,_that.paymentDate,_that.notes,_that.isReversed,_that.originalPaymentId,_that.invoiceNumber,_that.gstNumber,_that.gstAmount,_that.queuedOffline);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PaymentLedgerItemDto extends PaymentLedgerItemDto {
  const _PaymentLedgerItemDto({required this.paymentId, this.receiptNumber = '', this.propertyId = 0, this.bookingId, this.tenantName = '', this.tenantPhone = '', this.roomNumber = '', this.bedNumber = '', this.amount = 0.0, this.paymentMode = 'UPI', this.paymentType = 'Income', this.category = 'Rent', this.status = 'Paid', this.transactionRef = '', this.paymentDate, this.notes = '', this.isReversed = false, this.originalPaymentId, this.invoiceNumber = '', this.gstNumber = '', this.gstAmount = 0.0, this.queuedOffline = false}): super._();
  factory _PaymentLedgerItemDto.fromJson(Map<String, dynamic> json) => _$PaymentLedgerItemDtoFromJson(json);

@override final  int paymentId;
@override@JsonKey() final  String receiptNumber;
@override@JsonKey() final  int propertyId;
@override final  int? bookingId;
@override@JsonKey() final  String tenantName;
@override@JsonKey() final  String tenantPhone;
@override@JsonKey() final  String roomNumber;
@override@JsonKey() final  String bedNumber;
@override@JsonKey() final  double amount;
@override@JsonKey() final  String paymentMode;
@override@JsonKey() final  String paymentType;
@override@JsonKey() final  String category;
@override@JsonKey() final  String status;
@override@JsonKey() final  String transactionRef;
@override final  DateTime? paymentDate;
@override@JsonKey() final  String notes;
@override@JsonKey() final  bool isReversed;
@override final  int? originalPaymentId;
@override@JsonKey() final  String invoiceNumber;
@override@JsonKey() final  String gstNumber;
@override@JsonKey() final  double gstAmount;
@override@JsonKey() final  bool queuedOffline;

/// Create a copy of PaymentLedgerItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentLedgerItemDtoCopyWith<_PaymentLedgerItemDto> get copyWith => __$PaymentLedgerItemDtoCopyWithImpl<_PaymentLedgerItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaymentLedgerItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentLedgerItemDto&&(identical(other.paymentId, paymentId) || other.paymentId == paymentId)&&(identical(other.receiptNumber, receiptNumber) || other.receiptNumber == receiptNumber)&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.tenantName, tenantName) || other.tenantName == tenantName)&&(identical(other.tenantPhone, tenantPhone) || other.tenantPhone == tenantPhone)&&(identical(other.roomNumber, roomNumber) || other.roomNumber == roomNumber)&&(identical(other.bedNumber, bedNumber) || other.bedNumber == bedNumber)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.paymentMode, paymentMode) || other.paymentMode == paymentMode)&&(identical(other.paymentType, paymentType) || other.paymentType == paymentType)&&(identical(other.category, category) || other.category == category)&&(identical(other.status, status) || other.status == status)&&(identical(other.transactionRef, transactionRef) || other.transactionRef == transactionRef)&&(identical(other.paymentDate, paymentDate) || other.paymentDate == paymentDate)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.isReversed, isReversed) || other.isReversed == isReversed)&&(identical(other.originalPaymentId, originalPaymentId) || other.originalPaymentId == originalPaymentId)&&(identical(other.invoiceNumber, invoiceNumber) || other.invoiceNumber == invoiceNumber)&&(identical(other.gstNumber, gstNumber) || other.gstNumber == gstNumber)&&(identical(other.gstAmount, gstAmount) || other.gstAmount == gstAmount)&&(identical(other.queuedOffline, queuedOffline) || other.queuedOffline == queuedOffline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,paymentId,receiptNumber,propertyId,bookingId,tenantName,tenantPhone,roomNumber,bedNumber,amount,paymentMode,paymentType,category,status,transactionRef,paymentDate,notes,isReversed,originalPaymentId,invoiceNumber,gstNumber,gstAmount,queuedOffline]);

@override
String toString() {
  return 'PaymentLedgerItemDto(paymentId: $paymentId, receiptNumber: $receiptNumber, propertyId: $propertyId, bookingId: $bookingId, tenantName: $tenantName, tenantPhone: $tenantPhone, roomNumber: $roomNumber, bedNumber: $bedNumber, amount: $amount, paymentMode: $paymentMode, paymentType: $paymentType, category: $category, status: $status, transactionRef: $transactionRef, paymentDate: $paymentDate, notes: $notes, isReversed: $isReversed, originalPaymentId: $originalPaymentId, invoiceNumber: $invoiceNumber, gstNumber: $gstNumber, gstAmount: $gstAmount, queuedOffline: $queuedOffline)';
}


}

/// @nodoc
abstract mixin class _$PaymentLedgerItemDtoCopyWith<$Res> implements $PaymentLedgerItemDtoCopyWith<$Res> {
  factory _$PaymentLedgerItemDtoCopyWith(_PaymentLedgerItemDto value, $Res Function(_PaymentLedgerItemDto) _then) = __$PaymentLedgerItemDtoCopyWithImpl;
@override @useResult
$Res call({
 int paymentId, String receiptNumber, int propertyId, int? bookingId, String tenantName, String tenantPhone, String roomNumber, String bedNumber, double amount, String paymentMode, String paymentType, String category, String status, String transactionRef, DateTime? paymentDate, String notes, bool isReversed, int? originalPaymentId, String invoiceNumber, String gstNumber, double gstAmount, bool queuedOffline
});




}
/// @nodoc
class __$PaymentLedgerItemDtoCopyWithImpl<$Res>
    implements _$PaymentLedgerItemDtoCopyWith<$Res> {
  __$PaymentLedgerItemDtoCopyWithImpl(this._self, this._then);

  final _PaymentLedgerItemDto _self;
  final $Res Function(_PaymentLedgerItemDto) _then;

/// Create a copy of PaymentLedgerItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? paymentId = null,Object? receiptNumber = null,Object? propertyId = null,Object? bookingId = freezed,Object? tenantName = null,Object? tenantPhone = null,Object? roomNumber = null,Object? bedNumber = null,Object? amount = null,Object? paymentMode = null,Object? paymentType = null,Object? category = null,Object? status = null,Object? transactionRef = null,Object? paymentDate = freezed,Object? notes = null,Object? isReversed = null,Object? originalPaymentId = freezed,Object? invoiceNumber = null,Object? gstNumber = null,Object? gstAmount = null,Object? queuedOffline = null,}) {
  return _then(_PaymentLedgerItemDto(
paymentId: null == paymentId ? _self.paymentId : paymentId // ignore: cast_nullable_to_non_nullable
as int,receiptNumber: null == receiptNumber ? _self.receiptNumber : receiptNumber // ignore: cast_nullable_to_non_nullable
as String,propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as int,bookingId: freezed == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as int?,tenantName: null == tenantName ? _self.tenantName : tenantName // ignore: cast_nullable_to_non_nullable
as String,tenantPhone: null == tenantPhone ? _self.tenantPhone : tenantPhone // ignore: cast_nullable_to_non_nullable
as String,roomNumber: null == roomNumber ? _self.roomNumber : roomNumber // ignore: cast_nullable_to_non_nullable
as String,bedNumber: null == bedNumber ? _self.bedNumber : bedNumber // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,paymentMode: null == paymentMode ? _self.paymentMode : paymentMode // ignore: cast_nullable_to_non_nullable
as String,paymentType: null == paymentType ? _self.paymentType : paymentType // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,transactionRef: null == transactionRef ? _self.transactionRef : transactionRef // ignore: cast_nullable_to_non_nullable
as String,paymentDate: freezed == paymentDate ? _self.paymentDate : paymentDate // ignore: cast_nullable_to_non_nullable
as DateTime?,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,isReversed: null == isReversed ? _self.isReversed : isReversed // ignore: cast_nullable_to_non_nullable
as bool,originalPaymentId: freezed == originalPaymentId ? _self.originalPaymentId : originalPaymentId // ignore: cast_nullable_to_non_nullable
as int?,invoiceNumber: null == invoiceNumber ? _self.invoiceNumber : invoiceNumber // ignore: cast_nullable_to_non_nullable
as String,gstNumber: null == gstNumber ? _self.gstNumber : gstNumber // ignore: cast_nullable_to_non_nullable
as String,gstAmount: null == gstAmount ? _self.gstAmount : gstAmount // ignore: cast_nullable_to_non_nullable
as double,queuedOffline: null == queuedOffline ? _self.queuedOffline : queuedOffline // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$PendingRentItemDto {

 int get paymentId; int get bookingId; int get propertyId; String get tenantName; String get tenantPhone; String get roomNumber; String get bedNumber; double get dueAmount; double get paidAmount; double get totalRent; DateTime? get dueDate; int get daysOverdue; String get billingPeriod;
/// Create a copy of PendingRentItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingRentItemDtoCopyWith<PendingRentItemDto> get copyWith => _$PendingRentItemDtoCopyWithImpl<PendingRentItemDto>(this as PendingRentItemDto, _$identity);

  /// Serializes this PendingRentItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingRentItemDto&&(identical(other.paymentId, paymentId) || other.paymentId == paymentId)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.tenantName, tenantName) || other.tenantName == tenantName)&&(identical(other.tenantPhone, tenantPhone) || other.tenantPhone == tenantPhone)&&(identical(other.roomNumber, roomNumber) || other.roomNumber == roomNumber)&&(identical(other.bedNumber, bedNumber) || other.bedNumber == bedNumber)&&(identical(other.dueAmount, dueAmount) || other.dueAmount == dueAmount)&&(identical(other.paidAmount, paidAmount) || other.paidAmount == paidAmount)&&(identical(other.totalRent, totalRent) || other.totalRent == totalRent)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.daysOverdue, daysOverdue) || other.daysOverdue == daysOverdue)&&(identical(other.billingPeriod, billingPeriod) || other.billingPeriod == billingPeriod));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,paymentId,bookingId,propertyId,tenantName,tenantPhone,roomNumber,bedNumber,dueAmount,paidAmount,totalRent,dueDate,daysOverdue,billingPeriod);

@override
String toString() {
  return 'PendingRentItemDto(paymentId: $paymentId, bookingId: $bookingId, propertyId: $propertyId, tenantName: $tenantName, tenantPhone: $tenantPhone, roomNumber: $roomNumber, bedNumber: $bedNumber, dueAmount: $dueAmount, paidAmount: $paidAmount, totalRent: $totalRent, dueDate: $dueDate, daysOverdue: $daysOverdue, billingPeriod: $billingPeriod)';
}


}

/// @nodoc
abstract mixin class $PendingRentItemDtoCopyWith<$Res>  {
  factory $PendingRentItemDtoCopyWith(PendingRentItemDto value, $Res Function(PendingRentItemDto) _then) = _$PendingRentItemDtoCopyWithImpl;
@useResult
$Res call({
 int paymentId, int bookingId, int propertyId, String tenantName, String tenantPhone, String roomNumber, String bedNumber, double dueAmount, double paidAmount, double totalRent, DateTime? dueDate, int daysOverdue, String billingPeriod
});




}
/// @nodoc
class _$PendingRentItemDtoCopyWithImpl<$Res>
    implements $PendingRentItemDtoCopyWith<$Res> {
  _$PendingRentItemDtoCopyWithImpl(this._self, this._then);

  final PendingRentItemDto _self;
  final $Res Function(PendingRentItemDto) _then;

/// Create a copy of PendingRentItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? paymentId = null,Object? bookingId = null,Object? propertyId = null,Object? tenantName = null,Object? tenantPhone = null,Object? roomNumber = null,Object? bedNumber = null,Object? dueAmount = null,Object? paidAmount = null,Object? totalRent = null,Object? dueDate = freezed,Object? daysOverdue = null,Object? billingPeriod = null,}) {
  return _then(_self.copyWith(
paymentId: null == paymentId ? _self.paymentId : paymentId // ignore: cast_nullable_to_non_nullable
as int,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as int,propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as int,tenantName: null == tenantName ? _self.tenantName : tenantName // ignore: cast_nullable_to_non_nullable
as String,tenantPhone: null == tenantPhone ? _self.tenantPhone : tenantPhone // ignore: cast_nullable_to_non_nullable
as String,roomNumber: null == roomNumber ? _self.roomNumber : roomNumber // ignore: cast_nullable_to_non_nullable
as String,bedNumber: null == bedNumber ? _self.bedNumber : bedNumber // ignore: cast_nullable_to_non_nullable
as String,dueAmount: null == dueAmount ? _self.dueAmount : dueAmount // ignore: cast_nullable_to_non_nullable
as double,paidAmount: null == paidAmount ? _self.paidAmount : paidAmount // ignore: cast_nullable_to_non_nullable
as double,totalRent: null == totalRent ? _self.totalRent : totalRent // ignore: cast_nullable_to_non_nullable
as double,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,daysOverdue: null == daysOverdue ? _self.daysOverdue : daysOverdue // ignore: cast_nullable_to_non_nullable
as int,billingPeriod: null == billingPeriod ? _self.billingPeriod : billingPeriod // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PendingRentItemDto].
extension PendingRentItemDtoPatterns on PendingRentItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PendingRentItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PendingRentItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PendingRentItemDto value)  $default,){
final _that = this;
switch (_that) {
case _PendingRentItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PendingRentItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _PendingRentItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int paymentId,  int bookingId,  int propertyId,  String tenantName,  String tenantPhone,  String roomNumber,  String bedNumber,  double dueAmount,  double paidAmount,  double totalRent,  DateTime? dueDate,  int daysOverdue,  String billingPeriod)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PendingRentItemDto() when $default != null:
return $default(_that.paymentId,_that.bookingId,_that.propertyId,_that.tenantName,_that.tenantPhone,_that.roomNumber,_that.bedNumber,_that.dueAmount,_that.paidAmount,_that.totalRent,_that.dueDate,_that.daysOverdue,_that.billingPeriod);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int paymentId,  int bookingId,  int propertyId,  String tenantName,  String tenantPhone,  String roomNumber,  String bedNumber,  double dueAmount,  double paidAmount,  double totalRent,  DateTime? dueDate,  int daysOverdue,  String billingPeriod)  $default,) {final _that = this;
switch (_that) {
case _PendingRentItemDto():
return $default(_that.paymentId,_that.bookingId,_that.propertyId,_that.tenantName,_that.tenantPhone,_that.roomNumber,_that.bedNumber,_that.dueAmount,_that.paidAmount,_that.totalRent,_that.dueDate,_that.daysOverdue,_that.billingPeriod);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int paymentId,  int bookingId,  int propertyId,  String tenantName,  String tenantPhone,  String roomNumber,  String bedNumber,  double dueAmount,  double paidAmount,  double totalRent,  DateTime? dueDate,  int daysOverdue,  String billingPeriod)?  $default,) {final _that = this;
switch (_that) {
case _PendingRentItemDto() when $default != null:
return $default(_that.paymentId,_that.bookingId,_that.propertyId,_that.tenantName,_that.tenantPhone,_that.roomNumber,_that.bedNumber,_that.dueAmount,_that.paidAmount,_that.totalRent,_that.dueDate,_that.daysOverdue,_that.billingPeriod);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PendingRentItemDto extends PendingRentItemDto {
  const _PendingRentItemDto({this.paymentId = 0, this.bookingId = 0, this.propertyId = 0, required this.tenantName, this.tenantPhone = '', this.roomNumber = '', this.bedNumber = '', this.dueAmount = 0.0, this.paidAmount = 0.0, this.totalRent = 0.0, this.dueDate, this.daysOverdue = 0, this.billingPeriod = ''}): super._();
  factory _PendingRentItemDto.fromJson(Map<String, dynamic> json) => _$PendingRentItemDtoFromJson(json);

@override@JsonKey() final  int paymentId;
@override@JsonKey() final  int bookingId;
@override@JsonKey() final  int propertyId;
@override final  String tenantName;
@override@JsonKey() final  String tenantPhone;
@override@JsonKey() final  String roomNumber;
@override@JsonKey() final  String bedNumber;
@override@JsonKey() final  double dueAmount;
@override@JsonKey() final  double paidAmount;
@override@JsonKey() final  double totalRent;
@override final  DateTime? dueDate;
@override@JsonKey() final  int daysOverdue;
@override@JsonKey() final  String billingPeriod;

/// Create a copy of PendingRentItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PendingRentItemDtoCopyWith<_PendingRentItemDto> get copyWith => __$PendingRentItemDtoCopyWithImpl<_PendingRentItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PendingRentItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PendingRentItemDto&&(identical(other.paymentId, paymentId) || other.paymentId == paymentId)&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.tenantName, tenantName) || other.tenantName == tenantName)&&(identical(other.tenantPhone, tenantPhone) || other.tenantPhone == tenantPhone)&&(identical(other.roomNumber, roomNumber) || other.roomNumber == roomNumber)&&(identical(other.bedNumber, bedNumber) || other.bedNumber == bedNumber)&&(identical(other.dueAmount, dueAmount) || other.dueAmount == dueAmount)&&(identical(other.paidAmount, paidAmount) || other.paidAmount == paidAmount)&&(identical(other.totalRent, totalRent) || other.totalRent == totalRent)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.daysOverdue, daysOverdue) || other.daysOverdue == daysOverdue)&&(identical(other.billingPeriod, billingPeriod) || other.billingPeriod == billingPeriod));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,paymentId,bookingId,propertyId,tenantName,tenantPhone,roomNumber,bedNumber,dueAmount,paidAmount,totalRent,dueDate,daysOverdue,billingPeriod);

@override
String toString() {
  return 'PendingRentItemDto(paymentId: $paymentId, bookingId: $bookingId, propertyId: $propertyId, tenantName: $tenantName, tenantPhone: $tenantPhone, roomNumber: $roomNumber, bedNumber: $bedNumber, dueAmount: $dueAmount, paidAmount: $paidAmount, totalRent: $totalRent, dueDate: $dueDate, daysOverdue: $daysOverdue, billingPeriod: $billingPeriod)';
}


}

/// @nodoc
abstract mixin class _$PendingRentItemDtoCopyWith<$Res> implements $PendingRentItemDtoCopyWith<$Res> {
  factory _$PendingRentItemDtoCopyWith(_PendingRentItemDto value, $Res Function(_PendingRentItemDto) _then) = __$PendingRentItemDtoCopyWithImpl;
@override @useResult
$Res call({
 int paymentId, int bookingId, int propertyId, String tenantName, String tenantPhone, String roomNumber, String bedNumber, double dueAmount, double paidAmount, double totalRent, DateTime? dueDate, int daysOverdue, String billingPeriod
});




}
/// @nodoc
class __$PendingRentItemDtoCopyWithImpl<$Res>
    implements _$PendingRentItemDtoCopyWith<$Res> {
  __$PendingRentItemDtoCopyWithImpl(this._self, this._then);

  final _PendingRentItemDto _self;
  final $Res Function(_PendingRentItemDto) _then;

/// Create a copy of PendingRentItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? paymentId = null,Object? bookingId = null,Object? propertyId = null,Object? tenantName = null,Object? tenantPhone = null,Object? roomNumber = null,Object? bedNumber = null,Object? dueAmount = null,Object? paidAmount = null,Object? totalRent = null,Object? dueDate = freezed,Object? daysOverdue = null,Object? billingPeriod = null,}) {
  return _then(_PendingRentItemDto(
paymentId: null == paymentId ? _self.paymentId : paymentId // ignore: cast_nullable_to_non_nullable
as int,bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as int,propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as int,tenantName: null == tenantName ? _self.tenantName : tenantName // ignore: cast_nullable_to_non_nullable
as String,tenantPhone: null == tenantPhone ? _self.tenantPhone : tenantPhone // ignore: cast_nullable_to_non_nullable
as String,roomNumber: null == roomNumber ? _self.roomNumber : roomNumber // ignore: cast_nullable_to_non_nullable
as String,bedNumber: null == bedNumber ? _self.bedNumber : bedNumber // ignore: cast_nullable_to_non_nullable
as String,dueAmount: null == dueAmount ? _self.dueAmount : dueAmount // ignore: cast_nullable_to_non_nullable
as double,paidAmount: null == paidAmount ? _self.paidAmount : paidAmount // ignore: cast_nullable_to_non_nullable
as double,totalRent: null == totalRent ? _self.totalRent : totalRent // ignore: cast_nullable_to_non_nullable
as double,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,daysOverdue: null == daysOverdue ? _self.daysOverdue : daysOverdue // ignore: cast_nullable_to_non_nullable
as int,billingPeriod: null == billingPeriod ? _self.billingPeriod : billingPeriod // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ReversePaymentResultDto {

 bool get success; int get reversalPaymentId; int get originalPaymentId; int get propertyId; double get reversedAmount; String get reason; String get referenceNo;
/// Create a copy of ReversePaymentResultDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReversePaymentResultDtoCopyWith<ReversePaymentResultDto> get copyWith => _$ReversePaymentResultDtoCopyWithImpl<ReversePaymentResultDto>(this as ReversePaymentResultDto, _$identity);

  /// Serializes this ReversePaymentResultDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReversePaymentResultDto&&(identical(other.success, success) || other.success == success)&&(identical(other.reversalPaymentId, reversalPaymentId) || other.reversalPaymentId == reversalPaymentId)&&(identical(other.originalPaymentId, originalPaymentId) || other.originalPaymentId == originalPaymentId)&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.reversedAmount, reversedAmount) || other.reversedAmount == reversedAmount)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.referenceNo, referenceNo) || other.referenceNo == referenceNo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,success,reversalPaymentId,originalPaymentId,propertyId,reversedAmount,reason,referenceNo);

@override
String toString() {
  return 'ReversePaymentResultDto(success: $success, reversalPaymentId: $reversalPaymentId, originalPaymentId: $originalPaymentId, propertyId: $propertyId, reversedAmount: $reversedAmount, reason: $reason, referenceNo: $referenceNo)';
}


}

/// @nodoc
abstract mixin class $ReversePaymentResultDtoCopyWith<$Res>  {
  factory $ReversePaymentResultDtoCopyWith(ReversePaymentResultDto value, $Res Function(ReversePaymentResultDto) _then) = _$ReversePaymentResultDtoCopyWithImpl;
@useResult
$Res call({
 bool success, int reversalPaymentId, int originalPaymentId, int propertyId, double reversedAmount, String reason, String referenceNo
});




}
/// @nodoc
class _$ReversePaymentResultDtoCopyWithImpl<$Res>
    implements $ReversePaymentResultDtoCopyWith<$Res> {
  _$ReversePaymentResultDtoCopyWithImpl(this._self, this._then);

  final ReversePaymentResultDto _self;
  final $Res Function(ReversePaymentResultDto) _then;

/// Create a copy of ReversePaymentResultDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? success = null,Object? reversalPaymentId = null,Object? originalPaymentId = null,Object? propertyId = null,Object? reversedAmount = null,Object? reason = null,Object? referenceNo = null,}) {
  return _then(_self.copyWith(
success: null == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool,reversalPaymentId: null == reversalPaymentId ? _self.reversalPaymentId : reversalPaymentId // ignore: cast_nullable_to_non_nullable
as int,originalPaymentId: null == originalPaymentId ? _self.originalPaymentId : originalPaymentId // ignore: cast_nullable_to_non_nullable
as int,propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as int,reversedAmount: null == reversedAmount ? _self.reversedAmount : reversedAmount // ignore: cast_nullable_to_non_nullable
as double,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,referenceNo: null == referenceNo ? _self.referenceNo : referenceNo // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReversePaymentResultDto].
extension ReversePaymentResultDtoPatterns on ReversePaymentResultDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReversePaymentResultDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReversePaymentResultDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReversePaymentResultDto value)  $default,){
final _that = this;
switch (_that) {
case _ReversePaymentResultDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReversePaymentResultDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReversePaymentResultDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool success,  int reversalPaymentId,  int originalPaymentId,  int propertyId,  double reversedAmount,  String reason,  String referenceNo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReversePaymentResultDto() when $default != null:
return $default(_that.success,_that.reversalPaymentId,_that.originalPaymentId,_that.propertyId,_that.reversedAmount,_that.reason,_that.referenceNo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool success,  int reversalPaymentId,  int originalPaymentId,  int propertyId,  double reversedAmount,  String reason,  String referenceNo)  $default,) {final _that = this;
switch (_that) {
case _ReversePaymentResultDto():
return $default(_that.success,_that.reversalPaymentId,_that.originalPaymentId,_that.propertyId,_that.reversedAmount,_that.reason,_that.referenceNo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool success,  int reversalPaymentId,  int originalPaymentId,  int propertyId,  double reversedAmount,  String reason,  String referenceNo)?  $default,) {final _that = this;
switch (_that) {
case _ReversePaymentResultDto() when $default != null:
return $default(_that.success,_that.reversalPaymentId,_that.originalPaymentId,_that.propertyId,_that.reversedAmount,_that.reason,_that.referenceNo);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReversePaymentResultDto implements ReversePaymentResultDto {
  const _ReversePaymentResultDto({this.success = true, this.reversalPaymentId = 0, this.originalPaymentId = 0, this.propertyId = 0, this.reversedAmount = 0.0, this.reason = '', this.referenceNo = ''});
  factory _ReversePaymentResultDto.fromJson(Map<String, dynamic> json) => _$ReversePaymentResultDtoFromJson(json);

@override@JsonKey() final  bool success;
@override@JsonKey() final  int reversalPaymentId;
@override@JsonKey() final  int originalPaymentId;
@override@JsonKey() final  int propertyId;
@override@JsonKey() final  double reversedAmount;
@override@JsonKey() final  String reason;
@override@JsonKey() final  String referenceNo;

/// Create a copy of ReversePaymentResultDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReversePaymentResultDtoCopyWith<_ReversePaymentResultDto> get copyWith => __$ReversePaymentResultDtoCopyWithImpl<_ReversePaymentResultDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReversePaymentResultDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReversePaymentResultDto&&(identical(other.success, success) || other.success == success)&&(identical(other.reversalPaymentId, reversalPaymentId) || other.reversalPaymentId == reversalPaymentId)&&(identical(other.originalPaymentId, originalPaymentId) || other.originalPaymentId == originalPaymentId)&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.reversedAmount, reversedAmount) || other.reversedAmount == reversedAmount)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.referenceNo, referenceNo) || other.referenceNo == referenceNo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,success,reversalPaymentId,originalPaymentId,propertyId,reversedAmount,reason,referenceNo);

@override
String toString() {
  return 'ReversePaymentResultDto(success: $success, reversalPaymentId: $reversalPaymentId, originalPaymentId: $originalPaymentId, propertyId: $propertyId, reversedAmount: $reversedAmount, reason: $reason, referenceNo: $referenceNo)';
}


}

/// @nodoc
abstract mixin class _$ReversePaymentResultDtoCopyWith<$Res> implements $ReversePaymentResultDtoCopyWith<$Res> {
  factory _$ReversePaymentResultDtoCopyWith(_ReversePaymentResultDto value, $Res Function(_ReversePaymentResultDto) _then) = __$ReversePaymentResultDtoCopyWithImpl;
@override @useResult
$Res call({
 bool success, int reversalPaymentId, int originalPaymentId, int propertyId, double reversedAmount, String reason, String referenceNo
});




}
/// @nodoc
class __$ReversePaymentResultDtoCopyWithImpl<$Res>
    implements _$ReversePaymentResultDtoCopyWith<$Res> {
  __$ReversePaymentResultDtoCopyWithImpl(this._self, this._then);

  final _ReversePaymentResultDto _self;
  final $Res Function(_ReversePaymentResultDto) _then;

/// Create a copy of ReversePaymentResultDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? success = null,Object? reversalPaymentId = null,Object? originalPaymentId = null,Object? propertyId = null,Object? reversedAmount = null,Object? reason = null,Object? referenceNo = null,}) {
  return _then(_ReversePaymentResultDto(
success: null == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool,reversalPaymentId: null == reversalPaymentId ? _self.reversalPaymentId : reversalPaymentId // ignore: cast_nullable_to_non_nullable
as int,originalPaymentId: null == originalPaymentId ? _self.originalPaymentId : originalPaymentId // ignore: cast_nullable_to_non_nullable
as int,propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as int,reversedAmount: null == reversedAmount ? _self.reversedAmount : reversedAmount // ignore: cast_nullable_to_non_nullable
as double,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,referenceNo: null == referenceNo ? _self.referenceNo : referenceNo // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
