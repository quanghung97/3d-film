// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'personalized_calendar_transit_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PersonalizedCalendarTransitResponse {

/// Planet name under `planet`, including Western node aliases when used.
 String? get planet;/// English zodiac sign under `sign`; null when the source omits it.
 String? get sign;/// Formatted degrees within `sign` under `degree`, not absolute longitude.
 String? get degree;/// Vedic mansion under `nakshatra`; empty in Western mode.
 String? get nakshatra;/// Vedic mansion lord under `nakshatraLord`; empty in Western mode.
 String? get nakshatraLord;/// Western mansion under `lunarMansion`; empty in Vedic mode.
 String? get lunarMansion;/// Western mansion lord under `mansionLord`; empty in Vedic mode.
 String? get mansionLord;/// Whole-sign house from natal Lagna under `houseFromLagna`.
 int? get houseFromLagna;/// Source terminology for the house under `houseType`.
 String? get houseType;/// Whether the planet is retrograde at the daily snapshot under `retrograde`.
 bool? get retrograde;
/// Create a copy of PersonalizedCalendarTransitResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonalizedCalendarTransitResponseCopyWith<PersonalizedCalendarTransitResponse> get copyWith => _$PersonalizedCalendarTransitResponseCopyWithImpl<PersonalizedCalendarTransitResponse>(this as PersonalizedCalendarTransitResponse, _$identity);

  /// Serializes this PersonalizedCalendarTransitResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PersonalizedCalendarTransitResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonalizedCalendarTransitResponse&&(identical(other.planet, _this.planet) || other.planet == _this.planet)&&(identical(other.sign, _this.sign) || other.sign == _this.sign)&&(identical(other.degree, _this.degree) || other.degree == _this.degree)&&(identical(other.nakshatra, _this.nakshatra) || other.nakshatra == _this.nakshatra)&&(identical(other.nakshatraLord, _this.nakshatraLord) || other.nakshatraLord == _this.nakshatraLord)&&(identical(other.lunarMansion, _this.lunarMansion) || other.lunarMansion == _this.lunarMansion)&&(identical(other.mansionLord, _this.mansionLord) || other.mansionLord == _this.mansionLord)&&(identical(other.houseFromLagna, _this.houseFromLagna) || other.houseFromLagna == _this.houseFromLagna)&&(identical(other.houseType, _this.houseType) || other.houseType == _this.houseType)&&(identical(other.retrograde, _this.retrograde) || other.retrograde == _this.retrograde));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PersonalizedCalendarTransitResponse;
  return Object.hash(runtimeType,_this.planet,_this.sign,_this.degree,_this.nakshatra,_this.nakshatraLord,_this.lunarMansion,_this.mansionLord,_this.houseFromLagna,_this.houseType,_this.retrograde);
}

@override
String toString() {
  final _this = this as PersonalizedCalendarTransitResponse;
  return 'PersonalizedCalendarTransitResponse(planet: ${_this.planet}, sign: ${_this.sign}, degree: ${_this.degree}, nakshatra: ${_this.nakshatra}, nakshatraLord: ${_this.nakshatraLord}, lunarMansion: ${_this.lunarMansion}, mansionLord: ${_this.mansionLord}, houseFromLagna: ${_this.houseFromLagna}, houseType: ${_this.houseType}, retrograde: ${_this.retrograde})';
}


}

