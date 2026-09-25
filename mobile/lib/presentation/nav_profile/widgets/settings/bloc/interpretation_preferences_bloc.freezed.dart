// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'interpretation_preferences_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InterpretationPreferencesEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationPreferencesEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InterpretationPreferencesEvent()';
}


}

/// @nodoc
class $InterpretationPreferencesEventCopyWith<$Res>  {
$InterpretationPreferencesEventCopyWith(InterpretationPreferencesEvent _, $Res Function(InterpretationPreferencesEvent) __);
}


/// Adds pattern-matching-related methods to [InterpretationPreferencesEvent].
extension InterpretationPreferencesEventPatterns on InterpretationPreferencesEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InterpretationPreferencesInitial value)?  initial,TResult Function( InterpretationPreferencesReadingVoiceChanged value)?  readingVoiceChanged,TResult Function( InterpretationPreferencesReadingDepthChanged value)?  readingDepthChanged,TResult Function( InterpretationPreferencesReadingVoiceSubmitted value)?  onReadingVoiceSubmitted,TResult Function( InterpretationPreferencesReadingDepthSubmitted value)?  onReadingDepthSubmitted,TResult Function( InterpretationPreferencesAstrologyModeChanged value)?  changeAstrologyMode,TResult Function( InterpretationPreferencesAstrologyModeSubmitted value)?  onAstrologyModeSubmitted,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InterpretationPreferencesInitial() when initial != null:
return initial(_that);case InterpretationPreferencesReadingVoiceChanged() when readingVoiceChanged != null:
return readingVoiceChanged(_that);case InterpretationPreferencesReadingDepthChanged() when readingDepthChanged != null:
return readingDepthChanged(_that);case InterpretationPreferencesReadingVoiceSubmitted() when onReadingVoiceSubmitted != null:
return onReadingVoiceSubmitted(_that);case InterpretationPreferencesReadingDepthSubmitted() when onReadingDepthSubmitted != null:
return onReadingDepthSubmitted(_that);case InterpretationPreferencesAstrologyModeChanged() when changeAstrologyMode != null:
return changeAstrologyMode(_that);case InterpretationPreferencesAstrologyModeSubmitted() when onAstrologyModeSubmitted != null:
return onAstrologyModeSubmitted(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InterpretationPreferencesInitial value)  initial,required TResult Function( InterpretationPreferencesReadingVoiceChanged value)  readingVoiceChanged,required TResult Function( InterpretationPreferencesReadingDepthChanged value)  readingDepthChanged,required TResult Function( InterpretationPreferencesReadingVoiceSubmitted value)  onReadingVoiceSubmitted,required TResult Function( InterpretationPreferencesReadingDepthSubmitted value)  onReadingDepthSubmitted,required TResult Function( InterpretationPreferencesAstrologyModeChanged value)  changeAstrologyMode,required TResult Function( InterpretationPreferencesAstrologyModeSubmitted value)  onAstrologyModeSubmitted,}){
final _that = this;
switch (_that) {
case InterpretationPreferencesInitial():
return initial(_that);case InterpretationPreferencesReadingVoiceChanged():
return readingVoiceChanged(_that);case InterpretationPreferencesReadingDepthChanged():
return readingDepthChanged(_that);case InterpretationPreferencesReadingVoiceSubmitted():
return onReadingVoiceSubmitted(_that);case InterpretationPreferencesReadingDepthSubmitted():
return onReadingDepthSubmitted(_that);case InterpretationPreferencesAstrologyModeChanged():
return changeAstrologyMode(_that);case InterpretationPreferencesAstrologyModeSubmitted():
return onAstrologyModeSubmitted(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InterpretationPreferencesInitial value)?  initial,TResult? Function( InterpretationPreferencesReadingVoiceChanged value)?  readingVoiceChanged,TResult? Function( InterpretationPreferencesReadingDepthChanged value)?  readingDepthChanged,TResult? Function( InterpretationPreferencesReadingVoiceSubmitted value)?  onReadingVoiceSubmitted,TResult? Function( InterpretationPreferencesReadingDepthSubmitted value)?  onReadingDepthSubmitted,TResult? Function( InterpretationPreferencesAstrologyModeChanged value)?  changeAstrologyMode,TResult? Function( InterpretationPreferencesAstrologyModeSubmitted value)?  onAstrologyModeSubmitted,}){
final _that = this;
switch (_that) {
case InterpretationPreferencesInitial() when initial != null:
return initial(_that);case InterpretationPreferencesReadingVoiceChanged() when readingVoiceChanged != null:
return readingVoiceChanged(_that);case InterpretationPreferencesReadingDepthChanged() when readingDepthChanged != null:
return readingDepthChanged(_that);case InterpretationPreferencesReadingVoiceSubmitted() when onReadingVoiceSubmitted != null:
return onReadingVoiceSubmitted(_that);case InterpretationPreferencesReadingDepthSubmitted() when onReadingDepthSubmitted != null:
return onReadingDepthSubmitted(_that);case InterpretationPreferencesAstrologyModeChanged() when changeAstrologyMode != null:
return changeAstrologyMode(_that);case InterpretationPreferencesAstrologyModeSubmitted() when onAstrologyModeSubmitted != null:
return onAstrologyModeSubmitted(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( ReadingVoiceEnum? readingVoice,  ReadingDepthEnum? readingDepth,  AstrologyMode? astrologyMode)?  initial,TResult Function( ReadingVoiceEnum value)?  readingVoiceChanged,TResult Function( ReadingDepthEnum value)?  readingDepthChanged,TResult Function()?  onReadingVoiceSubmitted,TResult Function()?  onReadingDepthSubmitted,TResult Function( AstrologyMode mode)?  changeAstrologyMode,TResult Function()?  onAstrologyModeSubmitted,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InterpretationPreferencesInitial() when initial != null:
return initial(_that.readingVoice,_that.readingDepth,_that.astrologyMode);case InterpretationPreferencesReadingVoiceChanged() when readingVoiceChanged != null:
return readingVoiceChanged(_that.value);case InterpretationPreferencesReadingDepthChanged() when readingDepthChanged != null:
return readingDepthChanged(_that.value);case InterpretationPreferencesReadingVoiceSubmitted() when onReadingVoiceSubmitted != null:
return onReadingVoiceSubmitted();case InterpretationPreferencesReadingDepthSubmitted() when onReadingDepthSubmitted != null:
return onReadingDepthSubmitted();case InterpretationPreferencesAstrologyModeChanged() when changeAstrologyMode != null:
return changeAstrologyMode(_that.mode);case InterpretationPreferencesAstrologyModeSubmitted() when onAstrologyModeSubmitted != null:
return onAstrologyModeSubmitted();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( ReadingVoiceEnum? readingVoice,  ReadingDepthEnum? readingDepth,  AstrologyMode? astrologyMode)  initial,required TResult Function( ReadingVoiceEnum value)  readingVoiceChanged,required TResult Function( ReadingDepthEnum value)  readingDepthChanged,required TResult Function()  onReadingVoiceSubmitted,required TResult Function()  onReadingDepthSubmitted,required TResult Function( AstrologyMode mode)  changeAstrologyMode,required TResult Function()  onAstrologyModeSubmitted,}) {final _that = this;
switch (_that) {
case InterpretationPreferencesInitial():
return initial(_that.readingVoice,_that.readingDepth,_that.astrologyMode);case InterpretationPreferencesReadingVoiceChanged():
return readingVoiceChanged(_that.value);case InterpretationPreferencesReadingDepthChanged():
return readingDepthChanged(_that.value);case InterpretationPreferencesReadingVoiceSubmitted():
return onReadingVoiceSubmitted();case InterpretationPreferencesReadingDepthSubmitted():
return onReadingDepthSubmitted();case InterpretationPreferencesAstrologyModeChanged():
return changeAstrologyMode(_that.mode);case InterpretationPreferencesAstrologyModeSubmitted():
return onAstrologyModeSubmitted();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( ReadingVoiceEnum? readingVoice,  ReadingDepthEnum? readingDepth,  AstrologyMode? astrologyMode)?  initial,TResult? Function( ReadingVoiceEnum value)?  readingVoiceChanged,TResult? Function( ReadingDepthEnum value)?  readingDepthChanged,TResult? Function()?  onReadingVoiceSubmitted,TResult? Function()?  onReadingDepthSubmitted,TResult? Function( AstrologyMode mode)?  changeAstrologyMode,TResult? Function()?  onAstrologyModeSubmitted,}) {final _that = this;
switch (_that) {
case InterpretationPreferencesInitial() when initial != null:
return initial(_that.readingVoice,_that.readingDepth,_that.astrologyMode);case InterpretationPreferencesReadingVoiceChanged() when readingVoiceChanged != null:
return readingVoiceChanged(_that.value);case InterpretationPreferencesReadingDepthChanged() when readingDepthChanged != null:
return readingDepthChanged(_that.value);case InterpretationPreferencesReadingVoiceSubmitted() when onReadingVoiceSubmitted != null:
return onReadingVoiceSubmitted();case InterpretationPreferencesReadingDepthSubmitted() when onReadingDepthSubmitted != null:
return onReadingDepthSubmitted();case InterpretationPreferencesAstrologyModeChanged() when changeAstrologyMode != null:
return changeAstrologyMode(_that.mode);case InterpretationPreferencesAstrologyModeSubmitted() when onAstrologyModeSubmitted != null:
return onAstrologyModeSubmitted();case _:
  return null;

}
}

}

