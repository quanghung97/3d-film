// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_session_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AuthSessionResponse {

/// Short-lived JWT used in the `Authorization: Bearer` header.
@JsonKey(name: 'access_token') String get accessToken;/// Long-lived token used to obtain a new access-token pair.
@JsonKey(name: 'refresh_token') String get refreshToken;/// Authentication scheme returned by the backend; currently `Bearer`.
@JsonKey(name: 'token_type') String get tokenType;/// Access-token lifetime in seconds.
@JsonKey(name: 'expires_in') int get expiresIn;/// User snapshot associated with the issued token pair.
 AuthUserResponse get user;/// Entitlement and interpretation-preference snapshot for the user.
 EntitlementResponse get entitlement;/// Transient onboarding readings; present only on final consent and
/// absent (empty) for login and refresh.
 List<OnboardingSignatureResponse> get signatures;
/// Create a copy of AuthSessionResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthSessionResponseCopyWith<AuthSessionResponse> get copyWith => _$AuthSessionResponseCopyWithImpl<AuthSessionResponse>(this as AuthSessionResponse, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuthSessionResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthSessionResponse&&(identical(other.accessToken, _this.accessToken) || other.accessToken == _this.accessToken)&&(identical(other.refreshToken, _this.refreshToken) || other.refreshToken == _this.refreshToken)&&(identical(other.tokenType, _this.tokenType) || other.tokenType == _this.tokenType)&&(identical(other.expiresIn, _this.expiresIn) || other.expiresIn == _this.expiresIn)&&(identical(other.user, _this.user) || other.user == _this.user)&&(identical(other.entitlement, _this.entitlement) || other.entitlement == _this.entitlement)&&const DeepCollectionEquality().equals(other.signatures, _this.signatures));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AuthSessionResponse;
  return Object.hash(runtimeType,_this.accessToken,_this.refreshToken,_this.tokenType,_this.expiresIn,_this.user,_this.entitlement,const DeepCollectionEquality().hash(_this.signatures));
}



}

/// @nodoc
abstract mixin class $AuthSessionResponseCopyWith<$Res>  {
  factory $AuthSessionResponseCopyWith(AuthSessionResponse value, $Res Function(AuthSessionResponse) _then) = _$AuthSessionResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'access_token') String accessToken,@JsonKey(name: 'refresh_token') String refreshToken,@JsonKey(name: 'token_type') String tokenType,@JsonKey(name: 'expires_in') int expiresIn, AuthUserResponse user, EntitlementResponse entitlement, List<OnboardingSignatureResponse> signatures
});


$AuthUserResponseCopyWith<$Res> get user;$EntitlementResponseCopyWith<$Res> get entitlement;

}
/// @nodoc
class _$AuthSessionResponseCopyWithImpl<$Res>
    implements $AuthSessionResponseCopyWith<$Res> {
  _$AuthSessionResponseCopyWithImpl(this._self, this._then);

  final AuthSessionResponse _self;
  final $Res Function(AuthSessionResponse) _then;

/// Create a copy of AuthSessionResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accessToken = null,Object? refreshToken = null,Object? tokenType = null,Object? expiresIn = null,Object? user = null,Object? entitlement = null,Object? signatures = null,}) {
  return _then(AuthSessionResponse(
accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,refreshToken: null == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String,tokenType: null == tokenType ? _self.tokenType : tokenType // ignore: cast_nullable_to_non_nullable
as String,expiresIn: null == expiresIn ? _self.expiresIn : expiresIn // ignore: cast_nullable_to_non_nullable
as int,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AuthUserResponse,entitlement: null == entitlement ? _self.entitlement : entitlement // ignore: cast_nullable_to_non_nullable
as EntitlementResponse,signatures: null == signatures ? _self.signatures : signatures // ignore: cast_nullable_to_non_nullable
as List<OnboardingSignatureResponse>,
  ));
}
/// Create a copy of AuthSessionResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthUserResponseCopyWith<$Res> get user {
  
  return $AuthUserResponseCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of AuthSessionResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntitlementResponseCopyWith<$Res> get entitlement {
  
  return $EntitlementResponseCopyWith<$Res>(_self.entitlement, (value) {
    return _then(_self.copyWith(entitlement: value));
  });
}
}


