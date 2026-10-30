// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rectification_session_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RectificationSessionResponse {

/// Stable backend session identifier under `id`.
 String get id;/// Current state-machine value under `status`; unknown values fail fast.
 RectificationStatus get status;/// Whether this is the user's first-ever session, under `isFirst`.
 bool get isFirst;/// The outer search range under `timeRangeLimit`.
 TimeWindowResponse get timeRangeLimit;/// Follow-up turns forwarded so far, under `questionCount`.
 int get questionCount;/// Proposed candidates under `proposedTimes`.
 List<ProposedTimeResponse> get proposedTimes;/// Full Q&A transcript under `events` — mapped into the domain's
/// `messages` in [RectificationSessionResponseMapping.toEntity].
 List<RectificationEventResponse> get events;/// Current narrowed search window under `searchWindow`, once Q&A has
/// started.
 TimeWindowResponse? get searchWindow;/// Id of the currently applied candidate under `selectedTimeId`.
 String? get selectedTimeId;/// When the first proposal was applied, under `firstAppliedAt`.
 DateTime? get firstAppliedAt;/// End of the free-swap window as a `YYYY-MM-DD` date under
/// `freeSwapUntil`; mapped to the last instant of that day, device-local,
/// in [RectificationSessionResponseMapping.toEntity].
 String? get freeSwapUntil;
/// Create a copy of RectificationSessionResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationSessionResponseCopyWith<RectificationSessionResponse> get copyWith => _$RectificationSessionResponseCopyWithImpl<RectificationSessionResponse>(this as RectificationSessionResponse, _$identity);

  /// Serializes this RectificationSessionResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RectificationSessionResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationSessionResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.isFirst, _this.isFirst) || other.isFirst == _this.isFirst)&&(identical(other.timeRangeLimit, _this.timeRangeLimit) || other.timeRangeLimit == _this.timeRangeLimit)&&(identical(other.questionCount, _this.questionCount) || other.questionCount == _this.questionCount)&&const DeepCollectionEquality().equals(other.proposedTimes, _this.proposedTimes)&&const DeepCollectionEquality().equals(other.events, _this.events)&&(identical(other.searchWindow, _this.searchWindow) || other.searchWindow == _this.searchWindow)&&(identical(other.selectedTimeId, _this.selectedTimeId) || other.selectedTimeId == _this.selectedTimeId)&&(identical(other.firstAppliedAt, _this.firstAppliedAt) || other.firstAppliedAt == _this.firstAppliedAt)&&(identical(other.freeSwapUntil, _this.freeSwapUntil) || other.freeSwapUntil == _this.freeSwapUntil));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RectificationSessionResponse;
  return Object.hash(runtimeType,_this.id,_this.status,_this.isFirst,_this.timeRangeLimit,_this.questionCount,const DeepCollectionEquality().hash(_this.proposedTimes),const DeepCollectionEquality().hash(_this.events),_this.searchWindow,_this.selectedTimeId,_this.firstAppliedAt,_this.freeSwapUntil);
}

@override
String toString() {
  final _this = this as RectificationSessionResponse;
  return 'RectificationSessionResponse(id: ${_this.id}, status: ${_this.status}, isFirst: ${_this.isFirst}, timeRangeLimit: ${_this.timeRangeLimit}, questionCount: ${_this.questionCount}, proposedTimes: ${_this.proposedTimes}, events: ${_this.events}, searchWindow: ${_this.searchWindow}, selectedTimeId: ${_this.selectedTimeId}, firstAppliedAt: ${_this.firstAppliedAt}, freeSwapUntil: ${_this.freeSwapUntil})';
}


}

