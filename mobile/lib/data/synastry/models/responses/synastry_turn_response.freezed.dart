// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'synastry_turn_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SynastryTurnResponse {

/// Stable identifier of this generated reading.
 String get id;/// Id of the partner profile paired with the caller's chart.
 String get profileId;/// Love, friendship or partnership; unknown values fail fast.
 SynastryRelationshipIntent get relationshipIntent;/// Western/Vedic calculation chosen for this turn; unknown values fail.
 AstrologyMode get astrologyMode;/// Chosen 1y/3y/7y timeline window; unknown values fail fast.
 SynastryWindowPreset get dashaWindowPreset;/// Pending, sealed, opened, locked or failed persisted lifecycle; unknown
/// state-machine values fail fast.
 SynastryTurnStatus get status;/// Server creation timestamp in ISO-8601.
 DateTime get createdAt;/// Current access projection: absent until answered. Unknown non-null
/// access values fail closed rather than revealing protected content.
 SynastryContentAccess? get contentAccess;/// Completed generation milestone (0, 45, 90 or 100); absent on older servers.
 int get progressPercent;/// Narrative: absent until opened.
 String? get resultText;/// Full score and chart facts: omitted until the letter is opened.
 SynastryResultResponse? get result;/// Timeline: omitted until the letter is opened.
 SynastryDashaTimelineResponse? get dashaTimeline;/// Time the narrative completed, if available.
 DateTime? get answeredAt;/// First envelope-open timestamp, if opened.
 DateTime? get envelopeOpenedAt;
/// Create a copy of SynastryTurnResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryTurnResponseCopyWith<SynastryTurnResponse> get copyWith => _$SynastryTurnResponseCopyWithImpl<SynastryTurnResponse>(this as SynastryTurnResponse, _$identity);

  /// Serializes this SynastryTurnResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SynastryTurnResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryTurnResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.profileId, _this.profileId) || other.profileId == _this.profileId)&&(identical(other.relationshipIntent, _this.relationshipIntent) || other.relationshipIntent == _this.relationshipIntent)&&(identical(other.astrologyMode, _this.astrologyMode) || other.astrologyMode == _this.astrologyMode)&&(identical(other.dashaWindowPreset, _this.dashaWindowPreset) || other.dashaWindowPreset == _this.dashaWindowPreset)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.contentAccess, _this.contentAccess) || other.contentAccess == _this.contentAccess)&&(identical(other.progressPercent, _this.progressPercent) || other.progressPercent == _this.progressPercent)&&(identical(other.resultText, _this.resultText) || other.resultText == _this.resultText)&&(identical(other.result, _this.result) || other.result == _this.result)&&(identical(other.dashaTimeline, _this.dashaTimeline) || other.dashaTimeline == _this.dashaTimeline)&&(identical(other.answeredAt, _this.answeredAt) || other.answeredAt == _this.answeredAt)&&(identical(other.envelopeOpenedAt, _this.envelopeOpenedAt) || other.envelopeOpenedAt == _this.envelopeOpenedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SynastryTurnResponse;
  return Object.hash(runtimeType,_this.id,_this.profileId,_this.relationshipIntent,_this.astrologyMode,_this.dashaWindowPreset,_this.status,_this.createdAt,_this.contentAccess,_this.progressPercent,_this.resultText,_this.result,_this.dashaTimeline,_this.answeredAt,_this.envelopeOpenedAt);
}

@override
String toString() {
  final _this = this as SynastryTurnResponse;
  return 'SynastryTurnResponse(id: ${_this.id}, profileId: ${_this.profileId}, relationshipIntent: ${_this.relationshipIntent}, astrologyMode: ${_this.astrologyMode}, dashaWindowPreset: ${_this.dashaWindowPreset}, status: ${_this.status}, createdAt: ${_this.createdAt}, contentAccess: ${_this.contentAccess}, progressPercent: ${_this.progressPercent}, resultText: ${_this.resultText}, result: ${_this.result}, dashaTimeline: ${_this.dashaTimeline}, answeredAt: ${_this.answeredAt}, envelopeOpenedAt: ${_this.envelopeOpenedAt})';
}


}

