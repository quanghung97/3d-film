// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rectification_screening_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RectificationScreeningCaseSelected value)?  caseSelected,TResult Function( RectificationScreeningTimeChanged value)?  timeChanged,TResult Function( RectificationScreeningPeriodSelected value)?  periodSelected,TResult Function( RectificationScreeningCaseNoteToggled value)?  caseNoteToggled,TResult Function( RectificationScreeningCaseNoteChanged value)?  caseNoteChanged,TResult Function( RectificationScreeningPeriodNoteToggled value)?  periodNoteToggled,TResult Function( RectificationScreeningPeriodNoteChanged value)?  periodNoteChanged,TResult Function( RectificationScreeningContinueRequested value)?  continueRequested,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RectificationScreeningCaseSelected() when caseSelected != null:
return caseSelected(_that);case RectificationScreeningTimeChanged() when timeChanged != null:
return timeChanged(_that);case RectificationScreeningPeriodSelected() when periodSelected != null:
return periodSelected(_that);case RectificationScreeningCaseNoteToggled() when caseNoteToggled != null:
return caseNoteToggled(_that);case RectificationScreeningCaseNoteChanged() when caseNoteChanged != null:
return caseNoteChanged(_that);case RectificationScreeningPeriodNoteToggled() when periodNoteToggled != null:
return periodNoteToggled(_that);case RectificationScreeningPeriodNoteChanged() when periodNoteChanged != null:
return periodNoteChanged(_that);case RectificationScreeningContinueRequested() when continueRequested != null:
return continueRequested(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RectificationScreeningCaseSelected value)  caseSelected,required TResult Function( RectificationScreeningTimeChanged value)  timeChanged,required TResult Function( RectificationScreeningPeriodSelected value)  periodSelected,required TResult Function( RectificationScreeningCaseNoteToggled value)  caseNoteToggled,required TResult Function( RectificationScreeningCaseNoteChanged value)  caseNoteChanged,required TResult Function( RectificationScreeningPeriodNoteToggled value)  periodNoteToggled,required TResult Function( RectificationScreeningPeriodNoteChanged value)  periodNoteChanged,required TResult Function( RectificationScreeningContinueRequested value)  continueRequested,}){
final _that = this;
switch (_that) {
case RectificationScreeningCaseSelected():
return caseSelected(_that);case RectificationScreeningTimeChanged():
return timeChanged(_that);case RectificationScreeningPeriodSelected():
return periodSelected(_that);case RectificationScreeningCaseNoteToggled():
return caseNoteToggled(_that);case RectificationScreeningCaseNoteChanged():
return caseNoteChanged(_that);case RectificationScreeningPeriodNoteToggled():
return periodNoteToggled(_that);case RectificationScreeningPeriodNoteChanged():
return periodNoteChanged(_that);case RectificationScreeningContinueRequested():
return continueRequested(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RectificationScreeningCaseSelected value)?  caseSelected,TResult? Function( RectificationScreeningTimeChanged value)?  timeChanged,TResult? Function( RectificationScreeningPeriodSelected value)?  periodSelected,TResult? Function( RectificationScreeningCaseNoteToggled value)?  caseNoteToggled,TResult? Function( RectificationScreeningCaseNoteChanged value)?  caseNoteChanged,TResult? Function( RectificationScreeningPeriodNoteToggled value)?  periodNoteToggled,TResult? Function( RectificationScreeningPeriodNoteChanged value)?  periodNoteChanged,TResult? Function( RectificationScreeningContinueRequested value)?  continueRequested,}){
final _that = this;
switch (_that) {
case RectificationScreeningCaseSelected() when caseSelected != null:
return caseSelected(_that);case RectificationScreeningTimeChanged() when timeChanged != null:
return timeChanged(_that);case RectificationScreeningPeriodSelected() when periodSelected != null:
return periodSelected(_that);case RectificationScreeningCaseNoteToggled() when caseNoteToggled != null:
return caseNoteToggled(_that);case RectificationScreeningCaseNoteChanged() when caseNoteChanged != null:
return caseNoteChanged(_that);case RectificationScreeningPeriodNoteToggled() when periodNoteToggled != null:
return periodNoteToggled(_that);case RectificationScreeningPeriodNoteChanged() when periodNoteChanged != null:
return periodNoteChanged(_that);case RectificationScreeningContinueRequested() when continueRequested != null:
return continueRequested(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( BirthTimeKnowledgeCase knowledgeCase)?  caseSelected,TResult Function( TimeOfDay time)?  timeChanged,TResult Function( BirthPeriod period)?  periodSelected,TResult Function()?  caseNoteToggled,TResult Function( String note)?  caseNoteChanged,TResult Function()?  periodNoteToggled,TResult Function( String note)?  periodNoteChanged,TResult Function()?  continueRequested,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RectificationScreeningCaseSelected() when caseSelected != null:
return caseSelected(_that.knowledgeCase);case RectificationScreeningTimeChanged() when timeChanged != null:
return timeChanged(_that.time);case RectificationScreeningPeriodSelected() when periodSelected != null:
return periodSelected(_that.period);case RectificationScreeningCaseNoteToggled() when caseNoteToggled != null:
return caseNoteToggled();case RectificationScreeningCaseNoteChanged() when caseNoteChanged != null:
return caseNoteChanged(_that.note);case RectificationScreeningPeriodNoteToggled() when periodNoteToggled != null:
return periodNoteToggled();case RectificationScreeningPeriodNoteChanged() when periodNoteChanged != null:
return periodNoteChanged(_that.note);case RectificationScreeningContinueRequested() when continueRequested != null:
return continueRequested();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( BirthTimeKnowledgeCase knowledgeCase)  caseSelected,required TResult Function( TimeOfDay time)  timeChanged,required TResult Function( BirthPeriod period)  periodSelected,required TResult Function()  caseNoteToggled,required TResult Function( String note)  caseNoteChanged,required TResult Function()  periodNoteToggled,required TResult Function( String note)  periodNoteChanged,required TResult Function()  continueRequested,}) {final _that = this;
switch (_that) {
case RectificationScreeningCaseSelected():
return caseSelected(_that.knowledgeCase);case RectificationScreeningTimeChanged():
return timeChanged(_that.time);case RectificationScreeningPeriodSelected():
return periodSelected(_that.period);case RectificationScreeningCaseNoteToggled():
return caseNoteToggled();case RectificationScreeningCaseNoteChanged():
return caseNoteChanged(_that.note);case RectificationScreeningPeriodNoteToggled():
return periodNoteToggled();case RectificationScreeningPeriodNoteChanged():
return periodNoteChanged(_that.note);case RectificationScreeningContinueRequested():
return continueRequested();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( BirthTimeKnowledgeCase knowledgeCase)?  caseSelected,TResult? Function( TimeOfDay time)?  timeChanged,TResult? Function( BirthPeriod period)?  periodSelected,TResult? Function()?  caseNoteToggled,TResult? Function( String note)?  caseNoteChanged,TResult? Function()?  periodNoteToggled,TResult? Function( String note)?  periodNoteChanged,TResult? Function()?  continueRequested,}) {final _that = this;
switch (_that) {
case RectificationScreeningCaseSelected() when caseSelected != null:
return caseSelected(_that.knowledgeCase);case RectificationScreeningTimeChanged() when timeChanged != null:
return timeChanged(_that.time);case RectificationScreeningPeriodSelected() when periodSelected != null:
return periodSelected(_that.period);case RectificationScreeningCaseNoteToggled() when caseNoteToggled != null:
return caseNoteToggled();case RectificationScreeningCaseNoteChanged() when caseNoteChanged != null:
return caseNoteChanged(_that.note);case RectificationScreeningPeriodNoteToggled() when periodNoteToggled != null:
return periodNoteToggled();case RectificationScreeningPeriodNoteChanged() when periodNoteChanged != null:
return periodNoteChanged(_that.note);case RectificationScreeningContinueRequested() when continueRequested != null:
return continueRequested();case _:
  return null;

}
}

}

