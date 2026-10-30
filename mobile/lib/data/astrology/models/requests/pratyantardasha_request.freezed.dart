// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pratyantardasha_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PratyantardashaRequest {

/// Ruler of the containing Antardasha; canonical Rahu/Ketu are accepted in either mode.
 AstrologyPlanet get antarPlanet;/// Inclusive parent start, copied from the chart as YYYY-MM-DD.
 String get antarStartDate;/// Exclusive parent end, copied from the chart as YYYY-MM-DD.
 String get antarEndDate;/// Explicit output vocabulary; never rely on the endpoint's Vedic default.
 AstrologyMode get mode;/// Active app content language (`en` or `vi`), overriding the saved account language.
 String get language;
/// Create a copy of PratyantardashaRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PratyantardashaRequestCopyWith<PratyantardashaRequest> get copyWith => _$PratyantardashaRequestCopyWithImpl<PratyantardashaRequest>(this as PratyantardashaRequest, _$identity);

  /// Serializes this PratyantardashaRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PratyantardashaRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PratyantardashaRequest&&(identical(other.antarPlanet, _this.antarPlanet) || other.antarPlanet == _this.antarPlanet)&&(identical(other.antarStartDate, _this.antarStartDate) || other.antarStartDate == _this.antarStartDate)&&(identical(other.antarEndDate, _this.antarEndDate) || other.antarEndDate == _this.antarEndDate)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.language, _this.language) || other.language == _this.language));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PratyantardashaRequest;
  return Object.hash(runtimeType,_this.antarPlanet,_this.antarStartDate,_this.antarEndDate,_this.mode,_this.language);
}

@override
String toString() {
  final _this = this as PratyantardashaRequest;
  return 'PratyantardashaRequest(antarPlanet: ${_this.antarPlanet}, antarStartDate: ${_this.antarStartDate}, antarEndDate: ${_this.antarEndDate}, mode: ${_this.mode}, language: ${_this.language})';
}


}

