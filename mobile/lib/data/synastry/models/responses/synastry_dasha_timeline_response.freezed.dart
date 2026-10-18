// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'synastry_dasha_timeline_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SynastryDashaEventResponse {

/// Classification of the transit event; unknown values fail fast.
 SynastryDashaEventKind get kind;/// Planet involved in the transit.
 String get planet;/// Event timestamp expressed in UTC.
 String get occursAtUtc;/// Engine-authored event description.
 String get detail;
/// Create a copy of SynastryDashaEventResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryDashaEventResponseCopyWith<SynastryDashaEventResponse> get copyWith => _$SynastryDashaEventResponseCopyWithImpl<SynastryDashaEventResponse>(this as SynastryDashaEventResponse, _$identity);

  /// Serializes this SynastryDashaEventResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SynastryDashaEventResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryDashaEventResponse&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.planet, _this.planet) || other.planet == _this.planet)&&(identical(other.occursAtUtc, _this.occursAtUtc) || other.occursAtUtc == _this.occursAtUtc)&&(identical(other.detail, _this.detail) || other.detail == _this.detail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SynastryDashaEventResponse;
  return Object.hash(runtimeType,_this.kind,_this.planet,_this.occursAtUtc,_this.detail);
}

@override
String toString() {
  final _this = this as SynastryDashaEventResponse;
  return 'SynastryDashaEventResponse(kind: ${_this.kind}, planet: ${_this.planet}, occursAtUtc: ${_this.occursAtUtc}, detail: ${_this.detail})';
}


}

