// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'proposed_time.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProposedTime {

/// App-generated id (not from the engine) so a session's
/// `selectedTimeId` can point at one entry of `proposedTimes`.
 String get id;/// "HH:MM:00" local — the pada-resolved final pick.
 String get finalTime;/// Winning ascendant sign name.
 String get ascSign;/// Coarse confidence bucket.
 RectificationConfidenceTier get confidenceTier;/// Numeric confidence, 0-100. Agreed backend contract addition (D-3):
/// the backend interface does not have this field yet — see the API
/// contract note.
 int get confidenceScore;/// Short narrative explanation shown on the result card / swap list.
 String get rationale;/// Narrowed search window the engine converged on, when reported.
 TimeWindow? get narrowedWindow;/// Vedic-mode only: winning ASC nakshatra pada, 1-4.
 int? get ascendantPada;/// Western-mode only: winning ASC lunar-mansion quarter, 1-4.
 int? get ascendantQuarter;/// Vedic-mode only: resolved nakshatra name for the winning pada.
 String? get ascendantNakshatra;/// Western-mode only: resolved lunar-mansion English name for the
/// winning quarter.
 String? get ascendantLunarMansion;/// Deepest ascendant-resolution tier reached.
 RectificationAscendantResolutionPhase? get ascendantResolutionPhase;
/// Create a copy of ProposedTime
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProposedTimeCopyWith<ProposedTime> get copyWith => _$ProposedTimeCopyWithImpl<ProposedTime>(this as ProposedTime, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProposedTime;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProposedTime&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.finalTime, _this.finalTime) || other.finalTime == _this.finalTime)&&(identical(other.ascSign, _this.ascSign) || other.ascSign == _this.ascSign)&&(identical(other.confidenceTier, _this.confidenceTier) || other.confidenceTier == _this.confidenceTier)&&(identical(other.confidenceScore, _this.confidenceScore) || other.confidenceScore == _this.confidenceScore)&&(identical(other.rationale, _this.rationale) || other.rationale == _this.rationale)&&(identical(other.narrowedWindow, _this.narrowedWindow) || other.narrowedWindow == _this.narrowedWindow)&&(identical(other.ascendantPada, _this.ascendantPada) || other.ascendantPada == _this.ascendantPada)&&(identical(other.ascendantQuarter, _this.ascendantQuarter) || other.ascendantQuarter == _this.ascendantQuarter)&&(identical(other.ascendantNakshatra, _this.ascendantNakshatra) || other.ascendantNakshatra == _this.ascendantNakshatra)&&(identical(other.ascendantLunarMansion, _this.ascendantLunarMansion) || other.ascendantLunarMansion == _this.ascendantLunarMansion)&&(identical(other.ascendantResolutionPhase, _this.ascendantResolutionPhase) || other.ascendantResolutionPhase == _this.ascendantResolutionPhase));
}


@override
int get hashCode {
  final _this = this as ProposedTime;
  return Object.hash(runtimeType,_this.id,_this.finalTime,_this.ascSign,_this.confidenceTier,_this.confidenceScore,_this.rationale,_this.narrowedWindow,_this.ascendantPada,_this.ascendantQuarter,_this.ascendantNakshatra,_this.ascendantLunarMansion,_this.ascendantResolutionPhase);
}

@override
String toString() {
  final _this = this as ProposedTime;
  return 'ProposedTime(id: ${_this.id}, finalTime: ${_this.finalTime}, ascSign: ${_this.ascSign}, confidenceTier: ${_this.confidenceTier}, confidenceScore: ${_this.confidenceScore}, rationale: ${_this.rationale}, narrowedWindow: ${_this.narrowedWindow}, ascendantPada: ${_this.ascendantPada}, ascendantQuarter: ${_this.ascendantQuarter}, ascendantNakshatra: ${_this.ascendantNakshatra}, ascendantLunarMansion: ${_this.ascendantLunarMansion}, ascendantResolutionPhase: ${_this.ascendantResolutionPhase})';
}


}

