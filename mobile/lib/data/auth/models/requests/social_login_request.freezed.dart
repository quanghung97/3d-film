// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'social_login_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SocialLoginRequest {

/// Identity provider that issued [idToken], serialized as its exact wire
/// value (`apple`, `google`, or `facebook`).
 SocialAuthProvider get provider;/// Identity token issued by the provider, encoded as `id_token`.
@JsonKey(name: 'id_token') String get idToken;/// Preferred language code for this session.
 String get language;/// Optional IANA timezone of the client; null when unavailable.
 String? get timezone;/// Persistent per-installation UUID, sent as `installationId` when set.
@JsonKey(includeIfNull: false) String? get installationId;/// One-time provider authorization code (Google `serverAuthCode`, Apple
/// `authorizationCode`). The backend exchanges it server-side for a
/// provider refresh token so this sign-in's grant can later be revoked.
/// Optional; omitted from the request body entirely when the provider
/// SDK did not return one.
@JsonKey(name: 'authorization_code', includeIfNull: false) String? get authorizationCode;/// Display name captured during native sign-in, sent only as a fallback
/// for a provider that withholds the name from its verified token. Apple
/// exposes `givenName`/`familyName` on the FIRST authorization only, so
/// without this the backend has no name to store for an Apple account.
/// Omitted from the body entirely when absent: the backend validates with
/// `forbidNonWhitelisted`, so an explicit null would be rejected.
@JsonKey(name: 'full_name', includeIfNull: false) String? get fullName;/// Explicit consent to cancel pending deletion; absent on ordinary sign-in.
@JsonKey(name: 'reactivate_account', includeIfNull: false) bool? get reactivateAccount;
/// Create a copy of SocialLoginRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SocialLoginRequestCopyWith<SocialLoginRequest> get copyWith => _$SocialLoginRequestCopyWithImpl<SocialLoginRequest>(this as SocialLoginRequest, _$identity);

  /// Serializes this SocialLoginRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SocialLoginRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SocialLoginRequest&&(identical(other.provider, _this.provider) || other.provider == _this.provider)&&(identical(other.idToken, _this.idToken) || other.idToken == _this.idToken)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.installationId, _this.installationId) || other.installationId == _this.installationId)&&(identical(other.authorizationCode, _this.authorizationCode) || other.authorizationCode == _this.authorizationCode)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.reactivateAccount, _this.reactivateAccount) || other.reactivateAccount == _this.reactivateAccount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SocialLoginRequest;
  return Object.hash(runtimeType,_this.provider,_this.idToken,_this.language,_this.timezone,_this.installationId,_this.authorizationCode,_this.fullName,_this.reactivateAccount);
}



}

