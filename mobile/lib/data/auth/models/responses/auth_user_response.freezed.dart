// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_user_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AuthUserResponse {

/// Stable user identifier assigned by the backend.
@JsonKey(name: 'user_id') String get userId;/// True when this social-auth request created the user account.
@JsonKey(name: 'is_new_user') bool get isNewUser;/// True after the user has completed the onboarding flow.
@JsonKey(name: 'has_completed_onboarding') bool get hasCompletedOnboarding;/// Preferred language stored for the user.
 String get language;/// User-facing display name, when the provider/account has one.
 String? get name;/// Profile image URL, when the provider/account has one.
@JsonKey(name: 'avatar_url') String? get avatarUrl;/// Entry mode selected during onboarding (`journal` or `life_map`).
/// Null means the user has not selected an access mode yet.
@JsonKey(name: 'access_mode') String? get accessMode;
/// Create a copy of AuthUserResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthUserResponseCopyWith<AuthUserResponse> get copyWith => _$AuthUserResponseCopyWithImpl<AuthUserResponse>(this as AuthUserResponse, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthUserResponse&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.isNewUser, isNewUser) || other.isNewUser == isNewUser)&&(identical(other.hasCompletedOnboarding, hasCompletedOnboarding) || other.hasCompletedOnboarding == hasCompletedOnboarding)&&(identical(other.language, language) || other.language == language)&&(identical(other.name, name) || other.name == name)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.accessMode, accessMode) || other.accessMode == accessMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,isNewUser,hasCompletedOnboarding,language,name,avatarUrl,accessMode);

@override
String toString() {
  return 'AuthUserResponse(userId: $userId, isNewUser: $isNewUser, hasCompletedOnboarding: $hasCompletedOnboarding, language: $language, name: $name, avatarUrl: $avatarUrl, accessMode: $accessMode)';
}


}

