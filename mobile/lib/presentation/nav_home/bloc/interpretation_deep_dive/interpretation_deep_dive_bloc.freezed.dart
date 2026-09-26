// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'interpretation_deep_dive_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InterpretationDeepDiveEvent implements DiagnosticableTreeMixin {




@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'InterpretationDeepDiveEvent'))
    ;
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationDeepDiveEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'InterpretationDeepDiveEvent()';
}


}

/// @nodoc
class $InterpretationDeepDiveEventCopyWith<$Res>  {
$InterpretationDeepDiveEventCopyWith(InterpretationDeepDiveEvent _, $Res Function(InterpretationDeepDiveEvent) __);
}


/// Adds pattern-matching-related methods to [InterpretationDeepDiveEvent].
extension InterpretationDeepDiveEventPatterns on InterpretationDeepDiveEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InterpretationDeepDiveStarted value)?  started,TResult Function( InterpretationDeepDiveRefreshed value)?  refreshed,TResult Function( InterpretationDeepDiveStreamEventReceived value)?  streamEventReceived,TResult Function( InterpretationDeepDiveStreamFailed value)?  streamFailed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InterpretationDeepDiveStarted() when started != null:
return started(_that);case InterpretationDeepDiveRefreshed() when refreshed != null:
return refreshed(_that);case InterpretationDeepDiveStreamEventReceived() when streamEventReceived != null:
return streamEventReceived(_that);case InterpretationDeepDiveStreamFailed() when streamFailed != null:
return streamFailed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InterpretationDeepDiveStarted value)  started,required TResult Function( InterpretationDeepDiveRefreshed value)  refreshed,required TResult Function( InterpretationDeepDiveStreamEventReceived value)  streamEventReceived,required TResult Function( InterpretationDeepDiveStreamFailed value)  streamFailed,}){
final _that = this;
switch (_that) {
case InterpretationDeepDiveStarted():
return started(_that);case InterpretationDeepDiveRefreshed():
return refreshed(_that);case InterpretationDeepDiveStreamEventReceived():
return streamEventReceived(_that);case InterpretationDeepDiveStreamFailed():
return streamFailed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InterpretationDeepDiveStarted value)?  started,TResult? Function( InterpretationDeepDiveRefreshed value)?  refreshed,TResult? Function( InterpretationDeepDiveStreamEventReceived value)?  streamEventReceived,TResult? Function( InterpretationDeepDiveStreamFailed value)?  streamFailed,}){
final _that = this;
switch (_that) {
case InterpretationDeepDiveStarted() when started != null:
return started(_that);case InterpretationDeepDiveRefreshed() when refreshed != null:
return refreshed(_that);case InterpretationDeepDiveStreamEventReceived() when streamEventReceived != null:
return streamEventReceived(_that);case InterpretationDeepDiveStreamFailed() when streamFailed != null:
return streamFailed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( UserEntity user,  bool isRetry)?  started,TResult Function( UserEntity user)?  refreshed,TResult Function( int requestVersion,  InterpretationStreamEvent event)?  streamEventReceived,TResult Function( int requestVersion,  Object error)?  streamFailed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InterpretationDeepDiveStarted() when started != null:
return started(_that.user,_that.isRetry);case InterpretationDeepDiveRefreshed() when refreshed != null:
return refreshed(_that.user);case InterpretationDeepDiveStreamEventReceived() when streamEventReceived != null:
return streamEventReceived(_that.requestVersion,_that.event);case InterpretationDeepDiveStreamFailed() when streamFailed != null:
return streamFailed(_that.requestVersion,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( UserEntity user,  bool isRetry)  started,required TResult Function( UserEntity user)  refreshed,required TResult Function( int requestVersion,  InterpretationStreamEvent event)  streamEventReceived,required TResult Function( int requestVersion,  Object error)  streamFailed,}) {final _that = this;
switch (_that) {
case InterpretationDeepDiveStarted():
return started(_that.user,_that.isRetry);case InterpretationDeepDiveRefreshed():
return refreshed(_that.user);case InterpretationDeepDiveStreamEventReceived():
return streamEventReceived(_that.requestVersion,_that.event);case InterpretationDeepDiveStreamFailed():
return streamFailed(_that.requestVersion,_that.error);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( UserEntity user,  bool isRetry)?  started,TResult? Function( UserEntity user)?  refreshed,TResult? Function( int requestVersion,  InterpretationStreamEvent event)?  streamEventReceived,TResult? Function( int requestVersion,  Object error)?  streamFailed,}) {final _that = this;
switch (_that) {
case InterpretationDeepDiveStarted() when started != null:
return started(_that.user,_that.isRetry);case InterpretationDeepDiveRefreshed() when refreshed != null:
return refreshed(_that.user);case InterpretationDeepDiveStreamEventReceived() when streamEventReceived != null:
return streamEventReceived(_that.requestVersion,_that.event);case InterpretationDeepDiveStreamFailed() when streamFailed != null:
return streamFailed(_that.requestVersion,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class InterpretationDeepDiveStarted with DiagnosticableTreeMixin implements InterpretationDeepDiveEvent {
  const InterpretationDeepDiveStarted({required this.user, this.isRetry = false});
  

 final  UserEntity user;
@JsonKey() final  bool isRetry;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationDeepDiveStartedCopyWith<InterpretationDeepDiveStarted> get copyWith => _$InterpretationDeepDiveStartedCopyWithImpl<InterpretationDeepDiveStarted>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'InterpretationDeepDiveEvent.started'))
    ..add(DiagnosticsProperty('user', user))..add(DiagnosticsProperty('isRetry', isRetry));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationDeepDiveStarted&&(identical(other.user, user) || other.user == user)&&(identical(other.isRetry, isRetry) || other.isRetry == isRetry));
}


@override
int get hashCode {
    return Object.hash(runtimeType,user,isRetry);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'InterpretationDeepDiveEvent.started(user: $user, isRetry: $isRetry)';
}


}

