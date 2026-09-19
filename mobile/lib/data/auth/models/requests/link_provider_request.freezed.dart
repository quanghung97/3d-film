// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'link_provider_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LinkProviderRequest {

/// Which provider is being linked: `apple`, `google`, or `facebook`.
 String get provider;/// The provider `id_token`, verified server-side. Wire name stays snake_case
/// to match the backend contract exactly.
@JsonKey(name: 'id_token') String get idToken;/// One-time provider authorization code, exchanged server-side for a
/// refresh token so this newly linked Apple grant can be revoked when the
/// account is deleted (App Store Review Guideline 5.1.1(v)).
///
/// Optional and omitted when null: a provider that returns no code must
/// still be linkable. Without it the linked identity simply is not
/// revocable later.
@JsonKey(name: 'authorization_code', includeIfNull: false) String? get authorizationCode;
/// Create a copy of LinkProviderRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinkProviderRequestCopyWith<LinkProviderRequest> get copyWith => _$LinkProviderRequestCopyWithImpl<LinkProviderRequest>(this as LinkProviderRequest, _$identity);

  /// Serializes this LinkProviderRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LinkProviderRequest&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.idToken, idToken) || other.idToken == idToken)&&(identical(other.authorizationCode, authorizationCode) || other.authorizationCode == authorizationCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,provider,idToken,authorizationCode);

@override
String toString() {
  return 'LinkProviderRequest(provider: $provider, idToken: $idToken, authorizationCode: $authorizationCode)';
}


}

/// @nodoc
abstract mixin class $LinkProviderRequestCopyWith<$Res>  {
  factory $LinkProviderRequestCopyWith(LinkProviderRequest value, $Res Function(LinkProviderRequest) _then) = _$LinkProviderRequestCopyWithImpl;
@useResult
$Res call({
 String provider,@JsonKey(name: 'id_token') String idToken,@JsonKey(name: 'authorization_code', includeIfNull: false) String? authorizationCode
});




}
/// @nodoc
class _$LinkProviderRequestCopyWithImpl<$Res>
    implements $LinkProviderRequestCopyWith<$Res> {
  _$LinkProviderRequestCopyWithImpl(this._self, this._then);

  final LinkProviderRequest _self;
  final $Res Function(LinkProviderRequest) _then;

/// Create a copy of LinkProviderRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? provider = null,Object? idToken = null,Object? authorizationCode = freezed,}) {
  return _then(_self.copyWith(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,idToken: null == idToken ? _self.idToken : idToken // ignore: cast_nullable_to_non_nullable
as String,authorizationCode: freezed == authorizationCode ? _self.authorizationCode : authorizationCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [LinkProviderRequest].
extension LinkProviderRequestPatterns on LinkProviderRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LinkProviderRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LinkProviderRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LinkProviderRequest value)  $default,){
final _that = this;
switch (_that) {
case _LinkProviderRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LinkProviderRequest value)?  $default,){
final _that = this;
switch (_that) {
case _LinkProviderRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String provider, @JsonKey(name: 'id_token')  String idToken, @JsonKey(name: 'authorization_code', includeIfNull: false)  String? authorizationCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LinkProviderRequest() when $default != null:
return $default(_that.provider,_that.idToken,_that.authorizationCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String provider, @JsonKey(name: 'id_token')  String idToken, @JsonKey(name: 'authorization_code', includeIfNull: false)  String? authorizationCode)  $default,) {final _that = this;
switch (_that) {
case _LinkProviderRequest():
return $default(_that.provider,_that.idToken,_that.authorizationCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String provider, @JsonKey(name: 'id_token')  String idToken, @JsonKey(name: 'authorization_code', includeIfNull: false)  String? authorizationCode)?  $default,) {final _that = this;
switch (_that) {
case _LinkProviderRequest() when $default != null:
return $default(_that.provider,_that.idToken,_that.authorizationCode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LinkProviderRequest implements LinkProviderRequest {
  const _LinkProviderRequest({required this.provider, @JsonKey(name: 'id_token') required this.idToken, @JsonKey(name: 'authorization_code', includeIfNull: false) this.authorizationCode});
  factory _LinkProviderRequest.fromJson(Map<String, dynamic> json) => _$LinkProviderRequestFromJson(json);

/// Which provider is being linked: `apple`, `google`, or `facebook`.
@override final  String provider;
/// The provider `id_token`, verified server-side. Wire name stays snake_case
/// to match the backend contract exactly.
@override@JsonKey(name: 'id_token') final  String idToken;
/// One-time provider authorization code, exchanged server-side for a
/// refresh token so this newly linked Apple grant can be revoked when the
/// account is deleted (App Store Review Guideline 5.1.1(v)).
///
/// Optional and omitted when null: a provider that returns no code must
/// still be linkable. Without it the linked identity simply is not
/// revocable later.
@override@JsonKey(name: 'authorization_code', includeIfNull: false) final  String? authorizationCode;

/// Create a copy of LinkProviderRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LinkProviderRequestCopyWith<_LinkProviderRequest> get copyWith => __$LinkProviderRequestCopyWithImpl<_LinkProviderRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LinkProviderRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LinkProviderRequest&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.idToken, idToken) || other.idToken == idToken)&&(identical(other.authorizationCode, authorizationCode) || other.authorizationCode == authorizationCode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,provider,idToken,authorizationCode);

@override
String toString() {
  return 'LinkProviderRequest(provider: $provider, idToken: $idToken, authorizationCode: $authorizationCode)';
}


}

/// @nodoc
abstract mixin class _$LinkProviderRequestCopyWith<$Res> implements $LinkProviderRequestCopyWith<$Res> {
  factory _$LinkProviderRequestCopyWith(_LinkProviderRequest value, $Res Function(_LinkProviderRequest) _then) = __$LinkProviderRequestCopyWithImpl;
@override @useResult
$Res call({
 String provider,@JsonKey(name: 'id_token') String idToken,@JsonKey(name: 'authorization_code', includeIfNull: false) String? authorizationCode
});




}
/// @nodoc
class __$LinkProviderRequestCopyWithImpl<$Res>
    implements _$LinkProviderRequestCopyWith<$Res> {
  __$LinkProviderRequestCopyWithImpl(this._self, this._then);

  final _LinkProviderRequest _self;
  final $Res Function(_LinkProviderRequest) _then;

/// Create a copy of LinkProviderRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? provider = null,Object? idToken = null,Object? authorizationCode = freezed,}) {
  return _then(_LinkProviderRequest(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,idToken: null == idToken ? _self.idToken : idToken // ignore: cast_nullable_to_non_nullable
as String,authorizationCode: freezed == authorizationCode ? _self.authorizationCode : authorizationCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
