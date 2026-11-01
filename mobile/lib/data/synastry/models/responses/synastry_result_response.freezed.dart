// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'synastry_result_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SynastryKootaScoreResponse {

/// Canonical identity from `vedicFactor`, falling back to Vedic `factor`
/// when absent/null. Partner-added values map to a safe `unknown` label.
@JsonKey(unknownEnumValue: KootaFactorEnum.unknown, name: 'vedicFactor', readValue: _readKootaFactor) KootaFactorEnum get vedicFactor;/// Earned points for this factor.
 num get score;/// Maximum available points for this factor.
 num get maxScore;/// Canonical engine-authored explanation of this factor.
 String get detail;/// Localized explanation from Core; missing/null on saved legacy reports.
 String? get detailLabel;
/// Create a copy of SynastryKootaScoreResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryKootaScoreResponseCopyWith<SynastryKootaScoreResponse> get copyWith => _$SynastryKootaScoreResponseCopyWithImpl<SynastryKootaScoreResponse>(this as SynastryKootaScoreResponse, _$identity);

  /// Serializes this SynastryKootaScoreResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SynastryKootaScoreResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryKootaScoreResponse&&(identical(other.vedicFactor, _this.vedicFactor) || other.vedicFactor == _this.vedicFactor)&&(identical(other.score, _this.score) || other.score == _this.score)&&(identical(other.maxScore, _this.maxScore) || other.maxScore == _this.maxScore)&&(identical(other.detail, _this.detail) || other.detail == _this.detail)&&(identical(other.detailLabel, _this.detailLabel) || other.detailLabel == _this.detailLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SynastryKootaScoreResponse;
  return Object.hash(runtimeType,_this.vedicFactor,_this.score,_this.maxScore,_this.detail,_this.detailLabel);
}

@override
String toString() {
  final _this = this as SynastryKootaScoreResponse;
  return 'SynastryKootaScoreResponse(vedicFactor: ${_this.vedicFactor}, score: ${_this.score}, maxScore: ${_this.maxScore}, detail: ${_this.detail}, detailLabel: ${_this.detailLabel})';
}


}

