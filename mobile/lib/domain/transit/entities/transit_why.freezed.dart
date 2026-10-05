// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transit_why.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TransitWhy {

 AstrologyMode get mode; List<TransitWhyFact> get transit; List<TransitDashaPeriod> get dashaPeriods; List<TransitWhyMatch> get matches; TransitWhyMatch? get primaryMatch; List<TransitHouseTheme> get houseThemes;
/// Create a copy of TransitWhy
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitWhyCopyWith<TransitWhy> get copyWith => _$TransitWhyCopyWithImpl<TransitWhy>(this as TransitWhy, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransitWhy;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitWhy&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&const DeepCollectionEquality().equals(other.transit, _this.transit)&&const DeepCollectionEquality().equals(other.dashaPeriods, _this.dashaPeriods)&&const DeepCollectionEquality().equals(other.matches, _this.matches)&&(identical(other.primaryMatch, _this.primaryMatch) || other.primaryMatch == _this.primaryMatch)&&const DeepCollectionEquality().equals(other.houseThemes, _this.houseThemes));
}


@override
int get hashCode {
  final _this = this as TransitWhy;
  return Object.hash(runtimeType,_this.mode,const DeepCollectionEquality().hash(_this.transit),const DeepCollectionEquality().hash(_this.dashaPeriods),const DeepCollectionEquality().hash(_this.matches),_this.primaryMatch,const DeepCollectionEquality().hash(_this.houseThemes));
}

@override
String toString() {
  final _this = this as TransitWhy;
  return 'TransitWhy(mode: ${_this.mode}, transit: ${_this.transit}, dashaPeriods: ${_this.dashaPeriods}, matches: ${_this.matches}, primaryMatch: ${_this.primaryMatch}, houseThemes: ${_this.houseThemes})';
}


}

/// @nodoc
abstract mixin class $TransitWhyCopyWith<$Res>  {
  factory $TransitWhyCopyWith(TransitWhy value, $Res Function(TransitWhy) _then) = _$TransitWhyCopyWithImpl;
@useResult
$Res call({
 AstrologyMode mode, List<TransitWhyFact> transit, List<TransitDashaPeriod> dashaPeriods, List<TransitWhyMatch> matches, TransitWhyMatch? primaryMatch, List<TransitHouseTheme> houseThemes
});


$TransitWhyMatchCopyWith<$Res>? get primaryMatch;

}
/// @nodoc
class _$TransitWhyCopyWithImpl<$Res>
    implements $TransitWhyCopyWith<$Res> {
  _$TransitWhyCopyWithImpl(this._self, this._then);

  final TransitWhy _self;
  final $Res Function(TransitWhy) _then;

/// Create a copy of TransitWhy
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? transit = null,Object? dashaPeriods = null,Object? matches = null,Object? primaryMatch = freezed,Object? houseThemes = null,}) {
  return _then(TransitWhy(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,transit: null == transit ? _self.transit : transit // ignore: cast_nullable_to_non_nullable
as List<TransitWhyFact>,dashaPeriods: null == dashaPeriods ? _self.dashaPeriods : dashaPeriods // ignore: cast_nullable_to_non_nullable
as List<TransitDashaPeriod>,matches: null == matches ? _self.matches : matches // ignore: cast_nullable_to_non_nullable
as List<TransitWhyMatch>,primaryMatch: freezed == primaryMatch ? _self.primaryMatch : primaryMatch // ignore: cast_nullable_to_non_nullable
as TransitWhyMatch?,houseThemes: null == houseThemes ? _self.houseThemes : houseThemes // ignore: cast_nullable_to_non_nullable
as List<TransitHouseTheme>,
  ));
}
/// Create a copy of TransitWhy
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransitWhyMatchCopyWith<$Res>? get primaryMatch {
    if (_self.primaryMatch == null) {
    return null;
  }

  return $TransitWhyMatchCopyWith<$Res>(_self.primaryMatch!, (value) {
    return _then(_self.copyWith(primaryMatch: value));
  });
}
}


