// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transit_news_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TransitNewsResponse {

/// When the backend read the feed, under `asOf`, as an ISO-8601 UTC
/// timestamp.
 String get asOf;/// Whether both collections came back empty, under `empty`. A valid
/// state, not a failure — Home hides the section instead of erroring.
 bool get empty;/// Gochara events under `events`; absent on an empty feed.
 List<TransitEventResponse> get events;/// Drishti aspect cycles under `aspects`; absent on an empty feed.
 List<TransitAspectResponse> get aspects;
/// Create a copy of TransitNewsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitNewsResponseCopyWith<TransitNewsResponse> get copyWith => _$TransitNewsResponseCopyWithImpl<TransitNewsResponse>(this as TransitNewsResponse, _$identity);

  /// Serializes this TransitNewsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TransitNewsResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitNewsResponse&&(identical(other.asOf, _this.asOf) || other.asOf == _this.asOf)&&(identical(other.empty, _this.empty) || other.empty == _this.empty)&&const DeepCollectionEquality().equals(other.events, _this.events)&&const DeepCollectionEquality().equals(other.aspects, _this.aspects));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TransitNewsResponse;
  return Object.hash(runtimeType,_this.asOf,_this.empty,const DeepCollectionEquality().hash(_this.events),const DeepCollectionEquality().hash(_this.aspects));
}

@override
String toString() {
  final _this = this as TransitNewsResponse;
  return 'TransitNewsResponse(asOf: ${_this.asOf}, empty: ${_this.empty}, events: ${_this.events}, aspects: ${_this.aspects})';
}


}

