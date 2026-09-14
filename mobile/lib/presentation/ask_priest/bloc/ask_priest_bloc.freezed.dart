// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ask_priest_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AskPriestEvent {

 String get question;
/// Create a copy of AskPriestEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AskPriestEventCopyWith<AskPriestEvent> get copyWith => _$AskPriestEventCopyWithImpl<AskPriestEvent>(this as AskPriestEvent, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AskPriestEvent&&(identical(other.question, question) || other.question == question));
}


@override
int get hashCode => Object.hash(runtimeType,question);

@override
String toString() {
  return 'AskPriestEvent(question: $question)';
}


}

/// @nodoc
abstract mixin class $AskPriestEventCopyWith<$Res>  {
  factory $AskPriestEventCopyWith(AskPriestEvent value, $Res Function(AskPriestEvent) _then) = _$AskPriestEventCopyWithImpl;
@useResult
$Res call({
 String question
});




}
/// @nodoc
class _$AskPriestEventCopyWithImpl<$Res>
    implements $AskPriestEventCopyWith<$Res> {
  _$AskPriestEventCopyWithImpl(this._self, this._then);

  final AskPriestEvent _self;
  final $Res Function(AskPriestEvent) _then;

/// Create a copy of AskPriestEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? question = null,}) {
  return _then(_self.copyWith(
question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AskPriestEvent].
extension AskPriestEventPatterns on AskPriestEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AskPriestSubmitted value)?  submitted,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AskPriestSubmitted() when submitted != null:
return submitted(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AskPriestSubmitted value)  submitted,}){
final _that = this;
switch (_that) {
case AskPriestSubmitted():
return submitted(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AskPriestSubmitted value)?  submitted,}){
final _that = this;
switch (_that) {
case AskPriestSubmitted() when submitted != null:
return submitted(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String question)?  submitted,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AskPriestSubmitted() when submitted != null:
return submitted(_that.question);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String question)  submitted,}) {final _that = this;
switch (_that) {
case AskPriestSubmitted():
return submitted(_that.question);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String question)?  submitted,}) {final _that = this;
switch (_that) {
case AskPriestSubmitted() when submitted != null:
return submitted(_that.question);case _:
  return null;

}
}

}

/// @nodoc


class AskPriestSubmitted implements AskPriestEvent {
  const AskPriestSubmitted(this.question);
  

@override final  String question;

/// Create a copy of AskPriestEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AskPriestSubmittedCopyWith<AskPriestSubmitted> get copyWith => _$AskPriestSubmittedCopyWithImpl<AskPriestSubmitted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AskPriestSubmitted&&(identical(other.question, question) || other.question == question));
}


@override
int get hashCode => Object.hash(runtimeType,question);

@override
String toString() {
  return 'AskPriestEvent.submitted(question: $question)';
}


}