/// @nodoc
abstract mixin class $InterpretationDeepDiveStartedCopyWith<$Res> implements $InterpretationDeepDiveEventCopyWith<$Res> {
  factory $InterpretationDeepDiveStartedCopyWith(InterpretationDeepDiveStarted value, $Res Function(InterpretationDeepDiveStarted) _then) = _$InterpretationDeepDiveStartedCopyWithImpl;
@useResult
$Res call({
 UserEntity user, bool isRetry
});


$UserEntityCopyWith<$Res> get user;

}
/// @nodoc
class _$InterpretationDeepDiveStartedCopyWithImpl<$Res>
    implements $InterpretationDeepDiveStartedCopyWith<$Res> {
  _$InterpretationDeepDiveStartedCopyWithImpl(this._self, this._then);

  final InterpretationDeepDiveStarted _self;
  final $Res Function(InterpretationDeepDiveStarted) _then;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = null,Object? isRetry = null,}) {
  return _then(InterpretationDeepDiveStarted(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity,isRetry: null == isRetry ? _self.isRetry : isRetry // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of InterpretationDeepDiveEvent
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


class InterpretationDeepDiveRefreshed with DiagnosticableTreeMixin implements InterpretationDeepDiveEvent {
  const InterpretationDeepDiveRefreshed({required this.user});
  

 final  UserEntity user;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationDeepDiveRefreshedCopyWith<InterpretationDeepDiveRefreshed> get copyWith => _$InterpretationDeepDiveRefreshedCopyWithImpl<InterpretationDeepDiveRefreshed>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'InterpretationDeepDiveEvent.refreshed'))
    ..add(DiagnosticsProperty('user', user));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationDeepDiveRefreshed&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode {
    return Object.hash(runtimeType,user);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'InterpretationDeepDiveEvent.refreshed(user: $user)';
}


}

/// @nodoc
abstract mixin class $InterpretationDeepDiveRefreshedCopyWith<$Res> implements $InterpretationDeepDiveEventCopyWith<$Res> {
  factory $InterpretationDeepDiveRefreshedCopyWith(InterpretationDeepDiveRefreshed value, $Res Function(InterpretationDeepDiveRefreshed) _then) = _$InterpretationDeepDiveRefreshedCopyWithImpl;
@useResult
$Res call({
 UserEntity user
});


$UserEntityCopyWith<$Res> get user;

}
/// @nodoc
class _$InterpretationDeepDiveRefreshedCopyWithImpl<$Res>
    implements $InterpretationDeepDiveRefreshedCopyWith<$Res> {
  _$InterpretationDeepDiveRefreshedCopyWithImpl(this._self, this._then);

  final InterpretationDeepDiveRefreshed _self;
  final $Res Function(InterpretationDeepDiveRefreshed) _then;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? user = null,}) {
  return _then(InterpretationDeepDiveRefreshed(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as UserEntity,
  ));
}

