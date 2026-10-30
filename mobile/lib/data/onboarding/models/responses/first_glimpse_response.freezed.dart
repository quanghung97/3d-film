// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'first_glimpse_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FirstGlimpseResponse {

/// Saved localized chart signatures; empty when no snapshot is available.
 List<OnboardingSignatureResponse> get signatures;
/// Create a copy of FirstGlimpseResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FirstGlimpseResponseCopyWith<FirstGlimpseResponse> get copyWith => _$FirstGlimpseResponseCopyWithImpl<FirstGlimpseResponse>(this as FirstGlimpseResponse, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FirstGlimpseResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FirstGlimpseResponse&&const DeepCollectionEquality().equals(other.signatures, _this.signatures));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FirstGlimpseResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.signatures));
}

@override
String toString() {
  final _this = this as FirstGlimpseResponse;
  return 'FirstGlimpseResponse(signatures: ${_this.signatures})';
}


}

/// @nodoc
abstract mixin class $FirstGlimpseResponseCopyWith<$Res>  {
  factory $FirstGlimpseResponseCopyWith(FirstGlimpseResponse value, $Res Function(FirstGlimpseResponse) _then) = _$FirstGlimpseResponseCopyWithImpl;
@useResult
$Res call({
 List<OnboardingSignatureResponse> signatures
});




}
/// @nodoc
class _$FirstGlimpseResponseCopyWithImpl<$Res>
    implements $FirstGlimpseResponseCopyWith<$Res> {
  _$FirstGlimpseResponseCopyWithImpl(this._self, this._then);

  final FirstGlimpseResponse _self;
  final $Res Function(FirstGlimpseResponse) _then;

/// Create a copy of FirstGlimpseResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? signatures = null,}) {
  return _then(FirstGlimpseResponse(
signatures: null == signatures ? _self.signatures : signatures // ignore: cast_nullable_to_non_nullable
as List<OnboardingSignatureResponse>,
  ));
}

}


/// Adds pattern-matching-related methods to [FirstGlimpseResponse].
extension FirstGlimpseResponsePatterns on FirstGlimpseResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FirstGlimpseResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FirstGlimpseResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FirstGlimpseResponse value)  $default,){
final _that = this;
switch (_that) {
case _FirstGlimpseResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FirstGlimpseResponse value)?  $default,){
final _that = this;
switch (_that) {
case _FirstGlimpseResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<OnboardingSignatureResponse> signatures)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FirstGlimpseResponse() when $default != null:
return $default(_that.signatures);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<OnboardingSignatureResponse> signatures)  $default,) {final _that = this;
switch (_that) {
case _FirstGlimpseResponse():
return $default(_that.signatures);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<OnboardingSignatureResponse> signatures)?  $default,) {final _that = this;
switch (_that) {
case _FirstGlimpseResponse() when $default != null:
return $default(_that.signatures);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _FirstGlimpseResponse implements FirstGlimpseResponse {
  const _FirstGlimpseResponse({required  List<OnboardingSignatureResponse> signatures}): _signatures = signatures;
  factory _FirstGlimpseResponse.fromJson(Map<String, dynamic> json) => _$FirstGlimpseResponseFromJson(json);

/// Saved localized chart signatures; empty when no snapshot is available.
 final  List<OnboardingSignatureResponse> _signatures;
/// Saved localized chart signatures; empty when no snapshot is available.
@override List<OnboardingSignatureResponse> get signatures {
  if (_signatures is EqualUnmodifiableListView) return _signatures;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_signatures);
}


/// Create a copy of FirstGlimpseResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FirstGlimpseResponseCopyWith<_FirstGlimpseResponse> get copyWith => __$FirstGlimpseResponseCopyWithImpl<_FirstGlimpseResponse>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FirstGlimpseResponse&&const DeepCollectionEquality().equals(other.signatures, _signatures));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_signatures));
}

@override
String toString() {
    return 'FirstGlimpseResponse(signatures: $signatures)';
}


}

/// @nodoc
abstract mixin class _$FirstGlimpseResponseCopyWith<$Res> implements $FirstGlimpseResponseCopyWith<$Res> {
  factory _$FirstGlimpseResponseCopyWith(_FirstGlimpseResponse value, $Res Function(_FirstGlimpseResponse) _then) = __$FirstGlimpseResponseCopyWithImpl;
@override @useResult
$Res call({
 List<OnboardingSignatureResponse> signatures
});




}
/// @nodoc
class __$FirstGlimpseResponseCopyWithImpl<$Res>
    implements _$FirstGlimpseResponseCopyWith<$Res> {
  __$FirstGlimpseResponseCopyWithImpl(this._self, this._then);

  final _FirstGlimpseResponse _self;
  final $Res Function(_FirstGlimpseResponse) _then;

/// Create a copy of FirstGlimpseResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? signatures = null,}) {
  return _then(_FirstGlimpseResponse(
signatures: null == signatures ? _self._signatures : signatures // ignore: cast_nullable_to_non_nullable
as List<OnboardingSignatureResponse>,
  ));
}


}

// dart format on
