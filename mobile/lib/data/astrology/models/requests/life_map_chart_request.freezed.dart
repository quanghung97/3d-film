// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'life_map_chart_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LifeMapChartRequest {

/// Active app content language (`en` or `vi`), overriding the saved account language.
 String get language;/// Saved chart vocabulary (`vedic` or `western`); must match the persisted chart.
 AstrologyMode get mode;
/// Create a copy of LifeMapChartRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LifeMapChartRequestCopyWith<LifeMapChartRequest> get copyWith => _$LifeMapChartRequestCopyWithImpl<LifeMapChartRequest>(this as LifeMapChartRequest, _$identity);

  /// Serializes this LifeMapChartRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LifeMapChartRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeMapChartRequest&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.mode, _this.mode) || other.mode == _this.mode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LifeMapChartRequest;
  return Object.hash(runtimeType,_this.language,_this.mode);
}

@override
String toString() {
  final _this = this as LifeMapChartRequest;
  return 'LifeMapChartRequest(language: ${_this.language}, mode: ${_this.mode})';
}


}

/// @nodoc
abstract mixin class $LifeMapChartRequestCopyWith<$Res>  {
  factory $LifeMapChartRequestCopyWith(LifeMapChartRequest value, $Res Function(LifeMapChartRequest) _then) = _$LifeMapChartRequestCopyWithImpl;
@useResult
$Res call({
 String language, AstrologyMode mode
});




}
/// @nodoc
class _$LifeMapChartRequestCopyWithImpl<$Res>
    implements $LifeMapChartRequestCopyWith<$Res> {
  _$LifeMapChartRequestCopyWithImpl(this._self, this._then);

  final LifeMapChartRequest _self;
  final $Res Function(LifeMapChartRequest) _then;

/// Create a copy of LifeMapChartRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? language = null,Object? mode = null,}) {
  return _then(LifeMapChartRequest(
language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,
  ));
}

}


/// Adds pattern-matching-related methods to [LifeMapChartRequest].
extension LifeMapChartRequestPatterns on LifeMapChartRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LifeMapChartRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LifeMapChartRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LifeMapChartRequest value)  $default,){
final _that = this;
switch (_that) {
case _LifeMapChartRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LifeMapChartRequest value)?  $default,){
final _that = this;
switch (_that) {
case _LifeMapChartRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String language,  AstrologyMode mode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LifeMapChartRequest() when $default != null:
return $default(_that.language,_that.mode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String language,  AstrologyMode mode)  $default,) {final _that = this;
switch (_that) {
case _LifeMapChartRequest():
return $default(_that.language,_that.mode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String language,  AstrologyMode mode)?  $default,) {final _that = this;
switch (_that) {
case _LifeMapChartRequest() when $default != null:
return $default(_that.language,_that.mode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LifeMapChartRequest implements LifeMapChartRequest {
  const _LifeMapChartRequest({required this.language, required this.mode});
  factory _LifeMapChartRequest.fromJson(Map<String, dynamic> json) => _$LifeMapChartRequestFromJson(json);

/// Active app content language (`en` or `vi`), overriding the saved account language.
@override final  String language;
/// Saved chart vocabulary (`vedic` or `western`); must match the persisted chart.
@override final  AstrologyMode mode;

/// Create a copy of LifeMapChartRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LifeMapChartRequestCopyWith<_LifeMapChartRequest> get copyWith => __$LifeMapChartRequestCopyWithImpl<_LifeMapChartRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LifeMapChartRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LifeMapChartRequest&&(identical(other.language, language) || other.language == language)&&(identical(other.mode, mode) || other.mode == mode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,language,mode);
}

@override
String toString() {
    return 'LifeMapChartRequest(language: $language, mode: $mode)';
}


}

/// @nodoc
abstract mixin class _$LifeMapChartRequestCopyWith<$Res> implements $LifeMapChartRequestCopyWith<$Res> {
  factory _$LifeMapChartRequestCopyWith(_LifeMapChartRequest value, $Res Function(_LifeMapChartRequest) _then) = __$LifeMapChartRequestCopyWithImpl;
@override @useResult
$Res call({
 String language, AstrologyMode mode
});




}
/// @nodoc
class __$LifeMapChartRequestCopyWithImpl<$Res>
    implements _$LifeMapChartRequestCopyWith<$Res> {
  __$LifeMapChartRequestCopyWithImpl(this._self, this._then);

  final _LifeMapChartRequest _self;
  final $Res Function(_LifeMapChartRequest) _then;

/// Create a copy of LifeMapChartRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? language = null,Object? mode = null,}) {
  return _then(_LifeMapChartRequest(
language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,
  ));
}


}

// dart format on
