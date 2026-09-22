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
mixin _$InterpretationDeepDiveEvent {

 InterpretationDomain get domain;
/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationDeepDiveEventCopyWith<InterpretationDeepDiveEvent> get copyWith => _$InterpretationDeepDiveEventCopyWithImpl<InterpretationDeepDiveEvent>(this as InterpretationDeepDiveEvent, _$identity);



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
String toString() {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InterpretationDeepDiveStarted value)?  started,TResult Function( InterpretationDeepDiveRefreshed value)?  refreshed,TResult Function( InterpretationDeepDiveDomainChanged value)?  domainChanged,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InterpretationDeepDiveStarted() when started != null:
return started(_that);case InterpretationDeepDiveRefreshed() when refreshed != null:
return refreshed(_that);case InterpretationDeepDiveDomainChanged() when domainChanged != null:
return domainChanged(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InterpretationDeepDiveStarted value)  started,required TResult Function( InterpretationDeepDiveRefreshed value)  refreshed,required TResult Function( InterpretationDeepDiveDomainChanged value)  domainChanged,}){
final _that = this;
switch (_that) {
case InterpretationDeepDiveStarted():
return started(_that);case InterpretationDeepDiveRefreshed():
return refreshed(_that);case InterpretationDeepDiveDomainChanged():
return domainChanged(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InterpretationDeepDiveStarted value)?  started,TResult? Function( InterpretationDeepDiveRefreshed value)?  refreshed,TResult? Function( InterpretationDeepDiveDomainChanged value)?  domainChanged,}){
final _that = this;
switch (_that) {
case InterpretationDeepDiveStarted() when started != null:
return started(_that);case InterpretationDeepDiveRefreshed() when refreshed != null:
return refreshed(_that);case InterpretationDeepDiveDomainChanged() when domainChanged != null:
return domainChanged(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( InterpretationDomain domain)?  started,TResult Function( InterpretationDomain domain)?  refreshed,TResult Function( InterpretationDomain domain)?  domainChanged,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InterpretationDeepDiveStarted() when started != null:
return started(_that.domain);case InterpretationDeepDiveRefreshed() when refreshed != null:
return refreshed(_that.domain);case InterpretationDeepDiveDomainChanged() when domainChanged != null:
return domainChanged(_that.domain);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( InterpretationDomain domain)  started,required TResult Function( InterpretationDomain domain)  refreshed,required TResult Function( InterpretationDomain domain)  domainChanged,}) {final _that = this;
switch (_that) {
case InterpretationDeepDiveStarted():
return started(_that.domain);case InterpretationDeepDiveRefreshed():
return refreshed(_that.domain);case InterpretationDeepDiveDomainChanged():
return domainChanged(_that.domain);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( InterpretationDomain domain)?  started,TResult? Function( InterpretationDomain domain)?  refreshed,TResult? Function( InterpretationDomain domain)?  domainChanged,}) {final _that = this;
switch (_that) {
case InterpretationDeepDiveStarted() when started != null:
return started(_that.domain);case InterpretationDeepDiveRefreshed() when refreshed != null:
return refreshed(_that.domain);case InterpretationDeepDiveDomainChanged() when domainChanged != null:
return domainChanged(_that.domain);case _:
  return null;

}
}

}

/// @nodoc


class InterpretationDeepDiveStarted implements InterpretationDeepDiveEvent {
  const InterpretationDeepDiveStarted({required this.domain});
  

@override final  InterpretationDomain domain;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationDeepDiveStartedCopyWith<InterpretationDeepDiveStarted> get copyWith => _$InterpretationDeepDiveStartedCopyWithImpl<InterpretationDeepDiveStarted>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationDeepDiveStarted&&(identical(other.domain, domain) || other.domain == domain));
}


@override
int get hashCode {
    return Object.hash(runtimeType,domain);
}

@override
String toString() {
    return 'InterpretationDeepDiveEvent.started(domain: $domain)';
}


}

