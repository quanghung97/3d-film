// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rectification_screening_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RectificationScreeningEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationScreeningEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RectificationScreeningEvent()';
}


}

/// @nodoc
class $RectificationScreeningEventCopyWith<$Res>  {
$RectificationScreeningEventCopyWith(RectificationScreeningEvent _, $Res Function(RectificationScreeningEvent) __);
}


/// Adds pattern-matching-related methods to [RectificationScreeningEvent].
extension RectificationScreeningEventPatterns on RectificationScreeningEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RectificationScreeningRangeStartChanged value)?  rangeStartChanged,TResult Function( RectificationScreeningRangeEndChanged value)?  rangeEndChanged,TResult Function( RectificationScreeningNoteToggled value)?  noteToggled,TResult Function( RectificationScreeningNoteChanged value)?  noteChanged,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RectificationScreeningRangeStartChanged() when rangeStartChanged != null:
return rangeStartChanged(_that);case RectificationScreeningRangeEndChanged() when rangeEndChanged != null:
return rangeEndChanged(_that);case RectificationScreeningNoteToggled() when noteToggled != null:
return noteToggled(_that);case RectificationScreeningNoteChanged() when noteChanged != null:
return noteChanged(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RectificationScreeningRangeStartChanged value)  rangeStartChanged,required TResult Function( RectificationScreeningRangeEndChanged value)  rangeEndChanged,required TResult Function( RectificationScreeningNoteToggled value)  noteToggled,required TResult Function( RectificationScreeningNoteChanged value)  noteChanged,}){
final _that = this;
switch (_that) {
case RectificationScreeningRangeStartChanged():
return rangeStartChanged(_that);case RectificationScreeningRangeEndChanged():
return rangeEndChanged(_that);case RectificationScreeningNoteToggled():
return noteToggled(_that);case RectificationScreeningNoteChanged():
return noteChanged(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RectificationScreeningRangeStartChanged value)?  rangeStartChanged,TResult? Function( RectificationScreeningRangeEndChanged value)?  rangeEndChanged,TResult? Function( RectificationScreeningNoteToggled value)?  noteToggled,TResult? Function( RectificationScreeningNoteChanged value)?  noteChanged,}){
final _that = this;
switch (_that) {
case RectificationScreeningRangeStartChanged() when rangeStartChanged != null:
return rangeStartChanged(_that);case RectificationScreeningRangeEndChanged() when rangeEndChanged != null:
return rangeEndChanged(_that);case RectificationScreeningNoteToggled() when noteToggled != null:
return noteToggled(_that);case RectificationScreeningNoteChanged() when noteChanged != null:
return noteChanged(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( TimeOfDay time)?  rangeStartChanged,TResult Function( TimeOfDay time)?  rangeEndChanged,TResult Function()?  noteToggled,TResult Function( String note)?  noteChanged,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RectificationScreeningRangeStartChanged() when rangeStartChanged != null:
return rangeStartChanged(_that.time);case RectificationScreeningRangeEndChanged() when rangeEndChanged != null:
return rangeEndChanged(_that.time);case RectificationScreeningNoteToggled() when noteToggled != null:
return noteToggled();case RectificationScreeningNoteChanged() when noteChanged != null:
return noteChanged(_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( TimeOfDay time)  rangeStartChanged,required TResult Function( TimeOfDay time)  rangeEndChanged,required TResult Function()  noteToggled,required TResult Function( String note)  noteChanged,}) {final _that = this;
switch (_that) {
case RectificationScreeningRangeStartChanged():
return rangeStartChanged(_that.time);case RectificationScreeningRangeEndChanged():
return rangeEndChanged(_that.time);case RectificationScreeningNoteToggled():
return noteToggled();case RectificationScreeningNoteChanged():
return noteChanged(_that.note);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( TimeOfDay time)?  rangeStartChanged,TResult? Function( TimeOfDay time)?  rangeEndChanged,TResult? Function()?  noteToggled,TResult? Function( String note)?  noteChanged,}) {final _that = this;
switch (_that) {
case RectificationScreeningRangeStartChanged() when rangeStartChanged != null:
return rangeStartChanged(_that.time);case RectificationScreeningRangeEndChanged() when rangeEndChanged != null:
return rangeEndChanged(_that.time);case RectificationScreeningNoteToggled() when noteToggled != null:
return noteToggled();case RectificationScreeningNoteChanged() when noteChanged != null:
return noteChanged(_that.note);case _:
  return null;

}
}

}

/// @nodoc


class RectificationScreeningRangeStartChanged implements RectificationScreeningEvent {
  const RectificationScreeningRangeStartChanged(this.time);
  

 final  TimeOfDay time;

/// Create a copy of RectificationScreeningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationScreeningRangeStartChangedCopyWith<RectificationScreeningRangeStartChanged> get copyWith => _$RectificationScreeningRangeStartChangedCopyWithImpl<RectificationScreeningRangeStartChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationScreeningRangeStartChanged&&(identical(other.time, time) || other.time == time));
}


@override
int get hashCode {
    return Object.hash(runtimeType,time);
}

@override
String toString() {
    return 'RectificationScreeningEvent.rangeStartChanged(time: $time)';
}


}