/// @nodoc
abstract mixin class $SynastryDashaEventResponseCopyWith<$Res>  {
  factory $SynastryDashaEventResponseCopyWith(SynastryDashaEventResponse value, $Res Function(SynastryDashaEventResponse) _then) = _$SynastryDashaEventResponseCopyWithImpl;
@useResult
$Res call({
 SynastryDashaEventKind kind, String planet, String occursAtUtc, String detail
});




}
/// @nodoc
class _$SynastryDashaEventResponseCopyWithImpl<$Res>
    implements $SynastryDashaEventResponseCopyWith<$Res> {
  _$SynastryDashaEventResponseCopyWithImpl(this._self, this._then);

  final SynastryDashaEventResponse _self;
  final $Res Function(SynastryDashaEventResponse) _then;

/// Create a copy of SynastryDashaEventResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? planet = null,Object? occursAtUtc = null,Object? detail = null,}) {
  return _then(SynastryDashaEventResponse(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SynastryDashaEventKind,planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as String,occursAtUtc: null == occursAtUtc ? _self.occursAtUtc : occursAtUtc // ignore: cast_nullable_to_non_nullable
as String,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SynastryDashaEventResponse].
extension SynastryDashaEventResponsePatterns on SynastryDashaEventResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryDashaEventResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryDashaEventResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryDashaEventResponse value)  $default,){
final _that = this;
switch (_that) {
case _SynastryDashaEventResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryDashaEventResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryDashaEventResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SynastryDashaEventKind kind,  String planet,  String occursAtUtc,  String detail)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryDashaEventResponse() when $default != null:
return $default(_that.kind,_that.planet,_that.occursAtUtc,_that.detail);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SynastryDashaEventKind kind,  String planet,  String occursAtUtc,  String detail)  $default,) {final _that = this;
switch (_that) {
case _SynastryDashaEventResponse():
return $default(_that.kind,_that.planet,_that.occursAtUtc,_that.detail);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SynastryDashaEventKind kind,  String planet,  String occursAtUtc,  String detail)?  $default,) {final _that = this;
switch (_that) {
case _SynastryDashaEventResponse() when $default != null:
return $default(_that.kind,_that.planet,_that.occursAtUtc,_that.detail);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SynastryDashaEventResponse implements SynastryDashaEventResponse {
  const _SynastryDashaEventResponse({required this.kind, required this.planet, required this.occursAtUtc, required this.detail});
  factory _SynastryDashaEventResponse.fromJson(Map<String, dynamic> json) => _$SynastryDashaEventResponseFromJson(json);

/// Classification of the transit event; unknown values fail fast.
@override final  SynastryDashaEventKind kind;
/// Planet involved in the transit.
@override final  String planet;
/// Event timestamp expressed in UTC.
@override final  String occursAtUtc;
/// Engine-authored event description.
@override final  String detail;

/// Create a copy of SynastryDashaEventResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryDashaEventResponseCopyWith<_SynastryDashaEventResponse> get copyWith => __$SynastryDashaEventResponseCopyWithImpl<_SynastryDashaEventResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SynastryDashaEventResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryDashaEventResponse&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.occursAtUtc, occursAtUtc) || other.occursAtUtc == occursAtUtc)&&(identical(other.detail, detail) || other.detail == detail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,planet,occursAtUtc,detail);
}

@override
String toString() {
    return 'SynastryDashaEventResponse(kind: $kind, planet: $planet, occursAtUtc: $occursAtUtc, detail: $detail)';
}


}

/// @nodoc
abstract mixin class _$SynastryDashaEventResponseCopyWith<$Res> implements $SynastryDashaEventResponseCopyWith<$Res> {
  factory _$SynastryDashaEventResponseCopyWith(_SynastryDashaEventResponse value, $Res Function(_SynastryDashaEventResponse) _then) = __$SynastryDashaEventResponseCopyWithImpl;
@override @useResult
$Res call({
 SynastryDashaEventKind kind, String planet, String occursAtUtc, String detail
});




}
/// @nodoc
class __$SynastryDashaEventResponseCopyWithImpl<$Res>
    implements _$SynastryDashaEventResponseCopyWith<$Res> {
  __$SynastryDashaEventResponseCopyWithImpl(this._self, this._then);

  final _SynastryDashaEventResponse _self;
  final $Res Function(_SynastryDashaEventResponse) _then;

/// Create a copy of SynastryDashaEventResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? planet = null,Object? occursAtUtc = null,Object? detail = null,}) {
  return _then(_SynastryDashaEventResponse(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SynastryDashaEventKind,planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as String,occursAtUtc: null == occursAtUtc ? _self.occursAtUtc : occursAtUtc // ignore: cast_nullable_to_non_nullable
as String,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SynastryDashaSignalsResponse {

/// Relationship signal label for the point.
@JsonKey(fromJson: _stringValue, toJson: _stringValue) String get relationship;/// Strength signal label for the point.
@JsonKey(fromJson: _stringValue, toJson: _stringValue) String get strength;/// Source divisional-chart identifier.
@JsonKey(fromJson: _stringValue, toJson: _stringValue) String get varga;/// Optional count of contributing events.
 int? get eventDensity;
/// Create a copy of SynastryDashaSignalsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryDashaSignalsResponseCopyWith<SynastryDashaSignalsResponse> get copyWith => _$SynastryDashaSignalsResponseCopyWithImpl<SynastryDashaSignalsResponse>(this as SynastryDashaSignalsResponse, _$identity);

  /// Serializes this SynastryDashaSignalsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SynastryDashaSignalsResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryDashaSignalsResponse&&(identical(other.relationship, _this.relationship) || other.relationship == _this.relationship)&&(identical(other.strength, _this.strength) || other.strength == _this.strength)&&(identical(other.varga, _this.varga) || other.varga == _this.varga)&&(identical(other.eventDensity, _this.eventDensity) || other.eventDensity == _this.eventDensity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SynastryDashaSignalsResponse;
  return Object.hash(runtimeType,_this.relationship,_this.strength,_this.varga,_this.eventDensity);
}

@override
String toString() {
  final _this = this as SynastryDashaSignalsResponse;
  return 'SynastryDashaSignalsResponse(relationship: ${_this.relationship}, strength: ${_this.strength}, varga: ${_this.varga}, eventDensity: ${_this.eventDensity})';
}


}

/// @nodoc
abstract mixin class $SynastryDashaSignalsResponseCopyWith<$Res>  {
  factory $SynastryDashaSignalsResponseCopyWith(SynastryDashaSignalsResponse value, $Res Function(SynastryDashaSignalsResponse) _then) = _$SynastryDashaSignalsResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _stringValue, toJson: _stringValue) String relationship,@JsonKey(fromJson: _stringValue, toJson: _stringValue) String strength,@JsonKey(fromJson: _stringValue, toJson: _stringValue) String varga, int? eventDensity
});




}
/// @nodoc
class _$SynastryDashaSignalsResponseCopyWithImpl<$Res>
    implements $SynastryDashaSignalsResponseCopyWith<$Res> {
  _$SynastryDashaSignalsResponseCopyWithImpl(this._self, this._then);

  final SynastryDashaSignalsResponse _self;
  final $Res Function(SynastryDashaSignalsResponse) _then;

/// Create a copy of SynastryDashaSignalsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? relationship = null,Object? strength = null,Object? varga = null,Object? eventDensity = freezed,}) {
  return _then(SynastryDashaSignalsResponse(
relationship: null == relationship ? _self.relationship : relationship // ignore: cast_nullable_to_non_nullable
as String,strength: null == strength ? _self.strength : strength // ignore: cast_nullable_to_non_nullable
as String,varga: null == varga ? _self.varga : varga // ignore: cast_nullable_to_non_nullable
as String,eventDensity: freezed == eventDensity ? _self.eventDensity : eventDensity // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [SynastryDashaSignalsResponse].
extension SynastryDashaSignalsResponsePatterns on SynastryDashaSignalsResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryDashaSignalsResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryDashaSignalsResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryDashaSignalsResponse value)  $default,){
final _that = this;
switch (_that) {
case _SynastryDashaSignalsResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryDashaSignalsResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryDashaSignalsResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _stringValue, toJson: _stringValue)  String relationship, @JsonKey(fromJson: _stringValue, toJson: _stringValue)  String strength, @JsonKey(fromJson: _stringValue, toJson: _stringValue)  String varga,  int? eventDensity)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryDashaSignalsResponse() when $default != null:
return $default(_that.relationship,_that.strength,_that.varga,_that.eventDensity);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _stringValue, toJson: _stringValue)  String relationship, @JsonKey(fromJson: _stringValue, toJson: _stringValue)  String strength, @JsonKey(fromJson: _stringValue, toJson: _stringValue)  String varga,  int? eventDensity)  $default,) {final _that = this;
switch (_that) {
case _SynastryDashaSignalsResponse():
return $default(_that.relationship,_that.strength,_that.varga,_that.eventDensity);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _stringValue, toJson: _stringValue)  String relationship, @JsonKey(fromJson: _stringValue, toJson: _stringValue)  String strength, @JsonKey(fromJson: _stringValue, toJson: _stringValue)  String varga,  int? eventDensity)?  $default,) {final _that = this;
switch (_that) {
case _SynastryDashaSignalsResponse() when $default != null:
return $default(_that.relationship,_that.strength,_that.varga,_that.eventDensity);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SynastryDashaSignalsResponse implements SynastryDashaSignalsResponse {
  const _SynastryDashaSignalsResponse({@JsonKey(fromJson: _stringValue, toJson: _stringValue) required this.relationship, @JsonKey(fromJson: _stringValue, toJson: _stringValue) required this.strength, @JsonKey(fromJson: _stringValue, toJson: _stringValue) required this.varga, this.eventDensity});
  factory _SynastryDashaSignalsResponse.fromJson(Map<String, dynamic> json) => _$SynastryDashaSignalsResponseFromJson(json);

/// Relationship signal label for the point.
@override@JsonKey(fromJson: _stringValue, toJson: _stringValue) final  String relationship;
/// Strength signal label for the point.
@override@JsonKey(fromJson: _stringValue, toJson: _stringValue) final  String strength;
/// Source divisional-chart identifier.
@override@JsonKey(fromJson: _stringValue, toJson: _stringValue) final  String varga;
/// Optional count of contributing events.
@override final  int? eventDensity;

/// Create a copy of SynastryDashaSignalsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryDashaSignalsResponseCopyWith<_SynastryDashaSignalsResponse> get copyWith => __$SynastryDashaSignalsResponseCopyWithImpl<_SynastryDashaSignalsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SynastryDashaSignalsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryDashaSignalsResponse&&(identical(other.relationship, relationship) || other.relationship == relationship)&&(identical(other.strength, strength) || other.strength == strength)&&(identical(other.varga, varga) || other.varga == varga)&&(identical(other.eventDensity, eventDensity) || other.eventDensity == eventDensity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,relationship,strength,varga,eventDensity);
}

@override
String toString() {
    return 'SynastryDashaSignalsResponse(relationship: $relationship, strength: $strength, varga: $varga, eventDensity: $eventDensity)';
}


}

/// @nodoc
abstract mixin class _$SynastryDashaSignalsResponseCopyWith<$Res> implements $SynastryDashaSignalsResponseCopyWith<$Res> {
  factory _$SynastryDashaSignalsResponseCopyWith(_SynastryDashaSignalsResponse value, $Res Function(_SynastryDashaSignalsResponse) _then) = __$SynastryDashaSignalsResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _stringValue, toJson: _stringValue) String relationship,@JsonKey(fromJson: _stringValue, toJson: _stringValue) String strength,@JsonKey(fromJson: _stringValue, toJson: _stringValue) String varga, int? eventDensity
});




}
/// @nodoc
class __$SynastryDashaSignalsResponseCopyWithImpl<$Res>
    implements _$SynastryDashaSignalsResponseCopyWith<$Res> {
  __$SynastryDashaSignalsResponseCopyWithImpl(this._self, this._then);

  final _SynastryDashaSignalsResponse _self;
  final $Res Function(_SynastryDashaSignalsResponse) _then;

/// Create a copy of SynastryDashaSignalsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? relationship = null,Object? strength = null,Object? varga = null,Object? eventDensity = freezed,}) {
  return _then(_SynastryDashaSignalsResponse(
relationship: null == relationship ? _self.relationship : relationship // ignore: cast_nullable_to_non_nullable
as String,strength: null == strength ? _self.strength : strength // ignore: cast_nullable_to_non_nullable
as String,varga: null == varga ? _self.varga : varga // ignore: cast_nullable_to_non_nullable
as String,eventDensity: freezed == eventDensity ? _self.eventDensity : eventDensity // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$SynastryDashaPointResponse {

/// First date of this point's range (YYYY-MM-DD).
 String get startDate;/// Last date of this point's range (YYYY-MM-DD).
 String get endDate;/// Date selected as representative of the range.
 String get representativeDate;/// Partner A's major dasha ruler; unknown identifiers use a display fallback.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet get mahaLordA;/// Partner A's subperiod ruler; unknown identifiers use a display fallback.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet get antarLordA;/// Partner A's nested ruler; unknown identifiers use a display fallback.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet get pratyantarLordA;/// Partner B's major dasha ruler; unknown identifiers use a display fallback.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet get mahaLordB;/// Partner B's subperiod ruler; unknown identifiers use a display fallback.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet get antarLordB;/// Partner B's nested ruler; unknown identifiers use a display fallback.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet get pratyantarLordB;/// Supportive, neutral or caution classification; unknown values fail.
 SynastryDashaTag get tag;/// Engine-calculated point score.
 num get score;/// Signals associated with this point.
 SynastryDashaSignalsResponse get signals;/// Localized engine explanation; absent or null for older saved timelines.
 String? get meaning;/// Optional contributing event list.
 List<SynastryDashaEventResponse>? get events;
/// Create a copy of SynastryDashaPointResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryDashaPointResponseCopyWith<SynastryDashaPointResponse> get copyWith => _$SynastryDashaPointResponseCopyWithImpl<SynastryDashaPointResponse>(this as SynastryDashaPointResponse, _$identity);

  /// Serializes this SynastryDashaPointResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SynastryDashaPointResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryDashaPointResponse&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.representativeDate, _this.representativeDate) || other.representativeDate == _this.representativeDate)&&(identical(other.mahaLordA, _this.mahaLordA) || other.mahaLordA == _this.mahaLordA)&&(identical(other.antarLordA, _this.antarLordA) || other.antarLordA == _this.antarLordA)&&(identical(other.pratyantarLordA, _this.pratyantarLordA) || other.pratyantarLordA == _this.pratyantarLordA)&&(identical(other.mahaLordB, _this.mahaLordB) || other.mahaLordB == _this.mahaLordB)&&(identical(other.antarLordB, _this.antarLordB) || other.antarLordB == _this.antarLordB)&&(identical(other.pratyantarLordB, _this.pratyantarLordB) || other.pratyantarLordB == _this.pratyantarLordB)&&(identical(other.tag, _this.tag) || other.tag == _this.tag)&&(identical(other.score, _this.score) || other.score == _this.score)&&(identical(other.signals, _this.signals) || other.signals == _this.signals)&&(identical(other.meaning, _this.meaning) || other.meaning == _this.meaning)&&const DeepCollectionEquality().equals(other.events, _this.events));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SynastryDashaPointResponse;
  return Object.hash(runtimeType,_this.startDate,_this.endDate,_this.representativeDate,_this.mahaLordA,_this.antarLordA,_this.pratyantarLordA,_this.mahaLordB,_this.antarLordB,_this.pratyantarLordB,_this.tag,_this.score,_this.signals,_this.meaning,const DeepCollectionEquality().hash(_this.events));
}

@override
String toString() {
  final _this = this as SynastryDashaPointResponse;
  return 'SynastryDashaPointResponse(startDate: ${_this.startDate}, endDate: ${_this.endDate}, representativeDate: ${_this.representativeDate}, mahaLordA: ${_this.mahaLordA}, antarLordA: ${_this.antarLordA}, pratyantarLordA: ${_this.pratyantarLordA}, mahaLordB: ${_this.mahaLordB}, antarLordB: ${_this.antarLordB}, pratyantarLordB: ${_this.pratyantarLordB}, tag: ${_this.tag}, score: ${_this.score}, signals: ${_this.signals}, meaning: ${_this.meaning}, events: ${_this.events})';
}


}

/// @nodoc
abstract mixin class $SynastryDashaPointResponseCopyWith<$Res>  {
  factory $SynastryDashaPointResponseCopyWith(SynastryDashaPointResponse value, $Res Function(SynastryDashaPointResponse) _then) = _$SynastryDashaPointResponseCopyWithImpl;
@useResult
$Res call({
 String startDate, String endDate, String representativeDate,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet mahaLordA,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet antarLordA,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet pratyantarLordA,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet mahaLordB,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet antarLordB,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet pratyantarLordB, SynastryDashaTag tag, num score, SynastryDashaSignalsResponse signals, String? meaning, List<SynastryDashaEventResponse>? events
});


$SynastryDashaSignalsResponseCopyWith<$Res> get signals;

}
/// @nodoc
class _$SynastryDashaPointResponseCopyWithImpl<$Res>
    implements $SynastryDashaPointResponseCopyWith<$Res> {
  _$SynastryDashaPointResponseCopyWithImpl(this._self, this._then);

  final SynastryDashaPointResponse _self;
  final $Res Function(SynastryDashaPointResponse) _then;

/// Create a copy of SynastryDashaPointResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? startDate = null,Object? endDate = null,Object? representativeDate = null,Object? mahaLordA = null,Object? antarLordA = null,Object? pratyantarLordA = null,Object? mahaLordB = null,Object? antarLordB = null,Object? pratyantarLordB = null,Object? tag = null,Object? score = null,Object? signals = null,Object? meaning = freezed,Object? events = freezed,}) {
  return _then(SynastryDashaPointResponse(
startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String,representativeDate: null == representativeDate ? _self.representativeDate : representativeDate // ignore: cast_nullable_to_non_nullable
as String,mahaLordA: null == mahaLordA ? _self.mahaLordA : mahaLordA // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,antarLordA: null == antarLordA ? _self.antarLordA : antarLordA // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,pratyantarLordA: null == pratyantarLordA ? _self.pratyantarLordA : pratyantarLordA // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,mahaLordB: null == mahaLordB ? _self.mahaLordB : mahaLordB // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,antarLordB: null == antarLordB ? _self.antarLordB : antarLordB // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,pratyantarLordB: null == pratyantarLordB ? _self.pratyantarLordB : pratyantarLordB // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,tag: null == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as SynastryDashaTag,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as num,signals: null == signals ? _self.signals : signals // ignore: cast_nullable_to_non_nullable
as SynastryDashaSignalsResponse,meaning: freezed == meaning ? _self.meaning : meaning // ignore: cast_nullable_to_non_nullable
as String?,events: freezed == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<SynastryDashaEventResponse>?,
  ));
}
/// Create a copy of SynastryDashaPointResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SynastryDashaSignalsResponseCopyWith<$Res> get signals {
  
  return $SynastryDashaSignalsResponseCopyWith<$Res>(_self.signals, (value) {
    return _then(_self.copyWith(signals: value));
  });
}
}


