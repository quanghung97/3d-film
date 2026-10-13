// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lifemap_chart_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LifeMapChartEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeMapChartEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LifeMapChartEvent()';
}


}

/// @nodoc
class $LifeMapChartEventCopyWith<$Res>  {
$LifeMapChartEventCopyWith(LifeMapChartEvent _, $Res Function(LifeMapChartEvent) __);
}


/// Adds pattern-matching-related methods to [LifeMapChartEvent].
extension LifeMapChartEventPatterns on LifeMapChartEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LifeMapChartStarted value)?  started,TResult Function( LifeMapChartRefreshed value)?  refreshed,TResult Function( LifeMapMinorPeriodsRequested value)?  minorPeriodsRequested,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LifeMapChartStarted() when started != null:
return started(_that);case LifeMapChartRefreshed() when refreshed != null:
return refreshed(_that);case LifeMapMinorPeriodsRequested() when minorPeriodsRequested != null:
return minorPeriodsRequested(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LifeMapChartStarted value)  started,required TResult Function( LifeMapChartRefreshed value)  refreshed,required TResult Function( LifeMapMinorPeriodsRequested value)  minorPeriodsRequested,}){
final _that = this;
switch (_that) {
case LifeMapChartStarted():
return started(_that);case LifeMapChartRefreshed():
return refreshed(_that);case LifeMapMinorPeriodsRequested():
return minorPeriodsRequested(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LifeMapChartStarted value)?  started,TResult? Function( LifeMapChartRefreshed value)?  refreshed,TResult? Function( LifeMapMinorPeriodsRequested value)?  minorPeriodsRequested,}){
final _that = this;
switch (_that) {
case LifeMapChartStarted() when started != null:
return started(_that);case LifeMapChartRefreshed() when refreshed != null:
return refreshed(_that);case LifeMapMinorPeriodsRequested() when minorPeriodsRequested != null:
return minorPeriodsRequested(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  refreshed,TResult Function( ChartLifePeriod parent,  AstrologyMode mode,  bool force)?  minorPeriodsRequested,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LifeMapChartStarted() when started != null:
return started();case LifeMapChartRefreshed() when refreshed != null:
return refreshed();case LifeMapMinorPeriodsRequested() when minorPeriodsRequested != null:
return minorPeriodsRequested(_that.parent,_that.mode,_that.force);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  refreshed,required TResult Function( ChartLifePeriod parent,  AstrologyMode mode,  bool force)  minorPeriodsRequested,}) {final _that = this;
switch (_that) {
case LifeMapChartStarted():
return started();case LifeMapChartRefreshed():
return refreshed();case LifeMapMinorPeriodsRequested():
return minorPeriodsRequested(_that.parent,_that.mode,_that.force);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  refreshed,TResult? Function( ChartLifePeriod parent,  AstrologyMode mode,  bool force)?  minorPeriodsRequested,}) {final _that = this;
switch (_that) {
case LifeMapChartStarted() when started != null:
return started();case LifeMapChartRefreshed() when refreshed != null:
return refreshed();case LifeMapMinorPeriodsRequested() when minorPeriodsRequested != null:
return minorPeriodsRequested(_that.parent,_that.mode,_that.force);case _:
  return null;

}
}

}

/// @nodoc


class LifeMapChartStarted implements LifeMapChartEvent {
  const LifeMapChartStarted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeMapChartStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LifeMapChartEvent.started()';
}


}




/// @nodoc


class LifeMapChartRefreshed implements LifeMapChartEvent {
  const LifeMapChartRefreshed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeMapChartRefreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LifeMapChartEvent.refreshed()';
}


}




/// @nodoc


class LifeMapMinorPeriodsRequested implements LifeMapChartEvent {
  const LifeMapMinorPeriodsRequested({required this.parent, required this.mode, this.force = false});
  

 final  ChartLifePeriod parent;
 final  AstrologyMode mode;
@JsonKey() final  bool force;

/// Create a copy of LifeMapChartEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LifeMapMinorPeriodsRequestedCopyWith<LifeMapMinorPeriodsRequested> get copyWith => _$LifeMapMinorPeriodsRequestedCopyWithImpl<LifeMapMinorPeriodsRequested>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeMapMinorPeriodsRequested&&(identical(other.parent, parent) || other.parent == parent)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.force, force) || other.force == force));
}


@override
int get hashCode {
    return Object.hash(runtimeType,parent,mode,force);
}

