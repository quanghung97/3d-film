// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'proposed_time_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProposedTimeResponse {

/// App-generated id under `id` (the SSE frame's sibling
/// `proposedTimeId`, merged in by the caller before decoding).
 String get id;/// "HH:MM:00" local final pick under `finalTime`.
 String get finalTime;/// Winning ascendant sign name under `ascSign`.
 String get ascSign;/// Coarse confidence bucket under `confidenceTier`, e.g. `"Very High"`;
/// unknown values fail fast because they drive the displayed score fallback.
 RectificationConfidenceTier get confidenceTier;/// Short narrative explanation under `rationale`.
 String get rationale;/// Numeric confidence, 0-100, under `confidenceScore`. Nullable so
/// mobile works identically before and after the backend's A1 change
/// ships a real value — see [ProposedTimeResponseMapping.toEntity]'s
/// tier-derived fallback.
 int? get confidenceScore;/// Narrowed search window under `narrowedWindow`, when reported.
 TimeWindowResponse? get narrowedWindow;/// Vedic-mode only winning ASC nakshatra pada under `ascendantPada`.
 int? get ascendantPada;/// Western-mode only winning ASC lunar-mansion quarter under
/// `ascendantQuarter`.
 int? get ascendantQuarter;/// Vedic-mode only resolved nakshatra name under `ascendantNakshatra`.
 String? get ascendantNakshatra;/// Western-mode only resolved lunar-mansion name under
/// `ascendantLunarMansion`.
 String? get ascendantLunarMansion;/// Deepest ascendant-resolution tier reached under
/// `ascendantResolutionPhase`; null/absence is safe for older responses,
/// while an unknown non-null phase fails fast.
 RectificationAscendantResolutionPhase? get ascendantResolutionPhase;
/// Create a copy of ProposedTimeResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProposedTimeResponseCopyWith<ProposedTimeResponse> get copyWith => _$ProposedTimeResponseCopyWithImpl<ProposedTimeResponse>(this as ProposedTimeResponse, _$identity);

  /// Serializes this ProposedTimeResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProposedTimeResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProposedTimeResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.finalTime, _this.finalTime) || other.finalTime == _this.finalTime)&&(identical(other.ascSign, _this.ascSign) || other.ascSign == _this.ascSign)&&(identical(other.confidenceTier, _this.confidenceTier) || other.confidenceTier == _this.confidenceTier)&&(identical(other.rationale, _this.rationale) || other.rationale == _this.rationale)&&(identical(other.confidenceScore, _this.confidenceScore) || other.confidenceScore == _this.confidenceScore)&&(identical(other.narrowedWindow, _this.narrowedWindow) || other.narrowedWindow == _this.narrowedWindow)&&(identical(other.ascendantPada, _this.ascendantPada) || other.ascendantPada == _this.ascendantPada)&&(identical(other.ascendantQuarter, _this.ascendantQuarter) || other.ascendantQuarter == _this.ascendantQuarter)&&(identical(other.ascendantNakshatra, _this.ascendantNakshatra) || other.ascendantNakshatra == _this.ascendantNakshatra)&&(identical(other.ascendantLunarMansion, _this.ascendantLunarMansion) || other.ascendantLunarMansion == _this.ascendantLunarMansion)&&(identical(other.ascendantResolutionPhase, _this.ascendantResolutionPhase) || other.ascendantResolutionPhase == _this.ascendantResolutionPhase));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProposedTimeResponse;
  return Object.hash(runtimeType,_this.id,_this.finalTime,_this.ascSign,_this.confidenceTier,_this.rationale,_this.confidenceScore,_this.narrowedWindow,_this.ascendantPada,_this.ascendantQuarter,_this.ascendantNakshatra,_this.ascendantLunarMansion,_this.ascendantResolutionPhase);
}

@override
String toString() {
  final _this = this as ProposedTimeResponse;
  return 'ProposedTimeResponse(id: ${_this.id}, finalTime: ${_this.finalTime}, ascSign: ${_this.ascSign}, confidenceTier: ${_this.confidenceTier}, rationale: ${_this.rationale}, confidenceScore: ${_this.confidenceScore}, narrowedWindow: ${_this.narrowedWindow}, ascendantPada: ${_this.ascendantPada}, ascendantQuarter: ${_this.ascendantQuarter}, ascendantNakshatra: ${_this.ascendantNakshatra}, ascendantLunarMansion: ${_this.ascendantLunarMansion}, ascendantResolutionPhase: ${_this.ascendantResolutionPhase})';
}


}