/// @nodoc
abstract mixin class $RectificationSessionResponseCopyWith<$Res>  {
  factory $RectificationSessionResponseCopyWith(RectificationSessionResponse value, $Res Function(RectificationSessionResponse) _then) = _$RectificationSessionResponseCopyWithImpl;
@useResult
$Res call({
 String id, RectificationStatus status, bool isFirst, TimeWindowResponse timeRangeLimit, int questionCount, List<ProposedTimeResponse> proposedTimes, List<RectificationEventResponse> events, TimeWindowResponse? searchWindow, String? selectedTimeId, DateTime? firstAppliedAt, String? freeSwapUntil
});


$TimeWindowResponseCopyWith<$Res> get timeRangeLimit;$TimeWindowResponseCopyWith<$Res>? get searchWindow;

}
/// @nodoc
class _$RectificationSessionResponseCopyWithImpl<$Res>
    implements $RectificationSessionResponseCopyWith<$Res> {
  _$RectificationSessionResponseCopyWithImpl(this._self, this._then);

  final RectificationSessionResponse _self;
  final $Res Function(RectificationSessionResponse) _then;

/// Create a copy of RectificationSessionResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? isFirst = null,Object? timeRangeLimit = null,Object? questionCount = null,Object? proposedTimes = null,Object? events = null,Object? searchWindow = freezed,Object? selectedTimeId = freezed,Object? firstAppliedAt = freezed,Object? freeSwapUntil = freezed,}) {
  return _then(RectificationSessionResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RectificationStatus,isFirst: null == isFirst ? _self.isFirst : isFirst // ignore: cast_nullable_to_non_nullable
as bool,timeRangeLimit: null == timeRangeLimit ? _self.timeRangeLimit : timeRangeLimit // ignore: cast_nullable_to_non_nullable
as TimeWindowResponse,questionCount: null == questionCount ? _self.questionCount : questionCount // ignore: cast_nullable_to_non_nullable
as int,proposedTimes: null == proposedTimes ? _self.proposedTimes : proposedTimes // ignore: cast_nullable_to_non_nullable
as List<ProposedTimeResponse>,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<RectificationEventResponse>,searchWindow: freezed == searchWindow ? _self.searchWindow : searchWindow // ignore: cast_nullable_to_non_nullable
as TimeWindowResponse?,selectedTimeId: freezed == selectedTimeId ? _self.selectedTimeId : selectedTimeId // ignore: cast_nullable_to_non_nullable
as String?,firstAppliedAt: freezed == firstAppliedAt ? _self.firstAppliedAt : firstAppliedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,freeSwapUntil: freezed == freeSwapUntil ? _self.freeSwapUntil : freeSwapUntil // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of RectificationSessionResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimeWindowResponseCopyWith<$Res> get timeRangeLimit {
  
  return $TimeWindowResponseCopyWith<$Res>(_self.timeRangeLimit, (value) {
    return _then(_self.copyWith(timeRangeLimit: value));
  });
}/// Create a copy of RectificationSessionResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimeWindowResponseCopyWith<$Res>? get searchWindow {
    if (_self.searchWindow == null) {
    return null;
  }

  return $TimeWindowResponseCopyWith<$Res>(_self.searchWindow!, (value) {
    return _then(_self.copyWith(searchWindow: value));
  });
}
}