/// Adds pattern-matching-related methods to [SynastryDashaPointResponse].
extension SynastryDashaPointResponsePatterns on SynastryDashaPointResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryDashaPointResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryDashaPointResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryDashaPointResponse value)  $default,){
final _that = this;
switch (_that) {
case _SynastryDashaPointResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryDashaPointResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryDashaPointResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String startDate,  String endDate,  String representativeDate, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet mahaLordA, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet antarLordA, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet pratyantarLordA, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet mahaLordB, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet antarLordB, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet pratyantarLordB,  SynastryDashaTag tag,  num score,  SynastryDashaSignalsResponse signals,  String? meaning,  List<SynastryDashaEventResponse>? events)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryDashaPointResponse() when $default != null:
return $default(_that.startDate,_that.endDate,_that.representativeDate,_that.mahaLordA,_that.antarLordA,_that.pratyantarLordA,_that.mahaLordB,_that.antarLordB,_that.pratyantarLordB,_that.tag,_that.score,_that.signals,_that.meaning,_that.events);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String startDate,  String endDate,  String representativeDate, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet mahaLordA, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet antarLordA, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet pratyantarLordA, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet mahaLordB, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet antarLordB, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet pratyantarLordB,  SynastryDashaTag tag,  num score,  SynastryDashaSignalsResponse signals,  String? meaning,  List<SynastryDashaEventResponse>? events)  $default,) {final _that = this;
switch (_that) {
case _SynastryDashaPointResponse():
return $default(_that.startDate,_that.endDate,_that.representativeDate,_that.mahaLordA,_that.antarLordA,_that.pratyantarLordA,_that.mahaLordB,_that.antarLordB,_that.pratyantarLordB,_that.tag,_that.score,_that.signals,_that.meaning,_that.events);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String startDate,  String endDate,  String representativeDate, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet mahaLordA, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet antarLordA, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet pratyantarLordA, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet mahaLordB, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet antarLordB, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet pratyantarLordB,  SynastryDashaTag tag,  num score,  SynastryDashaSignalsResponse signals,  String? meaning,  List<SynastryDashaEventResponse>? events)?  $default,) {final _that = this;
switch (_that) {
case _SynastryDashaPointResponse() when $default != null:
return $default(_that.startDate,_that.endDate,_that.representativeDate,_that.mahaLordA,_that.antarLordA,_that.pratyantarLordA,_that.mahaLordB,_that.antarLordB,_that.pratyantarLordB,_that.tag,_that.score,_that.signals,_that.meaning,_that.events);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SynastryDashaPointResponse implements SynastryDashaPointResponse {
  const _SynastryDashaPointResponse({required this.startDate, required this.endDate, required this.representativeDate, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) required this.mahaLordA, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) required this.antarLordA, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) required this.pratyantarLordA, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) required this.mahaLordB, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) required this.antarLordB, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) required this.pratyantarLordB, required this.tag, required this.score, required this.signals, this.meaning,  List<SynastryDashaEventResponse>? events}): _events = events;
  factory _SynastryDashaPointResponse.fromJson(Map<String, dynamic> json) => _$SynastryDashaPointResponseFromJson(json);