/// Adds pattern-matching-related methods to [TransitWhy].
extension TransitWhyPatterns on TransitWhy {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransitWhy value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransitWhy() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransitWhy value)  $default,){
final _that = this;
switch (_that) {
case _TransitWhy():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransitWhy value)?  $default,){
final _that = this;
switch (_that) {
case _TransitWhy() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AstrologyMode mode,  List<TransitWhyFact> transit,  List<TransitDashaPeriod> dashaPeriods,  List<TransitWhyMatch> matches,  TransitWhyMatch? primaryMatch,  List<TransitHouseTheme> houseThemes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransitWhy() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AstrologyMode mode,  List<TransitWhyFact> transit,  List<TransitDashaPeriod> dashaPeriods,  List<TransitWhyMatch> matches,  TransitWhyMatch? primaryMatch,  List<TransitHouseTheme> houseThemes)  $default,) {final _that = this;
switch (_that) {
case _TransitWhy():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AstrologyMode mode,  List<TransitWhyFact> transit,  List<TransitDashaPeriod> dashaPeriods,  List<TransitWhyMatch> matches,  TransitWhyMatch? primaryMatch,  List<TransitHouseTheme> houseThemes)?  $default,) {final _that = this;
switch (_that) {
case _TransitWhy() when $default != null:
return $default(_that.mode,_that.transit,_that.dashaPeriods,_that.matches,_that.primaryMatch,_that.houseThemes);case _:
  return null;

}
}

}

/// @nodoc


class _TransitWhy implements TransitWhy {
  const _TransitWhy({required this.mode,  List<TransitWhyFact> transit = const <TransitWhyFact>[],  List<TransitDashaPeriod> dashaPeriods = const <TransitDashaPeriod>[],  List<TransitWhyMatch> matches = const <TransitWhyMatch>[], this.primaryMatch,  List<TransitHouseTheme> houseThemes = const <TransitHouseTheme>[]}): _transit = transit,_dashaPeriods = dashaPeriods,_matches = matches,_houseThemes = houseThemes;
  

@override final  AstrologyMode mode;
 final  List<TransitWhyFact> _transit;
@override@JsonKey() List<TransitWhyFact> get transit {
  if (_transit is EqualUnmodifiableListView) return _transit;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_transit);
}

 final  List<TransitDashaPeriod> _dashaPeriods;
@override@JsonKey() List<TransitDashaPeriod> get dashaPeriods {
  if (_dashaPeriods is EqualUnmodifiableListView) return _dashaPeriods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dashaPeriods);
}

 final  List<TransitWhyMatch> _matches;
@override@JsonKey() List<TransitWhyMatch> get matches {
  if (_matches is EqualUnmodifiableListView) return _matches;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_matches);
}

@override final  TransitWhyMatch? primaryMatch;
 final  List<TransitHouseTheme> _houseThemes;
@override@JsonKey() List<TransitHouseTheme> get houseThemes {
  if (_houseThemes is EqualUnmodifiableListView) return _houseThemes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_houseThemes);
}


/// Create a copy of TransitWhy
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransitWhyCopyWith<_TransitWhy> get copyWith => __$TransitWhyCopyWithImpl<_TransitWhy>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitWhy&&(identical(other.mode, mode) || other.mode == mode)&&const DeepCollectionEquality().equals(other.transit, _transit)&&const DeepCollectionEquality().equals(other.dashaPeriods, _dashaPeriods)&&const DeepCollectionEquality().equals(other.matches, _matches)&&(identical(other.primaryMatch, primaryMatch) || other.primaryMatch == primaryMatch)&&const DeepCollectionEquality().equals(other.houseThemes, _houseThemes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mode,const DeepCollectionEquality().hash(_transit),const DeepCollectionEquality().hash(_dashaPeriods),const DeepCollectionEquality().hash(_matches),primaryMatch,const DeepCollectionEquality().hash(_houseThemes));
}

@override
String toString() {
    return 'TransitWhy(mode: $mode, transit: $transit, dashaPeriods: $dashaPeriods, matches: $matches, primaryMatch: $primaryMatch, houseThemes: $houseThemes)';
}


}

