// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'upcoming_transit_why_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpcomingTransitWhyResponse {

/// Calculation vocabulary under `mode`: `western` or `vedic`.
 AstrologyMode get mode;/// All transiting bodies under `transit`, in partner order.
 List<UpcomingTransitFactResponse> get transit;/// Current period lords and their natal houses under `dashaPeriods`.
 List<UpcomingTransitDashaPeriodResponse> get dashaPeriods;/// Direct/indirect period links under `matches`; empty for no resonance.
 List<UpcomingTransitMatchResponse> get matches;/// Strongest link under `primaryMatch`; absent when none matched.
 UpcomingTransitMatchResponse? get primaryMatch;/// Partner-authored labels for affected houses under `houseThemes`.
 List<UpcomingTransitHouseThemeResponse> get houseThemes;
/// Create a copy of UpcomingTransitWhyResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpcomingTransitWhyResponseCopyWith<UpcomingTransitWhyResponse> get copyWith => _$UpcomingTransitWhyResponseCopyWithImpl<UpcomingTransitWhyResponse>(this as UpcomingTransitWhyResponse, _$identity);

  /// Serializes this UpcomingTransitWhyResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpcomingTransitWhyResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpcomingTransitWhyResponse&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&const DeepCollectionEquality().equals(other.transit, _this.transit)&&const DeepCollectionEquality().equals(other.dashaPeriods, _this.dashaPeriods)&&const DeepCollectionEquality().equals(other.matches, _this.matches)&&(identical(other.primaryMatch, _this.primaryMatch) || other.primaryMatch == _this.primaryMatch)&&const DeepCollectionEquality().equals(other.houseThemes, _this.houseThemes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpcomingTransitWhyResponse;
  return Object.hash(runtimeType,_this.mode,const DeepCollectionEquality().hash(_this.transit),const DeepCollectionEquality().hash(_this.dashaPeriods),const DeepCollectionEquality().hash(_this.matches),_this.primaryMatch,const DeepCollectionEquality().hash(_this.houseThemes));
}

@override
String toString() {
  final _this = this as UpcomingTransitWhyResponse;
  return 'UpcomingTransitWhyResponse(mode: ${_this.mode}, transit: ${_this.transit}, dashaPeriods: ${_this.dashaPeriods}, matches: ${_this.matches}, primaryMatch: ${_this.primaryMatch}, houseThemes: ${_this.houseThemes})';
}


}

/// @nodoc
abstract mixin class $UpcomingTransitWhyResponseCopyWith<$Res>  {
  factory $UpcomingTransitWhyResponseCopyWith(UpcomingTransitWhyResponse value, $Res Function(UpcomingTransitWhyResponse) _then) = _$UpcomingTransitWhyResponseCopyWithImpl;
@useResult
$Res call({
 AstrologyMode mode, List<UpcomingTransitFactResponse> transit, List<UpcomingTransitDashaPeriodResponse> dashaPeriods, List<UpcomingTransitMatchResponse> matches, UpcomingTransitMatchResponse? primaryMatch, List<UpcomingTransitHouseThemeResponse> houseThemes
});


$UpcomingTransitMatchResponseCopyWith<$Res>? get primaryMatch;

}
/// @nodoc
class _$UpcomingTransitWhyResponseCopyWithImpl<$Res>
    implements $UpcomingTransitWhyResponseCopyWith<$Res> {
  _$UpcomingTransitWhyResponseCopyWithImpl(this._self, this._then);

  final UpcomingTransitWhyResponse _self;
  final $Res Function(UpcomingTransitWhyResponse) _then;

/// Create a copy of UpcomingTransitWhyResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? transit = null,Object? dashaPeriods = null,Object? matches = null,Object? primaryMatch = freezed,Object? houseThemes = null,}) {
  return _then(UpcomingTransitWhyResponse(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,transit: null == transit ? _self.transit : transit // ignore: cast_nullable_to_non_nullable
as List<UpcomingTransitFactResponse>,dashaPeriods: null == dashaPeriods ? _self.dashaPeriods : dashaPeriods // ignore: cast_nullable_to_non_nullable
as List<UpcomingTransitDashaPeriodResponse>,matches: null == matches ? _self.matches : matches // ignore: cast_nullable_to_non_nullable
as List<UpcomingTransitMatchResponse>,primaryMatch: freezed == primaryMatch ? _self.primaryMatch : primaryMatch // ignore: cast_nullable_to_non_nullable
as UpcomingTransitMatchResponse?,houseThemes: null == houseThemes ? _self.houseThemes : houseThemes // ignore: cast_nullable_to_non_nullable
as List<UpcomingTransitHouseThemeResponse>,
  ));
}
/// Create a copy of UpcomingTransitWhyResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UpcomingTransitMatchResponseCopyWith<$Res>? get primaryMatch {
    if (_self.primaryMatch == null) {
    return null;
  }

  return $UpcomingTransitMatchResponseCopyWith<$Res>(_self.primaryMatch!, (value) {
    return _then(_self.copyWith(primaryMatch: value));
  });
}
}