/// First date of this point's range (YYYY-MM-DD).
@override final  String startDate;
/// Last date of this point's range (YYYY-MM-DD).
@override final  String endDate;
/// Date selected as representative of the range.
@override final  String representativeDate;
/// Partner A's major dasha ruler; unknown identifiers use a display fallback.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet mahaLordA;
/// Partner A's subperiod ruler; unknown identifiers use a display fallback.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet antarLordA;
/// Partner A's nested ruler; unknown identifiers use a display fallback.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet pratyantarLordA;
/// Partner B's major dasha ruler; unknown identifiers use a display fallback.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet mahaLordB;
/// Partner B's subperiod ruler; unknown identifiers use a display fallback.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet antarLordB;
/// Partner B's nested ruler; unknown identifiers use a display fallback.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet pratyantarLordB;
/// Supportive, neutral or caution classification; unknown values fail.
@override final  SynastryDashaTag tag;
/// Engine-calculated point score.
@override final  num score;
/// Signals associated with this point.
@override final  SynastryDashaSignalsResponse signals;
/// Localized engine explanation; absent or null for older saved timelines.
@override final  String? meaning;
/// Optional contributing event list.
 final  List<SynastryDashaEventResponse>? _events;
/// Optional contributing event list.
@override List<SynastryDashaEventResponse>? get events {
  final value = _events;
  if (value == null) return null;
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of SynastryDashaPointResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryDashaPointResponseCopyWith<_SynastryDashaPointResponse> get copyWith => __$SynastryDashaPointResponseCopyWithImpl<_SynastryDashaPointResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SynastryDashaPointResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryDashaPointResponse&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.representativeDate, representativeDate) || other.representativeDate == representativeDate)&&(identical(other.mahaLordA, mahaLordA) || other.mahaLordA == mahaLordA)&&(identical(other.antarLordA, antarLordA) || other.antarLordA == antarLordA)&&(identical(other.pratyantarLordA, pratyantarLordA) || other.pratyantarLordA == pratyantarLordA)&&(identical(other.mahaLordB, mahaLordB) || other.mahaLordB == mahaLordB)&&(identical(other.antarLordB, antarLordB) || other.antarLordB == antarLordB)&&(identical(other.pratyantarLordB, pratyantarLordB) || other.pratyantarLordB == pratyantarLordB)&&(identical(other.tag, tag) || other.tag == tag)&&(identical(other.score, score) || other.score == score)&&(identical(other.signals, signals) || other.signals == signals)&&(identical(other.meaning, meaning) || other.meaning == meaning)&&const DeepCollectionEquality().equals(other.events, _events));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,startDate,endDate,representativeDate,mahaLordA,antarLordA,pratyantarLordA,mahaLordB,antarLordB,pratyantarLordB,tag,score,signals,meaning,const DeepCollectionEquality().hash(_events));
}

