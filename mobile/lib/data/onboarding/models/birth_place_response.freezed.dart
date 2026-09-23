// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'birth_place_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BirthPlaceResponse {

/// Stable OpenStreetMap identifier returned as `placeId`.
 int get placeId;/// Human-readable place and region label returned as `displayName`.
 String get displayName;/// Latitude in decimal degrees used for chart calculation.
 double get latitude;/// Longitude in decimal degrees used for chart calculation.
 double get longitude;/// IANA timezone derived from coordinates; omitted by older backends.
 String? get timezone;/// Normalized city/town/village name when available.
 String? get city;/// Country name when available.
 String? get country;
/// Create a copy of BirthPlaceResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BirthPlaceResponseCopyWith<BirthPlaceResponse> get copyWith => _$BirthPlaceResponseCopyWithImpl<BirthPlaceResponse>(this as BirthPlaceResponse, _$identity);

  /// Serializes this BirthPlaceResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BirthPlaceResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BirthPlaceResponse&&(identical(other.placeId, _this.placeId) || other.placeId == _this.placeId)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.country, _this.country) || other.country == _this.country));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BirthPlaceResponse;
  return Object.hash(runtimeType,_this.placeId,_this.displayName,_this.latitude,_this.longitude,_this.timezone,_this.city,_this.country);
}

@override
String toString() {
  final _this = this as BirthPlaceResponse;
  return 'BirthPlaceResponse(placeId: ${_this.placeId}, displayName: ${_this.displayName}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, timezone: ${_this.timezone}, city: ${_this.city}, country: ${_this.country})';
}


}

/// @nodoc
abstract mixin class $BirthPlaceResponseCopyWith<$Res>  {
  factory $BirthPlaceResponseCopyWith(BirthPlaceResponse value, $Res Function(BirthPlaceResponse) _then) = _$BirthPlaceResponseCopyWithImpl;
@useResult
$Res call({
 int placeId, String displayName, double latitude, double longitude, String? timezone, String? city, String? country
});




}
/// @nodoc
class _$BirthPlaceResponseCopyWithImpl<$Res>
    implements $BirthPlaceResponseCopyWith<$Res> {
  _$BirthPlaceResponseCopyWithImpl(this._self, this._then);

  final BirthPlaceResponse _self;
  final $Res Function(BirthPlaceResponse) _then;

/// Create a copy of BirthPlaceResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? placeId = null,Object? displayName = null,Object? latitude = null,Object? longitude = null,Object? timezone = freezed,Object? city = freezed,Object? country = freezed,}) {
  return _then(BirthPlaceResponse(
placeId: null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as int,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BirthPlaceResponse].
extension BirthPlaceResponsePatterns on BirthPlaceResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BirthPlaceResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BirthPlaceResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BirthPlaceResponse value)  $default,){
final _that = this;
switch (_that) {
case _BirthPlaceResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BirthPlaceResponse value)?  $default,){
final _that = this;
switch (_that) {
case _BirthPlaceResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int placeId,  String displayName,  double latitude,  double longitude,  String? timezone,  String? city,  String? country)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BirthPlaceResponse() when $default != null:
return $default(_that.placeId,_that.displayName,_that.latitude,_that.longitude,_that.timezone,_that.city,_that.country);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int placeId,  String displayName,  double latitude,  double longitude,  String? timezone,  String? city,  String? country)  $default,) {final _that = this;
switch (_that) {
case _BirthPlaceResponse():
return $default(_that.placeId,_that.displayName,_that.latitude,_that.longitude,_that.timezone,_that.city,_that.country);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int placeId,  String displayName,  double latitude,  double longitude,  String? timezone,  String? city,  String? country)?  $default,) {final _that = this;
switch (_that) {
case _BirthPlaceResponse() when $default != null:
return $default(_that.placeId,_that.displayName,_that.latitude,_that.longitude,_that.timezone,_that.city,_that.country);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BirthPlaceResponse implements BirthPlaceResponse {
  const _BirthPlaceResponse({required this.placeId, required this.displayName, required this.latitude, required this.longitude, this.timezone, this.city, this.country});
  factory _BirthPlaceResponse.fromJson(Map<String, dynamic> json) => _$BirthPlaceResponseFromJson(json);

/// Stable OpenStreetMap identifier returned as `placeId`.
@override final  int placeId;
/// Human-readable place and region label returned as `displayName`.
@override final  String displayName;
/// Latitude in decimal degrees used for chart calculation.
@override final  double latitude;
/// Longitude in decimal degrees used for chart calculation.
@override final  double longitude;
/// IANA timezone derived from coordinates; omitted by older backends.
@override final  String? timezone;
/// Normalized city/town/village name when available.
@override final  String? city;
/// Country name when available.
@override final  String? country;

/// Create a copy of BirthPlaceResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BirthPlaceResponseCopyWith<_BirthPlaceResponse> get copyWith => __$BirthPlaceResponseCopyWithImpl<_BirthPlaceResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BirthPlaceResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BirthPlaceResponse&&(identical(other.placeId, placeId) || other.placeId == placeId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.city, city) || other.city == city)&&(identical(other.country, country) || other.country == country));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,placeId,displayName,latitude,longitude,timezone,city,country);
}

@override
String toString() {
    return 'BirthPlaceResponse(placeId: $placeId, displayName: $displayName, latitude: $latitude, longitude: $longitude, timezone: $timezone, city: $city, country: $country)';
}


}

/// @nodoc
abstract mixin class _$BirthPlaceResponseCopyWith<$Res> implements $BirthPlaceResponseCopyWith<$Res> {
  factory _$BirthPlaceResponseCopyWith(_BirthPlaceResponse value, $Res Function(_BirthPlaceResponse) _then) = __$BirthPlaceResponseCopyWithImpl;
@override @useResult
$Res call({
 int placeId, String displayName, double latitude, double longitude, String? timezone, String? city, String? country
});




}
/// @nodoc
class __$BirthPlaceResponseCopyWithImpl<$Res>
    implements _$BirthPlaceResponseCopyWith<$Res> {
  __$BirthPlaceResponseCopyWithImpl(this._self, this._then);

  final _BirthPlaceResponse _self;
  final $Res Function(_BirthPlaceResponse) _then;

/// Create a copy of BirthPlaceResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? placeId = null,Object? displayName = null,Object? latitude = null,Object? longitude = null,Object? timezone = freezed,Object? city = freezed,Object? country = freezed,}) {
  return _then(_BirthPlaceResponse(
placeId: null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as int,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,timezone: freezed == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,country: freezed == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
