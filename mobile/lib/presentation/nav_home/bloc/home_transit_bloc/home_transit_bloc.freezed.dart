// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_transit_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HomeTransitEvent {

 AstrologyMode get mode;
/// Create a copy of HomeTransitEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeTransitEventCopyWith<HomeTransitEvent> get copyWith => _$HomeTransitEventCopyWithImpl<HomeTransitEvent>(this as HomeTransitEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HomeTransitEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeTransitEvent&&(identical(other.mode, _this.mode) || other.mode == _this.mode));
}


@override
int get hashCode {
  final _this = this as HomeTransitEvent;
  return Object.hash(runtimeType,_this.mode);
}

@override
String toString() {
  final _this = this as HomeTransitEvent;
  return 'HomeTransitEvent(mode: ${_this.mode})';
}


}

/// @nodoc
abstract mixin class $HomeTransitEventCopyWith<$Res>  {
  factory $HomeTransitEventCopyWith(HomeTransitEvent value, $Res Function(HomeTransitEvent) _then) = _$HomeTransitEventCopyWithImpl;
@useResult
$Res call({
 AstrologyMode mode
});




}
/// @nodoc
class _$HomeTransitEventCopyWithImpl<$Res>
    implements $HomeTransitEventCopyWith<$Res> {
  _$HomeTransitEventCopyWithImpl(this._self, this._then);

  final HomeTransitEvent _self;
  final $Res Function(HomeTransitEvent) _then;

/// Create a copy of HomeTransitEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,}) {
  return _then(_self.copyWith(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,
  ));
}

}


/// Adds pattern-matching-related methods to [HomeTransitEvent].
extension HomeTransitEventPatterns on HomeTransitEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( HomeTransitStarted value)?  started,TResult Function( HomeTransitRefreshed value)?  refreshed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case HomeTransitStarted() when started != null:
return started(_that);case HomeTransitRefreshed() when refreshed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( HomeTransitStarted value)  started,required TResult Function( HomeTransitRefreshed value)  refreshed,}){
final _that = this;
switch (_that) {
case HomeTransitStarted():
return started(_that);case HomeTransitRefreshed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( HomeTransitStarted value)?  started,TResult? Function( HomeTransitRefreshed value)?  refreshed,}){
final _that = this;
switch (_that) {
case HomeTransitStarted() when started != null:
return started(_that);case HomeTransitRefreshed() when refreshed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( AstrologyMode mode)?  started,TResult Function( AstrologyMode mode)?  refreshed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case HomeTransitStarted() when started != null:
return started(_that.mode);case HomeTransitRefreshed() when refreshed != null:
return refreshed(_that.mode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( AstrologyMode mode)  started,required TResult Function( AstrologyMode mode)  refreshed,}) {final _that = this;
switch (_that) {
case HomeTransitStarted():
return started(_that.mode);case HomeTransitRefreshed():
return refreshed(_that.mode);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( AstrologyMode mode)?  started,TResult? Function( AstrologyMode mode)?  refreshed,}) {final _that = this;
switch (_that) {
case HomeTransitStarted() when started != null:
return started(_that.mode);case HomeTransitRefreshed() when refreshed != null:
return refreshed(_that.mode);case _:
  return null;

}
}

}

/// @nodoc


class HomeTransitStarted implements HomeTransitEvent {
  const HomeTransitStarted(this.mode);
  

@override final  AstrologyMode mode;

/// Create a copy of HomeTransitEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeTransitStartedCopyWith<HomeTransitStarted> get copyWith => _$HomeTransitStartedCopyWithImpl<HomeTransitStarted>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeTransitStarted&&(identical(other.mode, mode) || other.mode == mode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode);
}

@override
String toString() {
    return 'HomeTransitEvent.started(mode: $mode)';
}


}

