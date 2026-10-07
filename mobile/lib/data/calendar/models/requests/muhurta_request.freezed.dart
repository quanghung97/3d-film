// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'muhurta_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MuhurtaRequest {

/// The day to plan under `date`, as `yyyy-MM-dd`.
 String get date;/// The engine purpose key under `purpose`, e.g. `"Contract"`.
 MuhurtaPurpose get purpose;/// The astrology vocabulary under `mode`: `"vedic"` or `"western"`.
 AstrologyMode get mode;/// The reader's app language under `language`, e.g. `"vi"`; the backend
/// defaults to `"vi"` without it.
 String get language;/// Where the reader is now, not their birthplace, under
/// `currentLatitude`, in decimal degrees. Required by the engine.
 double get currentLatitude;/// Where the reader is now under `currentLongitude`, in decimal degrees.
 double get currentLongitude;/// The reader's IANA timezone under `currentTimezone`; omitted so the
/// engine falls back to the birth timezone.
@JsonKey(includeIfNull: false) String? get currentTimezone;
/// Create a copy of MuhurtaRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MuhurtaRequestCopyWith<MuhurtaRequest> get copyWith => _$MuhurtaRequestCopyWithImpl<MuhurtaRequest>(this as MuhurtaRequest, _$identity);

  /// Serializes this MuhurtaRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MuhurtaRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MuhurtaRequest&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.purpose, _this.purpose) || other.purpose == _this.purpose)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.currentLatitude, _this.currentLatitude) || other.currentLatitude == _this.currentLatitude)&&(identical(other.currentLongitude, _this.currentLongitude) || other.currentLongitude == _this.currentLongitude)&&(identical(other.currentTimezone, _this.currentTimezone) || other.currentTimezone == _this.currentTimezone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MuhurtaRequest;
  return Object.hash(runtimeType,_this.date,_this.purpose,_this.mode,_this.language,_this.currentLatitude,_this.currentLongitude,_this.currentTimezone);
}

@override
String toString() {
  final _this = this as MuhurtaRequest;
  return 'MuhurtaRequest(date: ${_this.date}, purpose: ${_this.purpose}, mode: ${_this.mode}, language: ${_this.language}, currentLatitude: ${_this.currentLatitude}, currentLongitude: ${_this.currentLongitude}, currentTimezone: ${_this.currentTimezone})';
}


}

