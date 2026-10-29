// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AuthStartupRequested value)?  startupRequested,TResult Function( AuthLoginSucceeded value)?  loginSucceeded,TResult Function( AuthUserUpdated value)?  userUpdated,TResult Function( AuthTimezoneRefreshRequested value)?  timezoneRefreshRequested,TResult Function( AuthLanguageSyncRequested value)?  languageSyncRequested,TResult Function( AuthLanguageRefreshRequested value)?  languageRefreshRequested,TResult Function( AuthEntitlementRefreshRequested value)?  entitlementRefreshRequested,TResult Function( AuthEntitlementSnapshotReceived value)?  entitlementSnapshotReceived,TResult Function( AuthEntitlementSnapshotApplied value)?  entitlementSnapshotApplied,TResult Function( AuthOnboardingSnapshotUpdated value)?  onboardingSnapshotUpdated,TResult Function( AuthOnboardingSessionSaved value)?  onboardingSessionSaved,TResult Function( AuthLoggedOut value)?  loggedOut,TResult Function( AuthSessionExpired value)?  sessionExpired,TResult Function( AuthDeleteAccount value)?  deleteAccount,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AuthStartupRequested() when startupRequested != null:
return startupRequested(_that);case AuthLoginSucceeded() when loginSucceeded != null:
return loginSucceeded(_that);case AuthUserUpdated() when userUpdated != null:
return userUpdated(_that);case AuthTimezoneRefreshRequested() when timezoneRefreshRequested != null:
return timezoneRefreshRequested(_that);case AuthLanguageSyncRequested() when languageSyncRequested != null:
return languageSyncRequested(_that);case AuthLanguageRefreshRequested() when languageRefreshRequested != null:
return languageRefreshRequested(_that);case AuthEntitlementRefreshRequested() when entitlementRefreshRequested != null:
return entitlementRefreshRequested(_that);case AuthEntitlementSnapshotReceived() when entitlementSnapshotReceived != null:
return entitlementSnapshotReceived(_that);case AuthEntitlementSnapshotApplied() when entitlementSnapshotApplied != null:
return entitlementSnapshotApplied(_that);case AuthOnboardingSnapshotUpdated() when onboardingSnapshotUpdated != null:
return onboardingSnapshotUpdated(_that);case AuthOnboardingSessionSaved() when onboardingSessionSaved != null:
return onboardingSessionSaved(_that);case AuthLoggedOut() when loggedOut != null:
return loggedOut(_that);case AuthSessionExpired() when sessionExpired != null:
return sessionExpired(_that);case AuthDeleteAccount() when deleteAccount != null:
return deleteAccount(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AuthStartupRequested value)  startupRequested,required TResult Function( AuthLoginSucceeded value)  loginSucceeded,required TResult Function( AuthUserUpdated value)  userUpdated,required TResult Function( AuthTimezoneRefreshRequested value)  timezoneRefreshRequested,required TResult Function( AuthLanguageSyncRequested value)  languageSyncRequested,required TResult Function( AuthLanguageRefreshRequested value)  languageRefreshRequested,required TResult Function( AuthEntitlementRefreshRequested value)  entitlementRefreshRequested,required TResult Function( AuthEntitlementSnapshotReceived value)  entitlementSnapshotReceived,required TResult Function( AuthEntitlementSnapshotApplied value)  entitlementSnapshotApplied,required TResult Function( AuthOnboardingSnapshotUpdated value)  onboardingSnapshotUpdated,required TResult Function( AuthOnboardingSessionSaved value)  onboardingSessionSaved,required TResult Function( AuthLoggedOut value)  loggedOut,required TResult Function( AuthSessionExpired value)  sessionExpired,required TResult Function( AuthDeleteAccount value)  deleteAccount,}){
final _that = this;
switch (_that) {
case AuthStartupRequested():
return startupRequested(_that);case AuthLoginSucceeded():
return loginSucceeded(_that);case AuthUserUpdated():
return userUpdated(_that);case AuthTimezoneRefreshRequested():
return timezoneRefreshRequested(_that);case AuthLanguageSyncRequested():
return languageSyncRequested(_that);case AuthLanguageRefreshRequested():
return languageRefreshRequested(_that);case AuthEntitlementRefreshRequested():
return entitlementRefreshRequested(_that);case AuthEntitlementSnapshotReceived():
return entitlementSnapshotReceived(_that);case AuthEntitlementSnapshotApplied():
return entitlementSnapshotApplied(_that);case AuthOnboardingSnapshotUpdated():
return onboardingSnapshotUpdated(_that);case AuthOnboardingSessionSaved():
return onboardingSessionSaved(_that);case AuthLoggedOut():
return loggedOut(_that);case AuthSessionExpired():
return sessionExpired(_that);case AuthDeleteAccount():
return deleteAccount(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AuthStartupRequested value)?  startupRequested,TResult? Function( AuthLoginSucceeded value)?  loginSucceeded,TResult? Function( AuthUserUpdated value)?  userUpdated,TResult? Function( AuthTimezoneRefreshRequested value)?  timezoneRefreshRequested,TResult? Function( AuthLanguageSyncRequested value)?  languageSyncRequested,TResult? Function( AuthLanguageRefreshRequested value)?  languageRefreshRequested,TResult? Function( AuthEntitlementRefreshRequested value)?  entitlementRefreshRequested,TResult? Function( AuthEntitlementSnapshotReceived value)?  entitlementSnapshotReceived,TResult? Function( AuthEntitlementSnapshotApplied value)?  entitlementSnapshotApplied,TResult? Function( AuthOnboardingSnapshotUpdated value)?  onboardingSnapshotUpdated,TResult? Function( AuthOnboardingSessionSaved value)?  onboardingSessionSaved,TResult? Function( AuthLoggedOut value)?  loggedOut,TResult? Function( AuthSessionExpired value)?  sessionExpired,TResult? Function( AuthDeleteAccount value)?  deleteAccount,}){
final _that = this;
switch (_that) {
case AuthStartupRequested() when startupRequested != null:
return startupRequested(_that);case AuthLoginSucceeded() when loginSucceeded != null:
return loginSucceeded(_that);case AuthUserUpdated() when userUpdated != null:
return userUpdated(_that);case AuthTimezoneRefreshRequested() when timezoneRefreshRequested != null:
return timezoneRefreshRequested(_that);case AuthLanguageSyncRequested() when languageSyncRequested != null:
return languageSyncRequested(_that);case AuthLanguageRefreshRequested() when languageRefreshRequested != null:
return languageRefreshRequested(_that);case AuthEntitlementRefreshRequested() when entitlementRefreshRequested != null:
return entitlementRefreshRequested(_that);case AuthEntitlementSnapshotReceived() when entitlementSnapshotReceived != null:
return entitlementSnapshotReceived(_that);case AuthEntitlementSnapshotApplied() when entitlementSnapshotApplied != null:
return entitlementSnapshotApplied(_that);case AuthOnboardingSnapshotUpdated() when onboardingSnapshotUpdated != null:
return onboardingSnapshotUpdated(_that);case AuthOnboardingSessionSaved() when onboardingSessionSaved != null:
return onboardingSessionSaved(_that);case AuthLoggedOut() when loggedOut != null:
return loggedOut(_that);case AuthSessionExpired() when sessionExpired != null:
return sessionExpired(_that);case AuthDeleteAccount() when deleteAccount != null:
return deleteAccount(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  startupRequested,TResult Function( UserEntity user)?  loginSucceeded,TResult Function( UserEntity? user)?  userUpdated,TResult Function()?  timezoneRefreshRequested,TResult Function( AppLanguageChoice language)?  languageSyncRequested,TResult Function()?  languageRefreshRequested,TResult Function()?  entitlementRefreshRequested,TResult Function( String userId,  int requestId,  PaymentStateSnapshotEntity snapshot)?  entitlementSnapshotReceived,TResult Function( PaymentStateSnapshotEntity snapshot)?  entitlementSnapshotApplied,TResult Function( UserEntity user)?  onboardingSnapshotUpdated,TResult Function( UserEntity user)?  onboardingSessionSaved,TResult Function( String reason)?  loggedOut,TResult Function( String? code)?  sessionExpired,TResult Function()?  deleteAccount,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AuthStartupRequested() when startupRequested != null:
return startupRequested();case AuthLoginSucceeded() when loginSucceeded != null:
return loginSucceeded(_that.user);case AuthUserUpdated() when userUpdated != null:
return userUpdated(_that.user);case AuthTimezoneRefreshRequested() when timezoneRefreshRequested != null:
return timezoneRefreshRequested();case AuthLanguageSyncRequested() when languageSyncRequested != null:
return languageSyncRequested(_that.language);case AuthLanguageRefreshRequested() when languageRefreshRequested != null:
return languageRefreshRequested();case AuthEntitlementRefreshRequested() when entitlementRefreshRequested != null:
return entitlementRefreshRequested();case AuthEntitlementSnapshotReceived() when entitlementSnapshotReceived != null:
return entitlementSnapshotReceived(_that.userId,_that.requestId,_that.snapshot);case AuthEntitlementSnapshotApplied() when entitlementSnapshotApplied != null:
return entitlementSnapshotApplied(_that.snapshot);case AuthOnboardingSnapshotUpdated() when onboardingSnapshotUpdated != null:
return onboardingSnapshotUpdated(_that.user);case AuthOnboardingSessionSaved() when onboardingSessionSaved != null:
return onboardingSessionSaved(_that.user);case AuthLoggedOut() when loggedOut != null:
return loggedOut(_that.reason);case AuthSessionExpired() when sessionExpired != null:
return sessionExpired(_that.code);case AuthDeleteAccount() when deleteAccount != null:
return deleteAccount();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  startupRequested,required TResult Function( UserEntity user)  loginSucceeded,required TResult Function( UserEntity? user)  userUpdated,required TResult Function()  timezoneRefreshRequested,required TResult Function( AppLanguageChoice language)  languageSyncRequested,required TResult Function()  languageRefreshRequested,required TResult Function()  entitlementRefreshRequested,required TResult Function( String userId,  int requestId,  PaymentStateSnapshotEntity snapshot)  entitlementSnapshotReceived,required TResult Function( PaymentStateSnapshotEntity snapshot)  entitlementSnapshotApplied,required TResult Function( UserEntity user)  onboardingSnapshotUpdated,required TResult Function( UserEntity user)  onboardingSessionSaved,required TResult Function( String reason)  loggedOut,required TResult Function( String? code)  sessionExpired,required TResult Function()  deleteAccount,}) {final _that = this;
switch (_that) {
case AuthStartupRequested():
return startupRequested();case AuthLoginSucceeded():
return loginSucceeded(_that.user);case AuthUserUpdated():
return userUpdated(_that.user);case AuthTimezoneRefreshRequested():
return timezoneRefreshRequested();case AuthLanguageSyncRequested():
return languageSyncRequested(_that.language);case AuthLanguageRefreshRequested():
return languageRefreshRequested();case AuthEntitlementRefreshRequested():
return entitlementRefreshRequested();case AuthEntitlementSnapshotReceived():
return entitlementSnapshotReceived(_that.userId,_that.requestId,_that.snapshot);case AuthEntitlementSnapshotApplied():
return entitlementSnapshotApplied(_that.snapshot);case AuthOnboardingSnapshotUpdated():
return onboardingSnapshotUpdated(_that.user);case AuthOnboardingSessionSaved():
return onboardingSessionSaved(_that.user);case AuthLoggedOut():
return loggedOut(_that.reason);case AuthSessionExpired():
return sessionExpired(_that.code);case AuthDeleteAccount():
return deleteAccount();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  startupRequested,TResult? Function( UserEntity user)?  loginSucceeded,TResult? Function( UserEntity? user)?  userUpdated,TResult? Function()?  timezoneRefreshRequested,TResult? Function( AppLanguageChoice language)?  languageSyncRequested,TResult? Function()?  languageRefreshRequested,TResult? Function()?  entitlementRefreshRequested,TResult? Function( String userId,  int requestId,  PaymentStateSnapshotEntity snapshot)?  entitlementSnapshotReceived,TResult? Function( PaymentStateSnapshotEntity snapshot)?  entitlementSnapshotApplied,TResult? Function( UserEntity user)?  onboardingSnapshotUpdated,TResult? Function( UserEntity user)?  onboardingSessionSaved,TResult? Function( String reason)?  loggedOut,TResult? Function( String? code)?  sessionExpired,TResult? Function()?  deleteAccount,}) {final _that = this;
switch (_that) {
case AuthStartupRequested() when startupRequested != null:
return startupRequested();case AuthLoginSucceeded() when loginSucceeded != null:
return loginSucceeded(_that.user);case AuthUserUpdated() when userUpdated != null:
return userUpdated(_that.user);case AuthTimezoneRefreshRequested() when timezoneRefreshRequested != null:
return timezoneRefreshRequested();case AuthLanguageSyncRequested() when languageSyncRequested != null:
return languageSyncRequested(_that.language);case AuthLanguageRefreshRequested() when languageRefreshRequested != null:
return languageRefreshRequested();case AuthEntitlementRefreshRequested() when entitlementRefreshRequested != null:
return entitlementRefreshRequested();case AuthEntitlementSnapshotReceived() when entitlementSnapshotReceived != null:
return entitlementSnapshotReceived(_that.userId,_that.requestId,_that.snapshot);case AuthEntitlementSnapshotApplied() when entitlementSnapshotApplied != null:
return entitlementSnapshotApplied(_that.snapshot);case AuthOnboardingSnapshotUpdated() when onboardingSnapshotUpdated != null:
return onboardingSnapshotUpdated(_that.user);case AuthOnboardingSessionSaved() when onboardingSessionSaved != null:
return onboardingSessionSaved(_that.user);case AuthLoggedOut() when loggedOut != null:
return loggedOut(_that.reason);case AuthSessionExpired() when sessionExpired != null:
return sessionExpired(_that.code);case AuthDeleteAccount() when deleteAccount != null:
return deleteAccount();case _:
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
int get hashCode {
    return Object.hash(runtimeType,user);
}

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


class AuthUserUpdated implements AuthEvent {
  const AuthUserUpdated({this.user});
  

 final  UserEntity? user;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthUserUpdatedCopyWith<AuthUserUpdated> get copyWith => _$AuthUserUpdatedCopyWithImpl<AuthUserUpdated>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthUserUpdated&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode {
    return Object.hash(runtimeType,user);
}

@override
String toString() {
    return 'AuthEvent.userUpdated(user: $user)';
}


}

/// @nodoc
abstract mixin class $AuthUserUpdatedCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory $AuthUserUpdatedCopyWith(AuthUserUpdated value, $Res Function(AuthUserUpdated) _then) = _$AuthUserUpdatedCopyWithImpl;
@useResult
$Res call({
 UserEntity? user
});


$UserEntityCopyWith<$Res>? get user;

}
/// @nodoc
class _$AuthUserUpdatedCopyWithImpl<$Res>
    implements $AuthUserUpdatedCopyWith<$Res> {
  _$AuthUserUpdatedCopyWithImpl(this._self, this._then);

  final AuthUserUpdated _self;
  final $Res Function(AuthUserUpdated) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = freezed,}) {
  return _then(AuthUserUpdated(
user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity?,
  ));
}

/// Create a copy of AuthEvent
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

/// @nodoc


class AuthTimezoneRefreshRequested implements AuthEvent {
  const AuthTimezoneRefreshRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthTimezoneRefreshRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthEvent.timezoneRefreshRequested()';
}


}