/// @nodoc
abstract mixin class $SynastryTurnResponseCopyWith<$Res>  {
  factory $SynastryTurnResponseCopyWith(SynastryTurnResponse value, $Res Function(SynastryTurnResponse) _then) = _$SynastryTurnResponseCopyWithImpl;
@useResult
$Res call({
 String id, String profileId, SynastryRelationshipIntent relationshipIntent, AstrologyMode astrologyMode, SynastryWindowPreset dashaWindowPreset, SynastryTurnStatus status, DateTime createdAt, SynastryContentAccess? contentAccess, int progressPercent, String? resultText, SynastryResultResponse? result, SynastryDashaTimelineResponse? dashaTimeline, DateTime? answeredAt, DateTime? envelopeOpenedAt
});


$SynastryResultResponseCopyWith<$Res>? get result;$SynastryDashaTimelineResponseCopyWith<$Res>? get dashaTimeline;

}
/// @nodoc
class _$SynastryTurnResponseCopyWithImpl<$Res>
    implements $SynastryTurnResponseCopyWith<$Res> {
  _$SynastryTurnResponseCopyWithImpl(this._self, this._then);

  final SynastryTurnResponse _self;
  final $Res Function(SynastryTurnResponse) _then;

/// Create a copy of SynastryTurnResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? profileId = null,Object? relationshipIntent = null,Object? astrologyMode = null,Object? dashaWindowPreset = null,Object? status = null,Object? createdAt = null,Object? contentAccess = freezed,Object? progressPercent = null,Object? resultText = freezed,Object? result = freezed,Object? dashaTimeline = freezed,Object? answeredAt = freezed,Object? envelopeOpenedAt = freezed,}) {
  return _then(SynastryTurnResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,relationshipIntent: null == relationshipIntent ? _self.relationshipIntent : relationshipIntent // ignore: cast_nullable_to_non_nullable
as SynastryRelationshipIntent,astrologyMode: null == astrologyMode ? _self.astrologyMode : astrologyMode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,dashaWindowPreset: null == dashaWindowPreset ? _self.dashaWindowPreset : dashaWindowPreset // ignore: cast_nullable_to_non_nullable
as SynastryWindowPreset,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SynastryTurnStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,contentAccess: freezed == contentAccess ? _self.contentAccess : contentAccess // ignore: cast_nullable_to_non_nullable
as SynastryContentAccess?,progressPercent: null == progressPercent ? _self.progressPercent : progressPercent // ignore: cast_nullable_to_non_nullable
as int,resultText: freezed == resultText ? _self.resultText : resultText // ignore: cast_nullable_to_non_nullable
as String?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as SynastryResultResponse?,dashaTimeline: freezed == dashaTimeline ? _self.dashaTimeline : dashaTimeline // ignore: cast_nullable_to_non_nullable
as SynastryDashaTimelineResponse?,answeredAt: freezed == answeredAt ? _self.answeredAt : answeredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,envelopeOpenedAt: freezed == envelopeOpenedAt ? _self.envelopeOpenedAt : envelopeOpenedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of SynastryTurnResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SynastryResultResponseCopyWith<$Res>? get result {
    if (_self.result == null) {
    return null;
  }

  return $SynastryResultResponseCopyWith<$Res>(_self.result!, (value) {
    return _then(_self.copyWith(result: value));
  });
}/// Create a copy of SynastryTurnResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SynastryDashaTimelineResponseCopyWith<$Res>? get dashaTimeline {
    if (_self.dashaTimeline == null) {
    return null;
  }

  return $SynastryDashaTimelineResponseCopyWith<$Res>(_self.dashaTimeline!, (value) {
    return _then(_self.copyWith(dashaTimeline: value));
  });
}
}


