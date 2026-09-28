// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recommended_rectification_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RecommendedRectificationResponse {

/// Entitlement plan under `tier`, `'free'` or `'pro'` — the only two the
/// backend emits. An additive value maps to non-entitling `free`.
@JsonKey(unknownEnumValue: PaymentPlan.free) PaymentPlan get tier;/// Re-rectification slots left this period, under `quotaRemaining`.
/// Always `0` on a plan whose limit is `0`.
 int get quotaRemaining;/// The plan's monthly limit under `quotaLimit`: `0` free, `1` pro.
 int get quotaLimit;/// Whether any session exists for the caller, under `hasAnySession`.
/// `false` means the always-free first session is still unused.
 bool get hasAnySession;/// Whether the applied session may still be swapped for free today,
/// under `isWithinFreeSwapWindow`. Decided server-side so it cannot
/// disagree with what the swap endpoint would allow.
 bool get isWithinFreeSwapWindow;/// The instant the monthly allowance refills, as an ISO-8601 UTC
/// timestamp under `proResetIn`, or absent when the plan's limit is `0`.
/// Mapped to the device-local instant, since it is reported to the user
/// as a wall-clock moment.
 String? get proResetIn;/// Most recently applied session id under `appliedSessionId`, absent
/// when nothing has been applied.
 String? get appliedSessionId;/// End of the free-swap window as a `YYYY-MM-DD` date under
/// `freeSwapUntil`. Mapped to the entity's device-local end-of-day
/// instant for the swap screen countdown.
 String? get freeSwapUntil;/// The caller's current birth date under `birthDate`, as `YYYY-MM-DD`,
/// or `null` when no birth date has been saved.
 String? get birthDate;/// Proposals for `appliedSessionId` under `proposedTimes`; empty when
/// no session has been applied.
 List<ProposedTimeResponse> get proposedTimes;
/// Create a copy of RecommendedRectificationResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecommendedRectificationResponseCopyWith<RecommendedRectificationResponse> get copyWith => _$RecommendedRectificationResponseCopyWithImpl<RecommendedRectificationResponse>(this as RecommendedRectificationResponse, _$identity);

  /// Serializes this RecommendedRectificationResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecommendedRectificationResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecommendedRectificationResponse&&(identical(other.tier, _this.tier) || other.tier == _this.tier)&&(identical(other.quotaRemaining, _this.quotaRemaining) || other.quotaRemaining == _this.quotaRemaining)&&(identical(other.quotaLimit, _this.quotaLimit) || other.quotaLimit == _this.quotaLimit)&&(identical(other.hasAnySession, _this.hasAnySession) || other.hasAnySession == _this.hasAnySession)&&(identical(other.isWithinFreeSwapWindow, _this.isWithinFreeSwapWindow) || other.isWithinFreeSwapWindow == _this.isWithinFreeSwapWindow)&&(identical(other.proResetIn, _this.proResetIn) || other.proResetIn == _this.proResetIn)&&(identical(other.appliedSessionId, _this.appliedSessionId) || other.appliedSessionId == _this.appliedSessionId)&&(identical(other.freeSwapUntil, _this.freeSwapUntil) || other.freeSwapUntil == _this.freeSwapUntil)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&const DeepCollectionEquality().equals(other.proposedTimes, _this.proposedTimes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecommendedRectificationResponse;
  return Object.hash(runtimeType,_this.tier,_this.quotaRemaining,_this.quotaLimit,_this.hasAnySession,_this.isWithinFreeSwapWindow,_this.proResetIn,_this.appliedSessionId,_this.freeSwapUntil,_this.birthDate,const DeepCollectionEquality().hash(_this.proposedTimes));
}

@override
String toString() {
  final _this = this as RecommendedRectificationResponse;
  return 'RecommendedRectificationResponse(tier: ${_this.tier}, quotaRemaining: ${_this.quotaRemaining}, quotaLimit: ${_this.quotaLimit}, hasAnySession: ${_this.hasAnySession}, isWithinFreeSwapWindow: ${_this.isWithinFreeSwapWindow}, proResetIn: ${_this.proResetIn}, appliedSessionId: ${_this.appliedSessionId}, freeSwapUntil: ${_this.freeSwapUntil}, birthDate: ${_this.birthDate}, proposedTimes: ${_this.proposedTimes})';
}


}