/// @nodoc


class AuthLanguageSyncRequested implements AuthEvent {
  const AuthLanguageSyncRequested(this.language);


 final  AppLanguageChoice language;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthLanguageSyncRequestedCopyWith<AuthLanguageSyncRequested> get copyWith => _$AuthLanguageSyncRequestedCopyWithImpl<AuthLanguageSyncRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthLanguageSyncRequested&&(identical(other.language, language) || other.language == language));
}


@override
int get hashCode {
    return Object.hash(runtimeType,language);
}

@override
String toString() {
    return 'AuthEvent.languageSyncRequested(language: $language)';
}


}

/// @nodoc
abstract mixin class $AuthLanguageSyncRequestedCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory $AuthLanguageSyncRequestedCopyWith(AuthLanguageSyncRequested value, $Res Function(AuthLanguageSyncRequested) _then) = _$AuthLanguageSyncRequestedCopyWithImpl;
@useResult
$Res call({
 AppLanguageChoice language
});




}
/// @nodoc
class _$AuthLanguageSyncRequestedCopyWithImpl<$Res>
    implements $AuthLanguageSyncRequestedCopyWith<$Res> {
  _$AuthLanguageSyncRequestedCopyWithImpl(this._self, this._then);

  final AuthLanguageSyncRequested _self;
  final $Res Function(AuthLanguageSyncRequested) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? language = null,}) {
  return _then(AuthLanguageSyncRequested(
null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as AppLanguageChoice,
  ));
}


}