/// Adds pattern-matching-related methods to [UpcomingTransitWhyResponse].
extension UpcomingTransitWhyResponsePatterns on UpcomingTransitWhyResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpcomingTransitWhyResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpcomingTransitWhyResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpcomingTransitWhyResponse value)  $default,){
final _that = this;
switch (_that) {
case _UpcomingTransitWhyResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpcomingTransitWhyResponse value)?  $default,){
final _that = this;
switch (_that) {
case _UpcomingTransitWhyResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AstrologyMode mode,  List<UpcomingTransitFactResponse> transit,  List<UpcomingTransitDashaPeriodResponse> dashaPeriods,  List<UpcomingTransitMatchResponse> matches,  UpcomingTransitMatchResponse? primaryMatch,  List<UpcomingTransitHouseThemeResponse> houseThemes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpcomingTransitWhyResponse() when $default != null:
return $default(_that.mode,_that.transit,_that.dashaPeriods,_that.matches,_that.primaryMatch,_that.houseThemes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AstrologyMode mode,  List<UpcomingTransitFactResponse> transit,  List<UpcomingTransitDashaPeriodResponse> dashaPeriods,  List<UpcomingTransitMatchResponse> matches,  UpcomingTransitMatchResponse? primaryMatch,  List<UpcomingTransitHouseThemeResponse> houseThemes)  $default,) {final _that = this;
switch (_that) {
case _UpcomingTransitWhyResponse():
return $default(_that.mode,_that.transit,_that.dashaPeriods,_that.matches,_that.primaryMatch,_that.houseThemes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AstrologyMode mode,  List<UpcomingTransitFactResponse> transit,  List<UpcomingTransitDashaPeriodResponse> dashaPeriods,  List<UpcomingTransitMatchResponse> matches,  UpcomingTransitMatchResponse? primaryMatch,  List<UpcomingTransitHouseThemeResponse> houseThemes)?  $default,) {final _that = this;
switch (_that) {
case _UpcomingTransitWhyResponse() when $default != null:
return $default(_that.mode,_that.transit,_that.dashaPeriods,_that.matches,_that.primaryMatch,_that.houseThemes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpcomingTransitWhyResponse implements UpcomingTransitWhyResponse {
  const _UpcomingTransitWhyResponse({required this.mode,  List<UpcomingTransitFactResponse> transit = const <UpcomingTransitFactResponse>[],  List<UpcomingTransitDashaPeriodResponse> dashaPeriods = const <UpcomingTransitDashaPeriodResponse>[],  List<UpcomingTransitMatchResponse> matches = const <UpcomingTransitMatchResponse>[], this.primaryMatch,  List<UpcomingTransitHouseThemeResponse> houseThemes = const <UpcomingTransitHouseThemeResponse>[]}): _transit = transit,_dashaPeriods = dashaPeriods,_matches = matches,_houseThemes = houseThemes;
  factory _UpcomingTransitWhyResponse.fromJson(Map<String, dynamic> json) => _$UpcomingTransitWhyResponseFromJson(json);

/// Calculation vocabulary under `mode`: `western` or `vedic`.
@override final  AstrologyMode mode;
/// All transiting bodies under `transit`, in partner order.
 final  List<UpcomingTransitFactResponse> _transit;
/// All transiting bodies under `transit`, in partner order.
@override@JsonKey() List<UpcomingTransitFactResponse> get transit {
  if (_transit is EqualUnmodifiableListView) return _transit;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_transit);
}

/// Current period lords and their natal houses under `dashaPeriods`.
 final  List<UpcomingTransitDashaPeriodResponse> _dashaPeriods;
/// Current period lords and their natal houses under `dashaPeriods`.
@override@JsonKey() List<UpcomingTransitDashaPeriodResponse> get dashaPeriods {
  if (_dashaPeriods is EqualUnmodifiableListView) return _dashaPeriods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dashaPeriods);
}

/// Direct/indirect period links under `matches`; empty for no resonance.
 final  List<UpcomingTransitMatchResponse> _matches;
/// Direct/indirect period links under `matches`; empty for no resonance.
@override@JsonKey() List<UpcomingTransitMatchResponse> get matches {
  if (_matches is EqualUnmodifiableListView) return _matches;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_matches);
}

/// Strongest link under `primaryMatch`; absent when none matched.
@override final  UpcomingTransitMatchResponse? primaryMatch;
/// Partner-authored labels for affected houses under `houseThemes`.
 final  List<UpcomingTransitHouseThemeResponse> _houseThemes;
/// Partner-authored labels for affected houses under `houseThemes`.
@override@JsonKey() List<UpcomingTransitHouseThemeResponse> get houseThemes {
  if (_houseThemes is EqualUnmodifiableListView) return _houseThemes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_houseThemes);
}


/// Create a copy of UpcomingTransitWhyResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpcomingTransitWhyResponseCopyWith<_UpcomingTransitWhyResponse> get copyWith => __$UpcomingTransitWhyResponseCopyWithImpl<_UpcomingTransitWhyResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpcomingTransitWhyResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpcomingTransitWhyResponse&&(identical(other.mode, mode) || other.mode == mode)&&const DeepCollectionEquality().equals(other.transit, _transit)&&const DeepCollectionEquality().equals(other.dashaPeriods, _dashaPeriods)&&const DeepCollectionEquality().equals(other.matches, _matches)&&(identical(other.primaryMatch, primaryMatch) || other.primaryMatch == primaryMatch)&&const DeepCollectionEquality().equals(other.houseThemes, _houseThemes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mode,const DeepCollectionEquality().hash(_transit),const DeepCollectionEquality().hash(_dashaPeriods),const DeepCollectionEquality().hash(_matches),primaryMatch,const DeepCollectionEquality().hash(_houseThemes));
}

@override
String toString() {
    return 'UpcomingTransitWhyResponse(mode: $mode, transit: $transit, dashaPeriods: $dashaPeriods, matches: $matches, primaryMatch: $primaryMatch, houseThemes: $houseThemes)';
}


}