/// @nodoc
abstract mixin class $TransitNewsResponseCopyWith<$Res>  {
  factory $TransitNewsResponseCopyWith(TransitNewsResponse value, $Res Function(TransitNewsResponse) _then) = _$TransitNewsResponseCopyWithImpl;
@useResult
$Res call({
 String asOf, bool empty, List<TransitEventResponse> events, List<TransitAspectResponse> aspects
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
@pragma('vm:prefer-inline') @override $Res call({Object? asOf = null,Object? empty = null,Object? events = null,Object? aspects = null,}) {
  return _then(TransitNewsResponse(
asOf: null == asOf ? _self.asOf : asOf // ignore: cast_nullable_to_non_nullable
as String,empty: null == empty ? _self.empty : empty // ignore: cast_nullable_to_non_nullable
as bool,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<TransitEventResponse>,aspects: null == aspects ? _self.aspects : aspects // ignore: cast_nullable_to_non_nullable
as List<TransitAspectResponse>,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String asOf,  bool empty,  List<TransitEventResponse> events,  List<TransitAspectResponse> aspects)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransitNewsResponse() when $default != null:
return $default(_that.asOf,_that.empty,_that.events,_that.aspects);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String asOf,  bool empty,  List<TransitEventResponse> events,  List<TransitAspectResponse> aspects)  $default,) {final _that = this;
switch (_that) {
case _TransitNewsResponse():
return $default(_that.asOf,_that.empty,_that.events,_that.aspects);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String asOf,  bool empty,  List<TransitEventResponse> events,  List<TransitAspectResponse> aspects)?  $default,) {final _that = this;
switch (_that) {
case _TransitNewsResponse() when $default != null:
return $default(_that.asOf,_that.empty,_that.events,_that.aspects);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TransitNewsResponse implements TransitNewsResponse {
  const _TransitNewsResponse({required this.asOf, required this.empty,  List<TransitEventResponse> events = const <TransitEventResponse>[],  List<TransitAspectResponse> aspects = const <TransitAspectResponse>[]}): _events = events,_aspects = aspects;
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

/// Drishti aspect cycles under `aspects`; absent on an empty feed.
 final  List<TransitAspectResponse> _aspects;
/// Drishti aspect cycles under `aspects`; absent on an empty feed.
@override@JsonKey() List<TransitAspectResponse> get aspects {
  if (_aspects is EqualUnmodifiableListView) return _aspects;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_aspects);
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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitNewsResponse&&(identical(other.asOf, asOf) || other.asOf == asOf)&&(identical(other.empty, empty) || other.empty == empty)&&const DeepCollectionEquality().equals(other.events, _events)&&const DeepCollectionEquality().equals(other.aspects, _aspects));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,asOf,empty,const DeepCollectionEquality().hash(_events),const DeepCollectionEquality().hash(_aspects));
}

@override
String toString() {
    return 'TransitNewsResponse(asOf: $asOf, empty: $empty, events: $events, aspects: $aspects)';
}


}

/// @nodoc
abstract mixin class _$TransitNewsResponseCopyWith<$Res> implements $TransitNewsResponseCopyWith<$Res> {
  factory _$TransitNewsResponseCopyWith(_TransitNewsResponse value, $Res Function(_TransitNewsResponse) _then) = __$TransitNewsResponseCopyWithImpl;
@override @useResult
$Res call({
 String asOf, bool empty, List<TransitEventResponse> events, List<TransitAspectResponse> aspects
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
@override @pragma('vm:prefer-inline') $Res call({Object? asOf = null,Object? empty = null,Object? events = null,Object? aspects = null,}) {
  return _then(_TransitNewsResponse(
asOf: null == asOf ? _self.asOf : asOf // ignore: cast_nullable_to_non_nullable
as String,empty: null == empty ? _self.empty : empty // ignore: cast_nullable_to_non_nullable
as bool,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<TransitEventResponse>,aspects: null == aspects ? _self._aspects : aspects // ignore: cast_nullable_to_non_nullable
as List<TransitAspectResponse>,
  ));
}


}


/// @nodoc
mixin _$TransitEventResponse {

/// Stable event identifier under `id`.
 String get id;/// The transiting planet under `planet`, e.g. `"Moon"`. An unrecognised
/// body decodes to [AstrologyPlanet.unknown] instead of throwing, so a
/// body added upstream costs one row rather than the whole feed.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet get planet;/// What the planet did, under `eventType`, in the engine's
/// `Title_Case` spelling. An unrecognised value maps to
/// [TransitEventType.unknown] so it stays renderable rather than failing
/// the whole feed.
@JsonKey(unknownEnumValue: TransitEventType.unknown) TransitEventType get eventType;/// When the event occurs, under `occursAtUtc`, as an ISO-8601 UTC
/// timestamp. The `from` and `to` wire fields are position values, not
/// timestamps, so they are intentionally not parsed as dates here.
 String get occursAtUtc;/// The sign occupied after the event, under `sign`. Falls back to
/// [ZodiacSign.unknown] on an unrecognised value.
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign get sign;/// Position before the event under `from`; not a time or necessarily a sign.
 String? get from;/// Position after the event under `to`; not a time or necessarily a sign.
 String? get to;/// The Vedic nakshatra occupied after the event, under `nakshatra`.
/// Absent when the backend serves the Western projection.
 String? get nakshatra;/// Vedic ruler under `nakshatraLord`; absent in Western projection.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? get nakshatraLord;/// Vedic division under `pada` (1–4); absent in Western projection.
 int? get pada;/// The Western lunar mansion occupied after the event, under
/// `lunarMansion`. Absent when the backend serves the Vedic projection.
 String? get lunarMansion;/// Western lunar-mansion ruler under `mansionLord`; absent in Vedic mode.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? get mansionLord;/// Western division under `mansionQuarter` (1–4); absent in Vedic mode.
 int? get mansionQuarter;/// Optional editorial headline under `title`, passed through from the
/// partner; absent until the partner supplies one.
 String? get title;/// Partner-provided Markdown description under `description`.
 String? get description;
/// Create a copy of TransitEventResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitEventResponseCopyWith<TransitEventResponse> get copyWith => _$TransitEventResponseCopyWithImpl<TransitEventResponse>(this as TransitEventResponse, _$identity);

  /// Serializes this TransitEventResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TransitEventResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitEventResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.planet, _this.planet) || other.planet == _this.planet)&&(identical(other.eventType, _this.eventType) || other.eventType == _this.eventType)&&(identical(other.occursAtUtc, _this.occursAtUtc) || other.occursAtUtc == _this.occursAtUtc)&&(identical(other.sign, _this.sign) || other.sign == _this.sign)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.nakshatra, _this.nakshatra) || other.nakshatra == _this.nakshatra)&&(identical(other.nakshatraLord, _this.nakshatraLord) || other.nakshatraLord == _this.nakshatraLord)&&(identical(other.pada, _this.pada) || other.pada == _this.pada)&&(identical(other.lunarMansion, _this.lunarMansion) || other.lunarMansion == _this.lunarMansion)&&(identical(other.mansionLord, _this.mansionLord) || other.mansionLord == _this.mansionLord)&&(identical(other.mansionQuarter, _this.mansionQuarter) || other.mansionQuarter == _this.mansionQuarter)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TransitEventResponse;
  return Object.hash(runtimeType,_this.id,_this.planet,_this.eventType,_this.occursAtUtc,_this.sign,_this.from,_this.to,_this.nakshatra,_this.nakshatraLord,_this.pada,_this.lunarMansion,_this.mansionLord,_this.mansionQuarter,_this.title,_this.description);
}

@override
String toString() {
  final _this = this as TransitEventResponse;
  return 'TransitEventResponse(id: ${_this.id}, planet: ${_this.planet}, eventType: ${_this.eventType}, occursAtUtc: ${_this.occursAtUtc}, sign: ${_this.sign}, from: ${_this.from}, to: ${_this.to}, nakshatra: ${_this.nakshatra}, nakshatraLord: ${_this.nakshatraLord}, pada: ${_this.pada}, lunarMansion: ${_this.lunarMansion}, mansionLord: ${_this.mansionLord}, mansionQuarter: ${_this.mansionQuarter}, title: ${_this.title}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $TransitEventResponseCopyWith<$Res>  {
  factory $TransitEventResponseCopyWith(TransitEventResponse value, $Res Function(TransitEventResponse) _then) = _$TransitEventResponseCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet planet,@JsonKey(unknownEnumValue: TransitEventType.unknown) TransitEventType eventType, String occursAtUtc,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign sign, String? from, String? to, String? nakshatra,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? nakshatraLord, int? pada, String? lunarMansion,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? mansionLord, int? mansionQuarter, String? title, String? description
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? planet = null,Object? eventType = null,Object? occursAtUtc = null,Object? sign = null,Object? from = freezed,Object? to = freezed,Object? nakshatra = freezed,Object? nakshatraLord = freezed,Object? pada = freezed,Object? lunarMansion = freezed,Object? mansionLord = freezed,Object? mansionQuarter = freezed,Object? title = freezed,Object? description = freezed,}) {
  return _then(TransitEventResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,eventType: null == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as TransitEventType,occursAtUtc: null == occursAtUtc ? _self.occursAtUtc : occursAtUtc // ignore: cast_nullable_to_non_nullable
as String,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign,from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String?,nakshatra: freezed == nakshatra ? _self.nakshatra : nakshatra // ignore: cast_nullable_to_non_nullable
as String?,nakshatraLord: freezed == nakshatraLord ? _self.nakshatraLord : nakshatraLord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,pada: freezed == pada ? _self.pada : pada // ignore: cast_nullable_to_non_nullable
as int?,lunarMansion: freezed == lunarMansion ? _self.lunarMansion : lunarMansion // ignore: cast_nullable_to_non_nullable
as String?,mansionLord: freezed == mansionLord ? _self.mansionLord : mansionLord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,mansionQuarter: freezed == mansionQuarter ? _self.mansionQuarter : mansionQuarter // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet planet, @JsonKey(unknownEnumValue: TransitEventType.unknown)  TransitEventType eventType,  String occursAtUtc, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign sign,  String? from,  String? to,  String? nakshatra, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? nakshatraLord,  int? pada,  String? lunarMansion, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? mansionLord,  int? mansionQuarter,  String? title,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransitEventResponse() when $default != null:
return $default(_that.id,_that.planet,_that.eventType,_that.occursAtUtc,_that.sign,_that.from,_that.to,_that.nakshatra,_that.nakshatraLord,_that.pada,_that.lunarMansion,_that.mansionLord,_that.mansionQuarter,_that.title,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet planet, @JsonKey(unknownEnumValue: TransitEventType.unknown)  TransitEventType eventType,  String occursAtUtc, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign sign,  String? from,  String? to,  String? nakshatra, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? nakshatraLord,  int? pada,  String? lunarMansion, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? mansionLord,  int? mansionQuarter,  String? title,  String? description)  $default,) {final _that = this;
switch (_that) {
case _TransitEventResponse():
return $default(_that.id,_that.planet,_that.eventType,_that.occursAtUtc,_that.sign,_that.from,_that.to,_that.nakshatra,_that.nakshatraLord,_that.pada,_that.lunarMansion,_that.mansionLord,_that.mansionQuarter,_that.title,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet planet, @JsonKey(unknownEnumValue: TransitEventType.unknown)  TransitEventType eventType,  String occursAtUtc, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign sign,  String? from,  String? to,  String? nakshatra, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? nakshatraLord,  int? pada,  String? lunarMansion, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? mansionLord,  int? mansionQuarter,  String? title,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _TransitEventResponse() when $default != null:
return $default(_that.id,_that.planet,_that.eventType,_that.occursAtUtc,_that.sign,_that.from,_that.to,_that.nakshatra,_that.nakshatraLord,_that.pada,_that.lunarMansion,_that.mansionLord,_that.mansionQuarter,_that.title,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TransitEventResponse implements TransitEventResponse {
  const _TransitEventResponse({required this.id, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) required this.planet, @JsonKey(unknownEnumValue: TransitEventType.unknown) required this.eventType, required this.occursAtUtc, @JsonKey(unknownEnumValue: ZodiacSign.unknown) required this.sign, this.from, this.to, this.nakshatra, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) this.nakshatraLord, this.pada, this.lunarMansion, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) this.mansionLord, this.mansionQuarter, this.title, this.description});
  factory _TransitEventResponse.fromJson(Map<String, dynamic> json) => _$TransitEventResponseFromJson(json);

/// Stable event identifier under `id`.
@override final  String id;
/// The transiting planet under `planet`, e.g. `"Moon"`. An unrecognised
/// body decodes to [AstrologyPlanet.unknown] instead of throwing, so a
/// body added upstream costs one row rather than the whole feed.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet planet;
/// What the planet did, under `eventType`, in the engine's
/// `Title_Case` spelling. An unrecognised value maps to
/// [TransitEventType.unknown] so it stays renderable rather than failing
/// the whole feed.
@override@JsonKey(unknownEnumValue: TransitEventType.unknown) final  TransitEventType eventType;
/// When the event occurs, under `occursAtUtc`, as an ISO-8601 UTC
/// timestamp. The `from` and `to` wire fields are position values, not
/// timestamps, so they are intentionally not parsed as dates here.
@override final  String occursAtUtc;
/// The sign occupied after the event, under `sign`. Falls back to
/// [ZodiacSign.unknown] on an unrecognised value.
@override@JsonKey(unknownEnumValue: ZodiacSign.unknown) final  ZodiacSign sign;
/// Position before the event under `from`; not a time or necessarily a sign.
@override final  String? from;
/// Position after the event under `to`; not a time or necessarily a sign.
@override final  String? to;
/// The Vedic nakshatra occupied after the event, under `nakshatra`.
/// Absent when the backend serves the Western projection.
@override final  String? nakshatra;
/// Vedic ruler under `nakshatraLord`; absent in Western projection.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet? nakshatraLord;
/// Vedic division under `pada` (1–4); absent in Western projection.
@override final  int? pada;
/// The Western lunar mansion occupied after the event, under
/// `lunarMansion`. Absent when the backend serves the Vedic projection.
@override final  String? lunarMansion;
/// Western lunar-mansion ruler under `mansionLord`; absent in Vedic mode.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet? mansionLord;
/// Western division under `mansionQuarter` (1–4); absent in Vedic mode.
@override final  int? mansionQuarter;
/// Optional editorial headline under `title`, passed through from the
/// partner; absent until the partner supplies one.
@override final  String? title;
/// Partner-provided Markdown description under `description`.
@override final  String? description;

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
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitEventResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.eventType, eventType) || other.eventType == eventType)&&(identical(other.occursAtUtc, occursAtUtc) || other.occursAtUtc == occursAtUtc)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.nakshatra, nakshatra) || other.nakshatra == nakshatra)&&(identical(other.nakshatraLord, nakshatraLord) || other.nakshatraLord == nakshatraLord)&&(identical(other.pada, pada) || other.pada == pada)&&(identical(other.lunarMansion, lunarMansion) || other.lunarMansion == lunarMansion)&&(identical(other.mansionLord, mansionLord) || other.mansionLord == mansionLord)&&(identical(other.mansionQuarter, mansionQuarter) || other.mansionQuarter == mansionQuarter)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,planet,eventType,occursAtUtc,sign,from,to,nakshatra,nakshatraLord,pada,lunarMansion,mansionLord,mansionQuarter,title,description);
}

