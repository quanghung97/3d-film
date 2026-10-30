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

/// Domain user associated with the authenticated session.
 UserEntity get user;/// Current subscription tier and interpretation preferences.
 EntitlementEntity get entitlement;
/// Create a copy of AuthSessionEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthSessionEntityCopyWith<AuthSessionEntity> get copyWith => _$AuthSessionEntityCopyWithImpl<AuthSessionEntity>(this as AuthSessionEntity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuthSessionEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthSessionEntity&&(identical(other.user, _this.user) || other.user == _this.user)&&(identical(other.entitlement, _this.entitlement) || other.entitlement == _this.entitlement));
}


@override
int get hashCode {
  final _this = this as AuthSessionEntity;
  return Object.hash(runtimeType,_this.user,_this.entitlement);
}

@override
String toString() {
  final _this = this as AuthSessionEntity;
  return 'AuthSessionEntity(user: ${_this.user}, entitlement: ${_this.entitlement})';
}


}

/// @nodoc
abstract mixin class $AuthSessionEntityCopyWith<$Res>  {
  factory $AuthSessionEntityCopyWith(AuthSessionEntity value, $Res Function(AuthSessionEntity) _then) = _$AuthSessionEntityCopyWithImpl;
@useResult
$Res call({
 UserEntity user, EntitlementEntity entitlement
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
@pragma('vm:prefer-inline') @override $Res call({Object? user = null,Object? entitlement = null,}) {
  return _then(AuthSessionEntity(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity,entitlement: null == entitlement ? _self.entitlement : entitlement // ignore: cast_nullable_to_non_nullable
as EntitlementEntity,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( UserEntity user,  EntitlementEntity entitlement)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthSessionEntity() when $default != null:
return $default(_that.user,_that.entitlement);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( UserEntity user,  EntitlementEntity entitlement)  $default,) {final _that = this;
switch (_that) {
case _AuthSessionEntity():
return $default(_that.user,_that.entitlement);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( UserEntity user,  EntitlementEntity entitlement)?  $default,) {final _that = this;
switch (_that) {
case _AuthSessionEntity() when $default != null:
return $default(_that.user,_that.entitlement);case _:
  return null;

}
}

}

/// @nodoc


class _AuthSessionEntity implements AuthSessionEntity {
  const _AuthSessionEntity({required this.user, required this.entitlement});
  

/// Domain user associated with the authenticated session.
@override final  UserEntity user;
/// Current subscription tier and interpretation preferences.
@override final  EntitlementEntity entitlement;

/// Create a copy of AuthSessionEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthSessionEntityCopyWith<_AuthSessionEntity> get copyWith => __$AuthSessionEntityCopyWithImpl<_AuthSessionEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthSessionEntity&&(identical(other.user, user) || other.user == user)&&(identical(other.entitlement, entitlement) || other.entitlement == entitlement));
}


@override
int get hashCode {
    return Object.hash(runtimeType,user,entitlement);
}

@override
String toString() {
    return 'AuthSessionEntity(user: $user, entitlement: $entitlement)';
}


}

/// @nodoc
abstract mixin class _$AuthSessionEntityCopyWith<$Res> implements $AuthSessionEntityCopyWith<$Res> {
  factory _$AuthSessionEntityCopyWith(_AuthSessionEntity value, $Res Function(_AuthSessionEntity) _then) = __$AuthSessionEntityCopyWithImpl;
@override @useResult
$Res call({
 UserEntity user, EntitlementEntity entitlement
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
@override @pragma('vm:prefer-inline') $Res call({Object? user = null,Object? entitlement = null,}) {
  return _then(_AuthSessionEntity(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity,entitlement: null == entitlement ? _self.entitlement : entitlement // ignore: cast_nullable_to_non_nullable
as EntitlementEntity,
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