/// @nodoc


class RectificationScreeningCaseSelected implements RectificationScreeningEvent {
  const RectificationScreeningCaseSelected(this.knowledgeCase);
  

 final  BirthTimeKnowledgeCase knowledgeCase;

/// Create a copy of RectificationScreeningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationScreeningCaseSelectedCopyWith<RectificationScreeningCaseSelected> get copyWith => _$RectificationScreeningCaseSelectedCopyWithImpl<RectificationScreeningCaseSelected>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationScreeningCaseSelected&&(identical(other.knowledgeCase, knowledgeCase) || other.knowledgeCase == knowledgeCase));
}


@override
int get hashCode => Object.hash(runtimeType,knowledgeCase);

@override
String toString() {
  return 'RectificationScreeningEvent.caseSelected(knowledgeCase: $knowledgeCase)';
}


}

/// @nodoc
abstract mixin class $RectificationScreeningCaseSelectedCopyWith<$Res> implements $RectificationScreeningEventCopyWith<$Res> {
  factory $RectificationScreeningCaseSelectedCopyWith(RectificationScreeningCaseSelected value, $Res Function(RectificationScreeningCaseSelected) _then) = _$RectificationScreeningCaseSelectedCopyWithImpl;
@useResult
$Res call({
 BirthTimeKnowledgeCase knowledgeCase
});




}
/// @nodoc
class _$RectificationScreeningCaseSelectedCopyWithImpl<$Res>
    implements $RectificationScreeningCaseSelectedCopyWith<$Res> {
  _$RectificationScreeningCaseSelectedCopyWithImpl(this._self, this._then);

  final RectificationScreeningCaseSelected _self;
  final $Res Function(RectificationScreeningCaseSelected) _then;

/// Create a copy of RectificationScreeningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? knowledgeCase = null,}) {
  return _then(RectificationScreeningCaseSelected(
null == knowledgeCase ? _self.knowledgeCase : knowledgeCase // ignore: cast_nullable_to_non_nullable
as BirthTimeKnowledgeCase,
  ));
}


}