/// @nodoc


class InterpretationPreferencesInitial implements InterpretationPreferencesEvent {
   InterpretationPreferencesInitial({this.readingVoice, this.readingDepth, this.astrologyMode});
  

 final  ReadingVoiceEnum? readingVoice;
 final  ReadingDepthEnum? readingDepth;
 final  AstrologyMode? astrologyMode;

/// Create a copy of InterpretationPreferencesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationPreferencesInitialCopyWith<InterpretationPreferencesInitial> get copyWith => _$InterpretationPreferencesInitialCopyWithImpl<InterpretationPreferencesInitial>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationPreferencesInitial&&(identical(other.readingVoice, readingVoice) || other.readingVoice == readingVoice)&&(identical(other.readingDepth, readingDepth) || other.readingDepth == readingDepth)&&(identical(other.astrologyMode, astrologyMode) || other.astrologyMode == astrologyMode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,readingVoice,readingDepth,astrologyMode);
}

@override
String toString() {
    return 'InterpretationPreferencesEvent.initial(readingVoice: $readingVoice, readingDepth: $readingDepth, astrologyMode: $astrologyMode)';
}


}

/// @nodoc
abstract mixin class $InterpretationPreferencesInitialCopyWith<$Res> implements $InterpretationPreferencesEventCopyWith<$Res> {
  factory $InterpretationPreferencesInitialCopyWith(InterpretationPreferencesInitial value, $Res Function(InterpretationPreferencesInitial) _then) = _$InterpretationPreferencesInitialCopyWithImpl;
@useResult
$Res call({
 ReadingVoiceEnum? readingVoice, ReadingDepthEnum? readingDepth, AstrologyMode? astrologyMode
});




}
/// @nodoc
class _$InterpretationPreferencesInitialCopyWithImpl<$Res>
    implements $InterpretationPreferencesInitialCopyWith<$Res> {
  _$InterpretationPreferencesInitialCopyWithImpl(this._self, this._then);

  final InterpretationPreferencesInitial _self;
  final $Res Function(InterpretationPreferencesInitial) _then;

/// Create a copy of InterpretationPreferencesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? readingVoice = freezed,Object? readingDepth = freezed,Object? astrologyMode = freezed,}) {
  return _then(InterpretationPreferencesInitial(
readingVoice: freezed == readingVoice ? _self.readingVoice : readingVoice // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum?,readingDepth: freezed == readingDepth ? _self.readingDepth : readingDepth // ignore: cast_nullable_to_non_nullable
as ReadingDepthEnum?,astrologyMode: freezed == astrologyMode ? _self.astrologyMode : astrologyMode // ignore: cast_nullable_to_non_nullable
as AstrologyMode?,
  ));
}


}