/// @nodoc
abstract mixin class $AskPriestSubmittedCopyWith<$Res> implements $AskPriestEventCopyWith<$Res> {
  factory $AskPriestSubmittedCopyWith(AskPriestSubmitted value, $Res Function(AskPriestSubmitted) _then) = _$AskPriestSubmittedCopyWithImpl;
@override @useResult
$Res call({
 String question
});




}
/// @nodoc
class _$AskPriestSubmittedCopyWithImpl<$Res>
    implements $AskPriestSubmittedCopyWith<$Res> {
  _$AskPriestSubmittedCopyWithImpl(this._self, this._then);

  final AskPriestSubmitted _self;
  final $Res Function(AskPriestSubmitted) _then;

/// Create a copy of AskPriestEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? question = null,}) {
  return _then(AskPriestSubmitted(
null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$AskPriestState {

 AppBlocStatus get status; AskTurnEntity? get submittedTurn; ApiException? get error;
/// Create a copy of AskPriestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AskPriestStateCopyWith<AskPriestState> get copyWith => _$AskPriestStateCopyWithImpl<AskPriestState>(this as AskPriestState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AskPriestState&&(identical(other.status, status) || other.status == status)&&(identical(other.submittedTurn, submittedTurn) || other.submittedTurn == submittedTurn)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,status,submittedTurn,error);

@override
String toString() {
  return 'AskPriestState(status: $status, submittedTurn: $submittedTurn, error: $error)';
}


}

/// @nodoc
abstract mixin class $AskPriestStateCopyWith<$Res>  {
  factory $AskPriestStateCopyWith(AskPriestState value, $Res Function(AskPriestState) _then) = _$AskPriestStateCopyWithImpl;
@useResult
$Res call({
 AppBlocStatus status, AskTurnEntity? submittedTurn, ApiException? error
});


$AskTurnEntityCopyWith<$Res>? get submittedTurn;

}
/// @nodoc
class _$AskPriestStateCopyWithImpl<$Res>
    implements $AskPriestStateCopyWith<$Res> {
  _$AskPriestStateCopyWithImpl(this._self, this._then);

  final AskPriestState _self;
  final $Res Function(AskPriestState) _then;

/// Create a copy of AskPriestState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? submittedTurn = freezed,Object? error = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,submittedTurn: freezed == submittedTurn ? _self.submittedTurn : submittedTurn // ignore: cast_nullable_to_non_nullable
as AskTurnEntity?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}
/// Create a copy of AskPriestState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AskTurnEntityCopyWith<$Res>? get submittedTurn {
    if (_self.submittedTurn == null) {
    return null;
  }

  return $AskTurnEntityCopyWith<$Res>(_self.submittedTurn!, (value) {
    return _then(_self.copyWith(submittedTurn: value));
  });
}
}


/// Adds pattern-matching-related methods to [AskPriestState].
extension AskPriestStatePatterns on AskPriestState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AskPriestState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AskPriestState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AskPriestState value)  $default,){
final _that = this;
switch (_that) {
case _AskPriestState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AskPriestState value)?  $default,){
final _that = this;
switch (_that) {
case _AskPriestState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppBlocStatus status,  AskTurnEntity? submittedTurn,  ApiException? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AskPriestState() when $default != null:
return $default(_that.status,_that.submittedTurn,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppBlocStatus status,  AskTurnEntity? submittedTurn,  ApiException? error)  $default,) {final _that = this;
switch (_that) {
case _AskPriestState():
return $default(_that.status,_that.submittedTurn,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppBlocStatus status,  AskTurnEntity? submittedTurn,  ApiException? error)?  $default,) {final _that = this;
switch (_that) {
case _AskPriestState() when $default != null:
return $default(_that.status,_that.submittedTurn,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _AskPriestState implements AskPriestState {
  const _AskPriestState({this.status = AppBlocStatus.initial, this.submittedTurn, this.error});
  

@override@JsonKey() final  AppBlocStatus status;
@override final  AskTurnEntity? submittedTurn;
@override final  ApiException? error;

/// Create a copy of AskPriestState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AskPriestStateCopyWith<_AskPriestState> get copyWith => __$AskPriestStateCopyWithImpl<_AskPriestState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AskPriestState&&(identical(other.status, status) || other.status == status)&&(identical(other.submittedTurn, submittedTurn) || other.submittedTurn == submittedTurn)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,status,submittedTurn,error);

@override
String toString() {
  return 'AskPriestState(status: $status, submittedTurn: $submittedTurn, error: $error)';
}


}

/// @nodoc
abstract mixin class _$AskPriestStateCopyWith<$Res> implements $AskPriestStateCopyWith<$Res> {
  factory _$AskPriestStateCopyWith(_AskPriestState value, $Res Function(_AskPriestState) _then) = __$AskPriestStateCopyWithImpl;
@override @useResult
$Res call({
 AppBlocStatus status, AskTurnEntity? submittedTurn, ApiException? error
});


@override $AskTurnEntityCopyWith<$Res>? get submittedTurn;

}
/// @nodoc
class __$AskPriestStateCopyWithImpl<$Res>
    implements _$AskPriestStateCopyWith<$Res> {
  __$AskPriestStateCopyWithImpl(this._self, this._then);

  final _AskPriestState _self;
  final $Res Function(_AskPriestState) _then;

/// Create a copy of AskPriestState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? submittedTurn = freezed,Object? error = freezed,}) {
  return _then(_AskPriestState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,submittedTurn: freezed == submittedTurn ? _self.submittedTurn : submittedTurn // ignore: cast_nullable_to_non_nullable
as AskTurnEntity?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}

/// Create a copy of AskPriestState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AskTurnEntityCopyWith<$Res>? get submittedTurn {
    if (_self.submittedTurn == null) {
    return null;
  }

  return $AskTurnEntityCopyWith<$Res>(_self.submittedTurn!, (value) {
    return _then(_self.copyWith(submittedTurn: value));
  });
}
}

// dart format on