/// @nodoc
abstract mixin class $RecommendedRectificationResponseCopyWith<$Res>  {
  factory $RecommendedRectificationResponseCopyWith(RecommendedRectificationResponse value, $Res Function(RecommendedRectificationResponse) _then) = _$RecommendedRectificationResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: PaymentPlan.free) PaymentPlan tier, int quotaRemaining, int quotaLimit, bool hasAnySession, bool isWithinFreeSwapWindow, String? proResetIn, String? appliedSessionId, String? freeSwapUntil, String? birthDate, List<ProposedTimeResponse> proposedTimes
});




}
/// @nodoc
class _$RecommendedRectificationResponseCopyWithImpl<$Res>
    implements $RecommendedRectificationResponseCopyWith<$Res> {
  _$RecommendedRectificationResponseCopyWithImpl(this._self, this._then);

  final RecommendedRectificationResponse _self;
  final $Res Function(RecommendedRectificationResponse) _then;

/// Create a copy of RecommendedRectificationResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tier = null,Object? quotaRemaining = null,Object? quotaLimit = null,Object? hasAnySession = null,Object? isWithinFreeSwapWindow = null,Object? proResetIn = freezed,Object? appliedSessionId = freezed,Object? freeSwapUntil = freezed,Object? birthDate = freezed,Object? proposedTimes = null,}) {
  return _then(RecommendedRectificationResponse(
tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as PaymentPlan,quotaRemaining: null == quotaRemaining ? _self.quotaRemaining : quotaRemaining // ignore: cast_nullable_to_non_nullable
as int,quotaLimit: null == quotaLimit ? _self.quotaLimit : quotaLimit // ignore: cast_nullable_to_non_nullable
as int,hasAnySession: null == hasAnySession ? _self.hasAnySession : hasAnySession // ignore: cast_nullable_to_non_nullable
as bool,isWithinFreeSwapWindow: null == isWithinFreeSwapWindow ? _self.isWithinFreeSwapWindow : isWithinFreeSwapWindow // ignore: cast_nullable_to_non_nullable
as bool,proResetIn: freezed == proResetIn ? _self.proResetIn : proResetIn // ignore: cast_nullable_to_non_nullable
as String?,appliedSessionId: freezed == appliedSessionId ? _self.appliedSessionId : appliedSessionId // ignore: cast_nullable_to_non_nullable
as String?,freeSwapUntil: freezed == freeSwapUntil ? _self.freeSwapUntil : freeSwapUntil // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,proposedTimes: null == proposedTimes ? _self.proposedTimes : proposedTimes // ignore: cast_nullable_to_non_nullable
as List<ProposedTimeResponse>,
  ));
}

}