/// Adds pattern-matching-related methods to [RectificationSessionResponse].
extension RectificationSessionResponsePatterns on RectificationSessionResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RectificationSessionResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RectificationSessionResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RectificationSessionResponse value)  $default,){
final _that = this;
switch (_that) {
case _RectificationSessionResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RectificationSessionResponse value)?  $default,){
final _that = this;
switch (_that) {
case _RectificationSessionResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  RectificationStatus status,  bool isFirst,  TimeWindowResponse timeRangeLimit,  int questionCount,  List<ProposedTimeResponse> proposedTimes,  List<RectificationEventResponse> events,  TimeWindowResponse? searchWindow,  String? selectedTimeId,  DateTime? firstAppliedAt,  String? freeSwapUntil)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RectificationSessionResponse() when $default != null:
return $default(_that.id,_that.status,_that.isFirst,_that.timeRangeLimit,_that.questionCount,_that.proposedTimes,_that.events,_that.searchWindow,_that.selectedTimeId,_that.firstAppliedAt,_that.freeSwapUntil);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  RectificationStatus status,  bool isFirst,  TimeWindowResponse timeRangeLimit,  int questionCount,  List<ProposedTimeResponse> proposedTimes,  List<RectificationEventResponse> events,  TimeWindowResponse? searchWindow,  String? selectedTimeId,  DateTime? firstAppliedAt,  String? freeSwapUntil)  $default,) {final _that = this;
switch (_that) {
case _RectificationSessionResponse():
return $default(_that.id,_that.status,_that.isFirst,_that.timeRangeLimit,_that.questionCount,_that.proposedTimes,_that.events,_that.searchWindow,_that.selectedTimeId,_that.firstAppliedAt,_that.freeSwapUntil);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  RectificationStatus status,  bool isFirst,  TimeWindowResponse timeRangeLimit,  int questionCount,  List<ProposedTimeResponse> proposedTimes,  List<RectificationEventResponse> events,  TimeWindowResponse? searchWindow,  String? selectedTimeId,  DateTime? firstAppliedAt,  String? freeSwapUntil)?  $default,) {final _that = this;
switch (_that) {
case _RectificationSessionResponse() when $default != null:
return $default(_that.id,_that.status,_that.isFirst,_that.timeRangeLimit,_that.questionCount,_that.proposedTimes,_that.events,_that.searchWindow,_that.selectedTimeId,_that.firstAppliedAt,_that.freeSwapUntil);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RectificationSessionResponse implements RectificationSessionResponse {
  const _RectificationSessionResponse({required this.id, required this.status, required this.isFirst, required this.timeRangeLimit, required this.questionCount,  List<ProposedTimeResponse> proposedTimes = const <ProposedTimeResponse>[],  List<RectificationEventResponse> events = const <RectificationEventResponse>[], this.searchWindow, this.selectedTimeId, this.firstAppliedAt, this.freeSwapUntil}): _proposedTimes = proposedTimes,_events = events;
  factory _RectificationSessionResponse.fromJson(Map<String, dynamic> json) => _$RectificationSessionResponseFromJson(json);

/// Stable backend session identifier under `id`.
@override final  String id;
/// Current state-machine value under `status`; unknown values fail fast.
@override final  RectificationStatus status;
/// Whether this is the user's first-ever session, under `isFirst`.
@override final  bool isFirst;
/// The outer search range under `timeRangeLimit`.
@override final  TimeWindowResponse timeRangeLimit;
/// Follow-up turns forwarded so far, under `questionCount`.
@override final  int questionCount;
/// Proposed candidates under `proposedTimes`.
 final  List<ProposedTimeResponse> _proposedTimes;
/// Proposed candidates under `proposedTimes`.
@override@JsonKey() List<ProposedTimeResponse> get proposedTimes {
  if (_proposedTimes is EqualUnmodifiableListView) return _proposedTimes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_proposedTimes);
}

/// Full Q&A transcript under `events` — mapped into the domain's
/// `messages` in [RectificationSessionResponseMapping.toEntity].
 final  List<RectificationEventResponse> _events;
/// Full Q&A transcript under `events` — mapped into the domain's
/// `messages` in [RectificationSessionResponseMapping.toEntity].
@override@JsonKey() List<RectificationEventResponse> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}

/// Current narrowed search window under `searchWindow`, once Q&A has
/// started.
@override final  TimeWindowResponse? searchWindow;
/// Id of the currently applied candidate under `selectedTimeId`.
@override final  String? selectedTimeId;
/// When the first proposal was applied, under `firstAppliedAt`.
@override final  DateTime? firstAppliedAt;
/// End of the free-swap window as a `YYYY-MM-DD` date under
/// `freeSwapUntil`; mapped to the last instant of that day, device-local,
/// in [RectificationSessionResponseMapping.toEntity].
@override final  String? freeSwapUntil;

/// Create a copy of RectificationSessionResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RectificationSessionResponseCopyWith<_RectificationSessionResponse> get copyWith => __$RectificationSessionResponseCopyWithImpl<_RectificationSessionResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RectificationSessionResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RectificationSessionResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.isFirst, isFirst) || other.isFirst == isFirst)&&(identical(other.timeRangeLimit, timeRangeLimit) || other.timeRangeLimit == timeRangeLimit)&&(identical(other.questionCount, questionCount) || other.questionCount == questionCount)&&const DeepCollectionEquality().equals(other.proposedTimes, _proposedTimes)&&const DeepCollectionEquality().equals(other.events, _events)&&(identical(other.searchWindow, searchWindow) || other.searchWindow == searchWindow)&&(identical(other.selectedTimeId, selectedTimeId) || other.selectedTimeId == selectedTimeId)&&(identical(other.firstAppliedAt, firstAppliedAt) || other.firstAppliedAt == firstAppliedAt)&&(identical(other.freeSwapUntil, freeSwapUntil) || other.freeSwapUntil == freeSwapUntil));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,status,isFirst,timeRangeLimit,questionCount,const DeepCollectionEquality().hash(_proposedTimes),const DeepCollectionEquality().hash(_events),searchWindow,selectedTimeId,firstAppliedAt,freeSwapUntil);
}

