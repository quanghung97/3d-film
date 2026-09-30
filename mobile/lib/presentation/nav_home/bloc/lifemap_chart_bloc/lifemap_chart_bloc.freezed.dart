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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LifeMapChartStarted value)?  started,TResult Function( LifeMapChartRefreshed value)?  refreshed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LifeMapChartStarted() when started != null:
return started(_that);case LifeMapChartRefreshed() when refreshed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LifeMapChartStarted value)  started,required TResult Function( LifeMapChartRefreshed value)  refreshed,}){
final _that = this;
switch (_that) {
case LifeMapChartStarted():
return started(_that);case LifeMapChartRefreshed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LifeMapChartStarted value)?  started,TResult? Function( LifeMapChartRefreshed value)?  refreshed,}){
final _that = this;
switch (_that) {
case LifeMapChartStarted() when started != null:
return started(_that);case LifeMapChartRefreshed() when refreshed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  refreshed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LifeMapChartStarted() when started != null:
return started();case LifeMapChartRefreshed() when refreshed != null:
return refreshed();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  refreshed,}) {final _that = this;
switch (_that) {
case LifeMapChartStarted():
return started();case LifeMapChartRefreshed():
return refreshed();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  refreshed,}) {final _that = this;
switch (_that) {
case LifeMapChartStarted() when started != null:
return started();case LifeMapChartRefreshed() when refreshed != null:
return refreshed();case _:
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
mixin _$LifeMapChartState {

 AppBlocStatus get status; PartnerChartResult? get chart;
/// Create a copy of LifeMapChartState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LifeMapChartStateCopyWith<LifeMapChartState> get copyWith => _$LifeMapChartStateCopyWithImpl<LifeMapChartState>(this as LifeMapChartState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LifeMapChartState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LifeMapChartState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.chart, _this.chart) || other.chart == _this.chart));
}


@override
int get hashCode {
  final _this = this as LifeMapChartState;
  return Object.hash(runtimeType,_this.status,_this.chart);
}

@override
String toString() {
  final _this = this as LifeMapChartState;
  return 'LifeMapChartState(status: ${_this.status}, chart: ${_this.chart})';
}


}

/// @nodoc
abstract mixin class $LifeMapChartStateCopyWith<$Res>  {
  factory $LifeMapChartStateCopyWith(LifeMapChartState value, $Res Function(LifeMapChartState) _then) = _$LifeMapChartStateCopyWithImpl;
@useResult
$Res call({
 AppBlocStatus status, PartnerChartResult? chart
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
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? chart = freezed,}) {
  return _then(LifeMapChartState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,chart: freezed == chart ? _self.chart : chart // ignore: cast_nullable_to_non_nullable
as PartnerChartResult?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppBlocStatus status,  PartnerChartResult? chart)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LifeMapChartState() when $default != null:
return $default(_that.status,_that.chart);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppBlocStatus status,  PartnerChartResult? chart)  $default,) {final _that = this;
switch (_that) {
case _LifeMapChartState():
return $default(_that.status,_that.chart);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppBlocStatus status,  PartnerChartResult? chart)?  $default,) {final _that = this;
switch (_that) {
case _LifeMapChartState() when $default != null:
return $default(_that.status,_that.chart);case _:
  return null;

}
}

}

/// @nodoc


class _LifeMapChartState implements LifeMapChartState {
  const _LifeMapChartState({this.status = AppBlocStatus.initial, this.chart});
  

@override@JsonKey() final  AppBlocStatus status;
@override final  PartnerChartResult? chart;

/// Create a copy of LifeMapChartState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LifeMapChartStateCopyWith<_LifeMapChartState> get copyWith => __$LifeMapChartStateCopyWithImpl<_LifeMapChartState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LifeMapChartState&&(identical(other.status, status) || other.status == status)&&(identical(other.chart, chart) || other.chart == chart));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,chart);
}

@override
String toString() {
    return 'LifeMapChartState(status: $status, chart: $chart)';
}


}

/// @nodoc
abstract mixin class _$LifeMapChartStateCopyWith<$Res> implements $LifeMapChartStateCopyWith<$Res> {
  factory _$LifeMapChartStateCopyWith(_LifeMapChartState value, $Res Function(_LifeMapChartState) _then) = __$LifeMapChartStateCopyWithImpl;
@override @useResult
$Res call({
 AppBlocStatus status, PartnerChartResult? chart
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
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? chart = freezed,}) {
  return _then(_LifeMapChartState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,chart: freezed == chart ? _self.chart : chart // ignore: cast_nullable_to_non_nullable
as PartnerChartResult?,
  ));
}


}

// dart format on
