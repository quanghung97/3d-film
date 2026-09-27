// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reauth_pin_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReauthPinRequest {

/// Identity provider proving the account, serialized as its exact wire
/// value (`apple`, `google`, or `facebook`).
 SocialAuthProvider get provider;/// Fresh provider credential, sent as `id_token`.
@JsonKey(name: 'id_token') String get idToken;
/// Create a copy of ReauthPinRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReauthPinRequestCopyWith<ReauthPinRequest> get copyWith => _$ReauthPinRequestCopyWithImpl<ReauthPinRequest>(this as ReauthPinRequest, _$identity);

  /// Serializes this ReauthPinRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReauthPinRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReauthPinRequest&&(identical(other.provider, _this.provider) || other.provider == _this.provider)&&(identical(other.idToken, _this.idToken) || other.idToken == _this.idToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReauthPinRequest;
  return Object.hash(runtimeType,_this.provider,_this.idToken);
}

@override
String toString() {
  final _this = this as ReauthPinRequest;
  return 'ReauthPinRequest(provider: ${_this.provider}, idToken: ${_this.idToken})';
}


}

/// @nodoc
abstract mixin class $ReauthPinRequestCopyWith<$Res>  {
  factory $ReauthPinRequestCopyWith(ReauthPinRequest value, $Res Function(ReauthPinRequest) _then) = _$ReauthPinRequestCopyWithImpl;
@useResult
$Res call({
 SocialAuthProvider provider,@JsonKey(name: 'id_token') String idToken
});




}
/// @nodoc
class _$ReauthPinRequestCopyWithImpl<$Res>
    implements $ReauthPinRequestCopyWith<$Res> {
  _$ReauthPinRequestCopyWithImpl(this._self, this._then);

  final ReauthPinRequest _self;
  final $Res Function(ReauthPinRequest) _then;

/// Create a copy of ReauthPinRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? provider = null,Object? idToken = null,}) {
  return _then(ReauthPinRequest(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as SocialAuthProvider,idToken: null == idToken ? _self.idToken : idToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReauthPinRequest].
extension ReauthPinRequestPatterns on ReauthPinRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReauthPinRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReauthPinRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReauthPinRequest value)  $default,){
final _that = this;
switch (_that) {
case _ReauthPinRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReauthPinRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ReauthPinRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SocialAuthProvider provider, @JsonKey(name: 'id_token')  String idToken)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReauthPinRequest() when $default != null:
return $default(_that.provider,_that.idToken);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SocialAuthProvider provider, @JsonKey(name: 'id_token')  String idToken)  $default,) {final _that = this;
switch (_that) {
case _ReauthPinRequest():
return $default(_that.provider,_that.idToken);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SocialAuthProvider provider, @JsonKey(name: 'id_token')  String idToken)?  $default,) {final _that = this;
switch (_that) {
case _ReauthPinRequest() when $default != null:
return $default(_that.provider,_that.idToken);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReauthPinRequest implements ReauthPinRequest {
  const _ReauthPinRequest({required this.provider, @JsonKey(name: 'id_token') required this.idToken});
  factory _ReauthPinRequest.fromJson(Map<String, dynamic> json) => _$ReauthPinRequestFromJson(json);

/// Identity provider proving the account, serialized as its exact wire
/// value (`apple`, `google`, or `facebook`).
@override final  SocialAuthProvider provider;
/// Fresh provider credential, sent as `id_token`.
@override@JsonKey(name: 'id_token') final  String idToken;

/// Create a copy of ReauthPinRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReauthPinRequestCopyWith<_ReauthPinRequest> get copyWith => __$ReauthPinRequestCopyWithImpl<_ReauthPinRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReauthPinRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReauthPinRequest&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.idToken, idToken) || other.idToken == idToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,provider,idToken);
}

@override
String toString() {
    return 'ReauthPinRequest(provider: $provider, idToken: $idToken)';
}


}

/// @nodoc
abstract mixin class _$ReauthPinRequestCopyWith<$Res> implements $ReauthPinRequestCopyWith<$Res> {
  factory _$ReauthPinRequestCopyWith(_ReauthPinRequest value, $Res Function(_ReauthPinRequest) _then) = __$ReauthPinRequestCopyWithImpl;
@override @useResult
$Res call({
 SocialAuthProvider provider,@JsonKey(name: 'id_token') String idToken
});




}
/// @nodoc
class __$ReauthPinRequestCopyWithImpl<$Res>
    implements _$ReauthPinRequestCopyWith<$Res> {
  __$ReauthPinRequestCopyWithImpl(this._self, this._then);

  final _ReauthPinRequest _self;
  final $Res Function(_ReauthPinRequest) _then;

/// Create a copy of ReauthPinRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? provider = null,Object? idToken = null,}) {
  return _then(_ReauthPinRequest(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as SocialAuthProvider,idToken: null == idToken ? _self.idToken : idToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
