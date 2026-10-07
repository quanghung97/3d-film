// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'muhurta_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MuhurtaResponse {

/// Whether the engine could plan the day at all, under `available`.
 bool get available;/// The day's merged windows under `windows`, in time order.
 List<MuhurtaWindowResponse> get windows;
/// Create a copy of MuhurtaResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MuhurtaResponseCopyWith<MuhurtaResponse> get copyWith => _$MuhurtaResponseCopyWithImpl<MuhurtaResponse>(this as MuhurtaResponse, _$identity);

  /// Serializes this MuhurtaResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MuhurtaResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MuhurtaResponse&&(identical(other.available, _this.available) || other.available == _this.available)&&const DeepCollectionEquality().equals(other.windows, _this.windows));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MuhurtaResponse;
  return Object.hash(runtimeType,_this.available,const DeepCollectionEquality().hash(_this.windows));
}

@override
String toString() {
  final _this = this as MuhurtaResponse;
  return 'MuhurtaResponse(available: ${_this.available}, windows: ${_this.windows})';
}


}

/// @nodoc
abstract mixin class $MuhurtaResponseCopyWith<$Res>  {
  factory $MuhurtaResponseCopyWith(MuhurtaResponse value, $Res Function(MuhurtaResponse) _then) = _$MuhurtaResponseCopyWithImpl;
@useResult
$Res call({
 bool available, List<MuhurtaWindowResponse> windows
});




}
/// @nodoc
class _$MuhurtaResponseCopyWithImpl<$Res>
    implements $MuhurtaResponseCopyWith<$Res> {
  _$MuhurtaResponseCopyWithImpl(this._self, this._then);

  final MuhurtaResponse _self;
  final $Res Function(MuhurtaResponse) _then;

/// Create a copy of MuhurtaResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? available = null,Object? windows = null,}) {
  return _then(MuhurtaResponse(
available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,windows: null == windows ? _self.windows : windows // ignore: cast_nullable_to_non_nullable
as List<MuhurtaWindowResponse>,
  ));
}

}


/// Adds pattern-matching-related methods to [MuhurtaResponse].
extension MuhurtaResponsePatterns on MuhurtaResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MuhurtaResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MuhurtaResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MuhurtaResponse value)  $default,){
final _that = this;
switch (_that) {
case _MuhurtaResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MuhurtaResponse value)?  $default,){
final _that = this;
switch (_that) {
case _MuhurtaResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool available,  List<MuhurtaWindowResponse> windows)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MuhurtaResponse() when $default != null:
return $default(_that.available,_that.windows);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool available,  List<MuhurtaWindowResponse> windows)  $default,) {final _that = this;
switch (_that) {
case _MuhurtaResponse():
return $default(_that.available,_that.windows);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool available,  List<MuhurtaWindowResponse> windows)?  $default,) {final _that = this;
switch (_that) {
case _MuhurtaResponse() when $default != null:
return $default(_that.available,_that.windows);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MuhurtaResponse implements MuhurtaResponse {
  const _MuhurtaResponse({required this.available,  List<MuhurtaWindowResponse> windows = const <MuhurtaWindowResponse>[]}): _windows = windows;
  factory _MuhurtaResponse.fromJson(Map<String, dynamic> json) => _$MuhurtaResponseFromJson(json);

/// Whether the engine could plan the day at all, under `available`.
@override final  bool available;
/// The day's merged windows under `windows`, in time order.
 final  List<MuhurtaWindowResponse> _windows;
/// The day's merged windows under `windows`, in time order.
@override@JsonKey() List<MuhurtaWindowResponse> get windows {
  if (_windows is EqualUnmodifiableListView) return _windows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_windows);
}


/// Create a copy of MuhurtaResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MuhurtaResponseCopyWith<_MuhurtaResponse> get copyWith => __$MuhurtaResponseCopyWithImpl<_MuhurtaResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MuhurtaResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MuhurtaResponse&&(identical(other.available, available) || other.available == available)&&const DeepCollectionEquality().equals(other.windows, _windows));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,available,const DeepCollectionEquality().hash(_windows));
}

@override
String toString() {
    return 'MuhurtaResponse(available: $available, windows: $windows)';
}


}