@override
String toString() {
    return 'TransitEventResponse(id: $id, planet: $planet, eventType: $eventType, occursAtUtc: $occursAtUtc, sign: $sign, from: $from, to: $to, nakshatra: $nakshatra, nakshatraLord: $nakshatraLord, pada: $pada, lunarMansion: $lunarMansion, mansionLord: $mansionLord, mansionQuarter: $mansionQuarter, title: $title, description: $description)';
}


}

/// @nodoc
abstract mixin class _$TransitEventResponseCopyWith<$Res> implements $TransitEventResponseCopyWith<$Res> {
  factory _$TransitEventResponseCopyWith(_TransitEventResponse value, $Res Function(_TransitEventResponse) _then) = __$TransitEventResponseCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet planet,@JsonKey(unknownEnumValue: TransitEventType.unknown) TransitEventType eventType, String occursAtUtc,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign sign, String? from, String? to, String? nakshatra,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? nakshatraLord, int? pada, String? lunarMansion,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? mansionLord, int? mansionQuarter, String? title, String? description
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? planet = null,Object? eventType = null,Object? occursAtUtc = null,Object? sign = null,Object? from = freezed,Object? to = freezed,Object? nakshatra = freezed,Object? nakshatraLord = freezed,Object? pada = freezed,Object? lunarMansion = freezed,Object? mansionLord = freezed,Object? mansionQuarter = freezed,Object? title = freezed,Object? description = freezed,}) {
  return _then(_TransitEventResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,eventType: null == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as TransitEventType,occursAtUtc: null == occursAtUtc ? _self.occursAtUtc : occursAtUtc // ignore: cast_nullable_to_non_nullable
as String,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign,from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String?,nakshatra: freezed == nakshatra ? _self.nakshatra : nakshatra // ignore: cast_nullable_to_non_nullable
as String?,nakshatraLord: freezed == nakshatraLord ? _self.nakshatraLord : nakshatraLord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,pada: freezed == pada ? _self.pada : pada // ignore: cast_nullable_to_non_nullable
as int?,lunarMansion: freezed == lunarMansion ? _self.lunarMansion : lunarMansion // ignore: cast_nullable_to_non_nullable
as String?,mansionLord: freezed == mansionLord ? _self.mansionLord : mansionLord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,mansionQuarter: freezed == mansionQuarter ? _self.mansionQuarter : mansionQuarter // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$TransitAspectResponse {

/// The partner's pair + aspect identity under `pairKey`, e.g.
/// `"Saturn:Venus:7th House"`.
 String? get pairKey;/// The planet casting the aspect, under `aspectingPlanet`. Drishti is
/// directional, so this side is not interchangeable with the other.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? get aspectingPlanet;/// The planet receiving the aspect, under `aspectedPlanet`.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? get aspectedPlanet;/// The sign the casting planet occupies, under `aspectingSign`.
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? get aspectingSign;/// The sign the receiving planet occupies, under `aspectedSign`.
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? get aspectedSign;/// The whole-sign Drishti house under `aspectHouse`, 1–12.
 int? get aspectHouse;/// Whether the casting planet is retrograde, under `aspectingRetrograde`.
 bool? get aspectingRetrograde;/// Whether the receiving planet is retrograde, under `aspectedRetrograde`.
 bool? get aspectedRetrograde;/// When the aspect comes into range, under `entryAtUtc`, as an ISO-8601
/// UTC timestamp; null when the source has no entry time.
 String? get entryAtUtc;/// The exact Drishti moment, under `exactAtUtc`. Drishti-derived, not the
/// exact moment of a degree-based Western aspect. Null when unknown.
 String? get exactAtUtc;/// When the aspect passes out of range, under `exitAtUtc`; null while no
/// exit time is known.
 String? get exitAtUtc;/// The backend's derived Western wording under
/// `westernEquivalentAspectType`.
///
/// `UNKNOWN` is an official wire value. An omitted or null field stays
/// null; Western mode uses neutral "aspects" wording for it.
@JsonKey(unknownEnumValue: WesternEquivalentAspectType.unknown) WesternEquivalentAspectType? get westernEquivalentAspectType;/// Partner-provided Markdown description under `description`.
 String? get description;
/// Create a copy of TransitAspectResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitAspectResponseCopyWith<TransitAspectResponse> get copyWith => _$TransitAspectResponseCopyWithImpl<TransitAspectResponse>(this as TransitAspectResponse, _$identity);

  /// Serializes this TransitAspectResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TransitAspectResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitAspectResponse&&(identical(other.pairKey, _this.pairKey) || other.pairKey == _this.pairKey)&&(identical(other.aspectingPlanet, _this.aspectingPlanet) || other.aspectingPlanet == _this.aspectingPlanet)&&(identical(other.aspectedPlanet, _this.aspectedPlanet) || other.aspectedPlanet == _this.aspectedPlanet)&&(identical(other.aspectingSign, _this.aspectingSign) || other.aspectingSign == _this.aspectingSign)&&(identical(other.aspectedSign, _this.aspectedSign) || other.aspectedSign == _this.aspectedSign)&&(identical(other.aspectHouse, _this.aspectHouse) || other.aspectHouse == _this.aspectHouse)&&(identical(other.aspectingRetrograde, _this.aspectingRetrograde) || other.aspectingRetrograde == _this.aspectingRetrograde)&&(identical(other.aspectedRetrograde, _this.aspectedRetrograde) || other.aspectedRetrograde == _this.aspectedRetrograde)&&(identical(other.entryAtUtc, _this.entryAtUtc) || other.entryAtUtc == _this.entryAtUtc)&&(identical(other.exactAtUtc, _this.exactAtUtc) || other.exactAtUtc == _this.exactAtUtc)&&(identical(other.exitAtUtc, _this.exitAtUtc) || other.exitAtUtc == _this.exitAtUtc)&&(identical(other.westernEquivalentAspectType, _this.westernEquivalentAspectType) || other.westernEquivalentAspectType == _this.westernEquivalentAspectType)&&(identical(other.description, _this.description) || other.description == _this.description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TransitAspectResponse;
  return Object.hash(runtimeType,_this.pairKey,_this.aspectingPlanet,_this.aspectedPlanet,_this.aspectingSign,_this.aspectedSign,_this.aspectHouse,_this.aspectingRetrograde,_this.aspectedRetrograde,_this.entryAtUtc,_this.exactAtUtc,_this.exitAtUtc,_this.westernEquivalentAspectType,_this.description);
}

@override
String toString() {
  final _this = this as TransitAspectResponse;
  return 'TransitAspectResponse(pairKey: ${_this.pairKey}, aspectingPlanet: ${_this.aspectingPlanet}, aspectedPlanet: ${_this.aspectedPlanet}, aspectingSign: ${_this.aspectingSign}, aspectedSign: ${_this.aspectedSign}, aspectHouse: ${_this.aspectHouse}, aspectingRetrograde: ${_this.aspectingRetrograde}, aspectedRetrograde: ${_this.aspectedRetrograde}, entryAtUtc: ${_this.entryAtUtc}, exactAtUtc: ${_this.exactAtUtc}, exitAtUtc: ${_this.exitAtUtc}, westernEquivalentAspectType: ${_this.westernEquivalentAspectType}, description: ${_this.description})';
}


}