/// @nodoc


class InterpretationPreferencesReadingVoiceChanged implements InterpretationPreferencesEvent {
  const InterpretationPreferencesReadingVoiceChanged(this.value);
  

 final  ReadingVoiceEnum value;

/// Create a copy of InterpretationPreferencesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationPreferencesReadingVoiceChangedCopyWith<InterpretationPreferencesReadingVoiceChanged> get copyWith => _$InterpretationPreferencesReadingVoiceChangedCopyWithImpl<InterpretationPreferencesReadingVoiceChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationPreferencesReadingVoiceChanged&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode {
    return Object.hash(runtimeType,value);
}

@override
String toString() {
    return 'InterpretationPreferencesEvent.readingVoiceChanged(value: $value)';
}


}

/// @nodoc
abstract mixin class $InterpretationPreferencesReadingVoiceChangedCopyWith<$Res> implements $InterpretationPreferencesEventCopyWith<$Res> {
  factory $InterpretationPreferencesReadingVoiceChangedCopyWith(InterpretationPreferencesReadingVoiceChanged value, $Res Function(InterpretationPreferencesReadingVoiceChanged) _then) = _$InterpretationPreferencesReadingVoiceChangedCopyWithImpl;
@useResult
$Res call({
 ReadingVoiceEnum value
});




}
/// @nodoc
class _$InterpretationPreferencesReadingVoiceChangedCopyWithImpl<$Res>
    implements $InterpretationPreferencesReadingVoiceChangedCopyWith<$Res> {
  _$InterpretationPreferencesReadingVoiceChangedCopyWithImpl(this._self, this._then);

  final InterpretationPreferencesReadingVoiceChanged _self;
  final $Res Function(InterpretationPreferencesReadingVoiceChanged) _then;

/// Create a copy of InterpretationPreferencesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? value = null,}) {
  return _then(InterpretationPreferencesReadingVoiceChanged(
null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum,
  ));
}


}