/// @nodoc
abstract mixin class $ProposedTimeCopyWith<$Res>  {
  factory $ProposedTimeCopyWith(ProposedTime value, $Res Function(ProposedTime) _then) = _$ProposedTimeCopyWithImpl;
@useResult
$Res call({
 String id, String finalTime, String ascSign, RectificationConfidenceTier confidenceTier, int confidenceScore, String rationale, TimeWindow? narrowedWindow, int? ascendantPada, int? ascendantQuarter, String? ascendantNakshatra, String? ascendantLunarMansion, RectificationAscendantResolutionPhase? ascendantResolutionPhase
});


$TimeWindowCopyWith<$Res>? get narrowedWindow;

}
/// @nodoc
class _$ProposedTimeCopyWithImpl<$Res>
    implements $ProposedTimeCopyWith<$Res> {
  _$ProposedTimeCopyWithImpl(this._self, this._then);

  final ProposedTime _self;
  final $Res Function(ProposedTime) _then;

/// Create a copy of ProposedTime
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? finalTime = null,Object? ascSign = null,Object? confidenceTier = null,Object? confidenceScore = null,Object? rationale = null,Object? narrowedWindow = freezed,Object? ascendantPada = freezed,Object? ascendantQuarter = freezed,Object? ascendantNakshatra = freezed,Object? ascendantLunarMansion = freezed,Object? ascendantResolutionPhase = freezed,}) {
  return _then(ProposedTime(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,finalTime: null == finalTime ? _self.finalTime : finalTime // ignore: cast_nullable_to_non_nullable
as String,ascSign: null == ascSign ? _self.ascSign : ascSign // ignore: cast_nullable_to_non_nullable
as String,confidenceTier: null == confidenceTier ? _self.confidenceTier : confidenceTier // ignore: cast_nullable_to_non_nullable
as RectificationConfidenceTier,confidenceScore: null == confidenceScore ? _self.confidenceScore : confidenceScore // ignore: cast_nullable_to_non_nullable
as int,rationale: null == rationale ? _self.rationale : rationale // ignore: cast_nullable_to_non_nullable
as String,narrowedWindow: freezed == narrowedWindow ? _self.narrowedWindow : narrowedWindow // ignore: cast_nullable_to_non_nullable
as TimeWindow?,ascendantPada: freezed == ascendantPada ? _self.ascendantPada : ascendantPada // ignore: cast_nullable_to_non_nullable
as int?,ascendantQuarter: freezed == ascendantQuarter ? _self.ascendantQuarter : ascendantQuarter // ignore: cast_nullable_to_non_nullable
as int?,ascendantNakshatra: freezed == ascendantNakshatra ? _self.ascendantNakshatra : ascendantNakshatra // ignore: cast_nullable_to_non_nullable
as String?,ascendantLunarMansion: freezed == ascendantLunarMansion ? _self.ascendantLunarMansion : ascendantLunarMansion // ignore: cast_nullable_to_non_nullable
as String?,ascendantResolutionPhase: freezed == ascendantResolutionPhase ? _self.ascendantResolutionPhase : ascendantResolutionPhase // ignore: cast_nullable_to_non_nullable
as RectificationAscendantResolutionPhase?,
  ));
}
/// Create a copy of ProposedTime
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimeWindowCopyWith<$Res>? get narrowedWindow {
    if (_self.narrowedWindow == null) {
    return null;
  }

  return $TimeWindowCopyWith<$Res>(_self.narrowedWindow!, (value) {
    return _then(_self.copyWith(narrowedWindow: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProposedTime].
extension ProposedTimePatterns on ProposedTime {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProposedTime value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProposedTime() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProposedTime value)  $default,){
final _that = this;
switch (_that) {
case _ProposedTime():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProposedTime value)?  $default,){
final _that = this;
switch (_that) {
case _ProposedTime() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String finalTime,  String ascSign,  RectificationConfidenceTier confidenceTier,  int confidenceScore,  String rationale,  TimeWindow? narrowedWindow,  int? ascendantPada,  int? ascendantQuarter,  String? ascendantNakshatra,  String? ascendantLunarMansion,  RectificationAscendantResolutionPhase? ascendantResolutionPhase)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProposedTime() when $default != null:
return $default(_that.id,_that.finalTime,_that.ascSign,_that.confidenceTier,_that.confidenceScore,_that.rationale,_that.narrowedWindow,_that.ascendantPada,_that.ascendantQuarter,_that.ascendantNakshatra,_that.ascendantLunarMansion,_that.ascendantResolutionPhase);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String finalTime,  String ascSign,  RectificationConfidenceTier confidenceTier,  int confidenceScore,  String rationale,  TimeWindow? narrowedWindow,  int? ascendantPada,  int? ascendantQuarter,  String? ascendantNakshatra,  String? ascendantLunarMansion,  RectificationAscendantResolutionPhase? ascendantResolutionPhase)  $default,) {final _that = this;
switch (_that) {
case _ProposedTime():
return $default(_that.id,_that.finalTime,_that.ascSign,_that.confidenceTier,_that.confidenceScore,_that.rationale,_that.narrowedWindow,_that.ascendantPada,_that.ascendantQuarter,_that.ascendantNakshatra,_that.ascendantLunarMansion,_that.ascendantResolutionPhase);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String finalTime,  String ascSign,  RectificationConfidenceTier confidenceTier,  int confidenceScore,  String rationale,  TimeWindow? narrowedWindow,  int? ascendantPada,  int? ascendantQuarter,  String? ascendantNakshatra,  String? ascendantLunarMansion,  RectificationAscendantResolutionPhase? ascendantResolutionPhase)?  $default,) {final _that = this;
switch (_that) {
case _ProposedTime() when $default != null:
return $default(_that.id,_that.finalTime,_that.ascSign,_that.confidenceTier,_that.confidenceScore,_that.rationale,_that.narrowedWindow,_that.ascendantPada,_that.ascendantQuarter,_that.ascendantNakshatra,_that.ascendantLunarMansion,_that.ascendantResolutionPhase);case _:
  return null;

}
}

}

/// @nodoc


class _ProposedTime implements ProposedTime {
  const _ProposedTime({required this.id, required this.finalTime, required this.ascSign, required this.confidenceTier, required this.confidenceScore, required this.rationale, this.narrowedWindow, this.ascendantPada, this.ascendantQuarter, this.ascendantNakshatra, this.ascendantLunarMansion, this.ascendantResolutionPhase});
  

/// App-generated id (not from the engine) so a session's
/// `selectedTimeId` can point at one entry of `proposedTimes`.
@override final  String id;
/// "HH:MM:00" local — the pada-resolved final pick.
@override final  String finalTime;
/// Winning ascendant sign name.
@override final  String ascSign;
/// Coarse confidence bucket.
@override final  RectificationConfidenceTier confidenceTier;
/// Numeric confidence, 0-100. Agreed backend contract addition (D-3):
/// the backend interface does not have this field yet — see the API
/// contract note.
@override final  int confidenceScore;
/// Short narrative explanation shown on the result card / swap list.
@override final  String rationale;
/// Narrowed search window the engine converged on, when reported.
@override final  TimeWindow? narrowedWindow;
/// Vedic-mode only: winning ASC nakshatra pada, 1-4.
@override final  int? ascendantPada;
/// Western-mode only: winning ASC lunar-mansion quarter, 1-4.
@override final  int? ascendantQuarter;
/// Vedic-mode only: resolved nakshatra name for the winning pada.
@override final  String? ascendantNakshatra;
/// Western-mode only: resolved lunar-mansion English name for the
/// winning quarter.
@override final  String? ascendantLunarMansion;
/// Deepest ascendant-resolution tier reached.
@override final  RectificationAscendantResolutionPhase? ascendantResolutionPhase;

/// Create a copy of ProposedTime
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProposedTimeCopyWith<_ProposedTime> get copyWith => __$ProposedTimeCopyWithImpl<_ProposedTime>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProposedTime&&(identical(other.id, id) || other.id == id)&&(identical(other.finalTime, finalTime) || other.finalTime == finalTime)&&(identical(other.ascSign, ascSign) || other.ascSign == ascSign)&&(identical(other.confidenceTier, confidenceTier) || other.confidenceTier == confidenceTier)&&(identical(other.confidenceScore, confidenceScore) || other.confidenceScore == confidenceScore)&&(identical(other.rationale, rationale) || other.rationale == rationale)&&(identical(other.narrowedWindow, narrowedWindow) || other.narrowedWindow == narrowedWindow)&&(identical(other.ascendantPada, ascendantPada) || other.ascendantPada == ascendantPada)&&(identical(other.ascendantQuarter, ascendantQuarter) || other.ascendantQuarter == ascendantQuarter)&&(identical(other.ascendantNakshatra, ascendantNakshatra) || other.ascendantNakshatra == ascendantNakshatra)&&(identical(other.ascendantLunarMansion, ascendantLunarMansion) || other.ascendantLunarMansion == ascendantLunarMansion)&&(identical(other.ascendantResolutionPhase, ascendantResolutionPhase) || other.ascendantResolutionPhase == ascendantResolutionPhase));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,finalTime,ascSign,confidenceTier,confidenceScore,rationale,narrowedWindow,ascendantPada,ascendantQuarter,ascendantNakshatra,ascendantLunarMansion,ascendantResolutionPhase);
}