/// @nodoc
abstract mixin class $SocialLoginRequestCopyWith<$Res>  {
  factory $SocialLoginRequestCopyWith(SocialLoginRequest value, $Res Function(SocialLoginRequest) _then) = _$SocialLoginRequestCopyWithImpl;
@useResult
$Res call({
 SocialAuthProvider provider,@JsonKey(name: 'id_token') String idToken, String language, String? timezone,@JsonKey(includeIfNull: false) String? installationId,@JsonKey(name: 'authorization_code', includeIfNull: false) String? authorizationCode,@JsonKey(name: 'full_name', includeIfNull: false) String? fullName,@JsonKey(name: 'reactivate_account', includeIfNull: false) bool? reactivateAccount
});




}
/// @nodoc
class _$SocialLoginRequestCopyWithImpl<$Res>
    implements $SocialLoginRequestCopyWith<$Res> {
  _$SocialLoginRequestCopyWithImpl(this._self, this._then);

  final SocialLoginRequest _self;
  final $Res Function(SocialLoginRequest) _then;

/// Create a copy of SocialLoginRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? provider = null,Object? idToken = null,Object? language = null,Object? timezone = freezed,Object? installationId = freezed,Object? authorizationCode = freezed,Object? fullName = freezed,Object? reactivateAccount = freezed,}) {
  return _then(SocialLoginRequest(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as SocialAuthProvider,idToken: null == idToken ? _self.idToken : idToken // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,installationId: freezed == installationId ? _self.installationId : installationId // ignore: cast_nullable_to_non_nullable
as String?,authorizationCode: freezed == authorizationCode ? _self.authorizationCode : authorizationCode // ignore: cast_nullable_to_non_nullable
as String?,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,reactivateAccount: freezed == reactivateAccount ? _self.reactivateAccount : reactivateAccount // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [SocialLoginRequest].
extension SocialLoginRequestPatterns on SocialLoginRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SocialLoginRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SocialLoginRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SocialLoginRequest value)  $default,){
final _that = this;
switch (_that) {
case _SocialLoginRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SocialLoginRequest value)?  $default,){
final _that = this;
switch (_that) {
case _SocialLoginRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SocialAuthProvider provider, @JsonKey(name: 'id_token')  String idToken,  String language,  String? timezone, @JsonKey(includeIfNull: false)  String? installationId, @JsonKey(name: 'authorization_code', includeIfNull: false)  String? authorizationCode, @JsonKey(name: 'full_name', includeIfNull: false)  String? fullName, @JsonKey(name: 'reactivate_account', includeIfNull: false)  bool? reactivateAccount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SocialLoginRequest() when $default != null:
return $default(_that.provider,_that.idToken,_that.language,_that.timezone,_that.installationId,_that.authorizationCode,_that.fullName,_that.reactivateAccount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SocialAuthProvider provider, @JsonKey(name: 'id_token')  String idToken,  String language,  String? timezone, @JsonKey(includeIfNull: false)  String? installationId, @JsonKey(name: 'authorization_code', includeIfNull: false)  String? authorizationCode, @JsonKey(name: 'full_name', includeIfNull: false)  String? fullName, @JsonKey(name: 'reactivate_account', includeIfNull: false)  bool? reactivateAccount)  $default,) {final _that = this;
switch (_that) {
case _SocialLoginRequest():
return $default(_that.provider,_that.idToken,_that.language,_that.timezone,_that.installationId,_that.authorizationCode,_that.fullName,_that.reactivateAccount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SocialAuthProvider provider, @JsonKey(name: 'id_token')  String idToken,  String language,  String? timezone, @JsonKey(includeIfNull: false)  String? installationId, @JsonKey(name: 'authorization_code', includeIfNull: false)  String? authorizationCode, @JsonKey(name: 'full_name', includeIfNull: false)  String? fullName, @JsonKey(name: 'reactivate_account', includeIfNull: false)  bool? reactivateAccount)?  $default,) {final _that = this;
switch (_that) {
case _SocialLoginRequest() when $default != null:
return $default(_that.provider,_that.idToken,_that.language,_that.timezone,_that.installationId,_that.authorizationCode,_that.fullName,_that.reactivateAccount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SocialLoginRequest extends SocialLoginRequest {
  const _SocialLoginRequest({required this.provider, @JsonKey(name: 'id_token') required this.idToken, required this.language, this.timezone, @JsonKey(includeIfNull: false) this.installationId, @JsonKey(name: 'authorization_code', includeIfNull: false) this.authorizationCode, @JsonKey(name: 'full_name', includeIfNull: false) this.fullName, @JsonKey(name: 'reactivate_account', includeIfNull: false) this.reactivateAccount}): super._();
  factory _SocialLoginRequest.fromJson(Map<String, dynamic> json) => _$SocialLoginRequestFromJson(json);

/// Identity provider that issued [idToken], serialized as its exact wire
/// value (`apple`, `google`, or `facebook`).
@override final  SocialAuthProvider provider;
/// Identity token issued by the provider, encoded as `id_token`.
@override@JsonKey(name: 'id_token') final  String idToken;
/// Preferred language code for this session.
@override final  String language;
/// Optional IANA timezone of the client; null when unavailable.
@override final  String? timezone;
/// Persistent per-installation UUID, sent as `installationId` when set.
@override@JsonKey(includeIfNull: false) final  String? installationId;
/// One-time provider authorization code (Google `serverAuthCode`, Apple
/// `authorizationCode`). The backend exchanges it server-side for a
/// provider refresh token so this sign-in's grant can later be revoked.
/// Optional; omitted from the request body entirely when the provider
/// SDK did not return one.
@override@JsonKey(name: 'authorization_code', includeIfNull: false) final  String? authorizationCode;
/// Display name captured during native sign-in, sent only as a fallback
/// for a provider that withholds the name from its verified token. Apple
/// exposes `givenName`/`familyName` on the FIRST authorization only, so
/// without this the backend has no name to store for an Apple account.
/// Omitted from the body entirely when absent: the backend validates with
/// `forbidNonWhitelisted`, so an explicit null would be rejected.
@override@JsonKey(name: 'full_name', includeIfNull: false) final  String? fullName;
/// Explicit consent to cancel pending deletion; absent on ordinary sign-in.
@override@JsonKey(name: 'reactivate_account', includeIfNull: false) final  bool? reactivateAccount;

/// Create a copy of SocialLoginRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SocialLoginRequestCopyWith<_SocialLoginRequest> get copyWith => __$SocialLoginRequestCopyWithImpl<_SocialLoginRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SocialLoginRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SocialLoginRequest&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.idToken, idToken) || other.idToken == idToken)&&(identical(other.language, language) || other.language == language)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.installationId, installationId) || other.installationId == installationId)&&(identical(other.authorizationCode, authorizationCode) || other.authorizationCode == authorizationCode)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.reactivateAccount, reactivateAccount) || other.reactivateAccount == reactivateAccount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,provider,idToken,language,timezone,installationId,authorizationCode,fullName,reactivateAccount);
}



}

/// @nodoc
abstract mixin class _$SocialLoginRequestCopyWith<$Res> implements $SocialLoginRequestCopyWith<$Res> {
  factory _$SocialLoginRequestCopyWith(_SocialLoginRequest value, $Res Function(_SocialLoginRequest) _then) = __$SocialLoginRequestCopyWithImpl;
@override @useResult
$Res call({
 SocialAuthProvider provider,@JsonKey(name: 'id_token') String idToken, String language, String? timezone,@JsonKey(includeIfNull: false) String? installationId,@JsonKey(name: 'authorization_code', includeIfNull: false) String? authorizationCode,@JsonKey(name: 'full_name', includeIfNull: false) String? fullName,@JsonKey(name: 'reactivate_account', includeIfNull: false) bool? reactivateAccount
});




}
/// @nodoc
class __$SocialLoginRequestCopyWithImpl<$Res>
    implements _$SocialLoginRequestCopyWith<$Res> {
  __$SocialLoginRequestCopyWithImpl(this._self, this._then);

  final _SocialLoginRequest _self;
  final $Res Function(_SocialLoginRequest) _then;

/// Create a copy of SocialLoginRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? provider = null,Object? idToken = null,Object? language = null,Object? timezone = freezed,Object? installationId = freezed,Object? authorizationCode = freezed,Object? fullName = freezed,Object? reactivateAccount = freezed,}) {
  return _then(_SocialLoginRequest(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as SocialAuthProvider,idToken: null == idToken ? _self.idToken : idToken // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,installationId: freezed == installationId ? _self.installationId : installationId // ignore: cast_nullable_to_non_nullable
as String?,authorizationCode: freezed == authorizationCode ? _self.authorizationCode : authorizationCode // ignore: cast_nullable_to_non_nullable
as String?,fullName: freezed == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String?,reactivateAccount: freezed == reactivateAccount ? _self.reactivateAccount : reactivateAccount // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