/// @nodoc


class InterpretationPreferencesReadingDepthChanged implements InterpretationPreferencesEvent {
  const InterpretationPreferencesReadingDepthChanged(this.value);
  

 final  ReadingDepthEnum value;

/// Create a copy of InterpretationPreferencesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationPreferencesReadingDepthChangedCopyWith<InterpretationPreferencesReadingDepthChanged> get copyWith => _$InterpretationPreferencesReadingDepthChangedCopyWithImpl<InterpretationPreferencesReadingDepthChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationPreferencesReadingDepthChanged&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode {
    return Object.hash(runtimeType,value);
}

@override
String toString() {
    return 'InterpretationPreferencesEvent.readingDepthChanged(value: $value)';
}


}

/// @nodoc
abstract mixin class $InterpretationPreferencesReadingDepthChangedCopyWith<$Res> implements $InterpretationPreferencesEventCopyWith<$Res> {
  factory $InterpretationPreferencesReadingDepthChangedCopyWith(InterpretationPreferencesReadingDepthChanged value, $Res Function(InterpretationPreferencesReadingDepthChanged) _then) = _$InterpretationPreferencesReadingDepthChangedCopyWithImpl;
@useResult
$Res call({
 ReadingDepthEnum value
});




}
/// @nodoc
class _$InterpretationPreferencesReadingDepthChangedCopyWithImpl<$Res>
    implements $InterpretationPreferencesReadingDepthChangedCopyWith<$Res> {
  _$InterpretationPreferencesReadingDepthChangedCopyWithImpl(this._self, this._then);

  final InterpretationPreferencesReadingDepthChanged _self;
  final $Res Function(InterpretationPreferencesReadingDepthChanged) _then;

/// Create a copy of InterpretationPreferencesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? value = null,}) {
  return _then(InterpretationPreferencesReadingDepthChanged(
null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as ReadingDepthEnum,
  ));
}


}