/// @nodoc
abstract mixin class _$TransitWhyCopyWith<$Res> implements $TransitWhyCopyWith<$Res> {
  factory _$TransitWhyCopyWith(_TransitWhy value, $Res Function(_TransitWhy) _then) = __$TransitWhyCopyWithImpl;
@override @useResult
$Res call({
 AstrologyMode mode, List<TransitWhyFact> transit, List<TransitDashaPeriod> dashaPeriods, List<TransitWhyMatch> matches, TransitWhyMatch? primaryMatch, List<TransitHouseTheme> houseThemes
});


@override $TransitWhyMatchCopyWith<$Res>? get primaryMatch;

}
/// @nodoc
class __$TransitWhyCopyWithImpl<$Res>
    implements _$TransitWhyCopyWith<$Res> {
  __$TransitWhyCopyWithImpl(this._self, this._then);

  final _TransitWhy _self;
  final $Res Function(_TransitWhy) _then;

/// Create a copy of TransitWhy
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? transit = null,Object? dashaPeriods = null,Object? matches = null,Object? primaryMatch = freezed,Object? houseThemes = null,}) {
  return _then(_TransitWhy(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,transit: null == transit ? _self._transit : transit // ignore: cast_nullable_to_non_nullable
as List<TransitWhyFact>,dashaPeriods: null == dashaPeriods ? _self._dashaPeriods : dashaPeriods // ignore: cast_nullable_to_non_nullable
as List<TransitDashaPeriod>,matches: null == matches ? _self._matches : matches // ignore: cast_nullable_to_non_nullable
as List<TransitWhyMatch>,primaryMatch: freezed == primaryMatch ? _self.primaryMatch : primaryMatch // ignore: cast_nullable_to_non_nullable
as TransitWhyMatch?,houseThemes: null == houseThemes ? _self._houseThemes : houseThemes // ignore: cast_nullable_to_non_nullable
as List<TransitHouseTheme>,
  ));
}

/// Create a copy of TransitWhy
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransitWhyMatchCopyWith<$Res>? get primaryMatch {
    if (_self.primaryMatch == null) {
    return null;
  }

  return $TransitWhyMatchCopyWith<$Res>(_self.primaryMatch!, (value) {
    return _then(_self.copyWith(primaryMatch: value));
  });
}
}

/// @nodoc
mixin _$TransitWhyFact {

 AstrologyPlanet get planet; ZodiacSign get sign; int get house; String get source;
/// Create a copy of TransitWhyFact
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitWhyFactCopyWith<TransitWhyFact> get copyWith => _$TransitWhyFactCopyWithImpl<TransitWhyFact>(this as TransitWhyFact, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransitWhyFact;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitWhyFact&&(identical(other.planet, _this.planet) || other.planet == _this.planet)&&(identical(other.sign, _this.sign) || other.sign == _this.sign)&&(identical(other.house, _this.house) || other.house == _this.house)&&(identical(other.source, _this.source) || other.source == _this.source));
}


@override
int get hashCode {
  final _this = this as TransitWhyFact;
  return Object.hash(runtimeType,_this.planet,_this.sign,_this.house,_this.source);
}

@override
String toString() {
  final _this = this as TransitWhyFact;
  return 'TransitWhyFact(planet: ${_this.planet}, sign: ${_this.sign}, house: ${_this.house}, source: ${_this.source})';
}


}

/// @nodoc
abstract mixin class $TransitWhyFactCopyWith<$Res>  {
  factory $TransitWhyFactCopyWith(TransitWhyFact value, $Res Function(TransitWhyFact) _then) = _$TransitWhyFactCopyWithImpl;
@useResult
$Res call({
 AstrologyPlanet planet, ZodiacSign sign, int house, String source
});




}
/// @nodoc
class _$TransitWhyFactCopyWithImpl<$Res>
    implements $TransitWhyFactCopyWith<$Res> {
  _$TransitWhyFactCopyWithImpl(this._self, this._then);

  final TransitWhyFact _self;
  final $Res Function(TransitWhyFact) _then;

/// Create a copy of TransitWhyFact
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? planet = null,Object? sign = null,Object? house = null,Object? source = null,}) {
  return _then(TransitWhyFact(
planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign,house: null == house ? _self.house : house // ignore: cast_nullable_to_non_nullable
as int,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TransitWhyFact].
extension TransitWhyFactPatterns on TransitWhyFact {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransitWhyFact value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransitWhyFact() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransitWhyFact value)  $default,){
final _that = this;
switch (_that) {
case _TransitWhyFact():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransitWhyFact value)?  $default,){
final _that = this;
switch (_that) {
case _TransitWhyFact() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AstrologyPlanet planet,  ZodiacSign sign,  int house,  String source)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransitWhyFact() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AstrologyPlanet planet,  ZodiacSign sign,  int house,  String source)  $default,) {final _that = this;
switch (_that) {
case _TransitWhyFact():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AstrologyPlanet planet,  ZodiacSign sign,  int house,  String source)?  $default,) {final _that = this;
switch (_that) {
case _TransitWhyFact() when $default != null:
return $default(_that.planet,_that.sign,_that.house,_that.source);case _:
  return null;

}
}

}