/// @nodoc
abstract mixin class _$UpcomingTransitWhyResponseCopyWith<$Res> implements $UpcomingTransitWhyResponseCopyWith<$Res> {
  factory _$UpcomingTransitWhyResponseCopyWith(_UpcomingTransitWhyResponse value, $Res Function(_UpcomingTransitWhyResponse) _then) = __$UpcomingTransitWhyResponseCopyWithImpl;
@override @useResult
$Res call({
 AstrologyMode mode, List<UpcomingTransitFactResponse> transit, List<UpcomingTransitDashaPeriodResponse> dashaPeriods, List<UpcomingTransitMatchResponse> matches, UpcomingTransitMatchResponse? primaryMatch, List<UpcomingTransitHouseThemeResponse> houseThemes
});


@override $UpcomingTransitMatchResponseCopyWith<$Res>? get primaryMatch;

}
/// @nodoc
class __$UpcomingTransitWhyResponseCopyWithImpl<$Res>
    implements _$UpcomingTransitWhyResponseCopyWith<$Res> {
  __$UpcomingTransitWhyResponseCopyWithImpl(this._self, this._then);

  final _UpcomingTransitWhyResponse _self;
  final $Res Function(_UpcomingTransitWhyResponse) _then;

/// Create a copy of UpcomingTransitWhyResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? transit = null,Object? dashaPeriods = null,Object? matches = null,Object? primaryMatch = freezed,Object? houseThemes = null,}) {
  return _then(_UpcomingTransitWhyResponse(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,transit: null == transit ? _self._transit : transit // ignore: cast_nullable_to_non_nullable
as List<UpcomingTransitFactResponse>,dashaPeriods: null == dashaPeriods ? _self._dashaPeriods : dashaPeriods // ignore: cast_nullable_to_non_nullable
as List<UpcomingTransitDashaPeriodResponse>,matches: null == matches ? _self._matches : matches // ignore: cast_nullable_to_non_nullable
as List<UpcomingTransitMatchResponse>,primaryMatch: freezed == primaryMatch ? _self.primaryMatch : primaryMatch // ignore: cast_nullable_to_non_nullable
as UpcomingTransitMatchResponse?,houseThemes: null == houseThemes ? _self._houseThemes : houseThemes // ignore: cast_nullable_to_non_nullable
as List<UpcomingTransitHouseThemeResponse>,
  ));
}

/// Create a copy of UpcomingTransitWhyResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UpcomingTransitMatchResponseCopyWith<$Res>? get primaryMatch {
    if (_self.primaryMatch == null) {
    return null;
  }

  return $UpcomingTransitMatchResponseCopyWith<$Res>(_self.primaryMatch!, (value) {
    return _then(_self.copyWith(primaryMatch: value));
  });
}
}


/// @nodoc
mixin _$UpcomingTransitFactResponse {

/// Transiting body under `planet`; includes Western node aliases.
@UpcomingTransitPlanetConverter() AstrologyPlanet get planet;/// Its zodiac sign under `sign`; unknown values remain renderable.
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign get sign;/// Linked chart house under `house`, numbered 1–12.
 int get house;/// Partner-owned link source under `source`, e.g. `aspect` or `ingress`.
 String get source;
/// Create a copy of UpcomingTransitFactResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpcomingTransitFactResponseCopyWith<UpcomingTransitFactResponse> get copyWith => _$UpcomingTransitFactResponseCopyWithImpl<UpcomingTransitFactResponse>(this as UpcomingTransitFactResponse, _$identity);

  /// Serializes this UpcomingTransitFactResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpcomingTransitFactResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpcomingTransitFactResponse&&(identical(other.planet, _this.planet) || other.planet == _this.planet)&&(identical(other.sign, _this.sign) || other.sign == _this.sign)&&(identical(other.house, _this.house) || other.house == _this.house)&&(identical(other.source, _this.source) || other.source == _this.source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpcomingTransitFactResponse;
  return Object.hash(runtimeType,_this.planet,_this.sign,_this.house,_this.source);
}

@override
String toString() {
  final _this = this as UpcomingTransitFactResponse;
  return 'UpcomingTransitFactResponse(planet: ${_this.planet}, sign: ${_this.sign}, house: ${_this.house}, source: ${_this.source})';
}


}

