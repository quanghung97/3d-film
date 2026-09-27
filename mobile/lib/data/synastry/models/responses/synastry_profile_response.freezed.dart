// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'synastry_profile_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SynastryProfileResponse {

/// Stable identifier assigned by the backend.
 String get id;/// Partner's user-facing name.
 String get name;/// Date at the place of birth in `YYYY-MM-DD`.
 String get birthDate;/// Required known birth wall-clock time in `HH:mm:ss`.
 String get birthTime;/// Selected birth city.
 String get birthCity;/// IANA timezone at the city of birth.
 String get timezone;/// Latitude of the birth city, decimal degrees.
 double get latitude;/// Longitude of the birth city, decimal degrees.
 double get longitude;/// Gender accepted by the partner engine; unknown values fail fast.
 SynastryProfileGender get gender;/// Lock status after Pro loss, or active/draft otherwise; unknown status
/// values fail closed.
 SynastryProfileStatus get status;/// Backend creation timestamp in ISO-8601.
 DateTime get createdAt;/// Orientation, if supplied for gender `other`; unknown non-null values
/// fail fast.
 SynastryProfileOrientation? get sexualOrientation;/// Engine system the partner was created under. Absent on a response
/// from a backend that predates this field; the server itself treats
/// that omission as `western`. Unknown non-null values fail fast.
 AstrologyMode? get astrologyMode;
/// Create a copy of SynastryProfileResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryProfileResponseCopyWith<SynastryProfileResponse> get copyWith => _$SynastryProfileResponseCopyWithImpl<SynastryProfileResponse>(this as SynastryProfileResponse, _$identity);

  /// Serializes this SynastryProfileResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SynastryProfileResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryProfileResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.birthTime, _this.birthTime) || other.birthTime == _this.birthTime)&&(identical(other.birthCity, _this.birthCity) || other.birthCity == _this.birthCity)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.sexualOrientation, _this.sexualOrientation) || other.sexualOrientation == _this.sexualOrientation)&&(identical(other.astrologyMode, _this.astrologyMode) || other.astrologyMode == _this.astrologyMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SynastryProfileResponse;
  return Object.hash(runtimeType,_this.id,_this.name,_this.birthDate,_this.birthTime,_this.birthCity,_this.timezone,_this.latitude,_this.longitude,_this.gender,_this.status,_this.createdAt,_this.sexualOrientation,_this.astrologyMode);
}

@override
String toString() {
  final _this = this as SynastryProfileResponse;
  return 'SynastryProfileResponse(id: ${_this.id}, name: ${_this.name}, birthDate: ${_this.birthDate}, birthTime: ${_this.birthTime}, birthCity: ${_this.birthCity}, timezone: ${_this.timezone}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, gender: ${_this.gender}, status: ${_this.status}, createdAt: ${_this.createdAt}, sexualOrientation: ${_this.sexualOrientation}, astrologyMode: ${_this.astrologyMode})';
}


}

/// @nodoc
abstract mixin class $SynastryProfileResponseCopyWith<$Res>  {
  factory $SynastryProfileResponseCopyWith(SynastryProfileResponse value, $Res Function(SynastryProfileResponse) _then) = _$SynastryProfileResponseCopyWithImpl;
@useResult
$Res call({
 String id, String name, String birthDate, String birthTime, String birthCity, String timezone, double latitude, double longitude, SynastryProfileGender gender, SynastryProfileStatus status, DateTime createdAt, SynastryProfileOrientation? sexualOrientation, AstrologyMode? astrologyMode
});




}
/// @nodoc
class _$SynastryProfileResponseCopyWithImpl<$Res>
    implements $SynastryProfileResponseCopyWith<$Res> {
  _$SynastryProfileResponseCopyWithImpl(this._self, this._then);

  final SynastryProfileResponse _self;
  final $Res Function(SynastryProfileResponse) _then;

/// Create a copy of SynastryProfileResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? birthDate = null,Object? birthTime = null,Object? birthCity = null,Object? timezone = null,Object? latitude = null,Object? longitude = null,Object? gender = null,Object? status = null,Object? createdAt = null,Object? sexualOrientation = freezed,Object? astrologyMode = freezed,}) {
  return _then(SynastryProfileResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,birthDate: null == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String,birthTime: null == birthTime ? _self.birthTime : birthTime // ignore: cast_nullable_to_non_nullable
as String,birthCity: null == birthCity ? _self.birthCity : birthCity // ignore: cast_nullable_to_non_nullable
as String,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,gender: null == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as SynastryProfileGender,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SynastryProfileStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,sexualOrientation: freezed == sexualOrientation ? _self.sexualOrientation : sexualOrientation // ignore: cast_nullable_to_non_nullable
as SynastryProfileOrientation?,astrologyMode: freezed == astrologyMode ? _self.astrologyMode : astrologyMode // ignore: cast_nullable_to_non_nullable
as AstrologyMode?,
  ));
}

}