/// @nodoc
abstract mixin class $InterpretationDeepDiveStartedCopyWith<$Res> implements $InterpretationDeepDiveEventCopyWith<$Res> {
  factory $InterpretationDeepDiveStartedCopyWith(InterpretationDeepDiveStarted value, $Res Function(InterpretationDeepDiveStarted) _then) = _$InterpretationDeepDiveStartedCopyWithImpl;
@override @useResult
$Res call({
 InterpretationDomain domain
});




}
/// @nodoc
class _$InterpretationDeepDiveStartedCopyWithImpl<$Res>
    implements $InterpretationDeepDiveStartedCopyWith<$Res> {
  _$InterpretationDeepDiveStartedCopyWithImpl(this._self, this._then);

  final InterpretationDeepDiveStarted _self;
  final $Res Function(InterpretationDeepDiveStarted) _then;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? domain = null,}) {
  return _then(InterpretationDeepDiveStarted(
domain: null == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as InterpretationDomain,
  ));
}


}

/// @nodoc


class InterpretationDeepDiveRefreshed implements InterpretationDeepDiveEvent {
  const InterpretationDeepDiveRefreshed({required this.domain});
  

@override final  InterpretationDomain domain;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationDeepDiveRefreshedCopyWith<InterpretationDeepDiveRefreshed> get copyWith => _$InterpretationDeepDiveRefreshedCopyWithImpl<InterpretationDeepDiveRefreshed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationDeepDiveRefreshed&&(identical(other.domain, domain) || other.domain == domain));
}


@override
int get hashCode {
    return Object.hash(runtimeType,domain);
}

@override
String toString() {
    return 'InterpretationDeepDiveEvent.refreshed(domain: $domain)';
}


}

/// @nodoc
abstract mixin class $InterpretationDeepDiveRefreshedCopyWith<$Res> implements $InterpretationDeepDiveEventCopyWith<$Res> {
  factory $InterpretationDeepDiveRefreshedCopyWith(InterpretationDeepDiveRefreshed value, $Res Function(InterpretationDeepDiveRefreshed) _then) = _$InterpretationDeepDiveRefreshedCopyWithImpl;
@override @useResult
$Res call({
 InterpretationDomain domain
});




}
/// @nodoc
class _$InterpretationDeepDiveRefreshedCopyWithImpl<$Res>
    implements $InterpretationDeepDiveRefreshedCopyWith<$Res> {
  _$InterpretationDeepDiveRefreshedCopyWithImpl(this._self, this._then);

  final InterpretationDeepDiveRefreshed _self;
  final $Res Function(InterpretationDeepDiveRefreshed) _then;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? domain = null,}) {
  return _then(InterpretationDeepDiveRefreshed(
domain: null == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as InterpretationDomain,
  ));
}


}

/// @nodoc


class InterpretationDeepDiveDomainChanged implements InterpretationDeepDiveEvent {
  const InterpretationDeepDiveDomainChanged({required this.domain});
  

@override final  InterpretationDomain domain;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationDeepDiveDomainChangedCopyWith<InterpretationDeepDiveDomainChanged> get copyWith => _$InterpretationDeepDiveDomainChangedCopyWithImpl<InterpretationDeepDiveDomainChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationDeepDiveDomainChanged&&(identical(other.domain, domain) || other.domain == domain));
}


@override
int get hashCode {
    return Object.hash(runtimeType,domain);
}

@override
String toString() {
    return 'InterpretationDeepDiveEvent.domainChanged(domain: $domain)';
}


}

/// @nodoc
abstract mixin class $InterpretationDeepDiveDomainChangedCopyWith<$Res> implements $InterpretationDeepDiveEventCopyWith<$Res> {
  factory $InterpretationDeepDiveDomainChangedCopyWith(InterpretationDeepDiveDomainChanged value, $Res Function(InterpretationDeepDiveDomainChanged) _then) = _$InterpretationDeepDiveDomainChangedCopyWithImpl;
@override @useResult
$Res call({
 InterpretationDomain domain
});




}
/// @nodoc
class _$InterpretationDeepDiveDomainChangedCopyWithImpl<$Res>
    implements $InterpretationDeepDiveDomainChangedCopyWith<$Res> {
  _$InterpretationDeepDiveDomainChangedCopyWithImpl(this._self, this._then);

  final InterpretationDeepDiveDomainChanged _self;
  final $Res Function(InterpretationDeepDiveDomainChanged) _then;

/// Create a copy of InterpretationDeepDiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? domain = null,}) {
  return _then(InterpretationDeepDiveDomainChanged(
domain: null == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as InterpretationDomain,
  ));
}


}