/// @nodoc
abstract mixin class $RectificationScreeningRangeStartChangedCopyWith<$Res> implements $RectificationScreeningEventCopyWith<$Res> {
  factory $RectificationScreeningRangeStartChangedCopyWith(RectificationScreeningRangeStartChanged value, $Res Function(RectificationScreeningRangeStartChanged) _then) = _$RectificationScreeningRangeStartChangedCopyWithImpl;
@useResult
$Res call({
 TimeOfDay time
});




}
/// @nodoc
class _$RectificationScreeningRangeStartChangedCopyWithImpl<$Res>
    implements $RectificationScreeningRangeStartChangedCopyWith<$Res> {
  _$RectificationScreeningRangeStartChangedCopyWithImpl(this._self, this._then);

  final RectificationScreeningRangeStartChanged _self;
  final $Res Function(RectificationScreeningRangeStartChanged) _then;

/// Create a copy of RectificationScreeningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? time = null,}) {
  return _then(RectificationScreeningRangeStartChanged(
null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as TimeOfDay,
  ));
}


}

/// @nodoc


class RectificationScreeningRangeEndChanged implements RectificationScreeningEvent {
  const RectificationScreeningRangeEndChanged(this.time);
  

 final  TimeOfDay time;

/// Create a copy of RectificationScreeningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationScreeningRangeEndChangedCopyWith<RectificationScreeningRangeEndChanged> get copyWith => _$RectificationScreeningRangeEndChangedCopyWithImpl<RectificationScreeningRangeEndChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationScreeningRangeEndChanged&&(identical(other.time, time) || other.time == time));
}


@override
int get hashCode {
    return Object.hash(runtimeType,time);
}

@override
String toString() {
    return 'RectificationScreeningEvent.rangeEndChanged(time: $time)';
}


}

/// @nodoc
abstract mixin class $RectificationScreeningRangeEndChangedCopyWith<$Res> implements $RectificationScreeningEventCopyWith<$Res> {
  factory $RectificationScreeningRangeEndChangedCopyWith(RectificationScreeningRangeEndChanged value, $Res Function(RectificationScreeningRangeEndChanged) _then) = _$RectificationScreeningRangeEndChangedCopyWithImpl;
@useResult
$Res call({
 TimeOfDay time
});




}
/// @nodoc
class _$RectificationScreeningRangeEndChangedCopyWithImpl<$Res>
    implements $RectificationScreeningRangeEndChangedCopyWith<$Res> {
  _$RectificationScreeningRangeEndChangedCopyWithImpl(this._self, this._then);

  final RectificationScreeningRangeEndChanged _self;
  final $Res Function(RectificationScreeningRangeEndChanged) _then;

/// Create a copy of RectificationScreeningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? time = null,}) {
  return _then(RectificationScreeningRangeEndChanged(
null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as TimeOfDay,
  ));
}


}

/// @nodoc


class RectificationScreeningNoteToggled implements RectificationScreeningEvent {
  const RectificationScreeningNoteToggled();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationScreeningNoteToggled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RectificationScreeningEvent.noteToggled()';
}


}




