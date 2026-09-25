// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'time_window_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TimeWindowResponse {

/// Local start bound, "HH:MM", under `start`.
 String get start;/// Local end bound, "HH:MM", under `end`.
 String get end;
/// Create a copy of TimeWindowResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimeWindowResponseCopyWith<TimeWindowResponse> get copyWith => _$TimeWindowResponseCopyWithImpl<TimeWindowResponse>(this as TimeWindowResponse, _$identity);

  /// Serializes this TimeWindowResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TimeWindowResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TimeWindowResponse&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TimeWindowResponse;
  return Object.hash(runtimeType,_this.start,_this.end);
}

@override
String toString() {
  final _this = this as TimeWindowResponse;
  return 'TimeWindowResponse(start: ${_this.start}, end: ${_this.end})';
}


}

/// @nodoc
abstract mixin class $TimeWindowResponseCopyWith<$Res>  {
  factory $TimeWindowResponseCopyWith(TimeWindowResponse value, $Res Function(TimeWindowResponse) _then) = _$TimeWindowResponseCopyWithImpl;
@useResult
$Res call({
 String start, String end
});




}
/// @nodoc
class _$TimeWindowResponseCopyWithImpl<$Res>
    implements $TimeWindowResponseCopyWith<$Res> {
  _$TimeWindowResponseCopyWithImpl(this._self, this._then);

  final TimeWindowResponse _self;
  final $Res Function(TimeWindowResponse) _then;

/// Create a copy of TimeWindowResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? start = null,Object? end = null,}) {
  return _then(TimeWindowResponse(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as String,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TimeWindowResponse].
extension TimeWindowResponsePatterns on TimeWindowResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TimeWindowResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TimeWindowResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TimeWindowResponse value)  $default,){
final _that = this;
switch (_that) {
case _TimeWindowResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TimeWindowResponse value)?  $default,){
final _that = this;
switch (_that) {
case _TimeWindowResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String start,  String end)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TimeWindowResponse() when $default != null:
return $default(_that.start,_that.end);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String start,  String end)  $default,) {final _that = this;
switch (_that) {
case _TimeWindowResponse():
return $default(_that.start,_that.end);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String start,  String end)?  $default,) {final _that = this;
switch (_that) {
case _TimeWindowResponse() when $default != null:
return $default(_that.start,_that.end);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TimeWindowResponse implements TimeWindowResponse {
  const _TimeWindowResponse({required this.start, required this.end});
  factory _TimeWindowResponse.fromJson(Map<String, dynamic> json) => _$TimeWindowResponseFromJson(json);

/// Local start bound, "HH:MM", under `start`.
@override final  String start;
/// Local end bound, "HH:MM", under `end`.
@override final  String end;

/// Create a copy of TimeWindowResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TimeWindowResponseCopyWith<_TimeWindowResponse> get copyWith => __$TimeWindowResponseCopyWithImpl<_TimeWindowResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TimeWindowResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TimeWindowResponse&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,start,end);
}

@override
String toString() {
    return 'TimeWindowResponse(start: $start, end: $end)';
}


}

/// @nodoc
abstract mixin class _$TimeWindowResponseCopyWith<$Res> implements $TimeWindowResponseCopyWith<$Res> {
  factory _$TimeWindowResponseCopyWith(_TimeWindowResponse value, $Res Function(_TimeWindowResponse) _then) = __$TimeWindowResponseCopyWithImpl;
@override @useResult
$Res call({
 String start, String end
});




}
/// @nodoc
class __$TimeWindowResponseCopyWithImpl<$Res>
    implements _$TimeWindowResponseCopyWith<$Res> {
  __$TimeWindowResponseCopyWithImpl(this._self, this._then);

  final _TimeWindowResponse _self;
  final $Res Function(_TimeWindowResponse) _then;

/// Create a copy of TimeWindowResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? start = null,Object? end = null,}) {
  return _then(_TimeWindowResponse(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as String,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