/// @nodoc


class _TransitWhyFact implements TransitWhyFact {
  const _TransitWhyFact({required this.planet, required this.sign, required this.house, required this.source});
  

@override final  AstrologyPlanet planet;
@override final  ZodiacSign sign;
@override final  int house;
@override final  String source;

/// Create a copy of TransitWhyFact
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransitWhyFactCopyWith<_TransitWhyFact> get copyWith => __$TransitWhyFactCopyWithImpl<_TransitWhyFact>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitWhyFact&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.house, house) || other.house == house)&&(identical(other.source, source) || other.source == source));
}


@override
int get hashCode {
    return Object.hash(runtimeType,planet,sign,house,source);
}

@override
String toString() {
    return 'TransitWhyFact(planet: $planet, sign: $sign, house: $house, source: $source)';
}


}

/// @nodoc
abstract mixin class _$TransitWhyFactCopyWith<$Res> implements $TransitWhyFactCopyWith<$Res> {
  factory _$TransitWhyFactCopyWith(_TransitWhyFact value, $Res Function(_TransitWhyFact) _then) = __$TransitWhyFactCopyWithImpl;
@override @useResult
$Res call({
 AstrologyPlanet planet, ZodiacSign sign, int house, String source
});




}
/// @nodoc
class __$TransitWhyFactCopyWithImpl<$Res>
    implements _$TransitWhyFactCopyWith<$Res> {
  __$TransitWhyFactCopyWithImpl(this._self, this._then);

  final _TransitWhyFact _self;
  final $Res Function(_TransitWhyFact) _then;

/// Create a copy of TransitWhyFact
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? planet = null,Object? sign = null,Object? house = null,Object? source = null,}) {
  return _then(_TransitWhyFact(
planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign,house: null == house ? _self.house : house // ignore: cast_nullable_to_non_nullable
as int,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$TransitDashaPeriod {

 TransitDashaTier get tier; AstrologyPlanet get lord; List<int> get governedHouses; int? get occupiedHouse; List<int> get activatedHouses;
/// Create a copy of TransitDashaPeriod
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitDashaPeriodCopyWith<TransitDashaPeriod> get copyWith => _$TransitDashaPeriodCopyWithImpl<TransitDashaPeriod>(this as TransitDashaPeriod, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransitDashaPeriod;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitDashaPeriod&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.lord, _this.lord) || other.lord == _this.lord)&&const DeepCollectionEquality().equals(other.governedHouses, _this.governedHouses)&&(identical(other.occupiedHouse, _this.occupiedHouse) || other.occupiedHouse == _this.occupiedHouse)&&const DeepCollectionEquality().equals(other.activatedHouses, _this.activatedHouses));
}


@override
int get hashCode {
  final _this = this as TransitDashaPeriod;
  return Object.hash(runtimeType,_this.tier,_this.lord,const DeepCollectionEquality().hash(_this.governedHouses),_this.occupiedHouse,const DeepCollectionEquality().hash(_this.activatedHouses));
}

@override
String toString() {
  final _this = this as TransitDashaPeriod;
  return 'TransitDashaPeriod(tier: ${_this.tier}, lord: ${_this.lord}, governedHouses: ${_this.governedHouses}, occupiedHouse: ${_this.occupiedHouse}, activatedHouses: ${_this.activatedHouses})';
}


}