/// @nodoc
abstract mixin class _$MuhurtaResponseCopyWith<$Res> implements $MuhurtaResponseCopyWith<$Res> {
  factory _$MuhurtaResponseCopyWith(_MuhurtaResponse value, $Res Function(_MuhurtaResponse) _then) = __$MuhurtaResponseCopyWithImpl;
@override @useResult
$Res call({
 bool available, List<MuhurtaWindowResponse> windows
});




}
/// @nodoc
class __$MuhurtaResponseCopyWithImpl<$Res>
    implements _$MuhurtaResponseCopyWith<$Res> {
  __$MuhurtaResponseCopyWithImpl(this._self, this._then);

  final _MuhurtaResponse _self;
  final $Res Function(_MuhurtaResponse) _then;

/// Create a copy of MuhurtaResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? available = null,Object? windows = null,}) {
  return _then(_MuhurtaResponse(
available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,windows: null == windows ? _self._windows : windows // ignore: cast_nullable_to_non_nullable
as List<MuhurtaWindowResponse>,
  ));
}


}


/// @nodoc
mixin _$MuhurtaWindowResponse {

/// Start under `startTime`, as `HH:mm` local to the requested timezone.
 String get startTime;/// End under `endTime`, as `HH:mm` local to the requested timezone.
 String get endTime;/// The window's rating under `quality`; [MuhurtaQuality.unknown] when
/// unrecognised.
@JsonKey(unknownEnumValue: MuhurtaQuality.unknown) MuhurtaQuality get quality;/// Why the window helps, under `supportiveReasons`, in the request's
/// language.
 List<String> get supportiveReasons;/// Why the window warns, under `cautionReasons`.
 List<String> get cautionReasons;/// Named hours the window falls in, under `infoTags`, e.g.
/// `"The Midnight Hour"`.
 List<String> get infoTags;
/// Create a copy of MuhurtaWindowResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MuhurtaWindowResponseCopyWith<MuhurtaWindowResponse> get copyWith => _$MuhurtaWindowResponseCopyWithImpl<MuhurtaWindowResponse>(this as MuhurtaWindowResponse, _$identity);

  /// Serializes this MuhurtaWindowResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MuhurtaWindowResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MuhurtaWindowResponse&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.quality, _this.quality) || other.quality == _this.quality)&&const DeepCollectionEquality().equals(other.supportiveReasons, _this.supportiveReasons)&&const DeepCollectionEquality().equals(other.cautionReasons, _this.cautionReasons)&&const DeepCollectionEquality().equals(other.infoTags, _this.infoTags));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MuhurtaWindowResponse;
  return Object.hash(runtimeType,_this.startTime,_this.endTime,_this.quality,const DeepCollectionEquality().hash(_this.supportiveReasons),const DeepCollectionEquality().hash(_this.cautionReasons),const DeepCollectionEquality().hash(_this.infoTags));
}

@override
String toString() {
  final _this = this as MuhurtaWindowResponse;
  return 'MuhurtaWindowResponse(startTime: ${_this.startTime}, endTime: ${_this.endTime}, quality: ${_this.quality}, supportiveReasons: ${_this.supportiveReasons}, cautionReasons: ${_this.cautionReasons}, infoTags: ${_this.infoTags})';
}


}

