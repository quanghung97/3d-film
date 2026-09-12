// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AuthEvent()';
}


}

/// @nodoc
class $AuthEventCopyWith<$Res>  {
$AuthEventCopyWith(AuthEvent _, $Res Function(AuthEvent) __);
}


/// Adds pattern-matching-related methods to [AuthEvent].
extension AuthEventPatterns on AuthEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AuthStartupRequested value)?  startupRequested,TResult Function( AuthLoginSucceeded value)?  loginSucceeded,TResult Function( AuthOnboardingSnapshotUpdated value)?  onboardingSnapshotUpdated,TResult Function( AuthOnboardingSessionSaved value)?  onboardingSessionSaved,TResult Function( AuthLoggedOut value)?  loggedOut,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AuthStartupRequested() when startupRequested != null:
return startupRequested(_that);case AuthLoginSucceeded() when loginSucceeded != null:
return loginSucceeded(_that);case AuthOnboardingSnapshotUpdated() when onboardingSnapshotUpdated != null:
return onboardingSnapshotUpdated(_that);case AuthOnboardingSessionSaved() when onboardingSessionSaved != null:
return onboardingSessionSaved(_that);case AuthLoggedOut() when loggedOut != null:
return loggedOut(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AuthStartupRequested value)  startupRequested,required TResult Function( AuthLoginSucceeded value)  loginSucceeded,required TResult Function( AuthOnboardingSnapshotUpdated value)  onboardingSnapshotUpdated,required TResult Function( AuthOnboardingSessionSaved value)  onboardingSessionSaved,required TResult Function( AuthLoggedOut value)  loggedOut,}){
final _that = this;
switch (_that) {
case AuthStartupRequested():
return startupRequested(_that);case AuthLoginSucceeded():
return loginSucceeded(_that);case AuthOnboardingSnapshotUpdated():
return onboardingSnapshotUpdated(_that);case AuthOnboardingSessionSaved():
return onboardingSessionSaved(_that);case AuthLoggedOut():
return loggedOut(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AuthStartupRequested value)?  startupRequested,TResult? Function( AuthLoginSucceeded value)?  loginSucceeded,TResult? Function( AuthOnboardingSnapshotUpdated value)?  onboardingSnapshotUpdated,TResult? Function( AuthOnboardingSessionSaved value)?  onboardingSessionSaved,TResult? Function( AuthLoggedOut value)?  loggedOut,}){
final _that = this;
switch (_that) {
case AuthStartupRequested() when startupRequested != null:
return startupRequested(_that);case AuthLoginSucceeded() when loginSucceeded != null:
return loginSucceeded(_that);case AuthOnboardingSnapshotUpdated() when onboardingSnapshotUpdated != null:
return onboardingSnapshotUpdated(_that);case AuthOnboardingSessionSaved() when onboardingSessionSaved != null:
return onboardingSessionSaved(_that);case AuthLoggedOut() when loggedOut != null:
return loggedOut(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  startupRequested,TResult Function( UserEntity user)?  loginSucceeded,TResult Function( UserEntity user)?  onboardingSnapshotUpdated,TResult Function( AuthSessionEntity session)?  onboardingSessionSaved,TResult Function()?  loggedOut,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AuthStartupRequested() when startupRequested != null:
return startupRequested();case AuthLoginSucceeded() when loginSucceeded != null:
return loginSucceeded(_that.user);case AuthOnboardingSnapshotUpdated() when onboardingSnapshotUpdated != null:
return onboardingSnapshotUpdated(_that.user);case AuthOnboardingSessionSaved() when onboardingSessionSaved != null:
return onboardingSessionSaved(_that.session);case AuthLoggedOut() when loggedOut != null:
return loggedOut();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  startupRequested,required TResult Function( UserEntity user)  loginSucceeded,required TResult Function( UserEntity user)  onboardingSnapshotUpdated,required TResult Function( AuthSessionEntity session)  onboardingSessionSaved,required TResult Function()  loggedOut,}) {final _that = this;
switch (_that) {
case AuthStartupRequested():
return startupRequested();case AuthLoginSucceeded():
return loginSucceeded(_that.user);case AuthOnboardingSnapshotUpdated():
return onboardingSnapshotUpdated(_that.user);case AuthOnboardingSessionSaved():
return onboardingSessionSaved(_that.session);case AuthLoggedOut():
return loggedOut();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  startupRequested,TResult? Function( UserEntity user)?  loginSucceeded,TResult? Function( UserEntity user)?  onboardingSnapshotUpdated,TResult? Function( AuthSessionEntity session)?  onboardingSessionSaved,TResult? Function()?  loggedOut,}) {final _that = this;
switch (_that) {
case AuthStartupRequested() when startupRequested != null:
return startupRequested();case AuthLoginSucceeded() when loginSucceeded != null:
return loginSucceeded(_that.user);case AuthOnboardingSnapshotUpdated() when onboardingSnapshotUpdated != null:
return onboardingSnapshotUpdated(_that.user);case AuthOnboardingSessionSaved() when onboardingSessionSaved != null:
return onboardingSessionSaved(_that.session);case AuthLoggedOut() when loggedOut != null:
return loggedOut();case _:
  return null;

}
}

}

