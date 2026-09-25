// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'synastry_reading_flow_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SynastryReadingFlowEvent implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'SynastryReadingFlowEvent'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryReadingFlowEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'SynastryReadingFlowEvent()';
}


}

/// @nodoc
class $SynastryReadingFlowEventCopyWith<$Res>  {
$SynastryReadingFlowEventCopyWith(SynastryReadingFlowEvent _, $Res Function(SynastryReadingFlowEvent) __);
}


/// Adds pattern-matching-related methods to [SynastryReadingFlowEvent].
extension SynastryReadingFlowEventPatterns on SynastryReadingFlowEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SynastryReadingFlowOpenRequested value)?  openRequested,TResult Function( SynastryReadingFlowStreamEventReceived value)?  streamEventReceived,TResult Function( SynastryReadingFlowStreamFailed value)?  streamFailed,TResult Function( SynastryReadingFlowStreamEnded value)?  streamEnded,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SynastryReadingFlowOpenRequested() when openRequested != null:
return openRequested(_that);case SynastryReadingFlowStreamEventReceived() when streamEventReceived != null:
return streamEventReceived(_that);case SynastryReadingFlowStreamFailed() when streamFailed != null:
return streamFailed(_that);case SynastryReadingFlowStreamEnded() when streamEnded != null:
return streamEnded(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SynastryReadingFlowOpenRequested value)  openRequested,required TResult Function( SynastryReadingFlowStreamEventReceived value)  streamEventReceived,required TResult Function( SynastryReadingFlowStreamFailed value)  streamFailed,required TResult Function( SynastryReadingFlowStreamEnded value)  streamEnded,}){
final _that = this;
switch (_that) {
case SynastryReadingFlowOpenRequested():
return openRequested(_that);case SynastryReadingFlowStreamEventReceived():
return streamEventReceived(_that);case SynastryReadingFlowStreamFailed():
return streamFailed(_that);case SynastryReadingFlowStreamEnded():
return streamEnded(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SynastryReadingFlowOpenRequested value)?  openRequested,TResult? Function( SynastryReadingFlowStreamEventReceived value)?  streamEventReceived,TResult? Function( SynastryReadingFlowStreamFailed value)?  streamFailed,TResult? Function( SynastryReadingFlowStreamEnded value)?  streamEnded,}){
final _that = this;
switch (_that) {
case SynastryReadingFlowOpenRequested() when openRequested != null:
return openRequested(_that);case SynastryReadingFlowStreamEventReceived() when streamEventReceived != null:
return streamEventReceived(_that);case SynastryReadingFlowStreamFailed() when streamFailed != null:
return streamFailed(_that);case SynastryReadingFlowStreamEnded() when streamEnded != null:
return streamEnded(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String turnId)?  openRequested,TResult Function( SynastryStreamEvent event)?  streamEventReceived,TResult Function()?  streamFailed,TResult Function()?  streamEnded,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SynastryReadingFlowOpenRequested() when openRequested != null:
return openRequested(_that.turnId);case SynastryReadingFlowStreamEventReceived() when streamEventReceived != null:
return streamEventReceived(_that.event);case SynastryReadingFlowStreamFailed() when streamFailed != null:
return streamFailed();case SynastryReadingFlowStreamEnded() when streamEnded != null:
return streamEnded();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String turnId)  openRequested,required TResult Function( SynastryStreamEvent event)  streamEventReceived,required TResult Function()  streamFailed,required TResult Function()  streamEnded,}) {final _that = this;
switch (_that) {
case SynastryReadingFlowOpenRequested():
return openRequested(_that.turnId);case SynastryReadingFlowStreamEventReceived():
return streamEventReceived(_that.event);case SynastryReadingFlowStreamFailed():
return streamFailed();case SynastryReadingFlowStreamEnded():
return streamEnded();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String turnId)?  openRequested,TResult? Function( SynastryStreamEvent event)?  streamEventReceived,TResult? Function()?  streamFailed,TResult? Function()?  streamEnded,}) {final _that = this;
switch (_that) {
case SynastryReadingFlowOpenRequested() when openRequested != null:
return openRequested(_that.turnId);case SynastryReadingFlowStreamEventReceived() when streamEventReceived != null:
return streamEventReceived(_that.event);case SynastryReadingFlowStreamFailed() when streamFailed != null:
return streamFailed();case SynastryReadingFlowStreamEnded() when streamEnded != null:
return streamEnded();case _:
  return null;

}
}

}

/// @nodoc