/// @nodoc
abstract mixin class $MuhurtaWindowResponseCopyWith<$Res>  {
  factory $MuhurtaWindowResponseCopyWith(MuhurtaWindowResponse value, $Res Function(MuhurtaWindowResponse) _then) = _$MuhurtaWindowResponseCopyWithImpl;
@useResult
$Res call({
 String startTime, String endTime,@JsonKey(unknownEnumValue: MuhurtaQuality.unknown) MuhurtaQuality quality, List<String> supportiveReasons, List<String> cautionReasons, List<String> infoTags
});




}
/// @nodoc
class _$MuhurtaWindowResponseCopyWithImpl<$Res>
    implements $MuhurtaWindowResponseCopyWith<$Res> {
  _$MuhurtaWindowResponseCopyWithImpl(this._self, this._then);

  final MuhurtaWindowResponse _self;
  final $Res Function(MuhurtaWindowResponse) _then;

/// Create a copy of MuhurtaWindowResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? startTime = null,Object? endTime = null,Object? quality = null,Object? supportiveReasons = null,Object? cautionReasons = null,Object? infoTags = null,}) {
  return _then(MuhurtaWindowResponse(
startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,quality: null == quality ? _self.quality : quality // ignore: cast_nullable_to_non_nullable
as MuhurtaQuality,supportiveReasons: null == supportiveReasons ? _self.supportiveReasons : supportiveReasons // ignore: cast_nullable_to_non_nullable
as List<String>,cautionReasons: null == cautionReasons ? _self.cautionReasons : cautionReasons // ignore: cast_nullable_to_non_nullable
as List<String>,infoTags: null == infoTags ? _self.infoTags : infoTags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [MuhurtaWindowResponse].
extension MuhurtaWindowResponsePatterns on MuhurtaWindowResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MuhurtaWindowResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MuhurtaWindowResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MuhurtaWindowResponse value)  $default,){
final _that = this;
switch (_that) {
case _MuhurtaWindowResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MuhurtaWindowResponse value)?  $default,){
final _that = this;
switch (_that) {
case _MuhurtaWindowResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String startTime,  String endTime, @JsonKey(unknownEnumValue: MuhurtaQuality.unknown)  MuhurtaQuality quality,  List<String> supportiveReasons,  List<String> cautionReasons,  List<String> infoTags)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MuhurtaWindowResponse() when $default != null:
return $default(_that.startTime,_that.endTime,_that.quality,_that.supportiveReasons,_that.cautionReasons,_that.infoTags);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String startTime,  String endTime, @JsonKey(unknownEnumValue: MuhurtaQuality.unknown)  MuhurtaQuality quality,  List<String> supportiveReasons,  List<String> cautionReasons,  List<String> infoTags)  $default,) {final _that = this;
switch (_that) {
case _MuhurtaWindowResponse():
return $default(_that.startTime,_that.endTime,_that.quality,_that.supportiveReasons,_that.cautionReasons,_that.infoTags);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String startTime,  String endTime, @JsonKey(unknownEnumValue: MuhurtaQuality.unknown)  MuhurtaQuality quality,  List<String> supportiveReasons,  List<String> cautionReasons,  List<String> infoTags)?  $default,) {final _that = this;
switch (_that) {
case _MuhurtaWindowResponse() when $default != null:
return $default(_that.startTime,_that.endTime,_that.quality,_that.supportiveReasons,_that.cautionReasons,_that.infoTags);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MuhurtaWindowResponse implements MuhurtaWindowResponse {
  const _MuhurtaWindowResponse({required this.startTime, required this.endTime, @JsonKey(unknownEnumValue: MuhurtaQuality.unknown) required this.quality,  List<String> supportiveReasons = const <String>[],  List<String> cautionReasons = const <String>[],  List<String> infoTags = const <String>[]}): _supportiveReasons = supportiveReasons,_cautionReasons = cautionReasons,_infoTags = infoTags;
  factory _MuhurtaWindowResponse.fromJson(Map<String, dynamic> json) => _$MuhurtaWindowResponseFromJson(json);

/// Start under `startTime`, as `HH:mm` local to the requested timezone.
@override final  String startTime;
/// End under `endTime`, as `HH:mm` local to the requested timezone.
@override final  String endTime;
/// The window's rating under `quality`; [MuhurtaQuality.unknown] when
/// unrecognised.
@override@JsonKey(unknownEnumValue: MuhurtaQuality.unknown) final  MuhurtaQuality quality;
/// Why the window helps, under `supportiveReasons`, in the request's
/// language.
 final  List<String> _supportiveReasons;
/// Why the window helps, under `supportiveReasons`, in the request's
/// language.
@override@JsonKey() List<String> get supportiveReasons {
  if (_supportiveReasons is EqualUnmodifiableListView) return _supportiveReasons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_supportiveReasons);
}

/// Why the window warns, under `cautionReasons`.
 final  List<String> _cautionReasons;
/// Why the window warns, under `cautionReasons`.
@override@JsonKey() List<String> get cautionReasons {
  if (_cautionReasons is EqualUnmodifiableListView) return _cautionReasons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cautionReasons);
}

/// Named hours the window falls in, under `infoTags`, e.g.
/// `"The Midnight Hour"`.
 final  List<String> _infoTags;
/// Named hours the window falls in, under `infoTags`, e.g.
/// `"The Midnight Hour"`.
@override@JsonKey() List<String> get infoTags {
  if (_infoTags is EqualUnmodifiableListView) return _infoTags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_infoTags);
}