/// @nodoc


class RectificationScreeningTimeChanged implements RectificationScreeningEvent {
  const RectificationScreeningTimeChanged(this.time);
  

 final  TimeOfDay time;

/// Create a copy of RectificationScreeningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationScreeningTimeChangedCopyWith<RectificationScreeningTimeChanged> get copyWith => _$RectificationScreeningTimeChangedCopyWithImpl<RectificationScreeningTimeChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationScreeningTimeChanged&&(identical(other.time, time) || other.time == time));
}


@override
int get hashCode => Object.hash(runtimeType,time);

@override
String toString() {
  return 'RectificationScreeningEvent.timeChanged(time: $time)';
}


}

/// @nodoc
abstract mixin class $RectificationScreeningTimeChangedCopyWith<$Res> implements $RectificationScreeningEventCopyWith<$Res> {
  factory $RectificationScreeningTimeChangedCopyWith(RectificationScreeningTimeChanged value, $Res Function(RectificationScreeningTimeChanged) _then) = _$RectificationScreeningTimeChangedCopyWithImpl;
@useResult
$Res call({
 TimeOfDay time
});




}
/// @nodoc
class _$RectificationScreeningTimeChangedCopyWithImpl<$Res>
    implements $RectificationScreeningTimeChangedCopyWith<$Res> {
  _$RectificationScreeningTimeChangedCopyWithImpl(this._self, this._then);

  final RectificationScreeningTimeChanged _self;
  final $Res Function(RectificationScreeningTimeChanged) _then;

/// Create a copy of RectificationScreeningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? time = null,}) {
  return _then(RectificationScreeningTimeChanged(
null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as TimeOfDay,
  ));
}


}

/// @nodoc


class RectificationScreeningPeriodSelected implements RectificationScreeningEvent {
  const RectificationScreeningPeriodSelected(this.period);
  

 final  BirthPeriod period;

/// Create a copy of RectificationScreeningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationScreeningPeriodSelectedCopyWith<RectificationScreeningPeriodSelected> get copyWith => _$RectificationScreeningPeriodSelectedCopyWithImpl<RectificationScreeningPeriodSelected>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationScreeningPeriodSelected&&(identical(other.period, period) || other.period == period));
}


@override
int get hashCode => Object.hash(runtimeType,period);