/// @nodoc
abstract mixin class $ProposedTimeResponseCopyWith<$Res>  {
  factory $ProposedTimeResponseCopyWith(ProposedTimeResponse value, $Res Function(ProposedTimeResponse) _then) = _$ProposedTimeResponseCopyWithImpl;
@useResult
$Res call({
 String id, String finalTime, String ascSign, RectificationConfidenceTier confidenceTier, String rationale, int? confidenceScore, TimeWindowResponse? narrowedWindow, int? ascendantPada, int? ascendantQuarter, String? ascendantNakshatra, String? ascendantLunarMansion, RectificationAscendantResolutionPhase? ascendantResolutionPhase
});


$TimeWindowResponseCopyWith<$Res>? get narrowedWindow;

}
/// @nodoc
class _$ProposedTimeResponseCopyWithImpl<$Res>
    implements $ProposedTimeResponseCopyWith<$Res> {
  _$ProposedTimeResponseCopyWithImpl(this._self, this._then);

  final ProposedTimeResponse _self;
  final $Res Function(ProposedTimeResponse) _then;

/// Create a copy of ProposedTimeResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? finalTime = null,Object? ascSign = null,Object? confidenceTier = null,Object? rationale = null,Object? confidenceScore = freezed,Object? narrowedWindow = freezed,Object? ascendantPada = freezed,Object? ascendantQuarter = freezed,Object? ascendantNakshatra = freezed,Object? ascendantLunarMansion = freezed,Object? ascendantResolutionPhase = freezed,}) {
  return _then(ProposedTimeResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,finalTime: null == finalTime ? _self.finalTime : finalTime // ignore: cast_nullable_to_non_nullable
as String,ascSign: null == ascSign ? _self.ascSign : ascSign // ignore: cast_nullable_to_non_nullable
as String,confidenceTier: null == confidenceTier ? _self.confidenceTier : confidenceTier // ignore: cast_nullable_to_non_nullable
as RectificationConfidenceTier,rationale: null == rationale ? _self.rationale : rationale // ignore: cast_nullable_to_non_nullable
as String,confidenceScore: freezed == confidenceScore ? _self.confidenceScore : confidenceScore // ignore: cast_nullable_to_non_nullable
as int?,narrowedWindow: freezed == narrowedWindow ? _self.narrowedWindow : narrowedWindow // ignore: cast_nullable_to_non_nullable
as TimeWindowResponse?,ascendantPada: freezed == ascendantPada ? _self.ascendantPada : ascendantPada // ignore: cast_nullable_to_non_nullable
as int?,ascendantQuarter: freezed == ascendantQuarter ? _self.ascendantQuarter : ascendantQuarter // ignore: cast_nullable_to_non_nullable
as int?,ascendantNakshatra: freezed == ascendantNakshatra ? _self.ascendantNakshatra : ascendantNakshatra // ignore: cast_nullable_to_non_nullable
as String?,ascendantLunarMansion: freezed == ascendantLunarMansion ? _self.ascendantLunarMansion : ascendantLunarMansion // ignore: cast_nullable_to_non_nullable
as String?,ascendantResolutionPhase: freezed == ascendantResolutionPhase ? _self.ascendantResolutionPhase : ascendantResolutionPhase // ignore: cast_nullable_to_non_nullable
as RectificationAscendantResolutionPhase?,
  ));
}
/// Create a copy of ProposedTimeResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimeWindowResponseCopyWith<$Res>? get narrowedWindow {
    if (_self.narrowedWindow == null) {
    return null;
  }

  return $TimeWindowResponseCopyWith<$Res>(_self.narrowedWindow!, (value) {
    return _then(_self.copyWith(narrowedWindow: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProposedTimeResponse].
extension ProposedTimeResponsePatterns on ProposedTimeResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProposedTimeResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProposedTimeResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProposedTimeResponse value)  $default,){
final _that = this;
switch (_that) {
case _ProposedTimeResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProposedTimeResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ProposedTimeResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String finalTime,  String ascSign,  RectificationConfidenceTier confidenceTier,  String rationale,  int? confidenceScore,  TimeWindowResponse? narrowedWindow,  int? ascendantPada,  int? ascendantQuarter,  String? ascendantNakshatra,  String? ascendantLunarMansion,  RectificationAscendantResolutionPhase? ascendantResolutionPhase)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProposedTimeResponse() when $default != null:
return $default(_that.id,_that.finalTime,_that.ascSign,_that.confidenceTier,_that.rationale,_that.confidenceScore,_that.narrowedWindow,_that.ascendantPada,_that.ascendantQuarter,_that.ascendantNakshatra,_that.ascendantLunarMansion,_that.ascendantResolutionPhase);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String finalTime,  String ascSign,  RectificationConfidenceTier confidenceTier,  String rationale,  int? confidenceScore,  TimeWindowResponse? narrowedWindow,  int? ascendantPada,  int? ascendantQuarter,  String? ascendantNakshatra,  String? ascendantLunarMansion,  RectificationAscendantResolutionPhase? ascendantResolutionPhase)  $default,) {final _that = this;
switch (_that) {
case _ProposedTimeResponse():
return $default(_that.id,_that.finalTime,_that.ascSign,_that.confidenceTier,_that.rationale,_that.confidenceScore,_that.narrowedWindow,_that.ascendantPada,_that.ascendantQuarter,_that.ascendantNakshatra,_that.ascendantLunarMansion,_that.ascendantResolutionPhase);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String finalTime,  String ascSign,  RectificationConfidenceTier confidenceTier,  String rationale,  int? confidenceScore,  TimeWindowResponse? narrowedWindow,  int? ascendantPada,  int? ascendantQuarter,  String? ascendantNakshatra,  String? ascendantLunarMansion,  RectificationAscendantResolutionPhase? ascendantResolutionPhase)?  $default,) {final _that = this;
switch (_that) {
case _ProposedTimeResponse() when $default != null:
return $default(_that.id,_that.finalTime,_that.ascSign,_that.confidenceTier,_that.rationale,_that.confidenceScore,_that.narrowedWindow,_that.ascendantPada,_that.ascendantQuarter,_that.ascendantNakshatra,_that.ascendantLunarMansion,_that.ascendantResolutionPhase);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProposedTimeResponse implements ProposedTimeResponse {
  const _ProposedTimeResponse({required this.id, required this.finalTime, required this.ascSign, required this.confidenceTier, required this.rationale, this.confidenceScore, this.narrowedWindow, this.ascendantPada, this.ascendantQuarter, this.ascendantNakshatra, this.ascendantLunarMansion, this.ascendantResolutionPhase});
  factory _ProposedTimeResponse.fromJson(Map<String, dynamic> json) => _$ProposedTimeResponseFromJson(json);

/// App-generated id under `id` (the SSE frame's sibling
/// `proposedTimeId`, merged in by the caller before decoding).
@override final  String id;
/// "HH:MM:00" local final pick under `finalTime`.
@override final  String finalTime;
/// Winning ascendant sign name under `ascSign`.
@override final  String ascSign;
/// Coarse confidence bucket under `confidenceTier`, e.g. `"Very High"`;
/// unknown values fail fast because they drive the displayed score fallback.
@override final  RectificationConfidenceTier confidenceTier;
/// Short narrative explanation under `rationale`.
@override final  String rationale;
/// Numeric confidence, 0-100, under `confidenceScore`. Nullable so
/// mobile works identically before and after the backend's A1 change
/// ships a real value — see [ProposedTimeResponseMapping.toEntity]'s
/// tier-derived fallback.
@override final  int? confidenceScore;
/// Narrowed search window under `narrowedWindow`, when reported.
@override final  TimeWindowResponse? narrowedWindow;
/// Vedic-mode only winning ASC nakshatra pada under `ascendantPada`.
@override final  int? ascendantPada;
/// Western-mode only winning ASC lunar-mansion quarter under
/// `ascendantQuarter`.
@override final  int? ascendantQuarter;
/// Vedic-mode only resolved nakshatra name under `ascendantNakshatra`.
@override final  String? ascendantNakshatra;
/// Western-mode only resolved lunar-mansion name under
/// `ascendantLunarMansion`.
@override final  String? ascendantLunarMansion;
/// Deepest ascendant-resolution tier reached under
/// `ascendantResolutionPhase`; null/absence is safe for older responses,
/// while an unknown non-null phase fails fast.
@override final  RectificationAscendantResolutionPhase? ascendantResolutionPhase;

/// Create a copy of ProposedTimeResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProposedTimeResponseCopyWith<_ProposedTimeResponse> get copyWith => __$ProposedTimeResponseCopyWithImpl<_ProposedTimeResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProposedTimeResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProposedTimeResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.finalTime, finalTime) || other.finalTime == finalTime)&&(identical(other.ascSign, ascSign) || other.ascSign == ascSign)&&(identical(other.confidenceTier, confidenceTier) || other.confidenceTier == confidenceTier)&&(identical(other.rationale, rationale) || other.rationale == rationale)&&(identical(other.confidenceScore, confidenceScore) || other.confidenceScore == confidenceScore)&&(identical(other.narrowedWindow, narrowedWindow) || other.narrowedWindow == narrowedWindow)&&(identical(other.ascendantPada, ascendantPada) || other.ascendantPada == ascendantPada)&&(identical(other.ascendantQuarter, ascendantQuarter) || other.ascendantQuarter == ascendantQuarter)&&(identical(other.ascendantNakshatra, ascendantNakshatra) || other.ascendantNakshatra == ascendantNakshatra)&&(identical(other.ascendantLunarMansion, ascendantLunarMansion) || other.ascendantLunarMansion == ascendantLunarMansion)&&(identical(other.ascendantResolutionPhase, ascendantResolutionPhase) || other.ascendantResolutionPhase == ascendantResolutionPhase));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,finalTime,ascSign,confidenceTier,rationale,confidenceScore,narrowedWindow,ascendantPada,ascendantQuarter,ascendantNakshatra,ascendantLunarMansion,ascendantResolutionPhase);
}

@override
String toString() {
    return 'ProposedTimeResponse(id: $id, finalTime: $finalTime, ascSign: $ascSign, confidenceTier: $confidenceTier, rationale: $rationale, confidenceScore: $confidenceScore, narrowedWindow: $narrowedWindow, ascendantPada: $ascendantPada, ascendantQuarter: $ascendantQuarter, ascendantNakshatra: $ascendantNakshatra, ascendantLunarMansion: $ascendantLunarMansion, ascendantResolutionPhase: $ascendantResolutionPhase)';
}


}

/// @nodoc
abstract mixin class _$ProposedTimeResponseCopyWith<$Res> implements $ProposedTimeResponseCopyWith<$Res> {
  factory _$ProposedTimeResponseCopyWith(_ProposedTimeResponse value, $Res Function(_ProposedTimeResponse) _then) = __$ProposedTimeResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, String finalTime, String ascSign, RectificationConfidenceTier confidenceTier, String rationale, int? confidenceScore, TimeWindowResponse? narrowedWindow, int? ascendantPada, int? ascendantQuarter, String? ascendantNakshatra, String? ascendantLunarMansion, RectificationAscendantResolutionPhase? ascendantResolutionPhase
});