/// @nodoc
abstract mixin class $UpcomingTransitFactResponseCopyWith<$Res>  {
  factory $UpcomingTransitFactResponseCopyWith(UpcomingTransitFactResponse value, $Res Function(UpcomingTransitFactResponse) _then) = _$UpcomingTransitFactResponseCopyWithImpl;
@useResult
$Res call({
@UpcomingTransitPlanetConverter() AstrologyPlanet planet,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign sign, int house, String source
});




}
/// @nodoc
class _$UpcomingTransitFactResponseCopyWithImpl<$Res>
    implements $UpcomingTransitFactResponseCopyWith<$Res> {
  _$UpcomingTransitFactResponseCopyWithImpl(this._self, this._then);

  final UpcomingTransitFactResponse _self;
  final $Res Function(UpcomingTransitFactResponse) _then;

/// Create a copy of UpcomingTransitFactResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? planet = null,Object? sign = null,Object? house = null,Object? source = null,}) {
  return _then(UpcomingTransitFactResponse(
planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign,house: null == house ? _self.house : house // ignore: cast_nullable_to_non_nullable
as int,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [UpcomingTransitFactResponse].
extension UpcomingTransitFactResponsePatterns on UpcomingTransitFactResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpcomingTransitFactResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpcomingTransitFactResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpcomingTransitFactResponse value)  $default,){
final _that = this;
switch (_that) {
case _UpcomingTransitFactResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpcomingTransitFactResponse value)?  $default,){
final _that = this;
switch (_that) {
case _UpcomingTransitFactResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@UpcomingTransitPlanetConverter()  AstrologyPlanet planet, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign sign,  int house,  String source)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpcomingTransitFactResponse() when $default != null:
return $default(_that.planet,_that.sign,_that.house,_that.source);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@UpcomingTransitPlanetConverter()  AstrologyPlanet planet, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign sign,  int house,  String source)  $default,) {final _that = this;
switch (_that) {
case _UpcomingTransitFactResponse():
return $default(_that.planet,_that.sign,_that.house,_that.source);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@UpcomingTransitPlanetConverter()  AstrologyPlanet planet, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign sign,  int house,  String source)?  $default,) {final _that = this;
switch (_that) {
case _UpcomingTransitFactResponse() when $default != null:
return $default(_that.planet,_that.sign,_that.house,_that.source);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpcomingTransitFactResponse implements UpcomingTransitFactResponse {
  const _UpcomingTransitFactResponse({@UpcomingTransitPlanetConverter() required this.planet, @JsonKey(unknownEnumValue: ZodiacSign.unknown) required this.sign, required this.house, required this.source});
  factory _UpcomingTransitFactResponse.fromJson(Map<String, dynamic> json) => _$UpcomingTransitFactResponseFromJson(json);

/// Transiting body under `planet`; includes Western node aliases.
@override@UpcomingTransitPlanetConverter() final  AstrologyPlanet planet;
/// Its zodiac sign under `sign`; unknown values remain renderable.
@override@JsonKey(unknownEnumValue: ZodiacSign.unknown) final  ZodiacSign sign;
/// Linked chart house under `house`, numbered 1–12.
@override final  int house;
/// Partner-owned link source under `source`, e.g. `aspect` or `ingress`.
@override final  String source;

/// Create a copy of UpcomingTransitFactResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpcomingTransitFactResponseCopyWith<_UpcomingTransitFactResponse> get copyWith => __$UpcomingTransitFactResponseCopyWithImpl<_UpcomingTransitFactResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpcomingTransitFactResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpcomingTransitFactResponse&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.house, house) || other.house == house)&&(identical(other.source, source) || other.source == source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,planet,sign,house,source);
}

@override
String toString() {
    return 'UpcomingTransitFactResponse(planet: $planet, sign: $sign, house: $house, source: $source)';
}


}

/// @nodoc
abstract mixin class _$UpcomingTransitFactResponseCopyWith<$Res> implements $UpcomingTransitFactResponseCopyWith<$Res> {
  factory _$UpcomingTransitFactResponseCopyWith(_UpcomingTransitFactResponse value, $Res Function(_UpcomingTransitFactResponse) _then) = __$UpcomingTransitFactResponseCopyWithImpl;
@override @useResult
$Res call({
@UpcomingTransitPlanetConverter() AstrologyPlanet planet,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign sign, int house, String source
});




}
/// @nodoc
class __$UpcomingTransitFactResponseCopyWithImpl<$Res>
    implements _$UpcomingTransitFactResponseCopyWith<$Res> {
  __$UpcomingTransitFactResponseCopyWithImpl(this._self, this._then);

  final _UpcomingTransitFactResponse _self;
  final $Res Function(_UpcomingTransitFactResponse) _then;

/// Create a copy of UpcomingTransitFactResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? planet = null,Object? sign = null,Object? house = null,Object? source = null,}) {
  return _then(_UpcomingTransitFactResponse(
planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign,house: null == house ? _self.house : house // ignore: cast_nullable_to_non_nullable
as int,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$UpcomingTransitDashaPeriodResponse {

/// Period depth under `tier`: `maha`, `antar`, `praty`, or unknown.
@JsonKey(unknownEnumValue: TransitDashaTier.unknown) TransitDashaTier get tier;/// Period ruler under `lord`; includes North/South Node aliases.
@UpcomingTransitPlanetConverter() AstrologyPlanet get lord;/// Houses ruled by the lord under `governedHouses`; empty for nodes.
 List<int> get governedHouses;/// Natal placement under `occupiedHouse`; absent when unknown.
 int? get occupiedHouse;/// Houses activated by this period under `activatedHouses`.
 List<int> get activatedHouses;
/// Create a copy of UpcomingTransitDashaPeriodResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpcomingTransitDashaPeriodResponseCopyWith<UpcomingTransitDashaPeriodResponse> get copyWith => _$UpcomingTransitDashaPeriodResponseCopyWithImpl<UpcomingTransitDashaPeriodResponse>(this as UpcomingTransitDashaPeriodResponse, _$identity);

  /// Serializes this UpcomingTransitDashaPeriodResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpcomingTransitDashaPeriodResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpcomingTransitDashaPeriodResponse&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.lord, _this.lord) || other.lord == _this.lord)&&const DeepCollectionEquality().equals(other.governedHouses, _this.governedHouses)&&(identical(other.occupiedHouse, _this.occupiedHouse) || other.occupiedHouse == _this.occupiedHouse)&&const DeepCollectionEquality().equals(other.activatedHouses, _this.activatedHouses));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpcomingTransitDashaPeriodResponse;
  return Object.hash(runtimeType,_this.tier,_this.lord,const DeepCollectionEquality().hash(_this.governedHouses),_this.occupiedHouse,const DeepCollectionEquality().hash(_this.activatedHouses));
}

@override
String toString() {
  final _this = this as UpcomingTransitDashaPeriodResponse;
  return 'UpcomingTransitDashaPeriodResponse(tier: ${_this.tier}, lord: ${_this.lord}, governedHouses: ${_this.governedHouses}, occupiedHouse: ${_this.occupiedHouse}, activatedHouses: ${_this.activatedHouses})';
}


}

/// @nodoc
abstract mixin class $UpcomingTransitDashaPeriodResponseCopyWith<$Res>  {
  factory $UpcomingTransitDashaPeriodResponseCopyWith(UpcomingTransitDashaPeriodResponse value, $Res Function(UpcomingTransitDashaPeriodResponse) _then) = _$UpcomingTransitDashaPeriodResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: TransitDashaTier.unknown) TransitDashaTier tier,@UpcomingTransitPlanetConverter() AstrologyPlanet lord, List<int> governedHouses, int? occupiedHouse, List<int> activatedHouses
});




}
/// @nodoc
class _$UpcomingTransitDashaPeriodResponseCopyWithImpl<$Res>
    implements $UpcomingTransitDashaPeriodResponseCopyWith<$Res> {
  _$UpcomingTransitDashaPeriodResponseCopyWithImpl(this._self, this._then);

  final UpcomingTransitDashaPeriodResponse _self;
  final $Res Function(UpcomingTransitDashaPeriodResponse) _then;

/// Create a copy of UpcomingTransitDashaPeriodResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tier = null,Object? lord = null,Object? governedHouses = null,Object? occupiedHouse = freezed,Object? activatedHouses = null,}) {
  return _then(UpcomingTransitDashaPeriodResponse(
tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as TransitDashaTier,lord: null == lord ? _self.lord : lord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,governedHouses: null == governedHouses ? _self.governedHouses : governedHouses // ignore: cast_nullable_to_non_nullable
as List<int>,occupiedHouse: freezed == occupiedHouse ? _self.occupiedHouse : occupiedHouse // ignore: cast_nullable_to_non_nullable
as int?,activatedHouses: null == activatedHouses ? _self.activatedHouses : activatedHouses // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

}


/// Adds pattern-matching-related methods to [UpcomingTransitDashaPeriodResponse].
extension UpcomingTransitDashaPeriodResponsePatterns on UpcomingTransitDashaPeriodResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpcomingTransitDashaPeriodResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpcomingTransitDashaPeriodResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpcomingTransitDashaPeriodResponse value)  $default,){
final _that = this;
switch (_that) {
case _UpcomingTransitDashaPeriodResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpcomingTransitDashaPeriodResponse value)?  $default,){
final _that = this;
switch (_that) {
case _UpcomingTransitDashaPeriodResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: TransitDashaTier.unknown)  TransitDashaTier tier, @UpcomingTransitPlanetConverter()  AstrologyPlanet lord,  List<int> governedHouses,  int? occupiedHouse,  List<int> activatedHouses)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpcomingTransitDashaPeriodResponse() when $default != null:
return $default(_that.tier,_that.lord,_that.governedHouses,_that.occupiedHouse,_that.activatedHouses);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: TransitDashaTier.unknown)  TransitDashaTier tier, @UpcomingTransitPlanetConverter()  AstrologyPlanet lord,  List<int> governedHouses,  int? occupiedHouse,  List<int> activatedHouses)  $default,) {final _that = this;
switch (_that) {
case _UpcomingTransitDashaPeriodResponse():
return $default(_that.tier,_that.lord,_that.governedHouses,_that.occupiedHouse,_that.activatedHouses);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: TransitDashaTier.unknown)  TransitDashaTier tier, @UpcomingTransitPlanetConverter()  AstrologyPlanet lord,  List<int> governedHouses,  int? occupiedHouse,  List<int> activatedHouses)?  $default,) {final _that = this;
switch (_that) {
case _UpcomingTransitDashaPeriodResponse() when $default != null:
return $default(_that.tier,_that.lord,_that.governedHouses,_that.occupiedHouse,_that.activatedHouses);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpcomingTransitDashaPeriodResponse implements UpcomingTransitDashaPeriodResponse {
  const _UpcomingTransitDashaPeriodResponse({@JsonKey(unknownEnumValue: TransitDashaTier.unknown) required this.tier, @UpcomingTransitPlanetConverter() required this.lord,  List<int> governedHouses = const <int>[], this.occupiedHouse,  List<int> activatedHouses = const <int>[]}): _governedHouses = governedHouses,_activatedHouses = activatedHouses;
  factory _UpcomingTransitDashaPeriodResponse.fromJson(Map<String, dynamic> json) => _$UpcomingTransitDashaPeriodResponseFromJson(json);

/// Period depth under `tier`: `maha`, `antar`, `praty`, or unknown.
@override@JsonKey(unknownEnumValue: TransitDashaTier.unknown) final  TransitDashaTier tier;
/// Period ruler under `lord`; includes North/South Node aliases.
@override@UpcomingTransitPlanetConverter() final  AstrologyPlanet lord;
/// Houses ruled by the lord under `governedHouses`; empty for nodes.
 final  List<int> _governedHouses;
/// Houses ruled by the lord under `governedHouses`; empty for nodes.
@override@JsonKey() List<int> get governedHouses {
  if (_governedHouses is EqualUnmodifiableListView) return _governedHouses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_governedHouses);
}

/// Natal placement under `occupiedHouse`; absent when unknown.
@override final  int? occupiedHouse;
/// Houses activated by this period under `activatedHouses`.
 final  List<int> _activatedHouses;
/// Houses activated by this period under `activatedHouses`.
@override@JsonKey() List<int> get activatedHouses {
  if (_activatedHouses is EqualUnmodifiableListView) return _activatedHouses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_activatedHouses);
}


/// Create a copy of UpcomingTransitDashaPeriodResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpcomingTransitDashaPeriodResponseCopyWith<_UpcomingTransitDashaPeriodResponse> get copyWith => __$UpcomingTransitDashaPeriodResponseCopyWithImpl<_UpcomingTransitDashaPeriodResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpcomingTransitDashaPeriodResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpcomingTransitDashaPeriodResponse&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.lord, lord) || other.lord == lord)&&const DeepCollectionEquality().equals(other.governedHouses, _governedHouses)&&(identical(other.occupiedHouse, occupiedHouse) || other.occupiedHouse == occupiedHouse)&&const DeepCollectionEquality().equals(other.activatedHouses, _activatedHouses));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tier,lord,const DeepCollectionEquality().hash(_governedHouses),occupiedHouse,const DeepCollectionEquality().hash(_activatedHouses));
}