/// @nodoc


class AuthLanguageRefreshRequested implements AuthEvent {
  const AuthLanguageRefreshRequested();







@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthLanguageRefreshRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthEvent.languageRefreshRequested()';
}


}




/// @nodoc


class AuthEntitlementRefreshRequested implements AuthEvent {
  const AuthEntitlementRefreshRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthEntitlementRefreshRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthEvent.entitlementRefreshRequested()';
}


}




/// @nodoc


class AuthEntitlementSnapshotReceived implements AuthEvent {
  const AuthEntitlementSnapshotReceived({required this.userId, required this.requestId, required this.snapshot});
  

 final  String userId;
 final  int requestId;
 final  PaymentStateSnapshotEntity snapshot;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthEntitlementSnapshotReceivedCopyWith<AuthEntitlementSnapshotReceived> get copyWith => _$AuthEntitlementSnapshotReceivedCopyWithImpl<AuthEntitlementSnapshotReceived>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthEntitlementSnapshotReceived&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.requestId, requestId) || other.requestId == requestId)&&(identical(other.snapshot, snapshot) || other.snapshot == snapshot));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,requestId,snapshot);
}

@override
String toString() {
    return 'AuthEvent.entitlementSnapshotReceived(userId: $userId, requestId: $requestId, snapshot: $snapshot)';
}


}