/// @nodoc


class InterpretationPreferencesReadingVoiceSubmitted implements InterpretationPreferencesEvent {
  const InterpretationPreferencesReadingVoiceSubmitted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationPreferencesReadingVoiceSubmitted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InterpretationPreferencesEvent.onReadingVoiceSubmitted()';
}


}




/// @nodoc


class InterpretationPreferencesReadingDepthSubmitted implements InterpretationPreferencesEvent {
  const InterpretationPreferencesReadingDepthSubmitted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationPreferencesReadingDepthSubmitted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InterpretationPreferencesEvent.onReadingDepthSubmitted()';
}


}




/// @nodoc


class InterpretationPreferencesAstrologyModeChanged implements InterpretationPreferencesEvent {
  const InterpretationPreferencesAstrologyModeChanged({required this.mode});
  

 final  AstrologyMode mode;

/// Create a copy of InterpretationPreferencesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationPreferencesAstrologyModeChangedCopyWith<InterpretationPreferencesAstrologyModeChanged> get copyWith => _$InterpretationPreferencesAstrologyModeChangedCopyWithImpl<InterpretationPreferencesAstrologyModeChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationPreferencesAstrologyModeChanged&&(identical(other.mode, mode) || other.mode == mode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode);
}

@override
String toString() {
    return 'InterpretationPreferencesEvent.changeAstrologyMode(mode: $mode)';
}


}

/// @nodoc
abstract mixin class $InterpretationPreferencesAstrologyModeChangedCopyWith<$Res> implements $InterpretationPreferencesEventCopyWith<$Res> {
  factory $InterpretationPreferencesAstrologyModeChangedCopyWith(InterpretationPreferencesAstrologyModeChanged value, $Res Function(InterpretationPreferencesAstrologyModeChanged) _then) = _$InterpretationPreferencesAstrologyModeChangedCopyWithImpl;
@useResult
$Res call({
 AstrologyMode mode
});




}
/// @nodoc
class _$InterpretationPreferencesAstrologyModeChangedCopyWithImpl<$Res>
    implements $InterpretationPreferencesAstrologyModeChangedCopyWith<$Res> {
  _$InterpretationPreferencesAstrologyModeChangedCopyWithImpl(this._self, this._then);

  final InterpretationPreferencesAstrologyModeChanged _self;
  final $Res Function(InterpretationPreferencesAstrologyModeChanged) _then;

/// Create a copy of InterpretationPreferencesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? mode = null,}) {
  return _then(InterpretationPreferencesAstrologyModeChanged(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,
  ));
}


}

/// @nodoc


class InterpretationPreferencesAstrologyModeSubmitted implements InterpretationPreferencesEvent {
  const InterpretationPreferencesAstrologyModeSubmitted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationPreferencesAstrologyModeSubmitted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InterpretationPreferencesEvent.onAstrologyModeSubmitted()';
}


}




