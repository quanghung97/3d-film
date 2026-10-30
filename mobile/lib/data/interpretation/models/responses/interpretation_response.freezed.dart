// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'interpretation_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$InterpretationResponse {

/// Returned topic under `domain`, such as `summary` or `career`.
 InterpretationDomain get domain;/// Returned horizon under `timeScope`: day/week/month/year for legacy
/// readings, or all_time for date-independent Chart readings.
 InterpretationTimeScope get timeScope;/// Date-only metadata under `scopeDate` as `yyyy-MM-dd`: the scoped cache
/// key for legacy readings, generation UTC day for all_time history.
/// It is not an applicability date or filter for an all_time reading.
 String get scopeDate;/// Astrology system used to generate the content (`vedic` or `western`).
 AstrologyMode get mode;/// User reading voice captured at generation time.
 ReadingVoiceEnum get interpretationStyle;/// User reading depth captured at generation time.
 ReadingDepthEnum get interpretationLength;/// Decrypted interpretation text returned by the backend.
 String get content;/// ISO-8601 UTC generation timestamp returned by the backend.
 DateTime get generatedAt;
/// Create a copy of InterpretationResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationResponseCopyWith<InterpretationResponse> get copyWith => _$InterpretationResponseCopyWithImpl<InterpretationResponse>(this as InterpretationResponse, _$identity);

  /// Serializes this InterpretationResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InterpretationResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationResponse&&(identical(other.domain, _this.domain) || other.domain == _this.domain)&&(identical(other.timeScope, _this.timeScope) || other.timeScope == _this.timeScope)&&(identical(other.scopeDate, _this.scopeDate) || other.scopeDate == _this.scopeDate)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.interpretationStyle, _this.interpretationStyle) || other.interpretationStyle == _this.interpretationStyle)&&(identical(other.interpretationLength, _this.interpretationLength) || other.interpretationLength == _this.interpretationLength)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.generatedAt, _this.generatedAt) || other.generatedAt == _this.generatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InterpretationResponse;
  return Object.hash(runtimeType,_this.domain,_this.timeScope,_this.scopeDate,_this.mode,_this.interpretationStyle,_this.interpretationLength,_this.content,_this.generatedAt);
}

@override
String toString() {
  final _this = this as InterpretationResponse;
  return 'InterpretationResponse(domain: ${_this.domain}, timeScope: ${_this.timeScope}, scopeDate: ${_this.scopeDate}, mode: ${_this.mode}, interpretationStyle: ${_this.interpretationStyle}, interpretationLength: ${_this.interpretationLength}, content: ${_this.content}, generatedAt: ${_this.generatedAt})';
}


}

