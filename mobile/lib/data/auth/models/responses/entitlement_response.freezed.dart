// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'entitlement_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EntitlementResponse {

/// Server entitlement: `free` or `pro`; additive unknown values map to
/// non-entitling `free` and can never grant Pro.
@JsonKey(unknownEnumValue: PaymentPlan.free) PaymentPlan get plan;/// User's preferred interpretation style; unknown values fail fast.
@JsonKey(name: 'preferred_interpretation_style') ReadingVoiceEnum get preferredInterpretationStyle;/// User's preferred interpretation length; unknown values fail fast.
@JsonKey(name: 'preferred_interpretation_length') ReadingDepthEnum get preferredInterpretationLength;/// Whether the one-time Aha moment has already been consumed.
@JsonKey(name: 'aha_consumed') bool get ahaConsumed;
/// Create a copy of EntitlementResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EntitlementResponseCopyWith<EntitlementResponse> get copyWith => _$EntitlementResponseCopyWithImpl<EntitlementResponse>(this as EntitlementResponse, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EntitlementResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EntitlementResponse&&(identical(other.plan, _this.plan) || other.plan == _this.plan)&&(identical(other.preferredInterpretationStyle, _this.preferredInterpretationStyle) || other.preferredInterpretationStyle == _this.preferredInterpretationStyle)&&(identical(other.preferredInterpretationLength, _this.preferredInterpretationLength) || other.preferredInterpretationLength == _this.preferredInterpretationLength)&&(identical(other.ahaConsumed, _this.ahaConsumed) || other.ahaConsumed == _this.ahaConsumed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EntitlementResponse;
  return Object.hash(runtimeType,_this.plan,_this.preferredInterpretationStyle,_this.preferredInterpretationLength,_this.ahaConsumed);
}

@override
String toString() {
  final _this = this as EntitlementResponse;
  return 'EntitlementResponse(plan: ${_this.plan}, preferredInterpretationStyle: ${_this.preferredInterpretationStyle}, preferredInterpretationLength: ${_this.preferredInterpretationLength}, ahaConsumed: ${_this.ahaConsumed})';
}


}