@override
String toString() {
  return 'RectificationScreeningEvent.periodSelected(period: $period)';
}


}

/// @nodoc
abstract mixin class $RectificationScreeningPeriodSelectedCopyWith<$Res> implements $RectificationScreeningEventCopyWith<$Res> {
  factory $RectificationScreeningPeriodSelectedCopyWith(RectificationScreeningPeriodSelected value, $Res Function(RectificationScreeningPeriodSelected) _then) = _$RectificationScreeningPeriodSelectedCopyWithImpl;
@useResult
$Res call({
 BirthPeriod period
});




}
/// @nodoc
class _$RectificationScreeningPeriodSelectedCopyWithImpl<$Res>
    implements $RectificationScreeningPeriodSelectedCopyWith<$Res> {
  _$RectificationScreeningPeriodSelectedCopyWithImpl(this._self, this._then);

  final RectificationScreeningPeriodSelected _self;
  final $Res Function(RectificationScreeningPeriodSelected) _then;

/// Create a copy of RectificationScreeningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? period = null,}) {
  return _then(RectificationScreeningPeriodSelected(
null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as BirthPeriod,
  ));
}


}

/// @nodoc


class RectificationScreeningCaseNoteToggled implements RectificationScreeningEvent {
  const RectificationScreeningCaseNoteToggled();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationScreeningCaseNoteToggled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RectificationScreeningEvent.caseNoteToggled()';
}


}




/// @nodoc


class RectificationScreeningCaseNoteChanged implements RectificationScreeningEvent {
  const RectificationScreeningCaseNoteChanged(this.note);
  

 final  String note;

/// Create a copy of RectificationScreeningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationScreeningCaseNoteChangedCopyWith<RectificationScreeningCaseNoteChanged> get copyWith => _$RectificationScreeningCaseNoteChangedCopyWithImpl<RectificationScreeningCaseNoteChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationScreeningCaseNoteChanged&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,note);

@override
String toString() {
  return 'RectificationScreeningEvent.caseNoteChanged(note: $note)';
}


}