/// @nodoc
abstract mixin class $SynastryKootaScoreResponseCopyWith<$Res>  {
  factory $SynastryKootaScoreResponseCopyWith(SynastryKootaScoreResponse value, $Res Function(SynastryKootaScoreResponse) _then) = _$SynastryKootaScoreResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: KootaFactorEnum.unknown, name: 'vedicFactor', readValue: _readKootaFactor) KootaFactorEnum vedicFactor, num score, num maxScore, String detail, String? detailLabel
});




}
/// @nodoc
class _$SynastryKootaScoreResponseCopyWithImpl<$Res>
    implements $SynastryKootaScoreResponseCopyWith<$Res> {
  _$SynastryKootaScoreResponseCopyWithImpl(this._self, this._then);

  final SynastryKootaScoreResponse _self;
  final $Res Function(SynastryKootaScoreResponse) _then;

/// Create a copy of SynastryKootaScoreResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? vedicFactor = null,Object? score = null,Object? maxScore = null,Object? detail = null,Object? detailLabel = freezed,}) {
  return _then(SynastryKootaScoreResponse(
vedicFactor: null == vedicFactor ? _self.vedicFactor : vedicFactor // ignore: cast_nullable_to_non_nullable
as KootaFactorEnum,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as num,maxScore: null == maxScore ? _self.maxScore : maxScore // ignore: cast_nullable_to_non_nullable
as num,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,detailLabel: freezed == detailLabel ? _self.detailLabel : detailLabel // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SynastryKootaScoreResponse].
extension SynastryKootaScoreResponsePatterns on SynastryKootaScoreResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryKootaScoreResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryKootaScoreResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryKootaScoreResponse value)  $default,){
final _that = this;
switch (_that) {
case _SynastryKootaScoreResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryKootaScoreResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryKootaScoreResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: KootaFactorEnum.unknown, name: 'vedicFactor', readValue: _readKootaFactor)  KootaFactorEnum vedicFactor,  num score,  num maxScore,  String detail,  String? detailLabel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryKootaScoreResponse() when $default != null:
return $default(_that.vedicFactor,_that.score,_that.maxScore,_that.detail,_that.detailLabel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: KootaFactorEnum.unknown, name: 'vedicFactor', readValue: _readKootaFactor)  KootaFactorEnum vedicFactor,  num score,  num maxScore,  String detail,  String? detailLabel)  $default,) {final _that = this;
switch (_that) {
case _SynastryKootaScoreResponse():
return $default(_that.vedicFactor,_that.score,_that.maxScore,_that.detail,_that.detailLabel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: KootaFactorEnum.unknown, name: 'vedicFactor', readValue: _readKootaFactor)  KootaFactorEnum vedicFactor,  num score,  num maxScore,  String detail,  String? detailLabel)?  $default,) {final _that = this;
switch (_that) {
case _SynastryKootaScoreResponse() when $default != null:
return $default(_that.vedicFactor,_that.score,_that.maxScore,_that.detail,_that.detailLabel);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SynastryKootaScoreResponse implements SynastryKootaScoreResponse {
  const _SynastryKootaScoreResponse({@JsonKey(unknownEnumValue: KootaFactorEnum.unknown, name: 'vedicFactor', readValue: _readKootaFactor) required this.vedicFactor, required this.score, required this.maxScore, required this.detail, this.detailLabel});
  factory _SynastryKootaScoreResponse.fromJson(Map<String, dynamic> json) => _$SynastryKootaScoreResponseFromJson(json);

/// Canonical identity from `vedicFactor`, falling back to Vedic `factor`
/// when absent/null. Partner-added values map to a safe `unknown` label.
@override@JsonKey(unknownEnumValue: KootaFactorEnum.unknown, name: 'vedicFactor', readValue: _readKootaFactor) final  KootaFactorEnum vedicFactor;
/// Earned points for this factor.
@override final  num score;
/// Maximum available points for this factor.
@override final  num maxScore;
/// Canonical engine-authored explanation of this factor.
@override final  String detail;
/// Localized explanation from Core; missing/null on saved legacy reports.
@override final  String? detailLabel;

/// Create a copy of SynastryKootaScoreResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryKootaScoreResponseCopyWith<_SynastryKootaScoreResponse> get copyWith => __$SynastryKootaScoreResponseCopyWithImpl<_SynastryKootaScoreResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SynastryKootaScoreResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryKootaScoreResponse&&(identical(other.vedicFactor, vedicFactor) || other.vedicFactor == vedicFactor)&&(identical(other.score, score) || other.score == score)&&(identical(other.maxScore, maxScore) || other.maxScore == maxScore)&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.detailLabel, detailLabel) || other.detailLabel == detailLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,vedicFactor,score,maxScore,detail,detailLabel);
}

@override
String toString() {
    return 'SynastryKootaScoreResponse(vedicFactor: $vedicFactor, score: $score, maxScore: $maxScore, detail: $detail, detailLabel: $detailLabel)';
}


}

/// @nodoc
abstract mixin class _$SynastryKootaScoreResponseCopyWith<$Res> implements $SynastryKootaScoreResponseCopyWith<$Res> {
  factory _$SynastryKootaScoreResponseCopyWith(_SynastryKootaScoreResponse value, $Res Function(_SynastryKootaScoreResponse) _then) = __$SynastryKootaScoreResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: KootaFactorEnum.unknown, name: 'vedicFactor', readValue: _readKootaFactor) KootaFactorEnum vedicFactor, num score, num maxScore, String detail, String? detailLabel
});




}
/// @nodoc
class __$SynastryKootaScoreResponseCopyWithImpl<$Res>
    implements _$SynastryKootaScoreResponseCopyWith<$Res> {
  __$SynastryKootaScoreResponseCopyWithImpl(this._self, this._then);

  final _SynastryKootaScoreResponse _self;
  final $Res Function(_SynastryKootaScoreResponse) _then;

/// Create a copy of SynastryKootaScoreResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? vedicFactor = null,Object? score = null,Object? maxScore = null,Object? detail = null,Object? detailLabel = freezed,}) {
  return _then(_SynastryKootaScoreResponse(
vedicFactor: null == vedicFactor ? _self.vedicFactor : vedicFactor // ignore: cast_nullable_to_non_nullable
as KootaFactorEnum,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as num,maxScore: null == maxScore ? _self.maxScore : maxScore // ignore: cast_nullable_to_non_nullable
as num,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,detailLabel: freezed == detailLabel ? _self.detailLabel : detailLabel // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SynastryAshtaKootaResponse {

/// Per-factor scores, usually eight entries.
 List<SynastryKootaScoreResponse> get scores;/// Earned points across the factors, including fractional scores.
 num get total;/// Highest possible aggregate score, normally 36.
 num get maxTotal;
/// Create a copy of SynastryAshtaKootaResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryAshtaKootaResponseCopyWith<SynastryAshtaKootaResponse> get copyWith => _$SynastryAshtaKootaResponseCopyWithImpl<SynastryAshtaKootaResponse>(this as SynastryAshtaKootaResponse, _$identity);

  /// Serializes this SynastryAshtaKootaResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SynastryAshtaKootaResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryAshtaKootaResponse&&const DeepCollectionEquality().equals(other.scores, _this.scores)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.maxTotal, _this.maxTotal) || other.maxTotal == _this.maxTotal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SynastryAshtaKootaResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.scores),_this.total,_this.maxTotal);
}

@override
String toString() {
  final _this = this as SynastryAshtaKootaResponse;
  return 'SynastryAshtaKootaResponse(scores: ${_this.scores}, total: ${_this.total}, maxTotal: ${_this.maxTotal})';
}


}

/// @nodoc
abstract mixin class $SynastryAshtaKootaResponseCopyWith<$Res>  {
  factory $SynastryAshtaKootaResponseCopyWith(SynastryAshtaKootaResponse value, $Res Function(SynastryAshtaKootaResponse) _then) = _$SynastryAshtaKootaResponseCopyWithImpl;
@useResult
$Res call({
 List<SynastryKootaScoreResponse> scores, num total, num maxTotal
});




}
/// @nodoc
class _$SynastryAshtaKootaResponseCopyWithImpl<$Res>
    implements $SynastryAshtaKootaResponseCopyWith<$Res> {
  _$SynastryAshtaKootaResponseCopyWithImpl(this._self, this._then);

  final SynastryAshtaKootaResponse _self;
  final $Res Function(SynastryAshtaKootaResponse) _then;

/// Create a copy of SynastryAshtaKootaResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? scores = null,Object? total = null,Object? maxTotal = null,}) {
  return _then(SynastryAshtaKootaResponse(
scores: null == scores ? _self.scores : scores // ignore: cast_nullable_to_non_nullable
as List<SynastryKootaScoreResponse>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as num,maxTotal: null == maxTotal ? _self.maxTotal : maxTotal // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [SynastryAshtaKootaResponse].
extension SynastryAshtaKootaResponsePatterns on SynastryAshtaKootaResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryAshtaKootaResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryAshtaKootaResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryAshtaKootaResponse value)  $default,){
final _that = this;
switch (_that) {
case _SynastryAshtaKootaResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryAshtaKootaResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryAshtaKootaResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<SynastryKootaScoreResponse> scores,  num total,  num maxTotal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryAshtaKootaResponse() when $default != null:
return $default(_that.scores,_that.total,_that.maxTotal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<SynastryKootaScoreResponse> scores,  num total,  num maxTotal)  $default,) {final _that = this;
switch (_that) {
case _SynastryAshtaKootaResponse():
return $default(_that.scores,_that.total,_that.maxTotal);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<SynastryKootaScoreResponse> scores,  num total,  num maxTotal)?  $default,) {final _that = this;
switch (_that) {
case _SynastryAshtaKootaResponse() when $default != null:
return $default(_that.scores,_that.total,_that.maxTotal);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SynastryAshtaKootaResponse implements SynastryAshtaKootaResponse {
  const _SynastryAshtaKootaResponse({required  List<SynastryKootaScoreResponse> scores, required this.total, required this.maxTotal}): _scores = scores;
  factory _SynastryAshtaKootaResponse.fromJson(Map<String, dynamic> json) => _$SynastryAshtaKootaResponseFromJson(json);

/// Per-factor scores, usually eight entries.
 final  List<SynastryKootaScoreResponse> _scores;
/// Per-factor scores, usually eight entries.
@override List<SynastryKootaScoreResponse> get scores {
  if (_scores is EqualUnmodifiableListView) return _scores;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_scores);
}

/// Earned points across the factors, including fractional scores.
@override final  num total;
/// Highest possible aggregate score, normally 36.
@override final  num maxTotal;

/// Create a copy of SynastryAshtaKootaResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryAshtaKootaResponseCopyWith<_SynastryAshtaKootaResponse> get copyWith => __$SynastryAshtaKootaResponseCopyWithImpl<_SynastryAshtaKootaResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SynastryAshtaKootaResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryAshtaKootaResponse&&const DeepCollectionEquality().equals(other.scores, _scores)&&(identical(other.total, total) || other.total == total)&&(identical(other.maxTotal, maxTotal) || other.maxTotal == maxTotal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_scores),total,maxTotal);
}

@override
String toString() {
    return 'SynastryAshtaKootaResponse(scores: $scores, total: $total, maxTotal: $maxTotal)';
}


}

/// @nodoc
abstract mixin class _$SynastryAshtaKootaResponseCopyWith<$Res> implements $SynastryAshtaKootaResponseCopyWith<$Res> {
  factory _$SynastryAshtaKootaResponseCopyWith(_SynastryAshtaKootaResponse value, $Res Function(_SynastryAshtaKootaResponse) _then) = __$SynastryAshtaKootaResponseCopyWithImpl;
@override @useResult
$Res call({
 List<SynastryKootaScoreResponse> scores, num total, num maxTotal
});




}
/// @nodoc
class __$SynastryAshtaKootaResponseCopyWithImpl<$Res>
    implements _$SynastryAshtaKootaResponseCopyWith<$Res> {
  __$SynastryAshtaKootaResponseCopyWithImpl(this._self, this._then);

  final _SynastryAshtaKootaResponse _self;
  final $Res Function(_SynastryAshtaKootaResponse) _then;

/// Create a copy of SynastryAshtaKootaResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? scores = null,Object? total = null,Object? maxTotal = null,}) {
  return _then(_SynastryAshtaKootaResponse(
scores: null == scores ? _self._scores : scores // ignore: cast_nullable_to_non_nullable
as List<SynastryKootaScoreResponse>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as num,maxTotal: null == maxTotal ? _self.maxTotal : maxTotal // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}


/// @nodoc
mixin _$SynastryLagnaComparisonResponse {

/// Partner A rising sign; partner-added values map to a safe display-only
/// `unknown` value.
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign get signA;/// Partner B rising sign; partner-added values map to `unknown`.
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign get signB;/// Whether both rising signs match.
 bool get sameSign;/// Relationship between the two sign lords; unknown values fail fast.
 SynastryLordRelationship get lordRelationship;
/// Create a copy of SynastryLagnaComparisonResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryLagnaComparisonResponseCopyWith<SynastryLagnaComparisonResponse> get copyWith => _$SynastryLagnaComparisonResponseCopyWithImpl<SynastryLagnaComparisonResponse>(this as SynastryLagnaComparisonResponse, _$identity);

  /// Serializes this SynastryLagnaComparisonResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SynastryLagnaComparisonResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryLagnaComparisonResponse&&(identical(other.signA, _this.signA) || other.signA == _this.signA)&&(identical(other.signB, _this.signB) || other.signB == _this.signB)&&(identical(other.sameSign, _this.sameSign) || other.sameSign == _this.sameSign)&&(identical(other.lordRelationship, _this.lordRelationship) || other.lordRelationship == _this.lordRelationship));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SynastryLagnaComparisonResponse;
  return Object.hash(runtimeType,_this.signA,_this.signB,_this.sameSign,_this.lordRelationship);
}

@override
String toString() {
  final _this = this as SynastryLagnaComparisonResponse;
  return 'SynastryLagnaComparisonResponse(signA: ${_this.signA}, signB: ${_this.signB}, sameSign: ${_this.sameSign}, lordRelationship: ${_this.lordRelationship})';
}


}

/// @nodoc
abstract mixin class $SynastryLagnaComparisonResponseCopyWith<$Res>  {
  factory $SynastryLagnaComparisonResponseCopyWith(SynastryLagnaComparisonResponse value, $Res Function(SynastryLagnaComparisonResponse) _then) = _$SynastryLagnaComparisonResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign signA,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign signB, bool sameSign, SynastryLordRelationship lordRelationship
});




}
/// @nodoc
class _$SynastryLagnaComparisonResponseCopyWithImpl<$Res>
    implements $SynastryLagnaComparisonResponseCopyWith<$Res> {
  _$SynastryLagnaComparisonResponseCopyWithImpl(this._self, this._then);

  final SynastryLagnaComparisonResponse _self;
  final $Res Function(SynastryLagnaComparisonResponse) _then;

/// Create a copy of SynastryLagnaComparisonResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? signA = null,Object? signB = null,Object? sameSign = null,Object? lordRelationship = null,}) {
  return _then(SynastryLagnaComparisonResponse(
signA: null == signA ? _self.signA : signA // ignore: cast_nullable_to_non_nullable
as ZodiacSign,signB: null == signB ? _self.signB : signB // ignore: cast_nullable_to_non_nullable
as ZodiacSign,sameSign: null == sameSign ? _self.sameSign : sameSign // ignore: cast_nullable_to_non_nullable
as bool,lordRelationship: null == lordRelationship ? _self.lordRelationship : lordRelationship // ignore: cast_nullable_to_non_nullable
as SynastryLordRelationship,
  ));
}

}


/// Adds pattern-matching-related methods to [SynastryLagnaComparisonResponse].
extension SynastryLagnaComparisonResponsePatterns on SynastryLagnaComparisonResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryLagnaComparisonResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryLagnaComparisonResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryLagnaComparisonResponse value)  $default,){
final _that = this;
switch (_that) {
case _SynastryLagnaComparisonResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryLagnaComparisonResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryLagnaComparisonResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign signA, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign signB,  bool sameSign,  SynastryLordRelationship lordRelationship)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryLagnaComparisonResponse() when $default != null:
return $default(_that.signA,_that.signB,_that.sameSign,_that.lordRelationship);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign signA, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign signB,  bool sameSign,  SynastryLordRelationship lordRelationship)  $default,) {final _that = this;
switch (_that) {
case _SynastryLagnaComparisonResponse():
return $default(_that.signA,_that.signB,_that.sameSign,_that.lordRelationship);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign signA, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign signB,  bool sameSign,  SynastryLordRelationship lordRelationship)?  $default,) {final _that = this;
switch (_that) {
case _SynastryLagnaComparisonResponse() when $default != null:
return $default(_that.signA,_that.signB,_that.sameSign,_that.lordRelationship);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SynastryLagnaComparisonResponse implements SynastryLagnaComparisonResponse {
  const _SynastryLagnaComparisonResponse({@JsonKey(unknownEnumValue: ZodiacSign.unknown) required this.signA, @JsonKey(unknownEnumValue: ZodiacSign.unknown) required this.signB, required this.sameSign, required this.lordRelationship});
  factory _SynastryLagnaComparisonResponse.fromJson(Map<String, dynamic> json) => _$SynastryLagnaComparisonResponseFromJson(json);

/// Partner A rising sign; partner-added values map to a safe display-only
/// `unknown` value.
@override@JsonKey(unknownEnumValue: ZodiacSign.unknown) final  ZodiacSign signA;
/// Partner B rising sign; partner-added values map to `unknown`.
@override@JsonKey(unknownEnumValue: ZodiacSign.unknown) final  ZodiacSign signB;
/// Whether both rising signs match.
@override final  bool sameSign;
/// Relationship between the two sign lords; unknown values fail fast.
@override final  SynastryLordRelationship lordRelationship;

/// Create a copy of SynastryLagnaComparisonResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryLagnaComparisonResponseCopyWith<_SynastryLagnaComparisonResponse> get copyWith => __$SynastryLagnaComparisonResponseCopyWithImpl<_SynastryLagnaComparisonResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SynastryLagnaComparisonResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryLagnaComparisonResponse&&(identical(other.signA, signA) || other.signA == signA)&&(identical(other.signB, signB) || other.signB == signB)&&(identical(other.sameSign, sameSign) || other.sameSign == sameSign)&&(identical(other.lordRelationship, lordRelationship) || other.lordRelationship == lordRelationship));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,signA,signB,sameSign,lordRelationship);
}

@override
String toString() {
    return 'SynastryLagnaComparisonResponse(signA: $signA, signB: $signB, sameSign: $sameSign, lordRelationship: $lordRelationship)';
}


}

/// @nodoc
abstract mixin class _$SynastryLagnaComparisonResponseCopyWith<$Res> implements $SynastryLagnaComparisonResponseCopyWith<$Res> {
  factory _$SynastryLagnaComparisonResponseCopyWith(_SynastryLagnaComparisonResponse value, $Res Function(_SynastryLagnaComparisonResponse) _then) = __$SynastryLagnaComparisonResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign signA,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign signB, bool sameSign, SynastryLordRelationship lordRelationship
});




}
/// @nodoc
class __$SynastryLagnaComparisonResponseCopyWithImpl<$Res>
    implements _$SynastryLagnaComparisonResponseCopyWith<$Res> {
  __$SynastryLagnaComparisonResponseCopyWithImpl(this._self, this._then);

  final _SynastryLagnaComparisonResponse _self;
  final $Res Function(_SynastryLagnaComparisonResponse) _then;

/// Create a copy of SynastryLagnaComparisonResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? signA = null,Object? signB = null,Object? sameSign = null,Object? lordRelationship = null,}) {
  return _then(_SynastryLagnaComparisonResponse(
signA: null == signA ? _self.signA : signA // ignore: cast_nullable_to_non_nullable
as ZodiacSign,signB: null == signB ? _self.signB : signB // ignore: cast_nullable_to_non_nullable
as ZodiacSign,sameSign: null == sameSign ? _self.sameSign : sameSign // ignore: cast_nullable_to_non_nullable
as bool,lordRelationship: null == lordRelationship ? _self.lordRelationship : lordRelationship // ignore: cast_nullable_to_non_nullable
as SynastryLordRelationship,
  ));
}


}


