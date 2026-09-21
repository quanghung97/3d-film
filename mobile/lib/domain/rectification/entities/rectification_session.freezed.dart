// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rectification_session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RectificationSession {

/// Stable backend session identifier.
 String get id;/// Current state-machine status.
 RectificationStatus get status;/// Whether this is the user's first-ever rectification session.
 bool get isFirst;/// The outer range the search may not exceed, resolved from the
/// screening answer (padded known time, or the chosen [BirthPeriod]
/// window).
 TimeWindow get timeRangeLimit;/// Number of follow-up turns forwarded to the engine so far, bounded by
/// `MAX_QUESTIONS`.
 int get questionCount;/// Candidates proposed once the engine reaches a terminal result.
 List<ProposedTime> get proposedTimes;/// Full Q&A history for this session.
 List<RectificationMessage> get messages;/// The engine's current narrowed search window, once Q&A has started.
 TimeWindow? get searchWindow;/// Id of the [ProposedTime] currently applied, once [status] is
/// `applied`.
 String? get selectedTimeId;/// When the first proposal was applied, starting the free-swap window.
 DateTime? get firstAppliedAt;/// End of the free-swap window.
///
/// Modelled as a full [DateTime] (not a date), so the UI can render an
/// hour-granular countdown ("1 ngày 14 giờ") per the Figma design. The
/// backend DTO currently returns a `YYYY-MM-DD` string — see the `G-05`
/// note in the API contract doc for the gap this flags for the backend
/// phase.
 DateTime? get freeSwapUntil;
/// Create a copy of RectificationSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationSessionCopyWith<RectificationSession> get copyWith => _$RectificationSessionCopyWithImpl<RectificationSession>(this as RectificationSession, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RectificationSession;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationSession&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.isFirst, _this.isFirst) || other.isFirst == _this.isFirst)&&(identical(other.timeRangeLimit, _this.timeRangeLimit) || other.timeRangeLimit == _this.timeRangeLimit)&&(identical(other.questionCount, _this.questionCount) || other.questionCount == _this.questionCount)&&const DeepCollectionEquality().equals(other.proposedTimes, _this.proposedTimes)&&const DeepCollectionEquality().equals(other.messages, _this.messages)&&(identical(other.searchWindow, _this.searchWindow) || other.searchWindow == _this.searchWindow)&&(identical(other.selectedTimeId, _this.selectedTimeId) || other.selectedTimeId == _this.selectedTimeId)&&(identical(other.firstAppliedAt, _this.firstAppliedAt) || other.firstAppliedAt == _this.firstAppliedAt)&&(identical(other.freeSwapUntil, _this.freeSwapUntil) || other.freeSwapUntil == _this.freeSwapUntil));
}


@override
int get hashCode {
  final _this = this as RectificationSession;
  return Object.hash(runtimeType,_this.id,_this.status,_this.isFirst,_this.timeRangeLimit,_this.questionCount,const DeepCollectionEquality().hash(_this.proposedTimes),const DeepCollectionEquality().hash(_this.messages),_this.searchWindow,_this.selectedTimeId,_this.firstAppliedAt,_this.freeSwapUntil);
}

@override
String toString() {
  final _this = this as RectificationSession;
  return 'RectificationSession(id: ${_this.id}, status: ${_this.status}, isFirst: ${_this.isFirst}, timeRangeLimit: ${_this.timeRangeLimit}, questionCount: ${_this.questionCount}, proposedTimes: ${_this.proposedTimes}, messages: ${_this.messages}, searchWindow: ${_this.searchWindow}, selectedTimeId: ${_this.selectedTimeId}, firstAppliedAt: ${_this.firstAppliedAt}, freeSwapUntil: ${_this.freeSwapUntil})';
}


}

