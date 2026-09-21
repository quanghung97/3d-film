// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transit_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransitEvent {

/// Stable identifier for this event, used to address its row.
 String get id;/// The transiting planet, e.g. `"Moon"`.
 String get planet;/// What the planet did.
 TransitEventType get type;/// The sign the planet occupies after the event, e.g. `"Scorpio"`.
 String get sign;/// The nakshatra the planet occupies after the event, e.g. `"Rohini"`.
 String get nakshatra;/// When the event's window opens, device-local.
 DateTime get from;/// When the event's window closes, device-local. The row reports the
/// time left as the span between now and this.
 DateTime get to;
/// Create a copy of TransitEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitEventCopyWith<TransitEvent> get copyWith => _$TransitEventCopyWithImpl<TransitEvent>(this as TransitEvent, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.type, type) || other.type == type)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.nakshatra, nakshatra) || other.nakshatra == nakshatra)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to));
}


@override
int get hashCode => Object.hash(runtimeType,id,planet,type,sign,nakshatra,from,to);

@override
String toString() {
  return 'TransitEvent(id: $id, planet: $planet, type: $type, sign: $sign, nakshatra: $nakshatra, from: $from, to: $to)';
}


}

/// @nodoc
abstract mixin class $TransitEventCopyWith<$Res>  {
  factory $TransitEventCopyWith(TransitEvent value, $Res Function(TransitEvent) _then) = _$TransitEventCopyWithImpl;
@useResult
$Res call({
 String id, String planet, TransitEventType type, String sign, String nakshatra, DateTime from, DateTime to
});




}
/// @nodoc
class _$TransitEventCopyWithImpl<$Res>
    implements $TransitEventCopyWith<$Res> {
  _$TransitEventCopyWithImpl(this._self, this._then);

  final TransitEvent _self;
  final $Res Function(TransitEvent) _then;

/// Create a copy of TransitEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? planet = null,Object? type = null,Object? sign = null,Object? nakshatra = null,Object? from = null,Object? to = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransitEventType,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as String,nakshatra: null == nakshatra ? _self.nakshatra : nakshatra // ignore: cast_nullable_to_non_nullable
as String,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as DateTime,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [TransitEvent].
extension TransitEventPatterns on TransitEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransitEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransitEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransitEvent value)  $default,){
final _that = this;
switch (_that) {
case _TransitEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransitEvent value)?  $default,){
final _that = this;
switch (_that) {
case _TransitEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String planet,  TransitEventType type,  String sign,  String nakshatra,  DateTime from,  DateTime to)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransitEvent() when $default != null:
return $default(_that.id,_that.planet,_that.type,_that.sign,_that.nakshatra,_that.from,_that.to);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String planet,  TransitEventType type,  String sign,  String nakshatra,  DateTime from,  DateTime to)  $default,) {final _that = this;
switch (_that) {
case _TransitEvent():
return $default(_that.id,_that.planet,_that.type,_that.sign,_that.nakshatra,_that.from,_that.to);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String planet,  TransitEventType type,  String sign,  String nakshatra,  DateTime from,  DateTime to)?  $default,) {final _that = this;
switch (_that) {
case _TransitEvent() when $default != null:
return $default(_that.id,_that.planet,_that.type,_that.sign,_that.nakshatra,_that.from,_that.to);case _:
  return null;

}
}

}

/// @nodoc


class _TransitEvent implements TransitEvent {
  const _TransitEvent({required this.id, required this.planet, required this.type, required this.sign, required this.nakshatra, required this.from, required this.to});
  

/// Stable identifier for this event, used to address its row.
@override final  String id;
/// The transiting planet, e.g. `"Moon"`.
@override final  String planet;
/// What the planet did.
@override final  TransitEventType type;
/// The sign the planet occupies after the event, e.g. `"Scorpio"`.
@override final  String sign;
/// The nakshatra the planet occupies after the event, e.g. `"Rohini"`.
@override final  String nakshatra;
/// When the event's window opens, device-local.
@override final  DateTime from;
/// When the event's window closes, device-local. The row reports the
/// time left as the span between now and this.
@override final  DateTime to;

/// Create a copy of TransitEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransitEventCopyWith<_TransitEvent> get copyWith => __$TransitEventCopyWithImpl<_TransitEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.type, type) || other.type == type)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.nakshatra, nakshatra) || other.nakshatra == nakshatra)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to));
}


@override
int get hashCode => Object.hash(runtimeType,id,planet,type,sign,nakshatra,from,to);

@override
String toString() {
  return 'TransitEvent(id: $id, planet: $planet, type: $type, sign: $sign, nakshatra: $nakshatra, from: $from, to: $to)';
}


}

/// @nodoc
abstract mixin class _$TransitEventCopyWith<$Res> implements $TransitEventCopyWith<$Res> {
  factory _$TransitEventCopyWith(_TransitEvent value, $Res Function(_TransitEvent) _then) = __$TransitEventCopyWithImpl;
@override @useResult
$Res call({
 String id, String planet, TransitEventType type, String sign, String nakshatra, DateTime from, DateTime to
});




}
/// @nodoc
class __$TransitEventCopyWithImpl<$Res>
    implements _$TransitEventCopyWith<$Res> {
  __$TransitEventCopyWithImpl(this._self, this._then);

  final _TransitEvent _self;
  final $Res Function(_TransitEvent) _then;

/// Create a copy of TransitEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? planet = null,Object? type = null,Object? sign = null,Object? nakshatra = null,Object? from = null,Object? to = null,}) {
  return _then(_TransitEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransitEventType,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as String,nakshatra: null == nakshatra ? _self.nakshatra : nakshatra // ignore: cast_nullable_to_non_nullable
as String,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as DateTime,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