/// @nodoc
mixin _$SynastryHouseOverlayResponse {

/// Planet whose house position is described. Partner-added planets map to
/// the display-only `unknown` fallback.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet get planet;/// `A` or `B`, owner of [planet]; unknown labels fail fast.
 SynastryPartnerLabel get ownerLabel;/// House in the other partner's chart, 1–12.
 int get houseInPartnerChart;
/// Create a copy of SynastryHouseOverlayResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryHouseOverlayResponseCopyWith<SynastryHouseOverlayResponse> get copyWith => _$SynastryHouseOverlayResponseCopyWithImpl<SynastryHouseOverlayResponse>(this as SynastryHouseOverlayResponse, _$identity);

  /// Serializes this SynastryHouseOverlayResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SynastryHouseOverlayResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryHouseOverlayResponse&&(identical(other.planet, _this.planet) || other.planet == _this.planet)&&(identical(other.ownerLabel, _this.ownerLabel) || other.ownerLabel == _this.ownerLabel)&&(identical(other.houseInPartnerChart, _this.houseInPartnerChart) || other.houseInPartnerChart == _this.houseInPartnerChart));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SynastryHouseOverlayResponse;
  return Object.hash(runtimeType,_this.planet,_this.ownerLabel,_this.houseInPartnerChart);
}

@override
String toString() {
  final _this = this as SynastryHouseOverlayResponse;
  return 'SynastryHouseOverlayResponse(planet: ${_this.planet}, ownerLabel: ${_this.ownerLabel}, houseInPartnerChart: ${_this.houseInPartnerChart})';
}


}

/// @nodoc
abstract mixin class $SynastryHouseOverlayResponseCopyWith<$Res>  {
  factory $SynastryHouseOverlayResponseCopyWith(SynastryHouseOverlayResponse value, $Res Function(SynastryHouseOverlayResponse) _then) = _$SynastryHouseOverlayResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet planet, SynastryPartnerLabel ownerLabel, int houseInPartnerChart
});




}
/// @nodoc
class _$SynastryHouseOverlayResponseCopyWithImpl<$Res>
    implements $SynastryHouseOverlayResponseCopyWith<$Res> {
  _$SynastryHouseOverlayResponseCopyWithImpl(this._self, this._then);

  final SynastryHouseOverlayResponse _self;
  final $Res Function(SynastryHouseOverlayResponse) _then;

/// Create a copy of SynastryHouseOverlayResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? planet = null,Object? ownerLabel = null,Object? houseInPartnerChart = null,}) {
  return _then(SynastryHouseOverlayResponse(
planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,ownerLabel: null == ownerLabel ? _self.ownerLabel : ownerLabel // ignore: cast_nullable_to_non_nullable
as SynastryPartnerLabel,houseInPartnerChart: null == houseInPartnerChart ? _self.houseInPartnerChart : houseInPartnerChart // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SynastryHouseOverlayResponse].
extension SynastryHouseOverlayResponsePatterns on SynastryHouseOverlayResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryHouseOverlayResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryHouseOverlayResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryHouseOverlayResponse value)  $default,){
final _that = this;
switch (_that) {
case _SynastryHouseOverlayResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryHouseOverlayResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryHouseOverlayResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet planet,  SynastryPartnerLabel ownerLabel,  int houseInPartnerChart)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryHouseOverlayResponse() when $default != null:
return $default(_that.planet,_that.ownerLabel,_that.houseInPartnerChart);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet planet,  SynastryPartnerLabel ownerLabel,  int houseInPartnerChart)  $default,) {final _that = this;
switch (_that) {
case _SynastryHouseOverlayResponse():
return $default(_that.planet,_that.ownerLabel,_that.houseInPartnerChart);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet planet,  SynastryPartnerLabel ownerLabel,  int houseInPartnerChart)?  $default,) {final _that = this;
switch (_that) {
case _SynastryHouseOverlayResponse() when $default != null:
return $default(_that.planet,_that.ownerLabel,_that.houseInPartnerChart);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SynastryHouseOverlayResponse implements SynastryHouseOverlayResponse {
  const _SynastryHouseOverlayResponse({@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) required this.planet, required this.ownerLabel, required this.houseInPartnerChart});
  factory _SynastryHouseOverlayResponse.fromJson(Map<String, dynamic> json) => _$SynastryHouseOverlayResponseFromJson(json);

/// Planet whose house position is described. Partner-added planets map to
/// the display-only `unknown` fallback.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet planet;
/// `A` or `B`, owner of [planet]; unknown labels fail fast.
@override final  SynastryPartnerLabel ownerLabel;
/// House in the other partner's chart, 1–12.
@override final  int houseInPartnerChart;

/// Create a copy of SynastryHouseOverlayResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryHouseOverlayResponseCopyWith<_SynastryHouseOverlayResponse> get copyWith => __$SynastryHouseOverlayResponseCopyWithImpl<_SynastryHouseOverlayResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SynastryHouseOverlayResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryHouseOverlayResponse&&(identical(other.planet, planet) || other.planet == planet)&&(identical(other.ownerLabel, ownerLabel) || other.ownerLabel == ownerLabel)&&(identical(other.houseInPartnerChart, houseInPartnerChart) || other.houseInPartnerChart == houseInPartnerChart));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,planet,ownerLabel,houseInPartnerChart);
}

@override
String toString() {
    return 'SynastryHouseOverlayResponse(planet: $planet, ownerLabel: $ownerLabel, houseInPartnerChart: $houseInPartnerChart)';
}


}

