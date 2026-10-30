// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'life_map_chart_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LifeMapChartResponse {

/// Null when the account has no persisted chart result yet.
 PartnerChartResultResponse? get chartResult;
/// Create a copy of LifeMapChartResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LifeMapChartResponseCopyWith<LifeMapChartResponse> get copyWith => _$LifeMapChartResponseCopyWithImpl<LifeMapChartResponse>(this as LifeMapChartResponse, _$identity);

  /// Serializes this LifeMapChartResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LifeMapChartResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeMapChartResponse&&(identical(other.chartResult, _this.chartResult) || other.chartResult == _this.chartResult));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LifeMapChartResponse;
  return Object.hash(runtimeType,_this.chartResult);
}

@override
String toString() {
  final _this = this as LifeMapChartResponse;
  return 'LifeMapChartResponse(chartResult: ${_this.chartResult})';
}


}

/// @nodoc
abstract mixin class $LifeMapChartResponseCopyWith<$Res>  {
  factory $LifeMapChartResponseCopyWith(LifeMapChartResponse value, $Res Function(LifeMapChartResponse) _then) = _$LifeMapChartResponseCopyWithImpl;
@useResult
$Res call({
 PartnerChartResultResponse? chartResult
});


$PartnerChartResultResponseCopyWith<$Res>? get chartResult;

}
/// @nodoc
class _$LifeMapChartResponseCopyWithImpl<$Res>
    implements $LifeMapChartResponseCopyWith<$Res> {
  _$LifeMapChartResponseCopyWithImpl(this._self, this._then);

  final LifeMapChartResponse _self;
  final $Res Function(LifeMapChartResponse) _then;

/// Create a copy of LifeMapChartResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? chartResult = freezed,}) {
  return _then(LifeMapChartResponse(
chartResult: freezed == chartResult ? _self.chartResult : chartResult // ignore: cast_nullable_to_non_nullable
as PartnerChartResultResponse?,
  ));
}
/// Create a copy of LifeMapChartResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartnerChartResultResponseCopyWith<$Res>? get chartResult {
    if (_self.chartResult == null) {
    return null;
  }

  return $PartnerChartResultResponseCopyWith<$Res>(_self.chartResult!, (value) {
    return _then(_self.copyWith(chartResult: value));
  });
}
}


/// Adds pattern-matching-related methods to [LifeMapChartResponse].
extension LifeMapChartResponsePatterns on LifeMapChartResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LifeMapChartResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LifeMapChartResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LifeMapChartResponse value)  $default,){
final _that = this;
switch (_that) {
case _LifeMapChartResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LifeMapChartResponse value)?  $default,){
final _that = this;
switch (_that) {
case _LifeMapChartResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PartnerChartResultResponse? chartResult)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LifeMapChartResponse() when $default != null:
return $default(_that.chartResult);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PartnerChartResultResponse? chartResult)  $default,) {final _that = this;
switch (_that) {
case _LifeMapChartResponse():
return $default(_that.chartResult);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PartnerChartResultResponse? chartResult)?  $default,) {final _that = this;
switch (_that) {
case _LifeMapChartResponse() when $default != null:
return $default(_that.chartResult);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LifeMapChartResponse implements LifeMapChartResponse {
  const _LifeMapChartResponse({this.chartResult});
  factory _LifeMapChartResponse.fromJson(Map<String, dynamic> json) => _$LifeMapChartResponseFromJson(json);

/// Null when the account has no persisted chart result yet.
@override final  PartnerChartResultResponse? chartResult;

/// Create a copy of LifeMapChartResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LifeMapChartResponseCopyWith<_LifeMapChartResponse> get copyWith => __$LifeMapChartResponseCopyWithImpl<_LifeMapChartResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LifeMapChartResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LifeMapChartResponse&&(identical(other.chartResult, chartResult) || other.chartResult == chartResult));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,chartResult);
}

@override
String toString() {
    return 'LifeMapChartResponse(chartResult: $chartResult)';
}


}

/// @nodoc
abstract mixin class _$LifeMapChartResponseCopyWith<$Res> implements $LifeMapChartResponseCopyWith<$Res> {
  factory _$LifeMapChartResponseCopyWith(_LifeMapChartResponse value, $Res Function(_LifeMapChartResponse) _then) = __$LifeMapChartResponseCopyWithImpl;
@override @useResult
$Res call({
 PartnerChartResultResponse? chartResult
});


@override $PartnerChartResultResponseCopyWith<$Res>? get chartResult;

}
/// @nodoc
class __$LifeMapChartResponseCopyWithImpl<$Res>
    implements _$LifeMapChartResponseCopyWith<$Res> {
  __$LifeMapChartResponseCopyWithImpl(this._self, this._then);

  final _LifeMapChartResponse _self;
  final $Res Function(_LifeMapChartResponse) _then;

/// Create a copy of LifeMapChartResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? chartResult = freezed,}) {
  return _then(_LifeMapChartResponse(
chartResult: freezed == chartResult ? _self.chartResult : chartResult // ignore: cast_nullable_to_non_nullable
as PartnerChartResultResponse?,
  ));
}

/// Create a copy of LifeMapChartResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PartnerChartResultResponseCopyWith<$Res>? get chartResult {
    if (_self.chartResult == null) {
    return null;
  }

  return $PartnerChartResultResponseCopyWith<$Res>(_self.chartResult!, (value) {
    return _then(_self.copyWith(chartResult: value));
  });
}
}

// dart format on