/// @nodoc
abstract mixin class $TransitAspectResponseCopyWith<$Res>  {
  factory $TransitAspectResponseCopyWith(TransitAspectResponse value, $Res Function(TransitAspectResponse) _then) = _$TransitAspectResponseCopyWithImpl;
@useResult
$Res call({
 String? pairKey,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? aspectingPlanet,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? aspectedPlanet,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? aspectingSign,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? aspectedSign, int? aspectHouse, bool? aspectingRetrograde, bool? aspectedRetrograde, String? entryAtUtc, String? exactAtUtc, String? exitAtUtc,@JsonKey(unknownEnumValue: WesternEquivalentAspectType.unknown) WesternEquivalentAspectType? westernEquivalentAspectType, String? description
});




}
/// @nodoc
class _$TransitAspectResponseCopyWithImpl<$Res>
    implements $TransitAspectResponseCopyWith<$Res> {
  _$TransitAspectResponseCopyWithImpl(this._self, this._then);

  final TransitAspectResponse _self;
  final $Res Function(TransitAspectResponse) _then;

/// Create a copy of TransitAspectResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pairKey = freezed,Object? aspectingPlanet = freezed,Object? aspectedPlanet = freezed,Object? aspectingSign = freezed,Object? aspectedSign = freezed,Object? aspectHouse = freezed,Object? aspectingRetrograde = freezed,Object? aspectedRetrograde = freezed,Object? entryAtUtc = freezed,Object? exactAtUtc = freezed,Object? exitAtUtc = freezed,Object? westernEquivalentAspectType = freezed,Object? description = freezed,}) {
  return _then(TransitAspectResponse(
pairKey: freezed == pairKey ? _self.pairKey : pairKey // ignore: cast_nullable_to_non_nullable
as String?,aspectingPlanet: freezed == aspectingPlanet ? _self.aspectingPlanet : aspectingPlanet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,aspectedPlanet: freezed == aspectedPlanet ? _self.aspectedPlanet : aspectedPlanet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,aspectingSign: freezed == aspectingSign ? _self.aspectingSign : aspectingSign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,aspectedSign: freezed == aspectedSign ? _self.aspectedSign : aspectedSign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,aspectHouse: freezed == aspectHouse ? _self.aspectHouse : aspectHouse // ignore: cast_nullable_to_non_nullable
as int?,aspectingRetrograde: freezed == aspectingRetrograde ? _self.aspectingRetrograde : aspectingRetrograde // ignore: cast_nullable_to_non_nullable
as bool?,aspectedRetrograde: freezed == aspectedRetrograde ? _self.aspectedRetrograde : aspectedRetrograde // ignore: cast_nullable_to_non_nullable
as bool?,entryAtUtc: freezed == entryAtUtc ? _self.entryAtUtc : entryAtUtc // ignore: cast_nullable_to_non_nullable
as String?,exactAtUtc: freezed == exactAtUtc ? _self.exactAtUtc : exactAtUtc // ignore: cast_nullable_to_non_nullable
as String?,exitAtUtc: freezed == exitAtUtc ? _self.exitAtUtc : exitAtUtc // ignore: cast_nullable_to_non_nullable
as String?,westernEquivalentAspectType: freezed == westernEquivalentAspectType ? _self.westernEquivalentAspectType : westernEquivalentAspectType // ignore: cast_nullable_to_non_nullable
as WesternEquivalentAspectType?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TransitAspectResponse].
extension TransitAspectResponsePatterns on TransitAspectResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransitAspectResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransitAspectResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransitAspectResponse value)  $default,){
final _that = this;
switch (_that) {
case _TransitAspectResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransitAspectResponse value)?  $default,){
final _that = this;
switch (_that) {
case _TransitAspectResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? pairKey, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? aspectingPlanet, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? aspectedPlanet, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? aspectingSign, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? aspectedSign,  int? aspectHouse,  bool? aspectingRetrograde,  bool? aspectedRetrograde,  String? entryAtUtc,  String? exactAtUtc,  String? exitAtUtc, @JsonKey(unknownEnumValue: WesternEquivalentAspectType.unknown)  WesternEquivalentAspectType? westernEquivalentAspectType,  String? description)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransitAspectResponse() when $default != null:
return $default(_that.pairKey,_that.aspectingPlanet,_that.aspectedPlanet,_that.aspectingSign,_that.aspectedSign,_that.aspectHouse,_that.aspectingRetrograde,_that.aspectedRetrograde,_that.entryAtUtc,_that.exactAtUtc,_that.exitAtUtc,_that.westernEquivalentAspectType,_that.description);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? pairKey, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? aspectingPlanet, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? aspectedPlanet, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? aspectingSign, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? aspectedSign,  int? aspectHouse,  bool? aspectingRetrograde,  bool? aspectedRetrograde,  String? entryAtUtc,  String? exactAtUtc,  String? exitAtUtc, @JsonKey(unknownEnumValue: WesternEquivalentAspectType.unknown)  WesternEquivalentAspectType? westernEquivalentAspectType,  String? description)  $default,) {final _that = this;
switch (_that) {
case _TransitAspectResponse():
return $default(_that.pairKey,_that.aspectingPlanet,_that.aspectedPlanet,_that.aspectingSign,_that.aspectedSign,_that.aspectHouse,_that.aspectingRetrograde,_that.aspectedRetrograde,_that.entryAtUtc,_that.exactAtUtc,_that.exitAtUtc,_that.westernEquivalentAspectType,_that.description);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? pairKey, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? aspectingPlanet, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet? aspectedPlanet, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? aspectingSign, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign? aspectedSign,  int? aspectHouse,  bool? aspectingRetrograde,  bool? aspectedRetrograde,  String? entryAtUtc,  String? exactAtUtc,  String? exitAtUtc, @JsonKey(unknownEnumValue: WesternEquivalentAspectType.unknown)  WesternEquivalentAspectType? westernEquivalentAspectType,  String? description)?  $default,) {final _that = this;
switch (_that) {
case _TransitAspectResponse() when $default != null:
return $default(_that.pairKey,_that.aspectingPlanet,_that.aspectedPlanet,_that.aspectingSign,_that.aspectedSign,_that.aspectHouse,_that.aspectingRetrograde,_that.aspectedRetrograde,_that.entryAtUtc,_that.exactAtUtc,_that.exitAtUtc,_that.westernEquivalentAspectType,_that.description);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TransitAspectResponse implements TransitAspectResponse {
  const _TransitAspectResponse({this.pairKey, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) this.aspectingPlanet, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) this.aspectedPlanet, @JsonKey(unknownEnumValue: ZodiacSign.unknown) this.aspectingSign, @JsonKey(unknownEnumValue: ZodiacSign.unknown) this.aspectedSign, this.aspectHouse, this.aspectingRetrograde, this.aspectedRetrograde, this.entryAtUtc, this.exactAtUtc, this.exitAtUtc, @JsonKey(unknownEnumValue: WesternEquivalentAspectType.unknown) this.westernEquivalentAspectType, this.description});
  factory _TransitAspectResponse.fromJson(Map<String, dynamic> json) => _$TransitAspectResponseFromJson(json);

/// The partner's pair + aspect identity under `pairKey`, e.g.
/// `"Saturn:Venus:7th House"`.
@override final  String? pairKey;
/// The planet casting the aspect, under `aspectingPlanet`. Drishti is
/// directional, so this side is not interchangeable with the other.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet? aspectingPlanet;
/// The planet receiving the aspect, under `aspectedPlanet`.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet? aspectedPlanet;
/// The sign the casting planet occupies, under `aspectingSign`.
@override@JsonKey(unknownEnumValue: ZodiacSign.unknown) final  ZodiacSign? aspectingSign;
/// The sign the receiving planet occupies, under `aspectedSign`.
@override@JsonKey(unknownEnumValue: ZodiacSign.unknown) final  ZodiacSign? aspectedSign;
/// The whole-sign Drishti house under `aspectHouse`, 1–12.
@override final  int? aspectHouse;
/// Whether the casting planet is retrograde, under `aspectingRetrograde`.
@override final  bool? aspectingRetrograde;
/// Whether the receiving planet is retrograde, under `aspectedRetrograde`.
@override final  bool? aspectedRetrograde;
/// When the aspect comes into range, under `entryAtUtc`, as an ISO-8601
/// UTC timestamp; null when the source has no entry time.
@override final  String? entryAtUtc;
/// The exact Drishti moment, under `exactAtUtc`. Drishti-derived, not the
/// exact moment of a degree-based Western aspect. Null when unknown.
@override final  String? exactAtUtc;
/// When the aspect passes out of range, under `exitAtUtc`; null while no
/// exit time is known.
@override final  String? exitAtUtc;
/// The backend's derived Western wording under
/// `westernEquivalentAspectType`.
///
/// `UNKNOWN` is an official wire value. An omitted or null field stays
/// null; Western mode uses neutral "aspects" wording for it.
@override@JsonKey(unknownEnumValue: WesternEquivalentAspectType.unknown) final  WesternEquivalentAspectType? westernEquivalentAspectType;
/// Partner-provided Markdown description under `description`.
@override final  String? description;

/// Create a copy of TransitAspectResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransitAspectResponseCopyWith<_TransitAspectResponse> get copyWith => __$TransitAspectResponseCopyWithImpl<_TransitAspectResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransitAspectResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitAspectResponse&&(identical(other.pairKey, pairKey) || other.pairKey == pairKey)&&(identical(other.aspectingPlanet, aspectingPlanet) || other.aspectingPlanet == aspectingPlanet)&&(identical(other.aspectedPlanet, aspectedPlanet) || other.aspectedPlanet == aspectedPlanet)&&(identical(other.aspectingSign, aspectingSign) || other.aspectingSign == aspectingSign)&&(identical(other.aspectedSign, aspectedSign) || other.aspectedSign == aspectedSign)&&(identical(other.aspectHouse, aspectHouse) || other.aspectHouse == aspectHouse)&&(identical(other.aspectingRetrograde, aspectingRetrograde) || other.aspectingRetrograde == aspectingRetrograde)&&(identical(other.aspectedRetrograde, aspectedRetrograde) || other.aspectedRetrograde == aspectedRetrograde)&&(identical(other.entryAtUtc, entryAtUtc) || other.entryAtUtc == entryAtUtc)&&(identical(other.exactAtUtc, exactAtUtc) || other.exactAtUtc == exactAtUtc)&&(identical(other.exitAtUtc, exitAtUtc) || other.exitAtUtc == exitAtUtc)&&(identical(other.westernEquivalentAspectType, westernEquivalentAspectType) || other.westernEquivalentAspectType == westernEquivalentAspectType)&&(identical(other.description, description) || other.description == description));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,pairKey,aspectingPlanet,aspectedPlanet,aspectingSign,aspectedSign,aspectHouse,aspectingRetrograde,aspectedRetrograde,entryAtUtc,exactAtUtc,exitAtUtc,westernEquivalentAspectType,description);
}

