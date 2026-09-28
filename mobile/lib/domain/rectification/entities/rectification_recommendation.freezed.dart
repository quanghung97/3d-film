// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rectification_recommendation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RectificationRecommendation {

/// The caller's entitlement plan. Only `free` and `pro` exist.
 PaymentPlan get plan;/// Re-rectification slots left this month; `0` for a free plan, whose
/// limit is `0` outright.
 int get quotaRemaining;/// The plan's monthly limit: `0` for free, `1` for pro.
 int get quotaLimit;/// Whether the caller has ever started a session. `false` means their
/// always-free first session is still unused, so quota does not apply.
 bool get hasAnySession;/// Whether [appliedSessionId]'s free-swap window is still open today.
/// Decided by the backend with the same comparison its swap endpoint
/// enforces, so this never disagrees with what that call would allow.
 bool get isWithinFreeSwapWindow;/// First day the monthly allowance refills, device-local midnight of the
/// 1st. `null` when the plan's limit is `0`, since waiting never grants
/// a slot — only subscribing does.
 DateTime? get proResetIn;/// The caller's most recently applied session, or `null` when none has
/// been applied. Addresses the swap screen.
 String? get appliedSessionId;/// End of the free-swap window from the recommended response, mapped to
/// the device-local end of the reported calendar day.
 DateTime? get freeSwapUntil;/// The caller's current birth date, or `null` when it is not available.
 DateTime? get birthDate;/// Proposals belonging to [appliedSessionId], for the swap screen.
 List<ProposedTime> get proposedTimes;
/// Create a copy of RectificationRecommendation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificationRecommendationCopyWith<RectificationRecommendation> get copyWith => _$RectificationRecommendationCopyWithImpl<RectificationRecommendation>(this as RectificationRecommendation, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RectificationRecommendation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificationRecommendation&&(identical(other.plan, _this.plan) || other.plan == _this.plan)&&(identical(other.quotaRemaining, _this.quotaRemaining) || other.quotaRemaining == _this.quotaRemaining)&&(identical(other.quotaLimit, _this.quotaLimit) || other.quotaLimit == _this.quotaLimit)&&(identical(other.hasAnySession, _this.hasAnySession) || other.hasAnySession == _this.hasAnySession)&&(identical(other.isWithinFreeSwapWindow, _this.isWithinFreeSwapWindow) || other.isWithinFreeSwapWindow == _this.isWithinFreeSwapWindow)&&(identical(other.proResetIn, _this.proResetIn) || other.proResetIn == _this.proResetIn)&&(identical(other.appliedSessionId, _this.appliedSessionId) || other.appliedSessionId == _this.appliedSessionId)&&(identical(other.freeSwapUntil, _this.freeSwapUntil) || other.freeSwapUntil == _this.freeSwapUntil)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&const DeepCollectionEquality().equals(other.proposedTimes, _this.proposedTimes));
}


@override
int get hashCode {
  final _this = this as RectificationRecommendation;
  return Object.hash(runtimeType,_this.plan,_this.quotaRemaining,_this.quotaLimit,_this.hasAnySession,_this.isWithinFreeSwapWindow,_this.proResetIn,_this.appliedSessionId,_this.freeSwapUntil,_this.birthDate,const DeepCollectionEquality().hash(_this.proposedTimes));
}

@override
String toString() {
  final _this = this as RectificationRecommendation;
  return 'RectificationRecommendation(plan: ${_this.plan}, quotaRemaining: ${_this.quotaRemaining}, quotaLimit: ${_this.quotaLimit}, hasAnySession: ${_this.hasAnySession}, isWithinFreeSwapWindow: ${_this.isWithinFreeSwapWindow}, proResetIn: ${_this.proResetIn}, appliedSessionId: ${_this.appliedSessionId}, freeSwapUntil: ${_this.freeSwapUntil}, birthDate: ${_this.birthDate}, proposedTimes: ${_this.proposedTimes})';
}


}