/// @nodoc
abstract mixin class $PratyantardashaRequestCopyWith<$Res>  {
  factory $PratyantardashaRequestCopyWith(PratyantardashaRequest value, $Res Function(PratyantardashaRequest) _then) = _$PratyantardashaRequestCopyWithImpl;
@useResult
$Res call({
 AstrologyPlanet antarPlanet, String antarStartDate, String antarEndDate, AstrologyMode mode, String language
});




}
/// @nodoc
class _$PratyantardashaRequestCopyWithImpl<$Res>
    implements $PratyantardashaRequestCopyWith<$Res> {
  _$PratyantardashaRequestCopyWithImpl(this._self, this._then);

  final PratyantardashaRequest _self;
  final $Res Function(PratyantardashaRequest) _then;

/// Create a copy of PratyantardashaRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? antarPlanet = null,Object? antarStartDate = null,Object? antarEndDate = null,Object? mode = null,Object? language = null,}) {
  return _then(PratyantardashaRequest(
antarPlanet: null == antarPlanet ? _self.antarPlanet : antarPlanet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,antarStartDate: null == antarStartDate ? _self.antarStartDate : antarStartDate // ignore: cast_nullable_to_non_nullable
as String,antarEndDate: null == antarEndDate ? _self.antarEndDate : antarEndDate // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PratyantardashaRequest].
extension PratyantardashaRequestPatterns on PratyantardashaRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PratyantardashaRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PratyantardashaRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PratyantardashaRequest value)  $default,){
final _that = this;
switch (_that) {
case _PratyantardashaRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PratyantardashaRequest value)?  $default,){
final _that = this;
switch (_that) {
case _PratyantardashaRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AstrologyPlanet antarPlanet,  String antarStartDate,  String antarEndDate,  AstrologyMode mode,  String language)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PratyantardashaRequest() when $default != null:
return $default(_that.antarPlanet,_that.antarStartDate,_that.antarEndDate,_that.mode,_that.language);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AstrologyPlanet antarPlanet,  String antarStartDate,  String antarEndDate,  AstrologyMode mode,  String language)  $default,) {final _that = this;
switch (_that) {
case _PratyantardashaRequest():
return $default(_that.antarPlanet,_that.antarStartDate,_that.antarEndDate,_that.mode,_that.language);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AstrologyPlanet antarPlanet,  String antarStartDate,  String antarEndDate,  AstrologyMode mode,  String language)?  $default,) {final _that = this;
switch (_that) {
case _PratyantardashaRequest() when $default != null:
return $default(_that.antarPlanet,_that.antarStartDate,_that.antarEndDate,_that.mode,_that.language);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PratyantardashaRequest implements PratyantardashaRequest {
  const _PratyantardashaRequest({required this.antarPlanet, required this.antarStartDate, required this.antarEndDate, required this.mode, required this.language});
  factory _PratyantardashaRequest.fromJson(Map<String, dynamic> json) => _$PratyantardashaRequestFromJson(json);

/// Ruler of the containing Antardasha; canonical Rahu/Ketu are accepted in either mode.
@override final  AstrologyPlanet antarPlanet;
/// Inclusive parent start, copied from the chart as YYYY-MM-DD.
@override final  String antarStartDate;
/// Exclusive parent end, copied from the chart as YYYY-MM-DD.
@override final  String antarEndDate;
/// Explicit output vocabulary; never rely on the endpoint's Vedic default.
@override final  AstrologyMode mode;
/// Active app content language (`en` or `vi`), overriding the saved account language.
@override final  String language;

/// Create a copy of PratyantardashaRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PratyantardashaRequestCopyWith<_PratyantardashaRequest> get copyWith => __$PratyantardashaRequestCopyWithImpl<_PratyantardashaRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PratyantardashaRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PratyantardashaRequest&&(identical(other.antarPlanet, antarPlanet) || other.antarPlanet == antarPlanet)&&(identical(other.antarStartDate, antarStartDate) || other.antarStartDate == antarStartDate)&&(identical(other.antarEndDate, antarEndDate) || other.antarEndDate == antarEndDate)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.language, language) || other.language == language));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,antarPlanet,antarStartDate,antarEndDate,mode,language);
}

@override
String toString() {
    return 'PratyantardashaRequest(antarPlanet: $antarPlanet, antarStartDate: $antarStartDate, antarEndDate: $antarEndDate, mode: $mode, language: $language)';
}


}

/// @nodoc
abstract mixin class _$PratyantardashaRequestCopyWith<$Res> implements $PratyantardashaRequestCopyWith<$Res> {
  factory _$PratyantardashaRequestCopyWith(_PratyantardashaRequest value, $Res Function(_PratyantardashaRequest) _then) = __$PratyantardashaRequestCopyWithImpl;
@override @useResult
$Res call({
 AstrologyPlanet antarPlanet, String antarStartDate, String antarEndDate, AstrologyMode mode, String language
});




}
/// @nodoc
class __$PratyantardashaRequestCopyWithImpl<$Res>
    implements _$PratyantardashaRequestCopyWith<$Res> {
  __$PratyantardashaRequestCopyWithImpl(this._self, this._then);

  final _PratyantardashaRequest _self;
  final $Res Function(_PratyantardashaRequest) _then;

/// Create a copy of PratyantardashaRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? antarPlanet = null,Object? antarStartDate = null,Object? antarEndDate = null,Object? mode = null,Object? language = null,}) {
  return _then(_PratyantardashaRequest(
antarPlanet: null == antarPlanet ? _self.antarPlanet : antarPlanet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,antarStartDate: null == antarStartDate ? _self.antarStartDate : antarStartDate // ignore: cast_nullable_to_non_nullable
as String,antarEndDate: null == antarEndDate ? _self.antarEndDate : antarEndDate // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