/// @nodoc
abstract mixin class _$SynastryHouseOverlayResponseCopyWith<$Res> implements $SynastryHouseOverlayResponseCopyWith<$Res> {
  factory _$SynastryHouseOverlayResponseCopyWith(_SynastryHouseOverlayResponse value, $Res Function(_SynastryHouseOverlayResponse) _then) = __$SynastryHouseOverlayResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet planet, SynastryPartnerLabel ownerLabel, int houseInPartnerChart
});




}
/// @nodoc
class __$SynastryHouseOverlayResponseCopyWithImpl<$Res>
    implements _$SynastryHouseOverlayResponseCopyWith<$Res> {
  __$SynastryHouseOverlayResponseCopyWithImpl(this._self, this._then);

  final _SynastryHouseOverlayResponse _self;
  final $Res Function(_SynastryHouseOverlayResponse) _then;

/// Create a copy of SynastryHouseOverlayResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? planet = null,Object? ownerLabel = null,Object? houseInPartnerChart = null,}) {
  return _then(_SynastryHouseOverlayResponse(
planet: null == planet ? _self.planet : planet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,ownerLabel: null == ownerLabel ? _self.ownerLabel : ownerLabel // ignore: cast_nullable_to_non_nullable
as SynastryPartnerLabel,houseInPartnerChart: null == houseInPartnerChart ? _self.houseInPartnerChart : houseInPartnerChart // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$SynastryCrossAspectResponse {

/// Aspect source planet; partner-added values map to `unknown`.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet get fromPlanet;/// `A` or `B` owning [fromPlanet]; unknown labels fail fast.
 SynastryPartnerLabel get fromOwner;/// Target house in the other chart.
 int get toHouseInOtherChart;/// `A` or `B` owning the target house; unknown labels fail fast.
 SynastryPartnerLabel get toOwner;/// Number of houses spanned by this aspect.
 int get houseCount;/// Engine-provided strength label.
 String get strength;
/// Create a copy of SynastryCrossAspectResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryCrossAspectResponseCopyWith<SynastryCrossAspectResponse> get copyWith => _$SynastryCrossAspectResponseCopyWithImpl<SynastryCrossAspectResponse>(this as SynastryCrossAspectResponse, _$identity);

  /// Serializes this SynastryCrossAspectResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SynastryCrossAspectResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryCrossAspectResponse&&(identical(other.fromPlanet, _this.fromPlanet) || other.fromPlanet == _this.fromPlanet)&&(identical(other.fromOwner, _this.fromOwner) || other.fromOwner == _this.fromOwner)&&(identical(other.toHouseInOtherChart, _this.toHouseInOtherChart) || other.toHouseInOtherChart == _this.toHouseInOtherChart)&&(identical(other.toOwner, _this.toOwner) || other.toOwner == _this.toOwner)&&(identical(other.houseCount, _this.houseCount) || other.houseCount == _this.houseCount)&&(identical(other.strength, _this.strength) || other.strength == _this.strength));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SynastryCrossAspectResponse;
  return Object.hash(runtimeType,_this.fromPlanet,_this.fromOwner,_this.toHouseInOtherChart,_this.toOwner,_this.houseCount,_this.strength);
}

@override
String toString() {
  final _this = this as SynastryCrossAspectResponse;
  return 'SynastryCrossAspectResponse(fromPlanet: ${_this.fromPlanet}, fromOwner: ${_this.fromOwner}, toHouseInOtherChart: ${_this.toHouseInOtherChart}, toOwner: ${_this.toOwner}, houseCount: ${_this.houseCount}, strength: ${_this.strength})';
}


}

/// @nodoc
abstract mixin class $SynastryCrossAspectResponseCopyWith<$Res>  {
  factory $SynastryCrossAspectResponseCopyWith(SynastryCrossAspectResponse value, $Res Function(SynastryCrossAspectResponse) _then) = _$SynastryCrossAspectResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet fromPlanet, SynastryPartnerLabel fromOwner, int toHouseInOtherChart, SynastryPartnerLabel toOwner, int houseCount, String strength
});




}
/// @nodoc
class _$SynastryCrossAspectResponseCopyWithImpl<$Res>
    implements $SynastryCrossAspectResponseCopyWith<$Res> {
  _$SynastryCrossAspectResponseCopyWithImpl(this._self, this._then);

  final SynastryCrossAspectResponse _self;
  final $Res Function(SynastryCrossAspectResponse) _then;

/// Create a copy of SynastryCrossAspectResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fromPlanet = null,Object? fromOwner = null,Object? toHouseInOtherChart = null,Object? toOwner = null,Object? houseCount = null,Object? strength = null,}) {
  return _then(SynastryCrossAspectResponse(
fromPlanet: null == fromPlanet ? _self.fromPlanet : fromPlanet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,fromOwner: null == fromOwner ? _self.fromOwner : fromOwner // ignore: cast_nullable_to_non_nullable
as SynastryPartnerLabel,toHouseInOtherChart: null == toHouseInOtherChart ? _self.toHouseInOtherChart : toHouseInOtherChart // ignore: cast_nullable_to_non_nullable
as int,toOwner: null == toOwner ? _self.toOwner : toOwner // ignore: cast_nullable_to_non_nullable
as SynastryPartnerLabel,houseCount: null == houseCount ? _self.houseCount : houseCount // ignore: cast_nullable_to_non_nullable
as int,strength: null == strength ? _self.strength : strength // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SynastryCrossAspectResponse].
extension SynastryCrossAspectResponsePatterns on SynastryCrossAspectResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryCrossAspectResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryCrossAspectResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryCrossAspectResponse value)  $default,){
final _that = this;
switch (_that) {
case _SynastryCrossAspectResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryCrossAspectResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryCrossAspectResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet fromPlanet,  SynastryPartnerLabel fromOwner,  int toHouseInOtherChart,  SynastryPartnerLabel toOwner,  int houseCount,  String strength)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryCrossAspectResponse() when $default != null:
return $default(_that.fromPlanet,_that.fromOwner,_that.toHouseInOtherChart,_that.toOwner,_that.houseCount,_that.strength);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet fromPlanet,  SynastryPartnerLabel fromOwner,  int toHouseInOtherChart,  SynastryPartnerLabel toOwner,  int houseCount,  String strength)  $default,) {final _that = this;
switch (_that) {
case _SynastryCrossAspectResponse():
return $default(_that.fromPlanet,_that.fromOwner,_that.toHouseInOtherChart,_that.toOwner,_that.houseCount,_that.strength);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet fromPlanet,  SynastryPartnerLabel fromOwner,  int toHouseInOtherChart,  SynastryPartnerLabel toOwner,  int houseCount,  String strength)?  $default,) {final _that = this;
switch (_that) {
case _SynastryCrossAspectResponse() when $default != null:
return $default(_that.fromPlanet,_that.fromOwner,_that.toHouseInOtherChart,_that.toOwner,_that.houseCount,_that.strength);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SynastryCrossAspectResponse implements SynastryCrossAspectResponse {
  const _SynastryCrossAspectResponse({@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) required this.fromPlanet, required this.fromOwner, required this.toHouseInOtherChart, required this.toOwner, required this.houseCount, required this.strength});
  factory _SynastryCrossAspectResponse.fromJson(Map<String, dynamic> json) => _$SynastryCrossAspectResponseFromJson(json);

/// Aspect source planet; partner-added values map to `unknown`.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet fromPlanet;
/// `A` or `B` owning [fromPlanet]; unknown labels fail fast.
@override final  SynastryPartnerLabel fromOwner;
/// Target house in the other chart.
@override final  int toHouseInOtherChart;
/// `A` or `B` owning the target house; unknown labels fail fast.
@override final  SynastryPartnerLabel toOwner;
/// Number of houses spanned by this aspect.
@override final  int houseCount;
/// Engine-provided strength label.
@override final  String strength;

/// Create a copy of SynastryCrossAspectResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryCrossAspectResponseCopyWith<_SynastryCrossAspectResponse> get copyWith => __$SynastryCrossAspectResponseCopyWithImpl<_SynastryCrossAspectResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SynastryCrossAspectResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryCrossAspectResponse&&(identical(other.fromPlanet, fromPlanet) || other.fromPlanet == fromPlanet)&&(identical(other.fromOwner, fromOwner) || other.fromOwner == fromOwner)&&(identical(other.toHouseInOtherChart, toHouseInOtherChart) || other.toHouseInOtherChart == toHouseInOtherChart)&&(identical(other.toOwner, toOwner) || other.toOwner == toOwner)&&(identical(other.houseCount, houseCount) || other.houseCount == houseCount)&&(identical(other.strength, strength) || other.strength == strength));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,fromPlanet,fromOwner,toHouseInOtherChart,toOwner,houseCount,strength);
}

@override
String toString() {
    return 'SynastryCrossAspectResponse(fromPlanet: $fromPlanet, fromOwner: $fromOwner, toHouseInOtherChart: $toHouseInOtherChart, toOwner: $toOwner, houseCount: $houseCount, strength: $strength)';
}


}