@override
String toString() {
    return 'UpcomingTransitDashaPeriodResponse(tier: $tier, lord: $lord, governedHouses: $governedHouses, occupiedHouse: $occupiedHouse, activatedHouses: $activatedHouses)';
}


}

/// @nodoc
abstract mixin class _$UpcomingTransitDashaPeriodResponseCopyWith<$Res> implements $UpcomingTransitDashaPeriodResponseCopyWith<$Res> {
  factory _$UpcomingTransitDashaPeriodResponseCopyWith(_UpcomingTransitDashaPeriodResponse value, $Res Function(_UpcomingTransitDashaPeriodResponse) _then) = __$UpcomingTransitDashaPeriodResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: TransitDashaTier.unknown) TransitDashaTier tier,@UpcomingTransitPlanetConverter() AstrologyPlanet lord, List<int> governedHouses, int? occupiedHouse, List<int> activatedHouses
});




}
/// @nodoc
class __$UpcomingTransitDashaPeriodResponseCopyWithImpl<$Res>
    implements _$UpcomingTransitDashaPeriodResponseCopyWith<$Res> {
  __$UpcomingTransitDashaPeriodResponseCopyWithImpl(this._self, this._then);

  final _UpcomingTransitDashaPeriodResponse _self;
  final $Res Function(_UpcomingTransitDashaPeriodResponse) _then;

/// Create a copy of UpcomingTransitDashaPeriodResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tier = null,Object? lord = null,Object? governedHouses = null,Object? occupiedHouse = freezed,Object? activatedHouses = null,}) {
  return _then(_UpcomingTransitDashaPeriodResponse(
tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as TransitDashaTier,lord: null == lord ? _self.lord : lord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,governedHouses: null == governedHouses ? _self._governedHouses : governedHouses // ignore: cast_nullable_to_non_nullable
as List<int>,occupiedHouse: freezed == occupiedHouse ? _self.occupiedHouse : occupiedHouse // ignore: cast_nullable_to_non_nullable
as int?,activatedHouses: null == activatedHouses ? _self._activatedHouses : activatedHouses // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}


/// @nodoc
mixin _$UpcomingTransitMatchResponse {

/// Matched period depth under `tier`; unknown values are preserved safely.
@JsonKey(unknownEnumValue: TransitDashaTier.unknown) TransitDashaTier get tier;/// Matched period ruler under `lord`; accepts Western node aliases.
@UpcomingTransitPlanetConverter() AstrologyPlanet get lord;/// Link strength under `relation`: `direct`, `indirect`, or unknown.
@JsonKey(unknownEnumValue: TransitMatchRelation.unknown) TransitMatchRelation get relation;/// Body linked to the ruler under `planet`; accepts Western node aliases.
@UpcomingTransitPlanetConverter() AstrologyPlanet get planet;/// Linked body's position under `sign`; unknown values remain renderable.
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign get sign;/// Linked chart house under `house`, numbered 1–12.
 int get house;/// Matched ruler's houses under `governedHouses`; empty for nodes.
 List<int> get governedHouses;/// Matched ruler's natal placement under `occupiedHouse`; may be absent.
 int? get occupiedHouse;
/// Create a copy of UpcomingTransitMatchResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpcomingTransitMatchResponseCopyWith<UpcomingTransitMatchResponse> get copyWith => _$UpcomingTransitMatchResponseCopyWithImpl<UpcomingTransitMatchResponse>(this as UpcomingTransitMatchResponse, _$identity);

  /// Serializes this UpcomingTransitMatchResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpcomingTransitMatchResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpcomingTransitMatchResponse&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.lord, _this.lord) || other.lord == _this.lord)&&(identical(other.relation, _this.relation) || other.relation == _this.relation)&&(identical(other.planet, _this.planet) || other.planet == _this.planet)&&(identical(other.sign, _this.sign) || other.sign == _this.sign)&&(identical(other.house, _this.house) || other.house == _this.house)&&const DeepCollectionEquality().equals(other.governedHouses, _this.governedHouses)&&(identical(other.occupiedHouse, _this.occupiedHouse) || other.occupiedHouse == _this.occupiedHouse));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpcomingTransitMatchResponse;
  return Object.hash(runtimeType,_this.tier,_this.lord,_this.relation,_this.planet,_this.sign,_this.house,const DeepCollectionEquality().hash(_this.governedHouses),_this.occupiedHouse);
}

@override
String toString() {
  final _this = this as UpcomingTransitMatchResponse;
  return 'UpcomingTransitMatchResponse(tier: ${_this.tier}, lord: ${_this.lord}, relation: ${_this.relation}, planet: ${_this.planet}, sign: ${_this.sign}, house: ${_this.house}, governedHouses: ${_this.governedHouses}, occupiedHouse: ${_this.occupiedHouse})';
}


}

/// @nodoc
abstract mixin class $UpcomingTransitMatchResponseCopyWith<$Res>  {
  factory $UpcomingTransitMatchResponseCopyWith(UpcomingTransitMatchResponse value, $Res Function(UpcomingTransitMatchResponse) _then) = _$UpcomingTransitMatchResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: TransitDashaTier.unknown) TransitDashaTier tier,@UpcomingTransitPlanetConverter() AstrologyPlanet lord,@JsonKey(unknownEnumValue: TransitMatchRelation.unknown) TransitMatchRelation relation,@UpcomingTransitPlanetConverter() AstrologyPlanet planet,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign sign, int house, List<int> governedHouses, int? occupiedHouse
});




}
/// @nodoc
class _$UpcomingTransitMatchResponseCopyWithImpl<$Res>
    implements $UpcomingTransitMatchResponseCopyWith<$Res> {
  _$UpcomingTransitMatchResponseCopyWithImpl(this._self, this._then);

  final UpcomingTransitMatchResponse _self;
  final $Res Function(UpcomingTransitMatchResponse) _then;

/// Create a copy of UpcomingTransitMatchResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tier = null,Object? lord = null,Object? relation = null,Object? planet = null,Object? sign = null,Object? house = null,Object? governedHouses = null,Object? occupiedHouse = freezed,}) {
  return _then(UpcomingTransitMatchResponse(
tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as TransitDashaTier,lord: null == lord ? _self.lord : lord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,relation: null == relation ? _self.relation : relation // ignore: cast_nullable_to_non_nullable
as TransitMatchRelation,planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign,house: null == house ? _self.house : house // ignore: cast_nullable_to_non_nullable
as int,governedHouses: null == governedHouses ? _self.governedHouses : governedHouses // ignore: cast_nullable_to_non_nullable
as List<int>,occupiedHouse: freezed == occupiedHouse ? _self.occupiedHouse : occupiedHouse // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [UpcomingTransitMatchResponse].
extension UpcomingTransitMatchResponsePatterns on UpcomingTransitMatchResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpcomingTransitMatchResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpcomingTransitMatchResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpcomingTransitMatchResponse value)  $default,){
final _that = this;
switch (_that) {
case _UpcomingTransitMatchResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpcomingTransitMatchResponse value)?  $default,){
final _that = this;
switch (_that) {
case _UpcomingTransitMatchResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: TransitDashaTier.unknown)  TransitDashaTier tier, @UpcomingTransitPlanetConverter()  AstrologyPlanet lord, @JsonKey(unknownEnumValue: TransitMatchRelation.unknown)  TransitMatchRelation relation, @UpcomingTransitPlanetConverter()  AstrologyPlanet planet, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign sign,  int house,  List<int> governedHouses,  int? occupiedHouse)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpcomingTransitMatchResponse() when $default != null:
return $default(_that.tier,_that.lord,_that.relation,_that.planet,_that.sign,_that.house,_that.governedHouses,_that.occupiedHouse);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: TransitDashaTier.unknown)  TransitDashaTier tier, @UpcomingTransitPlanetConverter()  AstrologyPlanet lord, @JsonKey(unknownEnumValue: TransitMatchRelation.unknown)  TransitMatchRelation relation, @UpcomingTransitPlanetConverter()  AstrologyPlanet planet, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign sign,  int house,  List<int> governedHouses,  int? occupiedHouse)  $default,) {final _that = this;
switch (_that) {
case _UpcomingTransitMatchResponse():
return $default(_that.tier,_that.lord,_that.relation,_that.planet,_that.sign,_that.house,_that.governedHouses,_that.occupiedHouse);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: TransitDashaTier.unknown)  TransitDashaTier tier, @UpcomingTransitPlanetConverter()  AstrologyPlanet lord, @JsonKey(unknownEnumValue: TransitMatchRelation.unknown)  TransitMatchRelation relation, @UpcomingTransitPlanetConverter()  AstrologyPlanet planet, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign sign,  int house,  List<int> governedHouses,  int? occupiedHouse)?  $default,) {final _that = this;
switch (_that) {
case _UpcomingTransitMatchResponse() when $default != null:
return $default(_that.tier,_that.lord,_that.relation,_that.planet,_that.sign,_that.house,_that.governedHouses,_that.occupiedHouse);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpcomingTransitMatchResponse implements UpcomingTransitMatchResponse {
  const _UpcomingTransitMatchResponse({@JsonKey(unknownEnumValue: TransitDashaTier.unknown) required this.tier, @UpcomingTransitPlanetConverter() required this.lord, @JsonKey(unknownEnumValue: TransitMatchRelation.unknown) required this.relation, @UpcomingTransitPlanetConverter() required this.planet, @JsonKey(unknownEnumValue: ZodiacSign.unknown) required this.sign, required this.house,  List<int> governedHouses = const <int>[], this.occupiedHouse}): _governedHouses = governedHouses;
  factory _UpcomingTransitMatchResponse.fromJson(Map<String, dynamic> json) => _$UpcomingTransitMatchResponseFromJson(json);

/// Matched period depth under `tier`; unknown values are preserved safely.
@override@JsonKey(unknownEnumValue: TransitDashaTier.unknown) final  TransitDashaTier tier;
/// Matched period ruler under `lord`; accepts Western node aliases.
@override@UpcomingTransitPlanetConverter() final  AstrologyPlanet lord;
/// Link strength under `relation`: `direct`, `indirect`, or unknown.
@override@JsonKey(unknownEnumValue: TransitMatchRelation.unknown) final  TransitMatchRelation relation;
/// Body linked to the ruler under `planet`; accepts Western node aliases.
@override@UpcomingTransitPlanetConverter() final  AstrologyPlanet planet;
/// Linked body's position under `sign`; unknown values remain renderable.
@override@JsonKey(unknownEnumValue: ZodiacSign.unknown) final  ZodiacSign sign;
/// Linked chart house under `house`, numbered 1–12.
@override final  int house;
/// Matched ruler's houses under `governedHouses`; empty for nodes.
 final  List<int> _governedHouses;
/// Matched ruler's houses under `governedHouses`; empty for nodes.
@override@JsonKey() List<int> get governedHouses {
  if (_governedHouses is EqualUnmodifiableListView) return _governedHouses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_governedHouses);
}

/// Matched ruler's natal placement under `occupiedHouse`; may be absent.
@override final  int? occupiedHouse;

/// Create a copy of UpcomingTransitMatchResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpcomingTransitMatchResponseCopyWith<_UpcomingTransitMatchResponse> get copyWith => __$UpcomingTransitMatchResponseCopyWithImpl<_UpcomingTransitMatchResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpcomingTransitMatchResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpcomingTransitMatchResponse&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.lord, lord) || other.lord == lord)&&(identical(other.relation, relation) || other.relation == relation)&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.house, house) || other.house == house)&&const DeepCollectionEquality().equals(other.governedHouses, _governedHouses)&&(identical(other.occupiedHouse, occupiedHouse) || other.occupiedHouse == occupiedHouse));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tier,lord,relation,planet,sign,house,const DeepCollectionEquality().hash(_governedHouses),occupiedHouse);
}

@override
String toString() {
    return 'UpcomingTransitMatchResponse(tier: $tier, lord: $lord, relation: $relation, planet: $planet, sign: $sign, house: $house, governedHouses: $governedHouses, occupiedHouse: $occupiedHouse)';
}


}