/// @nodoc


class AuthStartupRequested implements AuthEvent {
  const AuthStartupRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthStartupRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AuthEvent.startupRequested()';
}


}




/// @nodoc


class AuthLoginSucceeded implements AuthEvent {
  const AuthLoginSucceeded(this.user);
  

 final  UserEntity user;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthLoginSucceededCopyWith<AuthLoginSucceeded> get copyWith => _$AuthLoginSucceededCopyWithImpl<AuthLoginSucceeded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthLoginSucceeded&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode => Object.hash(runtimeType,user);

@override
String toString() {
  return 'AuthEvent.loginSucceeded(user: $user)';
}


}

/// @nodoc
abstract mixin class $AuthLoginSucceededCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory $AuthLoginSucceededCopyWith(AuthLoginSucceeded value, $Res Function(AuthLoginSucceeded) _then) = _$AuthLoginSucceededCopyWithImpl;
@useResult
$Res call({
 UserEntity user
});


$UserEntityCopyWith<$Res> get user;

}
/// @nodoc
class _$AuthLoginSucceededCopyWithImpl<$Res>
    implements $AuthLoginSucceededCopyWith<$Res> {
  _$AuthLoginSucceededCopyWithImpl(this._self, this._then);

  final AuthLoginSucceeded _self;
  final $Res Function(AuthLoginSucceeded) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = null,}) {
  return _then(AuthLoginSucceeded(
null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity,
  ));
}

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserEntityCopyWith<$Res> get user {
  
  return $UserEntityCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}

/// @nodoc


class AuthOnboardingSnapshotUpdated implements AuthEvent {
  const AuthOnboardingSnapshotUpdated(this.user);
  

 final  UserEntity user;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthOnboardingSnapshotUpdatedCopyWith<AuthOnboardingSnapshotUpdated> get copyWith => _$AuthOnboardingSnapshotUpdatedCopyWithImpl<AuthOnboardingSnapshotUpdated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthOnboardingSnapshotUpdated&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode => Object.hash(runtimeType,user);

@override
String toString() {
  return 'AuthEvent.onboardingSnapshotUpdated(user: $user)';
}


}

/// @nodoc
abstract mixin class $AuthOnboardingSnapshotUpdatedCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory $AuthOnboardingSnapshotUpdatedCopyWith(AuthOnboardingSnapshotUpdated value, $Res Function(AuthOnboardingSnapshotUpdated) _then) = _$AuthOnboardingSnapshotUpdatedCopyWithImpl;
@useResult
$Res call({
 UserEntity user
});


$UserEntityCopyWith<$Res> get user;

}
/// @nodoc
class _$AuthOnboardingSnapshotUpdatedCopyWithImpl<$Res>
    implements $AuthOnboardingSnapshotUpdatedCopyWith<$Res> {
  _$AuthOnboardingSnapshotUpdatedCopyWithImpl(this._self, this._then);

  final AuthOnboardingSnapshotUpdated _self;
  final $Res Function(AuthOnboardingSnapshotUpdated) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = null,}) {
  return _then(AuthOnboardingSnapshotUpdated(
null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity,
  ));
}

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserEntityCopyWith<$Res> get user {
  
  return $UserEntityCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}

/// @nodoc


class AuthOnboardingSessionSaved implements AuthEvent {
  const AuthOnboardingSessionSaved(this.session);
  