/// Create a copy of InterpretationDeepDiveEvent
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


class InterpretationDeepDiveStreamEventReceived with DiagnosticableTreeMixin implements InterpretationDeepDiveEvent {
  const InterpretationDeepDiveStreamEventReceived({required this.requestVersion, required this.event});
  

 final  int requestVersion;
 final  InterpretationStreamEvent event;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationDeepDiveStreamEventReceivedCopyWith<InterpretationDeepDiveStreamEventReceived> get copyWith => _$InterpretationDeepDiveStreamEventReceivedCopyWithImpl<InterpretationDeepDiveStreamEventReceived>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'InterpretationDeepDiveEvent.streamEventReceived'))
    ..add(DiagnosticsProperty('requestVersion', requestVersion))..add(DiagnosticsProperty('event', event));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationDeepDiveStreamEventReceived&&(identical(other.requestVersion, requestVersion) || other.requestVersion == requestVersion)&&(identical(other.event, event) || other.event == event));
}


@override
int get hashCode {
    return Object.hash(runtimeType,requestVersion,event);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'InterpretationDeepDiveEvent.streamEventReceived(requestVersion: $requestVersion, event: $event)';
}


}

/// @nodoc
abstract mixin class $InterpretationDeepDiveStreamEventReceivedCopyWith<$Res> implements $InterpretationDeepDiveEventCopyWith<$Res> {
  factory $InterpretationDeepDiveStreamEventReceivedCopyWith(InterpretationDeepDiveStreamEventReceived value, $Res Function(InterpretationDeepDiveStreamEventReceived) _then) = _$InterpretationDeepDiveStreamEventReceivedCopyWithImpl;
@useResult
$Res call({
 int requestVersion, InterpretationStreamEvent event
});




}
/// @nodoc
class _$InterpretationDeepDiveStreamEventReceivedCopyWithImpl<$Res>
    implements $InterpretationDeepDiveStreamEventReceivedCopyWith<$Res> {
  _$InterpretationDeepDiveStreamEventReceivedCopyWithImpl(this._self, this._then);

  final InterpretationDeepDiveStreamEventReceived _self;
  final $Res Function(InterpretationDeepDiveStreamEventReceived) _then;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? requestVersion = null,Object? event = null,}) {
  return _then(InterpretationDeepDiveStreamEventReceived(
requestVersion: null == requestVersion ? _self.requestVersion : requestVersion // ignore: cast_nullable_to_non_nullable
as int,event: null == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as InterpretationStreamEvent,
  ));
}


}

/// @nodoc


class InterpretationDeepDiveStreamFailed with DiagnosticableTreeMixin implements InterpretationDeepDiveEvent {
  const InterpretationDeepDiveStreamFailed({required this.requestVersion, required this.error});
  

 final  int requestVersion;
 final  Object error;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationDeepDiveStreamFailedCopyWith<InterpretationDeepDiveStreamFailed> get copyWith => _$InterpretationDeepDiveStreamFailedCopyWithImpl<InterpretationDeepDiveStreamFailed>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'InterpretationDeepDiveEvent.streamFailed'))
    ..add(DiagnosticsProperty('requestVersion', requestVersion))..add(DiagnosticsProperty('error', error));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationDeepDiveStreamFailed&&(identical(other.requestVersion, requestVersion) || other.requestVersion == requestVersion)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,requestVersion,const DeepCollectionEquality().hash(error));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'InterpretationDeepDiveEvent.streamFailed(requestVersion: $requestVersion, error: $error)';
}


}

/// @nodoc
abstract mixin class $InterpretationDeepDiveStreamFailedCopyWith<$Res> implements $InterpretationDeepDiveEventCopyWith<$Res> {
  factory $InterpretationDeepDiveStreamFailedCopyWith(InterpretationDeepDiveStreamFailed value, $Res Function(InterpretationDeepDiveStreamFailed) _then) = _$InterpretationDeepDiveStreamFailedCopyWithImpl;
@useResult
$Res call({
 int requestVersion, Object error
});




}
/// @nodoc
class _$InterpretationDeepDiveStreamFailedCopyWithImpl<$Res>
    implements $InterpretationDeepDiveStreamFailedCopyWith<$Res> {
  _$InterpretationDeepDiveStreamFailedCopyWithImpl(this._self, this._then);

  final InterpretationDeepDiveStreamFailed _self;
  final $Res Function(InterpretationDeepDiveStreamFailed) _then;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? requestVersion = null,Object? error = null,}) {
  return _then(InterpretationDeepDiveStreamFailed(
requestVersion: null == requestVersion ? _self.requestVersion : requestVersion // ignore: cast_nullable_to_non_nullable
as int,error: null == error ? _self.error : error ,
  ));
}


}