/// @nodoc
abstract mixin class $InterpretationResponseCopyWith<$Res>  {
  factory $InterpretationResponseCopyWith(InterpretationResponse value, $Res Function(InterpretationResponse) _then) = _$InterpretationResponseCopyWithImpl;
@useResult
$Res call({
 InterpretationDomain domain, InterpretationTimeScope timeScope, String scopeDate, AstrologyMode mode, ReadingVoiceEnum interpretationStyle, ReadingDepthEnum interpretationLength, String content, DateTime generatedAt
});




}
/// @nodoc
class _$InterpretationResponseCopyWithImpl<$Res>
    implements $InterpretationResponseCopyWith<$Res> {
  _$InterpretationResponseCopyWithImpl(this._self, this._then);

  final InterpretationResponse _self;
  final $Res Function(InterpretationResponse) _then;

/// Create a copy of InterpretationResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? domain = null,Object? timeScope = null,Object? scopeDate = null,Object? mode = null,Object? interpretationStyle = null,Object? interpretationLength = null,Object? content = null,Object? generatedAt = null,}) {
  return _then(InterpretationResponse(
domain: null == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as InterpretationDomain,timeScope: null == timeScope ? _self.timeScope : timeScope // ignore: cast_nullable_to_non_nullable
as InterpretationTimeScope,scopeDate: null == scopeDate ? _self.scopeDate : scopeDate // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,interpretationStyle: null == interpretationStyle ? _self.interpretationStyle : interpretationStyle // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum,interpretationLength: null == interpretationLength ? _self.interpretationLength : interpretationLength // ignore: cast_nullable_to_non_nullable
as ReadingDepthEnum,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [InterpretationResponse].
extension InterpretationResponsePatterns on InterpretationResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InterpretationResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InterpretationResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InterpretationResponse value)  $default,){
final _that = this;
switch (_that) {
case _InterpretationResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InterpretationResponse value)?  $default,){
final _that = this;
switch (_that) {
case _InterpretationResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( InterpretationDomain domain,  InterpretationTimeScope timeScope,  String scopeDate,  AstrologyMode mode,  ReadingVoiceEnum interpretationStyle,  ReadingDepthEnum interpretationLength,  String content,  DateTime generatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InterpretationResponse() when $default != null:
return $default(_that.domain,_that.timeScope,_that.scopeDate,_that.mode,_that.interpretationStyle,_that.interpretationLength,_that.content,_that.generatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( InterpretationDomain domain,  InterpretationTimeScope timeScope,  String scopeDate,  AstrologyMode mode,  ReadingVoiceEnum interpretationStyle,  ReadingDepthEnum interpretationLength,  String content,  DateTime generatedAt)  $default,) {final _that = this;
switch (_that) {
case _InterpretationResponse():
return $default(_that.domain,_that.timeScope,_that.scopeDate,_that.mode,_that.interpretationStyle,_that.interpretationLength,_that.content,_that.generatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( InterpretationDomain domain,  InterpretationTimeScope timeScope,  String scopeDate,  AstrologyMode mode,  ReadingVoiceEnum interpretationStyle,  ReadingDepthEnum interpretationLength,  String content,  DateTime generatedAt)?  $default,) {final _that = this;
switch (_that) {
case _InterpretationResponse() when $default != null:
return $default(_that.domain,_that.timeScope,_that.scopeDate,_that.mode,_that.interpretationStyle,_that.interpretationLength,_that.content,_that.generatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InterpretationResponse implements InterpretationResponse {
  const _InterpretationResponse({required this.domain, required this.timeScope, required this.scopeDate, required this.mode, required this.interpretationStyle, required this.interpretationLength, required this.content, required this.generatedAt});
  factory _InterpretationResponse.fromJson(Map<String, dynamic> json) => _$InterpretationResponseFromJson(json);

/// Returned topic under `domain`, such as `summary` or `career`.
@override final  InterpretationDomain domain;
/// Returned horizon under `timeScope`: day/week/month/year for legacy
/// readings, or all_time for date-independent Chart readings.
@override final  InterpretationTimeScope timeScope;
/// Date-only metadata under `scopeDate` as `yyyy-MM-dd`: the scoped cache
/// key for legacy readings, generation UTC day for all_time history.
/// It is not an applicability date or filter for an all_time reading.
@override final  String scopeDate;
/// Astrology system used to generate the content (`vedic` or `western`).
@override final  AstrologyMode mode;
/// User reading voice captured at generation time.
@override final  ReadingVoiceEnum interpretationStyle;
/// User reading depth captured at generation time.
@override final  ReadingDepthEnum interpretationLength;
/// Decrypted interpretation text returned by the backend.
@override final  String content;
/// ISO-8601 UTC generation timestamp returned by the backend.
@override final  DateTime generatedAt;

/// Create a copy of InterpretationResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InterpretationResponseCopyWith<_InterpretationResponse> get copyWith => __$InterpretationResponseCopyWithImpl<_InterpretationResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InterpretationResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InterpretationResponse&&(identical(other.domain, domain) || other.domain == domain)&&(identical(other.timeScope, timeScope) || other.timeScope == timeScope)&&(identical(other.scopeDate, scopeDate) || other.scopeDate == scopeDate)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.interpretationStyle, interpretationStyle) || other.interpretationStyle == interpretationStyle)&&(identical(other.interpretationLength, interpretationLength) || other.interpretationLength == interpretationLength)&&(identical(other.content, content) || other.content == content)&&(identical(other.generatedAt, generatedAt) || other.generatedAt == generatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,domain,timeScope,scopeDate,mode,interpretationStyle,interpretationLength,content,generatedAt);
}

@override
String toString() {
    return 'InterpretationResponse(domain: $domain, timeScope: $timeScope, scopeDate: $scopeDate, mode: $mode, interpretationStyle: $interpretationStyle, interpretationLength: $interpretationLength, content: $content, generatedAt: $generatedAt)';
}


}

/// @nodoc
abstract mixin class _$InterpretationResponseCopyWith<$Res> implements $InterpretationResponseCopyWith<$Res> {
  factory _$InterpretationResponseCopyWith(_InterpretationResponse value, $Res Function(_InterpretationResponse) _then) = __$InterpretationResponseCopyWithImpl;
@override @useResult
$Res call({
 InterpretationDomain domain, InterpretationTimeScope timeScope, String scopeDate, AstrologyMode mode, ReadingVoiceEnum interpretationStyle, ReadingDepthEnum interpretationLength, String content, DateTime generatedAt
});




}
/// @nodoc
class __$InterpretationResponseCopyWithImpl<$Res>
    implements _$InterpretationResponseCopyWith<$Res> {
  __$InterpretationResponseCopyWithImpl(this._self, this._then);

  final _InterpretationResponse _self;
  final $Res Function(_InterpretationResponse) _then;

/// Create a copy of InterpretationResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? domain = null,Object? timeScope = null,Object? scopeDate = null,Object? mode = null,Object? interpretationStyle = null,Object? interpretationLength = null,Object? content = null,Object? generatedAt = null,}) {
  return _then(_InterpretationResponse(
domain: null == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as InterpretationDomain,timeScope: null == timeScope ? _self.timeScope : timeScope // ignore: cast_nullable_to_non_nullable
as InterpretationTimeScope,scopeDate: null == scopeDate ? _self.scopeDate : scopeDate // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,interpretationStyle: null == interpretationStyle ? _self.interpretationStyle : interpretationStyle // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum,interpretationLength: null == interpretationLength ? _self.interpretationLength : interpretationLength // ignore: cast_nullable_to_non_nullable
as ReadingDepthEnum,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