@override
String toString() {
    return 'SynastryDashaPointResponse(startDate: $startDate, endDate: $endDate, representativeDate: $representativeDate, mahaLordA: $mahaLordA, antarLordA: $antarLordA, pratyantarLordA: $pratyantarLordA, mahaLordB: $mahaLordB, antarLordB: $antarLordB, pratyantarLordB: $pratyantarLordB, tag: $tag, score: $score, signals: $signals, meaning: $meaning, events: $events)';
}


}

/// @nodoc
abstract mixin class _$SynastryDashaPointResponseCopyWith<$Res> implements $SynastryDashaPointResponseCopyWith<$Res> {
  factory _$SynastryDashaPointResponseCopyWith(_SynastryDashaPointResponse value, $Res Function(_SynastryDashaPointResponse) _then) = __$SynastryDashaPointResponseCopyWithImpl;
@override @useResult
$Res call({
 String startDate, String endDate, String representativeDate,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet mahaLordA,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet antarLordA,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet pratyantarLordA,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet mahaLordB,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet antarLordB,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet pratyantarLordB, SynastryDashaTag tag, num score, SynastryDashaSignalsResponse signals, String? meaning, List<SynastryDashaEventResponse>? events
});


@override $SynastryDashaSignalsResponseCopyWith<$Res> get signals;

}
/// @nodoc
class __$SynastryDashaPointResponseCopyWithImpl<$Res>
    implements _$SynastryDashaPointResponseCopyWith<$Res> {
  __$SynastryDashaPointResponseCopyWithImpl(this._self, this._then);

  final _SynastryDashaPointResponse _self;
  final $Res Function(_SynastryDashaPointResponse) _then;

/// Create a copy of SynastryDashaPointResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? startDate = null,Object? endDate = null,Object? representativeDate = null,Object? mahaLordA = null,Object? antarLordA = null,Object? pratyantarLordA = null,Object? mahaLordB = null,Object? antarLordB = null,Object? pratyantarLordB = null,Object? tag = null,Object? score = null,Object? signals = null,Object? meaning = freezed,Object? events = freezed,}) {
  return _then(_SynastryDashaPointResponse(
startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as String,representativeDate: null == representativeDate ? _self.representativeDate : representativeDate // ignore: cast_nullable_to_non_nullable
as String,mahaLordA: null == mahaLordA ? _self.mahaLordA : mahaLordA // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,antarLordA: null == antarLordA ? _self.antarLordA : antarLordA // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,pratyantarLordA: null == pratyantarLordA ? _self.pratyantarLordA : pratyantarLordA // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,mahaLordB: null == mahaLordB ? _self.mahaLordB : mahaLordB // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,antarLordB: null == antarLordB ? _self.antarLordB : antarLordB // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,pratyantarLordB: null == pratyantarLordB ? _self.pratyantarLordB : pratyantarLordB // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,tag: null == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as SynastryDashaTag,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as num,signals: null == signals ? _self.signals : signals // ignore: cast_nullable_to_non_nullable
as SynastryDashaSignalsResponse,meaning: freezed == meaning ? _self.meaning : meaning // ignore: cast_nullable_to_non_nullable
as String?,events: freezed == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<SynastryDashaEventResponse>?,
  ));
}

