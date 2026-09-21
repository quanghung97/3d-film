// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transit_news_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TransitNewsResponse {

/// When the backend read the feed, under `asOf`, as an ISO-8601 UTC
/// timestamp.
 String get asOf;/// Whether both collections came back empty, under `empty`. A valid
/// state, not a failure — Home hides the section instead of erroring.
 bool get empty;/// Gochara events under `events`; absent on an empty feed.
 List<TransitEventResponse> get events;
/// Create a copy of TransitNewsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitNewsResponseCopyWith<TransitNewsResponse> get copyWith => _$TransitNewsResponseCopyWithImpl<TransitNewsResponse>(this as TransitNewsResponse, _$identity);

  /// Serializes this TransitNewsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitNewsResponse&&(identical(other.asOf, asOf) || other.asOf == asOf)&&(identical(other.empty, empty) || other.empty == empty)&&const DeepCollectionEquality().equals(other.events, events));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,asOf,empty,const DeepCollectionEquality().hash(events));

@override
String toString() {
  return 'TransitNewsResponse(asOf: $asOf, empty: $empty, events: $events)';
}


}

/// @nodoc
abstract mixin class $TransitNewsResponseCopyWith<$Res>  {
  factory $TransitNewsResponseCopyWith(TransitNewsResponse value, $Res Function(TransitNewsResponse) _then) = _$TransitNewsResponseCopyWithImpl;
@useResult
$Res call({
 String asOf, bool empty, List<TransitEventResponse> events
});




}
/// @nodoc
class _$TransitNewsResponseCopyWithImpl<$Res>
    implements $TransitNewsResponseCopyWith<$Res> {
  _$TransitNewsResponseCopyWithImpl(this._self, this._then);

  final TransitNewsResponse _self;
  final $Res Function(TransitNewsResponse) _then;

/// Create a copy of TransitNewsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? asOf = null,Object? empty = null,Object? events = null,}) {
  return _then(_self.copyWith(
asOf: null == asOf ? _self.asOf : asOf // ignore: cast_nullable_to_non_nullable
as String,empty: null == empty ? _self.empty : empty // ignore: cast_nullable_to_non_nullable
as bool,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<TransitEventResponse>,
  ));
}

}


/// Adds pattern-matching-related methods to [TransitNewsResponse].
extension TransitNewsResponsePatterns on TransitNewsResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransitNewsResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransitNewsResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransitNewsResponse value)  $default,){
final _that = this;
switch (_that) {
case _TransitNewsResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransitNewsResponse value)?  $default,){
final _that = this;
switch (_that) {
case _TransitNewsResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String asOf,  bool empty,  List<TransitEventResponse> events)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransitNewsResponse() when $default != null:
return $default(_that.asOf,_that.empty,_that.events);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String asOf,  bool empty,  List<TransitEventResponse> events)  $default,) {final _that = this;
switch (_that) {
case _TransitNewsResponse():
return $default(_that.asOf,_that.empty,_that.events);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String asOf,  bool empty,  List<TransitEventResponse> events)?  $default,) {final _that = this;
switch (_that) {
case _TransitNewsResponse() when $default != null:
return $default(_that.asOf,_that.empty,_that.events);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TransitNewsResponse implements TransitNewsResponse {
  const _TransitNewsResponse({required this.asOf, required this.empty, final  List<TransitEventResponse> events = const <TransitEventResponse>[]}): _events = events;
  factory _TransitNewsResponse.fromJson(Map<String, dynamic> json) => _$TransitNewsResponseFromJson(json);

/// When the backend read the feed, under `asOf`, as an ISO-8601 UTC
/// timestamp.
@override final  String asOf;
/// Whether both collections came back empty, under `empty`. A valid
/// state, not a failure — Home hides the section instead of erroring.
@override final  bool empty;
/// Gochara events under `events`; absent on an empty feed.
 final  List<TransitEventResponse> _events;
/// Gochara events under `events`; absent on an empty feed.
@override@JsonKey() List<TransitEventResponse> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}


/// Create a copy of TransitNewsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransitNewsResponseCopyWith<_TransitNewsResponse> get copyWith => __$TransitNewsResponseCopyWithImpl<_TransitNewsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransitNewsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitNewsResponse&&(identical(other.asOf, asOf) || other.asOf == asOf)&&(identical(other.empty, empty) || other.empty == empty)&&const DeepCollectionEquality().equals(other._events, _events));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,asOf,empty,const DeepCollectionEquality().hash(_events));

@override
String toString() {
  return 'TransitNewsResponse(asOf: $asOf, empty: $empty, events: $events)';
}


}

/// @nodoc
abstract mixin class _$TransitNewsResponseCopyWith<$Res> implements $TransitNewsResponseCopyWith<$Res> {
  factory _$TransitNewsResponseCopyWith(_TransitNewsResponse value, $Res Function(_TransitNewsResponse) _then) = __$TransitNewsResponseCopyWithImpl;
@override @useResult
$Res call({
 String asOf, bool empty, List<TransitEventResponse> events
});




}
/// @nodoc
class __$TransitNewsResponseCopyWithImpl<$Res>
    implements _$TransitNewsResponseCopyWith<$Res> {
  __$TransitNewsResponseCopyWithImpl(this._self, this._then);

  final _TransitNewsResponse _self;
  final $Res Function(_TransitNewsResponse) _then;

/// Create a copy of TransitNewsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? asOf = null,Object? empty = null,Object? events = null,}) {
  return _then(_TransitNewsResponse(
asOf: null == asOf ? _self.asOf : asOf // ignore: cast_nullable_to_non_nullable
as String,empty: null == empty ? _self.empty : empty // ignore: cast_nullable_to_non_nullable
as bool,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<TransitEventResponse>,
  ));
}


}