class SynastryReadingFlowOpenRequested with DiagnosticableTreeMixin implements SynastryReadingFlowEvent {
  const SynastryReadingFlowOpenRequested(this.turnId);
  

 final  String turnId;

/// Create a copy of SynastryReadingFlowEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryReadingFlowOpenRequestedCopyWith<SynastryReadingFlowOpenRequested> get copyWith => _$SynastryReadingFlowOpenRequestedCopyWithImpl<SynastryReadingFlowOpenRequested>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'SynastryReadingFlowEvent.openRequested'))
    ..add(DiagnosticsProperty('turnId', turnId));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryReadingFlowOpenRequested&&(identical(other.turnId, turnId) || other.turnId == turnId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,turnId);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'SynastryReadingFlowEvent.openRequested(turnId: $turnId)';
}


}

/// @nodoc
abstract mixin class $SynastryReadingFlowOpenRequestedCopyWith<$Res> implements $SynastryReadingFlowEventCopyWith<$Res> {
  factory $SynastryReadingFlowOpenRequestedCopyWith(SynastryReadingFlowOpenRequested value, $Res Function(SynastryReadingFlowOpenRequested) _then) = _$SynastryReadingFlowOpenRequestedCopyWithImpl;
@useResult
$Res call({
 String turnId
});




}
/// @nodoc
class _$SynastryReadingFlowOpenRequestedCopyWithImpl<$Res>
    implements $SynastryReadingFlowOpenRequestedCopyWith<$Res> {
  _$SynastryReadingFlowOpenRequestedCopyWithImpl(this._self, this._then);

  final SynastryReadingFlowOpenRequested _self;
  final $Res Function(SynastryReadingFlowOpenRequested) _then;

/// Create a copy of SynastryReadingFlowEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? turnId = null,}) {
  return _then(SynastryReadingFlowOpenRequested(
null == turnId ? _self.turnId : turnId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SynastryReadingFlowStreamEventReceived with DiagnosticableTreeMixin implements SynastryReadingFlowEvent {
  const SynastryReadingFlowStreamEventReceived(this.event);
  

 final  SynastryStreamEvent event;

/// Create a copy of SynastryReadingFlowEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryReadingFlowStreamEventReceivedCopyWith<SynastryReadingFlowStreamEventReceived> get copyWith => _$SynastryReadingFlowStreamEventReceivedCopyWithImpl<SynastryReadingFlowStreamEventReceived>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'SynastryReadingFlowEvent.streamEventReceived'))
    ..add(DiagnosticsProperty('event', event));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryReadingFlowStreamEventReceived&&(identical(other.event, event) || other.event == event));
}


@override
int get hashCode {
    return Object.hash(runtimeType,event);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'SynastryReadingFlowEvent.streamEventReceived(event: $event)';
}


}

/// @nodoc
abstract mixin class $SynastryReadingFlowStreamEventReceivedCopyWith<$Res> implements $SynastryReadingFlowEventCopyWith<$Res> {
  factory $SynastryReadingFlowStreamEventReceivedCopyWith(SynastryReadingFlowStreamEventReceived value, $Res Function(SynastryReadingFlowStreamEventReceived) _then) = _$SynastryReadingFlowStreamEventReceivedCopyWithImpl;
@useResult
$Res call({
 SynastryStreamEvent event
});




}
/// @nodoc
class _$SynastryReadingFlowStreamEventReceivedCopyWithImpl<$Res>
    implements $SynastryReadingFlowStreamEventReceivedCopyWith<$Res> {
  _$SynastryReadingFlowStreamEventReceivedCopyWithImpl(this._self, this._then);

  final SynastryReadingFlowStreamEventReceived _self;
  final $Res Function(SynastryReadingFlowStreamEventReceived) _then;

/// Create a copy of SynastryReadingFlowEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? event = null,}) {
  return _then(SynastryReadingFlowStreamEventReceived(
null == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as SynastryStreamEvent,
  ));
}


}

/// @nodoc


class SynastryReadingFlowStreamFailed with DiagnosticableTreeMixin implements SynastryReadingFlowEvent {
  const SynastryReadingFlowStreamFailed();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'SynastryReadingFlowEvent.streamFailed'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryReadingFlowStreamFailed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'SynastryReadingFlowEvent.streamFailed()';
}


}




/// @nodoc


class SynastryReadingFlowStreamEnded with DiagnosticableTreeMixin implements SynastryReadingFlowEvent {
  const SynastryReadingFlowStreamEnded();
  





@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'SynastryReadingFlowEvent.streamEnded'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryReadingFlowStreamEnded);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'SynastryReadingFlowEvent.streamEnded()';
}


}