@override
String toString() {
    return 'LifeMapChartEvent.minorPeriodsRequested(parent: $parent, mode: $mode, force: $force)';
}


}

/// @nodoc
abstract mixin class $LifeMapMinorPeriodsRequestedCopyWith<$Res> implements $LifeMapChartEventCopyWith<$Res> {
  factory $LifeMapMinorPeriodsRequestedCopyWith(LifeMapMinorPeriodsRequested value, $Res Function(LifeMapMinorPeriodsRequested) _then) = _$LifeMapMinorPeriodsRequestedCopyWithImpl;
@useResult
$Res call({
 ChartLifePeriod parent, AstrologyMode mode, bool force
});




}
/// @nodoc
class _$LifeMapMinorPeriodsRequestedCopyWithImpl<$Res>
    implements $LifeMapMinorPeriodsRequestedCopyWith<$Res> {
  _$LifeMapMinorPeriodsRequestedCopyWithImpl(this._self, this._then);

  final LifeMapMinorPeriodsRequested _self;
  final $Res Function(LifeMapMinorPeriodsRequested) _then;

/// Create a copy of LifeMapChartEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? parent = null,Object? mode = null,Object? force = null,}) {
  return _then(LifeMapMinorPeriodsRequested(
parent: null == parent ? _self.parent : parent // ignore: cast_nullable_to_non_nullable
as ChartLifePeriod,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,force: null == force ? _self.force : force // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$LifeMapChartState {

 AppBlocStatus get status; PartnerChartResult? get chart; Map<String, List<ChartLifePeriod>> get minorPeriods; Map<String, AppBlocStatus> get minorStatuses;
/// Create a copy of LifeMapChartState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LifeMapChartStateCopyWith<LifeMapChartState> get copyWith => _$LifeMapChartStateCopyWithImpl<LifeMapChartState>(this as LifeMapChartState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LifeMapChartState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeMapChartState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.chart, _this.chart) || other.chart == _this.chart)&&const DeepCollectionEquality().equals(other.minorPeriods, _this.minorPeriods)&&const DeepCollectionEquality().equals(other.minorStatuses, _this.minorStatuses));
}


@override
int get hashCode {
  final _this = this as LifeMapChartState;
  return Object.hash(runtimeType,_this.status,_this.chart,const DeepCollectionEquality().hash(_this.minorPeriods),const DeepCollectionEquality().hash(_this.minorStatuses));
}

@override
String toString() {
  final _this = this as LifeMapChartState;
  return 'LifeMapChartState(status: ${_this.status}, chart: ${_this.chart}, minorPeriods: ${_this.minorPeriods}, minorStatuses: ${_this.minorStatuses})';
}


}

/// @nodoc
abstract mixin class $LifeMapChartStateCopyWith<$Res>  {
  factory $LifeMapChartStateCopyWith(LifeMapChartState value, $Res Function(LifeMapChartState) _then) = _$LifeMapChartStateCopyWithImpl;
@useResult
$Res call({
 AppBlocStatus status, PartnerChartResult? chart, Map<String, List<ChartLifePeriod>> minorPeriods, Map<String, AppBlocStatus> minorStatuses
});




}
/// @nodoc
class _$LifeMapChartStateCopyWithImpl<$Res>
    implements $LifeMapChartStateCopyWith<$Res> {
  _$LifeMapChartStateCopyWithImpl(this._self, this._then);

  final LifeMapChartState _self;
  final $Res Function(LifeMapChartState) _then;

/// Create a copy of LifeMapChartState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? chart = freezed,Object? minorPeriods = null,Object? minorStatuses = null,}) {
  return _then(LifeMapChartState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,chart: freezed == chart ? _self.chart : chart // ignore: cast_nullable_to_non_nullable
as PartnerChartResult?,minorPeriods: null == minorPeriods ? _self.minorPeriods : minorPeriods // ignore: cast_nullable_to_non_nullable
as Map<String, List<ChartLifePeriod>>,minorStatuses: null == minorStatuses ? _self.minorStatuses : minorStatuses // ignore: cast_nullable_to_non_nullable
as Map<String, AppBlocStatus>,
  ));
}

}