/// @nodoc
abstract mixin class _$SynastryCrossAspectResponseCopyWith<$Res> implements $SynastryCrossAspectResponseCopyWith<$Res> {
  factory _$SynastryCrossAspectResponseCopyWith(_SynastryCrossAspectResponse value, $Res Function(_SynastryCrossAspectResponse) _then) = __$SynastryCrossAspectResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet fromPlanet, SynastryPartnerLabel fromOwner, int toHouseInOtherChart, SynastryPartnerLabel toOwner, int houseCount, String strength
});




}
/// @nodoc
class __$SynastryCrossAspectResponseCopyWithImpl<$Res>
    implements _$SynastryCrossAspectResponseCopyWith<$Res> {
  __$SynastryCrossAspectResponseCopyWithImpl(this._self, this._then);

  final _SynastryCrossAspectResponse _self;
  final $Res Function(_SynastryCrossAspectResponse) _then;

/// Create a copy of SynastryCrossAspectResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fromPlanet = null,Object? fromOwner = null,Object? toHouseInOtherChart = null,Object? toOwner = null,Object? houseCount = null,Object? strength = null,}) {
  return _then(_SynastryCrossAspectResponse(
fromPlanet: null == fromPlanet ? _self.fromPlanet : fromPlanet // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,fromOwner: null == fromOwner ? _self.fromOwner : fromOwner // ignore: cast_nullable_to_non_nullable
as SynastryPartnerLabel,toHouseInOtherChart: null == toHouseInOtherChart ? _self.toHouseInOtherChart : toHouseInOtherChart // ignore: cast_nullable_to_non_nullable
as int,toOwner: null == toOwner ? _self.toOwner : toOwner // ignore: cast_nullable_to_non_nullable
as SynastryPartnerLabel,houseCount: null == houseCount ? _self.houseCount : houseCount // ignore: cast_nullable_to_non_nullable
as int,strength: null == strength ? _self.strength : strength // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SynastryTightConjunctionResponse {

/// Planet from partner A; partner-added values map to `unknown`.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet get planetA;/// Planet from partner B; partner-added values map to `unknown`.
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet get planetB;/// Sign containing the conjunction; partner-added values map to `unknown`.
@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign get sign;/// Separation between planets in degrees.
 double get orbDegrees;
/// Create a copy of SynastryTightConjunctionResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryTightConjunctionResponseCopyWith<SynastryTightConjunctionResponse> get copyWith => _$SynastryTightConjunctionResponseCopyWithImpl<SynastryTightConjunctionResponse>(this as SynastryTightConjunctionResponse, _$identity);

  /// Serializes this SynastryTightConjunctionResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SynastryTightConjunctionResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryTightConjunctionResponse&&(identical(other.planetA, _this.planetA) || other.planetA == _this.planetA)&&(identical(other.planetB, _this.planetB) || other.planetB == _this.planetB)&&(identical(other.sign, _this.sign) || other.sign == _this.sign)&&(identical(other.orbDegrees, _this.orbDegrees) || other.orbDegrees == _this.orbDegrees));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SynastryTightConjunctionResponse;
  return Object.hash(runtimeType,_this.planetA,_this.planetB,_this.sign,_this.orbDegrees);
}

@override
String toString() {
  final _this = this as SynastryTightConjunctionResponse;
  return 'SynastryTightConjunctionResponse(planetA: ${_this.planetA}, planetB: ${_this.planetB}, sign: ${_this.sign}, orbDegrees: ${_this.orbDegrees})';
}


}

/// @nodoc
abstract mixin class $SynastryTightConjunctionResponseCopyWith<$Res>  {
  factory $SynastryTightConjunctionResponseCopyWith(SynastryTightConjunctionResponse value, $Res Function(SynastryTightConjunctionResponse) _then) = _$SynastryTightConjunctionResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet planetA,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet planetB,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign sign, double orbDegrees
});




}
/// @nodoc
class _$SynastryTightConjunctionResponseCopyWithImpl<$Res>
    implements $SynastryTightConjunctionResponseCopyWith<$Res> {
  _$SynastryTightConjunctionResponseCopyWithImpl(this._self, this._then);

  final SynastryTightConjunctionResponse _self;
  final $Res Function(SynastryTightConjunctionResponse) _then;

/// Create a copy of SynastryTightConjunctionResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? planetA = null,Object? planetB = null,Object? sign = null,Object? orbDegrees = null,}) {
  return _then(SynastryTightConjunctionResponse(
planetA: null == planetA ? _self.planetA : planetA // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,planetB: null == planetB ? _self.planetB : planetB // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign,orbDegrees: null == orbDegrees ? _self.orbDegrees : orbDegrees // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [SynastryTightConjunctionResponse].
extension SynastryTightConjunctionResponsePatterns on SynastryTightConjunctionResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryTightConjunctionResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryTightConjunctionResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryTightConjunctionResponse value)  $default,){
final _that = this;
switch (_that) {
case _SynastryTightConjunctionResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryTightConjunctionResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryTightConjunctionResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet planetA, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet planetB, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign sign,  double orbDegrees)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryTightConjunctionResponse() when $default != null:
return $default(_that.planetA,_that.planetB,_that.sign,_that.orbDegrees);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet planetA, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet planetB, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign sign,  double orbDegrees)  $default,) {final _that = this;
switch (_that) {
case _SynastryTightConjunctionResponse():
return $default(_that.planetA,_that.planetB,_that.sign,_that.orbDegrees);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet planetA, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown)  AstrologyPlanet planetB, @JsonKey(unknownEnumValue: ZodiacSign.unknown)  ZodiacSign sign,  double orbDegrees)?  $default,) {final _that = this;
switch (_that) {
case _SynastryTightConjunctionResponse() when $default != null:
return $default(_that.planetA,_that.planetB,_that.sign,_that.orbDegrees);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SynastryTightConjunctionResponse implements SynastryTightConjunctionResponse {
  const _SynastryTightConjunctionResponse({@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) required this.planetA, @JsonKey(unknownEnumValue: AstrologyPlanet.unknown) required this.planetB, @JsonKey(unknownEnumValue: ZodiacSign.unknown) required this.sign, required this.orbDegrees});
  factory _SynastryTightConjunctionResponse.fromJson(Map<String, dynamic> json) => _$SynastryTightConjunctionResponseFromJson(json);

/// Planet from partner A; partner-added values map to `unknown`.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet planetA;
/// Planet from partner B; partner-added values map to `unknown`.
@override@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) final  AstrologyPlanet planetB;
/// Sign containing the conjunction; partner-added values map to `unknown`.
@override@JsonKey(unknownEnumValue: ZodiacSign.unknown) final  ZodiacSign sign;
/// Separation between planets in degrees.
@override final  double orbDegrees;

/// Create a copy of SynastryTightConjunctionResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryTightConjunctionResponseCopyWith<_SynastryTightConjunctionResponse> get copyWith => __$SynastryTightConjunctionResponseCopyWithImpl<_SynastryTightConjunctionResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SynastryTightConjunctionResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryTightConjunctionResponse&&(identical(other.planetA, planetA) || other.planetA == planetA)&&(identical(other.planetB, planetB) || other.planetB == planetB)&&(identical(other.sign, sign) || other.sign == sign)&&(identical(other.orbDegrees, orbDegrees) || other.orbDegrees == orbDegrees));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,planetA,planetB,sign,orbDegrees);
}

@override
String toString() {
    return 'SynastryTightConjunctionResponse(planetA: $planetA, planetB: $planetB, sign: $sign, orbDegrees: $orbDegrees)';
}


}

/// @nodoc
abstract mixin class _$SynastryTightConjunctionResponseCopyWith<$Res> implements $SynastryTightConjunctionResponseCopyWith<$Res> {
  factory _$SynastryTightConjunctionResponseCopyWith(_SynastryTightConjunctionResponse value, $Res Function(_SynastryTightConjunctionResponse) _then) = __$SynastryTightConjunctionResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet planetA,@JsonKey(unknownEnumValue: AstrologyPlanet.unknown) AstrologyPlanet planetB,@JsonKey(unknownEnumValue: ZodiacSign.unknown) ZodiacSign sign, double orbDegrees
});




}
/// @nodoc
class __$SynastryTightConjunctionResponseCopyWithImpl<$Res>
    implements _$SynastryTightConjunctionResponseCopyWith<$Res> {
  __$SynastryTightConjunctionResponseCopyWithImpl(this._self, this._then);

  final _SynastryTightConjunctionResponse _self;
  final $Res Function(_SynastryTightConjunctionResponse) _then;

/// Create a copy of SynastryTightConjunctionResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? planetA = null,Object? planetB = null,Object? sign = null,Object? orbDegrees = null,}) {
  return _then(_SynastryTightConjunctionResponse(
planetA: null == planetA ? _self.planetA : planetA // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,planetB: null == planetB ? _self.planetB : planetB // ignore: cast_nullable_to_non_nullable
as AstrologyPlanet,sign: null == sign ? _self.sign : sign // ignore: cast_nullable_to_non_nullable
as ZodiacSign,orbDegrees: null == orbDegrees ? _self.orbDegrees : orbDegrees // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$SynastryFactsResponse {

/// Planet-to-house overlays between charts.
 List<SynastryHouseOverlayResponse> get houseOverlay;/// Cross-chart aspect facts.
 List<SynastryCrossAspectResponse> get crossAspects;/// Close planetary conjunctions.
 List<SynastryTightConjunctionResponse> get tightConjunctions;/// Rising-sign relationship; absent from the Free preview projection.
 SynastryLagnaComparisonResponse? get lagnaComparison;
/// Create a copy of SynastryFactsResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryFactsResponseCopyWith<SynastryFactsResponse> get copyWith => _$SynastryFactsResponseCopyWithImpl<SynastryFactsResponse>(this as SynastryFactsResponse, _$identity);

  /// Serializes this SynastryFactsResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SynastryFactsResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryFactsResponse&&const DeepCollectionEquality().equals(other.houseOverlay, _this.houseOverlay)&&const DeepCollectionEquality().equals(other.crossAspects, _this.crossAspects)&&const DeepCollectionEquality().equals(other.tightConjunctions, _this.tightConjunctions)&&(identical(other.lagnaComparison, _this.lagnaComparison) || other.lagnaComparison == _this.lagnaComparison));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SynastryFactsResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.houseOverlay),const DeepCollectionEquality().hash(_this.crossAspects),const DeepCollectionEquality().hash(_this.tightConjunctions),_this.lagnaComparison);
}

@override
String toString() {
  final _this = this as SynastryFactsResponse;
  return 'SynastryFactsResponse(houseOverlay: ${_this.houseOverlay}, crossAspects: ${_this.crossAspects}, tightConjunctions: ${_this.tightConjunctions}, lagnaComparison: ${_this.lagnaComparison})';
}


}

/// @nodoc
abstract mixin class $SynastryFactsResponseCopyWith<$Res>  {
  factory $SynastryFactsResponseCopyWith(SynastryFactsResponse value, $Res Function(SynastryFactsResponse) _then) = _$SynastryFactsResponseCopyWithImpl;
@useResult
$Res call({
 List<SynastryHouseOverlayResponse> houseOverlay, List<SynastryCrossAspectResponse> crossAspects, List<SynastryTightConjunctionResponse> tightConjunctions, SynastryLagnaComparisonResponse? lagnaComparison
});


$SynastryLagnaComparisonResponseCopyWith<$Res>? get lagnaComparison;

}
/// @nodoc
class _$SynastryFactsResponseCopyWithImpl<$Res>
    implements $SynastryFactsResponseCopyWith<$Res> {
  _$SynastryFactsResponseCopyWithImpl(this._self, this._then);

  final SynastryFactsResponse _self;
  final $Res Function(SynastryFactsResponse) _then;

/// Create a copy of SynastryFactsResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? houseOverlay = null,Object? crossAspects = null,Object? tightConjunctions = null,Object? lagnaComparison = freezed,}) {
  return _then(SynastryFactsResponse(
houseOverlay: null == houseOverlay ? _self.houseOverlay : houseOverlay // ignore: cast_nullable_to_non_nullable
as List<SynastryHouseOverlayResponse>,crossAspects: null == crossAspects ? _self.crossAspects : crossAspects // ignore: cast_nullable_to_non_nullable
as List<SynastryCrossAspectResponse>,tightConjunctions: null == tightConjunctions ? _self.tightConjunctions : tightConjunctions // ignore: cast_nullable_to_non_nullable
as List<SynastryTightConjunctionResponse>,lagnaComparison: freezed == lagnaComparison ? _self.lagnaComparison : lagnaComparison // ignore: cast_nullable_to_non_nullable
as SynastryLagnaComparisonResponse?,
  ));
}
/// Create a copy of SynastryFactsResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SynastryLagnaComparisonResponseCopyWith<$Res>? get lagnaComparison {
    if (_self.lagnaComparison == null) {
    return null;
  }

  return $SynastryLagnaComparisonResponseCopyWith<$Res>(_self.lagnaComparison!, (value) {
    return _then(_self.copyWith(lagnaComparison: value));
  });
}
}