/// @nodoc
abstract mixin class $RectificationScreeningCaseNoteChangedCopyWith<$Res> implements $RectificationScreeningEventCopyWith<$Res> {
  factory $RectificationScreeningCaseNoteChangedCopyWith(RectificationScreeningCaseNoteChanged value, $Res Function(RectificationScreeningCaseNoteChanged) _then) = _$RectificationScreeningCaseNoteChangedCopyWithImpl;
@useResult
$Res call({
 String note
});




}
/// @nodoc
class _$RectificationScreeningCaseNoteChangedCopyWithImpl<$Res>
    implements $RectificationScreeningCaseNoteChangedCopyWith<$Res> {
  _$RectificationScreeningCaseNoteChangedCopyWithImpl(this._self, this._then);

  final RectificationScreeningCaseNoteChanged _self;
  final $Res Function(RectificationScreeningCaseNoteChanged) _then;

/// Create a copy of RectificationScreeningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? note = null,}) {
  return _then(RectificationScreeningCaseNoteChanged(
null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class RectificationScreeningPeriodNoteToggled implements RectificationScreeningEvent {
  const RectificationScreeningPeriodNoteToggled();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationScreeningPeriodNoteToggled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RectificationScreeningEvent.periodNoteToggled()';
}


}




/// @nodoc


class RectificationScreeningPeriodNoteChanged implements RectificationScreeningEvent {
  const RectificationScreeningPeriodNoteChanged(this.note);
  

 final  String note;

/// Create a copy of RectificationScreeningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationScreeningPeriodNoteChangedCopyWith<RectificationScreeningPeriodNoteChanged> get copyWith => _$RectificationScreeningPeriodNoteChangedCopyWithImpl<RectificationScreeningPeriodNoteChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationScreeningPeriodNoteChanged&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,note);

@override
String toString() {
  return 'RectificationScreeningEvent.periodNoteChanged(note: $note)';
}


}

/// @nodoc
abstract mixin class $RectificationScreeningPeriodNoteChangedCopyWith<$Res> implements $RectificationScreeningEventCopyWith<$Res> {
  factory $RectificationScreeningPeriodNoteChangedCopyWith(RectificationScreeningPeriodNoteChanged value, $Res Function(RectificationScreeningPeriodNoteChanged) _then) = _$RectificationScreeningPeriodNoteChangedCopyWithImpl;
@useResult
$Res call({
 String note
});




}
/// @nodoc
class _$RectificationScreeningPeriodNoteChangedCopyWithImpl<$Res>
    implements $RectificationScreeningPeriodNoteChangedCopyWith<$Res> {
  _$RectificationScreeningPeriodNoteChangedCopyWithImpl(this._self, this._then);

  final RectificationScreeningPeriodNoteChanged _self;
  final $Res Function(RectificationScreeningPeriodNoteChanged) _then;

/// Create a copy of RectificationScreeningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? note = null,}) {
  return _then(RectificationScreeningPeriodNoteChanged(
null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class RectificationScreeningContinueRequested implements RectificationScreeningEvent {
  const RectificationScreeningContinueRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationScreeningContinueRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RectificationScreeningEvent.continueRequested()';
}


}




/// @nodoc
mixin _$RectificationScreeningState {

/// SRS `V-05`'s unresolved-until-chosen screening case; `null` before the
/// user picks one of the three radio options.
 BirthTimeKnowledgeCase? get selectedCase;/// Only meaningful once [selectedCase] is [BirthTimeKnowledgeCase.knownTime].
 TimeOfDay? get pickedTime;/// Only meaningful once [selectedCase] is [BirthTimeKnowledgeCase.estimatedWindow]
/// or [BirthTimeKnowledgeCase.unknown].
 BirthPeriod? get selectedPeriod; bool get caseNoteExpanded; String get caseNote; bool get periodNoteExpanded; String get periodNote; AppBlocStatus get status;/// Set once [IRectificationRepository.startSession] yields its
/// `session_started` event; carried for the Q&A screen (Task 4).
 String? get sessionId; ApiException? get error;
/// Create a copy of RectificationScreeningState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationScreeningStateCopyWith<RectificationScreeningState> get copyWith => _$RectificationScreeningStateCopyWithImpl<RectificationScreeningState>(this as RectificationScreeningState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationScreeningState&&(identical(other.selectedCase, selectedCase) || other.selectedCase == selectedCase)&&(identical(other.pickedTime, pickedTime) || other.pickedTime == pickedTime)&&(identical(other.selectedPeriod, selectedPeriod) || other.selectedPeriod == selectedPeriod)&&(identical(other.caseNoteExpanded, caseNoteExpanded) || other.caseNoteExpanded == caseNoteExpanded)&&(identical(other.caseNote, caseNote) || other.caseNote == caseNote)&&(identical(other.periodNoteExpanded, periodNoteExpanded) || other.periodNoteExpanded == periodNoteExpanded)&&(identical(other.periodNote, periodNote) || other.periodNote == periodNote)&&(identical(other.status, status) || other.status == status)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,selectedCase,pickedTime,selectedPeriod,caseNoteExpanded,caseNote,periodNoteExpanded,periodNote,status,sessionId,error);

@override
String toString() {
  return 'RectificationScreeningState(selectedCase: $selectedCase, pickedTime: $pickedTime, selectedPeriod: $selectedPeriod, caseNoteExpanded: $caseNoteExpanded, caseNote: $caseNote, periodNoteExpanded: $periodNoteExpanded, periodNote: $periodNote, status: $status, sessionId: $sessionId, error: $error)';
}


}

/// @nodoc
abstract mixin class $RectificationScreeningStateCopyWith<$Res>  {
  factory $RectificationScreeningStateCopyWith(RectificationScreeningState value, $Res Function(RectificationScreeningState) _then) = _$RectificationScreeningStateCopyWithImpl;
@useResult
$Res call({
 BirthTimeKnowledgeCase? selectedCase, TimeOfDay? pickedTime, BirthPeriod? selectedPeriod, bool caseNoteExpanded, String caseNote, bool periodNoteExpanded, String periodNote, AppBlocStatus status, String? sessionId, ApiException? error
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
@pragma('vm:prefer-inline') @override $Res call({Object? selectedCase = freezed,Object? pickedTime = freezed,Object? selectedPeriod = freezed,Object? caseNoteExpanded = null,Object? caseNote = null,Object? periodNoteExpanded = null,Object? periodNote = null,Object? status = null,Object? sessionId = freezed,Object? error = freezed,}) {
  return _then(_self.copyWith(
selectedCase: freezed == selectedCase ? _self.selectedCase : selectedCase // ignore: cast_nullable_to_non_nullable
as BirthTimeKnowledgeCase?,pickedTime: freezed == pickedTime ? _self.pickedTime : pickedTime // ignore: cast_nullable_to_non_nullable
as TimeOfDay?,selectedPeriod: freezed == selectedPeriod ? _self.selectedPeriod : selectedPeriod // ignore: cast_nullable_to_non_nullable
as BirthPeriod?,caseNoteExpanded: null == caseNoteExpanded ? _self.caseNoteExpanded : caseNoteExpanded // ignore: cast_nullable_to_non_nullable
as bool,caseNote: null == caseNote ? _self.caseNote : caseNote // ignore: cast_nullable_to_non_nullable
as String,periodNoteExpanded: null == periodNoteExpanded ? _self.periodNoteExpanded : periodNoteExpanded // ignore: cast_nullable_to_non_nullable
as bool,periodNote: null == periodNote ? _self.periodNote : periodNote // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,sessionId: freezed == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BirthTimeKnowledgeCase? selectedCase,  TimeOfDay? pickedTime,  BirthPeriod? selectedPeriod,  bool caseNoteExpanded,  String caseNote,  bool periodNoteExpanded,  String periodNote,  AppBlocStatus status,  String? sessionId,  ApiException? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RectificationScreeningState() when $default != null:
return $default(_that.selectedCase,_that.pickedTime,_that.selectedPeriod,_that.caseNoteExpanded,_that.caseNote,_that.periodNoteExpanded,_that.periodNote,_that.status,_that.sessionId,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BirthTimeKnowledgeCase? selectedCase,  TimeOfDay? pickedTime,  BirthPeriod? selectedPeriod,  bool caseNoteExpanded,  String caseNote,  bool periodNoteExpanded,  String periodNote,  AppBlocStatus status,  String? sessionId,  ApiException? error)  $default,) {final _that = this;
switch (_that) {
case _RectificationScreeningState():
return $default(_that.selectedCase,_that.pickedTime,_that.selectedPeriod,_that.caseNoteExpanded,_that.caseNote,_that.periodNoteExpanded,_that.periodNote,_that.status,_that.sessionId,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BirthTimeKnowledgeCase? selectedCase,  TimeOfDay? pickedTime,  BirthPeriod? selectedPeriod,  bool caseNoteExpanded,  String caseNote,  bool periodNoteExpanded,  String periodNote,  AppBlocStatus status,  String? sessionId,  ApiException? error)?  $default,) {final _that = this;
switch (_that) {
case _RectificationScreeningState() when $default != null:
return $default(_that.selectedCase,_that.pickedTime,_that.selectedPeriod,_that.caseNoteExpanded,_that.caseNote,_that.periodNoteExpanded,_that.periodNote,_that.status,_that.sessionId,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _RectificationScreeningState implements RectificationScreeningState {
  const _RectificationScreeningState({this.selectedCase, this.pickedTime, this.selectedPeriod, this.caseNoteExpanded = false, this.caseNote = '', this.periodNoteExpanded = false, this.periodNote = '', this.status = AppBlocStatus.initial, this.sessionId, this.error});
  

/// SRS `V-05`'s unresolved-until-chosen screening case; `null` before the
/// user picks one of the three radio options.
@override final  BirthTimeKnowledgeCase? selectedCase;
/// Only meaningful once [selectedCase] is [BirthTimeKnowledgeCase.knownTime].
@override final  TimeOfDay? pickedTime;
/// Only meaningful once [selectedCase] is [BirthTimeKnowledgeCase.estimatedWindow]
/// or [BirthTimeKnowledgeCase.unknown].
@override final  BirthPeriod? selectedPeriod;
@override@JsonKey() final  bool caseNoteExpanded;
@override@JsonKey() final  String caseNote;
@override@JsonKey() final  bool periodNoteExpanded;
@override@JsonKey() final  String periodNote;
@override@JsonKey() final  AppBlocStatus status;
/// Set once [IRectificationRepository.startSession] yields its
/// `session_started` event; carried for the Q&A screen (Task 4).
@override final  String? sessionId;
@override final  ApiException? error;

/// Create a copy of RectificationScreeningState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RectificationScreeningStateCopyWith<_RectificationScreeningState> get copyWith => __$RectificationScreeningStateCopyWithImpl<_RectificationScreeningState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RectificationScreeningState&&(identical(other.selectedCase, selectedCase) || other.selectedCase == selectedCase)&&(identical(other.pickedTime, pickedTime) || other.pickedTime == pickedTime)&&(identical(other.selectedPeriod, selectedPeriod) || other.selectedPeriod == selectedPeriod)&&(identical(other.caseNoteExpanded, caseNoteExpanded) || other.caseNoteExpanded == caseNoteExpanded)&&(identical(other.caseNote, caseNote) || other.caseNote == caseNote)&&(identical(other.periodNoteExpanded, periodNoteExpanded) || other.periodNoteExpanded == periodNoteExpanded)&&(identical(other.periodNote, periodNote) || other.periodNote == periodNote)&&(identical(other.status, status) || other.status == status)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode => Object.hash(runtimeType,selectedCase,pickedTime,selectedPeriod,caseNoteExpanded,caseNote,periodNoteExpanded,periodNote,status,sessionId,error);

@override
String toString() {
  return 'RectificationScreeningState(selectedCase: $selectedCase, pickedTime: $pickedTime, selectedPeriod: $selectedPeriod, caseNoteExpanded: $caseNoteExpanded, caseNote: $caseNote, periodNoteExpanded: $periodNoteExpanded, periodNote: $periodNote, status: $status, sessionId: $sessionId, error: $error)';
}


}

/// @nodoc
abstract mixin class _$RectificationScreeningStateCopyWith<$Res> implements $RectificationScreeningStateCopyWith<$Res> {
  factory _$RectificationScreeningStateCopyWith(_RectificationScreeningState value, $Res Function(_RectificationScreeningState) _then) = __$RectificationScreeningStateCopyWithImpl;
@override @useResult
$Res call({
 BirthTimeKnowledgeCase? selectedCase, TimeOfDay? pickedTime, BirthPeriod? selectedPeriod, bool caseNoteExpanded, String caseNote, bool periodNoteExpanded, String periodNote, AppBlocStatus status, String? sessionId, ApiException? error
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
@override @pragma('vm:prefer-inline') $Res call({Object? selectedCase = freezed,Object? pickedTime = freezed,Object? selectedPeriod = freezed,Object? caseNoteExpanded = null,Object? caseNote = null,Object? periodNoteExpanded = null,Object? periodNote = null,Object? status = null,Object? sessionId = freezed,Object? error = freezed,}) {
  return _then(_RectificationScreeningState(
selectedCase: freezed == selectedCase ? _self.selectedCase : selectedCase // ignore: cast_nullable_to_non_nullable
as BirthTimeKnowledgeCase?,pickedTime: freezed == pickedTime ? _self.pickedTime : pickedTime // ignore: cast_nullable_to_non_nullable
as TimeOfDay?,selectedPeriod: freezed == selectedPeriod ? _self.selectedPeriod : selectedPeriod // ignore: cast_nullable_to_non_nullable
as BirthPeriod?,caseNoteExpanded: null == caseNoteExpanded ? _self.caseNoteExpanded : caseNoteExpanded // ignore: cast_nullable_to_non_nullable
as bool,caseNote: null == caseNote ? _self.caseNote : caseNote // ignore: cast_nullable_to_non_nullable
as String,periodNoteExpanded: null == periodNoteExpanded ? _self.periodNoteExpanded : periodNoteExpanded // ignore: cast_nullable_to_non_nullable
as bool,periodNote: null == periodNote ? _self.periodNote : periodNote // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,sessionId: freezed == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}


}

// dart format on
