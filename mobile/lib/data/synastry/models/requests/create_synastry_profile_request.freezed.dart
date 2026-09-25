// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_synastry_profile_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateSynastryProfileRequest {

/// Partner's display name, at most 120 characters.
 String get name;/// Birth calendar date in `YYYY-MM-DD`.
 String get birthDate;/// Known birth wall-clock time in `HH:mm:ss`.
 String get birthTime;/// City selected through the existing onboarding address search.
 String get birthCity;/// IANA time zone of the selected birth city.
 String get timezone;/// Birth latitude in decimal degrees, between -90 and 90.
 double get latitude;/// Birth longitude in decimal degrees, between -180 and 180.
 double get longitude;/// Core-vedic accepted partner gender (`male`, `female`, `other`).
 SynastryProfileGender get gender;/// Explicit engine system; the server defaults to western if omitted.
 AstrologyMode get astrologyMode;/// Only included when [gender] is `other`.
@JsonKey(includeIfNull: false) SynastryProfileOrientation? get sexualOrientation;
/// Create a copy of CreateSynastryProfileRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateSynastryProfileRequestCopyWith<CreateSynastryProfileRequest> get copyWith => _$CreateSynastryProfileRequestCopyWithImpl<CreateSynastryProfileRequest>(this as CreateSynastryProfileRequest, _$identity);

  /// Serializes this CreateSynastryProfileRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CreateSynastryProfileRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateSynastryProfileRequest&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.birthTime, _this.birthTime) || other.birthTime == _this.birthTime)&&(identical(other.birthCity, _this.birthCity) || other.birthCity == _this.birthCity)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.astrologyMode, _this.astrologyMode) || other.astrologyMode == _this.astrologyMode)&&(identical(other.sexualOrientation, _this.sexualOrientation) || other.sexualOrientation == _this.sexualOrientation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CreateSynastryProfileRequest;
  return Object.hash(runtimeType,_this.name,_this.birthDate,_this.birthTime,_this.birthCity,_this.timezone,_this.latitude,_this.longitude,_this.gender,_this.astrologyMode,_this.sexualOrientation);
}

@override
String toString() {
  final _this = this as CreateSynastryProfileRequest;
  return 'CreateSynastryProfileRequest(name: ${_this.name}, birthDate: ${_this.birthDate}, birthTime: ${_this.birthTime}, birthCity: ${_this.birthCity}, timezone: ${_this.timezone}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, gender: ${_this.gender}, astrologyMode: ${_this.astrologyMode}, sexualOrientation: ${_this.sexualOrientation})';
}


}