/// @nodoc
abstract mixin class $EntitlementResponseCopyWith<$Res>  {
  factory $EntitlementResponseCopyWith(EntitlementResponse value, $Res Function(EntitlementResponse) _then) = _$EntitlementResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: PaymentPlan.free) PaymentPlan plan,@JsonKey(name: 'preferred_interpretation_style') ReadingVoiceEnum preferredInterpretationStyle,@JsonKey(name: 'preferred_interpretation_length') ReadingDepthEnum preferredInterpretationLength,@JsonKey(name: 'aha_consumed') bool ahaConsumed
});




}
/// @nodoc
class _$EntitlementResponseCopyWithImpl<$Res>
    implements $EntitlementResponseCopyWith<$Res> {
  _$EntitlementResponseCopyWithImpl(this._self, this._then);

  final EntitlementResponse _self;
  final $Res Function(EntitlementResponse) _then;

/// Create a copy of EntitlementResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? plan = null,Object? preferredInterpretationStyle = null,Object? preferredInterpretationLength = null,Object? ahaConsumed = null,}) {
  return _then(EntitlementResponse(
plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as PaymentPlan,preferredInterpretationStyle: null == preferredInterpretationStyle ? _self.preferredInterpretationStyle : preferredInterpretationStyle // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum,preferredInterpretationLength: null == preferredInterpretationLength ? _self.preferredInterpretationLength : preferredInterpretationLength // ignore: cast_nullable_to_non_nullable
as ReadingDepthEnum,ahaConsumed: null == ahaConsumed ? _self.ahaConsumed : ahaConsumed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [EntitlementResponse].
extension EntitlementResponsePatterns on EntitlementResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EntitlementResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EntitlementResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EntitlementResponse value)  $default,){
final _that = this;
switch (_that) {
case _EntitlementResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EntitlementResponse value)?  $default,){
final _that = this;
switch (_that) {
case _EntitlementResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: PaymentPlan.free)  PaymentPlan plan, @JsonKey(name: 'preferred_interpretation_style')  ReadingVoiceEnum preferredInterpretationStyle, @JsonKey(name: 'preferred_interpretation_length')  ReadingDepthEnum preferredInterpretationLength, @JsonKey(name: 'aha_consumed')  bool ahaConsumed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EntitlementResponse() when $default != null:
return $default(_that.plan,_that.preferredInterpretationStyle,_that.preferredInterpretationLength,_that.ahaConsumed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: PaymentPlan.free)  PaymentPlan plan, @JsonKey(name: 'preferred_interpretation_style')  ReadingVoiceEnum preferredInterpretationStyle, @JsonKey(name: 'preferred_interpretation_length')  ReadingDepthEnum preferredInterpretationLength, @JsonKey(name: 'aha_consumed')  bool ahaConsumed)  $default,) {final _that = this;
switch (_that) {
case _EntitlementResponse():
return $default(_that.plan,_that.preferredInterpretationStyle,_that.preferredInterpretationLength,_that.ahaConsumed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: PaymentPlan.free)  PaymentPlan plan, @JsonKey(name: 'preferred_interpretation_style')  ReadingVoiceEnum preferredInterpretationStyle, @JsonKey(name: 'preferred_interpretation_length')  ReadingDepthEnum preferredInterpretationLength, @JsonKey(name: 'aha_consumed')  bool ahaConsumed)?  $default,) {final _that = this;
switch (_that) {
case _EntitlementResponse() when $default != null:
return $default(_that.plan,_that.preferredInterpretationStyle,_that.preferredInterpretationLength,_that.ahaConsumed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _EntitlementResponse implements EntitlementResponse {
  const _EntitlementResponse({@JsonKey(unknownEnumValue: PaymentPlan.free) required this.plan, @JsonKey(name: 'preferred_interpretation_style') required this.preferredInterpretationStyle, @JsonKey(name: 'preferred_interpretation_length') required this.preferredInterpretationLength, @JsonKey(name: 'aha_consumed') required this.ahaConsumed});
  factory _EntitlementResponse.fromJson(Map<String, dynamic> json) => _$EntitlementResponseFromJson(json);

/// Server entitlement: `free` or `pro`; additive unknown values map to
/// non-entitling `free` and can never grant Pro.
@override@JsonKey(unknownEnumValue: PaymentPlan.free) final  PaymentPlan plan;
/// User's preferred interpretation style; unknown values fail fast.
@override@JsonKey(name: 'preferred_interpretation_style') final  ReadingVoiceEnum preferredInterpretationStyle;
/// User's preferred interpretation length; unknown values fail fast.
@override@JsonKey(name: 'preferred_interpretation_length') final  ReadingDepthEnum preferredInterpretationLength;
/// Whether the one-time Aha moment has already been consumed.
@override@JsonKey(name: 'aha_consumed') final  bool ahaConsumed;

/// Create a copy of EntitlementResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EntitlementResponseCopyWith<_EntitlementResponse> get copyWith => __$EntitlementResponseCopyWithImpl<_EntitlementResponse>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EntitlementResponse&&(identical(other.plan, plan) || other.plan == plan)&&(identical(other.preferredInterpretationStyle, preferredInterpretationStyle) || other.preferredInterpretationStyle == preferredInterpretationStyle)&&(identical(other.preferredInterpretationLength, preferredInterpretationLength) || other.preferredInterpretationLength == preferredInterpretationLength)&&(identical(other.ahaConsumed, ahaConsumed) || other.ahaConsumed == ahaConsumed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,plan,preferredInterpretationStyle,preferredInterpretationLength,ahaConsumed);
}

@override
String toString() {
    return 'EntitlementResponse(plan: $plan, preferredInterpretationStyle: $preferredInterpretationStyle, preferredInterpretationLength: $preferredInterpretationLength, ahaConsumed: $ahaConsumed)';
}


}

/// @nodoc
abstract mixin class _$EntitlementResponseCopyWith<$Res> implements $EntitlementResponseCopyWith<$Res> {
  factory _$EntitlementResponseCopyWith(_EntitlementResponse value, $Res Function(_EntitlementResponse) _then) = __$EntitlementResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: PaymentPlan.free) PaymentPlan plan,@JsonKey(name: 'preferred_interpretation_style') ReadingVoiceEnum preferredInterpretationStyle,@JsonKey(name: 'preferred_interpretation_length') ReadingDepthEnum preferredInterpretationLength,@JsonKey(name: 'aha_consumed') bool ahaConsumed
});




}
/// @nodoc
class __$EntitlementResponseCopyWithImpl<$Res>
    implements _$EntitlementResponseCopyWith<$Res> {
  __$EntitlementResponseCopyWithImpl(this._self, this._then);

  final _EntitlementResponse _self;
  final $Res Function(_EntitlementResponse) _then;

/// Create a copy of EntitlementResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? plan = null,Object? preferredInterpretationStyle = null,Object? preferredInterpretationLength = null,Object? ahaConsumed = null,}) {
  return _then(_EntitlementResponse(
plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as PaymentPlan,preferredInterpretationStyle: null == preferredInterpretationStyle ? _self.preferredInterpretationStyle : preferredInterpretationStyle // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum,preferredInterpretationLength: null == preferredInterpretationLength ? _self.preferredInterpretationLength : preferredInterpretationLength // ignore: cast_nullable_to_non_nullable
as ReadingDepthEnum,ahaConsumed: null == ahaConsumed ? _self.ahaConsumed : ahaConsumed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