/// @nodoc
abstract mixin class $TransitDashaPeriodCopyWith<$Res>  {
  factory $TransitDashaPeriodCopyWith(TransitDashaPeriod value, $Res Function(TransitDashaPeriod) _then) = _$TransitDashaPeriodCopyWithImpl;
@useResult
$Res call({
 TransitDashaTier tier, AstrologyPlanet lord, List<int> governedHouses, int? occupiedHouse, List<int> activatedHouses
});




}
/// @nodoc
class _$TransitDashaPeriodCopyWithImpl<$Res>
    implements $TransitDashaPeriodCopyWith<$Res> {
  _$TransitDashaPeriodCopyWithImpl(this._self, this._then);

  final TransitDashaPeriod _self;
  final $Res Function(TransitDashaPeriod) _then;

/// Create a copy of TransitDashaPeriod
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tier = null,Object? lord = null,Object? governedHouses = null,Object? occupiedHouse = freezed,Object? activatedHouses = null,}) {
  return _then(TransitDashaPeriod(
tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as TransitDashaTier,lord: null == lord ? _self.lord : lord // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,governedHouses: null == governedHouses ? _self.governedHouses : governedHouses // ignore: cast_nullable_to_non_nullable
as List<int>,occupiedHouse: freezed == occupiedHouse ? _self.occupiedHouse : occupiedHouse // ignore: cast_nullable_to_non_nullable
as int?,activatedHouses: null == activatedHouses ? _self.activatedHouses : activatedHouses // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

}


/// Adds pattern-matching-related methods to [TransitDashaPeriod].
extension TransitDashaPeriodPatterns on TransitDashaPeriod {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransitDashaPeriod value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransitDashaPeriod() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransitDashaPeriod value)  $default,){
final _that = this;
switch (_that) {
case _TransitDashaPeriod():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransitDashaPeriod value)?  $default,){
final _that = this;
switch (_that) {
case _TransitDashaPeriod() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TransitDashaTier tier,  AstrologyPlanet lord,  List<int> governedHouses,  int? occupiedHouse,  List<int> activatedHouses)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransitDashaPeriod() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TransitDashaTier tier,  AstrologyPlanet lord,  List<int> governedHouses,  int? occupiedHouse,  List<int> activatedHouses)  $default,) {final _that = this;
switch (_that) {
case _TransitDashaPeriod():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TransitDashaTier tier,  AstrologyPlanet lord,  List<int> governedHouses,  int? occupiedHouse,  List<int> activatedHouses)?  $default,) {final _that = this;
switch (_that) {
case _TransitDashaPeriod() when $default != null:
return $default(_that.tier,_that.lord,_that.governedHouses,_that.occupiedHouse,_that.activatedHouses);case _:
  return null;

}
}

}

/// @nodoc


class _TransitDashaPeriod implements TransitDashaPeriod {
  const _TransitDashaPeriod({required this.tier, required this.lord,  List<int> governedHouses = const <int>[], this.occupiedHouse,  List<int> activatedHouses = const <int>[]}): _governedHouses = governedHouses,_activatedHouses = activatedHouses;
  

@override final  TransitDashaTier tier;
@override final  AstrologyPlanet lord;
 final  List<int> _governedHouses;
@override@JsonKey() List<int> get governedHouses {
  if (_governedHouses is EqualUnmodifiableListView) return _governedHouses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_governedHouses);
}

@override final  int? occupiedHouse;
 final  List<int> _activatedHouses;
@override@JsonKey() List<int> get activatedHouses {
  if (_activatedHouses is EqualUnmodifiableListView) return _activatedHouses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_activatedHouses);
}


/// Create a copy of TransitDashaPeriod
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransitDashaPeriodCopyWith<_TransitDashaPeriod> get copyWith => __$TransitDashaPeriodCopyWithImpl<_TransitDashaPeriod>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitDashaPeriod&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.lord, lord) || other.lord == lord)&&const DeepCollectionEquality().equals(other.governedHouses, _governedHouses)&&(identical(other.occupiedHouse, occupiedHouse) || other.occupiedHouse == occupiedHouse)&&const DeepCollectionEquality().equals(other.activatedHouses, _activatedHouses));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tier,lord,const DeepCollectionEquality().hash(_governedHouses),occupiedHouse,const DeepCollectionEquality().hash(_activatedHouses));
}

