// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nominatim_place_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NominatimPlaceResponse {

/// Stable OSM identifier for the matching place.
@JsonKey(name: 'place_id') int get placeId;/// Human-readable localized place label.
@JsonKey(name: 'display_name') String get displayName;/// Latitude represented as a decimal string by Nominatim.
 String get lat;/// Longitude represented as a decimal string by Nominatim.
 String get lon;/// Address hierarchy returned when `addressdetails=1` is requested.
 Map<String, dynamic> get address;
/// Create a copy of NominatimPlaceResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NominatimPlaceResponseCopyWith<NominatimPlaceResponse> get copyWith => _$NominatimPlaceResponseCopyWithImpl<NominatimPlaceResponse>(this as NominatimPlaceResponse, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NominatimPlaceResponse&&(identical(other.placeId, placeId) || other.placeId == placeId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lon, lon) || other.lon == lon)&&const DeepCollectionEquality().equals(other.address, address));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,placeId,displayName,lat,lon,const DeepCollectionEquality().hash(address));

@override
String toString() {
  return 'NominatimPlaceResponse(placeId: $placeId, displayName: $displayName, lat: $lat, lon: $lon, address: $address)';
}


}

/// @nodoc
abstract mixin class $NominatimPlaceResponseCopyWith<$Res>  {
  factory $NominatimPlaceResponseCopyWith(NominatimPlaceResponse value, $Res Function(NominatimPlaceResponse) _then) = _$NominatimPlaceResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'place_id') int placeId,@JsonKey(name: 'display_name') String displayName, String lat, String lon, Map<String, dynamic> address
});




}
/// @nodoc
class _$NominatimPlaceResponseCopyWithImpl<$Res>
    implements $NominatimPlaceResponseCopyWith<$Res> {
  _$NominatimPlaceResponseCopyWithImpl(this._self, this._then);

  final NominatimPlaceResponse _self;
  final $Res Function(NominatimPlaceResponse) _then;

/// Create a copy of NominatimPlaceResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? placeId = null,Object? displayName = null,Object? lat = null,Object? lon = null,Object? address = null,}) {
  return _then(_self.copyWith(
placeId: null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as int,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as String,lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

}


/// Adds pattern-matching-related methods to [NominatimPlaceResponse].
extension NominatimPlaceResponsePatterns on NominatimPlaceResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NominatimPlaceResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NominatimPlaceResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NominatimPlaceResponse value)  $default,){
final _that = this;
switch (_that) {
case _NominatimPlaceResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NominatimPlaceResponse value)?  $default,){
final _that = this;
switch (_that) {
case _NominatimPlaceResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'place_id')  int placeId, @JsonKey(name: 'display_name')  String displayName,  String lat,  String lon,  Map<String, dynamic> address)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NominatimPlaceResponse() when $default != null:
return $default(_that.placeId,_that.displayName,_that.lat,_that.lon,_that.address);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'place_id')  int placeId, @JsonKey(name: 'display_name')  String displayName,  String lat,  String lon,  Map<String, dynamic> address)  $default,) {final _that = this;
switch (_that) {
case _NominatimPlaceResponse():
return $default(_that.placeId,_that.displayName,_that.lat,_that.lon,_that.address);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'place_id')  int placeId, @JsonKey(name: 'display_name')  String displayName,  String lat,  String lon,  Map<String, dynamic> address)?  $default,) {final _that = this;
switch (_that) {
case _NominatimPlaceResponse() when $default != null:
return $default(_that.placeId,_that.displayName,_that.lat,_that.lon,_that.address);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _NominatimPlaceResponse implements NominatimPlaceResponse {
  const _NominatimPlaceResponse({@JsonKey(name: 'place_id') required this.placeId, @JsonKey(name: 'display_name') required this.displayName, required this.lat, required this.lon, final  Map<String, dynamic> address = const <String, dynamic>{}}): _address = address;
  factory _NominatimPlaceResponse.fromJson(Map<String, dynamic> json) => _$NominatimPlaceResponseFromJson(json);

/// Stable OSM identifier for the matching place.
@override@JsonKey(name: 'place_id') final  int placeId;
/// Human-readable localized place label.
@override@JsonKey(name: 'display_name') final  String displayName;
/// Latitude represented as a decimal string by Nominatim.
@override final  String lat;
/// Longitude represented as a decimal string by Nominatim.
@override final  String lon;
/// Address hierarchy returned when `addressdetails=1` is requested.
 final  Map<String, dynamic> _address;
/// Address hierarchy returned when `addressdetails=1` is requested.
@override@JsonKey() Map<String, dynamic> get address {
  if (_address is EqualUnmodifiableMapView) return _address;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_address);
}


/// Create a copy of NominatimPlaceResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NominatimPlaceResponseCopyWith<_NominatimPlaceResponse> get copyWith => __$NominatimPlaceResponseCopyWithImpl<_NominatimPlaceResponse>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NominatimPlaceResponse&&(identical(other.placeId, placeId) || other.placeId == placeId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lon, lon) || other.lon == lon)&&const DeepCollectionEquality().equals(other._address, _address));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,placeId,displayName,lat,lon,const DeepCollectionEquality().hash(_address));

@override
String toString() {
  return 'NominatimPlaceResponse(placeId: $placeId, displayName: $displayName, lat: $lat, lon: $lon, address: $address)';
}


}

/// @nodoc
abstract mixin class _$NominatimPlaceResponseCopyWith<$Res> implements $NominatimPlaceResponseCopyWith<$Res> {
  factory _$NominatimPlaceResponseCopyWith(_NominatimPlaceResponse value, $Res Function(_NominatimPlaceResponse) _then) = __$NominatimPlaceResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'place_id') int placeId,@JsonKey(name: 'display_name') String displayName, String lat, String lon, Map<String, dynamic> address
});




}
/// @nodoc
class __$NominatimPlaceResponseCopyWithImpl<$Res>
    implements _$NominatimPlaceResponseCopyWith<$Res> {
  __$NominatimPlaceResponseCopyWithImpl(this._self, this._then);

  final _NominatimPlaceResponse _self;
  final $Res Function(_NominatimPlaceResponse) _then;

/// Create a copy of NominatimPlaceResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? placeId = null,Object? displayName = null,Object? lat = null,Object? lon = null,Object? address = null,}) {
  return _then(_NominatimPlaceResponse(
placeId: null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as int,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as String,lon: null == lon ? _self.lon : lon // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self._address : address // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}


}

// dart format on
