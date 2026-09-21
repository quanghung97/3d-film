// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_profile_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UserProfileEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfileEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'UserProfileEvent()';
}


}

/// @nodoc
class $UserProfileEventCopyWith<$Res>  {
$UserProfileEventCopyWith(UserProfileEvent _, $Res Function(UserProfileEvent) __);
}


/// Adds pattern-matching-related methods to [UserProfileEvent].
extension UserProfileEventPatterns on UserProfileEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( UserProfileStarted value)?  started,TResult Function( UserProfileGetUser value)?  getUser,required TResult orElse(),}){
final _that = this;
switch (_that) {
case UserProfileStarted() when started != null:
return started(_that);case UserProfileGetUser() when getUser != null:
return getUser(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( UserProfileStarted value)  started,required TResult Function( UserProfileGetUser value)  getUser,}){
final _that = this;
switch (_that) {
case UserProfileStarted():
return started(_that);case UserProfileGetUser():
return getUser(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( UserProfileStarted value)?  started,TResult? Function( UserProfileGetUser value)?  getUser,}){
final _that = this;
switch (_that) {
case UserProfileStarted() when started != null:
return started(_that);case UserProfileGetUser() when getUser != null:
return getUser(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( UserEntity? initialUser,  bool needFetch)?  started,TResult Function()?  getUser,required TResult orElse(),}) {final _that = this;
switch (_that) {
case UserProfileStarted() when started != null:
return started(_that.initialUser,_that.needFetch);case UserProfileGetUser() when getUser != null:
return getUser();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( UserEntity? initialUser,  bool needFetch)  started,required TResult Function()  getUser,}) {final _that = this;
switch (_that) {
case UserProfileStarted():
return started(_that.initialUser,_that.needFetch);case UserProfileGetUser():
return getUser();case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( UserEntity? initialUser,  bool needFetch)?  started,TResult? Function()?  getUser,}) {final _that = this;
switch (_that) {
case UserProfileStarted() when started != null:
return started(_that.initialUser,_that.needFetch);case UserProfileGetUser() when getUser != null:
return getUser();case _:
  return null;

}
}

}

/// @nodoc


class UserProfileStarted implements UserProfileEvent {
  const UserProfileStarted({this.initialUser, this.needFetch = false});
  

 final  UserEntity? initialUser;
@JsonKey() final  bool needFetch;

/// Create a copy of UserProfileEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserProfileStartedCopyWith<UserProfileStarted> get copyWith => _$UserProfileStartedCopyWithImpl<UserProfileStarted>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfileStarted&&(identical(other.initialUser, initialUser) || other.initialUser == initialUser)&&(identical(other.needFetch, needFetch) || other.needFetch == needFetch));
}


@override
int get hashCode {
    return Object.hash(runtimeType,initialUser,needFetch);
}

@override
String toString() {
    return 'UserProfileEvent.started(initialUser: $initialUser, needFetch: $needFetch)';
}


}

/// @nodoc
abstract mixin class $UserProfileStartedCopyWith<$Res> implements $UserProfileEventCopyWith<$Res> {
  factory $UserProfileStartedCopyWith(UserProfileStarted value, $Res Function(UserProfileStarted) _then) = _$UserProfileStartedCopyWithImpl;
@useResult
$Res call({
 UserEntity? initialUser, bool needFetch
});


$UserEntityCopyWith<$Res>? get initialUser;

}
/// @nodoc
class _$UserProfileStartedCopyWithImpl<$Res>
    implements $UserProfileStartedCopyWith<$Res> {
  _$UserProfileStartedCopyWithImpl(this._self, this._then);

  final UserProfileStarted _self;
  final $Res Function(UserProfileStarted) _then;

/// Create a copy of UserProfileEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? initialUser = freezed,Object? needFetch = null,}) {
  return _then(UserProfileStarted(
initialUser: freezed == initialUser ? _self.initialUser : initialUser // ignore: cast_nullable_to_non_nullable
as UserEntity?,needFetch: null == needFetch ? _self.needFetch : needFetch // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of UserProfileEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserEntityCopyWith<$Res>? get initialUser {
    if (_self.initialUser == null) {
    return null;
  }

  return $UserEntityCopyWith<$Res>(_self.initialUser!, (value) {
    return _then(_self.copyWith(initialUser: value));
  });
}
}

/// @nodoc


class UserProfileGetUser implements UserProfileEvent {
  const UserProfileGetUser();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfileGetUser);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'UserProfileEvent.getUser()';
}


}