/// @nodoc
abstract mixin class _$UpcomingTransitMatchResponseCopyWith<$Res> implements $UpcomingTransitMatchResponseCopyWith<$Res> {
  factory _$UpcomingTransitMatchResponseCopyWith(_UpcomingTransitMatchResponse value, $Res Function(_UpcomingTransitMatchResponse) _then) = __$UpcomingTransitMatchResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: TransitDashaTier.unknown) TransitDashaTier tier,@UpcomingTransitPlanetConverter() AstrologyPlanet lord,@JsonKey(unknownEnumValue: TransitMatchRelation.unknown) TransitMatchRelation relation,@UpcomingTransitPlanetConverter() AstrologyPlanet planet,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign sign, int house, List<int> governedHouses, int? occupiedHouse
});




}
/// @nodoc
class __$UpcomingTransitMatchResponseCopyWithImpl<$Res>
    implements _$UpcomingTransitMatchResponseCopyWith<$Res> {
  __$UpcomingTransitMatchResponseCopyWithImpl(this._self, this._then);

  final _UpcomingTransitMatchResponse _self;
  final $Res Function(_UpcomingTransitMatchResponse) _then;

/// Create a copy of UpcomingTransitMatchResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tier = null,Object? lord = null,Object? relation = null,Object? planet = null,Object? sign = null,Object? house = null,Object? governedHouses = null,Object? occupiedHouse = freezed,}) {
  return _then(_UpcomingTransitMatchResponse(
tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as TransitDashaTier,lord: null == lord ? _self.lord : lord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,relation: null == relation ? _self.relation : relation // ignore: cast_nullable_to_non_nullable
as TransitMatchRelation,planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign,house: null == house ? _self.house : house // ignore: cast_nullable_to_non_nullable
as int,governedHouses: null == governedHouses ? _self._governedHouses : governedHouses // ignore: cast_nullable_to_non_nullable
as List<int>,occupiedHouse: freezed == occupiedHouse ? _self.occupiedHouse : occupiedHouse // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$UpcomingTransitHouseThemeResponse {

/// Affected chart house under `house`, numbered 1–12.
 int get house;/// Partner-authored house meaning under `theme`; kept as supplied.
 String get theme;
/// Create a copy of UpcomingTransitHouseThemeResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpcomingTransitHouseThemeResponseCopyWith<UpcomingTransitHouseThemeResponse> get copyWith => _$UpcomingTransitHouseThemeResponseCopyWithImpl<UpcomingTransitHouseThemeResponse>(this as UpcomingTransitHouseThemeResponse, _$identity);

  /// Serializes this UpcomingTransitHouseThemeResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpcomingTransitHouseThemeResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpcomingTransitHouseThemeResponse&&(identical(other.house, _this.house) || other.house == _this.house)&&(identical(other.theme, _this.theme) || other.theme == _this.theme));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpcomingTransitHouseThemeResponse;
  return Object.hash(runtimeType,_this.house,_this.theme);
}

@override
String toString() {
  final _this = this as UpcomingTransitHouseThemeResponse;
  return 'UpcomingTransitHouseThemeResponse(house: ${_this.house}, theme: ${_this.theme})';
}


}

/// @nodoc
abstract mixin class $UpcomingTransitHouseThemeResponseCopyWith<$Res>  {
  factory $UpcomingTransitHouseThemeResponseCopyWith(UpcomingTransitHouseThemeResponse value, $Res Function(UpcomingTransitHouseThemeResponse) _then) = _$UpcomingTransitHouseThemeResponseCopyWithImpl;
@useResult
$Res call({
 int house, String theme
});




}
/// @nodoc
class _$UpcomingTransitHouseThemeResponseCopyWithImpl<$Res>
    implements $UpcomingTransitHouseThemeResponseCopyWith<$Res> {
  _$UpcomingTransitHouseThemeResponseCopyWithImpl(this._self, this._then);

  final UpcomingTransitHouseThemeResponse _self;
  final $Res Function(UpcomingTransitHouseThemeResponse) _then;

/// Create a copy of UpcomingTransitHouseThemeResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? house = null,Object? theme = null,}) {
  return _then(UpcomingTransitHouseThemeResponse(
house: null == house ? _self.house : house // ignore: cast_nullable_to_non_nullable
as int,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [UpcomingTransitHouseThemeResponse].
extension UpcomingTransitHouseThemeResponsePatterns on UpcomingTransitHouseThemeResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpcomingTransitHouseThemeResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpcomingTransitHouseThemeResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpcomingTransitHouseThemeResponse value)  $default,){
final _that = this;
switch (_that) {
case _UpcomingTransitHouseThemeResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpcomingTransitHouseThemeResponse value)?  $default,){
final _that = this;
switch (_that) {
case _UpcomingTransitHouseThemeResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int house,  String theme)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpcomingTransitHouseThemeResponse() when $default != null:
return $default(_that.house,_that.theme);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int house,  String theme)  $default,) {final _that = this;
switch (_that) {
case _UpcomingTransitHouseThemeResponse():
return $default(_that.house,_that.theme);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int house,  String theme)?  $default,) {final _that = this;
switch (_that) {
case _UpcomingTransitHouseThemeResponse() when $default != null:
return $default(_that.house,_that.theme);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpcomingTransitHouseThemeResponse implements UpcomingTransitHouseThemeResponse {
  const _UpcomingTransitHouseThemeResponse({required this.house, required this.theme});
  factory _UpcomingTransitHouseThemeResponse.fromJson(Map<String, dynamic> json) => _$UpcomingTransitHouseThemeResponseFromJson(json);

/// Affected chart house under `house`, numbered 1–12.
@override final  int house;
/// Partner-authored house meaning under `theme`; kept as supplied.
@override final  String theme;

/// Create a copy of UpcomingTransitHouseThemeResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpcomingTransitHouseThemeResponseCopyWith<_UpcomingTransitHouseThemeResponse> get copyWith => __$UpcomingTransitHouseThemeResponseCopyWithImpl<_UpcomingTransitHouseThemeResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpcomingTransitHouseThemeResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpcomingTransitHouseThemeResponse&&(identical(other.house, house) || other.house == house)&&(identical(other.theme, theme) || other.theme == theme));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,house,theme);
}

@override
String toString() {
    return 'UpcomingTransitHouseThemeResponse(house: $house, theme: $theme)';
}


}

/// @nodoc
abstract mixin class _$UpcomingTransitHouseThemeResponseCopyWith<$Res> implements $UpcomingTransitHouseThemeResponseCopyWith<$Res> {
  factory _$UpcomingTransitHouseThemeResponseCopyWith(_UpcomingTransitHouseThemeResponse value, $Res Function(_UpcomingTransitHouseThemeResponse) _then) = __$UpcomingTransitHouseThemeResponseCopyWithImpl;
@override @useResult
$Res call({
 int house, String theme
});




}
/// @nodoc
class __$UpcomingTransitHouseThemeResponseCopyWithImpl<$Res>
    implements _$UpcomingTransitHouseThemeResponseCopyWith<$Res> {
  __$UpcomingTransitHouseThemeResponseCopyWithImpl(this._self, this._then);

  final _UpcomingTransitHouseThemeResponse _self;
  final $Res Function(_UpcomingTransitHouseThemeResponse) _then;

/// Create a copy of UpcomingTransitHouseThemeResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? house = null,Object? theme = null,}) {
  return _then(_UpcomingTransitHouseThemeResponse(
house: null == house ? _self.house : house // ignore: cast_nullable_to_non_nullable
as int,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