@override
String toString() {
    return 'TransitDashaPeriod(tier: $tier, lord: $lord, governedHouses: $governedHouses, occupiedHouse: $occupiedHouse, activatedHouses: $activatedHouses)';
}


}

/// @nodoc
abstract mixin class _$TransitDashaPeriodCopyWith<$Res> implements $TransitDashaPeriodCopyWith<$Res> {
  factory _$TransitDashaPeriodCopyWith(_TransitDashaPeriod value, $Res Function(_TransitDashaPeriod) _then) = __$TransitDashaPeriodCopyWithImpl;
@override @useResult
$Res call({
 TransitDashaTier tier, AstrologyPlanet lord, List<int> governedHouses, int? occupiedHouse, List<int> activatedHouses
});




}
/// @nodoc
class __$TransitDashaPeriodCopyWithImpl<$Res>
    implements _$TransitDashaPeriodCopyWith<$Res> {
  __$TransitDashaPeriodCopyWithImpl(this._self, this._then);

  final _TransitDashaPeriod _self;
  final $Res Function(_TransitDashaPeriod) _then;

/// Create a copy of TransitDashaPeriod
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tier = null,Object? lord = null,Object? governedHouses = null,Object? occupiedHouse = freezed,Object? activatedHouses = null,}) {
  return _then(_TransitDashaPeriod(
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
mixin _$TransitWhyMatch {

 TransitDashaTier get tier; AstrologyPlanet get lord; TransitMatchRelation get relation; AstrologyPlanet get planet; ZodiacSign get sign; int get house; List<int> get governedHouses; int? get occupiedHouse;
/// Create a copy of TransitWhyMatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitWhyMatchCopyWith<TransitWhyMatch> get copyWith => _$TransitWhyMatchCopyWithImpl<TransitWhyMatch>(this as TransitWhyMatch, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransitWhyMatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitWhyMatch&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.lord, _this.lord) || other.lord == _this.lord)&&(identical(other.relation, _this.relation) || other.relation == _this.relation)&&(identical(other.planet, _this.planet) || other.planet == _this.planet)&&(identical(other.sign, _this.sign) || other.sign == _this.sign)&&(identical(other.house, _this.house) || other.house == _this.house)&&const DeepCollectionEquality().equals(other.governedHouses, _this.governedHouses)&&(identical(other.occupiedHouse, _this.occupiedHouse) || other.occupiedHouse == _this.occupiedHouse));
}


@override
int get hashCode {
  final _this = this as TransitWhyMatch;
  return Object.hash(runtimeType,_this.tier,_this.lord,_this.relation,_this.planet,_this.sign,_this.house,const DeepCollectionEquality().hash(_this.governedHouses),_this.occupiedHouse);
}

@override
String toString() {
  final _this = this as TransitWhyMatch;
  return 'TransitWhyMatch(tier: ${_this.tier}, lord: ${_this.lord}, relation: ${_this.relation}, planet: ${_this.planet}, sign: ${_this.sign}, house: ${_this.house}, governedHouses: ${_this.governedHouses}, occupiedHouse: ${_this.occupiedHouse})';
}


}

/// @nodoc
abstract mixin class $TransitWhyMatchCopyWith<$Res>  {
  factory $TransitWhyMatchCopyWith(TransitWhyMatch value, $Res Function(TransitWhyMatch) _then) = _$TransitWhyMatchCopyWithImpl;
@useResult
$Res call({
 TransitDashaTier tier, AstrologyPlanet lord, TransitMatchRelation relation, AstrologyPlanet planet, ZodiacSign sign, int house, List<int> governedHouses, int? occupiedHouse
});




}
/// @nodoc
class _$TransitWhyMatchCopyWithImpl<$Res>
    implements $TransitWhyMatchCopyWith<$Res> {
  _$TransitWhyMatchCopyWithImpl(this._self, this._then);

  final TransitWhyMatch _self;
  final $Res Function(TransitWhyMatch) _then;

/// Create a copy of TransitWhyMatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tier = null,Object? lord = null,Object? relation = null,Object? planet = null,Object? sign = null,Object? house = null,Object? governedHouses = null,Object? occupiedHouse = freezed,}) {
  return _then(TransitWhyMatch(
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


/// Adds pattern-matching-related methods to [TransitWhyMatch].
extension TransitWhyMatchPatterns on TransitWhyMatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransitWhyMatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransitWhyMatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransitWhyMatch value)  $default,){
final _that = this;
switch (_that) {
case _TransitWhyMatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransitWhyMatch value)?  $default,){
final _that = this;
switch (_that) {
case _TransitWhyMatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TransitDashaTier tier,  AstrologyPlanet lord,  TransitMatchRelation relation,  AstrologyPlanet planet,  ZodiacSign sign,  int house,  List<int> governedHouses,  int? occupiedHouse)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransitWhyMatch() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TransitDashaTier tier,  AstrologyPlanet lord,  TransitMatchRelation relation,  AstrologyPlanet planet,  ZodiacSign sign,  int house,  List<int> governedHouses,  int? occupiedHouse)  $default,) {final _that = this;
switch (_that) {
case _TransitWhyMatch():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TransitDashaTier tier,  AstrologyPlanet lord,  TransitMatchRelation relation,  AstrologyPlanet planet,  ZodiacSign sign,  int house,  List<int> governedHouses,  int? occupiedHouse)?  $default,) {final _that = this;
switch (_that) {
case _TransitWhyMatch() when $default != null:
return $default(_that.tier,_that.lord,_that.relation,_that.planet,_that.sign,_that.house,_that.governedHouses,_that.occupiedHouse);case _:
  return null;

}
}

}

/// @nodoc


class _TransitWhyMatch implements TransitWhyMatch {
  const _TransitWhyMatch({required this.tier, required this.lord, required this.relation, required this.planet, required this.sign, required this.house,  List<int> governedHouses = const <int>[], this.occupiedHouse}): _governedHouses = governedHouses;
  

@override final  TransitDashaTier tier;
@override final  AstrologyPlanet lord;
@override final  TransitMatchRelation relation;
@override final  AstrologyPlanet planet;
@override final  ZodiacSign sign;
@override final  int house;
 final  List<int> _governedHouses;
@override@JsonKey() List<int> get governedHouses {
  if (_governedHouses is EqualUnmodifiableListView) return _governedHouses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_governedHouses);
}

@override final  int? occupiedHouse;

/// Create a copy of TransitWhyMatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransitWhyMatchCopyWith<_TransitWhyMatch> get copyWith => __$TransitWhyMatchCopyWithImpl<_TransitWhyMatch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitWhyMatch&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.lord, lord) || other.lord == lord)&&(identical(other.relation, relation) || other.relation == relation)&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.house, house) || other.house == house)&&const DeepCollectionEquality().equals(other.governedHouses, _governedHouses)&&(identical(other.occupiedHouse, occupiedHouse) || other.occupiedHouse == occupiedHouse));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tier,lord,relation,planet,sign,house,const DeepCollectionEquality().hash(_governedHouses),occupiedHouse);
}