/// @nodoc
mixin _$UserProfileState {

 AppBlocStatus get status; UserEntity? get user; ApiException? get error;
/// Create a copy of UserProfileState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserProfileStateCopyWith<UserProfileState> get copyWith => _$UserProfileStateCopyWithImpl<UserProfileState>(this as UserProfileState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UserProfileState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfileState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.user, _this.user) || other.user == _this.user)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as UserProfileState;
  return Object.hash(runtimeType,_this.status,_this.user,_this.error);
}

@override
String toString() {
  final _this = this as UserProfileState;
  return 'UserProfileState(status: ${_this.status}, user: ${_this.user}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $UserProfileStateCopyWith<$Res>  {
  factory $UserProfileStateCopyWith(UserProfileState value, $Res Function(UserProfileState) _then) = _$UserProfileStateCopyWithImpl;
@useResult
$Res call({
 AppBlocStatus status, UserEntity? user, ApiException? error
});


$UserEntityCopyWith<$Res>? get user;

}
/// @nodoc
class _$UserProfileStateCopyWithImpl<$Res>
    implements $UserProfileStateCopyWith<$Res> {
  _$UserProfileStateCopyWithImpl(this._self, this._then);

  final UserProfileState _self;
  final $Res Function(UserProfileState) _then;

/// Create a copy of UserProfileState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? user = freezed,Object? error = freezed,}) {
  return _then(UserProfileState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}
/// Create a copy of UserProfileState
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


/// Adds pattern-matching-related methods to [UserProfileState].
extension UserProfileStatePatterns on UserProfileState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserProfileState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserProfileState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserProfileState value)  $default,){
final _that = this;
switch (_that) {
case _UserProfileState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserProfileState value)?  $default,){
final _that = this;
switch (_that) {
case _UserProfileState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppBlocStatus status,  UserEntity? user,  ApiException? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserProfileState() when $default != null:
return $default(_that.status,_that.user,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppBlocStatus status,  UserEntity? user,  ApiException? error)  $default,) {final _that = this;
switch (_that) {
case _UserProfileState():
return $default(_that.status,_that.user,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppBlocStatus status,  UserEntity? user,  ApiException? error)?  $default,) {final _that = this;
switch (_that) {
case _UserProfileState() when $default != null:
return $default(_that.status,_that.user,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _UserProfileState implements UserProfileState {
  const _UserProfileState({this.status = AppBlocStatus.initial, this.user, this.error});
  

@override@JsonKey() final  AppBlocStatus status;
@override final  UserEntity? user;
@override final  ApiException? error;

/// Create a copy of UserProfileState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserProfileStateCopyWith<_UserProfileState> get copyWith => __$UserProfileStateCopyWithImpl<_UserProfileState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserProfileState&&(identical(other.status, status) || other.status == status)&&(identical(other.user, user) || other.user == user)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,user,error);
}

@override
String toString() {
    return 'UserProfileState(status: $status, user: $user, error: $error)';
}


}

/// @nodoc
abstract mixin class _$UserProfileStateCopyWith<$Res> implements $UserProfileStateCopyWith<$Res> {
  factory _$UserProfileStateCopyWith(_UserProfileState value, $Res Function(_UserProfileState) _then) = __$UserProfileStateCopyWithImpl;
@override @useResult
$Res call({
 AppBlocStatus status, UserEntity? user, ApiException? error
});


@override $UserEntityCopyWith<$Res>? get user;

}
/// @nodoc
class __$UserProfileStateCopyWithImpl<$Res>
    implements _$UserProfileStateCopyWith<$Res> {
  __$UserProfileStateCopyWithImpl(this._self, this._then);

  final _UserProfileState _self;
  final $Res Function(_UserProfileState) _then;

/// Create a copy of UserProfileState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? user = freezed,Object? error = freezed,}) {
  return _then(_UserProfileState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}

/// Create a copy of UserProfileState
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