/// @nodoc
abstract mixin class $MuhurtaRequestCopyWith<$Res>  {
  factory $MuhurtaRequestCopyWith(MuhurtaRequest value, $Res Function(MuhurtaRequest) _then) = _$MuhurtaRequestCopyWithImpl;
@useResult
$Res call({
 String date, MuhurtaPurpose purpose, AstrologyMode mode, String language, double currentLatitude, double currentLongitude,@JsonKey(includeIfNull: false) String? currentTimezone
});




}
/// @nodoc
class _$MuhurtaRequestCopyWithImpl<$Res>
    implements $MuhurtaRequestCopyWith<$Res> {
  _$MuhurtaRequestCopyWithImpl(this._self, this._then);

  final MuhurtaRequest _self;
  final $Res Function(MuhurtaRequest) _then;

/// Create a copy of MuhurtaRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? purpose = null,Object? mode = null,Object? language = null,Object? currentLatitude = null,Object? currentLongitude = null,Object? currentTimezone = freezed,}) {
  return _then(MuhurtaRequest(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,purpose: null == purpose ? _self.purpose : purpose // ignore: cast_nullable_to_non_nullable
as MuhurtaPurpose,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,currentLatitude: null == currentLatitude ? _self.currentLatitude : currentLatitude // ignore: cast_nullable_to_non_nullable
as double,currentLongitude: null == currentLongitude ? _self.currentLongitude : currentLongitude // ignore: cast_nullable_to_non_nullable
as double,currentTimezone: freezed == currentTimezone ? _self.currentTimezone : currentTimezone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MuhurtaRequest].
extension MuhurtaRequestPatterns on MuhurtaRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MuhurtaRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MuhurtaRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MuhurtaRequest value)  $default,){
final _that = this;
switch (_that) {
case _MuhurtaRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MuhurtaRequest value)?  $default,){
final _that = this;
switch (_that) {
case _MuhurtaRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date,  MuhurtaPurpose purpose,  AstrologyMode mode,  String language,  double currentLatitude,  double currentLongitude, @JsonKey(includeIfNull: false)  String? currentTimezone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MuhurtaRequest() when $default != null:
return $default(_that.date,_that.purpose,_that.mode,_that.language,_that.currentLatitude,_that.currentLongitude,_that.currentTimezone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date,  MuhurtaPurpose purpose,  AstrologyMode mode,  String language,  double currentLatitude,  double currentLongitude, @JsonKey(includeIfNull: false)  String? currentTimezone)  $default,) {final _that = this;
switch (_that) {
case _MuhurtaRequest():
return $default(_that.date,_that.purpose,_that.mode,_that.language,_that.currentLatitude,_that.currentLongitude,_that.currentTimezone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date,  MuhurtaPurpose purpose,  AstrologyMode mode,  String language,  double currentLatitude,  double currentLongitude, @JsonKey(includeIfNull: false)  String? currentTimezone)?  $default,) {final _that = this;
switch (_that) {
case _MuhurtaRequest() when $default != null:
return $default(_that.date,_that.purpose,_that.mode,_that.language,_that.currentLatitude,_that.currentLongitude,_that.currentTimezone);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MuhurtaRequest implements MuhurtaRequest {
  const _MuhurtaRequest({required this.date, required this.purpose, required this.mode, required this.language, required this.currentLatitude, required this.currentLongitude, @JsonKey(includeIfNull: false) this.currentTimezone});
  factory _MuhurtaRequest.fromJson(Map<String, dynamic> json) => _$MuhurtaRequestFromJson(json);

/// The day to plan under `date`, as `yyyy-MM-dd`.
@override final  String date;
/// The engine purpose key under `purpose`, e.g. `"Contract"`.
@override final  MuhurtaPurpose purpose;
/// The astrology vocabulary under `mode`: `"vedic"` or `"western"`.
@override final  AstrologyMode mode;
/// The reader's app language under `language`, e.g. `"vi"`; the backend
/// defaults to `"vi"` without it.
@override final  String language;
/// Where the reader is now, not their birthplace, under
/// `currentLatitude`, in decimal degrees. Required by the engine.
@override final  double currentLatitude;
/// Where the reader is now under `currentLongitude`, in decimal degrees.
@override final  double currentLongitude;
/// The reader's IANA timezone under `currentTimezone`; omitted so the
/// engine falls back to the birth timezone.
@override@JsonKey(includeIfNull: false) final  String? currentTimezone;

/// Create a copy of MuhurtaRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MuhurtaRequestCopyWith<_MuhurtaRequest> get copyWith => __$MuhurtaRequestCopyWithImpl<_MuhurtaRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MuhurtaRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MuhurtaRequest&&(identical(other.date, date) || other.date == date)&&(identical(other.purpose, purpose) || other.purpose == purpose)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.language, language) || other.language == language)&&(identical(other.currentLatitude, currentLatitude) || other.currentLatitude == currentLatitude)&&(identical(other.currentLongitude, currentLongitude) || other.currentLongitude == currentLongitude)&&(identical(other.currentTimezone, currentTimezone) || other.currentTimezone == currentTimezone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,purpose,mode,language,currentLatitude,currentLongitude,currentTimezone);
}

@override
String toString() {
    return 'MuhurtaRequest(date: $date, purpose: $purpose, mode: $mode, language: $language, currentLatitude: $currentLatitude, currentLongitude: $currentLongitude, currentTimezone: $currentTimezone)';
}


}

/// @nodoc
abstract mixin class _$MuhurtaRequestCopyWith<$Res> implements $MuhurtaRequestCopyWith<$Res> {
  factory _$MuhurtaRequestCopyWith(_MuhurtaRequest value, $Res Function(_MuhurtaRequest) _then) = __$MuhurtaRequestCopyWithImpl;
@override @useResult
$Res call({
 String date, MuhurtaPurpose purpose, AstrologyMode mode, String language, double currentLatitude, double currentLongitude,@JsonKey(includeIfNull: false) String? currentTimezone
});




}
/// @nodoc
class __$MuhurtaRequestCopyWithImpl<$Res>
    implements _$MuhurtaRequestCopyWith<$Res> {
  __$MuhurtaRequestCopyWithImpl(this._self, this._then);

  final _MuhurtaRequest _self;
  final $Res Function(_MuhurtaRequest) _then;

/// Create a copy of MuhurtaRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? purpose = null,Object? mode = null,Object? language = null,Object? currentLatitude = null,Object? currentLongitude = null,Object? currentTimezone = freezed,}) {
  return _then(_MuhurtaRequest(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,purpose: null == purpose ? _self.purpose : purpose // ignore: cast_nullable_to_non_nullable
as MuhurtaPurpose,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,currentLatitude: null == currentLatitude ? _self.currentLatitude : currentLatitude // ignore: cast_nullable_to_non_nullable
as double,currentLongitude: null == currentLongitude ? _self.currentLongitude : currentLongitude // ignore: cast_nullable_to_non_nullable
as double,currentTimezone: freezed == currentTimezone ? _self.currentTimezone : currentTimezone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
