// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'personalized_calendar_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PersonalizedCalendarRequest {

/// First day of the range, inclusive, under `from` as `yyyy-MM-dd`.
 String get from;/// Last day of the range, inclusive, under `to` as `yyyy-MM-dd`.
 String get to;/// The astrology vocabulary under `mode`: `"vedic"` or `"western"`.
 AstrologyMode get mode;/// The app language the reader chose, under `language`, e.g. `"vi"`.
 String get language;/// The reader's effective IANA timezone under `currentTimezone`; omitted
/// from the body when unknown so the backend falls back to birth time.
@JsonKey(includeIfNull: false) String? get currentTimezone;
/// Create a copy of PersonalizedCalendarRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonalizedCalendarRequestCopyWith<PersonalizedCalendarRequest> get copyWith => _$PersonalizedCalendarRequestCopyWithImpl<PersonalizedCalendarRequest>(this as PersonalizedCalendarRequest, _$identity);

  /// Serializes this PersonalizedCalendarRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PersonalizedCalendarRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonalizedCalendarRequest&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.currentTimezone, _this.currentTimezone) || other.currentTimezone == _this.currentTimezone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PersonalizedCalendarRequest;
  return Object.hash(runtimeType,_this.from,_this.to,_this.mode,_this.language,_this.currentTimezone);
}

@override
String toString() {
  final _this = this as PersonalizedCalendarRequest;
  return 'PersonalizedCalendarRequest(from: ${_this.from}, to: ${_this.to}, mode: ${_this.mode}, language: ${_this.language}, currentTimezone: ${_this.currentTimezone})';
}


}

/// @nodoc
abstract mixin class $PersonalizedCalendarRequestCopyWith<$Res>  {
  factory $PersonalizedCalendarRequestCopyWith(PersonalizedCalendarRequest value, $Res Function(PersonalizedCalendarRequest) _then) = _$PersonalizedCalendarRequestCopyWithImpl;
@useResult
$Res call({
 String from, String to, AstrologyMode mode, String language,@JsonKey(includeIfNull: false) String? currentTimezone
});




}
/// @nodoc
class _$PersonalizedCalendarRequestCopyWithImpl<$Res>
    implements $PersonalizedCalendarRequestCopyWith<$Res> {
  _$PersonalizedCalendarRequestCopyWithImpl(this._self, this._then);

  final PersonalizedCalendarRequest _self;
  final $Res Function(PersonalizedCalendarRequest) _then;

/// Create a copy of PersonalizedCalendarRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? from = null,Object? to = null,Object? mode = null,Object? language = null,Object? currentTimezone = freezed,}) {
  return _then(PersonalizedCalendarRequest(
from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,currentTimezone: freezed == currentTimezone ? _self.currentTimezone : currentTimezone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PersonalizedCalendarRequest].
extension PersonalizedCalendarRequestPatterns on PersonalizedCalendarRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PersonalizedCalendarRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PersonalizedCalendarRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PersonalizedCalendarRequest value)  $default,){
final _that = this;
switch (_that) {
case _PersonalizedCalendarRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PersonalizedCalendarRequest value)?  $default,){
final _that = this;
switch (_that) {
case _PersonalizedCalendarRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String from,  String to,  AstrologyMode mode,  String language, @JsonKey(includeIfNull: false)  String? currentTimezone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PersonalizedCalendarRequest() when $default != null:
return $default(_that.from,_that.to,_that.mode,_that.language,_that.currentTimezone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String from,  String to,  AstrologyMode mode,  String language, @JsonKey(includeIfNull: false)  String? currentTimezone)  $default,) {final _that = this;
switch (_that) {
case _PersonalizedCalendarRequest():
return $default(_that.from,_that.to,_that.mode,_that.language,_that.currentTimezone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String from,  String to,  AstrologyMode mode,  String language, @JsonKey(includeIfNull: false)  String? currentTimezone)?  $default,) {final _that = this;
switch (_that) {
case _PersonalizedCalendarRequest() when $default != null:
return $default(_that.from,_that.to,_that.mode,_that.language,_that.currentTimezone);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PersonalizedCalendarRequest implements PersonalizedCalendarRequest {
  const _PersonalizedCalendarRequest({required this.from, required this.to, required this.mode, required this.language, @JsonKey(includeIfNull: false) this.currentTimezone});
  factory _PersonalizedCalendarRequest.fromJson(Map<String, dynamic> json) => _$PersonalizedCalendarRequestFromJson(json);

/// First day of the range, inclusive, under `from` as `yyyy-MM-dd`.
@override final  String from;
/// Last day of the range, inclusive, under `to` as `yyyy-MM-dd`.
@override final  String to;
/// The astrology vocabulary under `mode`: `"vedic"` or `"western"`.
@override final  AstrologyMode mode;
/// The app language the reader chose, under `language`, e.g. `"vi"`.
@override final  String language;
/// The reader's effective IANA timezone under `currentTimezone`; omitted
/// from the body when unknown so the backend falls back to birth time.
@override@JsonKey(includeIfNull: false) final  String? currentTimezone;

/// Create a copy of PersonalizedCalendarRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PersonalizedCalendarRequestCopyWith<_PersonalizedCalendarRequest> get copyWith => __$PersonalizedCalendarRequestCopyWithImpl<_PersonalizedCalendarRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PersonalizedCalendarRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PersonalizedCalendarRequest&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.language, language) || other.language == language)&&(identical(other.currentTimezone, currentTimezone) || other.currentTimezone == currentTimezone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,from,to,mode,language,currentTimezone);
}

@override
String toString() {
    return 'PersonalizedCalendarRequest(from: $from, to: $to, mode: $mode, language: $language, currentTimezone: $currentTimezone)';
}


}

/// @nodoc
abstract mixin class _$PersonalizedCalendarRequestCopyWith<$Res> implements $PersonalizedCalendarRequestCopyWith<$Res> {
  factory _$PersonalizedCalendarRequestCopyWith(_PersonalizedCalendarRequest value, $Res Function(_PersonalizedCalendarRequest) _then) = __$PersonalizedCalendarRequestCopyWithImpl;
@override @useResult
$Res call({
 String from, String to, AstrologyMode mode, String language,@JsonKey(includeIfNull: false) String? currentTimezone
});




}
/// @nodoc
class __$PersonalizedCalendarRequestCopyWithImpl<$Res>
    implements _$PersonalizedCalendarRequestCopyWith<$Res> {
  __$PersonalizedCalendarRequestCopyWithImpl(this._self, this._then);

  final _PersonalizedCalendarRequest _self;
  final $Res Function(_PersonalizedCalendarRequest) _then;

/// Create a copy of PersonalizedCalendarRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? from = null,Object? to = null,Object? mode = null,Object? language = null,Object? currentTimezone = freezed,}) {
  return _then(_PersonalizedCalendarRequest(
from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,currentTimezone: freezed == currentTimezone ? _self.currentTimezone : currentTimezone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
