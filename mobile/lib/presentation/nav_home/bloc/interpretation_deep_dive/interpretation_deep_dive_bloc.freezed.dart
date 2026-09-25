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

 InterpretationDomain get domain;
/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationDeepDiveEventCopyWith<InterpretationDeepDiveEvent> get copyWith => _$InterpretationDeepDiveEventCopyWithImpl<InterpretationDeepDiveEvent>(this as InterpretationDeepDiveEvent, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
  final _this = this as InterpretationDeepDiveEvent;
  properties
    ..add(DiagnosticsProperty('type', 'InterpretationDeepDiveEvent'))
    ..add(DiagnosticsProperty('domain', _this.domain));
}

@override
bool operator ==(Object other) {
  final _this = this as InterpretationDeepDiveEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationDeepDiveEvent&&(identical(other.domain, _this.domain) || other.domain == _this.domain));
}


@override
int get hashCode {
  final _this = this as InterpretationDeepDiveEvent;
  return Object.hash(runtimeType,_this.domain);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as InterpretationDeepDiveEvent;
  return 'InterpretationDeepDiveEvent(domain: ${_this.domain})';
}


}

/// @nodoc
abstract mixin class $InterpretationDeepDiveEventCopyWith<$Res>  {
  factory $InterpretationDeepDiveEventCopyWith(InterpretationDeepDiveEvent value, $Res Function(InterpretationDeepDiveEvent) _then) = _$InterpretationDeepDiveEventCopyWithImpl;
@useResult
$Res call({
 InterpretationDomain domain
});




}
/// @nodoc
class _$InterpretationDeepDiveEventCopyWithImpl<$Res>
    implements $InterpretationDeepDiveEventCopyWith<$Res> {
  _$InterpretationDeepDiveEventCopyWithImpl(this._self, this._then);

  final InterpretationDeepDiveEvent _self;
  final $Res Function(InterpretationDeepDiveEvent) _then;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? domain = null,}) {
  return _then(_self.copyWith(
domain: null == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as InterpretationDomain,
  ));
}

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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InterpretationDeepDiveStarted value)?  started,TResult Function( InterpretationDeepDiveRefreshed value)?  refreshed,TResult Function( InterpretationDeepDiveDomainChanged value)?  domainChanged,TResult Function( InterpretationDeepDiveStreamEventReceived value)?  streamEventReceived,TResult Function( InterpretationDeepDiveStreamFailed value)?  streamFailed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InterpretationDeepDiveStarted() when started != null:
return started(_that);case InterpretationDeepDiveRefreshed() when refreshed != null:
return refreshed(_that);case InterpretationDeepDiveDomainChanged() when domainChanged != null:
return domainChanged(_that);case InterpretationDeepDiveStreamEventReceived() when streamEventReceived != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InterpretationDeepDiveStarted value)  started,required TResult Function( InterpretationDeepDiveRefreshed value)  refreshed,required TResult Function( InterpretationDeepDiveDomainChanged value)  domainChanged,required TResult Function( InterpretationDeepDiveStreamEventReceived value)  streamEventReceived,required TResult Function( InterpretationDeepDiveStreamFailed value)  streamFailed,}){
final _that = this;
switch (_that) {
case InterpretationDeepDiveStarted():
return started(_that);case InterpretationDeepDiveRefreshed():
return refreshed(_that);case InterpretationDeepDiveDomainChanged():
return domainChanged(_that);case InterpretationDeepDiveStreamEventReceived():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InterpretationDeepDiveStarted value)?  started,TResult? Function( InterpretationDeepDiveRefreshed value)?  refreshed,TResult? Function( InterpretationDeepDiveDomainChanged value)?  domainChanged,TResult? Function( InterpretationDeepDiveStreamEventReceived value)?  streamEventReceived,TResult? Function( InterpretationDeepDiveStreamFailed value)?  streamFailed,}){
final _that = this;
switch (_that) {
case InterpretationDeepDiveStarted() when started != null:
return started(_that);case InterpretationDeepDiveRefreshed() when refreshed != null:
return refreshed(_that);case InterpretationDeepDiveDomainChanged() when domainChanged != null:
return domainChanged(_that);case InterpretationDeepDiveStreamEventReceived() when streamEventReceived != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( InterpretationDomain domain,  UserEntity user)?  started,TResult Function( InterpretationDomain domain,  UserEntity user)?  refreshed,TResult Function( InterpretationDomain domain,  UserEntity user)?  domainChanged,TResult Function( InterpretationDomain domain,  InterpretationStreamEvent event)?  streamEventReceived,TResult Function( InterpretationDomain domain,  Object error)?  streamFailed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InterpretationDeepDiveStarted() when started != null:
return started(_that.domain,_that.user);case InterpretationDeepDiveRefreshed() when refreshed != null:
return refreshed(_that.domain,_that.user);case InterpretationDeepDiveDomainChanged() when domainChanged != null:
return domainChanged(_that.domain,_that.user);case InterpretationDeepDiveStreamEventReceived() when streamEventReceived != null:
return streamEventReceived(_that.domain,_that.event);case InterpretationDeepDiveStreamFailed() when streamFailed != null:
return streamFailed(_that.domain,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( InterpretationDomain domain,  UserEntity user)  started,required TResult Function( InterpretationDomain domain,  UserEntity user)  refreshed,required TResult Function( InterpretationDomain domain,  UserEntity user)  domainChanged,required TResult Function( InterpretationDomain domain,  InterpretationStreamEvent event)  streamEventReceived,required TResult Function( InterpretationDomain domain,  Object error)  streamFailed,}) {final _that = this;
switch (_that) {
case InterpretationDeepDiveStarted():
return started(_that.domain,_that.user);case InterpretationDeepDiveRefreshed():
return refreshed(_that.domain,_that.user);case InterpretationDeepDiveDomainChanged():
return domainChanged(_that.domain,_that.user);case InterpretationDeepDiveStreamEventReceived():
return streamEventReceived(_that.domain,_that.event);case InterpretationDeepDiveStreamFailed():
return streamFailed(_that.domain,_that.error);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( InterpretationDomain domain,  UserEntity user)?  started,TResult? Function( InterpretationDomain domain,  UserEntity user)?  refreshed,TResult? Function( InterpretationDomain domain,  UserEntity user)?  domainChanged,TResult? Function( InterpretationDomain domain,  InterpretationStreamEvent event)?  streamEventReceived,TResult? Function( InterpretationDomain domain,  Object error)?  streamFailed,}) {final _that = this;
switch (_that) {
case InterpretationDeepDiveStarted() when started != null:
return started(_that.domain,_that.user);case InterpretationDeepDiveRefreshed() when refreshed != null:
return refreshed(_that.domain,_that.user);case InterpretationDeepDiveDomainChanged() when domainChanged != null:
return domainChanged(_that.domain,_that.user);case InterpretationDeepDiveStreamEventReceived() when streamEventReceived != null:
return streamEventReceived(_that.domain,_that.event);case InterpretationDeepDiveStreamFailed() when streamFailed != null:
return streamFailed(_that.domain,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class InterpretationDeepDiveStarted with DiagnosticableTreeMixin implements InterpretationDeepDiveEvent {
  const InterpretationDeepDiveStarted({required this.domain, required this.user});
  

@override final  InterpretationDomain domain;
 final  UserEntity user;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationDeepDiveStartedCopyWith<InterpretationDeepDiveStarted> get copyWith => _$InterpretationDeepDiveStartedCopyWithImpl<InterpretationDeepDiveStarted>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'InterpretationDeepDiveEvent.started'))
    ..add(DiagnosticsProperty('domain', domain))..add(DiagnosticsProperty('user', user));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationDeepDiveStarted&&(identical(other.domain, domain) || other.domain == domain)&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode {
    return Object.hash(runtimeType,domain,user);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'InterpretationDeepDiveEvent.started(domain: $domain, user: $user)';
}


}

/// @nodoc
abstract mixin class $InterpretationDeepDiveStartedCopyWith<$Res> implements $InterpretationDeepDiveEventCopyWith<$Res> {
  factory $InterpretationDeepDiveStartedCopyWith(InterpretationDeepDiveStarted value, $Res Function(InterpretationDeepDiveStarted) _then) = _$InterpretationDeepDiveStartedCopyWithImpl;
@override @useResult
$Res call({
 InterpretationDomain domain, UserEntity user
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
@override @pragma('vm:prefer-inline') $Res call({Object? domain = null,Object? user = null,}) {
  return _then(InterpretationDeepDiveStarted(
domain: null == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as InterpretationDomain,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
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


class InterpretationDeepDiveRefreshed with DiagnosticableTreeMixin implements InterpretationDeepDiveEvent {
  const InterpretationDeepDiveRefreshed({required this.domain, required this.user});
  

@override final  InterpretationDomain domain;
 final  UserEntity user;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationDeepDiveRefreshedCopyWith<InterpretationDeepDiveRefreshed> get copyWith => _$InterpretationDeepDiveRefreshedCopyWithImpl<InterpretationDeepDiveRefreshed>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'InterpretationDeepDiveEvent.refreshed'))
    ..add(DiagnosticsProperty('domain', domain))..add(DiagnosticsProperty('user', user));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationDeepDiveRefreshed&&(identical(other.domain, domain) || other.domain == domain)&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode {
    return Object.hash(runtimeType,domain,user);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'InterpretationDeepDiveEvent.refreshed(domain: $domain, user: $user)';
}


}

/// @nodoc
abstract mixin class $InterpretationDeepDiveRefreshedCopyWith<$Res> implements $InterpretationDeepDiveEventCopyWith<$Res> {
  factory $InterpretationDeepDiveRefreshedCopyWith(InterpretationDeepDiveRefreshed value, $Res Function(InterpretationDeepDiveRefreshed) _then) = _$InterpretationDeepDiveRefreshedCopyWithImpl;
@override @useResult
$Res call({
 InterpretationDomain domain, UserEntity user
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
@override @pragma('vm:prefer-inline') $Res call({Object? domain = null,Object? user = null,}) {
  return _then(InterpretationDeepDiveRefreshed(
domain: null == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as InterpretationDomain,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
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


class InterpretationDeepDiveDomainChanged with DiagnosticableTreeMixin implements InterpretationDeepDiveEvent {
  const InterpretationDeepDiveDomainChanged({required this.domain, required this.user});
  

@override final  InterpretationDomain domain;
 final  UserEntity user;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationDeepDiveDomainChangedCopyWith<InterpretationDeepDiveDomainChanged> get copyWith => _$InterpretationDeepDiveDomainChangedCopyWithImpl<InterpretationDeepDiveDomainChanged>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'InterpretationDeepDiveEvent.domainChanged'))
    ..add(DiagnosticsProperty('domain', domain))..add(DiagnosticsProperty('user', user));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationDeepDiveDomainChanged&&(identical(other.domain, domain) || other.domain == domain)&&(identical(other.user, user) || other.user == user));
}


@override
int get hashCode {
    return Object.hash(runtimeType,domain,user);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'InterpretationDeepDiveEvent.domainChanged(domain: $domain, user: $user)';
}


}

/// @nodoc
abstract mixin class $InterpretationDeepDiveDomainChangedCopyWith<$Res> implements $InterpretationDeepDiveEventCopyWith<$Res> {
  factory $InterpretationDeepDiveDomainChangedCopyWith(InterpretationDeepDiveDomainChanged value, $Res Function(InterpretationDeepDiveDomainChanged) _then) = _$InterpretationDeepDiveDomainChangedCopyWithImpl;
@override @useResult
$Res call({
 InterpretationDomain domain, UserEntity user
});


$UserEntityCopyWith<$Res> get user;

}
/// @nodoc
class _$InterpretationDeepDiveDomainChangedCopyWithImpl<$Res>
    implements $InterpretationDeepDiveDomainChangedCopyWith<$Res> {
  _$InterpretationDeepDiveDomainChangedCopyWithImpl(this._self, this._then);

  final InterpretationDeepDiveDomainChanged _self;
  final $Res Function(InterpretationDeepDiveDomainChanged) _then;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? domain = null,Object? user = null,}) {
  return _then(InterpretationDeepDiveDomainChanged(
domain: null == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as InterpretationDomain,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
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
  const InterpretationDeepDiveStreamEventReceived({required this.domain, required this.event});
  

@override final  InterpretationDomain domain;
 final  InterpretationStreamEvent event;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationDeepDiveStreamEventReceivedCopyWith<InterpretationDeepDiveStreamEventReceived> get copyWith => _$InterpretationDeepDiveStreamEventReceivedCopyWithImpl<InterpretationDeepDiveStreamEventReceived>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'InterpretationDeepDiveEvent.streamEventReceived'))
    ..add(DiagnosticsProperty('domain', domain))..add(DiagnosticsProperty('event', event));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationDeepDiveStreamEventReceived&&(identical(other.domain, domain) || other.domain == domain)&&(identical(other.event, event) || other.event == event));
}


@override
int get hashCode {
    return Object.hash(runtimeType,domain,event);
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'InterpretationDeepDiveEvent.streamEventReceived(domain: $domain, event: $event)';
}


}

/// @nodoc
abstract mixin class $InterpretationDeepDiveStreamEventReceivedCopyWith<$Res> implements $InterpretationDeepDiveEventCopyWith<$Res> {
  factory $InterpretationDeepDiveStreamEventReceivedCopyWith(InterpretationDeepDiveStreamEventReceived value, $Res Function(InterpretationDeepDiveStreamEventReceived) _then) = _$InterpretationDeepDiveStreamEventReceivedCopyWithImpl;
@override @useResult
$Res call({
 InterpretationDomain domain, InterpretationStreamEvent event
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
@override @pragma('vm:prefer-inline') $Res call({Object? domain = null,Object? event = null,}) {
  return _then(InterpretationDeepDiveStreamEventReceived(
domain: null == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as InterpretationDomain,event: null == event ? _self.event : event // ignore: cast_nullable_to_non_nullable
as InterpretationStreamEvent,
  ));
}


}

/// @nodoc


class InterpretationDeepDiveStreamFailed with DiagnosticableTreeMixin implements InterpretationDeepDiveEvent {
  const InterpretationDeepDiveStreamFailed({required this.domain, required this.error});
  

@override final  InterpretationDomain domain;
 final  Object error;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationDeepDiveStreamFailedCopyWith<InterpretationDeepDiveStreamFailed> get copyWith => _$InterpretationDeepDiveStreamFailedCopyWithImpl<InterpretationDeepDiveStreamFailed>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'InterpretationDeepDiveEvent.streamFailed'))
    ..add(DiagnosticsProperty('domain', domain))..add(DiagnosticsProperty('error', error));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationDeepDiveStreamFailed&&(identical(other.domain, domain) || other.domain == domain)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,domain,const DeepCollectionEquality().hash(error));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'InterpretationDeepDiveEvent.streamFailed(domain: $domain, error: $error)';
}


}

/// @nodoc
abstract mixin class $InterpretationDeepDiveStreamFailedCopyWith<$Res> implements $InterpretationDeepDiveEventCopyWith<$Res> {
  factory $InterpretationDeepDiveStreamFailedCopyWith(InterpretationDeepDiveStreamFailed value, $Res Function(InterpretationDeepDiveStreamFailed) _then) = _$InterpretationDeepDiveStreamFailedCopyWithImpl;
@override @useResult
$Res call({
 InterpretationDomain domain, Object error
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
@override @pragma('vm:prefer-inline') $Res call({Object? domain = null,Object? error = null,}) {
  return _then(InterpretationDeepDiveStreamFailed(
domain: null == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as InterpretationDomain,error: null == error ? _self.error : error ,
  ));
}


}

/// @nodoc
mixin _$InterpretationDeepDiveState implements DiagnosticableTreeMixin {

/// Async state of the current interpretation request.
 AppBlocStatus get status;/// Domain currently represented by [interpretation].
 InterpretationDomain? get domain;/// Mapping of interpretation domains to their latest successful interpretations.
 Map<InterpretationDomain, Interpretation>? get mapInterpretation;/// Partial Markdown accumulated for domains whose SSE stream is active.
 Map<InterpretationDomain, String> get streamingContent;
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
    ..add(DiagnosticsProperty('status', _this.status))..add(DiagnosticsProperty('domain', _this.domain))..add(DiagnosticsProperty('mapInterpretation', _this.mapInterpretation))..add(DiagnosticsProperty('streamingContent', _this.streamingContent));
}

@override
bool operator ==(Object other) {
  final _this = this as InterpretationDeepDiveState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationDeepDiveState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.domain, _this.domain) || other.domain == _this.domain)&&const DeepCollectionEquality().equals(other.mapInterpretation, _this.mapInterpretation)&&const DeepCollectionEquality().equals(other.streamingContent, _this.streamingContent));
}


@override
int get hashCode {
  final _this = this as InterpretationDeepDiveState;
  return Object.hash(runtimeType,_this.status,_this.domain,const DeepCollectionEquality().hash(_this.mapInterpretation),const DeepCollectionEquality().hash(_this.streamingContent));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
  final _this = this as InterpretationDeepDiveState;
  return 'InterpretationDeepDiveState(status: ${_this.status}, domain: ${_this.domain}, mapInterpretation: ${_this.mapInterpretation}, streamingContent: ${_this.streamingContent})';
}


}

/// @nodoc
abstract mixin class $InterpretationDeepDiveStateCopyWith<$Res>  {
  factory $InterpretationDeepDiveStateCopyWith(InterpretationDeepDiveState value, $Res Function(InterpretationDeepDiveState) _then) = _$InterpretationDeepDiveStateCopyWithImpl;
@useResult
$Res call({
 AppBlocStatus status, InterpretationDomain? domain, Map<InterpretationDomain, Interpretation>? mapInterpretation, Map<InterpretationDomain, String> streamingContent
});




}
/// @nodoc
class _$InterpretationDeepDiveStateCopyWithImpl<$Res>
    implements $InterpretationDeepDiveStateCopyWith<$Res> {
  _$InterpretationDeepDiveStateCopyWithImpl(this._self, this._then);

  final InterpretationDeepDiveState _self;
  final $Res Function(InterpretationDeepDiveState) _then;

/// Create a copy of InterpretationDeepDiveState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? domain = freezed,Object? mapInterpretation = freezed,Object? streamingContent = null,}) {
  return _then(InterpretationDeepDiveState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,domain: freezed == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as InterpretationDomain?,mapInterpretation: freezed == mapInterpretation ? _self.mapInterpretation : mapInterpretation // ignore: cast_nullable_to_non_nullable
as Map<InterpretationDomain, Interpretation>?,streamingContent: null == streamingContent ? _self.streamingContent : streamingContent // ignore: cast_nullable_to_non_nullable
as Map<InterpretationDomain, String>,
  ));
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppBlocStatus status,  InterpretationDomain? domain,  Map<InterpretationDomain, Interpretation>? mapInterpretation,  Map<InterpretationDomain, String> streamingContent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InterpretationDeepDiveState() when $default != null:
return $default(_that.status,_that.domain,_that.mapInterpretation,_that.streamingContent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppBlocStatus status,  InterpretationDomain? domain,  Map<InterpretationDomain, Interpretation>? mapInterpretation,  Map<InterpretationDomain, String> streamingContent)  $default,) {final _that = this;
switch (_that) {
case _InterpretationDeepDiveState():
return $default(_that.status,_that.domain,_that.mapInterpretation,_that.streamingContent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppBlocStatus status,  InterpretationDomain? domain,  Map<InterpretationDomain, Interpretation>? mapInterpretation,  Map<InterpretationDomain, String> streamingContent)?  $default,) {final _that = this;
switch (_that) {
case _InterpretationDeepDiveState() when $default != null:
return $default(_that.status,_that.domain,_that.mapInterpretation,_that.streamingContent);case _:
  return null;

}
}

}