/// @nodoc
mixin _$SynastryReadingFlowState implements DiagnosticableTreeMixin {

/// The `POST /synastry/:id/open` round trip.
 AppBlocStatus get status;/// The opened turn. Its full/locked `contentAccess` projection decides
/// what F-07 renders.
 SynastryTurn? get turn; SynastryStreamStatus get streamStatus;/// Narrative revealed so far, accumulated from the stream's deltas.
 String get streamedText;/// Last applied frame sequence — the resume cursor.
 int get lastSequence; ApiException? get error;
/// Create a copy of SynastryReadingFlowState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryReadingFlowStateCopyWith<SynastryReadingFlowState> get copyWith => _$SynastryReadingFlowStateCopyWithImpl<SynastryReadingFlowState>(this as SynastryReadingFlowState, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as SynastryReadingFlowState;
  properties
    ..add(DiagnosticsProperty('type', 'SynastryReadingFlowState'))
    ..add(DiagnosticsProperty('status', _this.status))..add(DiagnosticsProperty('turn', _this.turn))..add(DiagnosticsProperty('streamStatus', _this.streamStatus))..add(DiagnosticsProperty('streamedText', _this.streamedText))..add(DiagnosticsProperty('lastSequence', _this.lastSequence))..add(DiagnosticsProperty('error', _this.error));
}

@override
bool operator ==(Object other) {
  final _this = this as SynastryReadingFlowState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryReadingFlowState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.turn, _this.turn) || other.turn == _this.turn)&&(identical(other.streamStatus, _this.streamStatus) || other.streamStatus == _this.streamStatus)&&(identical(other.streamedText, _this.streamedText) || other.streamedText == _this.streamedText)&&(identical(other.lastSequence, _this.lastSequence) || other.lastSequence == _this.lastSequence)&&(identical(other.error, _this.error) || other.error == _this.error));
}


@override
int get hashCode {
  final _this = this as SynastryReadingFlowState;
  return Object.hash(runtimeType,_this.status,_this.turn,_this.streamStatus,_this.streamedText,_this.lastSequence,_this.error);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as SynastryReadingFlowState;
  return 'SynastryReadingFlowState(status: ${_this.status}, turn: ${_this.turn}, streamStatus: ${_this.streamStatus}, streamedText: ${_this.streamedText}, lastSequence: ${_this.lastSequence}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $SynastryReadingFlowStateCopyWith<$Res>  {
  factory $SynastryReadingFlowStateCopyWith(SynastryReadingFlowState value, $Res Function(SynastryReadingFlowState) _then) = _$SynastryReadingFlowStateCopyWithImpl;
@useResult
$Res call({
 AppBlocStatus status, SynastryTurn? turn, SynastryStreamStatus streamStatus, String streamedText, int lastSequence, ApiException? error
});




}
/// @nodoc
class _$SynastryReadingFlowStateCopyWithImpl<$Res>
    implements $SynastryReadingFlowStateCopyWith<$Res> {
  _$SynastryReadingFlowStateCopyWithImpl(this._self, this._then);

  final SynastryReadingFlowState _self;
  final $Res Function(SynastryReadingFlowState) _then;

/// Create a copy of SynastryReadingFlowState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? turn = freezed,Object? streamStatus = null,Object? streamedText = null,Object? lastSequence = null,Object? error = freezed,}) {
  return _then(SynastryReadingFlowState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,turn: freezed == turn ? _self.turn : turn // ignore: cast_nullable_to_non_nullable
as SynastryTurn?,streamStatus: null == streamStatus ? _self.streamStatus : streamStatus // ignore: cast_nullable_to_non_nullable
as SynastryStreamStatus,streamedText: null == streamedText ? _self.streamedText : streamedText // ignore: cast_nullable_to_non_nullable
as String,lastSequence: null == lastSequence ? _self.lastSequence : lastSequence // ignore: cast_nullable_to_non_nullable
as int,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}

}