/// Create a copy of MuhurtaWindowResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MuhurtaWindowResponseCopyWith<_MuhurtaWindowResponse> get copyWith => __$MuhurtaWindowResponseCopyWithImpl<_MuhurtaWindowResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MuhurtaWindowResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MuhurtaWindowResponse&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.quality, quality) || other.quality == quality)&&const DeepCollectionEquality().equals(other.supportiveReasons, _supportiveReasons)&&const DeepCollectionEquality().equals(other.cautionReasons, _cautionReasons)&&const DeepCollectionEquality().equals(other.infoTags, _infoTags));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,startTime,endTime,quality,const DeepCollectionEquality().hash(_supportiveReasons),const DeepCollectionEquality().hash(_cautionReasons),const DeepCollectionEquality().hash(_infoTags));
}

@override
String toString() {
    return 'MuhurtaWindowResponse(startTime: $startTime, endTime: $endTime, quality: $quality, supportiveReasons: $supportiveReasons, cautionReasons: $cautionReasons, infoTags: $infoTags)';
}


}

/// @nodoc
abstract mixin class _$MuhurtaWindowResponseCopyWith<$Res> implements $MuhurtaWindowResponseCopyWith<$Res> {
  factory _$MuhurtaWindowResponseCopyWith(_MuhurtaWindowResponse value, $Res Function(_MuhurtaWindowResponse) _then) = __$MuhurtaWindowResponseCopyWithImpl;
@override @useResult
$Res call({
 String startTime, String endTime,@JsonKey(unknownEnumValue: MuhurtaQuality.unknown) MuhurtaQuality quality, List<String> supportiveReasons, List<String> cautionReasons, List<String> infoTags
});




}
/// @nodoc
class __$MuhurtaWindowResponseCopyWithImpl<$Res>
    implements _$MuhurtaWindowResponseCopyWith<$Res> {
  __$MuhurtaWindowResponseCopyWithImpl(this._self, this._then);

  final _MuhurtaWindowResponse _self;
  final $Res Function(_MuhurtaWindowResponse) _then;

/// Create a copy of MuhurtaWindowResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? startTime = null,Object? endTime = null,Object? quality = null,Object? supportiveReasons = null,Object? cautionReasons = null,Object? infoTags = null,}) {
  return _then(_MuhurtaWindowResponse(
startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as String,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as String,quality: null == quality ? _self.quality : quality // ignore: cast_nullable_to_non_nullable
as MuhurtaQuality,supportiveReasons: null == supportiveReasons ? _self._supportiveReasons : supportiveReasons // ignore: cast_nullable_to_non_nullable
as List<String>,cautionReasons: null == cautionReasons ? _self._cautionReasons : cautionReasons // ignore: cast_nullable_to_non_nullable
as List<String>,infoTags: null == infoTags ? _self._infoTags : infoTags // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