/// @nodoc
abstract mixin class $RectificationSessionCopyWith<$Res>  {
  factory $RectificationSessionCopyWith(RectificationSession value, $Res Function(RectificationSession) _then) = _$RectificationSessionCopyWithImpl;
@useResult
$Res call({
 String id, RectificationStatus status, bool isFirst, TimeWindow timeRangeLimit, int questionCount, List<ProposedTime> proposedTimes, List<RectificationMessage> messages, TimeWindow? searchWindow, String? selectedTimeId, DateTime? firstAppliedAt, DateTime? freeSwapUntil
});


$TimeWindowCopyWith<$Res> get timeRangeLimit;$TimeWindowCopyWith<$Res>? get searchWindow;

}
/// @nodoc
class _$RectificationSessionCopyWithImpl<$Res>
    implements $RectificationSessionCopyWith<$Res> {
  _$RectificationSessionCopyWithImpl(this._self, this._then);

  final RectificationSession _self;
  final $Res Function(RectificationSession) _then;

/// Create a copy of RectificationSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? isFirst = null,Object? timeRangeLimit = null,Object? questionCount = null,Object? proposedTimes = null,Object? messages = null,Object? searchWindow = freezed,Object? selectedTimeId = freezed,Object? firstAppliedAt = freezed,Object? freeSwapUntil = freezed,}) {
  return _then(RectificationSession(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RectificationStatus,isFirst: null == isFirst ? _self.isFirst : isFirst // ignore: cast_nullable_to_non_nullable
as bool,timeRangeLimit: null == timeRangeLimit ? _self.timeRangeLimit : timeRangeLimit // ignore: cast_nullable_to_non_nullable
as TimeWindow,questionCount: null == questionCount ? _self.questionCount : questionCount // ignore: cast_nullable_to_non_nullable
as int,proposedTimes: null == proposedTimes ? _self.proposedTimes : proposedTimes // ignore: cast_nullable_to_non_nullable
as List<ProposedTime>,messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as List<RectificationMessage>,searchWindow: freezed == searchWindow ? _self.searchWindow : searchWindow // ignore: cast_nullable_to_non_nullable
as TimeWindow?,selectedTimeId: freezed == selectedTimeId ? _self.selectedTimeId : selectedTimeId // ignore: cast_nullable_to_non_nullable
as String?,firstAppliedAt: freezed == firstAppliedAt ? _self.firstAppliedAt : firstAppliedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,freeSwapUntil: freezed == freeSwapUntil ? _self.freeSwapUntil : freeSwapUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of RectificationSession
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimeWindowCopyWith<$Res> get timeRangeLimit {
  
  return $TimeWindowCopyWith<$Res>(_self.timeRangeLimit, (value) {
    return _then(_self.copyWith(timeRangeLimit: value));
  });
}/// Create a copy of RectificationSession
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimeWindowCopyWith<$Res>? get searchWindow {
    if (_self.searchWindow == null) {
    return null;
  }

  return $TimeWindowCopyWith<$Res>(_self.searchWindow!, (value) {
    return _then(_self.copyWith(searchWindow: value));
  });
}
}


/// Adds pattern-matching-related methods to [RectificationSession].
extension RectificationSessionPatterns on RectificationSession {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RectificationSession value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RectificationSession() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RectificationSession value)  $default,){
final _that = this;
switch (_that) {
case _RectificationSession():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RectificationSession value)?  $default,){
final _that = this;
switch (_that) {
case _RectificationSession() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  RectificationStatus status,  bool isFirst,  TimeWindow timeRangeLimit,  int questionCount,  List<ProposedTime> proposedTimes,  List<RectificationMessage> messages,  TimeWindow? searchWindow,  String? selectedTimeId,  DateTime? firstAppliedAt,  DateTime? freeSwapUntil)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RectificationSession() when $default != null:
return $default(_that.id,_that.status,_that.isFirst,_that.timeRangeLimit,_that.questionCount,_that.proposedTimes,_that.messages,_that.searchWindow,_that.selectedTimeId,_that.firstAppliedAt,_that.freeSwapUntil);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  RectificationStatus status,  bool isFirst,  TimeWindow timeRangeLimit,  int questionCount,  List<ProposedTime> proposedTimes,  List<RectificationMessage> messages,  TimeWindow? searchWindow,  String? selectedTimeId,  DateTime? firstAppliedAt,  DateTime? freeSwapUntil)  $default,) {final _that = this;
switch (_that) {
case _RectificationSession():
return $default(_that.id,_that.status,_that.isFirst,_that.timeRangeLimit,_that.questionCount,_that.proposedTimes,_that.messages,_that.searchWindow,_that.selectedTimeId,_that.firstAppliedAt,_that.freeSwapUntil);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  RectificationStatus status,  bool isFirst,  TimeWindow timeRangeLimit,  int questionCount,  List<ProposedTime> proposedTimes,  List<RectificationMessage> messages,  TimeWindow? searchWindow,  String? selectedTimeId,  DateTime? firstAppliedAt,  DateTime? freeSwapUntil)?  $default,) {final _that = this;
switch (_that) {
case _RectificationSession() when $default != null:
return $default(_that.id,_that.status,_that.isFirst,_that.timeRangeLimit,_that.questionCount,_that.proposedTimes,_that.messages,_that.searchWindow,_that.selectedTimeId,_that.firstAppliedAt,_that.freeSwapUntil);case _:
  return null;

}
}

}