/// @nodoc
abstract mixin class $HomeTransitStartedCopyWith<$Res> implements $HomeTransitEventCopyWith<$Res> {
  factory $HomeTransitStartedCopyWith(HomeTransitStarted value, $Res Function(HomeTransitStarted) _then) = _$HomeTransitStartedCopyWithImpl;
@override @useResult
$Res call({
 AstrologyMode mode
});




}
/// @nodoc
class _$HomeTransitStartedCopyWithImpl<$Res>
    implements $HomeTransitStartedCopyWith<$Res> {
  _$HomeTransitStartedCopyWithImpl(this._self, this._then);

  final HomeTransitStarted _self;
  final $Res Function(HomeTransitStarted) _then;

/// Create a copy of HomeTransitEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,}) {
  return _then(HomeTransitStarted(
null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,
  ));
}


}

/// @nodoc


class HomeTransitRefreshed implements HomeTransitEvent {
  const HomeTransitRefreshed(this.mode);
  

@override final  AstrologyMode mode;

/// Create a copy of HomeTransitEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeTransitRefreshedCopyWith<HomeTransitRefreshed> get copyWith => _$HomeTransitRefreshedCopyWithImpl<HomeTransitRefreshed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeTransitRefreshed&&(identical(other.mode, mode) || other.mode == mode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode);
}

@override
String toString() {
    return 'HomeTransitEvent.refreshed(mode: $mode)';
}


}

/// @nodoc
abstract mixin class $HomeTransitRefreshedCopyWith<$Res> implements $HomeTransitEventCopyWith<$Res> {
  factory $HomeTransitRefreshedCopyWith(HomeTransitRefreshed value, $Res Function(HomeTransitRefreshed) _then) = _$HomeTransitRefreshedCopyWithImpl;
@override @useResult
$Res call({
 AstrologyMode mode
});




}
/// @nodoc
class _$HomeTransitRefreshedCopyWithImpl<$Res>
    implements $HomeTransitRefreshedCopyWith<$Res> {
  _$HomeTransitRefreshedCopyWithImpl(this._self, this._then);

  final HomeTransitRefreshed _self;
  final $Res Function(HomeTransitRefreshed) _then;

/// Create a copy of HomeTransitEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,}) {
  return _then(HomeTransitRefreshed(
null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,
  ));
}


}

/// @nodoc
mixin _$HomeTransitState {

/// The one round-trip this bloc owns: reading the transit feed.
 AppBlocStatus get status;/// The event rows to render, already capped at what the overview shows.
/// Empty while loading, on a failure, and on a legitimately empty feed —
/// [status] is what distinguishes those.
 List<TransitEvent> get events;/// The aspect rows to render, capped independently of [events] so one
/// busy kind cannot crowd the other out of the section.
 List<TransitAspect> get aspects;
/// Create a copy of HomeTransitState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeTransitStateCopyWith<HomeTransitState> get copyWith => _$HomeTransitStateCopyWithImpl<HomeTransitState>(this as HomeTransitState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HomeTransitState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeTransitState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.events, _this.events)&&const DeepCollectionEquality().equals(other.aspects, _this.aspects));
}


@override
int get hashCode {
  final _this = this as HomeTransitState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.events),const DeepCollectionEquality().hash(_this.aspects));
}

@override
String toString() {
  final _this = this as HomeTransitState;
  return 'HomeTransitState(status: ${_this.status}, events: ${_this.events}, aspects: ${_this.aspects})';
}


}

/// @nodoc
abstract mixin class $HomeTransitStateCopyWith<$Res>  {
  factory $HomeTransitStateCopyWith(HomeTransitState value, $Res Function(HomeTransitState) _then) = _$HomeTransitStateCopyWithImpl;
@useResult
$Res call({
 AppBlocStatus status, List<TransitEvent> events, List<TransitAspect> aspects
});




}
/// @nodoc
class _$HomeTransitStateCopyWithImpl<$Res>
    implements $HomeTransitStateCopyWith<$Res> {
  _$HomeTransitStateCopyWithImpl(this._self, this._then);

  final HomeTransitState _self;
  final $Res Function(HomeTransitState) _then;

/// Create a copy of HomeTransitState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? events = null,Object? aspects = null,}) {
  return _then(HomeTransitState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<TransitEvent>,aspects: null == aspects ? _self.aspects : aspects // ignore: cast_nullable_to_non_nullable
as List<TransitAspect>,
  ));
}

}