/// @nodoc
abstract mixin class $AuthEntitlementSnapshotReceivedCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory $AuthEntitlementSnapshotReceivedCopyWith(AuthEntitlementSnapshotReceived value, $Res Function(AuthEntitlementSnapshotReceived) _then) = _$AuthEntitlementSnapshotReceivedCopyWithImpl;
@useResult
$Res call({
 String userId, int requestId, PaymentStateSnapshotEntity snapshot
});


$PaymentStateSnapshotEntityCopyWith<$Res> get snapshot;

}
/// @nodoc
class _$AuthEntitlementSnapshotReceivedCopyWithImpl<$Res>
    implements $AuthEntitlementSnapshotReceivedCopyWith<$Res> {
  _$AuthEntitlementSnapshotReceivedCopyWithImpl(this._self, this._then);

  final AuthEntitlementSnapshotReceived _self;
  final $Res Function(AuthEntitlementSnapshotReceived) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? requestId = null,Object? snapshot = null,}) {
  return _then(AuthEntitlementSnapshotReceived(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as int,snapshot: null == snapshot ? _self.snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as PaymentStateSnapshotEntity,
  ));
}

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentStateSnapshotEntityCopyWith<$Res> get snapshot {
  
  return $PaymentStateSnapshotEntityCopyWith<$Res>(_self.snapshot, (value) {
    return _then(_self.copyWith(snapshot: value));
  });
}
}

/// @nodoc


class AuthEntitlementSnapshotApplied implements AuthEvent {
  const AuthEntitlementSnapshotApplied(this.snapshot);
  

 final  PaymentStateSnapshotEntity snapshot;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthEntitlementSnapshotAppliedCopyWith<AuthEntitlementSnapshotApplied> get copyWith => _$AuthEntitlementSnapshotAppliedCopyWithImpl<AuthEntitlementSnapshotApplied>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthEntitlementSnapshotApplied&&(identical(other.snapshot, snapshot) || other.snapshot == snapshot));
}


@override
int get hashCode {
    return Object.hash(runtimeType,snapshot);
}

@override
String toString() {
    return 'AuthEvent.entitlementSnapshotApplied(snapshot: $snapshot)';
}


}

/// @nodoc
abstract mixin class $AuthEntitlementSnapshotAppliedCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory $AuthEntitlementSnapshotAppliedCopyWith(AuthEntitlementSnapshotApplied value, $Res Function(AuthEntitlementSnapshotApplied) _then) = _$AuthEntitlementSnapshotAppliedCopyWithImpl;
@useResult
$Res call({
 PaymentStateSnapshotEntity snapshot
});