@override
String toString() {
    return 'RectificationSessionResponse(id: $id, status: $status, isFirst: $isFirst, timeRangeLimit: $timeRangeLimit, questionCount: $questionCount, proposedTimes: $proposedTimes, events: $events, searchWindow: $searchWindow, selectedTimeId: $selectedTimeId, firstAppliedAt: $firstAppliedAt, freeSwapUntil: $freeSwapUntil)';
}


}

/// @nodoc
abstract mixin class _$RectificationSessionResponseCopyWith<$Res> implements $RectificationSessionResponseCopyWith<$Res> {
  factory _$RectificationSessionResponseCopyWith(_RectificationSessionResponse value, $Res Function(_RectificationSessionResponse) _then) = __$RectificationSessionResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, RectificationStatus status, bool isFirst, TimeWindowResponse timeRangeLimit, int questionCount, List<ProposedTimeResponse> proposedTimes, List<RectificationEventResponse> events, TimeWindowResponse? searchWindow, String? selectedTimeId, DateTime? firstAppliedAt, String? freeSwapUntil
});


@override $TimeWindowResponseCopyWith<$Res> get timeRangeLimit;@override $TimeWindowResponseCopyWith<$Res>? get searchWindow;

}
/// @nodoc
class __$RectificationSessionResponseCopyWithImpl<$Res>
    implements _$RectificationSessionResponseCopyWith<$Res> {
  __$RectificationSessionResponseCopyWithImpl(this._self, this._then);

  final _RectificationSessionResponse _self;
  final $Res Function(_RectificationSessionResponse) _then;

/// Create a copy of RectificationSessionResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? isFirst = null,Object? timeRangeLimit = null,Object? questionCount = null,Object? proposedTimes = null,Object? events = null,Object? searchWindow = freezed,Object? selectedTimeId = freezed,Object? firstAppliedAt = freezed,Object? freeSwapUntil = freezed,}) {
  return _then(_RectificationSessionResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RectificationStatus,isFirst: null == isFirst ? _self.isFirst : isFirst // ignore: cast_nullable_to_non_nullable
as bool,timeRangeLimit: null == timeRangeLimit ? _self.timeRangeLimit : timeRangeLimit // ignore: cast_nullable_to_non_nullable
as TimeWindowResponse,questionCount: null == questionCount ? _self.questionCount : questionCount // ignore: cast_nullable_to_non_nullable
as int,proposedTimes: null == proposedTimes ? _self._proposedTimes : proposedTimes // ignore: cast_nullable_to_non_nullable
as List<ProposedTimeResponse>,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<RectificationEventResponse>,searchWindow: freezed == searchWindow ? _self.searchWindow : searchWindow // ignore: cast_nullable_to_non_nullable
as TimeWindowResponse?,selectedTimeId: freezed == selectedTimeId ? _self.selectedTimeId : selectedTimeId // ignore: cast_nullable_to_non_nullable
as String?,firstAppliedAt: freezed == firstAppliedAt ? _self.firstAppliedAt : firstAppliedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,freeSwapUntil: freezed == freeSwapUntil ? _self.freeSwapUntil : freeSwapUntil // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of RectificationSessionResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimeWindowResponseCopyWith<$Res> get timeRangeLimit {
  
  return $TimeWindowResponseCopyWith<$Res>(_self.timeRangeLimit, (value) {
    return _then(_self.copyWith(timeRangeLimit: value));
  });
}/// Create a copy of RectificationSessionResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimeWindowResponseCopyWith<$Res>? get searchWindow {
    if (_self.searchWindow == null) {
    return null;
  }

  return $TimeWindowResponseCopyWith<$Res>(_self.searchWindow!, (value) {
    return _then(_self.copyWith(searchWindow: value));
  });
}
}

// dart format on
