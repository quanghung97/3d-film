// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'login_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LoginEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LoginEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LoginEvent()';
}


}

/// @nodoc
class $LoginEventCopyWith<$Res>  {
$LoginEventCopyWith(LoginEvent _, $Res Function(LoginEvent) __);
}


/// Adds pattern-matching-related methods to [LoginEvent].
extension LoginEventPatterns on LoginEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LoginSocialRequested value)?  socialRequested,TResult Function( LoginReactivationChosen value)?  reactivationChosen,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LoginSocialRequested() when socialRequested != null:
return socialRequested(_that);case LoginReactivationChosen() when reactivationChosen != null:
return reactivationChosen(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LoginSocialRequested value)  socialRequested,required TResult Function( LoginReactivationChosen value)  reactivationChosen,}){
final _that = this;
switch (_that) {
case LoginSocialRequested():
return socialRequested(_that);case LoginReactivationChosen():
return reactivationChosen(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LoginSocialRequested value)?  socialRequested,TResult? Function( LoginReactivationChosen value)?  reactivationChosen,}){
final _that = this;
switch (_that) {
case LoginSocialRequested() when socialRequested != null:
return socialRequested(_that);case LoginReactivationChosen() when reactivationChosen != null:
return reactivationChosen(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( SocialAuthProvider provider,  String language,  String? timezone)?  socialRequested,TResult Function( bool reactivate)?  reactivationChosen,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LoginSocialRequested() when socialRequested != null:
return socialRequested(_that.provider,_that.language,_that.timezone);case LoginReactivationChosen() when reactivationChosen != null:
return reactivationChosen(_that.reactivate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( SocialAuthProvider provider,  String language,  String? timezone)  socialRequested,required TResult Function( bool reactivate)  reactivationChosen,}) {final _that = this;
switch (_that) {
case LoginSocialRequested():
return socialRequested(_that.provider,_that.language,_that.timezone);case LoginReactivationChosen():
return reactivationChosen(_that.reactivate);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( SocialAuthProvider provider,  String language,  String? timezone)?  socialRequested,TResult? Function( bool reactivate)?  reactivationChosen,}) {final _that = this;
switch (_that) {
case LoginSocialRequested() when socialRequested != null:
return socialRequested(_that.provider,_that.language,_that.timezone);case LoginReactivationChosen() when reactivationChosen != null:
return reactivationChosen(_that.reactivate);case _:
  return null;

}
}

}

/// @nodoc


class LoginSocialRequested implements LoginEvent {
  const LoginSocialRequested({required this.provider, required this.language, this.timezone});
  

 final  SocialAuthProvider provider;
 final  String language;
 final  String? timezone;

/// Create a copy of LoginEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoginSocialRequestedCopyWith<LoginSocialRequested> get copyWith => _$LoginSocialRequestedCopyWithImpl<LoginSocialRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LoginSocialRequested&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.language, language) || other.language == language)&&(identical(other.timezone, timezone) || other.timezone == timezone));
}


@override
int get hashCode {
    return Object.hash(runtimeType,provider,language,timezone);
}

@override
String toString() {
    return 'LoginEvent.socialRequested(provider: $provider, language: $language, timezone: $timezone)';
}


}