$PaymentStateSnapshotEntityCopyWith<$Res> get snapshot;

}
/// @nodoc
class _$AuthEntitlementSnapshotAppliedCopyWithImpl<$Res>
    implements $AuthEntitlementSnapshotAppliedCopyWith<$Res> {
  _$AuthEntitlementSnapshotAppliedCopyWithImpl(this._self, this._then);

  final AuthEntitlementSnapshotApplied _self;
  final $Res Function(AuthEntitlementSnapshotApplied) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? snapshot = null,}) {
  return _then(AuthEntitlementSnapshotApplied(
null == snapshot ? _self.snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as PaymentStateSnapshotEntity,
  ));
}

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentStateSnapshotEntityCopyWith<$Res> get snapshot {
  
  return $PaymentStateSnapshotEntityCopyWith<$Res>(_self.snapshot, (value) {
    return _then(_self.copyWith(snapshot: value));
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
int get hashCode {
    return Object.hash(runtimeType,user);
}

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
  const AuthOnboardingSessionSaved(this.user);
  

 final  UserEntity user;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthOnboardingSessionSavedCopyWith<AuthOnboardingSessionSaved> get copyWith => _$AuthOnboardingSessionSavedCopyWithImpl<AuthOnboardingSessionSaved>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthOnboardingSessionSaved&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode {
    return Object.hash(runtimeType,user);
}

@override
String toString() {
    return 'AuthEvent.onboardingSessionSaved(user: $user)';
}


}

/// @nodoc
abstract mixin class $AuthOnboardingSessionSavedCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory $AuthOnboardingSessionSavedCopyWith(AuthOnboardingSessionSaved value, $Res Function(AuthOnboardingSessionSaved) _then) = _$AuthOnboardingSessionSavedCopyWithImpl;
@useResult
$Res call({
 UserEntity user
});


$UserEntityCopyWith<$Res> get user;

}
/// @nodoc
class _$AuthOnboardingSessionSavedCopyWithImpl<$Res>
    implements $AuthOnboardingSessionSavedCopyWith<$Res> {
  _$AuthOnboardingSessionSavedCopyWithImpl(this._self, this._then);

  final AuthOnboardingSessionSaved _self;
  final $Res Function(AuthOnboardingSessionSaved) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = null,}) {
  return _then(AuthOnboardingSessionSaved(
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


class AuthLoggedOut implements AuthEvent {
  const AuthLoggedOut({this.reason = AppErrorCodeConstants.logoutReason});
  

@JsonKey() final  String reason;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthLoggedOutCopyWith<AuthLoggedOut> get copyWith => _$AuthLoggedOutCopyWithImpl<AuthLoggedOut>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthLoggedOut&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'AuthEvent.loggedOut(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $AuthLoggedOutCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory $AuthLoggedOutCopyWith(AuthLoggedOut value, $Res Function(AuthLoggedOut) _then) = _$AuthLoggedOutCopyWithImpl;
@useResult
$Res call({
 String reason
});




}
/// @nodoc
class _$AuthLoggedOutCopyWithImpl<$Res>
    implements $AuthLoggedOutCopyWith<$Res> {
  _$AuthLoggedOutCopyWithImpl(this._self, this._then);

  final AuthLoggedOut _self;
  final $Res Function(AuthLoggedOut) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(AuthLoggedOut(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AuthSessionExpired implements AuthEvent {
  const AuthSessionExpired(this.code);
  

 final  String? code;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthSessionExpiredCopyWith<AuthSessionExpired> get copyWith => _$AuthSessionExpiredCopyWithImpl<AuthSessionExpired>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthSessionExpired&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code);
}

@override
String toString() {
    return 'AuthEvent.sessionExpired(code: $code)';
}


}

/// @nodoc
abstract mixin class $AuthSessionExpiredCopyWith<$Res> implements $AuthEventCopyWith<$Res> {
  factory $AuthSessionExpiredCopyWith(AuthSessionExpired value, $Res Function(AuthSessionExpired) _then) = _$AuthSessionExpiredCopyWithImpl;
@useResult
$Res call({
 String? code
});




}
/// @nodoc
class _$AuthSessionExpiredCopyWithImpl<$Res>
    implements $AuthSessionExpiredCopyWith<$Res> {
  _$AuthSessionExpiredCopyWithImpl(this._self, this._then);

  final AuthSessionExpired _self;
  final $Res Function(AuthSessionExpired) _then;

/// Create a copy of AuthEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = freezed,}) {
  return _then(AuthSessionExpired(
freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class AuthDeleteAccount implements AuthEvent {
  const AuthDeleteAccount();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthDeleteAccount);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthEvent.deleteAccount()';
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( UserEntity user,  int languageAcknowledgementRevision,  AppLanguageChoice? acknowledgedLanguage,  PaymentStateSnapshotEntity? paymentState,  AppFailure? entitlementRefreshError,  bool isRefreshingEntitlement,  AppBlocStatus logoutStatus,  AppFailure? logoutError,  AppBlocStatus deleteAccountStatus,  AppFailure? deleteAccountError)?  authenticated,TResult Function( UserEntity user,  int languageAcknowledgementRevision,  AppLanguageChoice? acknowledgedLanguage,  PaymentStateSnapshotEntity? paymentState,  AppFailure? entitlementRefreshError,  bool isRefreshingEntitlement,  bool isColdStartSession)?  onboardingRequired,TResult Function( String? reason)?  unauthenticated,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AuthInitial() when initial != null:
return initial();case AuthLoading() when loading != null:
return loading();case AuthAuthenticated() when authenticated != null:
return authenticated(_that.user,_that.languageAcknowledgementRevision,_that.acknowledgedLanguage,_that.paymentState,_that.entitlementRefreshError,_that.isRefreshingEntitlement,_that.logoutStatus,_that.logoutError,_that.deleteAccountStatus,_that.deleteAccountError);case AuthOnboardingRequired() when onboardingRequired != null:
return onboardingRequired(_that.user,_that.languageAcknowledgementRevision,_that.acknowledgedLanguage,_that.paymentState,_that.entitlementRefreshError,_that.isRefreshingEntitlement,_that.isColdStartSession);case AuthUnauthenticated() when unauthenticated != null:
return unauthenticated(_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( UserEntity user,  int languageAcknowledgementRevision,  AppLanguageChoice? acknowledgedLanguage,  PaymentStateSnapshotEntity? paymentState,  AppFailure? entitlementRefreshError,  bool isRefreshingEntitlement,  AppBlocStatus logoutStatus,  AppFailure? logoutError,  AppBlocStatus deleteAccountStatus,  AppFailure? deleteAccountError)  authenticated,required TResult Function( UserEntity user,  int languageAcknowledgementRevision,  AppLanguageChoice? acknowledgedLanguage,  PaymentStateSnapshotEntity? paymentState,  AppFailure? entitlementRefreshError,  bool isRefreshingEntitlement,  bool isColdStartSession)  onboardingRequired,required TResult Function( String? reason)  unauthenticated,}) {final _that = this;
switch (_that) {
case AuthInitial():
return initial();case AuthLoading():
return loading();case AuthAuthenticated():
return authenticated(_that.user,_that.languageAcknowledgementRevision,_that.acknowledgedLanguage,_that.paymentState,_that.entitlementRefreshError,_that.isRefreshingEntitlement,_that.logoutStatus,_that.logoutError,_that.deleteAccountStatus,_that.deleteAccountError);case AuthOnboardingRequired():
return onboardingRequired(_that.user,_that.languageAcknowledgementRevision,_that.acknowledgedLanguage,_that.paymentState,_that.entitlementRefreshError,_that.isRefreshingEntitlement,_that.isColdStartSession);case AuthUnauthenticated():
return unauthenticated(_that.reason);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( UserEntity user,  int languageAcknowledgementRevision,  AppLanguageChoice? acknowledgedLanguage,  PaymentStateSnapshotEntity? paymentState,  AppFailure? entitlementRefreshError,  bool isRefreshingEntitlement,  AppBlocStatus logoutStatus,  AppFailure? logoutError,  AppBlocStatus deleteAccountStatus,  AppFailure? deleteAccountError)?  authenticated,TResult? Function( UserEntity user,  int languageAcknowledgementRevision,  AppLanguageChoice? acknowledgedLanguage,  PaymentStateSnapshotEntity? paymentState,  AppFailure? entitlementRefreshError,  bool isRefreshingEntitlement,  bool isColdStartSession)?  onboardingRequired,TResult? Function( String? reason)?  unauthenticated,}) {final _that = this;
switch (_that) {
case AuthInitial() when initial != null:
return initial();case AuthLoading() when loading != null:
return loading();case AuthAuthenticated() when authenticated != null:
return authenticated(_that.user,_that.languageAcknowledgementRevision,_that.acknowledgedLanguage,_that.paymentState,_that.entitlementRefreshError,_that.isRefreshingEntitlement,_that.logoutStatus,_that.logoutError,_that.deleteAccountStatus,_that.deleteAccountError);case AuthOnboardingRequired() when onboardingRequired != null:
return onboardingRequired(_that.user,_that.languageAcknowledgementRevision,_that.acknowledgedLanguage,_that.paymentState,_that.entitlementRefreshError,_that.isRefreshingEntitlement,_that.isColdStartSession);case AuthUnauthenticated() when unauthenticated != null:
return unauthenticated(_that.reason);case _:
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
  const AuthAuthenticated(this.user, {this.languageAcknowledgementRevision = 0, this.acknowledgedLanguage, this.paymentState, this.entitlementRefreshError, this.isRefreshingEntitlement = false, this.logoutStatus = AppBlocStatus.initial, this.logoutError = null, this.deleteAccountStatus = AppBlocStatus.initial, this.deleteAccountError = null});
  

 final  UserEntity user;
/// Successful current-session account language confirmation, independent
/// of cached user.language equality; zero means not yet acknowledged.
@JsonKey() final  int languageAcknowledgementRevision;
/// The canonical active choice confirmed by that acknowledgement.
 final  AppLanguageChoice? acknowledgedLanguage;
 final  PaymentStateSnapshotEntity? paymentState;
 final  AppFailure? entitlementRefreshError;
/// True while a payment-state refresh is in flight for this session.
@JsonKey() final  bool isRefreshingEntitlement;
@JsonKey() final  AppBlocStatus logoutStatus;
@JsonKey() final  AppFailure? logoutError;
@JsonKey() final  AppBlocStatus deleteAccountStatus;
@JsonKey() final  AppFailure? deleteAccountError;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthAuthenticatedCopyWith<AuthAuthenticated> get copyWith => _$AuthAuthenticatedCopyWithImpl<AuthAuthenticated>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthAuthenticated&&(identical(other.user, user) || other.user == user)&&(identical(other.languageAcknowledgementRevision, languageAcknowledgementRevision) || other.languageAcknowledgementRevision == languageAcknowledgementRevision)&&(identical(other.acknowledgedLanguage, acknowledgedLanguage) || other.acknowledgedLanguage == acknowledgedLanguage)&&(identical(other.paymentState, paymentState) || other.paymentState == paymentState)&&(identical(other.entitlementRefreshError, entitlementRefreshError) || other.entitlementRefreshError == entitlementRefreshError)&&(identical(other.isRefreshingEntitlement, isRefreshingEntitlement) || other.isRefreshingEntitlement == isRefreshingEntitlement)&&(identical(other.logoutStatus, logoutStatus) || other.logoutStatus == logoutStatus)&&(identical(other.logoutError, logoutError) || other.logoutError == logoutError)&&(identical(other.deleteAccountStatus, deleteAccountStatus) || other.deleteAccountStatus == deleteAccountStatus)&&(identical(other.deleteAccountError, deleteAccountError) || other.deleteAccountError == deleteAccountError));
}


@override
int get hashCode {
    return Object.hash(runtimeType,user,languageAcknowledgementRevision,acknowledgedLanguage,paymentState,entitlementRefreshError,isRefreshingEntitlement,logoutStatus,logoutError,deleteAccountStatus,deleteAccountError);
}

@override
String toString() {
    return 'AuthState.authenticated(user: $user, languageAcknowledgementRevision: $languageAcknowledgementRevision, acknowledgedLanguage: $acknowledgedLanguage, paymentState: $paymentState, entitlementRefreshError: $entitlementRefreshError, isRefreshingEntitlement: $isRefreshingEntitlement, logoutStatus: $logoutStatus, logoutError: $logoutError, deleteAccountStatus: $deleteAccountStatus, deleteAccountError: $deleteAccountError)';
}


}

/// @nodoc
abstract mixin class $AuthAuthenticatedCopyWith<$Res> implements $AuthStateCopyWith<$Res> {
  factory $AuthAuthenticatedCopyWith(AuthAuthenticated value, $Res Function(AuthAuthenticated) _then) = _$AuthAuthenticatedCopyWithImpl;
@useResult
$Res call({
 UserEntity user, int languageAcknowledgementRevision, AppLanguageChoice? acknowledgedLanguage, PaymentStateSnapshotEntity? paymentState, AppFailure? entitlementRefreshError, bool isRefreshingEntitlement, AppBlocStatus logoutStatus, AppFailure? logoutError, AppBlocStatus deleteAccountStatus, AppFailure? deleteAccountError
});


$UserEntityCopyWith<$Res> get user;$PaymentStateSnapshotEntityCopyWith<$Res>? get paymentState;

}
/// @nodoc
class _$AuthAuthenticatedCopyWithImpl<$Res>
    implements $AuthAuthenticatedCopyWith<$Res> {
  _$AuthAuthenticatedCopyWithImpl(this._self, this._then);

  final AuthAuthenticated _self;
  final $Res Function(AuthAuthenticated) _then;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = null,Object? languageAcknowledgementRevision = null,Object? acknowledgedLanguage = freezed,Object? paymentState = freezed,Object? entitlementRefreshError = freezed,Object? isRefreshingEntitlement = null,Object? logoutStatus = null,Object? logoutError = freezed,Object? deleteAccountStatus = null,Object? deleteAccountError = freezed,}) {
  return _then(AuthAuthenticated(
null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity,languageAcknowledgementRevision: null == languageAcknowledgementRevision ? _self.languageAcknowledgementRevision : languageAcknowledgementRevision // ignore: cast_nullable_to_non_nullable
as int,acknowledgedLanguage: freezed == acknowledgedLanguage ? _self.acknowledgedLanguage : acknowledgedLanguage // ignore: cast_nullable_to_non_nullable
as AppLanguageChoice?,paymentState: freezed == paymentState ? _self.paymentState : paymentState // ignore: cast_nullable_to_non_nullable
as PaymentStateSnapshotEntity?,entitlementRefreshError: freezed == entitlementRefreshError ? _self.entitlementRefreshError : entitlementRefreshError // ignore: cast_nullable_to_non_nullable
as AppFailure?,isRefreshingEntitlement: null == isRefreshingEntitlement ? _self.isRefreshingEntitlement : isRefreshingEntitlement // ignore: cast_nullable_to_non_nullable
as bool,logoutStatus: null == logoutStatus ? _self.logoutStatus : logoutStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,logoutError: freezed == logoutError ? _self.logoutError : logoutError // ignore: cast_nullable_to_non_nullable
as AppFailure?,deleteAccountStatus: null == deleteAccountStatus ? _self.deleteAccountStatus : deleteAccountStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,deleteAccountError: freezed == deleteAccountError ? _self.deleteAccountError : deleteAccountError // ignore: cast_nullable_to_non_nullable
as AppFailure?,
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
}/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentStateSnapshotEntityCopyWith<$Res>? get paymentState {
    if (_self.paymentState == null) {
    return null;
  }

  return $PaymentStateSnapshotEntityCopyWith<$Res>(_self.paymentState!, (value) {
    return _then(_self.copyWith(paymentState: value));
  });
}
}

/// @nodoc


class AuthOnboardingRequired implements AuthState {
  const AuthOnboardingRequired(this.user, {this.languageAcknowledgementRevision = 0, this.acknowledgedLanguage, this.paymentState, this.entitlementRefreshError, this.isRefreshingEntitlement = false, this.isColdStartSession = false});
  

 final  UserEntity user;
/// Successful current-session account language confirmation, independent
/// of cached user.language equality; zero means not yet acknowledged.
@JsonKey() final  int languageAcknowledgementRevision;
/// The canonical active choice confirmed by that acknowledgement.
 final  AppLanguageChoice? acknowledgedLanguage;
 final  PaymentStateSnapshotEntity? paymentState;
 final  AppFailure? entitlementRefreshError;
/// True while a payment-state refresh is in flight for this session.
@JsonKey() final  bool isRefreshingEntitlement;
/// True only when this onboarding state came from startup restoration.
@JsonKey() final  bool isColdStartSession;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthOnboardingRequiredCopyWith<AuthOnboardingRequired> get copyWith => _$AuthOnboardingRequiredCopyWithImpl<AuthOnboardingRequired>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthOnboardingRequired&&(identical(other.user, user) || other.user == user)&&(identical(other.languageAcknowledgementRevision, languageAcknowledgementRevision) || other.languageAcknowledgementRevision == languageAcknowledgementRevision)&&(identical(other.acknowledgedLanguage, acknowledgedLanguage) || other.acknowledgedLanguage == acknowledgedLanguage)&&(identical(other.paymentState, paymentState) || other.paymentState == paymentState)&&(identical(other.entitlementRefreshError, entitlementRefreshError) || other.entitlementRefreshError == entitlementRefreshError)&&(identical(other.isRefreshingEntitlement, isRefreshingEntitlement) || other.isRefreshingEntitlement == isRefreshingEntitlement)&&(identical(other.isColdStartSession, isColdStartSession) || other.isColdStartSession == isColdStartSession));
}


@override
int get hashCode {
    return Object.hash(runtimeType,user,languageAcknowledgementRevision,acknowledgedLanguage,paymentState,entitlementRefreshError,isRefreshingEntitlement,isColdStartSession);
}

@override
String toString() {
    return 'AuthState.onboardingRequired(user: $user, languageAcknowledgementRevision: $languageAcknowledgementRevision, acknowledgedLanguage: $acknowledgedLanguage, paymentState: $paymentState, entitlementRefreshError: $entitlementRefreshError, isRefreshingEntitlement: $isRefreshingEntitlement, isColdStartSession: $isColdStartSession)';
}


}

/// @nodoc
abstract mixin class $AuthOnboardingRequiredCopyWith<$Res> implements $AuthStateCopyWith<$Res> {
  factory $AuthOnboardingRequiredCopyWith(AuthOnboardingRequired value, $Res Function(AuthOnboardingRequired) _then) = _$AuthOnboardingRequiredCopyWithImpl;
@useResult
$Res call({
 UserEntity user, int languageAcknowledgementRevision, AppLanguageChoice? acknowledgedLanguage, PaymentStateSnapshotEntity? paymentState, AppFailure? entitlementRefreshError, bool isRefreshingEntitlement, bool isColdStartSession
});


$UserEntityCopyWith<$Res> get user;$PaymentStateSnapshotEntityCopyWith<$Res>? get paymentState;

}
/// @nodoc
class _$AuthOnboardingRequiredCopyWithImpl<$Res>
    implements $AuthOnboardingRequiredCopyWith<$Res> {
  _$AuthOnboardingRequiredCopyWithImpl(this._self, this._then);

  final AuthOnboardingRequired _self;
  final $Res Function(AuthOnboardingRequired) _then;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = null,Object? languageAcknowledgementRevision = null,Object? acknowledgedLanguage = freezed,Object? paymentState = freezed,Object? entitlementRefreshError = freezed,Object? isRefreshingEntitlement = null,Object? isColdStartSession = null,}) {
  return _then(AuthOnboardingRequired(
null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity,languageAcknowledgementRevision: null == languageAcknowledgementRevision ? _self.languageAcknowledgementRevision : languageAcknowledgementRevision // ignore: cast_nullable_to_non_nullable
as int,acknowledgedLanguage: freezed == acknowledgedLanguage ? _self.acknowledgedLanguage : acknowledgedLanguage // ignore: cast_nullable_to_non_nullable
as AppLanguageChoice?,paymentState: freezed == paymentState ? _self.paymentState : paymentState // ignore: cast_nullable_to_non_nullable
as PaymentStateSnapshotEntity?,entitlementRefreshError: freezed == entitlementRefreshError ? _self.entitlementRefreshError : entitlementRefreshError // ignore: cast_nullable_to_non_nullable
as AppFailure?,isRefreshingEntitlement: null == isRefreshingEntitlement ? _self.isRefreshingEntitlement : isRefreshingEntitlement // ignore: cast_nullable_to_non_nullable
as bool,isColdStartSession: null == isColdStartSession ? _self.isColdStartSession : isColdStartSession // ignore: cast_nullable_to_non_nullable
as bool,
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
}/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentStateSnapshotEntityCopyWith<$Res>? get paymentState {
    if (_self.paymentState == null) {
    return null;
  }

  return $PaymentStateSnapshotEntityCopyWith<$Res>(_self.paymentState!, (value) {
    return _then(_self.copyWith(paymentState: value));
  });
}
}

/// @nodoc


class AuthUnauthenticated implements AuthState {
  const AuthUnauthenticated({this.reason});
  

 final  String? reason;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthUnauthenticatedCopyWith<AuthUnauthenticated> get copyWith => _$AuthUnauthenticatedCopyWithImpl<AuthUnauthenticated>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthUnauthenticated&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'AuthState.unauthenticated(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $AuthUnauthenticatedCopyWith<$Res> implements $AuthStateCopyWith<$Res> {
  factory $AuthUnauthenticatedCopyWith(AuthUnauthenticated value, $Res Function(AuthUnauthenticated) _then) = _$AuthUnauthenticatedCopyWithImpl;
@useResult
$Res call({
 String? reason
});




}
/// @nodoc
class _$AuthUnauthenticatedCopyWithImpl<$Res>
    implements $AuthUnauthenticatedCopyWith<$Res> {
  _$AuthUnauthenticatedCopyWithImpl(this._self, this._then);

  final AuthUnauthenticated _self;
  final $Res Function(AuthUnauthenticated) _then;

/// Create a copy of AuthState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = freezed,}) {
  return _then(AuthUnauthenticated(
reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