/// Adds pattern-matching-related methods to [SynastryReadingFlowState].
extension SynastryReadingFlowStatePatterns on SynastryReadingFlowState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryReadingFlowState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryReadingFlowState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryReadingFlowState value)  $default,){
final _that = this;
switch (_that) {
case _SynastryReadingFlowState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryReadingFlowState value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryReadingFlowState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppBlocStatus status,  SynastryTurn? turn,  SynastryStreamStatus streamStatus,  String streamedText,  int lastSequence,  ApiException? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryReadingFlowState() when $default != null:
return $default(_that.status,_that.turn,_that.streamStatus,_that.streamedText,_that.lastSequence,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppBlocStatus status,  SynastryTurn? turn,  SynastryStreamStatus streamStatus,  String streamedText,  int lastSequence,  ApiException? error)  $default,) {final _that = this;
switch (_that) {
case _SynastryReadingFlowState():
return $default(_that.status,_that.turn,_that.streamStatus,_that.streamedText,_that.lastSequence,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppBlocStatus status,  SynastryTurn? turn,  SynastryStreamStatus streamStatus,  String streamedText,  int lastSequence,  ApiException? error)?  $default,) {final _that = this;
switch (_that) {
case _SynastryReadingFlowState() when $default != null:
return $default(_that.status,_that.turn,_that.streamStatus,_that.streamedText,_that.lastSequence,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _SynastryReadingFlowState with DiagnosticableTreeMixin implements SynastryReadingFlowState {
  const _SynastryReadingFlowState({this.status = AppBlocStatus.initial, this.turn, this.streamStatus = SynastryStreamStatus.idle, this.streamedText = '', this.lastSequence = 0, this.error});
  

/// The `POST /synastry/:id/open` round trip.
@override@JsonKey() final  AppBlocStatus status;
/// The opened turn. Its full/locked `contentAccess` projection decides
/// what F-07 renders.
@override final  SynastryTurn? turn;
@override@JsonKey() final  SynastryStreamStatus streamStatus;
/// Narrative revealed so far, accumulated from the stream's deltas.
@override@JsonKey() final  String streamedText;
/// Last applied frame sequence — the resume cursor.
@override@JsonKey() final  int lastSequence;
@override final  ApiException? error;

/// Create a copy of SynastryReadingFlowState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryReadingFlowStateCopyWith<_SynastryReadingFlowState> get copyWith => __$SynastryReadingFlowStateCopyWithImpl<_SynastryReadingFlowState>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'SynastryReadingFlowState'))
    ..add(DiagnosticsProperty('status', status))..add(DiagnosticsProperty('turn', turn))..add(DiagnosticsProperty('streamStatus', streamStatus))..add(DiagnosticsProperty('streamedText', streamedText))..add(DiagnosticsProperty('lastSequence', lastSequence))..add(DiagnosticsProperty('error', error));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryReadingFlowState&&(identical(other.status, status) || other.status == status)&&(identical(other.turn, turn) || other.turn == turn)&&(identical(other.streamStatus, streamStatus) || other.streamStatus == streamStatus)&&(identical(other.streamedText, streamedText) || other.streamedText == streamedText)&&(identical(other.lastSequence, lastSequence) || other.lastSequence == lastSequence)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,turn,streamStatus,streamedText,lastSequence,error);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'SynastryReadingFlowState(status: $status, turn: $turn, streamStatus: $streamStatus, streamedText: $streamedText, lastSequence: $lastSequence, error: $error)';
}


}

/// @nodoc
abstract mixin class _$SynastryReadingFlowStateCopyWith<$Res> implements $SynastryReadingFlowStateCopyWith<$Res> {
  factory _$SynastryReadingFlowStateCopyWith(_SynastryReadingFlowState value, $Res Function(_SynastryReadingFlowState) _then) = __$SynastryReadingFlowStateCopyWithImpl;
@override @useResult
$Res call({
 AppBlocStatus status, SynastryTurn? turn, SynastryStreamStatus streamStatus, String streamedText, int lastSequence, ApiException? error
});




}
/// @nodoc
class __$SynastryReadingFlowStateCopyWithImpl<$Res>
    implements _$SynastryReadingFlowStateCopyWith<$Res> {
  __$SynastryReadingFlowStateCopyWithImpl(this._self, this._then);

  final _SynastryReadingFlowState _self;
  final $Res Function(_SynastryReadingFlowState) _then;

/// Create a copy of SynastryReadingFlowState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? turn = freezed,Object? streamStatus = null,Object? streamedText = null,Object? lastSequence = null,Object? error = freezed,}) {
  return _then(_SynastryReadingFlowState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,turn: freezed == turn ? _self.turn : turn // ignore: cast_nullable_to_non_nullable
as SynastryTurn?,streamStatus: null == streamStatus ? _self.streamStatus : streamStatus // ignore: cast_nullable_to_non_nullable
as SynastryStreamStatus,streamedText: null == streamedText ? _self.streamedText : streamedText // ignore: cast_nullable_to_non_nullable
as String,lastSequence: null == lastSequence ? _self.lastSequence : lastSequence // ignore: cast_nullable_to_non_nullable
as int,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}


}

// dart format on