/// @nodoc
mixin _$InterpretationPreferencesState {

 ReadingVoiceEnum get readingVoice; ReadingDepthEnum get readingDepth; AstrologyMode get astrologyMode; AppBlocStatus get status; ApiException? get error; UserEntity? get user;
/// Create a copy of InterpretationPreferencesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationPreferencesStateCopyWith<InterpretationPreferencesState> get copyWith => _$InterpretationPreferencesStateCopyWithImpl<InterpretationPreferencesState>(this as InterpretationPreferencesState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as InterpretationPreferencesState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationPreferencesState&&(identical(other.readingVoice, _this.readingVoice) || other.readingVoice == _this.readingVoice)&&(identical(other.readingDepth, _this.readingDepth) || other.readingDepth == _this.readingDepth)&&(identical(other.astrologyMode, _this.astrologyMode) || other.astrologyMode == _this.astrologyMode)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.user, _this.user) || other.user == _this.user));
}


@override
int get hashCode {
  final _this = this as InterpretationPreferencesState;
  return Object.hash(runtimeType,_this.readingVoice,_this.readingDepth,_this.astrologyMode,_this.status,_this.error,_this.user);
}

@override
String toString() {
  final _this = this as InterpretationPreferencesState;
  return 'InterpretationPreferencesState(readingVoice: ${_this.readingVoice}, readingDepth: ${_this.readingDepth}, astrologyMode: ${_this.astrologyMode}, status: ${_this.status}, error: ${_this.error}, user: ${_this.user})';
}


}

/// @nodoc
abstract mixin class $InterpretationPreferencesStateCopyWith<$Res>  {
  factory $InterpretationPreferencesStateCopyWith(InterpretationPreferencesState value, $Res Function(InterpretationPreferencesState) _then) = _$InterpretationPreferencesStateCopyWithImpl;
@useResult
$Res call({
 ReadingVoiceEnum readingVoice, ReadingDepthEnum readingDepth, AstrologyMode astrologyMode, AppBlocStatus status, ApiException? error, UserEntity? user
});


$UserEntityCopyWith<$Res>? get user;

}
/// @nodoc
class _$InterpretationPreferencesStateCopyWithImpl<$Res>
    implements $InterpretationPreferencesStateCopyWith<$Res> {
  _$InterpretationPreferencesStateCopyWithImpl(this._self, this._then);

  final InterpretationPreferencesState _self;
  final $Res Function(InterpretationPreferencesState) _then;

/// Create a copy of InterpretationPreferencesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? readingVoice = null,Object? readingDepth = null,Object? astrologyMode = null,Object? status = null,Object? error = freezed,Object? user = freezed,}) {
  return _then(InterpretationPreferencesState(
readingVoice: null == readingVoice ? _self.readingVoice : readingVoice // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum,readingDepth: null == readingDepth ? _self.readingDepth : readingDepth // ignore: cast_nullable_to_non_nullable
as ReadingDepthEnum,astrologyMode: null == astrologyMode ? _self.astrologyMode : astrologyMode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity?,
  ));
}
/// Create a copy of InterpretationPreferencesState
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


/// Adds pattern-matching-related methods to [InterpretationPreferencesState].
extension InterpretationPreferencesStatePatterns on InterpretationPreferencesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InterpretationPreferencesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InterpretationPreferencesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InterpretationPreferencesState value)  $default,){
final _that = this;
switch (_that) {
case _InterpretationPreferencesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InterpretationPreferencesState value)?  $default,){
final _that = this;
switch (_that) {
case _InterpretationPreferencesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ReadingVoiceEnum readingVoice,  ReadingDepthEnum readingDepth,  AstrologyMode astrologyMode,  AppBlocStatus status,  ApiException? error,  UserEntity? user)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InterpretationPreferencesState() when $default != null:
return $default(_that.readingVoice,_that.readingDepth,_that.astrologyMode,_that.status,_that.error,_that.user);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ReadingVoiceEnum readingVoice,  ReadingDepthEnum readingDepth,  AstrologyMode astrologyMode,  AppBlocStatus status,  ApiException? error,  UserEntity? user)  $default,) {final _that = this;
switch (_that) {
case _InterpretationPreferencesState():
return $default(_that.readingVoice,_that.readingDepth,_that.astrologyMode,_that.status,_that.error,_that.user);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ReadingVoiceEnum readingVoice,  ReadingDepthEnum readingDepth,  AstrologyMode astrologyMode,  AppBlocStatus status,  ApiException? error,  UserEntity? user)?  $default,) {final _that = this;
switch (_that) {
case _InterpretationPreferencesState() when $default != null:
return $default(_that.readingVoice,_that.readingDepth,_that.astrologyMode,_that.status,_that.error,_that.user);case _:
  return null;

}
}

}

