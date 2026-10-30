// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_synastry_turn_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateSynastryTurnRequest {

/// Identifier of a partner profile owned by the current user.
 String get profileId;/// Love, friendship or partnership; never conflated with astrology mode.
 SynastryRelationshipIntent get relationshipIntent;/// Saved user voice sent under `readingVoice` for narrative generation.
 ReadingVoiceEnum get readingVoice;/// Explicit engine system; the server defaults to western if omitted.
 AstrologyMode get astrologyMode;/// Turn-level `1y`, `3y` or `7y`; the engine interprets actual dates.
 SynastryWindowPreset get dashaWindowPreset;/// Current app content locale (`en` or `vi`), overriding a stale JWT locale.
/// Omitted only by legacy callers that use the backend's saved preference.
@JsonKey(includeIfNull: false) String? get language;
/// Create a copy of CreateSynastryTurnRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateSynastryTurnRequestCopyWith<CreateSynastryTurnRequest> get copyWith => _$CreateSynastryTurnRequestCopyWithImpl<CreateSynastryTurnRequest>(this as CreateSynastryTurnRequest, _$identity);

  /// Serializes this CreateSynastryTurnRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CreateSynastryTurnRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateSynastryTurnRequest&&(identical(other.profileId, _this.profileId) || other.profileId == _this.profileId)&&(identical(other.relationshipIntent, _this.relationshipIntent) || other.relationshipIntent == _this.relationshipIntent)&&(identical(other.readingVoice, _this.readingVoice) || other.readingVoice == _this.readingVoice)&&(identical(other.astrologyMode, _this.astrologyMode) || other.astrologyMode == _this.astrologyMode)&&(identical(other.dashaWindowPreset, _this.dashaWindowPreset) || other.dashaWindowPreset == _this.dashaWindowPreset)&&(identical(other.language, _this.language) || other.language == _this.language));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CreateSynastryTurnRequest;
  return Object.hash(runtimeType,_this.profileId,_this.relationshipIntent,_this.readingVoice,_this.astrologyMode,_this.dashaWindowPreset,_this.language);
}

@override
String toString() {
  final _this = this as CreateSynastryTurnRequest;
  return 'CreateSynastryTurnRequest(profileId: ${_this.profileId}, relationshipIntent: ${_this.relationshipIntent}, readingVoice: ${_this.readingVoice}, astrologyMode: ${_this.astrologyMode}, dashaWindowPreset: ${_this.dashaWindowPreset}, language: ${_this.language})';
}


}