/// Create a copy of SynastryDashaPointResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SynastryDashaSignalsResponseCopyWith<$Res> get signals {
  
  return $SynastryDashaSignalsResponseCopyWith<$Res>(_self.signals, (value) {
    return _then(_self.copyWith(signals: value));
  });
}
}


/// @nodoc
mixin _$SynastryDashaTimelineResponse {

/// Requested `1y`, `3y`, or `7y` selection; unknown values fail fast.
 SynastryWindowPreset get windowPreset;/// Yearly or monthly aggregation from the engine; unknown values fail.
 SynastryDashaGranularity get granularity;/// Calendar anchor selected by the engine.
 String get anchorDate;/// Real timeline start date, never inferred from the preset.
 String get from;/// Real timeline end date, never inferred from the preset.
 String get to;/// Chronological timeline points.
 List<SynastryDashaPointResponse> get points;/// Number of merged points when returned by the engine.
 int? get mergedCount;
/// Create a copy of SynastryDashaTimelineResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryDashaTimelineResponseCopyWith<SynastryDashaTimelineResponse> get copyWith => _$SynastryDashaTimelineResponseCopyWithImpl<SynastryDashaTimelineResponse>(this as SynastryDashaTimelineResponse, _$identity);

  /// Serializes this SynastryDashaTimelineResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SynastryDashaTimelineResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryDashaTimelineResponse&&(identical(other.windowPreset, _this.windowPreset) || other.windowPreset == _this.windowPreset)&&(identical(other.granularity, _this.granularity) || other.granularity == _this.granularity)&&(identical(other.anchorDate, _this.anchorDate) || other.anchorDate == _this.anchorDate)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to)&&const DeepCollectionEquality().equals(other.points, _this.points)&&(identical(other.mergedCount, _this.mergedCount) || other.mergedCount == _this.mergedCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SynastryDashaTimelineResponse;
  return Object.hash(runtimeType,_this.windowPreset,_this.granularity,_this.anchorDate,_this.from,_this.to,const DeepCollectionEquality().hash(_this.points),_this.mergedCount);
}

