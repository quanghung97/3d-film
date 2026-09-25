// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'entitlement_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$EntitlementEntity {

/// Server-resolved Free or Pro entitlement from the auth/session API.
 PaymentPlan get plan;/// User's preferred interpretation style.
 ReadingVoiceEnum get preferredInterpretationStyle;/// User's preferred interpretation length.
 ReadingDepthEnum get preferredInterpretationLength;/// Whether the one-time Aha moment has already been consumed.
 bool get ahaConsumed;
/// Create a copy of EntitlementEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EntitlementEntityCopyWith<EntitlementEntity> get copyWith => _$EntitlementEntityCopyWithImpl<EntitlementEntity>(this as EntitlementEntity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EntitlementEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EntitlementEntity&&(identical(other.plan, _this.plan) || other.plan == _this.plan)&&(identical(other.preferredInterpretationStyle, _this.preferredInterpretationStyle) || other.preferredInterpretationStyle == _this.preferredInterpretationStyle)&&(identical(other.preferredInterpretationLength, _this.preferredInterpretationLength) || other.preferredInterpretationLength == _this.preferredInterpretationLength)&&(identical(other.ahaConsumed, _this.ahaConsumed) || other.ahaConsumed == _this.ahaConsumed));
}


@override
int get hashCode {
  final _this = this as EntitlementEntity;
  return Object.hash(runtimeType,_this.plan,_this.preferredInterpretationStyle,_this.preferredInterpretationLength,_this.ahaConsumed);
}

@override
String toString() {
  final _this = this as EntitlementEntity;
  return 'EntitlementEntity(plan: ${_this.plan}, preferredInterpretationStyle: ${_this.preferredInterpretationStyle}, preferredInterpretationLength: ${_this.preferredInterpretationLength}, ahaConsumed: ${_this.ahaConsumed})';
}


}

/// @nodoc
abstract mixin class $EntitlementEntityCopyWith<$Res>  {
  factory $EntitlementEntityCopyWith(EntitlementEntity value, $Res Function(EntitlementEntity) _then) = _$EntitlementEntityCopyWithImpl;
@useResult
$Res call({
 PaymentPlan plan, ReadingVoiceEnum preferredInterpretationStyle, ReadingDepthEnum preferredInterpretationLength, bool ahaConsumed
});




}
/// @nodoc
class _$EntitlementEntityCopyWithImpl<$Res>
    implements $EntitlementEntityCopyWith<$Res> {
  _$EntitlementEntityCopyWithImpl(this._self, this._then);

  final EntitlementEntity _self;
  final $Res Function(EntitlementEntity) _then;

/// Create a copy of EntitlementEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? plan = null,Object? preferredInterpretationStyle = null,Object? preferredInterpretationLength = null,Object? ahaConsumed = null,}) {
  return _then(EntitlementEntity(
plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as PaymentPlan,preferredInterpretationStyle: null == preferredInterpretationStyle ? _self.preferredInterpretationStyle : preferredInterpretationStyle // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum,preferredInterpretationLength: null == preferredInterpretationLength ? _self.preferredInterpretationLength : preferredInterpretationLength // ignore: cast_nullable_to_non_nullable
as ReadingDepthEnum,ahaConsumed: null == ahaConsumed ? _self.ahaConsumed : ahaConsumed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [EntitlementEntity].
extension EntitlementEntityPatterns on EntitlementEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EntitlementEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EntitlementEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EntitlementEntity value)  $default,){
final _that = this;
switch (_that) {
case _EntitlementEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EntitlementEntity value)?  $default,){
final _that = this;
switch (_that) {
case _EntitlementEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PaymentPlan plan,  ReadingVoiceEnum preferredInterpretationStyle,  ReadingDepthEnum preferredInterpretationLength,  bool ahaConsumed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EntitlementEntity() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PaymentPlan plan,  ReadingVoiceEnum preferredInterpretationStyle,  ReadingDepthEnum preferredInterpretationLength,  bool ahaConsumed)  $default,) {final _that = this;
switch (_that) {
case _EntitlementEntity():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PaymentPlan plan,  ReadingVoiceEnum preferredInterpretationStyle,  ReadingDepthEnum preferredInterpretationLength,  bool ahaConsumed)?  $default,) {final _that = this;
switch (_that) {
case _EntitlementEntity() when $default != null:
return $default(_that.plan,_that.preferredInterpretationStyle,_that.preferredInterpretationLength,_that.ahaConsumed);case _:
  return null;

}
}

}

/// @nodoc


class _EntitlementEntity implements EntitlementEntity {
  const _EntitlementEntity({required this.plan, required this.preferredInterpretationStyle, required this.preferredInterpretationLength, required this.ahaConsumed});
  

/// Server-resolved Free or Pro entitlement from the auth/session API.
@override final  PaymentPlan plan;
/// User's preferred interpretation style.
@override final  ReadingVoiceEnum preferredInterpretationStyle;
/// User's preferred interpretation length.
@override final  ReadingDepthEnum preferredInterpretationLength;
/// Whether the one-time Aha moment has already been consumed.
@override final  bool ahaConsumed;

/// Create a copy of EntitlementEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EntitlementEntityCopyWith<_EntitlementEntity> get copyWith => __$EntitlementEntityCopyWithImpl<_EntitlementEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EntitlementEntity&&(identical(other.plan, plan) || other.plan == plan)&&(identical(other.preferredInterpretationStyle, preferredInterpretationStyle) || other.preferredInterpretationStyle == preferredInterpretationStyle)&&(identical(other.preferredInterpretationLength, preferredInterpretationLength) || other.preferredInterpretationLength == preferredInterpretationLength)&&(identical(other.ahaConsumed, ahaConsumed) || other.ahaConsumed == ahaConsumed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,plan,preferredInterpretationStyle,preferredInterpretationLength,ahaConsumed);
}

@override
String toString() {
    return 'EntitlementEntity(plan: $plan, preferredInterpretationStyle: $preferredInterpretationStyle, preferredInterpretationLength: $preferredInterpretationLength, ahaConsumed: $ahaConsumed)';
}


}

/// @nodoc
abstract mixin class _$EntitlementEntityCopyWith<$Res> implements $EntitlementEntityCopyWith<$Res> {
  factory _$EntitlementEntityCopyWith(_EntitlementEntity value, $Res Function(_EntitlementEntity) _then) = __$EntitlementEntityCopyWithImpl;
@override @useResult
$Res call({
 PaymentPlan plan, ReadingVoiceEnum preferredInterpretationStyle, ReadingDepthEnum preferredInterpretationLength, bool ahaConsumed
});




}
/// @nodoc
class __$EntitlementEntityCopyWithImpl<$Res>
    implements _$EntitlementEntityCopyWith<$Res> {
  __$EntitlementEntityCopyWithImpl(this._self, this._then);

  final _EntitlementEntity _self;
  final $Res Function(_EntitlementEntity) _then;

/// Create a copy of EntitlementEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? plan = null,Object? preferredInterpretationStyle = null,Object? preferredInterpretationLength = null,Object? ahaConsumed = null,}) {
  return _then(_EntitlementEntity(
plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as PaymentPlan,preferredInterpretationStyle: null == preferredInterpretationStyle ? _self.preferredInterpretationStyle : preferredInterpretationStyle // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum,preferredInterpretationLength: null == preferredInterpretationLength ? _self.preferredInterpretationLength : preferredInterpretationLength // ignore: cast_nullable_to_non_nullable
as ReadingDepthEnum,ahaConsumed: null == ahaConsumed ? _self.ahaConsumed : ahaConsumed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