/// Adds pattern-matching-related methods to [AuthSessionResponse].
extension AuthSessionResponsePatterns on AuthSessionResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthSessionResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthSessionResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthSessionResponse value)  $default,){
final _that = this;
switch (_that) {
case _AuthSessionResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthSessionResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AuthSessionResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'access_token')  String accessToken, @JsonKey(name: 'refresh_token')  String refreshToken, @JsonKey(name: 'token_type')  String tokenType, @JsonKey(name: 'expires_in')  int expiresIn,  AuthUserResponse user,  EntitlementResponse entitlement,  List<OnboardingSignatureResponse> signatures)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthSessionResponse() when $default != null:
return $default(_that.accessToken,_that.refreshToken,_that.tokenType,_that.expiresIn,_that.user,_that.entitlement,_that.signatures);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'access_token')  String accessToken, @JsonKey(name: 'refresh_token')  String refreshToken, @JsonKey(name: 'token_type')  String tokenType, @JsonKey(name: 'expires_in')  int expiresIn,  AuthUserResponse user,  EntitlementResponse entitlement,  List<OnboardingSignatureResponse> signatures)  $default,) {final _that = this;
switch (_that) {
case _AuthSessionResponse():
return $default(_that.accessToken,_that.refreshToken,_that.tokenType,_that.expiresIn,_that.user,_that.entitlement,_that.signatures);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'access_token')  String accessToken, @JsonKey(name: 'refresh_token')  String refreshToken, @JsonKey(name: 'token_type')  String tokenType, @JsonKey(name: 'expires_in')  int expiresIn,  AuthUserResponse user,  EntitlementResponse entitlement,  List<OnboardingSignatureResponse> signatures)?  $default,) {final _that = this;
switch (_that) {
case _AuthSessionResponse() when $default != null:
return $default(_that.accessToken,_that.refreshToken,_that.tokenType,_that.expiresIn,_that.user,_that.entitlement,_that.signatures);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _AuthSessionResponse extends AuthSessionResponse {
  const _AuthSessionResponse({@JsonKey(name: 'access_token') required this.accessToken, @JsonKey(name: 'refresh_token') required this.refreshToken, @JsonKey(name: 'token_type') required this.tokenType, @JsonKey(name: 'expires_in') required this.expiresIn, required this.user, required this.entitlement,  List<OnboardingSignatureResponse> signatures = const <OnboardingSignatureResponse>[]}): _signatures = signatures,super._();
  factory _AuthSessionResponse.fromJson(Map<String, dynamic> json) => _$AuthSessionResponseFromJson(json);

/// Short-lived JWT used in the `Authorization: Bearer` header.
@override@JsonKey(name: 'access_token') final  String accessToken;
/// Long-lived token used to obtain a new access-token pair.
@override@JsonKey(name: 'refresh_token') final  String refreshToken;
/// Authentication scheme returned by the backend; currently `Bearer`.
@override@JsonKey(name: 'token_type') final  String tokenType;
/// Access-token lifetime in seconds.
@override@JsonKey(name: 'expires_in') final  int expiresIn;
/// User snapshot associated with the issued token pair.
@override final  AuthUserResponse user;
/// Entitlement and interpretation-preference snapshot for the user.
@override final  EntitlementResponse entitlement;
/// Transient onboarding readings; present only on final consent and
/// absent (empty) for login and refresh.
 final  List<OnboardingSignatureResponse> _signatures;
/// Transient onboarding readings; present only on final consent and
/// absent (empty) for login and refresh.
@override@JsonKey() List<OnboardingSignatureResponse> get signatures {
  if (_signatures is EqualUnmodifiableListView) return _signatures;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_signatures);
}


/// Create a copy of AuthSessionResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthSessionResponseCopyWith<_AuthSessionResponse> get copyWith => __$AuthSessionResponseCopyWithImpl<_AuthSessionResponse>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthSessionResponse&&(identical(other.accessToken, accessToken) || other.accessToken == accessToken)&&(identical(other.refreshToken, refreshToken) || other.refreshToken == refreshToken)&&(identical(other.tokenType, tokenType) || other.tokenType == tokenType)&&(identical(other.expiresIn, expiresIn) || other.expiresIn == expiresIn)&&(identical(other.user, user) || other.user == user)&&(identical(other.entitlement, entitlement) || other.entitlement == entitlement)&&const DeepCollectionEquality().equals(other.signatures, _signatures));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accessToken,refreshToken,tokenType,expiresIn,user,entitlement,const DeepCollectionEquality().hash(_signatures));
}



}

/// @nodoc
abstract mixin class _$AuthSessionResponseCopyWith<$Res> implements $AuthSessionResponseCopyWith<$Res> {
  factory _$AuthSessionResponseCopyWith(_AuthSessionResponse value, $Res Function(_AuthSessionResponse) _then) = __$AuthSessionResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'access_token') String accessToken,@JsonKey(name: 'refresh_token') String refreshToken,@JsonKey(name: 'token_type') String tokenType,@JsonKey(name: 'expires_in') int expiresIn, AuthUserResponse user, EntitlementResponse entitlement, List<OnboardingSignatureResponse> signatures
});


@override $AuthUserResponseCopyWith<$Res> get user;@override $EntitlementResponseCopyWith<$Res> get entitlement;

}
/// @nodoc
class __$AuthSessionResponseCopyWithImpl<$Res>
    implements _$AuthSessionResponseCopyWith<$Res> {
  __$AuthSessionResponseCopyWithImpl(this._self, this._then);

  final _AuthSessionResponse _self;
  final $Res Function(_AuthSessionResponse) _then;

/// Create a copy of AuthSessionResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accessToken = null,Object? refreshToken = null,Object? tokenType = null,Object? expiresIn = null,Object? user = null,Object? entitlement = null,Object? signatures = null,}) {
  return _then(_AuthSessionResponse(
accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,refreshToken: null == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String,tokenType: null == tokenType ? _self.tokenType : tokenType // ignore: cast_nullable_to_non_nullable
as String,expiresIn: null == expiresIn ? _self.expiresIn : expiresIn // ignore: cast_nullable_to_non_nullable
as int,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AuthUserResponse,entitlement: null == entitlement ? _self.entitlement : entitlement // ignore: cast_nullable_to_non_nullable
as EntitlementResponse,signatures: null == signatures ? _self._signatures : signatures // ignore: cast_nullable_to_non_nullable
as List<OnboardingSignatureResponse>,
  ));
}

/// Create a copy of AuthSessionResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthUserResponseCopyWith<$Res> get user {
  
  return $AuthUserResponseCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of AuthSessionResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntitlementResponseCopyWith<$Res> get entitlement {
  
  return $EntitlementResponseCopyWith<$Res>(_self.entitlement, (value) {
    return _then(_self.copyWith(entitlement: value));
  });
}
}

// dart format on
