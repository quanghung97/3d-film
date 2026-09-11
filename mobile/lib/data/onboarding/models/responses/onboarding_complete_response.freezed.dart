// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'onboarding_complete_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OnboardingCompleteResponse {

@JsonKey(name: 'onboarding_completed') bool get onboardingCompleted;@JsonKey(name: 'access_mode') String get accessMode;
/// Create a copy of OnboardingCompleteResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingCompleteResponseCopyWith<OnboardingCompleteResponse> get copyWith => _$OnboardingCompleteResponseCopyWithImpl<OnboardingCompleteResponse>(this as OnboardingCompleteResponse, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingCompleteResponse&&(identical(other.onboardingCompleted, onboardingCompleted) || other.onboardingCompleted == onboardingCompleted)&&(identical(other.accessMode, accessMode) || other.accessMode == accessMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,onboardingCompleted,accessMode);

@override
String toString() {
  return 'OnboardingCompleteResponse(onboardingCompleted: $onboardingCompleted, accessMode: $accessMode)';
}


}

/// @nodoc
abstract mixin class $OnboardingCompleteResponseCopyWith<$Res>  {
  factory $OnboardingCompleteResponseCopyWith(OnboardingCompleteResponse value, $Res Function(OnboardingCompleteResponse) _then) = _$OnboardingCompleteResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'onboarding_completed') bool onboardingCompleted,@JsonKey(name: 'access_mode') String accessMode
});




}
/// @nodoc
class _$OnboardingCompleteResponseCopyWithImpl<$Res>
    implements $OnboardingCompleteResponseCopyWith<$Res> {
  _$OnboardingCompleteResponseCopyWithImpl(this._self, this._then);

  final OnboardingCompleteResponse _self;
  final $Res Function(OnboardingCompleteResponse) _then;

/// Create a copy of OnboardingCompleteResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? onboardingCompleted = null,Object? accessMode = null,}) {
  return _then(_self.copyWith(
onboardingCompleted: null == onboardingCompleted ? _self.onboardingCompleted : onboardingCompleted // ignore: cast_nullable_to_non_nullable
as bool,accessMode: null == accessMode ? _self.accessMode : accessMode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [OnboardingCompleteResponse].
extension OnboardingCompleteResponsePatterns on OnboardingCompleteResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OnboardingCompleteResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OnboardingCompleteResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OnboardingCompleteResponse value)  $default,){
final _that = this;
switch (_that) {
case _OnboardingCompleteResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OnboardingCompleteResponse value)?  $default,){
final _that = this;
switch (_that) {
case _OnboardingCompleteResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'onboarding_completed')  bool onboardingCompleted, @JsonKey(name: 'access_mode')  String accessMode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OnboardingCompleteResponse() when $default != null:
return $default(_that.onboardingCompleted,_that.accessMode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'onboarding_completed')  bool onboardingCompleted, @JsonKey(name: 'access_mode')  String accessMode)  $default,) {final _that = this;
switch (_that) {
case _OnboardingCompleteResponse():
return $default(_that.onboardingCompleted,_that.accessMode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'onboarding_completed')  bool onboardingCompleted, @JsonKey(name: 'access_mode')  String accessMode)?  $default,) {final _that = this;
switch (_that) {
case _OnboardingCompleteResponse() when $default != null:
return $default(_that.onboardingCompleted,_that.accessMode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _OnboardingCompleteResponse implements OnboardingCompleteResponse {
  const _OnboardingCompleteResponse({@JsonKey(name: 'onboarding_completed') required this.onboardingCompleted, @JsonKey(name: 'access_mode') required this.accessMode});
  factory _OnboardingCompleteResponse.fromJson(Map<String, dynamic> json) => _$OnboardingCompleteResponseFromJson(json);

@override@JsonKey(name: 'onboarding_completed') final  bool onboardingCompleted;
@override@JsonKey(name: 'access_mode') final  String accessMode;

/// Create a copy of OnboardingCompleteResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OnboardingCompleteResponseCopyWith<_OnboardingCompleteResponse> get copyWith => __$OnboardingCompleteResponseCopyWithImpl<_OnboardingCompleteResponse>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnboardingCompleteResponse&&(identical(other.onboardingCompleted, onboardingCompleted) || other.onboardingCompleted == onboardingCompleted)&&(identical(other.accessMode, accessMode) || other.accessMode == accessMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,onboardingCompleted,accessMode);

@override
String toString() {
  return 'OnboardingCompleteResponse(onboardingCompleted: $onboardingCompleted, accessMode: $accessMode)';
}


}

/// @nodoc
abstract mixin class _$OnboardingCompleteResponseCopyWith<$Res> implements $OnboardingCompleteResponseCopyWith<$Res> {
  factory _$OnboardingCompleteResponseCopyWith(_OnboardingCompleteResponse value, $Res Function(_OnboardingCompleteResponse) _then) = __$OnboardingCompleteResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'onboarding_completed') bool onboardingCompleted,@JsonKey(name: 'access_mode') String accessMode
});




}
/// @nodoc
class __$OnboardingCompleteResponseCopyWithImpl<$Res>
    implements _$OnboardingCompleteResponseCopyWith<$Res> {
  __$OnboardingCompleteResponseCopyWithImpl(this._self, this._then);

  final _OnboardingCompleteResponse _self;
  final $Res Function(_OnboardingCompleteResponse) _then;

/// Create a copy of OnboardingCompleteResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? onboardingCompleted = null,Object? accessMode = null,}) {
  return _then(_OnboardingCompleteResponse(
onboardingCompleted: null == onboardingCompleted ? _self.onboardingCompleted : onboardingCompleted // ignore: cast_nullable_to_non_nullable
as bool,accessMode: null == accessMode ? _self.accessMode : accessMode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