/// @nodoc
mixin _$InterpretationDeepDiveState implements DiagnosticableTreeMixin {

/// Async state of the current interpretation request.
 AppBlocStatus get status;/// Latest completed interpretation for the current domain.
 Interpretation? get interpretation;/// Partial Markdown accumulated while SSE is streaming.
 String get streamingContent;/// Error code if the interpretation request failed.
 ApiException? get errorCode;
/// Create a copy of InterpretationDeepDiveState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationDeepDiveStateCopyWith<InterpretationDeepDiveState> get copyWith => _$InterpretationDeepDiveStateCopyWithImpl<InterpretationDeepDiveState>(this as InterpretationDeepDiveState, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as InterpretationDeepDiveState;
  properties
    ..add(DiagnosticsProperty('type', 'InterpretationDeepDiveState'))
    ..add(DiagnosticsProperty('status', _this.status))..add(DiagnosticsProperty('interpretation', _this.interpretation))..add(DiagnosticsProperty('streamingContent', _this.streamingContent))..add(DiagnosticsProperty('errorCode', _this.errorCode));
}

@override
bool operator ==(Object other) {
  final _this = this as InterpretationDeepDiveState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationDeepDiveState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.interpretation, _this.interpretation) || other.interpretation == _this.interpretation)&&(identical(other.streamingContent, _this.streamingContent) || other.streamingContent == _this.streamingContent)&&(identical(other.errorCode, _this.errorCode) || other.errorCode == _this.errorCode));
}


@override
int get hashCode {
  final _this = this as InterpretationDeepDiveState;
  return Object.hash(runtimeType,_this.status,_this.interpretation,_this.streamingContent,_this.errorCode);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as InterpretationDeepDiveState;
  return 'InterpretationDeepDiveState(status: ${_this.status}, interpretation: ${_this.interpretation}, streamingContent: ${_this.streamingContent}, errorCode: ${_this.errorCode})';
}


}

/// @nodoc
abstract mixin class $InterpretationDeepDiveStateCopyWith<$Res>  {
  factory $InterpretationDeepDiveStateCopyWith(InterpretationDeepDiveState value, $Res Function(InterpretationDeepDiveState) _then) = _$InterpretationDeepDiveStateCopyWithImpl;
@useResult
$Res call({
 AppBlocStatus status, Interpretation? interpretation, String streamingContent, ApiException? errorCode
});


$InterpretationCopyWith<$Res>? get interpretation;

}
/// @nodoc
class _$InterpretationDeepDiveStateCopyWithImpl<$Res>
    implements $InterpretationDeepDiveStateCopyWith<$Res> {
  _$InterpretationDeepDiveStateCopyWithImpl(this._self, this._then);

  final InterpretationDeepDiveState _self;
  final $Res Function(InterpretationDeepDiveState) _then;

/// Create a copy of InterpretationDeepDiveState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? interpretation = freezed,Object? streamingContent = null,Object? errorCode = freezed,}) {
  return _then(InterpretationDeepDiveState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,interpretation: freezed == interpretation ? _self.interpretation : interpretation // ignore: cast_nullable_to_non_nullable
as Interpretation?,streamingContent: null == streamingContent ? _self.streamingContent : streamingContent // ignore: cast_nullable_to_non_nullable
as String,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}
/// Create a copy of InterpretationDeepDiveState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InterpretationCopyWith<$Res>? get interpretation {
    if (_self.interpretation == null) {
    return null;
  }

  return $InterpretationCopyWith<$Res>(_self.interpretation!, (value) {
    return _then(_self.copyWith(interpretation: value));
  });
}
}