/// Adds pattern-matching-related methods to [SynastryFactsResponse].
extension SynastryFactsResponsePatterns on SynastryFactsResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryFactsResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryFactsResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryFactsResponse value)  $default,){
final _that = this;
switch (_that) {
case _SynastryFactsResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryFactsResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryFactsResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<SynastryHouseOverlayResponse> houseOverlay,  List<SynastryCrossAspectResponse> crossAspects,  List<SynastryTightConjunctionResponse> tightConjunctions,  SynastryLagnaComparisonResponse? lagnaComparison)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryFactsResponse() when $default != null:
return $default(_that.houseOverlay,_that.crossAspects,_that.tightConjunctions,_that.lagnaComparison);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<SynastryHouseOverlayResponse> houseOverlay,  List<SynastryCrossAspectResponse> crossAspects,  List<SynastryTightConjunctionResponse> tightConjunctions,  SynastryLagnaComparisonResponse? lagnaComparison)  $default,) {final _that = this;
switch (_that) {
case _SynastryFactsResponse():
return $default(_that.houseOverlay,_that.crossAspects,_that.tightConjunctions,_that.lagnaComparison);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<SynastryHouseOverlayResponse> houseOverlay,  List<SynastryCrossAspectResponse> crossAspects,  List<SynastryTightConjunctionResponse> tightConjunctions,  SynastryLagnaComparisonResponse? lagnaComparison)?  $default,) {final _that = this;
switch (_that) {
case _SynastryFactsResponse() when $default != null:
return $default(_that.houseOverlay,_that.crossAspects,_that.tightConjunctions,_that.lagnaComparison);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SynastryFactsResponse implements SynastryFactsResponse {
  const _SynastryFactsResponse({required  List<SynastryHouseOverlayResponse> houseOverlay, required  List<SynastryCrossAspectResponse> crossAspects, required  List<SynastryTightConjunctionResponse> tightConjunctions, this.lagnaComparison}): _houseOverlay = houseOverlay,_crossAspects = crossAspects,_tightConjunctions = tightConjunctions;
  factory _SynastryFactsResponse.fromJson(Map<String, dynamic> json) => _$SynastryFactsResponseFromJson(json);

/// Planet-to-house overlays between charts.
 final  List<SynastryHouseOverlayResponse> _houseOverlay;
/// Planet-to-house overlays between charts.
@override List<SynastryHouseOverlayResponse> get houseOverlay {
  if (_houseOverlay is EqualUnmodifiableListView) return _houseOverlay;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_houseOverlay);
}

/// Cross-chart aspect facts.
 final  List<SynastryCrossAspectResponse> _crossAspects;
/// Cross-chart aspect facts.
@override List<SynastryCrossAspectResponse> get crossAspects {
  if (_crossAspects is EqualUnmodifiableListView) return _crossAspects;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_crossAspects);
}

/// Close planetary conjunctions.
 final  List<SynastryTightConjunctionResponse> _tightConjunctions;
/// Close planetary conjunctions.
@override List<SynastryTightConjunctionResponse> get tightConjunctions {
  if (_tightConjunctions is EqualUnmodifiableListView) return _tightConjunctions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tightConjunctions);
}

/// Rising-sign relationship; absent from the Free preview projection.
@override final  SynastryLagnaComparisonResponse? lagnaComparison;

/// Create a copy of SynastryFactsResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryFactsResponseCopyWith<_SynastryFactsResponse> get copyWith => __$SynastryFactsResponseCopyWithImpl<_SynastryFactsResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SynastryFactsResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryFactsResponse&&const DeepCollectionEquality().equals(other.houseOverlay, _houseOverlay)&&const DeepCollectionEquality().equals(other.crossAspects, _crossAspects)&&const DeepCollectionEquality().equals(other.tightConjunctions, _tightConjunctions)&&(identical(other.lagnaComparison, lagnaComparison) || other.lagnaComparison == lagnaComparison));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_houseOverlay),const DeepCollectionEquality().hash(_crossAspects),const DeepCollectionEquality().hash(_tightConjunctions),lagnaComparison);
}

@override
String toString() {
    return 'SynastryFactsResponse(houseOverlay: $houseOverlay, crossAspects: $crossAspects, tightConjunctions: $tightConjunctions, lagnaComparison: $lagnaComparison)';
}


}

/// @nodoc
abstract mixin class _$SynastryFactsResponseCopyWith<$Res> implements $SynastryFactsResponseCopyWith<$Res> {
  factory _$SynastryFactsResponseCopyWith(_SynastryFactsResponse value, $Res Function(_SynastryFactsResponse) _then) = __$SynastryFactsResponseCopyWithImpl;
@override @useResult
$Res call({
 List<SynastryHouseOverlayResponse> houseOverlay, List<SynastryCrossAspectResponse> crossAspects, List<SynastryTightConjunctionResponse> tightConjunctions, SynastryLagnaComparisonResponse? lagnaComparison
});


@override $SynastryLagnaComparisonResponseCopyWith<$Res>? get lagnaComparison;

}
/// @nodoc
class __$SynastryFactsResponseCopyWithImpl<$Res>
    implements _$SynastryFactsResponseCopyWith<$Res> {
  __$SynastryFactsResponseCopyWithImpl(this._self, this._then);

  final _SynastryFactsResponse _self;
  final $Res Function(_SynastryFactsResponse) _then;

/// Create a copy of SynastryFactsResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? houseOverlay = null,Object? crossAspects = null,Object? tightConjunctions = null,Object? lagnaComparison = freezed,}) {
  return _then(_SynastryFactsResponse(
houseOverlay: null == houseOverlay ? _self._houseOverlay : houseOverlay // ignore: cast_nullable_to_non_nullable
as List<SynastryHouseOverlayResponse>,crossAspects: null == crossAspects ? _self._crossAspects : crossAspects // ignore: cast_nullable_to_non_nullable
as List<SynastryCrossAspectResponse>,tightConjunctions: null == tightConjunctions ? _self._tightConjunctions : tightConjunctions // ignore: cast_nullable_to_non_nullable
as List<SynastryTightConjunctionResponse>,lagnaComparison: freezed == lagnaComparison ? _self.lagnaComparison : lagnaComparison // ignore: cast_nullable_to_non_nullable
as SynastryLagnaComparisonResponse?,
  ));
}

/// Create a copy of SynastryFactsResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SynastryLagnaComparisonResponseCopyWith<$Res>? get lagnaComparison {
    if (_self.lagnaComparison == null) {
    return null;
  }

  return $SynastryLagnaComparisonResponseCopyWith<$Res>(_self.lagnaComparison!, (value) {
    return _then(_self.copyWith(lagnaComparison: value));
  });
}
}


/// @nodoc
mixin _$SynastryBirthInfoResponse {

/// Calendar birth date in `YYYY-MM-DD`.
 String get date;/// Birth wall-clock time in `HH:mm:ss`.
 String get time;/// Name of the birth location.
 String get place;/// Birth latitude, decimal degrees.
 double get latitude;/// Birth longitude, decimal degrees.
 double get longitude;/// IANA timezone at birth.
 String get timezone;
/// Create a copy of SynastryBirthInfoResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryBirthInfoResponseCopyWith<SynastryBirthInfoResponse> get copyWith => _$SynastryBirthInfoResponseCopyWithImpl<SynastryBirthInfoResponse>(this as SynastryBirthInfoResponse, _$identity);

  /// Serializes this SynastryBirthInfoResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SynastryBirthInfoResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryBirthInfoResponse&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.time, _this.time) || other.time == _this.time)&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SynastryBirthInfoResponse;
  return Object.hash(runtimeType,_this.date,_this.time,_this.place,_this.latitude,_this.longitude,_this.timezone);
}

@override
String toString() {
  final _this = this as SynastryBirthInfoResponse;
  return 'SynastryBirthInfoResponse(date: ${_this.date}, time: ${_this.time}, place: ${_this.place}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, timezone: ${_this.timezone})';
}


}

