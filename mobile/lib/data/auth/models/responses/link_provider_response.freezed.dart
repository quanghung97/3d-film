// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'link_provider_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LinkProviderResponse {

/// The provider that is now attached: `apple`, `google`, or `facebook`.
 String get provider;/// The provider's stable subject for this user. Together with [provider]
/// this is the identity the backend treats as the source of truth for
/// "same account" — never the email.
@JsonKey(name: 'provider_user_id') String get providerUserId;/// True when this exact identity was already attached, so the call changed
/// nothing. Not an error: linking is idempotent.
@JsonKey(name: 'already_linked') bool get alreadyLinked;
/// Create a copy of LinkProviderResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinkProviderResponseCopyWith<LinkProviderResponse> get copyWith => _$LinkProviderResponseCopyWithImpl<LinkProviderResponse>(this as LinkProviderResponse, _$identity);

  /// Serializes this LinkProviderResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LinkProviderResponse&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.providerUserId, providerUserId) || other.providerUserId == providerUserId)&&(identical(other.alreadyLinked, alreadyLinked) || other.alreadyLinked == alreadyLinked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,provider,providerUserId,alreadyLinked);

@override
String toString() {
  return 'LinkProviderResponse(provider: $provider, providerUserId: $providerUserId, alreadyLinked: $alreadyLinked)';
}


}

/// @nodoc
abstract mixin class $LinkProviderResponseCopyWith<$Res>  {
  factory $LinkProviderResponseCopyWith(LinkProviderResponse value, $Res Function(LinkProviderResponse) _then) = _$LinkProviderResponseCopyWithImpl;
@useResult
$Res call({
 String provider,@JsonKey(name: 'provider_user_id') String providerUserId,@JsonKey(name: 'already_linked') bool alreadyLinked
});




}
/// @nodoc
class _$LinkProviderResponseCopyWithImpl<$Res>
    implements $LinkProviderResponseCopyWith<$Res> {
  _$LinkProviderResponseCopyWithImpl(this._self, this._then);

  final LinkProviderResponse _self;
  final $Res Function(LinkProviderResponse) _then;

/// Create a copy of LinkProviderResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? provider = null,Object? providerUserId = null,Object? alreadyLinked = null,}) {
  return _then(_self.copyWith(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,providerUserId: null == providerUserId ? _self.providerUserId : providerUserId // ignore: cast_nullable_to_non_nullable
as String,alreadyLinked: null == alreadyLinked ? _self.alreadyLinked : alreadyLinked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [LinkProviderResponse].
extension LinkProviderResponsePatterns on LinkProviderResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LinkProviderResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LinkProviderResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LinkProviderResponse value)  $default,){
final _that = this;
switch (_that) {
case _LinkProviderResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LinkProviderResponse value)?  $default,){
final _that = this;
switch (_that) {
case _LinkProviderResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String provider, @JsonKey(name: 'provider_user_id')  String providerUserId, @JsonKey(name: 'already_linked')  bool alreadyLinked)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LinkProviderResponse() when $default != null:
return $default(_that.provider,_that.providerUserId,_that.alreadyLinked);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String provider, @JsonKey(name: 'provider_user_id')  String providerUserId, @JsonKey(name: 'already_linked')  bool alreadyLinked)  $default,) {final _that = this;
switch (_that) {
case _LinkProviderResponse():
return $default(_that.provider,_that.providerUserId,_that.alreadyLinked);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String provider, @JsonKey(name: 'provider_user_id')  String providerUserId, @JsonKey(name: 'already_linked')  bool alreadyLinked)?  $default,) {final _that = this;
switch (_that) {
case _LinkProviderResponse() when $default != null:
return $default(_that.provider,_that.providerUserId,_that.alreadyLinked);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LinkProviderResponse implements LinkProviderResponse {
  const _LinkProviderResponse({required this.provider, @JsonKey(name: 'provider_user_id') required this.providerUserId, @JsonKey(name: 'already_linked') required this.alreadyLinked});
  factory _LinkProviderResponse.fromJson(Map<String, dynamic> json) => _$LinkProviderResponseFromJson(json);

/// The provider that is now attached: `apple`, `google`, or `facebook`.
@override final  String provider;
/// The provider's stable subject for this user. Together with [provider]
/// this is the identity the backend treats as the source of truth for
/// "same account" — never the email.
@override@JsonKey(name: 'provider_user_id') final  String providerUserId;
/// True when this exact identity was already attached, so the call changed
/// nothing. Not an error: linking is idempotent.
@override@JsonKey(name: 'already_linked') final  bool alreadyLinked;

/// Create a copy of LinkProviderResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LinkProviderResponseCopyWith<_LinkProviderResponse> get copyWith => __$LinkProviderResponseCopyWithImpl<_LinkProviderResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LinkProviderResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LinkProviderResponse&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.providerUserId, providerUserId) || other.providerUserId == providerUserId)&&(identical(other.alreadyLinked, alreadyLinked) || other.alreadyLinked == alreadyLinked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,provider,providerUserId,alreadyLinked);

@override
String toString() {
  return 'LinkProviderResponse(provider: $provider, providerUserId: $providerUserId, alreadyLinked: $alreadyLinked)';
}


}

/// @nodoc
abstract mixin class _$LinkProviderResponseCopyWith<$Res> implements $LinkProviderResponseCopyWith<$Res> {
  factory _$LinkProviderResponseCopyWith(_LinkProviderResponse value, $Res Function(_LinkProviderResponse) _then) = __$LinkProviderResponseCopyWithImpl;
@override @useResult
$Res call({
 String provider,@JsonKey(name: 'provider_user_id') String providerUserId,@JsonKey(name: 'already_linked') bool alreadyLinked
});




}
/// @nodoc
class __$LinkProviderResponseCopyWithImpl<$Res>
    implements _$LinkProviderResponseCopyWith<$Res> {
  __$LinkProviderResponseCopyWithImpl(this._self, this._then);

  final _LinkProviderResponse _self;
  final $Res Function(_LinkProviderResponse) _then;

/// Create a copy of LinkProviderResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? provider = null,Object? providerUserId = null,Object? alreadyLinked = null,}) {
  return _then(_LinkProviderResponse(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,providerUserId: null == providerUserId ? _self.providerUserId : providerUserId // ignore: cast_nullable_to_non_nullable
as String,alreadyLinked: null == alreadyLinked ? _self.alreadyLinked : alreadyLinked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
