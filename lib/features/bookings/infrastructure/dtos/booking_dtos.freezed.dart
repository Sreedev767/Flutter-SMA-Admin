// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'booking_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BookingItemDto {

 int get bookingId; String get bookingCode; int get propertyId; int? get roomId; String get roomNumber; int? get bedId; String get bedNumber; String get floorName; String get tenantName; String get tenantPhone; String? get tenantEmail; String? get emergencyContact; String? get maskedAadhaar; String? get kycPublicId; String get kycDocumentType; String get checkInDate; String get checkOutDate; double get monthlyRent; double get securityDeposit; double get advancePaid; double get pendingDues; double get totalAmount; BookingStatus get status; String get paymentStatus; String get depositStatus; String? get sessionId; String? get qrLink; String? get notes;
/// Create a copy of BookingItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingItemDtoCopyWith<BookingItemDto> get copyWith => _$BookingItemDtoCopyWithImpl<BookingItemDto>(this as BookingItemDto, _$identity);

  /// Serializes this BookingItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingItemDto&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.bookingCode, bookingCode) || other.bookingCode == bookingCode)&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.roomNumber, roomNumber) || other.roomNumber == roomNumber)&&(identical(other.bedId, bedId) || other.bedId == bedId)&&(identical(other.bedNumber, bedNumber) || other.bedNumber == bedNumber)&&(identical(other.floorName, floorName) || other.floorName == floorName)&&(identical(other.tenantName, tenantName) || other.tenantName == tenantName)&&(identical(other.tenantPhone, tenantPhone) || other.tenantPhone == tenantPhone)&&(identical(other.tenantEmail, tenantEmail) || other.tenantEmail == tenantEmail)&&(identical(other.emergencyContact, emergencyContact) || other.emergencyContact == emergencyContact)&&(identical(other.maskedAadhaar, maskedAadhaar) || other.maskedAadhaar == maskedAadhaar)&&(identical(other.kycPublicId, kycPublicId) || other.kycPublicId == kycPublicId)&&(identical(other.kycDocumentType, kycDocumentType) || other.kycDocumentType == kycDocumentType)&&(identical(other.checkInDate, checkInDate) || other.checkInDate == checkInDate)&&(identical(other.checkOutDate, checkOutDate) || other.checkOutDate == checkOutDate)&&(identical(other.monthlyRent, monthlyRent) || other.monthlyRent == monthlyRent)&&(identical(other.securityDeposit, securityDeposit) || other.securityDeposit == securityDeposit)&&(identical(other.advancePaid, advancePaid) || other.advancePaid == advancePaid)&&(identical(other.pendingDues, pendingDues) || other.pendingDues == pendingDues)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.status, status) || other.status == status)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&(identical(other.depositStatus, depositStatus) || other.depositStatus == depositStatus)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.qrLink, qrLink) || other.qrLink == qrLink)&&(identical(other.notes, notes) || other.notes == notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,bookingId,bookingCode,propertyId,roomId,roomNumber,bedId,bedNumber,floorName,tenantName,tenantPhone,tenantEmail,emergencyContact,maskedAadhaar,kycPublicId,kycDocumentType,checkInDate,checkOutDate,monthlyRent,securityDeposit,advancePaid,pendingDues,totalAmount,status,paymentStatus,depositStatus,sessionId,qrLink,notes]);

@override
String toString() {
  return 'BookingItemDto(bookingId: $bookingId, bookingCode: $bookingCode, propertyId: $propertyId, roomId: $roomId, roomNumber: $roomNumber, bedId: $bedId, bedNumber: $bedNumber, floorName: $floorName, tenantName: $tenantName, tenantPhone: $tenantPhone, tenantEmail: $tenantEmail, emergencyContact: $emergencyContact, maskedAadhaar: $maskedAadhaar, kycPublicId: $kycPublicId, kycDocumentType: $kycDocumentType, checkInDate: $checkInDate, checkOutDate: $checkOutDate, monthlyRent: $monthlyRent, securityDeposit: $securityDeposit, advancePaid: $advancePaid, pendingDues: $pendingDues, totalAmount: $totalAmount, status: $status, paymentStatus: $paymentStatus, depositStatus: $depositStatus, sessionId: $sessionId, qrLink: $qrLink, notes: $notes)';
}


}