@override
String toString() {
  final _this = this as SynastryDashaTimelineResponse;
  return 'SynastryDashaTimelineResponse(windowPreset: ${_this.windowPreset}, granularity: ${_this.granularity}, anchorDate: ${_this.anchorDate}, from: ${_this.from}, to: ${_this.to}, points: ${_this.points}, mergedCount: ${_this.mergedCount})';
}


}

/// @nodoc
abstract mixin class $SynastryDashaTimelineResponseCopyWith<$Res>  {
  factory $SynastryDashaTimelineResponseCopyWith(SynastryDashaTimelineResponse value, $Res Function(SynastryDashaTimelineResponse) _then) = _$SynastryDashaTimelineResponseCopyWithImpl;
@useResult
$Res call({
 SynastryWindowPreset windowPreset, SynastryDashaGranularity granularity, String anchorDate, String from, String to, List<SynastryDashaPointResponse> points, int? mergedCount
});




}
/// @nodoc
class _$SynastryDashaTimelineResponseCopyWithImpl<$Res>
    implements $SynastryDashaTimelineResponseCopyWith<$Res> {
  _$SynastryDashaTimelineResponseCopyWithImpl(this._self, this._then);

  final SynastryDashaTimelineResponse _self;
  final $Res Function(SynastryDashaTimelineResponse) _then;

/// Create a copy of SynastryDashaTimelineResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? windowPreset = null,Object? granularity = null,Object? anchorDate = null,Object? from = null,Object? to = null,Object? points = null,Object? mergedCount = freezed,}) {
  return _then(SynastryDashaTimelineResponse(
windowPreset: null == windowPreset ? _self.windowPreset : windowPreset // ignore: cast_nullable_to_non_nullable
as SynastryWindowPreset,granularity: null == granularity ? _self.granularity : granularity // ignore: cast_nullable_to_non_nullable
as SynastryDashaGranularity,anchorDate: null == anchorDate ? _self.anchorDate : anchorDate // ignore: cast_nullable_to_non_nullable
as String,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as List<SynastryDashaPointResponse>,mergedCount: freezed == mergedCount ? _self.mergedCount : mergedCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [SynastryDashaTimelineResponse].
extension SynastryDashaTimelineResponsePatterns on SynastryDashaTimelineResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryDashaTimelineResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryDashaTimelineResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryDashaTimelineResponse value)  $default,){
final _that = this;
switch (_that) {
case _SynastryDashaTimelineResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryDashaTimelineResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryDashaTimelineResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SynastryWindowPreset windowPreset,  SynastryDashaGranularity granularity,  String anchorDate,  String from,  String to,  List<SynastryDashaPointResponse> points,  int? mergedCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryDashaTimelineResponse() when $default != null:
return $default(_that.windowPreset,_that.granularity,_that.anchorDate,_that.from,_that.to,_that.points,_that.mergedCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SynastryWindowPreset windowPreset,  SynastryDashaGranularity granularity,  String anchorDate,  String from,  String to,  List<SynastryDashaPointResponse> points,  int? mergedCount)  $default,) {final _that = this;
switch (_that) {
case _SynastryDashaTimelineResponse():
return $default(_that.windowPreset,_that.granularity,_that.anchorDate,_that.from,_that.to,_that.points,_that.mergedCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SynastryWindowPreset windowPreset,  SynastryDashaGranularity granularity,  String anchorDate,  String from,  String to,  List<SynastryDashaPointResponse> points,  int? mergedCount)?  $default,) {final _that = this;
switch (_that) {
case _SynastryDashaTimelineResponse() when $default != null:
return $default(_that.windowPreset,_that.granularity,_that.anchorDate,_that.from,_that.to,_that.points,_that.mergedCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SynastryDashaTimelineResponse implements SynastryDashaTimelineResponse {
  const _SynastryDashaTimelineResponse({required this.windowPreset, required this.granularity, required this.anchorDate, required this.from, required this.to, required  List<SynastryDashaPointResponse> points, this.mergedCount}): _points = points;
  factory _SynastryDashaTimelineResponse.fromJson(Map<String, dynamic> json) => _$SynastryDashaTimelineResponseFromJson(json);

/// Requested `1y`, `3y`, or `7y` selection; unknown values fail fast.
@override final  SynastryWindowPreset windowPreset;
/// Yearly or monthly aggregation from the engine; unknown values fail.
@override final  SynastryDashaGranularity granularity;
/// Calendar anchor selected by the engine.
@override final  String anchorDate;
/// Real timeline start date, never inferred from the preset.
@override final  String from;
/// Real timeline end date, never inferred from the preset.
@override final  String to;
/// Chronological timeline points.
 final  List<SynastryDashaPointResponse> _points;
/// Chronological timeline points.
@override List<SynastryDashaPointResponse> get points {
  if (_points is EqualUnmodifiableListView) return _points;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_points);
}

/// Number of merged points when returned by the engine.
@override final  int? mergedCount;

/// Create a copy of SynastryDashaTimelineResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryDashaTimelineResponseCopyWith<_SynastryDashaTimelineResponse> get copyWith => __$SynastryDashaTimelineResponseCopyWithImpl<_SynastryDashaTimelineResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SynastryDashaTimelineResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryDashaTimelineResponse&&(identical(other.windowPreset, windowPreset) || other.windowPreset == windowPreset)&&(identical(other.granularity, granularity) || other.granularity == granularity)&&(identical(other.anchorDate, anchorDate) || other.anchorDate == anchorDate)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&const DeepCollectionEquality().equals(other.points, _points)&&(identical(other.mergedCount, mergedCount) || other.mergedCount == mergedCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,windowPreset,granularity,anchorDate,from,to,const DeepCollectionEquality().hash(_points),mergedCount);
}

@override
String toString() {
    return 'SynastryDashaTimelineResponse(windowPreset: $windowPreset, granularity: $granularity, anchorDate: $anchorDate, from: $from, to: $to, points: $points, mergedCount: $mergedCount)';
}


}

/// @nodoc
abstract mixin class _$SynastryDashaTimelineResponseCopyWith<$Res> implements $SynastryDashaTimelineResponseCopyWith<$Res> {
  factory _$SynastryDashaTimelineResponseCopyWith(_SynastryDashaTimelineResponse value, $Res Function(_SynastryDashaTimelineResponse) _then) = __$SynastryDashaTimelineResponseCopyWithImpl;
@override @useResult
$Res call({
 SynastryWindowPreset windowPreset, SynastryDashaGranularity granularity, String anchorDate, String from, String to, List<SynastryDashaPointResponse> points, int? mergedCount
});




}
/// @nodoc
class __$SynastryDashaTimelineResponseCopyWithImpl<$Res>
    implements _$SynastryDashaTimelineResponseCopyWith<$Res> {
  __$SynastryDashaTimelineResponseCopyWithImpl(this._self, this._then);

  final _SynastryDashaTimelineResponse _self;
  final $Res Function(_SynastryDashaTimelineResponse) _then;

/// Create a copy of SynastryDashaTimelineResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? windowPreset = null,Object? granularity = null,Object? anchorDate = null,Object? from = null,Object? to = null,Object? points = null,Object? mergedCount = freezed,}) {
  return _then(_SynastryDashaTimelineResponse(
windowPreset: null == windowPreset ? _self.windowPreset : windowPreset // ignore: cast_nullable_to_non_nullable
as SynastryWindowPreset,granularity: null == granularity ? _self.granularity : granularity // ignore: cast_nullable_to_non_nullable
as SynastryDashaGranularity,anchorDate: null == anchorDate ? _self.anchorDate : anchorDate // ignore: cast_nullable_to_non_nullable
as String,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self._points : points // ignore: cast_nullable_to_non_nullable
as List<SynastryDashaPointResponse>,mergedCount: freezed == mergedCount ? _self.mergedCount : mergedCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