/// @nodoc
mixin _$TransitEventResponse {

/// Stable event identifier under `id`.
 String get id;/// The transiting planet under `planet`, e.g. `"Moon"`.
 String get planet;/// What the planet did, under `eventType`, in the engine's
/// `Title_Case` spelling (e.g. `"Nakshatra_Change"`). Kept as a string
/// because the engine owns this value set — [toEntity] narrows it, and
/// an unrecognised value stays renderable rather than failing parsing.
 String get eventType;/// The sign occupied after the event, under `sign`.
 String get sign;/// The nakshatra occupied after the event, under `nakshatra`.
 String get nakshatra;/// Start of the event's window under `from`, an ISO-8601 timestamp.
 String get from;/// End of the event's window under `to`, an ISO-8601 timestamp.
 String get to;
/// Create a copy of TransitEventResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitEventResponseCopyWith<TransitEventResponse> get copyWith => _$TransitEventResponseCopyWithImpl<TransitEventResponse>(this as TransitEventResponse, _$identity);

  /// Serializes this TransitEventResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitEventResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.eventType, eventType) || other.eventType == eventType)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.nakshatra, nakshatra) || other.nakshatra == nakshatra)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,planet,eventType,sign,nakshatra,from,to);

@override
String toString() {
  return 'TransitEventResponse(id: $id, planet: $planet, eventType: $eventType, sign: $sign, nakshatra: $nakshatra, from: $from, to: $to)';
}


}