/// @nodoc
abstract mixin class $RectificationRecommendationCopyWith<$Res>  {
  factory $RectificationRecommendationCopyWith(RectificationRecommendation value, $Res Function(RectificationRecommendation) _then) = _$RectificationRecommendationCopyWithImpl;
@useResult
$Res call({
 PaymentPlan plan, int quotaRemaining, int quotaLimit, bool hasAnySession, bool isWithinFreeSwapWindow, DateTime? proResetIn, String? appliedSessionId, DateTime? freeSwapUntil, DateTime? birthDate, List<ProposedTime> proposedTimes
});




}
/// @nodoc
class _$RectificationRecommendationCopyWithImpl<$Res>
    implements $RectificationRecommendationCopyWith<$Res> {
  _$RectificationRecommendationCopyWithImpl(this._self, this._then);

  final RectificationRecommendation _self;
  final $Res Function(RectificationRecommendation) _then;

/// Create a copy of RectificationRecommendation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? plan = null,Object? quotaRemaining = null,Object? quotaLimit = null,Object? hasAnySession = null,Object? isWithinFreeSwapWindow = null,Object? proResetIn = freezed,Object? appliedSessionId = freezed,Object? freeSwapUntil = freezed,Object? birthDate = freezed,Object? proposedTimes = null,}) {
  return _then(RectificationRecommendation(
plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as PaymentPlan,quotaRemaining: null == quotaRemaining ? _self.quotaRemaining : quotaRemaining // ignore: cast_nullable_to_non_nullable
as int,quotaLimit: null == quotaLimit ? _self.quotaLimit : quotaLimit // ignore: cast_nullable_to_non_nullable
as int,hasAnySession: null == hasAnySession ? _self.hasAnySession : hasAnySession // ignore: cast_nullable_to_non_nullable
as bool,isWithinFreeSwapWindow: null == isWithinFreeSwapWindow ? _self.isWithinFreeSwapWindow : isWithinFreeSwapWindow // ignore: cast_nullable_to_non_nullable
as bool,proResetIn: freezed == proResetIn ? _self.proResetIn : proResetIn // ignore: cast_nullable_to_non_nullable
as DateTime?,appliedSessionId: freezed == appliedSessionId ? _self.appliedSessionId : appliedSessionId // ignore: cast_nullable_to_non_nullable
as String?,freeSwapUntil: freezed == freeSwapUntil ? _self.freeSwapUntil : freeSwapUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,proposedTimes: null == proposedTimes ? _self.proposedTimes : proposedTimes // ignore: cast_nullable_to_non_nullable
as List<ProposedTime>,
  ));
}

}