/// @nodoc
abstract mixin class $AuthUserResponseCopyWith<$Res>  {
  factory $AuthUserResponseCopyWith(AuthUserResponse value, $Res Function(AuthUserResponse) _then) = _$AuthUserResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'is_new_user') bool isNewUser,@JsonKey(name: 'has_completed_onboarding') bool hasCompletedOnboarding, String language, String? name,@JsonKey(name: 'avatar_url') String? avatarUrl,@JsonKey(name: 'access_mode') String? accessMode
});




}
/// @nodoc
class _$AuthUserResponseCopyWithImpl<$Res>
    implements $AuthUserResponseCopyWith<$Res> {
  _$AuthUserResponseCopyWithImpl(this._self, this._then);

  final AuthUserResponse _self;
  final $Res Function(AuthUserResponse) _then;

/// Create a copy of AuthUserResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? isNewUser = null,Object? hasCompletedOnboarding = null,Object? language = null,Object? name = freezed,Object? avatarUrl = freezed,Object? accessMode = freezed,}) {
  return _then(_self.copyWith(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,isNewUser: null == isNewUser ? _self.isNewUser : isNewUser // ignore: cast_nullable_to_non_nullable
as bool,hasCompletedOnboarding: null == hasCompletedOnboarding ? _self.hasCompletedOnboarding : hasCompletedOnboarding // ignore: cast_nullable_to_non_nullable
as bool,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,accessMode: freezed == accessMode ? _self.accessMode : accessMode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AuthUserResponse].
extension AuthUserResponsePatterns on AuthUserResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthUserResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthUserResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthUserResponse value)  $default,){
final _that = this;
switch (_that) {
case _AuthUserResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthUserResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AuthUserResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'is_new_user')  bool isNewUser, @JsonKey(name: 'has_completed_onboarding')  bool hasCompletedOnboarding,  String language,  String? name, @JsonKey(name: 'avatar_url')  String? avatarUrl, @JsonKey(name: 'access_mode')  String? accessMode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthUserResponse() when $default != null:
return $default(_that.userId,_that.isNewUser,_that.hasCompletedOnboarding,_that.language,_that.name,_that.avatarUrl,_that.accessMode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'is_new_user')  bool isNewUser, @JsonKey(name: 'has_completed_onboarding')  bool hasCompletedOnboarding,  String language,  String? name, @JsonKey(name: 'avatar_url')  String? avatarUrl, @JsonKey(name: 'access_mode')  String? accessMode)  $default,) {final _that = this;
switch (_that) {
case _AuthUserResponse():
return $default(_that.userId,_that.isNewUser,_that.hasCompletedOnboarding,_that.language,_that.name,_that.avatarUrl,_that.accessMode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'user_id')  String userId, @JsonKey(name: 'is_new_user')  bool isNewUser, @JsonKey(name: 'has_completed_onboarding')  bool hasCompletedOnboarding,  String language,  String? name, @JsonKey(name: 'avatar_url')  String? avatarUrl, @JsonKey(name: 'access_mode')  String? accessMode)?  $default,) {final _that = this;
switch (_that) {
case _AuthUserResponse() when $default != null:
return $default(_that.userId,_that.isNewUser,_that.hasCompletedOnboarding,_that.language,_that.name,_that.avatarUrl,_that.accessMode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _AuthUserResponse implements AuthUserResponse {
  const _AuthUserResponse({@JsonKey(name: 'user_id') required this.userId, @JsonKey(name: 'is_new_user') required this.isNewUser, @JsonKey(name: 'has_completed_onboarding') required this.hasCompletedOnboarding, required this.language, this.name, @JsonKey(name: 'avatar_url') this.avatarUrl, @JsonKey(name: 'access_mode') this.accessMode});
  factory _AuthUserResponse.fromJson(Map<String, dynamic> json) => _$AuthUserResponseFromJson(json);

/// Stable user identifier assigned by the backend.
@override@JsonKey(name: 'user_id') final  String userId;
/// True when this social-auth request created the user account.
@override@JsonKey(name: 'is_new_user') final  bool isNewUser;
/// True after the user has completed the onboarding flow.
@override@JsonKey(name: 'has_completed_onboarding') final  bool hasCompletedOnboarding;
/// Preferred language stored for the user.
@override final  String language;
/// User-facing display name, when the provider/account has one.
@override final  String? name;
/// Profile image URL, when the provider/account has one.
@override@JsonKey(name: 'avatar_url') final  String? avatarUrl;
/// Entry mode selected during onboarding (`journal` or `life_map`).
/// Null means the user has not selected an access mode yet.
@override@JsonKey(name: 'access_mode') final  String? accessMode;

/// Create a copy of AuthUserResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthUserResponseCopyWith<_AuthUserResponse> get copyWith => __$AuthUserResponseCopyWithImpl<_AuthUserResponse>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthUserResponse&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.isNewUser, isNewUser) || other.isNewUser == isNewUser)&&(identical(other.hasCompletedOnboarding, hasCompletedOnboarding) || other.hasCompletedOnboarding == hasCompletedOnboarding)&&(identical(other.language, language) || other.language == language)&&(identical(other.name, name) || other.name == name)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.accessMode, accessMode) || other.accessMode == accessMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,isNewUser,hasCompletedOnboarding,language,name,avatarUrl,accessMode);

@override
String toString() {
  return 'AuthUserResponse(userId: $userId, isNewUser: $isNewUser, hasCompletedOnboarding: $hasCompletedOnboarding, language: $language, name: $name, avatarUrl: $avatarUrl, accessMode: $accessMode)';
}


}

/// @nodoc
abstract mixin class _$AuthUserResponseCopyWith<$Res> implements $AuthUserResponseCopyWith<$Res> {
  factory _$AuthUserResponseCopyWith(_AuthUserResponse value, $Res Function(_AuthUserResponse) _then) = __$AuthUserResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'user_id') String userId,@JsonKey(name: 'is_new_user') bool isNewUser,@JsonKey(name: 'has_completed_onboarding') bool hasCompletedOnboarding, String language, String? name,@JsonKey(name: 'avatar_url') String? avatarUrl,@JsonKey(name: 'access_mode') String? accessMode
});




}
/// @nodoc
class __$AuthUserResponseCopyWithImpl<$Res>
    implements _$AuthUserResponseCopyWith<$Res> {
  __$AuthUserResponseCopyWithImpl(this._self, this._then);

  final _AuthUserResponse _self;
  final $Res Function(_AuthUserResponse) _then;

/// Create a copy of AuthUserResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? isNewUser = null,Object? hasCompletedOnboarding = null,Object? language = null,Object? name = freezed,Object? avatarUrl = freezed,Object? accessMode = freezed,}) {
  return _then(_AuthUserResponse(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,isNewUser: null == isNewUser ? _self.isNewUser : isNewUser // ignore: cast_nullable_to_non_nullable
as bool,hasCompletedOnboarding: null == hasCompletedOnboarding ? _self.hasCompletedOnboarding : hasCompletedOnboarding // ignore: cast_nullable_to_non_nullable
as bool,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,accessMode: freezed == accessMode ? _self.accessMode : accessMode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