 final  AuthSessionEntity session;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthOnboardingSessionSavedCopyWith<AuthOnboardingSessionSaved> get copyWith => _$AuthOnboardingSessionSavedCopyWithImpl<AuthOnboardingSessionSaved>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthOnboardingSessionSaved&&(identical(other.session, session) || other.session == session));
}


@override
int get hashCode => Object.hash(runtimeType,session);

@override
String toString() {
  return 'AuthEvent.onboardingSessionSaved(session: $session)';
}


}

/// @nodoc
abstract mixin class $AuthOnboardingSessionSavedCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory $AuthOnboardingSessionSavedCopyWith(AuthOnboardingSessionSaved value, $Res Function(AuthOnboardingSessionSaved) _then) = _$AuthOnboardingSessionSavedCopyWithImpl;
@useResult
$Res call({
 AuthSessionEntity session
});


$AuthSessionEntityCopyWith<$Res> get session;

}
/// @nodoc
class _$AuthOnboardingSessionSavedCopyWithImpl<$Res>
    implements $AuthOnboardingSessionSavedCopyWith<$Res> {
  _$AuthOnboardingSessionSavedCopyWithImpl(this._self, this._then);

  final AuthOnboardingSessionSaved _self;
  final $Res Function(AuthOnboardingSessionSaved) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? session = null,}) {
  return _then(AuthOnboardingSessionSaved(
null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as AuthSessionEntity,
  ));
}

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthSessionEntityCopyWith<$Res> get session {
  
  return $AuthSessionEntityCopyWith<$Res>(_self.session, (value) {
    return _then(_self.copyWith(session: value));
  });
}
}

/// @nodoc


class AuthLoggedOut implements AuthEvent {
  const AuthLoggedOut();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthLoggedOut);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AuthEvent.loggedOut()';
}


}




/// @nodoc
mixin _$AuthState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AuthState()';
}


}

/// @nodoc
class $AuthStateCopyWith<$Res>  {
$AuthStateCopyWith(AuthState _, $Res Function(AuthState) __);
}


/// Adds pattern-matching-related methods to [AuthState].
extension AuthStatePatterns on AuthState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AuthInitial value)?  initial,TResult Function( AuthLoading value)?  loading,TResult Function( AuthAuthenticated value)?  authenticated,TResult Function( AuthOnboardingRequired value)?  onboardingRequired,TResult Function( AuthUnauthenticated value)?  unauthenticated,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AuthInitial() when initial != null:
return initial(_that);case AuthLoading() when loading != null:
return loading(_that);case AuthAuthenticated() when authenticated != null:
return authenticated(_that);case AuthOnboardingRequired() when onboardingRequired != null:
return onboardingRequired(_that);case AuthUnauthenticated() when unauthenticated != null:
return unauthenticated(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AuthInitial value)  initial,required TResult Function( AuthLoading value)  loading,required TResult Function( AuthAuthenticated value)  authenticated,required TResult Function( AuthOnboardingRequired value)  onboardingRequired,required TResult Function( AuthUnauthenticated value)  unauthenticated,}){
final _that = this;
switch (_that) {
case AuthInitial():
return initial(_that);case AuthLoading():
return loading(_that);case AuthAuthenticated():
return authenticated(_that);case AuthOnboardingRequired():
return onboardingRequired(_that);case AuthUnauthenticated():
return unauthenticated(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AuthInitial value)?  initial,TResult? Function( AuthLoading value)?  loading,TResult? Function( AuthAuthenticated value)?  authenticated,TResult? Function( AuthOnboardingRequired value)?  onboardingRequired,TResult? Function( AuthUnauthenticated value)?  unauthenticated,}){
final _that = this;
switch (_that) {
case AuthInitial() when initial != null:
return initial(_that);case AuthLoading() when loading != null:
return loading(_that);case AuthAuthenticated() when authenticated != null:
return authenticated(_that);case AuthOnboardingRequired() when onboardingRequired != null:
return onboardingRequired(_that);case AuthUnauthenticated() when unauthenticated != null:
return unauthenticated(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( UserEntity user)?  authenticated,TResult Function( UserEntity user)?  onboardingRequired,TResult Function()?  unauthenticated,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AuthInitial() when initial != null:
return initial();case AuthLoading() when loading != null:
return loading();case AuthAuthenticated() when authenticated != null:
return authenticated(_that.user);case AuthOnboardingRequired() when onboardingRequired != null:
return onboardingRequired(_that.user);case AuthUnauthenticated() when unauthenticated != null:
return unauthenticated();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( UserEntity user)  authenticated,required TResult Function( UserEntity user)  onboardingRequired,required TResult Function()  unauthenticated,}) {final _that = this;
switch (_that) {
case AuthInitial():
return initial();case AuthLoading():
return loading();case AuthAuthenticated():
return authenticated(_that.user);case AuthOnboardingRequired():
return onboardingRequired(_that.user);case AuthUnauthenticated():
return unauthenticated();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( UserEntity user)?  authenticated,TResult? Function( UserEntity user)?  onboardingRequired,TResult? Function()?  unauthenticated,}) {final _that = this;
switch (_that) {
case AuthInitial() when initial != null:
return initial();case AuthLoading() when loading != null:
return loading();case AuthAuthenticated() when authenticated != null:
return authenticated(_that.user);case AuthOnboardingRequired() when onboardingRequired != null:
return onboardingRequired(_that.user);case AuthUnauthenticated() when unauthenticated != null:
return unauthenticated();case _:
  return null;

}
}

}