/// @nodoc
abstract mixin class $SynastryBirthInfoResponseCopyWith<$Res>  {
  factory $SynastryBirthInfoResponseCopyWith(SynastryBirthInfoResponse value, $Res Function(SynastryBirthInfoResponse) _then) = _$SynastryBirthInfoResponseCopyWithImpl;
@useResult
$Res call({
 String date, String time, String place, double latitude, double longitude, String timezone
});




}
/// @nodoc
class _$SynastryBirthInfoResponseCopyWithImpl<$Res>
    implements $SynastryBirthInfoResponseCopyWith<$Res> {
  _$SynastryBirthInfoResponseCopyWithImpl(this._self, this._then);

  final SynastryBirthInfoResponse _self;
  final $Res Function(SynastryBirthInfoResponse) _then;

/// Create a copy of SynastryBirthInfoResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? time = null,Object? place = null,Object? latitude = null,Object? longitude = null,Object? timezone = null,}) {
  return _then(SynastryBirthInfoResponse(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SynastryBirthInfoResponse].
extension SynastryBirthInfoResponsePatterns on SynastryBirthInfoResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryBirthInfoResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryBirthInfoResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryBirthInfoResponse value)  $default,){
final _that = this;
switch (_that) {
case _SynastryBirthInfoResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryBirthInfoResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryBirthInfoResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date,  String time,  String place,  double latitude,  double longitude,  String timezone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryBirthInfoResponse() when $default != null:
return $default(_that.date,_that.time,_that.place,_that.latitude,_that.longitude,_that.timezone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date,  String time,  String place,  double latitude,  double longitude,  String timezone)  $default,) {final _that = this;
switch (_that) {
case _SynastryBirthInfoResponse():
return $default(_that.date,_that.time,_that.place,_that.latitude,_that.longitude,_that.timezone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date,  String time,  String place,  double latitude,  double longitude,  String timezone)?  $default,) {final _that = this;
switch (_that) {
case _SynastryBirthInfoResponse() when $default != null:
return $default(_that.date,_that.time,_that.place,_that.latitude,_that.longitude,_that.timezone);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SynastryBirthInfoResponse implements SynastryBirthInfoResponse {
  const _SynastryBirthInfoResponse({required this.date, required this.time, required this.place, required this.latitude, required this.longitude, required this.timezone});
  factory _SynastryBirthInfoResponse.fromJson(Map<String, dynamic> json) => _$SynastryBirthInfoResponseFromJson(json);

/// Calendar birth date in `YYYY-MM-DD`.
@override final  String date;
/// Birth wall-clock time in `HH:mm:ss`.
@override final  String time;
/// Name of the birth location.
@override final  String place;
/// Birth latitude, decimal degrees.
@override final  double latitude;
/// Birth longitude, decimal degrees.
@override final  double longitude;
/// IANA timezone at birth.
@override final  String timezone;

/// Create a copy of SynastryBirthInfoResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryBirthInfoResponseCopyWith<_SynastryBirthInfoResponse> get copyWith => __$SynastryBirthInfoResponseCopyWithImpl<_SynastryBirthInfoResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SynastryBirthInfoResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryBirthInfoResponse&&(identical(other.date, date) || other.date == date)&&(identical(other.time, time) || other.time == time)&&(identical(other.place, place) || other.place == place)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.timezone, timezone) || other.timezone == timezone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,time,place,latitude,longitude,timezone);
}

@override
String toString() {
    return 'SynastryBirthInfoResponse(date: $date, time: $time, place: $place, latitude: $latitude, longitude: $longitude, timezone: $timezone)';
}


}

/// @nodoc
abstract mixin class _$SynastryBirthInfoResponseCopyWith<$Res> implements $SynastryBirthInfoResponseCopyWith<$Res> {
  factory _$SynastryBirthInfoResponseCopyWith(_SynastryBirthInfoResponse value, $Res Function(_SynastryBirthInfoResponse) _then) = __$SynastryBirthInfoResponseCopyWithImpl;
@override @useResult
$Res call({
 String date, String time, String place, double latitude, double longitude, String timezone
});




}
/// @nodoc
class __$SynastryBirthInfoResponseCopyWithImpl<$Res>
    implements _$SynastryBirthInfoResponseCopyWith<$Res> {
  __$SynastryBirthInfoResponseCopyWithImpl(this._self, this._then);

  final _SynastryBirthInfoResponse _self;
  final $Res Function(_SynastryBirthInfoResponse) _then;

/// Create a copy of SynastryBirthInfoResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? time = null,Object? place = null,Object? latitude = null,Object? longitude = null,Object? timezone = null,}) {
  return _then(_SynastryBirthInfoResponse(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SynastryPartnerInfoResponse {

/// Engine's birth details for one partner.
 SynastryBirthInfoResponse get birthInfo;/// Rising sign computed for this partner.
 String get ascSign;
/// Create a copy of SynastryPartnerInfoResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryPartnerInfoResponseCopyWith<SynastryPartnerInfoResponse> get copyWith => _$SynastryPartnerInfoResponseCopyWithImpl<SynastryPartnerInfoResponse>(this as SynastryPartnerInfoResponse, _$identity);

  /// Serializes this SynastryPartnerInfoResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SynastryPartnerInfoResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryPartnerInfoResponse&&(identical(other.birthInfo, _this.birthInfo) || other.birthInfo == _this.birthInfo)&&(identical(other.ascSign, _this.ascSign) || other.ascSign == _this.ascSign));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SynastryPartnerInfoResponse;
  return Object.hash(runtimeType,_this.birthInfo,_this.ascSign);
}

@override
String toString() {
  final _this = this as SynastryPartnerInfoResponse;
  return 'SynastryPartnerInfoResponse(birthInfo: ${_this.birthInfo}, ascSign: ${_this.ascSign})';
}


}

/// @nodoc
abstract mixin class $SynastryPartnerInfoResponseCopyWith<$Res>  {
  factory $SynastryPartnerInfoResponseCopyWith(SynastryPartnerInfoResponse value, $Res Function(SynastryPartnerInfoResponse) _then) = _$SynastryPartnerInfoResponseCopyWithImpl;
@useResult
$Res call({
 SynastryBirthInfoResponse birthInfo, String ascSign
});


$SynastryBirthInfoResponseCopyWith<$Res> get birthInfo;

}
/// @nodoc
class _$SynastryPartnerInfoResponseCopyWithImpl<$Res>
    implements $SynastryPartnerInfoResponseCopyWith<$Res> {
  _$SynastryPartnerInfoResponseCopyWithImpl(this._self, this._then);

  final SynastryPartnerInfoResponse _self;
  final $Res Function(SynastryPartnerInfoResponse) _then;

/// Create a copy of SynastryPartnerInfoResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? birthInfo = null,Object? ascSign = null,}) {
  return _then(SynastryPartnerInfoResponse(
birthInfo: null == birthInfo ? _self.birthInfo : birthInfo // ignore: cast_nullable_to_non_nullable
as SynastryBirthInfoResponse,ascSign: null == ascSign ? _self.ascSign : ascSign // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of SynastryPartnerInfoResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SynastryBirthInfoResponseCopyWith<$Res> get birthInfo {
  
  return $SynastryBirthInfoResponseCopyWith<$Res>(_self.birthInfo, (value) {
    return _then(_self.copyWith(birthInfo: value));
  });
}
}


/// Adds pattern-matching-related methods to [SynastryPartnerInfoResponse].
extension SynastryPartnerInfoResponsePatterns on SynastryPartnerInfoResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryPartnerInfoResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryPartnerInfoResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryPartnerInfoResponse value)  $default,){
final _that = this;
switch (_that) {
case _SynastryPartnerInfoResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryPartnerInfoResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryPartnerInfoResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SynastryBirthInfoResponse birthInfo,  String ascSign)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryPartnerInfoResponse() when $default != null:
return $default(_that.birthInfo,_that.ascSign);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SynastryBirthInfoResponse birthInfo,  String ascSign)  $default,) {final _that = this;
switch (_that) {
case _SynastryPartnerInfoResponse():
return $default(_that.birthInfo,_that.ascSign);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SynastryBirthInfoResponse birthInfo,  String ascSign)?  $default,) {final _that = this;
switch (_that) {
case _SynastryPartnerInfoResponse() when $default != null:
return $default(_that.birthInfo,_that.ascSign);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SynastryPartnerInfoResponse implements SynastryPartnerInfoResponse {
  const _SynastryPartnerInfoResponse({required this.birthInfo, required this.ascSign});
  factory _SynastryPartnerInfoResponse.fromJson(Map<String, dynamic> json) => _$SynastryPartnerInfoResponseFromJson(json);

/// Engine's birth details for one partner.
@override final  SynastryBirthInfoResponse birthInfo;
/// Rising sign computed for this partner.
@override final  String ascSign;

/// Create a copy of SynastryPartnerInfoResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryPartnerInfoResponseCopyWith<_SynastryPartnerInfoResponse> get copyWith => __$SynastryPartnerInfoResponseCopyWithImpl<_SynastryPartnerInfoResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SynastryPartnerInfoResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryPartnerInfoResponse&&(identical(other.birthInfo, birthInfo) || other.birthInfo == birthInfo)&&(identical(other.ascSign, ascSign) || other.ascSign == ascSign));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,birthInfo,ascSign);
}

@override
String toString() {
    return 'SynastryPartnerInfoResponse(birthInfo: $birthInfo, ascSign: $ascSign)';
}


}

/// @nodoc
abstract mixin class _$SynastryPartnerInfoResponseCopyWith<$Res> implements $SynastryPartnerInfoResponseCopyWith<$Res> {
  factory _$SynastryPartnerInfoResponseCopyWith(_SynastryPartnerInfoResponse value, $Res Function(_SynastryPartnerInfoResponse) _then) = __$SynastryPartnerInfoResponseCopyWithImpl;
@override @useResult
$Res call({
 SynastryBirthInfoResponse birthInfo, String ascSign
});


@override $SynastryBirthInfoResponseCopyWith<$Res> get birthInfo;

}
/// @nodoc
class __$SynastryPartnerInfoResponseCopyWithImpl<$Res>
    implements _$SynastryPartnerInfoResponseCopyWith<$Res> {
  __$SynastryPartnerInfoResponseCopyWithImpl(this._self, this._then);

  final _SynastryPartnerInfoResponse _self;
  final $Res Function(_SynastryPartnerInfoResponse) _then;

/// Create a copy of SynastryPartnerInfoResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? birthInfo = null,Object? ascSign = null,}) {
  return _then(_SynastryPartnerInfoResponse(
birthInfo: null == birthInfo ? _self.birthInfo : birthInfo // ignore: cast_nullable_to_non_nullable
as SynastryBirthInfoResponse,ascSign: null == ascSign ? _self.ascSign : ascSign // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of SynastryPartnerInfoResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SynastryBirthInfoResponseCopyWith<$Res> get birthInfo {
  
  return $SynastryBirthInfoResponseCopyWith<$Res>(_self.birthInfo, (value) {
    return _then(_self.copyWith(birthInfo: value));
  });
}
}


/// @nodoc
mixin _$SynastryResultResponse {

/// Core-vedic calculation mode for this result.
 AstrologyMode get mode;/// The first partner's birth and rising sign.
 SynastryPartnerInfoResponse get partnerA;/// The second partner's birth and rising sign.
 SynastryPartnerInfoResponse get partnerB;/// Eight-factor compatibility score.
 SynastryAshtaKootaResponse get ashtaKoota;/// Chart comparison/overlay facts.
 SynastryFactsResponse get synastry;
/// Create a copy of SynastryResultResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SynastryResultResponseCopyWith<SynastryResultResponse> get copyWith => _$SynastryResultResponseCopyWithImpl<SynastryResultResponse>(this as SynastryResultResponse, _$identity);

  /// Serializes this SynastryResultResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SynastryResultResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SynastryResultResponse&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.partnerA, _this.partnerA) || other.partnerA == _this.partnerA)&&(identical(other.partnerB, _this.partnerB) || other.partnerB == _this.partnerB)&&(identical(other.ashtaKoota, _this.ashtaKoota) || other.ashtaKoota == _this.ashtaKoota)&&(identical(other.synastry, _this.synastry) || other.synastry == _this.synastry));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SynastryResultResponse;
  return Object.hash(runtimeType,_this.mode,_this.partnerA,_this.partnerB,_this.ashtaKoota,_this.synastry);
}

@override
String toString() {
  final _this = this as SynastryResultResponse;
  return 'SynastryResultResponse(mode: ${_this.mode}, partnerA: ${_this.partnerA}, partnerB: ${_this.partnerB}, ashtaKoota: ${_this.ashtaKoota}, synastry: ${_this.synastry})';
}


}

/// @nodoc
abstract mixin class $SynastryResultResponseCopyWith<$Res>  {
  factory $SynastryResultResponseCopyWith(SynastryResultResponse value, $Res Function(SynastryResultResponse) _then) = _$SynastryResultResponseCopyWithImpl;
@useResult
$Res call({
 AstrologyMode mode, SynastryPartnerInfoResponse partnerA, SynastryPartnerInfoResponse partnerB, SynastryAshtaKootaResponse ashtaKoota, SynastryFactsResponse synastry
});


$SynastryPartnerInfoResponseCopyWith<$Res> get partnerA;$SynastryPartnerInfoResponseCopyWith<$Res> get partnerB;$SynastryAshtaKootaResponseCopyWith<$Res> get ashtaKoota;$SynastryFactsResponseCopyWith<$Res> get synastry;

}
/// @nodoc
class _$SynastryResultResponseCopyWithImpl<$Res>
    implements $SynastryResultResponseCopyWith<$Res> {
  _$SynastryResultResponseCopyWithImpl(this._self, this._then);

  final SynastryResultResponse _self;
  final $Res Function(SynastryResultResponse) _then;

/// Create a copy of SynastryResultResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? partnerA = null,Object? partnerB = null,Object? ashtaKoota = null,Object? synastry = null,}) {
  return _then(SynastryResultResponse(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,partnerA: null == partnerA ? _self.partnerA : partnerA // ignore: cast_nullable_to_non_nullable
as SynastryPartnerInfoResponse,partnerB: null == partnerB ? _self.partnerB : partnerB // ignore: cast_nullable_to_non_nullable
as SynastryPartnerInfoResponse,ashtaKoota: null == ashtaKoota ? _self.ashtaKoota : ashtaKoota // ignore: cast_nullable_to_non_nullable
as SynastryAshtaKootaResponse,synastry: null == synastry ? _self.synastry : synastry // ignore: cast_nullable_to_non_nullable
as SynastryFactsResponse,
  ));
}
/// Create a copy of SynastryResultResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SynastryPartnerInfoResponseCopyWith<$Res> get partnerA {
  
  return $SynastryPartnerInfoResponseCopyWith<$Res>(_self.partnerA, (value) {
    return _then(_self.copyWith(partnerA: value));
  });
}/// Create a copy of SynastryResultResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SynastryPartnerInfoResponseCopyWith<$Res> get partnerB {
  
  return $SynastryPartnerInfoResponseCopyWith<$Res>(_self.partnerB, (value) {
    return _then(_self.copyWith(partnerB: value));
  });
}/// Create a copy of SynastryResultResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SynastryAshtaKootaResponseCopyWith<$Res> get ashtaKoota {
  
  return $SynastryAshtaKootaResponseCopyWith<$Res>(_self.ashtaKoota, (value) {
    return _then(_self.copyWith(ashtaKoota: value));
  });
}/// Create a copy of SynastryResultResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SynastryFactsResponseCopyWith<$Res> get synastry {
  