/// @nodoc
abstract mixin class $TransitEventResponseCopyWith<$Res>  {
  factory $TransitEventResponseCopyWith(TransitEventResponse value, $Res Function(TransitEventResponse) _then) = _$TransitEventResponseCopyWithImpl;
@useResult
$Res call({
 String id, String planet, String eventType, String sign, String nakshatra, String from, String to
});




}
/// @nodoc
class _$TransitEventResponseCopyWithImpl<$Res>
    implements $TransitEventResponseCopyWith<$Res> {
  _$TransitEventResponseCopyWithImpl(this._self, this._then);

  final TransitEventResponse _self;
  final $Res Function(TransitEventResponse) _then;

/// Create a copy of TransitEventResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? planet = null,Object? eventType = null,Object? sign = null,Object? nakshatra = null,Object? from = null,Object? to = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as String,eventType: null == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as String,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as String,nakshatra: null == nakshatra ? _self.nakshatra : nakshatra // ignore: cast_nullable_to_non_nullable
as String,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TransitEventResponse].
extension TransitEventResponsePatterns on TransitEventResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransitEventResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransitEventResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransitEventResponse value)  $default,){
final _that = this;
switch (_that) {
case _TransitEventResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransitEventResponse value)?  $default,){
final _that = this;
switch (_that) {
case _TransitEventResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String planet,  String eventType,  String sign,  String nakshatra,  String from,  String to)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransitEventResponse() when $default != null:
return $default(_that.id,_that.planet,_that.eventType,_that.sign,_that.nakshatra,_that.from,_that.to);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String planet,  String eventType,  String sign,  String nakshatra,  String from,  String to)  $default,) {final _that = this;
switch (_that) {
case _TransitEventResponse():
return $default(_that.id,_that.planet,_that.eventType,_that.sign,_that.nakshatra,_that.from,_that.to);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String planet,  String eventType,  String sign,  String nakshatra,  String from,  String to)?  $default,) {final _that = this;
switch (_that) {
case _TransitEventResponse() when $default != null:
return $default(_that.id,_that.planet,_that.eventType,_that.sign,_that.nakshatra,_that.from,_that.to);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TransitEventResponse implements TransitEventResponse {
  const _TransitEventResponse({required this.id, required this.planet, required this.eventType, required this.sign, required this.nakshatra, required this.from, required this.to});
  factory _TransitEventResponse.fromJson(Map<String, dynamic> json) => _$TransitEventResponseFromJson(json);

/// Stable event identifier under `id`.
@override final  String id;
/// The transiting planet under `planet`, e.g. `"Moon"`.
@override final  String planet;
/// What the planet did, under `eventType`, in the engine's
/// `Title_Case` spelling (e.g. `"Nakshatra_Change"`). Kept as a string
/// because the engine owns this value set — [toEntity] narrows it, and
/// an unrecognised value stays renderable rather than failing parsing.
@override final  String eventType;
/// The sign occupied after the event, under `sign`.
@override final  String sign;
/// The nakshatra occupied after the event, under `nakshatra`.
@override final  String nakshatra;
/// Start of the event's window under `from`, an ISO-8601 timestamp.
@override final  String from;
/// End of the event's window under `to`, an ISO-8601 timestamp.
@override final  String to;

/// Create a copy of TransitEventResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransitEventResponseCopyWith<_TransitEventResponse> get copyWith => __$TransitEventResponseCopyWithImpl<_TransitEventResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransitEventResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitEventResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.eventType, eventType) || other.eventType == eventType)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.nakshatra, nakshatra) || other.nakshatra == nakshatra)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,planet,eventType,sign,nakshatra,from,to);

@override
String toString() {
  return 'TransitEventResponse(id: $id, planet: $planet, eventType: $eventType, sign: $sign, nakshatra: $nakshatra, from: $from, to: $to)';
}


}

/// @nodoc
abstract mixin class _$TransitEventResponseCopyWith<$Res> implements $TransitEventResponseCopyWith<$Res> {
  factory _$TransitEventResponseCopyWith(_TransitEventResponse value, $Res Function(_TransitEventResponse) _then) = __$TransitEventResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String planet, String eventType, String sign, String nakshatra, String from, String to
});




}
/// @nodoc
class __$TransitEventResponseCopyWithImpl<$Res>
    implements _$TransitEventResponseCopyWith<$Res> {
  __$TransitEventResponseCopyWithImpl(this._self, this._then);

  final _TransitEventResponse _self;
  final $Res Function(_TransitEventResponse) _then;

/// Create a copy of TransitEventResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? planet = null,Object? eventType = null,Object? sign = null,Object? nakshatra = null,Object? from = null,Object? to = null,}) {
  return _then(_TransitEventResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as String,eventType: null == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as String,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as String,nakshatra: null == nakshatra ? _self.nakshatra : nakshatra // ignore: cast_nullable_to_non_nullable
as String,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