/// @nodoc
abstract mixin class $LoginSocialRequestedCopyWith<$Res> implements $LoginEventCopyWith<$Res> {
  factory $LoginSocialRequestedCopyWith(LoginSocialRequested value, $Res Function(LoginSocialRequested) _then) = _$LoginSocialRequestedCopyWithImpl;
@useResult
$Res call({
 SocialAuthProvider provider, String language, String? timezone
});




}
/// @nodoc
class _$LoginSocialRequestedCopyWithImpl<$Res>
    implements $LoginSocialRequestedCopyWith<$Res> {
  _$LoginSocialRequestedCopyWithImpl(this._self, this._then);

  final LoginSocialRequested _self;
  final $Res Function(LoginSocialRequested) _then;

/// Create a copy of LoginEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? provider = null,Object? language = null,Object? timezone = freezed,}) {
  return _then(LoginSocialRequested(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as SocialAuthProvider,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class LoginReactivationChosen implements LoginEvent {
  const LoginReactivationChosen({required this.reactivate});
  

 final  bool reactivate;

/// Create a copy of LoginEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoginReactivationChosenCopyWith<LoginReactivationChosen> get copyWith => _$LoginReactivationChosenCopyWithImpl<LoginReactivationChosen>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LoginReactivationChosen&&(identical(other.reactivate, reactivate) || other.reactivate == reactivate));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reactivate);
}

@override
String toString() {
    return 'LoginEvent.reactivationChosen(reactivate: $reactivate)';
}


}

/// @nodoc
abstract mixin class $LoginReactivationChosenCopyWith<$Res> implements $LoginEventCopyWith<$Res> {
  factory $LoginReactivationChosenCopyWith(LoginReactivationChosen value, $Res Function(LoginReactivationChosen) _then) = _$LoginReactivationChosenCopyWithImpl;
@useResult
$Res call({
 bool reactivate
});




}
/// @nodoc
class _$LoginReactivationChosenCopyWithImpl<$Res>
    implements $LoginReactivationChosenCopyWith<$Res> {
  _$LoginReactivationChosenCopyWithImpl(this._self, this._then);

  final LoginReactivationChosen _self;
  final $Res Function(LoginReactivationChosen) _then;

/// Create a copy of LoginEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reactivate = null,}) {
  return _then(LoginReactivationChosen(
reactivate: null == reactivate ? _self.reactivate : reactivate // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$LoginState {

 AppBlocStatus get status; AppFailure? get error; UserEntity? get user; bool get requiresReactivation;
/// Create a copy of LoginState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoginStateCopyWith<LoginState> get copyWith => _$LoginStateCopyWithImpl<LoginState>(this as LoginState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LoginState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoginState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.user, _this.user) || other.user == _this.user)&&(identical(other.requiresReactivation, _this.requiresReactivation) || other.requiresReactivation == _this.requiresReactivation));
}


@override
int get hashCode {
  final _this = this as LoginState;
  return Object.hash(runtimeType,_this.status,_this.error,_this.user,_this.requiresReactivation);
}

@override
String toString() {
  final _this = this as LoginState;
  return 'LoginState(status: ${_this.status}, error: ${_this.error}, user: ${_this.user}, requiresReactivation: ${_this.requiresReactivation})';
}


}

/// @nodoc
abstract mixin class $LoginStateCopyWith<$Res>  {
  factory $LoginStateCopyWith(LoginState value, $Res Function(LoginState) _then) = _$LoginStateCopyWithImpl;
@useResult
$Res call({
 AppBlocStatus status, AppFailure? error, UserEntity? user, bool requiresReactivation
});


$UserEntityCopyWith<$Res>? get user;

}
/// @nodoc
class _$LoginStateCopyWithImpl<$Res>
    implements $LoginStateCopyWith<$Res> {
  _$LoginStateCopyWithImpl(this._self, this._then);

  final LoginState _self;
  final $Res Function(LoginState) _then;

/// Create a copy of LoginState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? error = freezed,Object? user = freezed,Object? requiresReactivation = null,}) {
  return _then(LoginState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppFailure?,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity?,requiresReactivation: null == requiresReactivation ? _self.requiresReactivation : requiresReactivation // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of LoginState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserEntityCopyWith<$Res>? get user {
    if (_self.user == null) {
    return null;
  }

  return $UserEntityCopyWith<$Res>(_self.user!, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// Adds pattern-matching-related methods to [LoginState].
extension LoginStatePatterns on LoginState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LoginState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoginState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LoginState value)  $default,){
final _that = this;
switch (_that) {
case _LoginState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LoginState value)?  $default,){
final _that = this;
switch (_that) {
case _LoginState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppBlocStatus status,  AppFailure? error,  UserEntity? user,  bool requiresReactivation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoginState() when $default != null:
return $default(_that.status,_that.error,_that.user,_that.requiresReactivation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppBlocStatus status,  AppFailure? error,  UserEntity? user,  bool requiresReactivation)  $default,) {final _that = this;
switch (_that) {
case _LoginState():
return $default(_that.status,_that.error,_that.user,_that.requiresReactivation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppBlocStatus status,  AppFailure? error,  UserEntity? user,  bool requiresReactivation)?  $default,) {final _that = this;
switch (_that) {
case _LoginState() when $default != null:
return $default(_that.status,_that.error,_that.user,_that.requiresReactivation);case _:
  return null;

}
}

}

/// @nodoc


class _LoginState implements LoginState {
  const _LoginState({this.status = AppBlocStatus.initial, this.error, this.user, this.requiresReactivation = false});
  

@override@JsonKey() final  AppBlocStatus status;
@override final  AppFailure? error;
@override final  UserEntity? user;
@override@JsonKey() final  bool requiresReactivation;

/// Create a copy of LoginState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoginStateCopyWith<_LoginState> get copyWith => __$LoginStateCopyWithImpl<_LoginState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoginState&&(identical(other.status, status) || other.status == status)&&(identical(other.error, error) || other.error == error)&&(identical(other.user, user) || other.user == user)&&(identical(other.requiresReactivation, requiresReactivation) || other.requiresReactivation == requiresReactivation));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,error,user,requiresReactivation);
}

@override
String toString() {
    return 'LoginState(status: $status, error: $error, user: $user, requiresReactivation: $requiresReactivation)';
}


}

/// @nodoc
abstract mixin class _$LoginStateCopyWith<$Res> implements $LoginStateCopyWith<$Res> {
  factory _$LoginStateCopyWith(_LoginState value, $Res Function(_LoginState) _then) = __$LoginStateCopyWithImpl;
@override @useResult
$Res call({
 AppBlocStatus status, AppFailure? error, UserEntity? user, bool requiresReactivation
});


@override $UserEntityCopyWith<$Res>? get user;

}
/// @nodoc
class __$LoginStateCopyWithImpl<$Res>
    implements _$LoginStateCopyWith<$Res> {
  __$LoginStateCopyWithImpl(this._self, this._then);

  final _LoginState _self;
  final $Res Function(_LoginState) _then;

/// Create a copy of LoginState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? error = freezed,Object? user = freezed,Object? requiresReactivation = null,}) {
  return _then(_LoginState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppFailure?,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity?,requiresReactivation: null == requiresReactivation ? _self.requiresReactivation : requiresReactivation // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of LoginState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserEntityCopyWith<$Res>? get user {
    if (_self.user == null) {
    return null;
  }

  return $UserEntityCopyWith<$Res>(_self.user!, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}

// dart format on
