// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ask_letter_list_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AskLetterListEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AskLetterListEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AskLetterListEvent()';
}


}

/// @nodoc
class $AskLetterListEventCopyWith<$Res>  {
$AskLetterListEventCopyWith(AskLetterListEvent _, $Res Function(AskLetterListEvent) __);
}


/// Adds pattern-matching-related methods to [AskLetterListEvent].
extension AskLetterListEventPatterns on AskLetterListEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AskLetterListStarted value)?  started,TResult Function( AskLetterListRefreshed value)?  refreshed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AskLetterListStarted() when started != null:
return started(_that);case AskLetterListRefreshed() when refreshed != null:
return refreshed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AskLetterListStarted value)  started,required TResult Function( AskLetterListRefreshed value)  refreshed,}){
final _that = this;
switch (_that) {
case AskLetterListStarted():
return started(_that);case AskLetterListRefreshed():
return refreshed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AskLetterListStarted value)?  started,TResult? Function( AskLetterListRefreshed value)?  refreshed,}){
final _that = this;
switch (_that) {
case AskLetterListStarted() when started != null:
return started(_that);case AskLetterListRefreshed() when refreshed != null:
return refreshed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  refreshed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AskLetterListStarted() when started != null:
return started();case AskLetterListRefreshed() when refreshed != null:
return refreshed();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  refreshed,}) {final _that = this;
switch (_that) {
case AskLetterListStarted():
return started();case AskLetterListRefreshed():
return refreshed();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  refreshed,}) {final _that = this;
switch (_that) {
case AskLetterListStarted() when started != null:
return started();case AskLetterListRefreshed() when refreshed != null:
return refreshed();case _:
  return null;

}
}

}

/// @nodoc


class AskLetterListStarted implements AskLetterListEvent {
  const AskLetterListStarted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AskLetterListStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AskLetterListEvent.started()';
}


}




/// @nodoc


class AskLetterListRefreshed implements AskLetterListEvent {
  const AskLetterListRefreshed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AskLetterListRefreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'AskLetterListEvent.refreshed()';
}


}




/// @nodoc
mixin _$AskLetterListState {

 AppBlocStatus get status; List<AskTurnEntity> get turns; ApiException? get error;
/// Create a copy of AskLetterListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AskLetterListStateCopyWith<AskLetterListState> get copyWith => _$AskLetterListStateCopyWithImpl<AskLetterListState>(this as AskLetterListState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AskLetterListState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.turns, turns)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(turns),error);

@override
String toString() {
  return 'AskLetterListState(status: $status, turns: $turns, error: $error)';
}


}

/// @nodoc
abstract mixin class $AskLetterListStateCopyWith<$Res>  {
  factory $AskLetterListStateCopyWith(AskLetterListState value, $Res Function(AskLetterListState) _then) = _$AskLetterListStateCopyWithImpl;
@useResult
$Res call({
 AppBlocStatus status, List<AskTurnEntity> turns, ApiException? error
});




}
/// @nodoc
class _$AskLetterListStateCopyWithImpl<$Res>
    implements $AskLetterListStateCopyWith<$Res> {
  _$AskLetterListStateCopyWithImpl(this._self, this._then);

  final AskLetterListState _self;
  final $Res Function(AskLetterListState) _then;

/// Create a copy of AskLetterListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? turns = null,Object? error = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,turns: null == turns ? _self.turns : turns // ignore: cast_nullable_to_non_nullable
as List<AskTurnEntity>,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}

}


/// Adds pattern-matching-related methods to [AskLetterListState].
extension AskLetterListStatePatterns on AskLetterListState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AskLetterListState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AskLetterListState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AskLetterListState value)  $default,){
final _that = this;
switch (_that) {
case _AskLetterListState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AskLetterListState value)?  $default,){
final _that = this;
switch (_that) {
case _AskLetterListState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppBlocStatus status,  List<AskTurnEntity> turns,  ApiException? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AskLetterListState() when $default != null:
return $default(_that.status,_that.turns,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppBlocStatus status,  List<AskTurnEntity> turns,  ApiException? error)  $default,) {final _that = this;
switch (_that) {
case _AskLetterListState():
return $default(_that.status,_that.turns,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppBlocStatus status,  List<AskTurnEntity> turns,  ApiException? error)?  $default,) {final _that = this;
switch (_that) {
case _AskLetterListState() when $default != null:
return $default(_that.status,_that.turns,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _AskLetterListState implements AskLetterListState {
  const _AskLetterListState({this.status = AppBlocStatus.initial, final  List<AskTurnEntity> turns = const <AskTurnEntity>[], this.error}): _turns = turns;
  

@override@JsonKey() final  AppBlocStatus status;
 final  List<AskTurnEntity> _turns;
@override@JsonKey() List<AskTurnEntity> get turns {
  if (_turns is EqualUnmodifiableListView) return _turns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_turns);
}

@override final  ApiException? error;

/// Create a copy of AskLetterListState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AskLetterListStateCopyWith<_AskLetterListState> get copyWith => __$AskLetterListStateCopyWithImpl<_AskLetterListState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AskLetterListState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._turns, _turns)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_turns),error);

@override
String toString() {
  return 'AskLetterListState(status: $status, turns: $turns, error: $error)';
}


}

/// @nodoc
abstract mixin class _$AskLetterListStateCopyWith<$Res> implements $AskLetterListStateCopyWith<$Res> {
  factory _$AskLetterListStateCopyWith(_AskLetterListState value, $Res Function(_AskLetterListState) _then) = __$AskLetterListStateCopyWithImpl;
@override @useResult
$Res call({
 AppBlocStatus status, List<AskTurnEntity> turns, ApiException? error
});




}
/// @nodoc
class __$AskLetterListStateCopyWithImpl<$Res>
    implements _$AskLetterListStateCopyWith<$Res> {
  __$AskLetterListStateCopyWithImpl(this._self, this._then);

  final _AskLetterListState _self;
  final $Res Function(_AskLetterListState) _then;

/// Create a copy of AskLetterListState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? turns = null,Object? error = freezed,}) {
  return _then(_AskLetterListState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,turns: null == turns ? _self._turns : turns // ignore: cast_nullable_to_non_nullable
as List<AskTurnEntity>,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}


}

// dart format on