@override
String toString() {
    return 'TransitAspectResponse(pairKey: $pairKey, aspectingPlanet: $aspectingPlanet, aspectedPlanet: $aspectedPlanet, aspectingSign: $aspectingSign, aspectedSign: $aspectedSign, aspectHouse: $aspectHouse, aspectingRetrograde: $aspectingRetrograde, aspectedRetrograde: $aspectedRetrograde, entryAtUtc: $entryAtUtc, exactAtUtc: $exactAtUtc, exitAtUtc: $exitAtUtc, westernEquivalentAspectType: $westernEquivalentAspectType, description: $description)';
}


}

/// @nodoc
abstract mixin class _$TransitAspectResponseCopyWith<$Res> implements $TransitAspectResponseCopyWith<$Res> {
  factory _$TransitAspectResponseCopyWith(_TransitAspectResponse value, $Res Function(_TransitAspectResponse) _then) = __$TransitAspectResponseCopyWithImpl;
@override @useResult
$Res call({
 String? pairKey,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? aspectingPlanet,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet? aspectedPlanet,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? aspectingSign,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign? aspectedSign, int? aspectHouse, bool? aspectingRetrograde, bool? aspectedRetrograde, String? entryAtUtc, String? exactAtUtc, String? exitAtUtc,@JsonKey(unknownEnumValue: WesternEquivalentAspectType.unknown) WesternEquivalentAspectType? westernEquivalentAspectType, String? description
});




}
/// @nodoc
class __$TransitAspectResponseCopyWithImpl<$Res>
    implements _$TransitAspectResponseCopyWith<$Res> {
  __$TransitAspectResponseCopyWithImpl(this._self, this._then);

  final _TransitAspectResponse _self;
  final $Res Function(_TransitAspectResponse) _then;

/// Create a copy of TransitAspectResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pairKey = freezed,Object? aspectingPlanet = freezed,Object? aspectedPlanet = freezed,Object? aspectingSign = freezed,Object? aspectedSign = freezed,Object? aspectHouse = freezed,Object? aspectingRetrograde = freezed,Object? aspectedRetrograde = freezed,Object? entryAtUtc = freezed,Object? exactAtUtc = freezed,Object? exitAtUtc = freezed,Object? westernEquivalentAspectType = freezed,Object? description = freezed,}) {
  return _then(_TransitAspectResponse(
pairKey: freezed == pairKey ? _self.pairKey : pairKey // ignore: cast_nullable_to_non_nullable
as String?,aspectingPlanet: freezed == aspectingPlanet ? _self.aspectingPlanet : aspectingPlanet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,aspectedPlanet: freezed == aspectedPlanet ? _self.aspectedPlanet : aspectedPlanet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet?,aspectingSign: freezed == aspectingSign ? _self.aspectingSign : aspectingSign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,aspectedSign: freezed == aspectedSign ? _self.aspectedSign : aspectedSign // ignore: cast_nullable_to_non_nullable
as ZodiacSign?,aspectHouse: freezed == aspectHouse ? _self.aspectHouse : aspectHouse // ignore: cast_nullable_to_non_nullable
as int?,aspectingRetrograde: freezed == aspectingRetrograde ? _self.aspectingRetrograde : aspectingRetrograde // ignore: cast_nullable_to_non_nullable
as bool?,aspectedRetrograde: freezed == aspectedRetrograde ? _self.aspectedRetrograde : aspectedRetrograde // ignore: cast_nullable_to_non_nullable
as bool?,entryAtUtc: freezed == entryAtUtc ? _self.entryAtUtc : entryAtUtc // ignore: cast_nullable_to_non_nullable
as String?,exactAtUtc: freezed == exactAtUtc ? _self.exactAtUtc : exactAtUtc // ignore: cast_nullable_to_non_nullable
as String?,exitAtUtc: freezed == exitAtUtc ? _self.exitAtUtc : exitAtUtc // ignore: cast_nullable_to_non_nullable
as String?,westernEquivalentAspectType: freezed == westernEquivalentAspectType ? _self.westernEquivalentAspectType : westernEquivalentAspectType // ignore: cast_nullable_to_non_nullable
as WesternEquivalentAspectType?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