/// @nodoc


class _RectificationSession implements RectificationSession {
  const _RectificationSession({required this.id, required this.status, required this.isFirst, required this.timeRangeLimit, required this.questionCount, required  List<ProposedTime> proposedTimes, required  List<RectificationMessage> messages, this.searchWindow, this.selectedTimeId, this.firstAppliedAt, this.freeSwapUntil}): _proposedTimes = proposedTimes,_messages = messages;
  

/// Stable backend session identifier.
@override final  String id;
/// Current state-machine status.
@override final  RectificationStatus status;
/// Whether this is the user's first-ever rectification session.
@override final  bool isFirst;
/// The outer range the search may not exceed, resolved from the
/// screening answer (padded known time, or the chosen [BirthPeriod]
/// window).
@override final  TimeWindow timeRangeLimit;
/// Number of follow-up turns forwarded to the engine so far, bounded by
/// `MAX_QUESTIONS`.
@override final  int questionCount;
/// Candidates proposed once the engine reaches a terminal result.
 final  List<ProposedTime> _proposedTimes;
/// Candidates proposed once the engine reaches a terminal result.
@override List<ProposedTime> get proposedTimes {
  if (_proposedTimes is EqualUnmodifiableListView) return _proposedTimes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_proposedTimes);
}

/// Full Q&A history for this session.
 final  List<RectificationMessage> _messages;
/// Full Q&A history for this session.
@override List<RectificationMessage> get messages {
  if (_messages is EqualUnmodifiableListView) return _messages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_messages);
}

/// The engine's current narrowed search window, once Q&A has started.
@override final  TimeWindow? searchWindow;
/// Id of the [ProposedTime] currently applied, once [status] is
/// `applied`.
@override final  String? selectedTimeId;
/// When the first proposal was applied, starting the free-swap window.
@override final  DateTime? firstAppliedAt;
/// End of the free-swap window.
///
/// Modelled as a full [DateTime] (not a date), so the UI can render an
/// hour-granular countdown ("1 ngày 14 giờ") per the Figma design. The
/// backend DTO currently returns a `YYYY-MM-DD` string — see the `G-05`
/// note in the API contract doc for the gap this flags for the backend
/// phase.
@override final  DateTime? freeSwapUntil;

/// Create a copy of RectificationSession
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RectificationSessionCopyWith<_RectificationSession> get copyWith => __$RectificationSessionCopyWithImpl<_RectificationSession>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RectificationSession&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.isFirst, isFirst) || other.isFirst == isFirst)&&(identical(other.timeRangeLimit, timeRangeLimit) || other.timeRangeLimit == timeRangeLimit)&&(identical(other.questionCount, questionCount) || other.questionCount == questionCount)&&const DeepCollectionEquality().equals(other.proposedTimes, _proposedTimes)&&const DeepCollectionEquality().equals(other.messages, _messages)&&(identical(other.searchWindow, searchWindow) || other.searchWindow == searchWindow)&&(identical(other.selectedTimeId, selectedTimeId) || other.selectedTimeId == selectedTimeId)&&(identical(other.firstAppliedAt, firstAppliedAt) || other.firstAppliedAt == firstAppliedAt)&&(identical(other.freeSwapUntil, freeSwapUntil) || other.freeSwapUntil == freeSwapUntil));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,status,isFirst,timeRangeLimit,questionCount,const DeepCollectionEquality().hash(_proposedTimes),const DeepCollectionEquality().hash(_messages),searchWindow,selectedTimeId,firstAppliedAt,freeSwapUntil);
}