/// @nodoc


class _InterpretationPreferencesState implements InterpretationPreferencesState {
  const _InterpretationPreferencesState({this.readingVoice = ReadingVoiceEnum.beginnerFriendly, this.readingDepth = ReadingDepthEnum.balanced, this.astrologyMode = AstrologyMode.western, this.status = AppBlocStatus.initial, this.error, this.user});
  

@override@JsonKey() final  ReadingVoiceEnum readingVoice;
@override@JsonKey() final  ReadingDepthEnum readingDepth;
@override@JsonKey() final  AstrologyMode astrologyMode;
@override@JsonKey() final  AppBlocStatus status;
@override final  ApiException? error;
@override final  UserEntity? user;

/// Create a copy of InterpretationPreferencesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InterpretationPreferencesStateCopyWith<_InterpretationPreferencesState> get copyWith => __$InterpretationPreferencesStateCopyWithImpl<_InterpretationPreferencesState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InterpretationPreferencesState&&(identical(other.readingVoice, readingVoice) || other.readingVoice == readingVoice)&&(identical(other.readingDepth, readingDepth) || other.readingDepth == readingDepth)&&(identical(other.astrologyMode, astrologyMode) || other.astrologyMode == astrologyMode)&&(identical(other.status, status) || other.status == status)&&(identical(other.error, error) || other.error == error)&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode {
    return Object.hash(runtimeType,readingVoice,readingDepth,astrologyMode,status,error,user);
}

@override
String toString() {
    return 'InterpretationPreferencesState(readingVoice: $readingVoice, readingDepth: $readingDepth, astrologyMode: $astrologyMode, status: $status, error: $error, user: $user)';
}


}

/// @nodoc
abstract mixin class _$InterpretationPreferencesStateCopyWith<$Res> implements $InterpretationPreferencesStateCopyWith<$Res> {
  factory _$InterpretationPreferencesStateCopyWith(_InterpretationPreferencesState value, $Res Function(_InterpretationPreferencesState) _then) = __$InterpretationPreferencesStateCopyWithImpl;
@override @useResult
$Res call({
 ReadingVoiceEnum readingVoice, ReadingDepthEnum readingDepth, AstrologyMode astrologyMode, AppBlocStatus status, ApiException? error, UserEntity? user
});


@override $UserEntityCopyWith<$Res>? get user;

}
/// @nodoc
class __$InterpretationPreferencesStateCopyWithImpl<$Res>
    implements _$InterpretationPreferencesStateCopyWith<$Res> {
  __$InterpretationPreferencesStateCopyWithImpl(this._self, this._then);

  final _InterpretationPreferencesState _self;
  final $Res Function(_InterpretationPreferencesState) _then;

/// Create a copy of InterpretationPreferencesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? readingVoice = null,Object? readingDepth = null,Object? astrologyMode = null,Object? status = null,Object? error = freezed,Object? user = freezed,}) {
  return _then(_InterpretationPreferencesState(
readingVoice: null == readingVoice ? _self.readingVoice : readingVoice // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum,readingDepth: null == readingDepth ? _self.readingDepth : readingDepth // ignore: cast_nullable_to_non_nullable
as ReadingDepthEnum,astrologyMode: null == astrologyMode ? _self.astrologyMode : astrologyMode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity?,
  ));
}

/// Create a copy of InterpretationPreferencesState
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