@override
String toString() {
    return 'ProposedTime(id: $id, finalTime: $finalTime, ascSign: $ascSign, confidenceTier: $confidenceTier, confidenceScore: $confidenceScore, rationale: $rationale, narrowedWindow: $narrowedWindow, ascendantPada: $ascendantPada, ascendantQuarter: $ascendantQuarter, ascendantNakshatra: $ascendantNakshatra, ascendantLunarMansion: $ascendantLunarMansion, ascendantResolutionPhase: $ascendantResolutionPhase)';
}


}

/// @nodoc
abstract mixin class _$ProposedTimeCopyWith<$Res> implements $ProposedTimeCopyWith<$Res> {
  factory _$ProposedTimeCopyWith(_ProposedTime value, $Res Function(_ProposedTime) _then) = __$ProposedTimeCopyWithImpl;
@override @useResult
$Res call({
 String id, String finalTime, String ascSign, RectificationConfidenceTier confidenceTier, int confidenceScore, String rationale, TimeWindow? narrowedWindow, int? ascendantPada, int? ascendantQuarter, String? ascendantNakshatra, String? ascendantLunarMansion, RectificationAscendantResolutionPhase? ascendantResolutionPhase
});


@override $TimeWindowCopyWith<$Res>? get narrowedWindow;

}
/// @nodoc
class __$ProposedTimeCopyWithImpl<$Res>
    implements _$ProposedTimeCopyWith<$Res> {
  __$ProposedTimeCopyWithImpl(this._self, this._then);

  final _ProposedTime _self;
  final $Res Function(_ProposedTime) _then;

/// Create a copy of ProposedTime
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? finalTime = null,Object? ascSign = null,Object? confidenceTier = null,Object? confidenceScore = null,Object? rationale = null,Object? narrowedWindow = freezed,Object? ascendantPada = freezed,Object? ascendantQuarter = freezed,Object? ascendantNakshatra = freezed,Object? ascendantLunarMansion = freezed,Object? ascendantResolutionPhase = freezed,}) {
  return _then(_ProposedTime(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,finalTime: null == finalTime ? _self.finalTime : finalTime // ignore: cast_nullable_to_non_nullable
as String,ascSign: null == ascSign ? _self.ascSign : ascSign // ignore: cast_nullable_to_non_nullable
as String,confidenceTier: null == confidenceTier ? _self.confidenceTier : confidenceTier // ignore: cast_nullable_to_non_nullable
as RectificationConfidenceTier,confidenceScore: null == confidenceScore ? _self.confidenceScore : confidenceScore // ignore: cast_nullable_to_non_nullable
as int,rationale: null == rationale ? _self.rationale : rationale // ignore: cast_nullable_to_non_nullable
as String,narrowedWindow: freezed == narrowedWindow ? _self.narrowedWindow : narrowedWindow // ignore: cast_nullable_to_non_nullable
as TimeWindow?,ascendantPada: freezed == ascendantPada ? _self.ascendantPada : ascendantPada // ignore: cast_nullable_to_non_nullable
as int?,ascendantQuarter: freezed == ascendantQuarter ? _self.ascendantQuarter : ascendantQuarter // ignore: cast_nullable_to_non_nullable
as int?,ascendantNakshatra: freezed == ascendantNakshatra ? _self.ascendantNakshatra : ascendantNakshatra // ignore: cast_nullable_to_non_nullable
as String?,ascendantLunarMansion: freezed == ascendantLunarMansion ? _self.ascendantLunarMansion : ascendantLunarMansion // ignore: cast_nullable_to_non_nullable
as String?,ascendantResolutionPhase: freezed == ascendantResolutionPhase ? _self.ascendantResolutionPhase : ascendantResolutionPhase // ignore: cast_nullable_to_non_nullable
as RectificationAscendantResolutionPhase?,
  ));
}

/// Create a copy of ProposedTime
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TimeWindowCopyWith<$Res>? get narrowedWindow {
    if (_self.narrowedWindow == null) {
    return null;
  }

  return $TimeWindowCopyWith<$Res>(_self.narrowedWindow!, (value) {
    return _then(_self.copyWith(narrowedWindow: value));
  });
}
}

// dart format on