/// Adds pattern-matching-related methods to [RectificationRecommendation].
extension RectificationRecommendationPatterns on RectificationRecommendation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RectificationRecommendation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RectificationRecommendation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RectificationRecommendation value)  $default,){
final _that = this;
switch (_that) {
case _RectificationRecommendation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RectificationRecommendation value)?  $default,){
final _that = this;
switch (_that) {
case _RectificationRecommendation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PaymentPlan plan,  int quotaRemaining,  int quotaLimit,  bool hasAnySession,  bool isWithinFreeSwapWindow,  DateTime? proResetIn,  String? appliedSessionId,  DateTime? freeSwapUntil,  DateTime? birthDate,  List<ProposedTime> proposedTimes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RectificationRecommendation() when $default != null:
return $default(_that.plan,_that.quotaRemaining,_that.quotaLimit,_that.hasAnySession,_that.isWithinFreeSwapWindow,_that.proResetIn,_that.appliedSessionId,_that.freeSwapUntil,_that.birthDate,_that.proposedTimes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PaymentPlan plan,  int quotaRemaining,  int quotaLimit,  bool hasAnySession,  bool isWithinFreeSwapWindow,  DateTime? proResetIn,  String? appliedSessionId,  DateTime? freeSwapUntil,  DateTime? birthDate,  List<ProposedTime> proposedTimes)  $default,) {final _that = this;
switch (_that) {
case _RectificationRecommendation():
return $default(_that.plan,_that.quotaRemaining,_that.quotaLimit,_that.hasAnySession,_that.isWithinFreeSwapWindow,_that.proResetIn,_that.appliedSessionId,_that.freeSwapUntil,_that.birthDate,_that.proposedTimes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PaymentPlan plan,  int quotaRemaining,  int quotaLimit,  bool hasAnySession,  bool isWithinFreeSwapWindow,  DateTime? proResetIn,  String? appliedSessionId,  DateTime? freeSwapUntil,  DateTime? birthDate,  List<ProposedTime> proposedTimes)?  $default,) {final _that = this;
switch (_that) {
case _RectificationRecommendation() when $default != null:
return $default(_that.plan,_that.quotaRemaining,_that.quotaLimit,_that.hasAnySession,_that.isWithinFreeSwapWindow,_that.proResetIn,_that.appliedSessionId,_that.freeSwapUntil,_that.birthDate,_that.proposedTimes);case _:
  return null;

}
}

}

/// @nodoc


class _RectificationRecommendation implements RectificationRecommendation {
  const _RectificationRecommendation({required this.plan, required this.quotaRemaining, required this.quotaLimit, required this.hasAnySession, required this.isWithinFreeSwapWindow, this.proResetIn, this.appliedSessionId, this.freeSwapUntil, this.birthDate,  List<ProposedTime> proposedTimes = const <ProposedTime>[]}): _proposedTimes = proposedTimes;
  

/// The caller's entitlement plan. Only `free` and `pro` exist.
@override final  PaymentPlan plan;
/// Re-rectification slots left this month; `0` for a free plan, whose
/// limit is `0` outright.
@override final  int quotaRemaining;
/// The plan's monthly limit: `0` for free, `1` for pro.
@override final  int quotaLimit;
/// Whether the caller has ever started a session. `false` means their
/// always-free first session is still unused, so quota does not apply.
@override final  bool hasAnySession;
/// Whether [appliedSessionId]'s free-swap window is still open today.
/// Decided by the backend with the same comparison its swap endpoint
/// enforces, so this never disagrees with what that call would allow.
@override final  bool isWithinFreeSwapWindow;
/// First day the monthly allowance refills, device-local midnight of the
/// 1st. `null` when the plan's limit is `0`, since waiting never grants
/// a slot — only subscribing does.
@override final  DateTime? proResetIn;
/// The caller's most recently applied session, or `null` when none has
/// been applied. Addresses the swap screen.
@override final  String? appliedSessionId;
/// End of the free-swap window from the recommended response, mapped to
/// the device-local end of the reported calendar day.
@override final  DateTime? freeSwapUntil;
/// The caller's current birth date, or `null` when it is not available.
@override final  DateTime? birthDate;
/// Proposals belonging to [appliedSessionId], for the swap screen.
 final  List<ProposedTime> _proposedTimes;
/// Proposals belonging to [appliedSessionId], for the swap screen.
@override@JsonKey() List<ProposedTime> get proposedTimes {
  if (_proposedTimes is EqualUnmodifiableListView) return _proposedTimes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_proposedTimes);
}


/// Create a copy of RectificationRecommendation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RectificationRecommendationCopyWith<_RectificationRecommendation> get copyWith => __$RectificationRecommendationCopyWithImpl<_RectificationRecommendation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RectificationRecommendation&&(identical(other.plan, plan) || other.plan == plan)&&(identical(other.quotaRemaining, quotaRemaining) || other.quotaRemaining == quotaRemaining)&&(identical(other.quotaLimit, quotaLimit) || other.quotaLimit == quotaLimit)&&(identical(other.hasAnySession, hasAnySession) || other.hasAnySession == hasAnySession)&&(identical(other.isWithinFreeSwapWindow, isWithinFreeSwapWindow) || other.isWithinFreeSwapWindow == isWithinFreeSwapWindow)&&(identical(other.proResetIn, proResetIn) || other.proResetIn == proResetIn)&&(identical(other.appliedSessionId, appliedSessionId) || other.appliedSessionId == appliedSessionId)&&(identical(other.freeSwapUntil, freeSwapUntil) || other.freeSwapUntil == freeSwapUntil)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&const DeepCollectionEquality().equals(other.proposedTimes, _proposedTimes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,plan,quotaRemaining,quotaLimit,hasAnySession,isWithinFreeSwapWindow,proResetIn,appliedSessionId,freeSwapUntil,birthDate,const DeepCollectionEquality().hash(_proposedTimes));
}

