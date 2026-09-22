// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_session_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthSessionEntity {

/// Short-lived JWT used in the `Authorization: Bearer` header.
 String get accessToken;/// Long-lived token used to obtain a new access-token pair.
 String get refreshToken;/// Domain user associated with the authenticated session.
 UserEntity get user;/// Whether this auth exchange created a new account; refresh responses
/// always set this to false.
 bool get isNewUser;/// Whether the user has completed the onboarding flow.
 bool get hasCompletedOnboarding;/// Preferred language returned for the authenticated user.
 String get language;/// Current subscription tier and interpretation preferences.
 EntitlementEntity get entitlement;/// Post-onboarding entry mode (`journal` or `life_map`); null beforehand.
 AccessMode? get accessMode;
/// Create a copy of AuthSessionEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthSessionEntityCopyWith<AuthSessionEntity> get copyWith => _$AuthSessionEntityCopyWithImpl<AuthSessionEntity>(this as AuthSessionEntity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuthSessionEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthSessionEntity&&(identical(other.accessToken, _this.accessToken) || other.accessToken == _this.accessToken)&&(identical(other.refreshToken, _this.refreshToken) || other.refreshToken == _this.refreshToken)&&(identical(other.user, _this.user) || other.user == _this.user)&&(identical(other.isNewUser, _this.isNewUser) || other.isNewUser == _this.isNewUser)&&(identical(other.hasCompletedOnboarding, _this.hasCompletedOnboarding) || other.hasCompletedOnboarding == _this.hasCompletedOnboarding)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.entitlement, _this.entitlement) || other.entitlement == _this.entitlement)&&(identical(other.accessMode, _this.accessMode) || other.accessMode == _this.accessMode));
}


@override
int get hashCode {
  final _this = this as AuthSessionEntity;
  return Object.hash(runtimeType,_this.accessToken,_this.refreshToken,_this.user,_this.isNewUser,_this.hasCompletedOnboarding,_this.language,_this.entitlement,_this.accessMode);
}

@override
String toString() {
  final _this = this as AuthSessionEntity;
  return 'AuthSessionEntity(accessToken: ${_this.accessToken}, refreshToken: ${_this.refreshToken}, user: ${_this.user}, isNewUser: ${_this.isNewUser}, hasCompletedOnboarding: ${_this.hasCompletedOnboarding}, language: ${_this.language}, entitlement: ${_this.entitlement}, accessMode: ${_this.accessMode})';
}


}

/// @nodoc
abstract mixin class $AuthSessionEntityCopyWith<$Res>  {
  factory $AuthSessionEntityCopyWith(AuthSessionEntity value, $Res Function(AuthSessionEntity) _then) = _$AuthSessionEntityCopyWithImpl;
@useResult
$Res call({
 String accessToken, String refreshToken, UserEntity user, bool isNewUser, bool hasCompletedOnboarding, String language, EntitlementEntity entitlement, AccessMode? accessMode
});


$UserEntityCopyWith<$Res> get user;$EntitlementEntityCopyWith<$Res> get entitlement;

}
/// @nodoc
class _$AuthSessionEntityCopyWithImpl<$Res>
    implements $AuthSessionEntityCopyWith<$Res> {
  _$AuthSessionEntityCopyWithImpl(this._self, this._then);

  final AuthSessionEntity _self;
  final $Res Function(AuthSessionEntity) _then;

/// Create a copy of AuthSessionEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accessToken = null,Object? refreshToken = null,Object? user = null,Object? isNewUser = null,Object? hasCompletedOnboarding = null,Object? language = null,Object? entitlement = null,Object? accessMode = freezed,}) {
  return _then(AuthSessionEntity(
accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,refreshToken: null == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity,isNewUser: null == isNewUser ? _self.isNewUser : isNewUser // ignore: cast_nullable_to_non_nullable
as bool,hasCompletedOnboarding: null == hasCompletedOnboarding ? _self.hasCompletedOnboarding : hasCompletedOnboarding // ignore: cast_nullable_to_non_nullable
as bool,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,entitlement: null == entitlement ? _self.entitlement : entitlement // ignore: cast_nullable_to_non_nullable
as EntitlementEntity,accessMode: freezed == accessMode ? _self.accessMode : accessMode // ignore: cast_nullable_to_non_nullable
as AccessMode?,
  ));
}
/// Create a copy of AuthSessionEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserEntityCopyWith<$Res> get user {
  
  return $UserEntityCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of AuthSessionEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntitlementEntityCopyWith<$Res> get entitlement {
  
  return $EntitlementEntityCopyWith<$Res>(_self.entitlement, (value) {
    return _then(_self.copyWith(entitlement: value));
  });
}
}