@override
String toString() {
    return 'RectificationSession(id: $id, status: $status, isFirst: $isFirst, timeRangeLimit: $timeRangeLimit, questionCount: $questionCount, proposedTimes: $proposedTimes, messages: $messages, searchWindow: $searchWindow, selectedTimeId: $selectedTimeId, firstAppliedAt: $firstAppliedAt, freeSwapUntil: $freeSwapUntil)';
}


}

/// @nodoc
abstract mixin class _$RectificationSessionCopyWith<$Res> implements $RectificationSessionCopyWith<$Res> {
  factory _$RectificationSessionCopyWith(_RectificationSession value, $Res Function(_RectificationSession) _then) = __$RectificationSessionCopyWithImpl;
@override @useResult
$Res call({
 String id, RectificationStatus status, bool isFirst, TimeWindow timeRangeLimit, int questionCount, List<ProposedTime> proposedTimes, List<RectificationMessage> messages, TimeWindow? searchWindow, String? selectedTimeId, DateTime? firstAppliedAt, DateTime? freeSwapUntil
});


@override $TimeWindowCopyWith<$Res> get timeRangeLimit;@override $TimeWindowCopyWith<$Res>? get searchWindow;

}
/// @nodoc
class __$RectificationSessionCopyWithImpl<$Res>
    implements _$RectificationSessionCopyWith<$Res> {
  __$RectificationSessionCopyWithImpl(this._self, this._then);

  final _RectificationSession _self;
  final $Res Function(_RectificationSession) _then;

/// Create a copy of RectificationSession
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? isFirst = null,Object? timeRangeLimit = null,Object? questionCount = null,Object? proposedTimes = null,Object? messages = null,Object? searchWindow = freezed,Object? selectedTimeId = freezed,Object? firstAppliedAt = freezed,Object? freeSwapUntil = freezed,}) {
  return _then(_RectificationSession(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RectificationStatus,isFirst: null == isFirst ? _self.isFirst : isFirst // ignore: cast_nullable_to_non_nullable
as bool,timeRangeLimit: null == timeRangeLimit ? _self.timeRangeLimit : timeRangeLimit // ignore: cast_nullable_to_non_nullable
as TimeWindow,questionCount: null == questionCount ? _self.questionCount : questionCount // ignore: cast_nullable_to_non_nullable
as int,proposedTimes: null == proposedTimes ? _self._proposedTimes : proposedTimes // ignore: cast_nullable_to_non_nullable
as List<ProposedTime>,messages: null == messages ? _self._messages : messages // ignore: cast_nullable_to_non_nullable
as List<RectificationMessage>,searchWindow: freezed == searchWindow ? _self.searchWindow : searchWindow // ignore: cast_nullable_to_non_nullable
as TimeWindow?,selectedTimeId: freezed == selectedTimeId ? _self.selectedTimeId : selectedTimeId // ignore: cast_nullable_to_non_nullable
as String?,firstAppliedAt: freezed == firstAppliedAt ? _self.firstAppliedAt : firstAppliedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,freeSwapUntil: freezed == freeSwapUntil ? _self.freeSwapUntil : freeSwapUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of RectificationSession
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimeWindowCopyWith<$Res> get timeRangeLimit {
  
  return $TimeWindowCopyWith<$Res>(_self.timeRangeLimit, (value) {
    return _then(_self.copyWith(timeRangeLimit: value));
  });
}/// Create a copy of RectificationSession
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimeWindowCopyWith<$Res>? get searchWindow {
    if (_self.searchWindow == null) {
    return null;
  }

  return $TimeWindowCopyWith<$Res>(_self.searchWindow!, (value) {
    return _then(_self.copyWith(searchWindow: value));
  });
}
}

// dart format on
