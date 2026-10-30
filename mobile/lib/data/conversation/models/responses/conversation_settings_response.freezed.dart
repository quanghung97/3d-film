// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_settings_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ConversationSettingsResponse {

/// Server-owned conversation mode; unknown values fail fast.
 AstrologyMode get mode;/// Server-owned assistant persona identifier; unknown values fail fast.
 ConversationPersona get personaId;/// Language selected for the first turn; unsupported values fail fast.
 ConversationLanguage get language;/// Optional first-turn latitude.
 double? get currentLatitude;/// Optional first-turn longitude.
 double? get currentLongitude;
/// Create a copy of ConversationSettingsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationSettingsResponseCopyWith<ConversationSettingsResponse> get copyWith => _$ConversationSettingsResponseCopyWithImpl<ConversationSettingsResponse>(this as ConversationSettingsResponse, _$identity);

  /// Serializes this ConversationSettingsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ConversationSettingsResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationSettingsResponse&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.personaId, _this.personaId) || other.personaId == _this.personaId)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.currentLatitude, _this.currentLatitude) || other.currentLatitude == _this.currentLatitude)&&(identical(other.currentLongitude, _this.currentLongitude) || other.currentLongitude == _this.currentLongitude));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ConversationSettingsResponse;
  return Object.hash(runtimeType,_this.mode,_this.personaId,_this.language,_this.currentLatitude,_this.currentLongitude);
}

@override
String toString() {
  final _this = this as ConversationSettingsResponse;
  return 'ConversationSettingsResponse(mode: ${_this.mode}, personaId: ${_this.personaId}, language: ${_this.language}, currentLatitude: ${_this.currentLatitude}, currentLongitude: ${_this.currentLongitude})';
}


}

/// @nodoc
abstract mixin class $ConversationSettingsResponseCopyWith<$Res>  {
  factory $ConversationSettingsResponseCopyWith(ConversationSettingsResponse value, $Res Function(ConversationSettingsResponse) _then) = _$ConversationSettingsResponseCopyWithImpl;
@useResult
$Res call({
 AstrologyMode mode, ConversationPersona personaId, ConversationLanguage language, double? currentLatitude, double? currentLongitude
});




}
/// @nodoc
class _$ConversationSettingsResponseCopyWithImpl<$Res>
    implements $ConversationSettingsResponseCopyWith<$Res> {
  _$ConversationSettingsResponseCopyWithImpl(this._self, this._then);

  final ConversationSettingsResponse _self;
  final $Res Function(ConversationSettingsResponse) _then;

/// Create a copy of ConversationSettingsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? personaId = null,Object? language = null,Object? currentLatitude = freezed,Object? currentLongitude = freezed,}) {
  return _then(ConversationSettingsResponse(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,personaId: null == personaId ? _self.personaId : personaId // ignore: cast_nullable_to_non_nullable
as ConversationPersona,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as ConversationLanguage,currentLatitude: freezed == currentLatitude ? _self.currentLatitude : currentLatitude // ignore: cast_nullable_to_non_nullable
as double?,currentLongitude: freezed == currentLongitude ? _self.currentLongitude : currentLongitude // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [ConversationSettingsResponse].
extension ConversationSettingsResponsePatterns on ConversationSettingsResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationSettingsResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationSettingsResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationSettingsResponse value)  $default,){
final _that = this;
switch (_that) {
case _ConversationSettingsResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationSettingsResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationSettingsResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AstrologyMode mode,  ConversationPersona personaId,  ConversationLanguage language,  double? currentLatitude,  double? currentLongitude)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationSettingsResponse() when $default != null:
return $default(_that.mode,_that.personaId,_that.language,_that.currentLatitude,_that.currentLongitude);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AstrologyMode mode,  ConversationPersona personaId,  ConversationLanguage language,  double? currentLatitude,  double? currentLongitude)  $default,) {final _that = this;
switch (_that) {
case _ConversationSettingsResponse():
return $default(_that.mode,_that.personaId,_that.language,_that.currentLatitude,_that.currentLongitude);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AstrologyMode mode,  ConversationPersona personaId,  ConversationLanguage language,  double? currentLatitude,  double? currentLongitude)?  $default,) {final _that = this;
switch (_that) {
case _ConversationSettingsResponse() when $default != null:
return $default(_that.mode,_that.personaId,_that.language,_that.currentLatitude,_that.currentLongitude);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ConversationSettingsResponse implements ConversationSettingsResponse {
  const _ConversationSettingsResponse({required this.mode, required this.personaId, required this.language, this.currentLatitude, this.currentLongitude});
  factory _ConversationSettingsResponse.fromJson(Map<String, dynamic> json) => _$ConversationSettingsResponseFromJson(json);

/// Server-owned conversation mode; unknown values fail fast.
@override final  AstrologyMode mode;
/// Server-owned assistant persona identifier; unknown values fail fast.
@override final  ConversationPersona personaId;
/// Language selected for the first turn; unsupported values fail fast.
@override final  ConversationLanguage language;
/// Optional first-turn latitude.
@override final  double? currentLatitude;
/// Optional first-turn longitude.
@override final  double? currentLongitude;

/// Create a copy of ConversationSettingsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationSettingsResponseCopyWith<_ConversationSettingsResponse> get copyWith => __$ConversationSettingsResponseCopyWithImpl<_ConversationSettingsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConversationSettingsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationSettingsResponse&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.personaId, personaId) || other.personaId == personaId)&&(identical(other.language, language) || other.language == language)&&(identical(other.currentLatitude, currentLatitude) || other.currentLatitude == currentLatitude)&&(identical(other.currentLongitude, currentLongitude) || other.currentLongitude == currentLongitude));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mode,personaId,language,currentLatitude,currentLongitude);
}

@override
String toString() {
    return 'ConversationSettingsResponse(mode: $mode, personaId: $personaId, language: $language, currentLatitude: $currentLatitude, currentLongitude: $currentLongitude)';
}


}

/// @nodoc
abstract mixin class _$ConversationSettingsResponseCopyWith<$Res> implements $ConversationSettingsResponseCopyWith<$Res> {
  factory _$ConversationSettingsResponseCopyWith(_ConversationSettingsResponse value, $Res Function(_ConversationSettingsResponse) _then) = __$ConversationSettingsResponseCopyWithImpl;
@override @useResult
$Res call({
 AstrologyMode mode, ConversationPersona personaId, ConversationLanguage language, double? currentLatitude, double? currentLongitude
});




}
/// @nodoc
class __$ConversationSettingsResponseCopyWithImpl<$Res>
    implements _$ConversationSettingsResponseCopyWith<$Res> {
  __$ConversationSettingsResponseCopyWithImpl(this._self, this._then);

  final _ConversationSettingsResponse _self;
  final $Res Function(_ConversationSettingsResponse) _then;

/// Create a copy of ConversationSettingsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? personaId = null,Object? language = null,Object? currentLatitude = freezed,Object? currentLongitude = freezed,}) {
  return _then(_ConversationSettingsResponse(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,personaId: null == personaId ? _self.personaId : personaId // ignore: cast_nullable_to_non_nullable
as ConversationPersona,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as ConversationLanguage,currentLatitude: freezed == currentLatitude ? _self.currentLatitude : currentLatitude // ignore: cast_nullable_to_non_nullable
as double?,currentLongitude: freezed == currentLongitude ? _self.currentLongitude : currentLongitude // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