/// @nodoc
abstract mixin class $CreateSynastryProfileRequestCopyWith<$Res>  {
  factory $CreateSynastryProfileRequestCopyWith(CreateSynastryProfileRequest value, $Res Function(CreateSynastryProfileRequest) _then) = _$CreateSynastryProfileRequestCopyWithImpl;
@useResult
$Res call({
 String name, String birthDate, String birthTime, String birthCity, String timezone, double latitude, double longitude, SynastryProfileGender gender, AstrologyMode astrologyMode,@JsonKey(includeIfNull: false) SynastryProfileOrientation? sexualOrientation
});




}
/// @nodoc
class _$CreateSynastryProfileRequestCopyWithImpl<$Res>
    implements $CreateSynastryProfileRequestCopyWith<$Res> {
  _$CreateSynastryProfileRequestCopyWithImpl(this._self, this._then);

  final CreateSynastryProfileRequest _self;
  final $Res Function(CreateSynastryProfileRequest) _then;

/// Create a copy of CreateSynastryProfileRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? birthDate = null,Object? birthTime = null,Object? birthCity = null,Object? timezone = null,Object? latitude = null,Object? longitude = null,Object? gender = null,Object? astrologyMode = null,Object? sexualOrientation = freezed,}) {
  return _then(CreateSynastryProfileRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,birthDate: null == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String,birthTime: null == birthTime ? _self.birthTime : birthTime // ignore: cast_nullable_to_non_nullable
as String,birthCity: null == birthCity ? _self.birthCity : birthCity // ignore: cast_nullable_to_non_nullable
as String,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,gender: null == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as SynastryProfileGender,astrologyMode: null == astrologyMode ? _self.astrologyMode : astrologyMode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,sexualOrientation: freezed == sexualOrientation ? _self.sexualOrientation : sexualOrientation // ignore: cast_nullable_to_non_nullable
as SynastryProfileOrientation?,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateSynastryProfileRequest].
extension CreateSynastryProfileRequestPatterns on CreateSynastryProfileRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateSynastryProfileRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateSynastryProfileRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateSynastryProfileRequest value)  $default,){
final _that = this;
switch (_that) {
case _CreateSynastryProfileRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateSynastryProfileRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CreateSynastryProfileRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String birthDate,  String birthTime,  String birthCity,  String timezone,  double latitude,  double longitude,  SynastryProfileGender gender,  AstrologyMode astrologyMode, @JsonKey(includeIfNull: false)  SynastryProfileOrientation? sexualOrientation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateSynastryProfileRequest() when $default != null:
return $default(_that.name,_that.birthDate,_that.birthTime,_that.birthCity,_that.timezone,_that.latitude,_that.longitude,_that.gender,_that.astrologyMode,_that.sexualOrientation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String birthDate,  String birthTime,  String birthCity,  String timezone,  double latitude,  double longitude,  SynastryProfileGender gender,  AstrologyMode astrologyMode, @JsonKey(includeIfNull: false)  SynastryProfileOrientation? sexualOrientation)  $default,) {final _that = this;
switch (_that) {
case _CreateSynastryProfileRequest():
return $default(_that.name,_that.birthDate,_that.birthTime,_that.birthCity,_that.timezone,_that.latitude,_that.longitude,_that.gender,_that.astrologyMode,_that.sexualOrientation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String birthDate,  String birthTime,  String birthCity,  String timezone,  double latitude,  double longitude,  SynastryProfileGender gender,  AstrologyMode astrologyMode, @JsonKey(includeIfNull: false)  SynastryProfileOrientation? sexualOrientation)?  $default,) {final _that = this;
switch (_that) {
case _CreateSynastryProfileRequest() when $default != null:
return $default(_that.name,_that.birthDate,_that.birthTime,_that.birthCity,_that.timezone,_that.latitude,_that.longitude,_that.gender,_that.astrologyMode,_that.sexualOrientation);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateSynastryProfileRequest implements CreateSynastryProfileRequest {
  const _CreateSynastryProfileRequest({required this.name, required this.birthDate, required this.birthTime, required this.birthCity, required this.timezone, required this.latitude, required this.longitude, required this.gender, required this.astrologyMode, @JsonKey(includeIfNull: false) this.sexualOrientation});
  factory _CreateSynastryProfileRequest.fromJson(Map<String, dynamic> json) => _$CreateSynastryProfileRequestFromJson(json);

/// Partner's display name, at most 120 characters.
@override final  String name;
/// Birth calendar date in `YYYY-MM-DD`.
@override final  String birthDate;
/// Known birth wall-clock time in `HH:mm:ss`.
@override final  String birthTime;
/// City selected through the existing onboarding address search.
@override final  String birthCity;
/// IANA time zone of the selected birth city.
@override final  String timezone;
/// Birth latitude in decimal degrees, between -90 and 90.
@override final  double latitude;
/// Birth longitude in decimal degrees, between -180 and 180.
@override final  double longitude;
/// Core-vedic accepted partner gender (`male`, `female`, `other`).
@override final  SynastryProfileGender gender;
/// Explicit engine system; the server defaults to western if omitted.
@override final  AstrologyMode astrologyMode;
/// Only included when [gender] is `other`.
@override@JsonKey(includeIfNull: false) final  SynastryProfileOrientation? sexualOrientation;

/// Create a copy of CreateSynastryProfileRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateSynastryProfileRequestCopyWith<_CreateSynastryProfileRequest> get copyWith => __$CreateSynastryProfileRequestCopyWithImpl<_CreateSynastryProfileRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateSynastryProfileRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateSynastryProfileRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.birthTime, birthTime) || other.birthTime == birthTime)&&(identical(other.birthCity, birthCity) || other.birthCity == birthCity)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.astrologyMode, astrologyMode) || other.astrologyMode == astrologyMode)&&(identical(other.sexualOrientation, sexualOrientation) || other.sexualOrientation == sexualOrientation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,birthDate,birthTime,birthCity,timezone,latitude,longitude,gender,astrologyMode,sexualOrientation);
}

@override
String toString() {
    return 'CreateSynastryProfileRequest(name: $name, birthDate: $birthDate, birthTime: $birthTime, birthCity: $birthCity, timezone: $timezone, latitude: $latitude, longitude: $longitude, gender: $gender, astrologyMode: $astrologyMode, sexualOrientation: $sexualOrientation)';
}


}

/// @nodoc
abstract mixin class _$CreateSynastryProfileRequestCopyWith<$Res> implements $CreateSynastryProfileRequestCopyWith<$Res> {
  factory _$CreateSynastryProfileRequestCopyWith(_CreateSynastryProfileRequest value, $Res Function(_CreateSynastryProfileRequest) _then) = __$CreateSynastryProfileRequestCopyWithImpl;
@override @useResult
$Res call({
 String name, String birthDate, String birthTime, String birthCity, String timezone, double latitude, double longitude, SynastryProfileGender gender, AstrologyMode astrologyMode,@JsonKey(includeIfNull: false) SynastryProfileOrientation? sexualOrientation
});




}
/// @nodoc
class __$CreateSynastryProfileRequestCopyWithImpl<$Res>
    implements _$CreateSynastryProfileRequestCopyWith<$Res> {
  __$CreateSynastryProfileRequestCopyWithImpl(this._self, this._then);

  final _CreateSynastryProfileRequest _self;
  final $Res Function(_CreateSynastryProfileRequest) _then;

/// Create a copy of CreateSynastryProfileRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? birthDate = null,Object? birthTime = null,Object? birthCity = null,Object? timezone = null,Object? latitude = null,Object? longitude = null,Object? gender = null,Object? astrologyMode = null,Object? sexualOrientation = freezed,}) {
  return _then(_CreateSynastryProfileRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,birthDate: null == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String,birthTime: null == birthTime ? _self.birthTime : birthTime // ignore: cast_nullable_to_non_nullable
as String,birthCity: null == birthCity ? _self.birthCity : birthCity // ignore: cast_nullable_to_non_nullable
as String,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,gender: null == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as SynastryProfileGender,astrologyMode: null == astrologyMode ? _self.astrologyMode : astrologyMode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,sexualOrientation: freezed == sexualOrientation ? _self.sexualOrientation : sexualOrientation // ignore: cast_nullable_to_non_nullable
as SynastryProfileOrientation?,
  ));
}


}

// dart format on