/// @nodoc
mixin _$InterpretationDeepDiveState {

/// Async state of the current interpretation request.
 AppBlocStatus get status;/// Domain currently represented by [interpretation].
 InterpretationDomain? get domain;/// Latest successful interpretation, retained during same-domain refresh.
 Interpretation? get interpretation;
/// Create a copy of InterpretationDeepDiveState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InterpretationDeepDiveStateCopyWith<InterpretationDeepDiveState> get copyWith => _$InterpretationDeepDiveStateCopyWithImpl<InterpretationDeepDiveState>(this as InterpretationDeepDiveState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as InterpretationDeepDiveState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InterpretationDeepDiveState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.domain, _this.domain) || other.domain == _this.domain)&&(identical(other.interpretation, _this.interpretation) || other.interpretation == _this.interpretation));
}


@override
int get hashCode {
  final _this = this as InterpretationDeepDiveState;
  return Object.hash(runtimeType,_this.status,_this.domain,_this.interpretation);
}

@override
String toString() {
  final _this = this as InterpretationDeepDiveState;
  return 'InterpretationDeepDiveState(status: ${_this.status}, domain: ${_this.domain}, interpretation: ${_this.interpretation})';
}


}

/// @nodoc
abstract mixin class $InterpretationDeepDiveStateCopyWith<$Res>  {
  factory $InterpretationDeepDiveStateCopyWith(InterpretationDeepDiveState value, $Res Function(InterpretationDeepDiveState) _then) = _$InterpretationDeepDiveStateCopyWithImpl;
@useResult
$Res call({
 AppBlocStatus status, InterpretationDomain? domain, Interpretation? interpretation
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
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? domain = freezed,Object? interpretation = freezed,}) {
  return _then(InterpretationDeepDiveState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,domain: freezed == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as InterpretationDomain?,interpretation: freezed == interpretation ? _self.interpretation : interpretation // ignore: cast_nullable_to_non_nullable
as Interpretation?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppBlocStatus status,  InterpretationDomain? domain,  Interpretation? interpretation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InterpretationDeepDiveState() when $default != null:
return $default(_that.status,_that.domain,_that.interpretation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppBlocStatus status,  InterpretationDomain? domain,  Interpretation? interpretation)  $default,) {final _that = this;
switch (_that) {
case _InterpretationDeepDiveState():
return $default(_that.status,_that.domain,_that.interpretation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppBlocStatus status,  InterpretationDomain? domain,  Interpretation? interpretation)?  $default,) {final _that = this;
switch (_that) {
case _InterpretationDeepDiveState() when $default != null:
return $default(_that.status,_that.domain,_that.interpretation);case _:
  return null;

}
}

}

/// @nodoc


class _InterpretationDeepDiveState implements InterpretationDeepDiveState {
  const _InterpretationDeepDiveState({this.status = AppBlocStatus.initial, this.domain, this.interpretation});
  

/// Async state of the current interpretation request.
@override@JsonKey() final  AppBlocStatus status;
/// Domain currently represented by [interpretation].
@override final  InterpretationDomain? domain;
/// Latest successful interpretation, retained during same-domain refresh.
@override final  Interpretation? interpretation;

/// Create a copy of InterpretationDeepDiveState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InterpretationDeepDiveStateCopyWith<_InterpretationDeepDiveState> get copyWith => __$InterpretationDeepDiveStateCopyWithImpl<_InterpretationDeepDiveState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InterpretationDeepDiveState&&(identical(other.status, status) || other.status == status)&&(identical(other.domain, domain) || other.domain == domain)&&(identical(other.interpretation, interpretation) || other.interpretation == interpretation));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,domain,interpretation);
}

@override
String toString() {
    return 'InterpretationDeepDiveState(status: $status, domain: $domain, interpretation: $interpretation)';
}


}

/// @nodoc
abstract mixin class _$InterpretationDeepDiveStateCopyWith<$Res> implements $InterpretationDeepDiveStateCopyWith<$Res> {
  factory _$InterpretationDeepDiveStateCopyWith(_InterpretationDeepDiveState value, $Res Function(_InterpretationDeepDiveState) _then) = __$InterpretationDeepDiveStateCopyWithImpl;
@override @useResult
$Res call({
 AppBlocStatus status, InterpretationDomain? domain, Interpretation? interpretation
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
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? domain = freezed,Object? interpretation = freezed,}) {
  return _then(_InterpretationDeepDiveState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,domain: freezed == domain ? _self.domain : domain // ignore: cast_nullable_to_non_nullable
as InterpretationDomain?,interpretation: freezed == interpretation ? _self.interpretation : interpretation // ignore: cast_nullable_to_non_nullable
as Interpretation?,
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