/// Adds pattern-matching-related methods to [SynastryTurnResponse].
extension SynastryTurnResponsePatterns on SynastryTurnResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryTurnResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryTurnResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryTurnResponse value)  $default,){
final _that = this;
switch (_that) {
case _SynastryTurnResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryTurnResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryTurnResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String profileId,  SynastryRelationshipIntent relationshipIntent,  AstrologyMode astrologyMode,  SynastryWindowPreset dashaWindowPreset,  SynastryTurnStatus status,  DateTime createdAt,  SynastryContentAccess? contentAccess,  int progressPercent,  String? resultText,  SynastryResultResponse? result,  SynastryDashaTimelineResponse? dashaTimeline,  DateTime? answeredAt,  DateTime? envelopeOpenedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryTurnResponse() when $default != null:
return $default(_that.id,_that.profileId,_that.relationshipIntent,_that.astrologyMode,_that.dashaWindowPreset,_that.status,_that.createdAt,_that.contentAccess,_that.progressPercent,_that.resultText,_that.result,_that.dashaTimeline,_that.answeredAt,_that.envelopeOpenedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String profileId,  SynastryRelationshipIntent relationshipIntent,  AstrologyMode astrologyMode,  SynastryWindowPreset dashaWindowPreset,  SynastryTurnStatus status,  DateTime createdAt,  SynastryContentAccess? contentAccess,  int progressPercent,  String? resultText,  SynastryResultResponse? result,  SynastryDashaTimelineResponse? dashaTimeline,  DateTime? answeredAt,  DateTime? envelopeOpenedAt)  $default,) {final _that = this;
switch (_that) {
case _SynastryTurnResponse():
return $default(_that.id,_that.profileId,_that.relationshipIntent,_that.astrologyMode,_that.dashaWindowPreset,_that.status,_that.createdAt,_that.contentAccess,_that.progressPercent,_that.resultText,_that.result,_that.dashaTimeline,_that.answeredAt,_that.envelopeOpenedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String profileId,  SynastryRelationshipIntent relationshipIntent,  AstrologyMode astrologyMode,  SynastryWindowPreset dashaWindowPreset,  SynastryTurnStatus status,  DateTime createdAt,  SynastryContentAccess? contentAccess,  int progressPercent,  String? resultText,  SynastryResultResponse? result,  SynastryDashaTimelineResponse? dashaTimeline,  DateTime? answeredAt,  DateTime? envelopeOpenedAt)?  $default,) {final _that = this;
switch (_that) {
case _SynastryTurnResponse() when $default != null:
return $default(_that.id,_that.profileId,_that.relationshipIntent,_that.astrologyMode,_that.dashaWindowPreset,_that.status,_that.createdAt,_that.contentAccess,_that.progressPercent,_that.resultText,_that.result,_that.dashaTimeline,_that.answeredAt,_that.envelopeOpenedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SynastryTurnResponse implements SynastryTurnResponse {
  const _SynastryTurnResponse({required this.id, required this.profileId, required this.relationshipIntent, required this.astrologyMode, required this.dashaWindowPreset, required this.status, required this.createdAt, this.contentAccess, this.progressPercent = 0, this.resultText, this.result, this.dashaTimeline, this.answeredAt, this.envelopeOpenedAt});
  factory _SynastryTurnResponse.fromJson(Map<String, dynamic> json) => _$SynastryTurnResponseFromJson(json);

/// Stable identifier of this generated reading.
@override final  String id;
/// Id of the partner profile paired with the caller's chart.
@override final  String profileId;
/// Love, friendship or partnership; unknown values fail fast.
@override final  SynastryRelationshipIntent relationshipIntent;
/// Western/Vedic calculation chosen for this turn; unknown values fail.
@override final  AstrologyMode astrologyMode;
/// Chosen 1y/3y/7y timeline window; unknown values fail fast.
@override final  SynastryWindowPreset dashaWindowPreset;
/// Pending, sealed, opened, locked or failed persisted lifecycle; unknown
/// state-machine values fail fast.
@override final  SynastryTurnStatus status;
/// Server creation timestamp in ISO-8601.
@override final  DateTime createdAt;
/// Current access projection: absent until answered. Unknown non-null
/// access values fail closed rather than revealing protected content.
@override final  SynastryContentAccess? contentAccess;
/// Completed generation milestone (0, 45, 90 or 100); absent on older servers.
@override@JsonKey() final  int progressPercent;
/// Narrative: absent until opened.
@override final  String? resultText;
/// Full score and chart facts: omitted until the letter is opened.
@override final  SynastryResultResponse? result;
/// Timeline: omitted until the letter is opened.
@override final  SynastryDashaTimelineResponse? dashaTimeline;
/// Time the narrative completed, if available.
@override final  DateTime? answeredAt;
/// First envelope-open timestamp, if opened.
@override final  DateTime? envelopeOpenedAt;

/// Create a copy of SynastryTurnResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryTurnResponseCopyWith<_SynastryTurnResponse> get copyWith => __$SynastryTurnResponseCopyWithImpl<_SynastryTurnResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SynastryTurnResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryTurnResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.relationshipIntent, relationshipIntent) || other.relationshipIntent == relationshipIntent)&&(identical(other.astrologyMode, astrologyMode) || other.astrologyMode == astrologyMode)&&(identical(other.dashaWindowPreset, dashaWindowPreset) || other.dashaWindowPreset == dashaWindowPreset)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.contentAccess, contentAccess) || other.contentAccess == contentAccess)&&(identical(other.progressPercent, progressPercent) || other.progressPercent == progressPercent)&&(identical(other.resultText, resultText) || other.resultText == resultText)&&(identical(other.result, result) || other.result == result)&&(identical(other.dashaTimeline, dashaTimeline) || other.dashaTimeline == dashaTimeline)&&(identical(other.answeredAt, answeredAt) || other.answeredAt == answeredAt)&&(identical(other.envelopeOpenedAt, envelopeOpenedAt) || other.envelopeOpenedAt == envelopeOpenedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,profileId,relationshipIntent,astrologyMode,dashaWindowPreset,status,createdAt,contentAccess,progressPercent,resultText,result,dashaTimeline,answeredAt,envelopeOpenedAt);
}

@override
String toString() {
    return 'SynastryTurnResponse(id: $id, profileId: $profileId, relationshipIntent: $relationshipIntent, astrologyMode: $astrologyMode, dashaWindowPreset: $dashaWindowPreset, status: $status, createdAt: $createdAt, contentAccess: $contentAccess, progressPercent: $progressPercent, resultText: $resultText, result: $result, dashaTimeline: $dashaTimeline, answeredAt: $answeredAt, envelopeOpenedAt: $envelopeOpenedAt)';
}


}

/// @nodoc
abstract mixin class _$SynastryTurnResponseCopyWith<$Res> implements $SynastryTurnResponseCopyWith<$Res> {
  factory _$SynastryTurnResponseCopyWith(_SynastryTurnResponse value, $Res Function(_SynastryTurnResponse) _then) = __$SynastryTurnResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String profileId, SynastryRelationshipIntent relationshipIntent, AstrologyMode astrologyMode, SynastryWindowPreset dashaWindowPreset, SynastryTurnStatus status, DateTime createdAt, SynastryContentAccess? contentAccess, int progressPercent, String? resultText, SynastryResultResponse? result, SynastryDashaTimelineResponse? dashaTimeline, DateTime? answeredAt, DateTime? envelopeOpenedAt
});


@override $SynastryResultResponseCopyWith<$Res>? get result;@override $SynastryDashaTimelineResponseCopyWith<$Res>? get dashaTimeline;

}
/// @nodoc
class __$SynastryTurnResponseCopyWithImpl<$Res>
    implements _$SynastryTurnResponseCopyWith<$Res> {
  __$SynastryTurnResponseCopyWithImpl(this._self, this._then);

  final _SynastryTurnResponse _self;
  final $Res Function(_SynastryTurnResponse) _then;

/// Create a copy of SynastryTurnResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? profileId = null,Object? relationshipIntent = null,Object? astrologyMode = null,Object? dashaWindowPreset = null,Object? status = null,Object? createdAt = null,Object? contentAccess = freezed,Object? progressPercent = null,Object? resultText = freezed,Object? result = freezed,Object? dashaTimeline = freezed,Object? answeredAt = freezed,Object? envelopeOpenedAt = freezed,}) {
  return _then(_SynastryTurnResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,relationshipIntent: null == relationshipIntent ? _self.relationshipIntent : relationshipIntent // ignore: cast_nullable_to_non_nullable
as SynastryRelationshipIntent,astrologyMode: null == astrologyMode ? _self.astrologyMode : astrologyMode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,dashaWindowPreset: null == dashaWindowPreset ? _self.dashaWindowPreset : dashaWindowPreset // ignore: cast_nullable_to_non_nullable
as SynastryWindowPreset,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SynastryTurnStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,contentAccess: freezed == contentAccess ? _self.contentAccess : contentAccess // ignore: cast_nullable_to_non_nullable
as SynastryContentAccess?,progressPercent: null == progressPercent ? _self.progressPercent : progressPercent // ignore: cast_nullable_to_non_nullable
as int,resultText: freezed == resultText ? _self.resultText : resultText // ignore: cast_nullable_to_non_nullable
as String?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as SynastryResultResponse?,dashaTimeline: freezed == dashaTimeline ? _self.dashaTimeline : dashaTimeline // ignore: cast_nullable_to_non_nullable
as SynastryDashaTimelineResponse?,answeredAt: freezed == answeredAt ? _self.answeredAt : answeredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,envelopeOpenedAt: freezed == envelopeOpenedAt ? _self.envelopeOpenedAt : envelopeOpenedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of SynastryTurnResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SynastryResultResponseCopyWith<$Res>? get result {
    if (_self.result == null) {
    return null;
  }

  return $SynastryResultResponseCopyWith<$Res>(_self.result!, (value) {
    return _then(_self.copyWith(result: value));
  });
}/// Create a copy of SynastryTurnResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SynastryDashaTimelineResponseCopyWith<$Res>? get dashaTimeline {
    if (_self.dashaTimeline == null) {
    return null;
  }

  return $SynastryDashaTimelineResponseCopyWith<$Res>(_self.dashaTimeline!, (value) {
    return _then(_self.copyWith(dashaTimeline: value));
  });
}
}

// dart format on