/// Adds pattern-matching-related methods to [SynastryProfileResponse].
extension SynastryProfileResponsePatterns on SynastryProfileResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryProfileResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryProfileResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryProfileResponse value)  $default,){
final _that = this;
switch (_that) {
case _SynastryProfileResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryProfileResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryProfileResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String birthDate,  String birthTime,  String birthCity,  String timezone,  double latitude,  double longitude,  SynastryProfileGender gender,  SynastryProfileStatus status,  DateTime createdAt,  SynastryProfileOrientation? sexualOrientation,  AstrologyMode? astrologyMode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryProfileResponse() when $default != null:
return $default(_that.id,_that.name,_that.birthDate,_that.birthTime,_that.birthCity,_that.timezone,_that.latitude,_that.longitude,_that.gender,_that.status,_that.createdAt,_that.sexualOrientation,_that.astrologyMode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String birthDate,  String birthTime,  String birthCity,  String timezone,  double latitude,  double longitude,  SynastryProfileGender gender,  SynastryProfileStatus status,  DateTime createdAt,  SynastryProfileOrientation? sexualOrientation,  AstrologyMode? astrologyMode)  $default,) {final _that = this;
switch (_that) {
case _SynastryProfileResponse():
return $default(_that.id,_that.name,_that.birthDate,_that.birthTime,_that.birthCity,_that.timezone,_that.latitude,_that.longitude,_that.gender,_that.status,_that.createdAt,_that.sexualOrientation,_that.astrologyMode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String birthDate,  String birthTime,  String birthCity,  String timezone,  double latitude,  double longitude,  SynastryProfileGender gender,  SynastryProfileStatus status,  DateTime createdAt,  SynastryProfileOrientation? sexualOrientation,  AstrologyMode? astrologyMode)?  $default,) {final _that = this;
switch (_that) {
case _SynastryProfileResponse() when $default != null:
return $default(_that.id,_that.name,_that.birthDate,_that.birthTime,_that.birthCity,_that.timezone,_that.latitude,_that.longitude,_that.gender,_that.status,_that.createdAt,_that.sexualOrientation,_that.astrologyMode);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SynastryProfileResponse implements SynastryProfileResponse {
  const _SynastryProfileResponse({required this.id, required this.name, required this.birthDate, required this.birthTime, required this.birthCity, required this.timezone, required this.latitude, required this.longitude, required this.gender, required this.status, required this.createdAt, this.sexualOrientation, this.astrologyMode});
  factory _SynastryProfileResponse.fromJson(Map<String, dynamic> json) => _$SynastryProfileResponseFromJson(json);

/// Stable identifier assigned by the backend.
@override final  String id;
/// Partner's user-facing name.
@override final  String name;
/// Date at the place of birth in `YYYY-MM-DD`.
@override final  String birthDate;
/// Required known birth wall-clock time in `HH:mm:ss`.
@override final  String birthTime;
/// Selected birth city.
@override final  String birthCity;
/// IANA timezone at the city of birth.
@override final  String timezone;
/// Latitude of the birth city, decimal degrees.
@override final  double latitude;
/// Longitude of the birth city, decimal degrees.
@override final  double longitude;
/// Gender accepted by the partner engine; unknown values fail fast.
@override final  SynastryProfileGender gender;
/// Lock status after Pro loss, or active/draft otherwise; unknown status
/// values fail closed.
@override final  SynastryProfileStatus status;
/// Backend creation timestamp in ISO-8601.
@override final  DateTime createdAt;
/// Orientation, if supplied for gender `other`; unknown non-null values
/// fail fast.
@override final  SynastryProfileOrientation? sexualOrientation;
/// Engine system the partner was created under. Absent on a response
/// from a backend that predates this field; the server itself treats
/// that omission as `western`. Unknown non-null values fail fast.
@override final  AstrologyMode? astrologyMode;

/// Create a copy of SynastryProfileResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryProfileResponseCopyWith<_SynastryProfileResponse> get copyWith => __$SynastryProfileResponseCopyWithImpl<_SynastryProfileResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SynastryProfileResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryProfileResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.birthTime, birthTime) || other.birthTime == birthTime)&&(identical(other.birthCity, birthCity) || other.birthCity == birthCity)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.sexualOrientation, sexualOrientation) || other.sexualOrientation == sexualOrientation)&&(identical(other.astrologyMode, astrologyMode) || other.astrologyMode == astrologyMode));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,birthDate,birthTime,birthCity,timezone,latitude,longitude,gender,status,createdAt,sexualOrientation,astrologyMode);
}

@override
String toString() {
    return 'SynastryProfileResponse(id: $id, name: $name, birthDate: $birthDate, birthTime: $birthTime, birthCity: $birthCity, timezone: $timezone, latitude: $latitude, longitude: $longitude, gender: $gender, status: $status, createdAt: $createdAt, sexualOrientation: $sexualOrientation, astrologyMode: $astrologyMode)';
}


}

/// @nodoc
abstract mixin class _$SynastryProfileResponseCopyWith<$Res> implements $SynastryProfileResponseCopyWith<$Res> {
  factory _$SynastryProfileResponseCopyWith(_SynastryProfileResponse value, $Res Function(_SynastryProfileResponse) _then) = __$SynastryProfileResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String birthDate, String birthTime, String birthCity, String timezone, double latitude, double longitude, SynastryProfileGender gender, SynastryProfileStatus status, DateTime createdAt, SynastryProfileOrientation? sexualOrientation, AstrologyMode? astrologyMode
});




}
/// @nodoc
class __$SynastryProfileResponseCopyWithImpl<$Res>
    implements _$SynastryProfileResponseCopyWith<$Res> {
  __$SynastryProfileResponseCopyWithImpl(this._self, this._then);

  final _SynastryProfileResponse _self;
  final $Res Function(_SynastryProfileResponse) _then;

/// Create a copy of SynastryProfileResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? birthDate = null,Object? birthTime = null,Object? birthCity = null,Object? timezone = null,Object? latitude = null,Object? longitude = null,Object? gender = null,Object? status = null,Object? createdAt = null,Object? sexualOrientation = freezed,Object? astrologyMode = freezed,}) {
  return _then(_SynastryProfileResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,birthDate: null == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String,birthTime: null == birthTime ? _self.birthTime : birthTime // ignore: cast_nullable_to_non_nullable
as String,birthCity: null == birthCity ? _self.birthCity : birthCity // ignore: cast_nullable_to_non_nullable
as String,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,gender: null == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as SynastryProfileGender,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SynastryProfileStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,sexualOrientation: freezed == sexualOrientation ? _self.sexualOrientation : sexualOrientation // ignore: cast_nullable_to_non_nullable
as SynastryProfileOrientation?,astrologyMode: freezed == astrologyMode ? _self.astrologyMode : astrologyMode // ignore: cast_nullable_to_non_nullable
as AstrologyMode?,
  ));
}


}

// dart format on