/// Adds pattern-matching-related methods to [InterpretationDeepDiveState].
extension InterpretationDeepDiveStatePatterns on InterpretationDeepDiveState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InterpretationDeepDiveState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InterpretationDeepDiveState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InterpretationDeepDiveState value)  $default,){
final _that = this;
switch (_that) {
case _InterpretationDeepDiveState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InterpretationDeepDiveState value)?  $default,){
final _that = this;
switch (_that) {
case _InterpretationDeepDiveState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppBlocStatus status,  Interpretation? interpretation,  String streamingContent,  ApiException? errorCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InterpretationDeepDiveState() when $default != null:
return $default(_that.status,_that.interpretation,_that.streamingContent,_that.errorCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppBlocStatus status,  Interpretation? interpretation,  String streamingContent,  ApiException? errorCode)  $default,) {final _that = this;
switch (_that) {
case _InterpretationDeepDiveState():
return $default(_that.status,_that.interpretation,_that.streamingContent,_that.errorCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppBlocStatus status,  Interpretation? interpretation,  String streamingContent,  ApiException? errorCode)?  $default,) {final _that = this;
switch (_that) {
case _InterpretationDeepDiveState() when $default != null:
return $default(_that.status,_that.interpretation,_that.streamingContent,_that.errorCode);case _:
  return null;

}
}

}

/// @nodoc


class _InterpretationDeepDiveState with DiagnosticableTreeMixin implements InterpretationDeepDiveState {
  const _InterpretationDeepDiveState({this.status = AppBlocStatus.initial, this.interpretation, this.streamingContent = '', this.errorCode});
  

/// Async state of the current interpretation request.
@override@JsonKey() final  AppBlocStatus status;
/// Latest completed interpretation for the current domain.
@override final  Interpretation? interpretation;
/// Partial Markdown accumulated while SSE is streaming.
@override@JsonKey() final  String streamingContent;
/// Error code if the interpretation request failed.
@override final  ApiException? errorCode;

/// Create a copy of InterpretationDeepDiveState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InterpretationDeepDiveStateCopyWith<_InterpretationDeepDiveState> get copyWith => __$InterpretationDeepDiveStateCopyWithImpl<_InterpretationDeepDiveState>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'InterpretationDeepDiveState'))
    ..add(DiagnosticsProperty('status', status))..add(DiagnosticsProperty('interpretation', interpretation))..add(DiagnosticsProperty('streamingContent', streamingContent))..add(DiagnosticsProperty('errorCode', errorCode));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InterpretationDeepDiveState&&(identical(other.status, status) || other.status == status)&&(identical(other.interpretation, interpretation) || other.interpretation == interpretation)&&(identical(other.streamingContent, streamingContent) || other.streamingContent == streamingContent)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,interpretation,streamingContent,errorCode);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'InterpretationDeepDiveState(status: $status, interpretation: $interpretation, streamingContent: $streamingContent, errorCode: $errorCode)';
}


}

/// @nodoc
abstract mixin class _$InterpretationDeepDiveStateCopyWith<$Res> implements $InterpretationDeepDiveStateCopyWith<$Res> {
  factory _$InterpretationDeepDiveStateCopyWith(_InterpretationDeepDiveState value, $Res Function(_InterpretationDeepDiveState) _then) = __$InterpretationDeepDiveStateCopyWithImpl;
@override @useResult
$Res call({
 AppBlocStatus status, Interpretation? interpretation, String streamingContent, ApiException? errorCode
});


@override $InterpretationCopyWith<$Res>? get interpretation;

}
/// @nodoc
class __$InterpretationDeepDiveStateCopyWithImpl<$Res>
    implements _$InterpretationDeepDiveStateCopyWith<$Res> {
  __$InterpretationDeepDiveStateCopyWithImpl(this._self, this._then);

  final _InterpretationDeepDiveState _self;
  final $Res Function(_InterpretationDeepDiveState) _then;

/// Create a copy of InterpretationDeepDiveState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? interpretation = freezed,Object? streamingContent = null,Object? errorCode = freezed,}) {
  return _then(_InterpretationDeepDiveState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,interpretation: freezed == interpretation ? _self.interpretation : interpretation // ignore: cast_nullable_to_non_nullable
as Interpretation?,streamingContent: null == streamingContent ? _self.streamingContent : streamingContent // ignore: cast_nullable_to_non_nullable
as String,errorCode: freezed == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}

/// Create a copy of InterpretationDeepDiveState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InterpretationCopyWith<$Res>? get interpretation {
    if (_self.interpretation == null) {
    return null;
  }

  return $InterpretationCopyWith<$Res>(_self.interpretation!, (value) {
    return _then(_self.copyWith(interpretation: value));
  });
}
}

// dart format on