/// @nodoc
abstract mixin class $PersonalizedCalendarTransitResponseCopyWith<$Res>  {
  factory $PersonalizedCalendarTransitResponseCopyWith(PersonalizedCalendarTransitResponse value, $Res Function(PersonalizedCalendarTransitResponse) _then) = _$PersonalizedCalendarTransitResponseCopyWithImpl;
@useResult
$Res call({
 String? planet, String? sign, String? degree, String? nakshatra, String? nakshatraLord, String? lunarMansion, String? mansionLord, int? houseFromLagna, String? houseType, bool? retrograde
});




}
/// @nodoc
class _$PersonalizedCalendarTransitResponseCopyWithImpl<$Res>
    implements $PersonalizedCalendarTransitResponseCopyWith<$Res> {
  _$PersonalizedCalendarTransitResponseCopyWithImpl(this._self, this._then);

  final PersonalizedCalendarTransitResponse _self;
  final $Res Function(PersonalizedCalendarTransitResponse) _then;

/// Create a copy of PersonalizedCalendarTransitResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? planet = freezed,Object? sign = freezed,Object? degree = freezed,Object? nakshatra = freezed,Object? nakshatraLord = freezed,Object? lunarMansion = freezed,Object? mansionLord = freezed,Object? houseFromLagna = freezed,Object? houseType = freezed,Object? retrograde = freezed,}) {
  return _then(PersonalizedCalendarTransitResponse(
planet: freezed == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as String?,sign: freezed == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as String?,degree: freezed == degree ? _self.degree : degree // ignore: cast_nullable_to_non_nullable
as String?,nakshatra: freezed == nakshatra ? _self.nakshatra : nakshatra // ignore: cast_nullable_to_non_nullable
as String?,nakshatraLord: freezed == nakshatraLord ? _self.nakshatraLord : nakshatraLord // ignore: cast_nullable_to_non_nullable
as String?,lunarMansion: freezed == lunarMansion ? _self.lunarMansion : lunarMansion // ignore: cast_nullable_to_non_nullable
as String?,mansionLord: freezed == mansionLord ? _self.mansionLord : mansionLord // ignore: cast_nullable_to_non_nullable
as String?,houseFromLagna: freezed == houseFromLagna ? _self.houseFromLagna : houseFromLagna // ignore: cast_nullable_to_non_nullable
as int?,houseType: freezed == houseType ? _self.houseType : houseType // ignore: cast_nullable_to_non_nullable
as String?,retrograde: freezed == retrograde ? _self.retrograde : retrograde // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [PersonalizedCalendarTransitResponse].
extension PersonalizedCalendarTransitResponsePatterns on PersonalizedCalendarTransitResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PersonalizedCalendarTransitResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PersonalizedCalendarTransitResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PersonalizedCalendarTransitResponse value)  $default,){
final _that = this;
switch (_that) {
case _PersonalizedCalendarTransitResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PersonalizedCalendarTransitResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PersonalizedCalendarTransitResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? planet,  String? sign,  String? degree,  String? nakshatra,  String? nakshatraLord,  String? lunarMansion,  String? mansionLord,  int? houseFromLagna,  String? houseType,  bool? retrograde)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PersonalizedCalendarTransitResponse() when $default != null:
return $default(_that.planet,_that.sign,_that.degree,_that.nakshatra,_that.nakshatraLord,_that.lunarMansion,_that.mansionLord,_that.houseFromLagna,_that.houseType,_that.retrograde);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? planet,  String? sign,  String? degree,  String? nakshatra,  String? nakshatraLord,  String? lunarMansion,  String? mansionLord,  int? houseFromLagna,  String? houseType,  bool? retrograde)  $default,) {final _that = this;
switch (_that) {
case _PersonalizedCalendarTransitResponse():
return $default(_that.planet,_that.sign,_that.degree,_that.nakshatra,_that.nakshatraLord,_that.lunarMansion,_that.mansionLord,_that.houseFromLagna,_that.houseType,_that.retrograde);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? planet,  String? sign,  String? degree,  String? nakshatra,  String? nakshatraLord,  String? lunarMansion,  String? mansionLord,  int? houseFromLagna,  String? houseType,  bool? retrograde)?  $default,) {final _that = this;
switch (_that) {
case _PersonalizedCalendarTransitResponse() when $default != null:
return $default(_that.planet,_that.sign,_that.degree,_that.nakshatra,_that.nakshatraLord,_that.lunarMansion,_that.mansionLord,_that.houseFromLagna,_that.houseType,_that.retrograde);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PersonalizedCalendarTransitResponse implements PersonalizedCalendarTransitResponse {
  const _PersonalizedCalendarTransitResponse({this.planet, this.sign, this.degree, this.nakshatra, this.nakshatraLord, this.lunarMansion, this.mansionLord, this.houseFromLagna, this.houseType, this.retrograde});
  factory _PersonalizedCalendarTransitResponse.fromJson(Map<String, dynamic> json) => _$PersonalizedCalendarTransitResponseFromJson(json);

/// Planet name under `planet`, including Western node aliases when used.
@override final  String? planet;
/// English zodiac sign under `sign`; null when the source omits it.
@override final  String? sign;
/// Formatted degrees within `sign` under `degree`, not absolute longitude.
@override final  String? degree;
/// Vedic mansion under `nakshatra`; empty in Western mode.
@override final  String? nakshatra;
/// Vedic mansion lord under `nakshatraLord`; empty in Western mode.
@override final  String? nakshatraLord;
/// Western mansion under `lunarMansion`; empty in Vedic mode.
@override final  String? lunarMansion;
/// Western mansion lord under `mansionLord`; empty in Vedic mode.
@override final  String? mansionLord;
/// Whole-sign house from natal Lagna under `houseFromLagna`.
@override final  int? houseFromLagna;
/// Source terminology for the house under `houseType`.
@override final  String? houseType;
/// Whether the planet is retrograde at the daily snapshot under `retrograde`.
@override final  bool? retrograde;

/// Create a copy of PersonalizedCalendarTransitResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PersonalizedCalendarTransitResponseCopyWith<_PersonalizedCalendarTransitResponse> get copyWith => __$PersonalizedCalendarTransitResponseCopyWithImpl<_PersonalizedCalendarTransitResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PersonalizedCalendarTransitResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PersonalizedCalendarTransitResponse&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.degree, degree) || other.degree == degree)&&(identical(other.nakshatra, nakshatra) || other.nakshatra == nakshatra)&&(identical(other.nakshatraLord, nakshatraLord) || other.nakshatraLord == nakshatraLord)&&(identical(other.lunarMansion, lunarMansion) || other.lunarMansion == lunarMansion)&&(identical(other.mansionLord, mansionLord) || other.mansionLord == mansionLord)&&(identical(other.houseFromLagna, houseFromLagna) || other.houseFromLagna == houseFromLagna)&&(identical(other.houseType, houseType) || other.houseType == houseType)&&(identical(other.retrograde, retrograde) || other.retrograde == retrograde));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,planet,sign,degree,nakshatra,nakshatraLord,lunarMansion,mansionLord,houseFromLagna,houseType,retrograde);
}

@override
String toString() {
    return 'PersonalizedCalendarTransitResponse(planet: $planet, sign: $sign, degree: $degree, nakshatra: $nakshatra, nakshatraLord: $nakshatraLord, lunarMansion: $lunarMansion, mansionLord: $mansionLord, houseFromLagna: $houseFromLagna, houseType: $houseType, retrograde: $retrograde)';
}


}

/// @nodoc
abstract mixin class _$PersonalizedCalendarTransitResponseCopyWith<$Res> implements $PersonalizedCalendarTransitResponseCopyWith<$Res> {
  factory _$PersonalizedCalendarTransitResponseCopyWith(_PersonalizedCalendarTransitResponse value, $Res Function(_PersonalizedCalendarTransitResponse) _then) = __$PersonalizedCalendarTransitResponseCopyWithImpl;
@override @useResult
$Res call({
 String? planet, String? sign, String? degree, String? nakshatra, String? nakshatraLord, String? lunarMansion, String? mansionLord, int? houseFromLagna, String? houseType, bool? retrograde
});




}
/// @nodoc
class __$PersonalizedCalendarTransitResponseCopyWithImpl<$Res>
    implements _$PersonalizedCalendarTransitResponseCopyWith<$Res> {
  __$PersonalizedCalendarTransitResponseCopyWithImpl(this._self, this._then);

  final _PersonalizedCalendarTransitResponse _self;
  final $Res Function(_PersonalizedCalendarTransitResponse) _then;

/// Create a copy of PersonalizedCalendarTransitResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? planet = freezed,Object? sign = freezed,Object? degree = freezed,Object? nakshatra = freezed,Object? nakshatraLord = freezed,Object? lunarMansion = freezed,Object? mansionLord = freezed,Object? houseFromLagna = freezed,Object? houseType = freezed,Object? retrograde = freezed,}) {
  return _then(_PersonalizedCalendarTransitResponse(
planet: freezed == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as String?,sign: freezed == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as String?,degree: freezed == degree ? _self.degree : degree // ignore: cast_nullable_to_non_nullable
as String?,nakshatra: freezed == nakshatra ? _self.nakshatra : nakshatra // ignore: cast_nullable_to_non_nullable
as String?,nakshatraLord: freezed == nakshatraLord ? _self.nakshatraLord : nakshatraLord // ignore: cast_nullable_to_non_nullable
as String?,lunarMansion: freezed == lunarMansion ? _self.lunarMansion : lunarMansion // ignore: cast_nullable_to_non_nullable
as String?,mansionLord: freezed == mansionLord ? _self.mansionLord : mansionLord // ignore: cast_nullable_to_non_nullable
as String?,houseFromLagna: freezed == houseFromLagna ? _self.houseFromLagna : houseFromLagna // ignore: cast_nullable_to_non_nullable
as int?,houseType: freezed == houseType ? _self.houseType : houseType // ignore: cast_nullable_to_non_nullable
as String?,retrograde: freezed == retrograde ? _self.retrograde : retrograde // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