/// Adds pattern-matching-related methods to [LifeMapChartState].
extension LifeMapChartStatePatterns on LifeMapChartState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LifeMapChartState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LifeMapChartState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LifeMapChartState value)  $default,){
final _that = this;
switch (_that) {
case _LifeMapChartState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LifeMapChartState value)?  $default,){
final _that = this;
switch (_that) {
case _LifeMapChartState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppBlocStatus status,  PartnerChartResult? chart,  Map<String, List<ChartLifePeriod>> minorPeriods,  Map<String, AppBlocStatus> minorStatuses)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LifeMapChartState() when $default != null:
return $default(_that.status,_that.chart,_that.minorPeriods,_that.minorStatuses);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppBlocStatus status,  PartnerChartResult? chart,  Map<String, List<ChartLifePeriod>> minorPeriods,  Map<String, AppBlocStatus> minorStatuses)  $default,) {final _that = this;
switch (_that) {
case _LifeMapChartState():
return $default(_that.status,_that.chart,_that.minorPeriods,_that.minorStatuses);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppBlocStatus status,  PartnerChartResult? chart,  Map<String, List<ChartLifePeriod>> minorPeriods,  Map<String, AppBlocStatus> minorStatuses)?  $default,) {final _that = this;
switch (_that) {
case _LifeMapChartState() when $default != null:
return $default(_that.status,_that.chart,_that.minorPeriods,_that.minorStatuses);case _:
  return null;

}
}

}

/// @nodoc


class _LifeMapChartState implements LifeMapChartState {
  const _LifeMapChartState({this.status = AppBlocStatus.initial, this.chart,  Map<String, List<ChartLifePeriod>> minorPeriods = const <String, List<ChartLifePeriod>>{},  Map<String, AppBlocStatus> minorStatuses = const <String, AppBlocStatus>{}}): _minorPeriods = minorPeriods,_minorStatuses = minorStatuses;
  

@override@JsonKey() final  AppBlocStatus status;
@override final  PartnerChartResult? chart;
 final  Map<String, List<ChartLifePeriod>> _minorPeriods;
@override@JsonKey() Map<String, List<ChartLifePeriod>> get minorPeriods {
  if (_minorPeriods is EqualUnmodifiableMapView) return _minorPeriods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_minorPeriods);
}

 final  Map<String, AppBlocStatus> _minorStatuses;
@override@JsonKey() Map<String, AppBlocStatus> get minorStatuses {
  if (_minorStatuses is EqualUnmodifiableMapView) return _minorStatuses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_minorStatuses);
}


/// Create a copy of LifeMapChartState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LifeMapChartStateCopyWith<_LifeMapChartState> get copyWith => __$LifeMapChartStateCopyWithImpl<_LifeMapChartState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LifeMapChartState&&(identical(other.status, status) || other.status == status)&&(identical(other.chart, chart) || other.chart == chart)&&const DeepCollectionEquality().equals(other.minorPeriods, _minorPeriods)&&const DeepCollectionEquality().equals(other.minorStatuses, _minorStatuses));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,chart,const DeepCollectionEquality().hash(_minorPeriods),const DeepCollectionEquality().hash(_minorStatuses));
}

@override
String toString() {
    return 'LifeMapChartState(status: $status, chart: $chart, minorPeriods: $minorPeriods, minorStatuses: $minorStatuses)';
}


}

/// @nodoc
abstract mixin class _$LifeMapChartStateCopyWith<$Res> implements $LifeMapChartStateCopyWith<$Res> {
  factory _$LifeMapChartStateCopyWith(_LifeMapChartState value, $Res Function(_LifeMapChartState) _then) = __$LifeMapChartStateCopyWithImpl;
@override @useResult
$Res call({
 AppBlocStatus status, PartnerChartResult? chart, Map<String, List<ChartLifePeriod>> minorPeriods, Map<String, AppBlocStatus> minorStatuses
});




}
/// @nodoc
class __$LifeMapChartStateCopyWithImpl<$Res>
    implements _$LifeMapChartStateCopyWith<$Res> {
  __$LifeMapChartStateCopyWithImpl(this._self, this._then);

  final _LifeMapChartState _self;
  final $Res Function(_LifeMapChartState) _then;

/// Create a copy of LifeMapChartState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? chart = freezed,Object? minorPeriods = null,Object? minorStatuses = null,}) {
  return _then(_LifeMapChartState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,chart: freezed == chart ? _self.chart : chart // ignore: cast_nullable_to_non_nullable
as PartnerChartResult?,minorPeriods: null == minorPeriods ? _self._minorPeriods : minorPeriods // ignore: cast_nullable_to_non_nullable
as Map<String, List<ChartLifePeriod>>,minorStatuses: null == minorStatuses ? _self._minorStatuses : minorStatuses // ignore: cast_nullable_to_non_nullable
as Map<String, AppBlocStatus>,
  ));
}


}

// dart format on
