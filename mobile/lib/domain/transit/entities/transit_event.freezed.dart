// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transit_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransitEvent {

/// Stable identifier for this event, used to address its row.
 String get id;/// The transiting planet. Typed so the row renders a localized name
/// rather than the engine's English wire spelling.
 AstrologyPlanet get planet;/// What the planet did.
 TransitEventType get type;/// The sign the planet occupies after the event.
 ZodiacSign get sign;/// The nakshatra the planet occupies after the event, e.g. `"Rohini"`.
 String get nakshatra;/// When the event occurs, converted from the wire's UTC timestamp to the
/// device-local time used for display.
 DateTime get occursAt;
/// Create a copy of TransitEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitEventCopyWith<TransitEvent> get copyWith => _$TransitEventCopyWithImpl<TransitEvent>(this as TransitEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransitEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitEvent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.planet, _this.planet) || other.planet == _this.planet)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.sign, _this.sign) || other.sign == _this.sign)&&(identical(other.nakshatra, _this.nakshatra) || other.nakshatra == _this.nakshatra)&&(identical(other.occursAt, _this.occursAt) || other.occursAt == _this.occursAt));
}


@override
int get hashCode {
  final _this = this as TransitEvent;
  return Object.hash(runtimeType,_this.id,_this.planet,_this.type,_this.sign,_this.nakshatra,_this.occursAt);
}

@override
String toString() {
  final _this = this as TransitEvent;
  return 'TransitEvent(id: ${_this.id}, planet: ${_this.planet}, type: ${_this.type}, sign: ${_this.sign}, nakshatra: ${_this.nakshatra}, occursAt: ${_this.occursAt})';
}


}

/// @nodoc
abstract mixin class $TransitEventCopyWith<$Res>  {
  factory $TransitEventCopyWith(TransitEvent value, $Res Function(TransitEvent) _then) = _$TransitEventCopyWithImpl;
@useResult
$Res call({
 String id, AstrologyPlanet planet, TransitEventType type, ZodiacSign sign, String nakshatra, DateTime occursAt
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? planet = null,Object? type = null,Object? sign = null,Object? nakshatra = null,Object? occursAt = null,}) {
  return _then(TransitEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransitEventType,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign,nakshatra: null == nakshatra ? _self.nakshatra : nakshatra // ignore: cast_nullable_to_non_nullable
as String,occursAt: null == occursAt ? _self.occursAt : occursAt // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  AstrologyPlanet planet,  TransitEventType type,  ZodiacSign sign,  String nakshatra,  DateTime occursAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransitEvent() when $default != null:
return $default(_that.id,_that.planet,_that.type,_that.sign,_that.nakshatra,_that.occursAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  AstrologyPlanet planet,  TransitEventType type,  ZodiacSign sign,  String nakshatra,  DateTime occursAt)  $default,) {final _that = this;
switch (_that) {
case _TransitEvent():
return $default(_that.id,_that.planet,_that.type,_that.sign,_that.nakshatra,_that.occursAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  AstrologyPlanet planet,  TransitEventType type,  ZodiacSign sign,  String nakshatra,  DateTime occursAt)?  $default,) {final _that = this;
switch (_that) {
case _TransitEvent() when $default != null:
return $default(_that.id,_that.planet,_that.type,_that.sign,_that.nakshatra,_that.occursAt);case _:
  return null;

}
}

}

/// @nodoc


class _TransitEvent implements TransitEvent {
  const _TransitEvent({required this.id, required this.planet, required this.type, required this.sign, required this.nakshatra, required this.occursAt});
  

/// Stable identifier for this event, used to address its row.
@override final  String id;
/// The transiting planet. Typed so the row renders a localized name
/// rather than the engine's English wire spelling.
@override final  AstrologyPlanet planet;
/// What the planet did.
@override final  TransitEventType type;
/// The sign the planet occupies after the event.
@override final  ZodiacSign sign;
/// The nakshatra the planet occupies after the event, e.g. `"Rohini"`.
@override final  String nakshatra;
/// When the event occurs, converted from the wire's UTC timestamp to the
/// device-local time used for display.
@override final  DateTime occursAt;

/// Create a copy of TransitEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransitEventCopyWith<_TransitEvent> get copyWith => __$TransitEventCopyWithImpl<_TransitEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.type, type) || other.type == type)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.nakshatra, nakshatra) || other.nakshatra == nakshatra)&&(identical(other.occursAt, occursAt) || other.occursAt == occursAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,planet,type,sign,nakshatra,occursAt);
}

@override
String toString() {
    return 'TransitEvent(id: $id, planet: $planet, type: $type, sign: $sign, nakshatra: $nakshatra, occursAt: $occursAt)';
}


}

/// @nodoc
abstract mixin class _$TransitEventCopyWith<$Res> implements $TransitEventCopyWith<$Res> {
  factory _$TransitEventCopyWith(_TransitEvent value, $Res Function(_TransitEvent) _then) = __$TransitEventCopyWithImpl;
@override @useResult
$Res call({
 String id, AstrologyPlanet planet, TransitEventType type, ZodiacSign sign, String nakshatra, DateTime occursAt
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? planet = null,Object? type = null,Object? sign = null,Object? nakshatra = null,Object? occursAt = null,}) {
  return _then(_TransitEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransitEventType,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign,nakshatra: null == nakshatra ? _self.nakshatra : nakshatra // ignore: cast_nullable_to_non_nullable
as String,occursAt: null == occursAt ? _self.occursAt : occursAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