/// @nodoc


class _InterpretationDeepDiveState with DiagnosticableTreeMixin implements InterpretationDeepDiveState {
  const _InterpretationDeepDiveState({this.status = AppBlocStatus.initial, this.domain,  Map<InterpretationDomain, Interpretation>? mapInterpretation,  Map<InterpretationDomain, String> streamingContent = const <InterpretationDomain, String>{}}): _mapInterpretation = mapInterpretation,_streamingContent = streamingContent;
  

/// Async state of the current interpretation request.
@override@JsonKey() final  AppBlocStatus status;
/// Domain currently represented by [interpretation].
@override final  InterpretationDomain? domain;
/// Mapping of interpretation domains to their latest successful interpretations.
 final  Map<InterpretationDomain, Interpretation>? _mapInterpretation;
/// Mapping of interpretation domains to their latest successful interpretations.
@override Map<InterpretationDomain, Interpretation>? get mapInterpretation {
  final value = _mapInterpretation;
  if (value == null) return null;
  if (_mapInterpretation is EqualUnmodifiableMapView) return _mapInterpretation;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

/// Partial Markdown accumulated for domains whose SSE stream is active.
 final  Map<InterpretationDomain, String> _streamingContent;
/// Partial Markdown accumulated for domains whose SSE stream is active.
@override@JsonKey() Map<InterpretationDomain, String> get streamingContent {
  if (_streamingContent is EqualUnmodifiableMapView) return _streamingContent;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_streamingContent);
}


/// Create a copy of InterpretationDeepDiveState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InterpretationDeepDiveStateCopyWith<_InterpretationDeepDiveState> get copyWith => __$InterpretationDeepDiveStateCopyWithImpl<_InterpretationDeepDiveState>(this, _$identity);


@override
void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
    ..add(DiagnosticsProperty('type', 'InterpretationDeepDiveState'))
    ..add(DiagnosticsProperty('status', status))..add(DiagnosticsProperty('domain', domain))..add(DiagnosticsProperty('mapInterpretation', mapInterpretation))..add(DiagnosticsProperty('streamingContent', streamingContent));
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InterpretationDeepDiveState&&(identical(other.status, status) || other.status == status)&&(identical(other.domain, domain) || other.domain == domain)&&const DeepCollectionEquality().equals(other.mapInterpretation, _mapInterpretation)&&const DeepCollectionEquality().equals(other.streamingContent, _streamingContent));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,domain,const DeepCollectionEquality().hash(_mapInterpretation),const DeepCollectionEquality().hash(_streamingContent));
}