/// Adds pattern-matching-related methods to [RecommendedRectificationResponse].
extension RecommendedRectificationResponsePatterns on RecommendedRectificationResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecommendedRectificationResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecommendedRectificationResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecommendedRectificationResponse value)  $default,){
final _that = this;
switch (_that) {
case _RecommendedRectificationResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecommendedRectificationResponse value)?  $default,){
final _that = this;
switch (_that) {
case _RecommendedRectificationResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: PaymentPlan.free)  PaymentPlan tier,  int quotaRemaining,  int quotaLimit,  bool hasAnySession,  bool isWithinFreeSwapWindow,  String? proResetIn,  String? appliedSessionId,  String? freeSwapUntil,  String? birthDate,  List<ProposedTimeResponse> proposedTimes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecommendedRectificationResponse() when $default != null:
return $default(_that.tier,_that.quotaRemaining,_that.quotaLimit,_that.hasAnySession,_that.isWithinFreeSwapWindow,_that.proResetIn,_that.appliedSessionId,_that.freeSwapUntil,_that.birthDate,_that.proposedTimes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: PaymentPlan.free)  PaymentPlan tier,  int quotaRemaining,  int quotaLimit,  bool hasAnySession,  bool isWithinFreeSwapWindow,  String? proResetIn,  String? appliedSessionId,  String? freeSwapUntil,  String? birthDate,  List<ProposedTimeResponse> proposedTimes)  $default,) {final _that = this;
switch (_that) {
case _RecommendedRectificationResponse():
return $default(_that.tier,_that.quotaRemaining,_that.quotaLimit,_that.hasAnySession,_that.isWithinFreeSwapWindow,_that.proResetIn,_that.appliedSessionId,_that.freeSwapUntil,_that.birthDate,_that.proposedTimes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: PaymentPlan.free)  PaymentPlan tier,  int quotaRemaining,  int quotaLimit,  bool hasAnySession,  bool isWithinFreeSwapWindow,  String? proResetIn,  String? appliedSessionId,  String? freeSwapUntil,  String? birthDate,  List<ProposedTimeResponse> proposedTimes)?  $default,) {final _that = this;
switch (_that) {
case _RecommendedRectificationResponse() when $default != null:
return $default(_that.tier,_that.quotaRemaining,_that.quotaLimit,_that.hasAnySession,_that.isWithinFreeSwapWindow,_that.proResetIn,_that.appliedSessionId,_that.freeSwapUntil,_that.birthDate,_that.proposedTimes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecommendedRectificationResponse implements RecommendedRectificationResponse {
  const _RecommendedRectificationResponse({@JsonKey(unknownEnumValue: PaymentPlan.free) required this.tier, required this.quotaRemaining, required this.quotaLimit, required this.hasAnySession, required this.isWithinFreeSwapWindow, this.proResetIn, this.appliedSessionId, this.freeSwapUntil, this.birthDate,  List<ProposedTimeResponse> proposedTimes = const <ProposedTimeResponse>[]}): _proposedTimes = proposedTimes;
  factory _RecommendedRectificationResponse.fromJson(Map<String, dynamic> json) => _$RecommendedRectificationResponseFromJson(json);

/// Entitlement plan under `tier`, `'free'` or `'pro'` — the only two the
/// backend emits. An additive value maps to non-entitling `free`.
@override@JsonKey(unknownEnumValue: PaymentPlan.free) final  PaymentPlan tier;
/// Re-rectification slots left this period, under `quotaRemaining`.
/// Always `0` on a plan whose limit is `0`.
@override final  int quotaRemaining;
/// The plan's monthly limit under `quotaLimit`: `0` free, `1` pro.
@override final  int quotaLimit;
/// Whether any session exists for the caller, under `hasAnySession`.
/// `false` means the always-free first session is still unused.
@override final  bool hasAnySession;
/// Whether the applied session may still be swapped for free today,
/// under `isWithinFreeSwapWindow`. Decided server-side so it cannot
/// disagree with what the swap endpoint would allow.
@override final  bool isWithinFreeSwapWindow;
/// The instant the monthly allowance refills, as an ISO-8601 UTC
/// timestamp under `proResetIn`, or absent when the plan's limit is `0`.
/// Mapped to the device-local instant, since it is reported to the user
/// as a wall-clock moment.
@override final  String? proResetIn;
/// Most recently applied session id under `appliedSessionId`, absent
/// when nothing has been applied.
@override final  String? appliedSessionId;
/// End of the free-swap window as a `YYYY-MM-DD` date under
/// `freeSwapUntil`. Mapped to the entity's device-local end-of-day
/// instant for the swap screen countdown.
@override final  String? freeSwapUntil;
/// The caller's current birth date under `birthDate`, as `YYYY-MM-DD`,
/// or `null` when no birth date has been saved.
@override final  String? birthDate;
/// Proposals for `appliedSessionId` under `proposedTimes`; empty when
/// no session has been applied.
 final  List<ProposedTimeResponse> _proposedTimes;
/// Proposals for `appliedSessionId` under `proposedTimes`; empty when
/// no session has been applied.
@override@JsonKey() List<ProposedTimeResponse> get proposedTimes {
  if (_proposedTimes is EqualUnmodifiableListView) return _proposedTimes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_proposedTimes);
}


/// Create a copy of RecommendedRectificationResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecommendedRectificationResponseCopyWith<_RecommendedRectificationResponse> get copyWith => __$RecommendedRectificationResponseCopyWithImpl<_RecommendedRectificationResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecommendedRectificationResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecommendedRectificationResponse&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.quotaRemaining, quotaRemaining) || other.quotaRemaining == quotaRemaining)&&(identical(other.quotaLimit, quotaLimit) || other.quotaLimit == quotaLimit)&&(identical(other.hasAnySession, hasAnySession) || other.hasAnySession == hasAnySession)&&(identical(other.isWithinFreeSwapWindow, isWithinFreeSwapWindow) || other.isWithinFreeSwapWindow == isWithinFreeSwapWindow)&&(identical(other.proResetIn, proResetIn) || other.proResetIn == proResetIn)&&(identical(other.appliedSessionId, appliedSessionId) || other.appliedSessionId == appliedSessionId)&&(identical(other.freeSwapUntil, freeSwapUntil) || other.freeSwapUntil == freeSwapUntil)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&const DeepCollectionEquality().equals(other.proposedTimes, _proposedTimes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tier,quotaRemaining,quotaLimit,hasAnySession,isWithinFreeSwapWindow,proResetIn,appliedSessionId,freeSwapUntil,birthDate,const DeepCollectionEquality().hash(_proposedTimes));
}

@override
String toString() {
    return 'RecommendedRectificationResponse(tier: $tier, quotaRemaining: $quotaRemaining, quotaLimit: $quotaLimit, hasAnySession: $hasAnySession, isWithinFreeSwapWindow: $isWithinFreeSwapWindow, proResetIn: $proResetIn, appliedSessionId: $appliedSessionId, freeSwapUntil: $freeSwapUntil, birthDate: $birthDate, proposedTimes: $proposedTimes)';
}


}

/// @nodoc
abstract mixin class _$RecommendedRectificationResponseCopyWith<$Res> implements $RecommendedRectificationResponseCopyWith<$Res> {
  factory _$RecommendedRectificationResponseCopyWith(_RecommendedRectificationResponse value, $Res Function(_RecommendedRectificationResponse) _then) = __$RecommendedRectificationResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: PaymentPlan.free) PaymentPlan tier, int quotaRemaining, int quotaLimit, bool hasAnySession, bool isWithinFreeSwapWindow, String? proResetIn, String? appliedSessionId, String? freeSwapUntil, String? birthDate, List<ProposedTimeResponse> proposedTimes
});




}
/// @nodoc
class __$RecommendedRectificationResponseCopyWithImpl<$Res>
    implements _$RecommendedRectificationResponseCopyWith<$Res> {
  __$RecommendedRectificationResponseCopyWithImpl(this._self, this._then);

  final _RecommendedRectificationResponse _self;
  final $Res Function(_RecommendedRectificationResponse) _then;

/// Create a copy of RecommendedRectificationResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tier = null,Object? quotaRemaining = null,Object? quotaLimit = null,Object? hasAnySession = null,Object? isWithinFreeSwapWindow = null,Object? proResetIn = freezed,Object? appliedSessionId = freezed,Object? freeSwapUntil = freezed,Object? birthDate = freezed,Object? proposedTimes = null,}) {
  return _then(_RecommendedRectificationResponse(
tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as PaymentPlan,quotaRemaining: null == quotaRemaining ? _self.quotaRemaining : quotaRemaining // ignore: cast_nullable_to_non_nullable
as int,quotaLimit: null == quotaLimit ? _self.quotaLimit : quotaLimit // ignore: cast_nullable_to_non_nullable
as int,hasAnySession: null == hasAnySession ? _self.hasAnySession : hasAnySession // ignore: cast_nullable_to_non_nullable
as bool,isWithinFreeSwapWindow: null == isWithinFreeSwapWindow ? _self.isWithinFreeSwapWindow : isWithinFreeSwapWindow // ignore: cast_nullable_to_non_nullable
as bool,proResetIn: freezed == proResetIn ? _self.proResetIn : proResetIn // ignore: cast_nullable_to_non_nullable
as String?,appliedSessionId: freezed == appliedSessionId ? _self.appliedSessionId : appliedSessionId // ignore: cast_nullable_to_non_nullable
as String?,freeSwapUntil: freezed == freeSwapUntil ? _self.freeSwapUntil : freeSwapUntil // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,proposedTimes: null == proposedTimes ? _self._proposedTimes : proposedTimes // ignore: cast_nullable_to_non_nullable
as List<ProposedTimeResponse>,
  ));
}


}

// dart format on