/// @nodoc
abstract mixin class $BookingItemDtoCopyWith<$Res>  {
  factory $BookingItemDtoCopyWith(BookingItemDto value, $Res Function(BookingItemDto) _then) = _$BookingItemDtoCopyWithImpl;
@useResult
$Res call({
 int bookingId, String bookingCode, int propertyId, int? roomId, String roomNumber, int? bedId, String bedNumber, String floorName, String tenantName, String tenantPhone, String? tenantEmail, String? emergencyContact, String? maskedAadhaar, String? kycPublicId, String kycDocumentType, String checkInDate, String checkOutDate, double monthlyRent, double securityDeposit, double advancePaid, double pendingDues, double totalAmount, BookingStatus status, String paymentStatus, String depositStatus, String? sessionId, String? qrLink, String? notes
});




}
/// @nodoc
class _$BookingItemDtoCopyWithImpl<$Res>
    implements $BookingItemDtoCopyWith<$Res> {
  _$BookingItemDtoCopyWithImpl(this._self, this._then);

  final BookingItemDto _self;
  final $Res Function(BookingItemDto) _then;

/// Create a copy of BookingItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bookingId = null,Object? bookingCode = null,Object? propertyId = null,Object? roomId = freezed,Object? roomNumber = null,Object? bedId = freezed,Object? bedNumber = null,Object? floorName = null,Object? tenantName = null,Object? tenantPhone = null,Object? tenantEmail = freezed,Object? emergencyContact = freezed,Object? maskedAadhaar = freezed,Object? kycPublicId = freezed,Object? kycDocumentType = null,Object? checkInDate = null,Object? checkOutDate = null,Object? monthlyRent = null,Object? securityDeposit = null,Object? advancePaid = null,Object? pendingDues = null,Object? totalAmount = null,Object? status = null,Object? paymentStatus = null,Object? depositStatus = null,Object? sessionId = freezed,Object? qrLink = freezed,Object? notes = freezed,}) {
  return _then(_self.copyWith(
bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as int,bookingCode: null == bookingCode ? _self.bookingCode : bookingCode // ignore: cast_nullable_to_non_nullable
as String,propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as int,roomId: freezed == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as int?,roomNumber: null == roomNumber ? _self.roomNumber : roomNumber // ignore: cast_nullable_to_non_nullable
as String,bedId: freezed == bedId ? _self.bedId : bedId // ignore: cast_nullable_to_non_nullable
as int?,bedNumber: null == bedNumber ? _self.bedNumber : bedNumber // ignore: cast_nullable_to_non_nullable
as String,floorName: null == floorName ? _self.floorName : floorName // ignore: cast_nullable_to_non_nullable
as String,tenantName: null == tenantName ? _self.tenantName : tenantName // ignore: cast_nullable_to_non_nullable
as String,tenantPhone: null == tenantPhone ? _self.tenantPhone : tenantPhone // ignore: cast_nullable_to_non_nullable
as String,tenantEmail: freezed == tenantEmail ? _self.tenantEmail : tenantEmail // ignore: cast_nullable_to_non_nullable
as String?,emergencyContact: freezed == emergencyContact ? _self.emergencyContact : emergencyContact // ignore: cast_nullable_to_non_nullable
as String?,maskedAadhaar: freezed == maskedAadhaar ? _self.maskedAadhaar : maskedAadhaar // ignore: cast_nullable_to_non_nullable
as String?,kycPublicId: freezed == kycPublicId ? _self.kycPublicId : kycPublicId // ignore: cast_nullable_to_non_nullable
as String?,kycDocumentType: null == kycDocumentType ? _self.kycDocumentType : kycDocumentType // ignore: cast_nullable_to_non_nullable
as String,checkInDate: null == checkInDate ? _self.checkInDate : checkInDate // ignore: cast_nullable_to_non_nullable
as String,checkOutDate: null == checkOutDate ? _self.checkOutDate : checkOutDate // ignore: cast_nullable_to_non_nullable
as String,monthlyRent: null == monthlyRent ? _self.monthlyRent : monthlyRent // ignore: cast_nullable_to_non_nullable
as double,securityDeposit: null == securityDeposit ? _self.securityDeposit : securityDeposit // ignore: cast_nullable_to_non_nullable
as double,advancePaid: null == advancePaid ? _self.advancePaid : advancePaid // ignore: cast_nullable_to_non_nullable
as double,pendingDues: null == pendingDues ? _self.pendingDues : pendingDues // ignore: cast_nullable_to_non_nullable
as double,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as double,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BookingStatus,paymentStatus: null == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as String,depositStatus: null == depositStatus ? _self.depositStatus : depositStatus // ignore: cast_nullable_to_non_nullable
as String,sessionId: freezed == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String?,qrLink: freezed == qrLink ? _self.qrLink : qrLink // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BookingItemDto].
extension BookingItemDtoPatterns on BookingItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookingItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookingItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookingItemDto value)  $default,){
final _that = this;
switch (_that) {
case _BookingItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookingItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _BookingItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int bookingId,  String bookingCode,  int propertyId,  int? roomId,  String roomNumber,  int? bedId,  String bedNumber,  String floorName,  String tenantName,  String tenantPhone,  String? tenantEmail,  String? emergencyContact,  String? maskedAadhaar,  String? kycPublicId,  String kycDocumentType,  String checkInDate,  String checkOutDate,  double monthlyRent,  double securityDeposit,  double advancePaid,  double pendingDues,  double totalAmount,  BookingStatus status,  String paymentStatus,  String depositStatus,  String? sessionId,  String? qrLink,  String? notes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookingItemDto() when $default != null:
return $default(_that.bookingId,_that.bookingCode,_that.propertyId,_that.roomId,_that.roomNumber,_that.bedId,_that.bedNumber,_that.floorName,_that.tenantName,_that.tenantPhone,_that.tenantEmail,_that.emergencyContact,_that.maskedAadhaar,_that.kycPublicId,_that.kycDocumentType,_that.checkInDate,_that.checkOutDate,_that.monthlyRent,_that.securityDeposit,_that.advancePaid,_that.pendingDues,_that.totalAmount,_that.status,_that.paymentStatus,_that.depositStatus,_that.sessionId,_that.qrLink,_that.notes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int bookingId,  String bookingCode,  int propertyId,  int? roomId,  String roomNumber,  int? bedId,  String bedNumber,  String floorName,  String tenantName,  String tenantPhone,  String? tenantEmail,  String? emergencyContact,  String? maskedAadhaar,  String? kycPublicId,  String kycDocumentType,  String checkInDate,  String checkOutDate,  double monthlyRent,  double securityDeposit,  double advancePaid,  double pendingDues,  double totalAmount,  BookingStatus status,  String paymentStatus,  String depositStatus,  String? sessionId,  String? qrLink,  String? notes)  $default,) {final _that = this;
switch (_that) {
case _BookingItemDto():
return $default(_that.bookingId,_that.bookingCode,_that.propertyId,_that.roomId,_that.roomNumber,_that.bedId,_that.bedNumber,_that.floorName,_that.tenantName,_that.tenantPhone,_that.tenantEmail,_that.emergencyContact,_that.maskedAadhaar,_that.kycPublicId,_that.kycDocumentType,_that.checkInDate,_that.checkOutDate,_that.monthlyRent,_that.securityDeposit,_that.advancePaid,_that.pendingDues,_that.totalAmount,_that.status,_that.paymentStatus,_that.depositStatus,_that.sessionId,_that.qrLink,_that.notes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int bookingId,  String bookingCode,  int propertyId,  int? roomId,  String roomNumber,  int? bedId,  String bedNumber,  String floorName,  String tenantName,  String tenantPhone,  String? tenantEmail,  String? emergencyContact,  String? maskedAadhaar,  String? kycPublicId,  String kycDocumentType,  String checkInDate,  String checkOutDate,  double monthlyRent,  double securityDeposit,  double advancePaid,  double pendingDues,  double totalAmount,  BookingStatus status,  String paymentStatus,  String depositStatus,  String? sessionId,  String? qrLink,  String? notes)?  $default,) {final _that = this;
switch (_that) {
case _BookingItemDto() when $default != null:
return $default(_that.bookingId,_that.bookingCode,_that.propertyId,_that.roomId,_that.roomNumber,_that.bedId,_that.bedNumber,_that.floorName,_that.tenantName,_that.tenantPhone,_that.tenantEmail,_that.emergencyContact,_that.maskedAadhaar,_that.kycPublicId,_that.kycDocumentType,_that.checkInDate,_that.checkOutDate,_that.monthlyRent,_that.securityDeposit,_that.advancePaid,_that.pendingDues,_that.totalAmount,_that.status,_that.paymentStatus,_that.depositStatus,_that.sessionId,_that.qrLink,_that.notes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BookingItemDto extends BookingItemDto {
  const _BookingItemDto({required this.bookingId, this.bookingCode = '', this.propertyId = 0, this.roomId, this.roomNumber = '', this.bedId, this.bedNumber = '', this.floorName = '', required this.tenantName, this.tenantPhone = '', this.tenantEmail, this.emergencyContact, this.maskedAadhaar, this.kycPublicId, this.kycDocumentType = 'Aadhaar', this.checkInDate = '', this.checkOutDate = '', this.monthlyRent = 0.0, this.securityDeposit = 0.0, this.advancePaid = 0.0, this.pendingDues = 0.0, this.totalAmount = 0.0, this.status = BookingStatus.upcoming, this.paymentStatus = 'Pending', this.depositStatus = 'Held', this.sessionId, this.qrLink, this.notes}): super._();
  factory _BookingItemDto.fromJson(Map<String, dynamic> json) => _$BookingItemDtoFromJson(json);

@override final  int bookingId;
@override@JsonKey() final  String bookingCode;
@override@JsonKey() final  int propertyId;
@override final  int? roomId;
@override@JsonKey() final  String roomNumber;
@override final  int? bedId;
@override@JsonKey() final  String bedNumber;
@override@JsonKey() final  String floorName;
@override final  String tenantName;
@override@JsonKey() final  String tenantPhone;
@override final  String? tenantEmail;
@override final  String? emergencyContact;
@override final  String? maskedAadhaar;
@override final  String? kycPublicId;
@override@JsonKey() final  String kycDocumentType;
@override@JsonKey() final  String checkInDate;
@override@JsonKey() final  String checkOutDate;
@override@JsonKey() final  double monthlyRent;
@override@JsonKey() final  double securityDeposit;
@override@JsonKey() final  double advancePaid;
@override@JsonKey() final  double pendingDues;
@override@JsonKey() final  double totalAmount;
@override@JsonKey() final  BookingStatus status;
@override@JsonKey() final  String paymentStatus;
@override@JsonKey() final  String depositStatus;
@override final  String? sessionId;
@override final  String? qrLink;
@override final  String? notes;

/// Create a copy of BookingItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookingItemDtoCopyWith<_BookingItemDto> get copyWith => __$BookingItemDtoCopyWithImpl<_BookingItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookingItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookingItemDto&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.bookingCode, bookingCode) || other.bookingCode == bookingCode)&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.roomId, roomId) || other.roomId == roomId)&&(identical(other.roomNumber, roomNumber) || other.roomNumber == roomNumber)&&(identical(other.bedId, bedId) || other.bedId == bedId)&&(identical(other.bedNumber, bedNumber) || other.bedNumber == bedNumber)&&(identical(other.floorName, floorName) || other.floorName == floorName)&&(identical(other.tenantName, tenantName) || other.tenantName == tenantName)&&(identical(other.tenantPhone, tenantPhone) || other.tenantPhone == tenantPhone)&&(identical(other.tenantEmail, tenantEmail) || other.tenantEmail == tenantEmail)&&(identical(other.emergencyContact, emergencyContact) || other.emergencyContact == emergencyContact)&&(identical(other.maskedAadhaar, maskedAadhaar) || other.maskedAadhaar == maskedAadhaar)&&(identical(other.kycPublicId, kycPublicId) || other.kycPublicId == kycPublicId)&&(identical(other.kycDocumentType, kycDocumentType) || other.kycDocumentType == kycDocumentType)&&(identical(other.checkInDate, checkInDate) || other.checkInDate == checkInDate)&&(identical(other.checkOutDate, checkOutDate) || other.checkOutDate == checkOutDate)&&(identical(other.monthlyRent, monthlyRent) || other.monthlyRent == monthlyRent)&&(identical(other.securityDeposit, securityDeposit) || other.securityDeposit == securityDeposit)&&(identical(other.advancePaid, advancePaid) || other.advancePaid == advancePaid)&&(identical(other.pendingDues, pendingDues) || other.pendingDues == pendingDues)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.status, status) || other.status == status)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&(identical(other.depositStatus, depositStatus) || other.depositStatus == depositStatus)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.qrLink, qrLink) || other.qrLink == qrLink)&&(identical(other.notes, notes) || other.notes == notes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,bookingId,bookingCode,propertyId,roomId,roomNumber,bedId,bedNumber,floorName,tenantName,tenantPhone,tenantEmail,emergencyContact,maskedAadhaar,kycPublicId,kycDocumentType,checkInDate,checkOutDate,monthlyRent,securityDeposit,advancePaid,pendingDues,totalAmount,status,paymentStatus,depositStatus,sessionId,qrLink,notes]);

@override
String toString() {
  return 'BookingItemDto(bookingId: $bookingId, bookingCode: $bookingCode, propertyId: $propertyId, roomId: $roomId, roomNumber: $roomNumber, bedId: $bedId, bedNumber: $bedNumber, floorName: $floorName, tenantName: $tenantName, tenantPhone: $tenantPhone, tenantEmail: $tenantEmail, emergencyContact: $emergencyContact, maskedAadhaar: $maskedAadhaar, kycPublicId: $kycPublicId, kycDocumentType: $kycDocumentType, checkInDate: $checkInDate, checkOutDate: $checkOutDate, monthlyRent: $monthlyRent, securityDeposit: $securityDeposit, advancePaid: $advancePaid, pendingDues: $pendingDues, totalAmount: $totalAmount, status: $status, paymentStatus: $paymentStatus, depositStatus: $depositStatus, sessionId: $sessionId, qrLink: $qrLink, notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$BookingItemDtoCopyWith<$Res> implements $BookingItemDtoCopyWith<$Res> {
  factory _$BookingItemDtoCopyWith(_BookingItemDto value, $Res Function(_BookingItemDto) _then) = __$BookingItemDtoCopyWithImpl;
@override @useResult
$Res call({
 int bookingId, String bookingCode, int propertyId, int? roomId, String roomNumber, int? bedId, String bedNumber, String floorName, String tenantName, String tenantPhone, String? tenantEmail, String? emergencyContact, String? maskedAadhaar, String? kycPublicId, String kycDocumentType, String checkInDate, String checkOutDate, double monthlyRent, double securityDeposit, double advancePaid, double pendingDues, double totalAmount, BookingStatus status, String paymentStatus, String depositStatus, String? sessionId, String? qrLink, String? notes
});




}
/// @nodoc
class __$BookingItemDtoCopyWithImpl<$Res>
    implements _$BookingItemDtoCopyWith<$Res> {
  __$BookingItemDtoCopyWithImpl(this._self, this._then);

  final _BookingItemDto _self;
  final $Res Function(_BookingItemDto) _then;

/// Create a copy of BookingItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bookingId = null,Object? bookingCode = null,Object? propertyId = null,Object? roomId = freezed,Object? roomNumber = null,Object? bedId = freezed,Object? bedNumber = null,Object? floorName = null,Object? tenantName = null,Object? tenantPhone = null,Object? tenantEmail = freezed,Object? emergencyContact = freezed,Object? maskedAadhaar = freezed,Object? kycPublicId = freezed,Object? kycDocumentType = null,Object? checkInDate = null,Object? checkOutDate = null,Object? monthlyRent = null,Object? securityDeposit = null,Object? advancePaid = null,Object? pendingDues = null,Object? totalAmount = null,Object? status = null,Object? paymentStatus = null,Object? depositStatus = null,Object? sessionId = freezed,Object? qrLink = freezed,Object? notes = freezed,}) {
  return _then(_BookingItemDto(
bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as int,bookingCode: null == bookingCode ? _self.bookingCode : bookingCode // ignore: cast_nullable_to_non_nullable
as String,propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as int,roomId: freezed == roomId ? _self.roomId : roomId // ignore: cast_nullable_to_non_nullable
as int?,roomNumber: null == roomNumber ? _self.roomNumber : roomNumber // ignore: cast_nullable_to_non_nullable
as String,bedId: freezed == bedId ? _self.bedId : bedId // ignore: cast_nullable_to_non_nullable
as int?,bedNumber: null == bedNumber ? _self.bedNumber : bedNumber // ignore: cast_nullable_to_non_nullable
as String,floorName: null == floorName ? _self.floorName : floorName // ignore: cast_nullable_to_non_nullable
as String,tenantName: null == tenantName ? _self.tenantName : tenantName // ignore: cast_nullable_to_non_nullable
as String,tenantPhone: null == tenantPhone ? _self.tenantPhone : tenantPhone // ignore: cast_nullable_to_non_nullable
as String,tenantEmail: freezed == tenantEmail ? _self.tenantEmail : tenantEmail // ignore: cast_nullable_to_non_nullable
as String?,emergencyContact: freezed == emergencyContact ? _self.emergencyContact : emergencyContact // ignore: cast_nullable_to_non_nullable
as String?,maskedAadhaar: freezed == maskedAadhaar ? _self.maskedAadhaar : maskedAadhaar // ignore: cast_nullable_to_non_nullable
as String?,kycPublicId: freezed == kycPublicId ? _self.kycPublicId : kycPublicId // ignore: cast_nullable_to_non_nullable
as String?,kycDocumentType: null == kycDocumentType ? _self.kycDocumentType : kycDocumentType // ignore: cast_nullable_to_non_nullable
as String,checkInDate: null == checkInDate ? _self.checkInDate : checkInDate // ignore: cast_nullable_to_non_nullable
as String,checkOutDate: null == checkOutDate ? _self.checkOutDate : checkOutDate // ignore: cast_nullable_to_non_nullable
as String,monthlyRent: null == monthlyRent ? _self.monthlyRent : monthlyRent // ignore: cast_nullable_to_non_nullable
as double,securityDeposit: null == securityDeposit ? _self.securityDeposit : securityDeposit // ignore: cast_nullable_to_non_nullable
as double,advancePaid: null == advancePaid ? _self.advancePaid : advancePaid // ignore: cast_nullable_to_non_nullable
as double,pendingDues: null == pendingDues ? _self.pendingDues : pendingDues // ignore: cast_nullable_to_non_nullable
as double,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as double,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BookingStatus,paymentStatus: null == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as String,depositStatus: null == depositStatus ? _self.depositStatus : depositStatus // ignore: cast_nullable_to_non_nullable
as String,sessionId: freezed == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String?,qrLink: freezed == qrLink ? _self.qrLink : qrLink // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$BookingCreateResultDto {

 int get bookingId; String get bookingStatus; String? get qrCode; String? get qrLink; String? get sessionId; String? get message;
/// Create a copy of BookingCreateResultDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingCreateResultDtoCopyWith<BookingCreateResultDto> get copyWith => _$BookingCreateResultDtoCopyWithImpl<BookingCreateResultDto>(this as BookingCreateResultDto, _$identity);

  /// Serializes this BookingCreateResultDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingCreateResultDto&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.bookingStatus, bookingStatus) || other.bookingStatus == bookingStatus)&&(identical(other.qrCode, qrCode) || other.qrCode == qrCode)&&(identical(other.qrLink, qrLink) || other.qrLink == qrLink)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bookingId,bookingStatus,qrCode,qrLink,sessionId,message);

@override
String toString() {
  return 'BookingCreateResultDto(bookingId: $bookingId, bookingStatus: $bookingStatus, qrCode: $qrCode, qrLink: $qrLink, sessionId: $sessionId, message: $message)';
}


}

/// @nodoc
abstract mixin class $BookingCreateResultDtoCopyWith<$Res>  {
  factory $BookingCreateResultDtoCopyWith(BookingCreateResultDto value, $Res Function(BookingCreateResultDto) _then) = _$BookingCreateResultDtoCopyWithImpl;
@useResult
$Res call({
 int bookingId, String bookingStatus, String? qrCode, String? qrLink, String? sessionId, String? message
});




}
/// @nodoc
class _$BookingCreateResultDtoCopyWithImpl<$Res>
    implements $BookingCreateResultDtoCopyWith<$Res> {
  _$BookingCreateResultDtoCopyWithImpl(this._self, this._then);

  final BookingCreateResultDto _self;
  final $Res Function(BookingCreateResultDto) _then;

/// Create a copy of BookingCreateResultDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bookingId = null,Object? bookingStatus = null,Object? qrCode = freezed,Object? qrLink = freezed,Object? sessionId = freezed,Object? message = freezed,}) {
  return _then(_self.copyWith(
bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as int,bookingStatus: null == bookingStatus ? _self.bookingStatus : bookingStatus // ignore: cast_nullable_to_non_nullable
as String,qrCode: freezed == qrCode ? _self.qrCode : qrCode // ignore: cast_nullable_to_non_nullable
as String?,qrLink: freezed == qrLink ? _self.qrLink : qrLink // ignore: cast_nullable_to_non_nullable
as String?,sessionId: freezed == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BookingCreateResultDto].
extension BookingCreateResultDtoPatterns on BookingCreateResultDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookingCreateResultDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookingCreateResultDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookingCreateResultDto value)  $default,){
final _that = this;
switch (_that) {
case _BookingCreateResultDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookingCreateResultDto value)?  $default,){
final _that = this;
switch (_that) {
case _BookingCreateResultDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int bookingId,  String bookingStatus,  String? qrCode,  String? qrLink,  String? sessionId,  String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookingCreateResultDto() when $default != null:
return $default(_that.bookingId,_that.bookingStatus,_that.qrCode,_that.qrLink,_that.sessionId,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int bookingId,  String bookingStatus,  String? qrCode,  String? qrLink,  String? sessionId,  String? message)  $default,) {final _that = this;
switch (_that) {
case _BookingCreateResultDto():
return $default(_that.bookingId,_that.bookingStatus,_that.qrCode,_that.qrLink,_that.sessionId,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int bookingId,  String bookingStatus,  String? qrCode,  String? qrLink,  String? sessionId,  String? message)?  $default,) {final _that = this;
switch (_that) {
case _BookingCreateResultDto() when $default != null:
return $default(_that.bookingId,_that.bookingStatus,_that.qrCode,_that.qrLink,_that.sessionId,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BookingCreateResultDto implements BookingCreateResultDto {
  const _BookingCreateResultDto({required this.bookingId, this.bookingStatus = 'Confirmed', this.qrCode, this.qrLink, this.sessionId, this.message});
  factory _BookingCreateResultDto.fromJson(Map<String, dynamic> json) => _$BookingCreateResultDtoFromJson(json);

@override final  int bookingId;
@override@JsonKey() final  String bookingStatus;
@override final  String? qrCode;
@override final  String? qrLink;
@override final  String? sessionId;
@override final  String? message;

/// Create a copy of BookingCreateResultDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookingCreateResultDtoCopyWith<_BookingCreateResultDto> get copyWith => __$BookingCreateResultDtoCopyWithImpl<_BookingCreateResultDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookingCreateResultDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookingCreateResultDto&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.bookingStatus, bookingStatus) || other.bookingStatus == bookingStatus)&&(identical(other.qrCode, qrCode) || other.qrCode == qrCode)&&(identical(other.qrLink, qrLink) || other.qrLink == qrLink)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bookingId,bookingStatus,qrCode,qrLink,sessionId,message);

@override
String toString() {
  return 'BookingCreateResultDto(bookingId: $bookingId, bookingStatus: $bookingStatus, qrCode: $qrCode, qrLink: $qrLink, sessionId: $sessionId, message: $message)';
}


}

/// @nodoc
abstract mixin class _$BookingCreateResultDtoCopyWith<$Res> implements $BookingCreateResultDtoCopyWith<$Res> {
  factory _$BookingCreateResultDtoCopyWith(_BookingCreateResultDto value, $Res Function(_BookingCreateResultDto) _then) = __$BookingCreateResultDtoCopyWithImpl;
@override @useResult
$Res call({
 int bookingId, String bookingStatus, String? qrCode, String? qrLink, String? sessionId, String? message
});




}
/// @nodoc
class __$BookingCreateResultDtoCopyWithImpl<$Res>
    implements _$BookingCreateResultDtoCopyWith<$Res> {
  __$BookingCreateResultDtoCopyWithImpl(this._self, this._then);

  final _BookingCreateResultDto _self;
  final $Res Function(_BookingCreateResultDto) _then;

/// Create a copy of BookingCreateResultDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bookingId = null,Object? bookingStatus = null,Object? qrCode = freezed,Object? qrLink = freezed,Object? sessionId = freezed,Object? message = freezed,}) {
  return _then(_BookingCreateResultDto(
bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as int,bookingStatus: null == bookingStatus ? _self.bookingStatus : bookingStatus // ignore: cast_nullable_to_non_nullable
as String,qrCode: freezed == qrCode ? _self.qrCode : qrCode // ignore: cast_nullable_to_non_nullable
as String?,qrLink: freezed == qrLink ? _self.qrLink : qrLink // ignore: cast_nullable_to_non_nullable
as String?,sessionId: freezed == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$BookingBillLineDto {

 String get label; String get category; double get amount; String? get date;
/// Create a copy of BookingBillLineDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingBillLineDtoCopyWith<BookingBillLineDto> get copyWith => _$BookingBillLineDtoCopyWithImpl<BookingBillLineDto>(this as BookingBillLineDto, _$identity);

  /// Serializes this BookingBillLineDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingBillLineDto&&(identical(other.label, label) || other.label == label)&&(identical(other.category, category) || other.category == category)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.date, date) || other.date == date));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,label,category,amount,date);

@override
String toString() {
  return 'BookingBillLineDto(label: $label, category: $category, amount: $amount, date: $date)';
}


}

/// @nodoc
abstract mixin class $BookingBillLineDtoCopyWith<$Res>  {
  factory $BookingBillLineDtoCopyWith(BookingBillLineDto value, $Res Function(BookingBillLineDto) _then) = _$BookingBillLineDtoCopyWithImpl;
@useResult
$Res call({
 String label, String category, double amount, String? date
});




}
/// @nodoc
class _$BookingBillLineDtoCopyWithImpl<$Res>
    implements $BookingBillLineDtoCopyWith<$Res> {
  _$BookingBillLineDtoCopyWithImpl(this._self, this._then);

  final BookingBillLineDto _self;
  final $Res Function(BookingBillLineDto) _then;

/// Create a copy of BookingBillLineDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? category = null,Object? amount = null,Object? date = freezed,}) {
  return _then(_self.copyWith(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BookingBillLineDto].
extension BookingBillLineDtoPatterns on BookingBillLineDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookingBillLineDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookingBillLineDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookingBillLineDto value)  $default,){
final _that = this;
switch (_that) {
case _BookingBillLineDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookingBillLineDto value)?  $default,){
final _that = this;
switch (_that) {
case _BookingBillLineDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String label,  String category,  double amount,  String? date)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookingBillLineDto() when $default != null:
return $default(_that.label,_that.category,_that.amount,_that.date);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String label,  String category,  double amount,  String? date)  $default,) {final _that = this;
switch (_that) {
case _BookingBillLineDto():
return $default(_that.label,_that.category,_that.amount,_that.date);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String label,  String category,  double amount,  String? date)?  $default,) {final _that = this;
switch (_that) {
case _BookingBillLineDto() when $default != null:
return $default(_that.label,_that.category,_that.amount,_that.date);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BookingBillLineDto implements BookingBillLineDto {
  const _BookingBillLineDto({required this.label, this.category = 'Charge', this.amount = 0.0, this.date});
  factory _BookingBillLineDto.fromJson(Map<String, dynamic> json) => _$BookingBillLineDtoFromJson(json);

@override final  String label;
@override@JsonKey() final  String category;
@override@JsonKey() final  double amount;
@override final  String? date;

/// Create a copy of BookingBillLineDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookingBillLineDtoCopyWith<_BookingBillLineDto> get copyWith => __$BookingBillLineDtoCopyWithImpl<_BookingBillLineDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookingBillLineDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookingBillLineDto&&(identical(other.label, label) || other.label == label)&&(identical(other.category, category) || other.category == category)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.date, date) || other.date == date));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,label,category,amount,date);

@override
String toString() {
  return 'BookingBillLineDto(label: $label, category: $category, amount: $amount, date: $date)';
}


}

/// @nodoc
abstract mixin class _$BookingBillLineDtoCopyWith<$Res> implements $BookingBillLineDtoCopyWith<$Res> {
  factory _$BookingBillLineDtoCopyWith(_BookingBillLineDto value, $Res Function(_BookingBillLineDto) _then) = __$BookingBillLineDtoCopyWithImpl;
@override @useResult
$Res call({
 String label, String category, double amount, String? date
});




}
/// @nodoc
class __$BookingBillLineDtoCopyWithImpl<$Res>
    implements _$BookingBillLineDtoCopyWith<$Res> {
  __$BookingBillLineDtoCopyWithImpl(this._self, this._then);

  final _BookingBillLineDto _self;
  final $Res Function(_BookingBillLineDto) _then;

/// Create a copy of BookingBillLineDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? category = null,Object? amount = null,Object? date = freezed,}) {
  return _then(_BookingBillLineDto(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$BookingFullBillDto {

 int get bookingId; String get invoiceNumber; String get tenantName; String get roomNumber; String get bedNumber; double get subtotal; double get taxAmount; double get totalAmount; double get paidAmount; double get balanceDue; double get securityDeposit; List<BookingBillLineDto> get lineItems;
/// Create a copy of BookingFullBillDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingFullBillDtoCopyWith<BookingFullBillDto> get copyWith => _$BookingFullBillDtoCopyWithImpl<BookingFullBillDto>(this as BookingFullBillDto, _$identity);

  /// Serializes this BookingFullBillDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookingFullBillDto&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.invoiceNumber, invoiceNumber) || other.invoiceNumber == invoiceNumber)&&(identical(other.tenantName, tenantName) || other.tenantName == tenantName)&&(identical(other.roomNumber, roomNumber) || other.roomNumber == roomNumber)&&(identical(other.bedNumber, bedNumber) || other.bedNumber == bedNumber)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.taxAmount, taxAmount) || other.taxAmount == taxAmount)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.paidAmount, paidAmount) || other.paidAmount == paidAmount)&&(identical(other.balanceDue, balanceDue) || other.balanceDue == balanceDue)&&(identical(other.securityDeposit, securityDeposit) || other.securityDeposit == securityDeposit)&&const DeepCollectionEquality().equals(other.lineItems, lineItems));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bookingId,invoiceNumber,tenantName,roomNumber,bedNumber,subtotal,taxAmount,totalAmount,paidAmount,balanceDue,securityDeposit,const DeepCollectionEquality().hash(lineItems));

@override
String toString() {
  return 'BookingFullBillDto(bookingId: $bookingId, invoiceNumber: $invoiceNumber, tenantName: $tenantName, roomNumber: $roomNumber, bedNumber: $bedNumber, subtotal: $subtotal, taxAmount: $taxAmount, totalAmount: $totalAmount, paidAmount: $paidAmount, balanceDue: $balanceDue, securityDeposit: $securityDeposit, lineItems: $lineItems)';
}


}

/// @nodoc
abstract mixin class $BookingFullBillDtoCopyWith<$Res>  {
  factory $BookingFullBillDtoCopyWith(BookingFullBillDto value, $Res Function(BookingFullBillDto) _then) = _$BookingFullBillDtoCopyWithImpl;
@useResult
$Res call({
 int bookingId, String invoiceNumber, String tenantName, String roomNumber, String bedNumber, double subtotal, double taxAmount, double totalAmount, double paidAmount, double balanceDue, double securityDeposit, List<BookingBillLineDto> lineItems
});




}
/// @nodoc
class _$BookingFullBillDtoCopyWithImpl<$Res>
    implements $BookingFullBillDtoCopyWith<$Res> {
  _$BookingFullBillDtoCopyWithImpl(this._self, this._then);

  final BookingFullBillDto _self;
  final $Res Function(BookingFullBillDto) _then;

/// Create a copy of BookingFullBillDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bookingId = null,Object? invoiceNumber = null,Object? tenantName = null,Object? roomNumber = null,Object? bedNumber = null,Object? subtotal = null,Object? taxAmount = null,Object? totalAmount = null,Object? paidAmount = null,Object? balanceDue = null,Object? securityDeposit = null,Object? lineItems = null,}) {
  return _then(_self.copyWith(
bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as int,invoiceNumber: null == invoiceNumber ? _self.invoiceNumber : invoiceNumber // ignore: cast_nullable_to_non_nullable
as String,tenantName: null == tenantName ? _self.tenantName : tenantName // ignore: cast_nullable_to_non_nullable
as String,roomNumber: null == roomNumber ? _self.roomNumber : roomNumber // ignore: cast_nullable_to_non_nullable
as String,bedNumber: null == bedNumber ? _self.bedNumber : bedNumber // ignore: cast_nullable_to_non_nullable
as String,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as double,taxAmount: null == taxAmount ? _self.taxAmount : taxAmount // ignore: cast_nullable_to_non_nullable
as double,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as double,paidAmount: null == paidAmount ? _self.paidAmount : paidAmount // ignore: cast_nullable_to_non_nullable
as double,balanceDue: null == balanceDue ? _self.balanceDue : balanceDue // ignore: cast_nullable_to_non_nullable
as double,securityDeposit: null == securityDeposit ? _self.securityDeposit : securityDeposit // ignore: cast_nullable_to_non_nullable
as double,lineItems: null == lineItems ? _self.lineItems : lineItems // ignore: cast_nullable_to_non_nullable
as List<BookingBillLineDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [BookingFullBillDto].
extension BookingFullBillDtoPatterns on BookingFullBillDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookingFullBillDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookingFullBillDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookingFullBillDto value)  $default,){
final _that = this;
switch (_that) {
case _BookingFullBillDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookingFullBillDto value)?  $default,){
final _that = this;
switch (_that) {
case _BookingFullBillDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int bookingId,  String invoiceNumber,  String tenantName,  String roomNumber,  String bedNumber,  double subtotal,  double taxAmount,  double totalAmount,  double paidAmount,  double balanceDue,  double securityDeposit,  List<BookingBillLineDto> lineItems)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookingFullBillDto() when $default != null:
return $default(_that.bookingId,_that.invoiceNumber,_that.tenantName,_that.roomNumber,_that.bedNumber,_that.subtotal,_that.taxAmount,_that.totalAmount,_that.paidAmount,_that.balanceDue,_that.securityDeposit,_that.lineItems);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int bookingId,  String invoiceNumber,  String tenantName,  String roomNumber,  String bedNumber,  double subtotal,  double taxAmount,  double totalAmount,  double paidAmount,  double balanceDue,  double securityDeposit,  List<BookingBillLineDto> lineItems)  $default,) {final _that = this;
switch (_that) {
case _BookingFullBillDto():
return $default(_that.bookingId,_that.invoiceNumber,_that.tenantName,_that.roomNumber,_that.bedNumber,_that.subtotal,_that.taxAmount,_that.totalAmount,_that.paidAmount,_that.balanceDue,_that.securityDeposit,_that.lineItems);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int bookingId,  String invoiceNumber,  String tenantName,  String roomNumber,  String bedNumber,  double subtotal,  double taxAmount,  double totalAmount,  double paidAmount,  double balanceDue,  double securityDeposit,  List<BookingBillLineDto> lineItems)?  $default,) {final _that = this;
switch (_that) {
case _BookingFullBillDto() when $default != null:
return $default(_that.bookingId,_that.invoiceNumber,_that.tenantName,_that.roomNumber,_that.bedNumber,_that.subtotal,_that.taxAmount,_that.totalAmount,_that.paidAmount,_that.balanceDue,_that.securityDeposit,_that.lineItems);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BookingFullBillDto implements BookingFullBillDto {
  const _BookingFullBillDto({required this.bookingId, this.invoiceNumber = '', this.tenantName = '', this.roomNumber = '', this.bedNumber = '', this.subtotal = 0.0, this.taxAmount = 0.0, this.totalAmount = 0.0, this.paidAmount = 0.0, this.balanceDue = 0.0, this.securityDeposit = 0.0, final  List<BookingBillLineDto> lineItems = const <BookingBillLineDto>[]}): _lineItems = lineItems;
  factory _BookingFullBillDto.fromJson(Map<String, dynamic> json) => _$BookingFullBillDtoFromJson(json);

@override final  int bookingId;
@override@JsonKey() final  String invoiceNumber;
@override@JsonKey() final  String tenantName;
@override@JsonKey() final  String roomNumber;
@override@JsonKey() final  String bedNumber;
@override@JsonKey() final  double subtotal;
@override@JsonKey() final  double taxAmount;
@override@JsonKey() final  double totalAmount;
@override@JsonKey() final  double paidAmount;
@override@JsonKey() final  double balanceDue;
@override@JsonKey() final  double securityDeposit;
 final  List<BookingBillLineDto> _lineItems;
@override@JsonKey() List<BookingBillLineDto> get lineItems {
  if (_lineItems is EqualUnmodifiableListView) return _lineItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lineItems);
}


/// Create a copy of BookingFullBillDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookingFullBillDtoCopyWith<_BookingFullBillDto> get copyWith => __$BookingFullBillDtoCopyWithImpl<_BookingFullBillDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookingFullBillDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookingFullBillDto&&(identical(other.bookingId, bookingId) || other.bookingId == bookingId)&&(identical(other.invoiceNumber, invoiceNumber) || other.invoiceNumber == invoiceNumber)&&(identical(other.tenantName, tenantName) || other.tenantName == tenantName)&&(identical(other.roomNumber, roomNumber) || other.roomNumber == roomNumber)&&(identical(other.bedNumber, bedNumber) || other.bedNumber == bedNumber)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.taxAmount, taxAmount) || other.taxAmount == taxAmount)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.paidAmount, paidAmount) || other.paidAmount == paidAmount)&&(identical(other.balanceDue, balanceDue) || other.balanceDue == balanceDue)&&(identical(other.securityDeposit, securityDeposit) || other.securityDeposit == securityDeposit)&&const DeepCollectionEquality().equals(other._lineItems, _lineItems));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,bookingId,invoiceNumber,tenantName,roomNumber,bedNumber,subtotal,taxAmount,totalAmount,paidAmount,balanceDue,securityDeposit,const DeepCollectionEquality().hash(_lineItems));

@override
String toString() {
  return 'BookingFullBillDto(bookingId: $bookingId, invoiceNumber: $invoiceNumber, tenantName: $tenantName, roomNumber: $roomNumber, bedNumber: $bedNumber, subtotal: $subtotal, taxAmount: $taxAmount, totalAmount: $totalAmount, paidAmount: $paidAmount, balanceDue: $balanceDue, securityDeposit: $securityDeposit, lineItems: $lineItems)';
}


}

/// @nodoc
abstract mixin class _$BookingFullBillDtoCopyWith<$Res> implements $BookingFullBillDtoCopyWith<$Res> {
  factory _$BookingFullBillDtoCopyWith(_BookingFullBillDto value, $Res Function(_BookingFullBillDto) _then) = __$BookingFullBillDtoCopyWithImpl;
@override @useResult
$Res call({
 int bookingId, String invoiceNumber, String tenantName, String roomNumber, String bedNumber, double subtotal, double taxAmount, double totalAmount, double paidAmount, double balanceDue, double securityDeposit, List<BookingBillLineDto> lineItems
});




}
/// @nodoc
class __$BookingFullBillDtoCopyWithImpl<$Res>
    implements _$BookingFullBillDtoCopyWith<$Res> {
  __$BookingFullBillDtoCopyWithImpl(this._self, this._then);

  final _BookingFullBillDto _self;
  final $Res Function(_BookingFullBillDto) _then;

/// Create a copy of BookingFullBillDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bookingId = null,Object? invoiceNumber = null,Object? tenantName = null,Object? roomNumber = null,Object? bedNumber = null,Object? subtotal = null,Object? taxAmount = null,Object? totalAmount = null,Object? paidAmount = null,Object? balanceDue = null,Object? securityDeposit = null,Object? lineItems = null,}) {
  return _then(_BookingFullBillDto(
bookingId: null == bookingId ? _self.bookingId : bookingId // ignore: cast_nullable_to_non_nullable
as int,invoiceNumber: null == invoiceNumber ? _self.invoiceNumber : invoiceNumber // ignore: cast_nullable_to_non_nullable
as String,tenantName: null == tenantName ? _self.tenantName : tenantName // ignore: cast_nullable_to_non_nullable
as String,roomNumber: null == roomNumber ? _self.roomNumber : roomNumber // ignore: cast_nullable_to_non_nullable
as String,bedNumber: null == bedNumber ? _self.bedNumber : bedNumber // ignore: cast_nullable_to_non_nullable
as String,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as double,taxAmount: null == taxAmount ? _self.taxAmount : taxAmount // ignore: cast_nullable_to_non_nullable
as double,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as double,paidAmount: null == paidAmount ? _self.paidAmount : paidAmount // ignore: cast_nullable_to_non_nullable
as double,balanceDue: null == balanceDue ? _self.balanceDue : balanceDue // ignore: cast_nullable_to_non_nullable
as double,securityDeposit: null == securityDeposit ? _self.securityDeposit : securityDeposit // ignore: cast_nullable_to_non_nullable
as double,lineItems: null == lineItems ? _self._lineItems : lineItems // ignore: cast_nullable_to_non_nullable
as List<BookingBillLineDto>,
  ));
}


}


/// @nodoc
mixin _$SignedKycUrlDto {

 String get publicId; String get signedUrl; int get expiresInSeconds; DateTime? get expiresAtUtc;
/// Create a copy of SignedKycUrlDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SignedKycUrlDtoCopyWith<SignedKycUrlDto> get copyWith => _$SignedKycUrlDtoCopyWithImpl<SignedKycUrlDto>(this as SignedKycUrlDto, _$identity);

  /// Serializes this SignedKycUrlDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SignedKycUrlDto&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.signedUrl, signedUrl) || other.signedUrl == signedUrl)&&(identical(other.expiresInSeconds, expiresInSeconds) || other.expiresInSeconds == expiresInSeconds)&&(identical(other.expiresAtUtc, expiresAtUtc) || other.expiresAtUtc == expiresAtUtc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,signedUrl,expiresInSeconds,expiresAtUtc);

@override
String toString() {
  return 'SignedKycUrlDto(publicId: $publicId, signedUrl: $signedUrl, expiresInSeconds: $expiresInSeconds, expiresAtUtc: $expiresAtUtc)';
}


}

/// @nodoc
abstract mixin class $SignedKycUrlDtoCopyWith<$Res>  {
  factory $SignedKycUrlDtoCopyWith(SignedKycUrlDto value, $Res Function(SignedKycUrlDto) _then) = _$SignedKycUrlDtoCopyWithImpl;
@useResult
$Res call({
 String publicId, String signedUrl, int expiresInSeconds, DateTime? expiresAtUtc
});




}
/// @nodoc
class _$SignedKycUrlDtoCopyWithImpl<$Res>
    implements $SignedKycUrlDtoCopyWith<$Res> {
  _$SignedKycUrlDtoCopyWithImpl(this._self, this._then);

  final SignedKycUrlDto _self;
  final $Res Function(SignedKycUrlDto) _then;

/// Create a copy of SignedKycUrlDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? publicId = null,Object? signedUrl = null,Object? expiresInSeconds = null,Object? expiresAtUtc = freezed,}) {
  return _then(_self.copyWith(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,signedUrl: null == signedUrl ? _self.signedUrl : signedUrl // ignore: cast_nullable_to_non_nullable
as String,expiresInSeconds: null == expiresInSeconds ? _self.expiresInSeconds : expiresInSeconds // ignore: cast_nullable_to_non_nullable
as int,expiresAtUtc: freezed == expiresAtUtc ? _self.expiresAtUtc : expiresAtUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [SignedKycUrlDto].
extension SignedKycUrlDtoPatterns on SignedKycUrlDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SignedKycUrlDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SignedKycUrlDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SignedKycUrlDto value)  $default,){
final _that = this;
switch (_that) {
case _SignedKycUrlDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SignedKycUrlDto value)?  $default,){
final _that = this;
switch (_that) {
case _SignedKycUrlDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String publicId,  String signedUrl,  int expiresInSeconds,  DateTime? expiresAtUtc)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SignedKycUrlDto() when $default != null:
return $default(_that.publicId,_that.signedUrl,_that.expiresInSeconds,_that.expiresAtUtc);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String publicId,  String signedUrl,  int expiresInSeconds,  DateTime? expiresAtUtc)  $default,) {final _that = this;
switch (_that) {
case _SignedKycUrlDto():
return $default(_that.publicId,_that.signedUrl,_that.expiresInSeconds,_that.expiresAtUtc);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String publicId,  String signedUrl,  int expiresInSeconds,  DateTime? expiresAtUtc)?  $default,) {final _that = this;
switch (_that) {
case _SignedKycUrlDto() when $default != null:
return $default(_that.publicId,_that.signedUrl,_that.expiresInSeconds,_that.expiresAtUtc);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SignedKycUrlDto implements SignedKycUrlDto {
  const _SignedKycUrlDto({required this.publicId, required this.signedUrl, this.expiresInSeconds = 120, this.expiresAtUtc});
  factory _SignedKycUrlDto.fromJson(Map<String, dynamic> json) => _$SignedKycUrlDtoFromJson(json);

@override final  String publicId;
@override final  String signedUrl;
@override@JsonKey() final  int expiresInSeconds;
@override final  DateTime? expiresAtUtc;

/// Create a copy of SignedKycUrlDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SignedKycUrlDtoCopyWith<_SignedKycUrlDto> get copyWith => __$SignedKycUrlDtoCopyWithImpl<_SignedKycUrlDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SignedKycUrlDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SignedKycUrlDto&&(identical(other.publicId, publicId) || other.publicId == publicId)&&(identical(other.signedUrl, signedUrl) || other.signedUrl == signedUrl)&&(identical(other.expiresInSeconds, expiresInSeconds) || other.expiresInSeconds == expiresInSeconds)&&(identical(other.expiresAtUtc, expiresAtUtc) || other.expiresAtUtc == expiresAtUtc));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,publicId,signedUrl,expiresInSeconds,expiresAtUtc);

@override
String toString() {
  return 'SignedKycUrlDto(publicId: $publicId, signedUrl: $signedUrl, expiresInSeconds: $expiresInSeconds, expiresAtUtc: $expiresAtUtc)';
}


}

/// @nodoc
abstract mixin class _$SignedKycUrlDtoCopyWith<$Res> implements $SignedKycUrlDtoCopyWith<$Res> {
  factory _$SignedKycUrlDtoCopyWith(_SignedKycUrlDto value, $Res Function(_SignedKycUrlDto) _then) = __$SignedKycUrlDtoCopyWithImpl;
@override @useResult
$Res call({
 String publicId, String signedUrl, int expiresInSeconds, DateTime? expiresAtUtc
});




}
/// @nodoc
class __$SignedKycUrlDtoCopyWithImpl<$Res>
    implements _$SignedKycUrlDtoCopyWith<$Res> {
  __$SignedKycUrlDtoCopyWithImpl(this._self, this._then);

  final _SignedKycUrlDto _self;
  final $Res Function(_SignedKycUrlDto) _then;

/// Create a copy of SignedKycUrlDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? publicId = null,Object? signedUrl = null,Object? expiresInSeconds = null,Object? expiresAtUtc = freezed,}) {
  return _then(_SignedKycUrlDto(
publicId: null == publicId ? _self.publicId : publicId // ignore: cast_nullable_to_non_nullable
as String,signedUrl: null == signedUrl ? _self.signedUrl : signedUrl // ignore: cast_nullable_to_non_nullable
as String,expiresInSeconds: null == expiresInSeconds ? _self.expiresInSeconds : expiresInSeconds // ignore: cast_nullable_to_non_nullable
as int,expiresAtUtc: freezed == expiresAtUtc ? _self.expiresAtUtc : expiresAtUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
