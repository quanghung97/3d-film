// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'onboarding_submit_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OnboardingSubmitResult {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingSubmitResult);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OnboardingSubmitResult()';
}


}

/// @nodoc
class $OnboardingSubmitResultCopyWith<$Res>  {
$OnboardingSubmitResultCopyWith(OnboardingSubmitResult _, $Res Function(OnboardingSubmitResult) __);
}


/// Adds pattern-matching-related methods to [OnboardingSubmitResult].
extension OnboardingSubmitResultPatterns on OnboardingSubmitResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( OnboardingSubmitIntermediate value)?  intermediate,TResult Function( OnboardingSubmitFinalSession value)?  finalSession,required TResult orElse(),}){
final _that = this;
switch (_that) {
case OnboardingSubmitIntermediate() when intermediate != null:
return intermediate(_that);case OnboardingSubmitFinalSession() when finalSession != null:
return finalSession(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( OnboardingSubmitIntermediate value)  intermediate,required TResult Function( OnboardingSubmitFinalSession value)  finalSession,}){
final _that = this;
switch (_that) {
case OnboardingSubmitIntermediate():
return intermediate(_that);case OnboardingSubmitFinalSession():
return finalSession(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( OnboardingSubmitIntermediate value)?  intermediate,TResult? Function( OnboardingSubmitFinalSession value)?  finalSession,}){
final _that = this;
switch (_that) {
case OnboardingSubmitIntermediate() when intermediate != null:
return intermediate(_that);case OnboardingSubmitFinalSession() when finalSession != null:
return finalSession(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( UserEntity user)?  intermediate,TResult Function( AuthSessionEntity session)?  finalSession,required TResult orElse(),}) {final _that = this;
switch (_that) {
case OnboardingSubmitIntermediate() when intermediate != null:
return intermediate(_that.user);case OnboardingSubmitFinalSession() when finalSession != null:
return finalSession(_that.session);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( UserEntity user)  intermediate,required TResult Function( AuthSessionEntity session)  finalSession,}) {final _that = this;
switch (_that) {
case OnboardingSubmitIntermediate():
return intermediate(_that.user);case OnboardingSubmitFinalSession():
return finalSession(_that.session);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( UserEntity user)?  intermediate,TResult? Function( AuthSessionEntity session)?  finalSession,}) {final _that = this;
switch (_that) {
case OnboardingSubmitIntermediate() when intermediate != null:
return intermediate(_that.user);case OnboardingSubmitFinalSession() when finalSession != null:
return finalSession(_that.session);case _:
  return null;

}
}

}

/// @nodoc


class OnboardingSubmitIntermediate implements OnboardingSubmitResult {
  const OnboardingSubmitIntermediate(this.user);
  

 final  UserEntity user;

/// Create a copy of OnboardingSubmitResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingSubmitIntermediateCopyWith<OnboardingSubmitIntermediate> get copyWith => _$OnboardingSubmitIntermediateCopyWithImpl<OnboardingSubmitIntermediate>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingSubmitIntermediate&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode {
    return Object.hash(runtimeType,user);
}

@override
String toString() {
    return 'OnboardingSubmitResult.intermediate(user: $user)';
}


}

/// @nodoc
abstract mixin class $OnboardingSubmitIntermediateCopyWith<$Res> implements $OnboardingSubmitResultCopyWith<$Res> {
  factory $OnboardingSubmitIntermediateCopyWith(OnboardingSubmitIntermediate value, $Res Function(OnboardingSubmitIntermediate) _then) = _$OnboardingSubmitIntermediateCopyWithImpl;
@useResult
$Res call({
 UserEntity user
});


$UserEntityCopyWith<$Res> get user;

}
/// @nodoc
class _$OnboardingSubmitIntermediateCopyWithImpl<$Res>
    implements $OnboardingSubmitIntermediateCopyWith<$Res> {
  _$OnboardingSubmitIntermediateCopyWithImpl(this._self, this._then);

  final OnboardingSubmitIntermediate _self;
  final $Res Function(OnboardingSubmitIntermediate) _then;

/// Create a copy of OnboardingSubmitResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = null,}) {
  return _then(OnboardingSubmitIntermediate(
null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity,
  ));
}

/// Create a copy of OnboardingSubmitResult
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


class OnboardingSubmitFinalSession implements OnboardingSubmitResult {
  const OnboardingSubmitFinalSession(this.session);
  

 final  AuthSessionEntity session;

/// Create a copy of OnboardingSubmitResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingSubmitFinalSessionCopyWith<OnboardingSubmitFinalSession> get copyWith => _$OnboardingSubmitFinalSessionCopyWithImpl<OnboardingSubmitFinalSession>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingSubmitFinalSession&&(identical(other.session, session) || other.session == session));
}


@override
int get hashCode {
    return Object.hash(runtimeType,session);
}

@override
String toString() {
    return 'OnboardingSubmitResult.finalSession(session: $session)';
}


}

/// @nodoc
abstract mixin class $OnboardingSubmitFinalSessionCopyWith<$Res> implements $OnboardingSubmitResultCopyWith<$Res> {
  factory $OnboardingSubmitFinalSessionCopyWith(OnboardingSubmitFinalSession value, $Res Function(OnboardingSubmitFinalSession) _then) = _$OnboardingSubmitFinalSessionCopyWithImpl;
@useResult
$Res call({
 AuthSessionEntity session
});


$AuthSessionEntityCopyWith<$Res> get session;

}
/// @nodoc
class _$OnboardingSubmitFinalSessionCopyWithImpl<$Res>
    implements $OnboardingSubmitFinalSessionCopyWith<$Res> {
  _$OnboardingSubmitFinalSessionCopyWithImpl(this._self, this._then);

  final OnboardingSubmitFinalSession _self;
  final $Res Function(OnboardingSubmitFinalSession) _then;

/// Create a copy of OnboardingSubmitResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? session = null,}) {
  return _then(OnboardingSubmitFinalSession(
null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as AuthSessionEntity,
  ));
}

/// Create a copy of OnboardingSubmitResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthSessionEntityCopyWith<$Res> get session {
  
  return $AuthSessionEntityCopyWith<$Res>(_self.session, (value) {
    return _then(_self.copyWith(session: value));
  });
}
}

// dart format on