@override
String toString() {
    return 'RectificationRecommendation(plan: $plan, quotaRemaining: $quotaRemaining, quotaLimit: $quotaLimit, hasAnySession: $hasAnySession, isWithinFreeSwapWindow: $isWithinFreeSwapWindow, proResetIn: $proResetIn, appliedSessionId: $appliedSessionId, freeSwapUntil: $freeSwapUntil, birthDate: $birthDate, proposedTimes: $proposedTimes)';
}


}

/// @nodoc
abstract mixin class _$RectificationRecommendationCopyWith<$Res> implements $RectificationRecommendationCopyWith<$Res> {
  factory _$RectificationRecommendationCopyWith(_RectificationRecommendation value, $Res Function(_RectificationRecommendation) _then) = __$RectificationRecommendationCopyWithImpl;
@override @useResult
$Res call({
 PaymentPlan plan, int quotaRemaining, int quotaLimit, bool hasAnySession, bool isWithinFreeSwapWindow, DateTime? proResetIn, String? appliedSessionId, DateTime? freeSwapUntil, DateTime? birthDate, List<ProposedTime> proposedTimes
});




}
/// @nodoc
class __$RectificationRecommendationCopyWithImpl<$Res>
    implements _$RectificationRecommendationCopyWith<$Res> {
  __$RectificationRecommendationCopyWithImpl(this._self, this._then);

  final _RectificationRecommendation _self;
  final $Res Function(_RectificationRecommendation) _then;

/// Create a copy of RectificationRecommendation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? plan = null,Object? quotaRemaining = null,Object? quotaLimit = null,Object? hasAnySession = null,Object? isWithinFreeSwapWindow = null,Object? proResetIn = freezed,Object? appliedSessionId = freezed,Object? freeSwapUntil = freezed,Object? birthDate = freezed,Object? proposedTimes = null,}) {
  return _then(_RectificationRecommendation(
plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as PaymentPlan,quotaRemaining: null == quotaRemaining ? _self.quotaRemaining : quotaRemaining // ignore: cast_nullable_to_non_nullable
as int,quotaLimit: null == quotaLimit ? _self.quotaLimit : quotaLimit // ignore: cast_nullable_to_non_nullable
as int,hasAnySession: null == hasAnySession ? _self.hasAnySession : hasAnySession // ignore: cast_nullable_to_non_nullable
as bool,isWithinFreeSwapWindow: null == isWithinFreeSwapWindow ? _self.isWithinFreeSwapWindow : isWithinFreeSwapWindow // ignore: cast_nullable_to_non_nullable
as bool,proResetIn: freezed == proResetIn ? _self.proResetIn : proResetIn // ignore: cast_nullable_to_non_nullable
as DateTime?,appliedSessionId: freezed == appliedSessionId ? _self.appliedSessionId : appliedSessionId // ignore: cast_nullable_to_non_nullable
as String?,freeSwapUntil: freezed == freeSwapUntil ? _self.freeSwapUntil : freeSwapUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,proposedTimes: null == proposedTimes ? _self._proposedTimes : proposedTimes // ignore: cast_nullable_to_non_nullable
as List<ProposedTime>,
  ));
}


}

// dart format on