/// Adds pattern-matching-related methods to [AuthSessionEntity].
extension AuthSessionEntityPatterns on AuthSessionEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthSessionEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthSessionEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthSessionEntity value)  $default,){
final _that = this;
switch (_that) {
case _AuthSessionEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthSessionEntity value)?  $default,){
final _that = this;
switch (_that) {
case _AuthSessionEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String accessToken,  String refreshToken,  UserEntity user,  bool isNewUser,  bool hasCompletedOnboarding,  String language,  EntitlementEntity entitlement,  AccessMode? accessMode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthSessionEntity() when $default != null:
return $default(_that.accessToken,_that.refreshToken,_that.user,_that.isNewUser,_that.hasCompletedOnboarding,_that.language,_that.entitlement,_that.accessMode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String accessToken,  String refreshToken,  UserEntity user,  bool isNewUser,  bool hasCompletedOnboarding,  String language,  EntitlementEntity entitlement,  AccessMode? accessMode)  $default,) {final _that = this;
switch (_that) {
case _AuthSessionEntity():
return $default(_that.accessToken,_that.refreshToken,_that.user,_that.isNewUser,_that.hasCompletedOnboarding,_that.language,_that.entitlement,_that.accessMode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String accessToken,  String refreshToken,  UserEntity user,  bool isNewUser,  bool hasCompletedOnboarding,  String language,  EntitlementEntity entitlement,  AccessMode? accessMode)?  $default,) {final _that = this;
switch (_that) {
case _AuthSessionEntity() when $default != null:
return $default(_that.accessToken,_that.refreshToken,_that.user,_that.isNewUser,_that.hasCompletedOnboarding,_that.language,_that.entitlement,_that.accessMode);case _:
  return null;

}
}

}

/// @nodoc


class _AuthSessionEntity implements AuthSessionEntity {
  const _AuthSessionEntity({required this.accessToken, required this.refreshToken, required this.user, required this.isNewUser, required this.hasCompletedOnboarding, required this.language, required this.entitlement, this.accessMode});
  

/// Short-lived JWT used in the `Authorization: Bearer` header.
@override final  String accessToken;
/// Long-lived token used to obtain a new access-token pair.
@override final  String refreshToken;
/// Domain user associated with the authenticated session.
@override final  UserEntity user;
/// Whether this auth exchange created a new account; refresh responses
/// always set this to false.
@override final  bool isNewUser;
/// Whether the user has completed the onboarding flow.
@override final  bool hasCompletedOnboarding;
/// Preferred language returned for the authenticated user.
@override final  String language;
/// Current subscription tier and interpretation preferences.
@override final  EntitlementEntity entitlement;
/// Post-onboarding entry mode (`journal` or `life_map`); null beforehand.
@override final  AccessMode? accessMode;

/// Create a copy of AuthSessionEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthSessionEntityCopyWith<_AuthSessionEntity> get copyWith => __$AuthSessionEntityCopyWithImpl<_AuthSessionEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthSessionEntity&&(identical(other.accessToken, accessToken) || other.accessToken == accessToken)&&(identical(other.refreshToken, refreshToken) || other.refreshToken == refreshToken)&&(identical(other.user, user) || other.user == user)&&(identical(other.isNewUser, isNewUser) || other.isNewUser == isNewUser)&&(identical(other.hasCompletedOnboarding, hasCompletedOnboarding) || other.hasCompletedOnboarding == hasCompletedOnboarding)&&(identical(other.language, language) || other.language == language)&&(identical(other.entitlement, entitlement) || other.entitlement == entitlement)&&(identical(other.accessMode, accessMode) || other.accessMode == accessMode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,accessToken,refreshToken,user,isNewUser,hasCompletedOnboarding,language,entitlement,accessMode);
}

@override
String toString() {
    return 'AuthSessionEntity(accessToken: $accessToken, refreshToken: $refreshToken, user: $user, isNewUser: $isNewUser, hasCompletedOnboarding: $hasCompletedOnboarding, language: $language, entitlement: $entitlement, accessMode: $accessMode)';
}


}

/// @nodoc
abstract mixin class _$AuthSessionEntityCopyWith<$Res> implements $AuthSessionEntityCopyWith<$Res> {
  factory _$AuthSessionEntityCopyWith(_AuthSessionEntity value, $Res Function(_AuthSessionEntity) _then) = __$AuthSessionEntityCopyWithImpl;
@override @useResult
$Res call({
 String accessToken, String refreshToken, UserEntity user, bool isNewUser, bool hasCompletedOnboarding, String language, EntitlementEntity entitlement, AccessMode? accessMode
});


@override $UserEntityCopyWith<$Res> get user;@override $EntitlementEntityCopyWith<$Res> get entitlement;

}
/// @nodoc
class __$AuthSessionEntityCopyWithImpl<$Res>
    implements _$AuthSessionEntityCopyWith<$Res> {
  __$AuthSessionEntityCopyWithImpl(this._self, this._then);

  final _AuthSessionEntity _self;
  final $Res Function(_AuthSessionEntity) _then;

/// Create a copy of AuthSessionEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accessToken = null,Object? refreshToken = null,Object? user = null,Object? isNewUser = null,Object? hasCompletedOnboarding = null,Object? language = null,Object? entitlement = null,Object? accessMode = freezed,}) {
  return _then(_AuthSessionEntity(
accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,refreshToken: null == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity,isNewUser: null == isNewUser ? _self.isNewUser : isNewUser // ignore: cast_nullable_to_non_nullable
as bool,hasCompletedOnboarding: null == hasCompletedOnboarding ? _self.hasCompletedOnboarding : hasCompletedOnboarding // ignore: cast_nullable_to_non_nullable
as bool,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,entitlement: null == entitlement ? _self.entitlement : entitlement // ignore: cast_nullable_to_non_nullable
as EntitlementEntity,accessMode: freezed == accessMode ? _self.accessMode : accessMode // ignore: cast_nullable_to_non_nullable
as AccessMode?,
  ));
}

/// Create a copy of AuthSessionEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserEntityCopyWith<$Res> get user {
  
  return $UserEntityCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of AuthSessionEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntitlementEntityCopyWith<$Res> get entitlement {
  
  return $EntitlementEntityCopyWith<$Res>(_self.entitlement, (value) {
    return _then(_self.copyWith(entitlement: value));
  });
}
}

// dart format on