@override $TimeWindowResponseCopyWith<$Res>? get narrowedWindow;

}
/// @nodoc
class __$ProposedTimeResponseCopyWithImpl<$Res>
    implements _$ProposedTimeResponseCopyWith<$Res> {
  __$ProposedTimeResponseCopyWithImpl(this._self, this._then);

  final _ProposedTimeResponse _self;
  final $Res Function(_ProposedTimeResponse) _then;

/// Create a copy of ProposedTimeResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? finalTime = null,Object? ascSign = null,Object? confidenceTier = null,Object? rationale = null,Object? confidenceScore = freezed,Object? narrowedWindow = freezed,Object? ascendantPada = freezed,Object? ascendantQuarter = freezed,Object? ascendantNakshatra = freezed,Object? ascendantLunarMansion = freezed,Object? ascendantResolutionPhase = freezed,}) {
  return _then(_ProposedTimeResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,finalTime: null == finalTime ? _self.finalTime : finalTime // ignore: cast_nullable_to_non_nullable
as String,ascSign: null == ascSign ? _self.ascSign : ascSign // ignore: cast_nullable_to_non_nullable
as String,confidenceTier: null == confidenceTier ? _self.confidenceTier : confidenceTier // ignore: cast_nullable_to_non_nullable
as RectificationConfidenceTier,rationale: null == rationale ? _self.rationale : rationale // ignore: cast_nullable_to_non_nullable
as String,confidenceScore: freezed == confidenceScore ? _self.confidenceScore : confidenceScore // ignore: cast_nullable_to_non_nullable
as int?,narrowedWindow: freezed == narrowedWindow ? _self.narrowedWindow : narrowedWindow // ignore: cast_nullable_to_non_nullable
as TimeWindowResponse?,ascendantPada: freezed == ascendantPada ? _self.ascendantPada : ascendantPada // ignore: cast_nullable_to_non_nullable
as int?,ascendantQuarter: freezed == ascendantQuarter ? _self.ascendantQuarter : ascendantQuarter // ignore: cast_nullable_to_non_nullable
as int?,ascendantNakshatra: freezed == ascendantNakshatra ? _self.ascendantNakshatra : ascendantNakshatra // ignore: cast_nullable_to_non_nullable
as String?,ascendantLunarMansion: freezed == ascendantLunarMansion ? _self.ascendantLunarMansion : ascendantLunarMansion // ignore: cast_nullable_to_non_nullable
as String?,ascendantResolutionPhase: freezed == ascendantResolutionPhase ? _self.ascendantResolutionPhase : ascendantResolutionPhase // ignore: cast_nullable_to_non_nullable
as RectificationAscendantResolutionPhase?,
  ));
}

/// Create a copy of ProposedTimeResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimeWindowResponseCopyWith<$Res>? get narrowedWindow {
    if (_self.narrowedWindow == null) {
    return null;
  }

  return $TimeWindowResponseCopyWith<$Res>(_self.narrowedWindow!, (value) {
    return _then(_self.copyWith(narrowedWindow: value));
  });
}
}

// dart format on