/// Adds pattern-matching-related methods to [HomeTransitState].
extension HomeTransitStatePatterns on HomeTransitState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeTransitState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeTransitState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeTransitState value)  $default,){
final _that = this;
switch (_that) {
case _HomeTransitState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeTransitState value)?  $default,){
final _that = this;
switch (_that) {
case _HomeTransitState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppBlocStatus status,  List<TransitEvent> events,  List<TransitAspect> aspects)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeTransitState() when $default != null:
return $default(_that.status,_that.events,_that.aspects);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppBlocStatus status,  List<TransitEvent> events,  List<TransitAspect> aspects)  $default,) {final _that = this;
switch (_that) {
case _HomeTransitState():
return $default(_that.status,_that.events,_that.aspects);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppBlocStatus status,  List<TransitEvent> events,  List<TransitAspect> aspects)?  $default,) {final _that = this;
switch (_that) {
case _HomeTransitState() when $default != null:
return $default(_that.status,_that.events,_that.aspects);case _:
  return null;

}
}

}

/// @nodoc


class _HomeTransitState implements HomeTransitState {
  const _HomeTransitState({this.status = AppBlocStatus.initial,  List<TransitEvent> events = const <TransitEvent>[],  List<TransitAspect> aspects = const <TransitAspect>[]}): _events = events,_aspects = aspects;
  

/// The one round-trip this bloc owns: reading the transit feed.
@override@JsonKey() final  AppBlocStatus status;
/// The event rows to render, already capped at what the overview shows.
/// Empty while loading, on a failure, and on a legitimately empty feed —
/// [status] is what distinguishes those.
 final  List<TransitEvent> _events;
/// The event rows to render, already capped at what the overview shows.
/// Empty while loading, on a failure, and on a legitimately empty feed —
/// [status] is what distinguishes those.
@override@JsonKey() List<TransitEvent> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}

/// The aspect rows to render, capped independently of [events] so one
/// busy kind cannot crowd the other out of the section.
 final  List<TransitAspect> _aspects;
/// The aspect rows to render, capped independently of [events] so one
/// busy kind cannot crowd the other out of the section.
@override@JsonKey() List<TransitAspect> get aspects {
  if (_aspects is EqualUnmodifiableListView) return _aspects;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_aspects);
}


/// Create a copy of HomeTransitState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeTransitStateCopyWith<_HomeTransitState> get copyWith => __$HomeTransitStateCopyWithImpl<_HomeTransitState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeTransitState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.events, _events)&&const DeepCollectionEquality().equals(other.aspects, _aspects));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_events),const DeepCollectionEquality().hash(_aspects));
}

@override
String toString() {
    return 'HomeTransitState(status: $status, events: $events, aspects: $aspects)';
}


}

/// @nodoc
abstract mixin class _$HomeTransitStateCopyWith<$Res> implements $HomeTransitStateCopyWith<$Res> {
  factory _$HomeTransitStateCopyWith(_HomeTransitState value, $Res Function(_HomeTransitState) _then) = __$HomeTransitStateCopyWithImpl;
@override @useResult
$Res call({
 AppBlocStatus status, List<TransitEvent> events, List<TransitAspect> aspects
});




}
/// @nodoc
class __$HomeTransitStateCopyWithImpl<$Res>
    implements _$HomeTransitStateCopyWith<$Res> {
  __$HomeTransitStateCopyWithImpl(this._self, this._then);

  final _HomeTransitState _self;
  final $Res Function(_HomeTransitState) _then;

/// Create a copy of HomeTransitState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? events = null,Object? aspects = null,}) {
  return _then(_HomeTransitState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<TransitEvent>,aspects: null == aspects ? _self._aspects : aspects // ignore: cast_nullable_to_non_nullable
as List<TransitAspect>,
  ));
}


}

// dart format on