/// @nodoc


class AuthInitial implements AuthState {
  const AuthInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AuthState.initial()';
}


}




/// @nodoc


class AuthLoading implements AuthState {
  const AuthLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AuthState.loading()';
}


}




/// @nodoc


class AuthAuthenticated implements AuthState {
  const AuthAuthenticated(this.user);
  

 final  UserEntity user;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthAuthenticatedCopyWith<AuthAuthenticated> get copyWith => _$AuthAuthenticatedCopyWithImpl<AuthAuthenticated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthAuthenticated&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode => Object.hash(runtimeType,user);

@override
String toString() {
  return 'AuthState.authenticated(user: $user)';
}


}

/// @nodoc
abstract mixin class $AuthAuthenticatedCopyWith<$Res> implements $AuthStateCopyWith<$Res> {
  factory $AuthAuthenticatedCopyWith(AuthAuthenticated value, $Res Function(AuthAuthenticated) _then) = _$AuthAuthenticatedCopyWithImpl;
@useResult
$Res call({
 UserEntity user
});


$UserEntityCopyWith<$Res> get user;

}
/// @nodoc
class _$AuthAuthenticatedCopyWithImpl<$Res>
    implements $AuthAuthenticatedCopyWith<$Res> {
  _$AuthAuthenticatedCopyWithImpl(this._self, this._then);

  final AuthAuthenticated _self;
  final $Res Function(AuthAuthenticated) _then;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = null,}) {
  return _then(AuthAuthenticated(
null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity,
  ));
}

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserEntityCopyWith<$Res> get user {
  
  return $UserEntityCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}

/// @nodoc


class AuthOnboardingRequired implements AuthState {
  const AuthOnboardingRequired(this.user);
  

 final  UserEntity user;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthOnboardingRequiredCopyWith<AuthOnboardingRequired> get copyWith => _$AuthOnboardingRequiredCopyWithImpl<AuthOnboardingRequired>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthOnboardingRequired&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode => Object.hash(runtimeType,user);

@override
String toString() {
  return 'AuthState.onboardingRequired(user: $user)';
}


}

/// @nodoc
abstract mixin class $AuthOnboardingRequiredCopyWith<$Res> implements $AuthStateCopyWith<$Res> {
  factory $AuthOnboardingRequiredCopyWith(AuthOnboardingRequired value, $Res Function(AuthOnboardingRequired) _then) = _$AuthOnboardingRequiredCopyWithImpl;
@useResult
$Res call({
 UserEntity user
});


$UserEntityCopyWith<$Res> get user;

}
/// @nodoc
class _$AuthOnboardingRequiredCopyWithImpl<$Res>
    implements $AuthOnboardingRequiredCopyWith<$Res> {
  _$AuthOnboardingRequiredCopyWithImpl(this._self, this._then);

  final AuthOnboardingRequired _self;
  final $Res Function(AuthOnboardingRequired) _then;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = null,}) {
  return _then(AuthOnboardingRequired(
null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity,
  ));
}

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserEntityCopyWith<$Res> get user {
  
  return $UserEntityCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}

/// @nodoc


class AuthUnauthenticated implements AuthState {
  const AuthUnauthenticated();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthUnauthenticated);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AuthState.unauthenticated()';
}


}




// dart format on