/// @nodoc


class RectificationScreeningNoteChanged implements RectificationScreeningEvent {
  const RectificationScreeningNoteChanged(this.note);
  

 final  String note;

/// Create a copy of RectificationScreeningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationScreeningNoteChangedCopyWith<RectificationScreeningNoteChanged> get copyWith => _$RectificationScreeningNoteChangedCopyWithImpl<RectificationScreeningNoteChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationScreeningNoteChanged&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,note);
}

@override
String toString() {
    return 'RectificationScreeningEvent.noteChanged(note: $note)';
}


}

/// @nodoc
abstract mixin class $RectificationScreeningNoteChangedCopyWith<$Res> implements $RectificationScreeningEventCopyWith<$Res> {
  factory $RectificationScreeningNoteChangedCopyWith(RectificationScreeningNoteChanged value, $Res Function(RectificationScreeningNoteChanged) _then) = _$RectificationScreeningNoteChangedCopyWithImpl;
@useResult
$Res call({
 String note
});




}
/// @nodoc
class _$RectificationScreeningNoteChangedCopyWithImpl<$Res>
    implements $RectificationScreeningNoteChangedCopyWith<$Res> {
  _$RectificationScreeningNoteChangedCopyWithImpl(this._self, this._then);

  final RectificationScreeningNoteChanged _self;
  final $Res Function(RectificationScreeningNoteChanged) _then;

/// Create a copy of RectificationScreeningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? note = null,}) {
  return _then(RectificationScreeningNoteChanged(
null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$RectificationScreeningState {

/// Local start of the window the user believes they were born in; `null`
/// until picked.
 TimeOfDay? get rangeStart;/// Local end of that window; `null` until picked.
 TimeOfDay? get rangeEnd; bool get noteExpanded; String get note;
/// Create a copy of RectificationScreeningState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationScreeningStateCopyWith<RectificationScreeningState> get copyWith => _$RectificationScreeningStateCopyWithImpl<RectificationScreeningState>(this as RectificationScreeningState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RectificationScreeningState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationScreeningState&&(identical(other.rangeStart, _this.rangeStart) || other.rangeStart == _this.rangeStart)&&(identical(other.rangeEnd, _this.rangeEnd) || other.rangeEnd == _this.rangeEnd)&&(identical(other.noteExpanded, _this.noteExpanded) || other.noteExpanded == _this.noteExpanded)&&(identical(other.note, _this.note) || other.note == _this.note));
}


@override
int get hashCode {
  final _this = this as RectificationScreeningState;
  return Object.hash(runtimeType,_this.rangeStart,_this.rangeEnd,_this.noteExpanded,_this.note);
}

@override
String toString() {
  final _this = this as RectificationScreeningState;
  return 'RectificationScreeningState(rangeStart: ${_this.rangeStart}, rangeEnd: ${_this.rangeEnd}, noteExpanded: ${_this.noteExpanded}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $RectificationScreeningStateCopyWith<$Res>  {
  factory $RectificationScreeningStateCopyWith(RectificationScreeningState value, $Res Function(RectificationScreeningState) _then) = _$RectificationScreeningStateCopyWithImpl;
@useResult
$Res call({
 TimeOfDay? rangeStart, TimeOfDay? rangeEnd, bool noteExpanded, String note
});




}
/// @nodoc
class _$RectificationScreeningStateCopyWithImpl<$Res>
    implements $RectificationScreeningStateCopyWith<$Res> {
  _$RectificationScreeningStateCopyWithImpl(this._self, this._then);

  final RectificationScreeningState _self;
  final $Res Function(RectificationScreeningState) _then;

/// Create a copy of RectificationScreeningState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rangeStart = freezed,Object? rangeEnd = freezed,Object? noteExpanded = null,Object? note = null,}) {
  return _then(RectificationScreeningState(
rangeStart: freezed == rangeStart ? _self.rangeStart : rangeStart // ignore: cast_nullable_to_non_nullable
as TimeOfDay?,rangeEnd: freezed == rangeEnd ? _self.rangeEnd : rangeEnd // ignore: cast_nullable_to_non_nullable
as TimeOfDay?,noteExpanded: null == noteExpanded ? _self.noteExpanded : noteExpanded // ignore: cast_nullable_to_non_nullable
as bool,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RectificationScreeningState].
extension RectificationScreeningStatePatterns on RectificationScreeningState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RectificationScreeningState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RectificationScreeningState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RectificationScreeningState value)  $default,){
final _that = this;
switch (_that) {
case _RectificationScreeningState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RectificationScreeningState value)?  $default,){
final _that = this;
switch (_that) {
case _RectificationScreeningState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TimeOfDay? rangeStart,  TimeOfDay? rangeEnd,  bool noteExpanded,  String note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RectificationScreeningState() when $default != null:
return $default(_that.rangeStart,_that.rangeEnd,_that.noteExpanded,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TimeOfDay? rangeStart,  TimeOfDay? rangeEnd,  bool noteExpanded,  String note)  $default,) {final _that = this;
switch (_that) {
case _RectificationScreeningState():
return $default(_that.rangeStart,_that.rangeEnd,_that.noteExpanded,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TimeOfDay? rangeStart,  TimeOfDay? rangeEnd,  bool noteExpanded,  String note)?  $default,) {final _that = this;
switch (_that) {
case _RectificationScreeningState() when $default != null:
return $default(_that.rangeStart,_that.rangeEnd,_that.noteExpanded,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _RectificationScreeningState implements RectificationScreeningState {
  const _RectificationScreeningState({this.rangeStart, this.rangeEnd, this.noteExpanded = false, this.note = ''});
  

/// Local start of the window the user believes they were born in; `null`
/// until picked.
@override final  TimeOfDay? rangeStart;
/// Local end of that window; `null` until picked.
@override final  TimeOfDay? rangeEnd;
@override@JsonKey() final  bool noteExpanded;
@override@JsonKey() final  String note;

/// Create a copy of RectificationScreeningState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RectificationScreeningStateCopyWith<_RectificationScreeningState> get copyWith => __$RectificationScreeningStateCopyWithImpl<_RectificationScreeningState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RectificationScreeningState&&(identical(other.rangeStart, rangeStart) || other.rangeStart == rangeStart)&&(identical(other.rangeEnd, rangeEnd) || other.rangeEnd == rangeEnd)&&(identical(other.noteExpanded, noteExpanded) || other.noteExpanded == noteExpanded)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,rangeStart,rangeEnd,noteExpanded,note);
}

@override
String toString() {
    return 'RectificationScreeningState(rangeStart: $rangeStart, rangeEnd: $rangeEnd, noteExpanded: $noteExpanded, note: $note)';
}


}

/// @nodoc
abstract mixin class _$RectificationScreeningStateCopyWith<$Res> implements $RectificationScreeningStateCopyWith<$Res> {
  factory _$RectificationScreeningStateCopyWith(_RectificationScreeningState value, $Res Function(_RectificationScreeningState) _then) = __$RectificationScreeningStateCopyWithImpl;
@override @useResult
$Res call({
 TimeOfDay? rangeStart, TimeOfDay? rangeEnd, bool noteExpanded, String note
});




}
/// @nodoc
class __$RectificationScreeningStateCopyWithImpl<$Res>
    implements _$RectificationScreeningStateCopyWith<$Res> {
  __$RectificationScreeningStateCopyWithImpl(this._self, this._then);

  final _RectificationScreeningState _self;
  final $Res Function(_RectificationScreeningState) _then;

/// Create a copy of RectificationScreeningState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rangeStart = freezed,Object? rangeEnd = freezed,Object? noteExpanded = null,Object? note = null,}) {
  return _then(_RectificationScreeningState(
rangeStart: freezed == rangeStart ? _self.rangeStart : rangeStart // ignore: cast_nullable_to_non_nullable
as TimeOfDay?,rangeEnd: freezed == rangeEnd ? _self.rangeEnd : rangeEnd // ignore: cast_nullable_to_non_nullable
as TimeOfDay?,noteExpanded: null == noteExpanded ? _self.noteExpanded : noteExpanded // ignore: cast_nullable_to_non_nullable
as bool,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