@override
String toString({ DiagnosticLevel minLevel = DiagnosticLevel.info }) {
    return 'InterpretationDeepDiveState(status: $status, domain: $domain, mapInterpretation: $mapInterpretation, streamingContent: $streamingContent)';
}


}

/// @nodoc
abstract mixin class _$InterpretationDeepDiveStateCopyWith<$Res> implements $InterpretationDeepDiveStateCopyWith<$Res> {
  factory _$InterpretationDeepDiveStateCopyWith(_InterpretationDeepDiveState value, $Res Function(_InterpretationDeepDiveState) _then) = __$InterpretationDeepDiveStateCopyWithImpl;
@override @useResult
$Res call({
 AppBlocStatus status, InterpretationDomain? domain, Map<InterpretationDomain, Interpretation>? mapInterpretation, Map<InterpretationDomain, String> streamingContent
});




}
/// @nodoc
class __$InterpretationDeepDiveStateCopyWithImpl<$Res>
    implements _$InterpretationDeepDiveStateCopyWith<$Res> {
  __$InterpretationDeepDiveStateCopyWithImpl(this._self, this._then);

  final _InterpretationDeepDiveState _self;
  final $Res Function(_InterpretationDeepDiveState) _then;

/// Create a copy of InterpretationDeepDiveState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? domain = freezed,Object? mapInterpretation = freezed,Object? streamingContent = null,}) {
  return _then(_InterpretationDeepDiveState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,domain: freezed == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as InterpretationDomain?,mapInterpretation: freezed == mapInterpretation ? _self._mapInterpretation : mapInterpretation // ignore: cast_nullable_to_non_nullable
as Map<InterpretationDomain, Interpretation>?,streamingContent: null == streamingContent ? _self._streamingContent : streamingContent // ignore: cast_nullable_to_non_nullable
as Map<InterpretationDomain, String>,
  ));
}


}

// dart format on