  return $SynastryFactsResponseCopyWith<$Res>(_self.synastry, (value) {
    return _then(_self.copyWith(synastry: value));
  });
}
}


/// Adds pattern-matching-related methods to [SynastryResultResponse].
extension SynastryResultResponsePatterns on SynastryResultResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SynastryResultResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SynastryResultResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SynastryResultResponse value)  $default,){
final _that = this;
switch (_that) {
case _SynastryResultResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SynastryResultResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SynastryResultResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AstrologyMode mode,  SynastryPartnerInfoResponse partnerA,  SynastryPartnerInfoResponse partnerB,  SynastryAshtaKootaResponse ashtaKoota,  SynastryFactsResponse synastry)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SynastryResultResponse() when $default != null:
return $default(_that.mode,_that.partnerA,_that.partnerB,_that.ashtaKoota,_that.synastry);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AstrologyMode mode,  SynastryPartnerInfoResponse partnerA,  SynastryPartnerInfoResponse partnerB,  SynastryAshtaKootaResponse ashtaKoota,  SynastryFactsResponse synastry)  $default,) {final _that = this;
switch (_that) {
case _SynastryResultResponse():
return $default(_that.mode,_that.partnerA,_that.partnerB,_that.ashtaKoota,_that.synastry);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AstrologyMode mode,  SynastryPartnerInfoResponse partnerA,  SynastryPartnerInfoResponse partnerB,  SynastryAshtaKootaResponse ashtaKoota,  SynastryFactsResponse synastry)?  $default,) {final _that = this;
switch (_that) {
case _SynastryResultResponse() when $default != null:
return $default(_that.mode,_that.partnerA,_that.partnerB,_that.ashtaKoota,_that.synastry);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SynastryResultResponse implements SynastryResultResponse {
  const _SynastryResultResponse({required this.mode, required this.partnerA, required this.partnerB, required this.ashtaKoota, required this.synastry});
  factory _SynastryResultResponse.fromJson(Map<String, dynamic> json) => _$SynastryResultResponseFromJson(json);

/// Core-vedic calculation mode for this result.
@override final  AstrologyMode mode;
/// The first partner's birth and rising sign.
@override final  SynastryPartnerInfoResponse partnerA;
/// The second partner's birth and rising sign.
@override final  SynastryPartnerInfoResponse partnerB;
/// Eight-factor compatibility score.
@override final  SynastryAshtaKootaResponse ashtaKoota;
/// Chart comparison/overlay facts.
@override final  SynastryFactsResponse synastry;

/// Create a copy of SynastryResultResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SynastryResultResponseCopyWith<_SynastryResultResponse> get copyWith => __$SynastryResultResponseCopyWithImpl<_SynastryResultResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SynastryResultResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SynastryResultResponse&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.partnerA, partnerA) || other.partnerA == partnerA)&&(identical(other.partnerB, partnerB) || other.partnerB == partnerB)&&(identical(other.ashtaKoota, ashtaKoota) || other.ashtaKoota == ashtaKoota)&&(identical(other.synastry, synastry) || other.synastry == synastry));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mode,partnerA,partnerB,ashtaKoota,synastry);
}

@override
String toString() {
    return 'SynastryResultResponse(mode: $mode, partnerA: $partnerA, partnerB: $partnerB, ashtaKoota: $ashtaKoota, synastry: $synastry)';
}


}

/// @nodoc
abstract mixin class _$SynastryResultResponseCopyWith<$Res> implements $SynastryResultResponseCopyWith<$Res> {
  factory _$SynastryResultResponseCopyWith(_SynastryResultResponse value, $Res Function(_SynastryResultResponse) _then) = __$SynastryResultResponseCopyWithImpl;
@override @useResult
$Res call({
 AstrologyMode mode, SynastryPartnerInfoResponse partnerA, SynastryPartnerInfoResponse partnerB, SynastryAshtaKootaResponse ashtaKoota, SynastryFactsResponse synastry
});


@override $SynastryPartnerInfoResponseCopyWith<$Res> get partnerA;@override $SynastryPartnerInfoResponseCopyWith<$Res> get partnerB;@override $SynastryAshtaKootaResponseCopyWith<$Res> get ashtaKoota;@override $SynastryFactsResponseCopyWith<$Res> get synastry;

}
/// @nodoc
class __$SynastryResultResponseCopyWithImpl<$Res>
    implements _$SynastryResultResponseCopyWith<$Res> {
  __$SynastryResultResponseCopyWithImpl(this._self, this._then);

  final _SynastryResultResponse _self;
  final $Res Function(_SynastryResultResponse) _then;

/// Create a copy of SynastryResultResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? partnerA = null,Object? partnerB = null,Object? ashtaKoota = null,Object? synastry = null,}) {
  return _then(_SynastryResultResponse(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AstrologyMode,partnerA: null == partnerA ? _self.partnerA : partnerA // ignore: cast_nullable_to_non_nullable
as SynastryPartnerInfoResponse,partnerB: null == partnerB ? _self.partnerB : partnerB // ignore: cast_nullable_to_non_nullable
as SynastryPartnerInfoResponse,ashtaKoota: null == ashtaKoota ? _self.ashtaKoota : ashtaKoota // ignore: cast_nullable_to_non_nullable
as SynastryAshtaKootaResponse,synastry: null == synastry ? _self.synastry : synastry // ignore: cast_nullable_to_non_nullable
as SynastryFactsResponse,
  ));
}

/// Create a copy of SynastryResultResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SynastryPartnerInfoResponseCopyWith<$Res> get partnerA {
  
  return $SynastryPartnerInfoResponseCopyWith<$Res>(_self.partnerA, (value) {
    return _then(_self.copyWith(partnerA: value));
  });
}/// Create a copy of SynastryResultResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SynastryPartnerInfoResponseCopyWith<$Res> get partnerB {
  
  return $SynastryPartnerInfoResponseCopyWith<$Res>(_self.partnerB, (value) {
    return _then(_self.copyWith(partnerB: value));
  });
}/// Create a copy of SynastryResultResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SynastryAshtaKootaResponseCopyWith<$Res> get ashtaKoota {
  
  return $SynastryAshtaKootaResponseCopyWith<$Res>(_self.ashtaKoota, (value) {
    return _then(_self.copyWith(ashtaKoota: value));
  });
}/// Create a copy of SynastryResultResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SynastryFactsResponseCopyWith<$Res> get synastry {
  
  return $SynastryFactsResponseCopyWith<$Res>(_self.synastry, (value) {
    return _then(_self.copyWith(synastry: value));
  });
}
}

// dart format on