@override
String toString() {
    return 'TransitWhyMatch(tier: $tier, lord: $lord, relation: $relation, planet: $planet, sign: $sign, house: $house, governedHouses: $governedHouses, occupiedHouse: $occupiedHouse)';
}


}

/// @nodoc
abstract mixin class _$TransitWhyMatchCopyWith<$Res> implements $TransitWhyMatchCopyWith<$Res> {
  factory _$TransitWhyMatchCopyWith(_TransitWhyMatch value, $Res Function(_TransitWhyMatch) _then) = __$TransitWhyMatchCopyWithImpl;
@override @useResult
$Res call({
 TransitDashaTier tier, AstrologyPlanet lord, TransitMatchRelation relation, AstrologyPlanet planet, ZodiacSign sign, int house, List<int> governedHouses, int? occupiedHouse
});




}
/// @nodoc
class __$TransitWhyMatchCopyWithImpl<$Res>
    implements _$TransitWhyMatchCopyWith<$Res> {
  __$TransitWhyMatchCopyWithImpl(this._self, this._then);

  final _TransitWhyMatch _self;
  final $Res Function(_TransitWhyMatch) _then;

/// Create a copy of TransitWhyMatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tier = null,Object? lord = null,Object? relation = null,Object? planet = null,Object? sign = null,Object? house = null,Object? governedHouses = null,Object? occupiedHouse = freezed,}) {
  return _then(_TransitWhyMatch(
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
mixin _$TransitHouseTheme {

 int get house; String get theme;
/// Create a copy of TransitHouseTheme
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitHouseThemeCopyWith<TransitHouseTheme> get copyWith => _$TransitHouseThemeCopyWithImpl<TransitHouseTheme>(this as TransitHouseTheme, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransitHouseTheme;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitHouseTheme&&(identical(other.house, _this.house) || other.house == _this.house)&&(identical(other.theme, _this.theme) || other.theme == _this.theme));
}


@override
int get hashCode {
  final _this = this as TransitHouseTheme;
  return Object.hash(runtimeType,_this.house,_this.theme);
}

@override
String toString() {
  final _this = this as TransitHouseTheme;
  return 'TransitHouseTheme(house: ${_this.house}, theme: ${_this.theme})';
}


}

/// @nodoc
abstract mixin class $TransitHouseThemeCopyWith<$Res>  {
  factory $TransitHouseThemeCopyWith(TransitHouseTheme value, $Res Function(TransitHouseTheme) _then) = _$TransitHouseThemeCopyWithImpl;
@useResult
$Res call({
 int house, String theme
});




}
/// @nodoc
class _$TransitHouseThemeCopyWithImpl<$Res>
    implements $TransitHouseThemeCopyWith<$Res> {
  _$TransitHouseThemeCopyWithImpl(this._self, this._then);

  final TransitHouseTheme _self;
  final $Res Function(TransitHouseTheme) _then;

/// Create a copy of TransitHouseTheme
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? house = null,Object? theme = null,}) {
  return _then(TransitHouseTheme(
house: null == house ? _self.house : house // ignore: cast_nullable_to_non_nullable
as int,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TransitHouseTheme].
extension TransitHouseThemePatterns on TransitHouseTheme {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransitHouseTheme value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransitHouseTheme() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransitHouseTheme value)  $default,){
final _that = this;
switch (_that) {
case _TransitHouseTheme():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransitHouseTheme value)?  $default,){
final _that = this;
switch (_that) {
case _TransitHouseTheme() when $default != null:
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
case _TransitHouseTheme() when $default != null:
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
case _TransitHouseTheme():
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
case _TransitHouseTheme() when $default != null:
return $default(_that.house,_that.theme);case _:
  return null;

}
}

}

/// @nodoc


class _TransitHouseTheme implements TransitHouseTheme {
  const _TransitHouseTheme({required this.house, required this.theme});
  

@override final  int house;
@override final  String theme;

/// Create a copy of TransitHouseTheme
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransitHouseThemeCopyWith<_TransitHouseTheme> get copyWith => __$TransitHouseThemeCopyWithImpl<_TransitHouseTheme>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitHouseTheme&&(identical(other.house, house) || other.house == house)&&(identical(other.theme, theme) || other.theme == theme));
}


@override
int get hashCode {
    return Object.hash(runtimeType,house,theme);
}

@override
String toString() {
    return 'TransitHouseTheme(house: $house, theme: $theme)';
}


}

/// @nodoc
abstract mixin class _$TransitHouseThemeCopyWith<$Res> implements $TransitHouseThemeCopyWith<$Res> {
  factory _$TransitHouseThemeCopyWith(_TransitHouseTheme value, $Res Function(_TransitHouseTheme) _then) = __$TransitHouseThemeCopyWithImpl;
@override @useResult
$Res call({
 int house, String theme
});




}
/// @nodoc
class __$TransitHouseThemeCopyWithImpl<$Res>
    implements _$TransitHouseThemeCopyWith<$Res> {
  __$TransitHouseThemeCopyWithImpl(this._self, this._then);

  final _TransitHouseTheme _self;
  final $Res Function(_TransitHouseTheme) _then;

/// Create a copy of TransitHouseTheme
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? house = null,Object? theme = null,}) {
  return _then(_TransitHouseTheme(
house: null == house ? _self.house : house // ignore: cast_nullable_to_non_nullable
as int,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