/// @nodoc
abstract mixin class $CreateSynastryTurnRequestCopyWith<$Res>  {
  factory $CreateSynastryTurnRequestCopyWith(CreateSynastryTurnRequest value, $Res Function(CreateSynastryTurnRequest) _then) = _$CreateSynastryTurnRequestCopyWithImpl;
@useResult
$Res call({
 String profileId, SynastryRelationshipIntent relationshipIntent, ReadingVoiceEnum readingVoice, AstrologyMode astrologyMode, SynastryWindowPreset dashaWindowPreset,@JsonKey(includeIfNull: false) String? language
});




}
/// @nodoc
class _$CreateSynastryTurnRequestCopyWithImpl<$Res>
    implements $CreateSynastryTurnRequestCopyWith<$Res> {
  _$CreateSynastryTurnRequestCopyWithImpl(this._self, this._then);

  final CreateSynastryTurnRequest _self;
  final $Res Function(CreateSynastryTurnRequest) _then;

/// Create a copy of CreateSynastryTurnRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? profileId = null,Object? relationshipIntent = null,Object? readingVoice = null,Object? astrologyMode = null,Object? dashaWindowPreset = null,Object? language = freezed,}) {
  return _then(CreateSynastryTurnRequest(
profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,relationshipIntent: null == relationshipIntent ? _self.relationshipIntent : relationshipIntent // ignore: cast_nullable_to_non_nullable
as SynastryRelationshipIntent,readingVoice: null == readingVoice ? _self.readingVoice : readingVoice // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum,astrologyMode: null == astrologyMode ? _self.astrologyMode : astrologyMode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,dashaWindowPreset: null == dashaWindowPreset ? _self.dashaWindowPreset : dashaWindowPreset // ignore: cast_nullable_to_non_nullable
as SynastryWindowPreset,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateSynastryTurnRequest].
extension CreateSynastryTurnRequestPatterns on CreateSynastryTurnRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateSynastryTurnRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateSynastryTurnRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateSynastryTurnRequest value)  $default,){
final _that = this;
switch (_that) {
case _CreateSynastryTurnRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateSynastryTurnRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CreateSynastryTurnRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String profileId,  SynastryRelationshipIntent relationshipIntent,  ReadingVoiceEnum readingVoice,  AstrologyMode astrologyMode,  SynastryWindowPreset dashaWindowPreset, @JsonKey(includeIfNull: false)  String? language)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateSynastryTurnRequest() when $default != null:
return $default(_that.profileId,_that.relationshipIntent,_that.readingVoice,_that.astrologyMode,_that.dashaWindowPreset,_that.language);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String profileId,  SynastryRelationshipIntent relationshipIntent,  ReadingVoiceEnum readingVoice,  AstrologyMode astrologyMode,  SynastryWindowPreset dashaWindowPreset, @JsonKey(includeIfNull: false)  String? language)  $default,) {final _that = this;
switch (_that) {
case _CreateSynastryTurnRequest():
return $default(_that.profileId,_that.relationshipIntent,_that.readingVoice,_that.astrologyMode,_that.dashaWindowPreset,_that.language);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String profileId,  SynastryRelationshipIntent relationshipIntent,  ReadingVoiceEnum readingVoice,  AstrologyMode astrologyMode,  SynastryWindowPreset dashaWindowPreset, @JsonKey(includeIfNull: false)  String? language)?  $default,) {final _that = this;
switch (_that) {
case _CreateSynastryTurnRequest() when $default != null:
return $default(_that.profileId,_that.relationshipIntent,_that.readingVoice,_that.astrologyMode,_that.dashaWindowPreset,_that.language);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateSynastryTurnRequest implements CreateSynastryTurnRequest {
  const _CreateSynastryTurnRequest({required this.profileId, required this.relationshipIntent, required this.readingVoice, required this.astrologyMode, required this.dashaWindowPreset, @JsonKey(includeIfNull: false) this.language});
  factory _CreateSynastryTurnRequest.fromJson(Map<String, dynamic> json) => _$CreateSynastryTurnRequestFromJson(json);

/// Identifier of a partner profile owned by the current user.
@override final  String profileId;
/// Love, friendship or partnership; never conflated with astrology mode.
@override final  SynastryRelationshipIntent relationshipIntent;
/// Saved user voice sent under `readingVoice` for narrative generation.
@override final  ReadingVoiceEnum readingVoice;
/// Explicit engine system; the server defaults to western if omitted.
@override final  AstrologyMode astrologyMode;
/// Turn-level `1y`, `3y` or `7y`; the engine interprets actual dates.
@override final  SynastryWindowPreset dashaWindowPreset;
/// Current app content locale (`en` or `vi`), overriding a stale JWT locale.
/// Omitted only by legacy callers that use the backend's saved preference.
@override@JsonKey(includeIfNull: false) final  String? language;

/// Create a copy of CreateSynastryTurnRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateSynastryTurnRequestCopyWith<_CreateSynastryTurnRequest> get copyWith => __$CreateSynastryTurnRequestCopyWithImpl<_CreateSynastryTurnRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateSynastryTurnRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateSynastryTurnRequest&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.relationshipIntent, relationshipIntent) || other.relationshipIntent == relationshipIntent)&&(identical(other.readingVoice, readingVoice) || other.readingVoice == readingVoice)&&(identical(other.astrologyMode, astrologyMode) || other.astrologyMode == astrologyMode)&&(identical(other.dashaWindowPreset, dashaWindowPreset) || other.dashaWindowPreset == dashaWindowPreset)&&(identical(other.language, language) || other.language == language));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,profileId,relationshipIntent,readingVoice,astrologyMode,dashaWindowPreset,language);
}

@override
String toString() {
    return 'CreateSynastryTurnRequest(profileId: $profileId, relationshipIntent: $relationshipIntent, readingVoice: $readingVoice, astrologyMode: $astrologyMode, dashaWindowPreset: $dashaWindowPreset, language: $language)';
}


}

/// @nodoc
abstract mixin class _$CreateSynastryTurnRequestCopyWith<$Res> implements $CreateSynastryTurnRequestCopyWith<$Res> {
  factory _$CreateSynastryTurnRequestCopyWith(_CreateSynastryTurnRequest value, $Res Function(_CreateSynastryTurnRequest) _then) = __$CreateSynastryTurnRequestCopyWithImpl;
@override @useResult
$Res call({
 String profileId, SynastryRelationshipIntent relationshipIntent, ReadingVoiceEnum readingVoice, AstrologyMode astrologyMode, SynastryWindowPreset dashaWindowPreset,@JsonKey(includeIfNull: false) String? language
});




}
/// @nodoc
class __$CreateSynastryTurnRequestCopyWithImpl<$Res>
    implements _$CreateSynastryTurnRequestCopyWith<$Res> {
  __$CreateSynastryTurnRequestCopyWithImpl(this._self, this._then);

  final _CreateSynastryTurnRequest _self;
  final $Res Function(_CreateSynastryTurnRequest) _then;

/// Create a copy of CreateSynastryTurnRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? profileId = null,Object? relationshipIntent = null,Object? readingVoice = null,Object? astrologyMode = null,Object? dashaWindowPreset = null,Object? language = freezed,}) {
  return _then(_CreateSynastryTurnRequest(
profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,relationshipIntent: null == relationshipIntent ? _self.relationshipIntent : relationshipIntent // ignore: cast_nullable_to_non_nullable
as SynastryRelationshipIntent,readingVoice: null == readingVoice ? _self.readingVoice : readingVoice // ignore: cast_nullable_to_non_nullable
as ReadingVoiceEnum,astrologyMode: null == astrologyMode ? _self.astrologyMode : astrologyMode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,dashaWindowPreset: null == dashaWindowPreset ? _self.dashaWindowPreset : dashaWindowPreset // ignore: cast_nullable_to_non_nullable
as SynastryWindowPreset,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
