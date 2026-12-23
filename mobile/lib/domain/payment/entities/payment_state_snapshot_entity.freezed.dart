// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payment_state_snapshot_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PaymentEntitlementEntity {

/// Backend-derived Free or Pro tier; the sole mobile access decision.
 PaymentPlan get plan;
/// Create a copy of PaymentEntitlementEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentEntitlementEntityCopyWith<PaymentEntitlementEntity> get copyWith => _$PaymentEntitlementEntityCopyWithImpl<PaymentEntitlementEntity>(this as PaymentEntitlementEntity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PaymentEntitlementEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentEntitlementEntity&&(identical(other.plan, _this.plan) || other.plan == _this.plan));
}


@override
int get hashCode {
  final _this = this as PaymentEntitlementEntity;
  return Object.hash(runtimeType,_this.plan);
}

@override
String toString() {
  final _this = this as PaymentEntitlementEntity;
  return 'PaymentEntitlementEntity(plan: ${_this.plan})';
}


}

/// @nodoc
abstract mixin class $PaymentEntitlementEntityCopyWith<$Res>  {
  factory $PaymentEntitlementEntityCopyWith(PaymentEntitlementEntity value, $Res Function(PaymentEntitlementEntity) _then) = _$PaymentEntitlementEntityCopyWithImpl;
@useResult
$Res call({
 PaymentPlan plan
});




}
/// @nodoc
class _$PaymentEntitlementEntityCopyWithImpl<$Res>
    implements $PaymentEntitlementEntityCopyWith<$Res> {
  _$PaymentEntitlementEntityCopyWithImpl(this._self, this._then);

  final PaymentEntitlementEntity _self;
  final $Res Function(PaymentEntitlementEntity) _then;

/// Create a copy of PaymentEntitlementEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? plan = null,}) {
  return _then(PaymentEntitlementEntity(
plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as PaymentPlan,
  ));
}

}


/// Adds pattern-matching-related methods to [PaymentEntitlementEntity].
extension PaymentEntitlementEntityPatterns on PaymentEntitlementEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentEntitlementEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentEntitlementEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentEntitlementEntity value)  $default,){
final _that = this;
switch (_that) {
case _PaymentEntitlementEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentEntitlementEntity value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentEntitlementEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PaymentPlan plan)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentEntitlementEntity() when $default != null:
return $default(_that.plan);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PaymentPlan plan)  $default,) {final _that = this;
switch (_that) {
case _PaymentEntitlementEntity():
return $default(_that.plan);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PaymentPlan plan)?  $default,) {final _that = this;
switch (_that) {
case _PaymentEntitlementEntity() when $default != null:
return $default(_that.plan);case _:
  return null;

}
}

}

/// @nodoc


class _PaymentEntitlementEntity implements PaymentEntitlementEntity {
  const _PaymentEntitlementEntity({required this.plan});
  

/// Backend-derived Free or Pro tier; the sole mobile access decision.
@override final  PaymentPlan plan;

/// Create a copy of PaymentEntitlementEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentEntitlementEntityCopyWith<_PaymentEntitlementEntity> get copyWith => __$PaymentEntitlementEntityCopyWithImpl<_PaymentEntitlementEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentEntitlementEntity&&(identical(other.plan, plan) || other.plan == plan));
}


@override
int get hashCode {
    return Object.hash(runtimeType,plan);
}

@override
String toString() {
    return 'PaymentEntitlementEntity(plan: $plan)';
}


}

/// @nodoc
abstract mixin class _$PaymentEntitlementEntityCopyWith<$Res> implements $PaymentEntitlementEntityCopyWith<$Res> {
  factory _$PaymentEntitlementEntityCopyWith(_PaymentEntitlementEntity value, $Res Function(_PaymentEntitlementEntity) _then) = __$PaymentEntitlementEntityCopyWithImpl;
@override @useResult
$Res call({
 PaymentPlan plan
});




}
/// @nodoc
class __$PaymentEntitlementEntityCopyWithImpl<$Res>
    implements _$PaymentEntitlementEntityCopyWith<$Res> {
  __$PaymentEntitlementEntityCopyWithImpl(this._self, this._then);

  final _PaymentEntitlementEntity _self;
  final $Res Function(_PaymentEntitlementEntity) _then;

/// Create a copy of PaymentEntitlementEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? plan = null,}) {
  return _then(_PaymentEntitlementEntity(
plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as PaymentPlan,
  ));
}


}

/// @nodoc
mixin _$PaymentSubscriptionSnapshotEntity {

/// Store that verified this subscription snapshot.
 StorePaymentProvider get provider;/// Current approved Store product reported by the backend.
 StoreProductId get currentProductId;/// Explicit monthly or yearly mapping for [currentProductId].
 StoreBillingPeriod get billingPeriod;/// Server-normalized lifecycle status for billing display only.
 StoreSubscriptionStatus get status;/// UTC ISO-8601 start of the current or most-recent verified period.
 String get currentPeriodStart;/// UTC ISO-8601 end of the current or most-recent verified period.
 String get currentPeriodEnd;/// Store-confirmed renewal preference; false does not independently mean Free.
 bool get autoRenewing;/// Whether the backend verified this period as an active free trial.
 bool get isTrial;/// Whether the response explicitly identifies trial or paid status.
 bool get hasVerifiedTrialState;/// UTC ISO-8601 trial end; null outside a verified active free trial.
 String? get trialEndsAt;/// Opaque backend identity for deduplicating this verified trial start.
 String? get trialStartEventId;/// Store-confirmed next product, null when no scheduled change exists.
 StoreProductId? get pendingProductId;/// UTC ISO-8601 effective instant for [pendingProductId], otherwise null.
 String? get pendingEffectiveAt;
/// Create a copy of PaymentSubscriptionSnapshotEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentSubscriptionSnapshotEntityCopyWith<PaymentSubscriptionSnapshotEntity> get copyWith => _$PaymentSubscriptionSnapshotEntityCopyWithImpl<PaymentSubscriptionSnapshotEntity>(this as PaymentSubscriptionSnapshotEntity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PaymentSubscriptionSnapshotEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentSubscriptionSnapshotEntity&&(identical(other.provider, _this.provider) || other.provider == _this.provider)&&(identical(other.currentProductId, _this.currentProductId) || other.currentProductId == _this.currentProductId)&&(identical(other.billingPeriod, _this.billingPeriod) || other.billingPeriod == _this.billingPeriod)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.currentPeriodStart, _this.currentPeriodStart) || other.currentPeriodStart == _this.currentPeriodStart)&&(identical(other.currentPeriodEnd, _this.currentPeriodEnd) || other.currentPeriodEnd == _this.currentPeriodEnd)&&(identical(other.autoRenewing, _this.autoRenewing) || other.autoRenewing == _this.autoRenewing)&&(identical(other.isTrial, _this.isTrial) || other.isTrial == _this.isTrial)&&(identical(other.hasVerifiedTrialState, _this.hasVerifiedTrialState) || other.hasVerifiedTrialState == _this.hasVerifiedTrialState)&&(identical(other.trialEndsAt, _this.trialEndsAt) || other.trialEndsAt == _this.trialEndsAt)&&(identical(other.trialStartEventId, _this.trialStartEventId) || other.trialStartEventId == _this.trialStartEventId)&&(identical(other.pendingProductId, _this.pendingProductId) || other.pendingProductId == _this.pendingProductId)&&(identical(other.pendingEffectiveAt, _this.pendingEffectiveAt) || other.pendingEffectiveAt == _this.pendingEffectiveAt));
}


@override
int get hashCode {
  final _this = this as PaymentSubscriptionSnapshotEntity;
  return Object.hash(runtimeType,_this.provider,_this.currentProductId,_this.billingPeriod,_this.status,_this.currentPeriodStart,_this.currentPeriodEnd,_this.autoRenewing,_this.isTrial,_this.hasVerifiedTrialState,_this.trialEndsAt,_this.trialStartEventId,_this.pendingProductId,_this.pendingEffectiveAt);
}

@override
String toString() {
  final _this = this as PaymentSubscriptionSnapshotEntity;
  return 'PaymentSubscriptionSnapshotEntity(provider: ${_this.provider}, currentProductId: ${_this.currentProductId}, billingPeriod: ${_this.billingPeriod}, status: ${_this.status}, currentPeriodStart: ${_this.currentPeriodStart}, currentPeriodEnd: ${_this.currentPeriodEnd}, autoRenewing: ${_this.autoRenewing}, isTrial: ${_this.isTrial}, hasVerifiedTrialState: ${_this.hasVerifiedTrialState}, trialEndsAt: ${_this.trialEndsAt}, trialStartEventId: ${_this.trialStartEventId}, pendingProductId: ${_this.pendingProductId}, pendingEffectiveAt: ${_this.pendingEffectiveAt})';
}


}

/// @nodoc
abstract mixin class $PaymentSubscriptionSnapshotEntityCopyWith<$Res>  {
  factory $PaymentSubscriptionSnapshotEntityCopyWith(PaymentSubscriptionSnapshotEntity value, $Res Function(PaymentSubscriptionSnapshotEntity) _then) = _$PaymentSubscriptionSnapshotEntityCopyWithImpl;
@useResult
$Res call({
 StorePaymentProvider provider, StoreProductId currentProductId, StoreBillingPeriod billingPeriod, StoreSubscriptionStatus status, String currentPeriodStart, String currentPeriodEnd, bool autoRenewing, bool isTrial, bool hasVerifiedTrialState, String? trialEndsAt, String? trialStartEventId, StoreProductId? pendingProductId, String? pendingEffectiveAt
});




}
/// @nodoc
class _$PaymentSubscriptionSnapshotEntityCopyWithImpl<$Res>
    implements $PaymentSubscriptionSnapshotEntityCopyWith<$Res> {
  _$PaymentSubscriptionSnapshotEntityCopyWithImpl(this._self, this._then);

  final PaymentSubscriptionSnapshotEntity _self;
  final $Res Function(PaymentSubscriptionSnapshotEntity) _then;

/// Create a copy of PaymentSubscriptionSnapshotEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? provider = null,Object? currentProductId = null,Object? billingPeriod = null,Object? status = null,Object? currentPeriodStart = null,Object? currentPeriodEnd = null,Object? autoRenewing = null,Object? isTrial = null,Object? hasVerifiedTrialState = null,Object? trialEndsAt = freezed,Object? trialStartEventId = freezed,Object? pendingProductId = freezed,Object? pendingEffectiveAt = freezed,}) {
  return _then(PaymentSubscriptionSnapshotEntity(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as StorePaymentProvider,currentProductId: null == currentProductId ? _self.currentProductId : currentProductId // ignore: cast_nullable_to_non_nullable
as StoreProductId,billingPeriod: null == billingPeriod ? _self.billingPeriod : billingPeriod // ignore: cast_nullable_to_non_nullable
as StoreBillingPeriod,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StoreSubscriptionStatus,currentPeriodStart: null == currentPeriodStart ? _self.currentPeriodStart : currentPeriodStart // ignore: cast_nullable_to_non_nullable
as String,currentPeriodEnd: null == currentPeriodEnd ? _self.currentPeriodEnd : currentPeriodEnd // ignore: cast_nullable_to_non_nullable
as String,autoRenewing: null == autoRenewing ? _self.autoRenewing : autoRenewing // ignore: cast_nullable_to_non_nullable
as bool,isTrial: null == isTrial ? _self.isTrial : isTrial // ignore: cast_nullable_to_non_nullable
as bool,hasVerifiedTrialState: null == hasVerifiedTrialState ? _self.hasVerifiedTrialState : hasVerifiedTrialState // ignore: cast_nullable_to_non_nullable
as bool,trialEndsAt: freezed == trialEndsAt ? _self.trialEndsAt : trialEndsAt // ignore: cast_nullable_to_non_nullable
as String?,trialStartEventId: freezed == trialStartEventId ? _self.trialStartEventId : trialStartEventId // ignore: cast_nullable_to_non_nullable
as String?,pendingProductId: freezed == pendingProductId ? _self.pendingProductId : pendingProductId // ignore: cast_nullable_to_non_nullable
as StoreProductId?,pendingEffectiveAt: freezed == pendingEffectiveAt ? _self.pendingEffectiveAt : pendingEffectiveAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PaymentSubscriptionSnapshotEntity].
extension PaymentSubscriptionSnapshotEntityPatterns on PaymentSubscriptionSnapshotEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentSubscriptionSnapshotEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentSubscriptionSnapshotEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentSubscriptionSnapshotEntity value)  $default,){
final _that = this;
switch (_that) {
case _PaymentSubscriptionSnapshotEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentSubscriptionSnapshotEntity value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentSubscriptionSnapshotEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( StorePaymentProvider provider,  StoreProductId currentProductId,  StoreBillingPeriod billingPeriod,  StoreSubscriptionStatus status,  String currentPeriodStart,  String currentPeriodEnd,  bool autoRenewing,  bool isTrial,  bool hasVerifiedTrialState,  String? trialEndsAt,  String? trialStartEventId,  StoreProductId? pendingProductId,  String? pendingEffectiveAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentSubscriptionSnapshotEntity() when $default != null:
return $default(_that.provider,_that.currentProductId,_that.billingPeriod,_that.status,_that.currentPeriodStart,_that.currentPeriodEnd,_that.autoRenewing,_that.isTrial,_that.hasVerifiedTrialState,_that.trialEndsAt,_that.trialStartEventId,_that.pendingProductId,_that.pendingEffectiveAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( StorePaymentProvider provider,  StoreProductId currentProductId,  StoreBillingPeriod billingPeriod,  StoreSubscriptionStatus status,  String currentPeriodStart,  String currentPeriodEnd,  bool autoRenewing,  bool isTrial,  bool hasVerifiedTrialState,  String? trialEndsAt,  String? trialStartEventId,  StoreProductId? pendingProductId,  String? pendingEffectiveAt)  $default,) {final _that = this;
switch (_that) {
case _PaymentSubscriptionSnapshotEntity():
return $default(_that.provider,_that.currentProductId,_that.billingPeriod,_that.status,_that.currentPeriodStart,_that.currentPeriodEnd,_that.autoRenewing,_that.isTrial,_that.hasVerifiedTrialState,_that.trialEndsAt,_that.trialStartEventId,_that.pendingProductId,_that.pendingEffectiveAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( StorePaymentProvider provider,  StoreProductId currentProductId,  StoreBillingPeriod billingPeriod,  StoreSubscriptionStatus status,  String currentPeriodStart,  String currentPeriodEnd,  bool autoRenewing,  bool isTrial,  bool hasVerifiedTrialState,  String? trialEndsAt,  String? trialStartEventId,  StoreProductId? pendingProductId,  String? pendingEffectiveAt)?  $default,) {final _that = this;
switch (_that) {
case _PaymentSubscriptionSnapshotEntity() when $default != null:
return $default(_that.provider,_that.currentProductId,_that.billingPeriod,_that.status,_that.currentPeriodStart,_that.currentPeriodEnd,_that.autoRenewing,_that.isTrial,_that.hasVerifiedTrialState,_that.trialEndsAt,_that.trialStartEventId,_that.pendingProductId,_that.pendingEffectiveAt);case _:
  return null;

}
}

}

/// @nodoc


class _PaymentSubscriptionSnapshotEntity implements PaymentSubscriptionSnapshotEntity {
  const _PaymentSubscriptionSnapshotEntity({required this.provider, required this.currentProductId, required this.billingPeriod, required this.status, required this.currentPeriodStart, required this.currentPeriodEnd, required this.autoRenewing, this.isTrial = false, this.hasVerifiedTrialState = false, this.trialEndsAt, this.trialStartEventId, this.pendingProductId, this.pendingEffectiveAt});
  

/// Store that verified this subscription snapshot.
@override final  StorePaymentProvider provider;
/// Current approved Store product reported by the backend.
@override final  StoreProductId currentProductId;
/// Explicit monthly or yearly mapping for [currentProductId].
@override final  StoreBillingPeriod billingPeriod;
/// Server-normalized lifecycle status for billing display only.
@override final  StoreSubscriptionStatus status;
/// UTC ISO-8601 start of the current or most-recent verified period.
@override final  String currentPeriodStart;
/// UTC ISO-8601 end of the current or most-recent verified period.
@override final  String currentPeriodEnd;
/// Store-confirmed renewal preference; false does not independently mean Free.
@override final  bool autoRenewing;
/// Whether the backend verified this period as an active free trial.
@override@JsonKey() final  bool isTrial;
/// Whether the response explicitly identifies trial or paid status.
@override@JsonKey() final  bool hasVerifiedTrialState;
/// UTC ISO-8601 trial end; null outside a verified active free trial.
@override final  String? trialEndsAt;
/// Opaque backend identity for deduplicating this verified trial start.
@override final  String? trialStartEventId;
/// Store-confirmed next product, null when no scheduled change exists.
@override final  StoreProductId? pendingProductId;
/// UTC ISO-8601 effective instant for [pendingProductId], otherwise null.
@override final  String? pendingEffectiveAt;

/// Create a copy of PaymentSubscriptionSnapshotEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentSubscriptionSnapshotEntityCopyWith<_PaymentSubscriptionSnapshotEntity> get copyWith => __$PaymentSubscriptionSnapshotEntityCopyWithImpl<_PaymentSubscriptionSnapshotEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentSubscriptionSnapshotEntity&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.currentProductId, currentProductId) || other.currentProductId == currentProductId)&&(identical(other.billingPeriod, billingPeriod) || other.billingPeriod == billingPeriod)&&(identical(other.status, status) || other.status == status)&&(identical(other.currentPeriodStart, currentPeriodStart) || other.currentPeriodStart == currentPeriodStart)&&(identical(other.currentPeriodEnd, currentPeriodEnd) || other.currentPeriodEnd == currentPeriodEnd)&&(identical(other.autoRenewing, autoRenewing) || other.autoRenewing == autoRenewing)&&(identical(other.isTrial, isTrial) || other.isTrial == isTrial)&&(identical(other.hasVerifiedTrialState, hasVerifiedTrialState) || other.hasVerifiedTrialState == hasVerifiedTrialState)&&(identical(other.trialEndsAt, trialEndsAt) || other.trialEndsAt == trialEndsAt)&&(identical(other.trialStartEventId, trialStartEventId) || other.trialStartEventId == trialStartEventId)&&(identical(other.pendingProductId, pendingProductId) || other.pendingProductId == pendingProductId)&&(identical(other.pendingEffectiveAt, pendingEffectiveAt) || other.pendingEffectiveAt == pendingEffectiveAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,provider,currentProductId,billingPeriod,status,currentPeriodStart,currentPeriodEnd,autoRenewing,isTrial,hasVerifiedTrialState,trialEndsAt,trialStartEventId,pendingProductId,pendingEffectiveAt);
}

@override
String toString() {
    return 'PaymentSubscriptionSnapshotEntity(provider: $provider, currentProductId: $currentProductId, billingPeriod: $billingPeriod, status: $status, currentPeriodStart: $currentPeriodStart, currentPeriodEnd: $currentPeriodEnd, autoRenewing: $autoRenewing, isTrial: $isTrial, hasVerifiedTrialState: $hasVerifiedTrialState, trialEndsAt: $trialEndsAt, trialStartEventId: $trialStartEventId, pendingProductId: $pendingProductId, pendingEffectiveAt: $pendingEffectiveAt)';
}


}

/// @nodoc
abstract mixin class _$PaymentSubscriptionSnapshotEntityCopyWith<$Res> implements $PaymentSubscriptionSnapshotEntityCopyWith<$Res> {
  factory _$PaymentSubscriptionSnapshotEntityCopyWith(_PaymentSubscriptionSnapshotEntity value, $Res Function(_PaymentSubscriptionSnapshotEntity) _then) = __$PaymentSubscriptionSnapshotEntityCopyWithImpl;
@override @useResult
$Res call({
 StorePaymentProvider provider, StoreProductId currentProductId, StoreBillingPeriod billingPeriod, StoreSubscriptionStatus status, String currentPeriodStart, String currentPeriodEnd, bool autoRenewing, bool isTrial, bool hasVerifiedTrialState, String? trialEndsAt, String? trialStartEventId, StoreProductId? pendingProductId, String? pendingEffectiveAt
});




}
/// @nodoc
class __$PaymentSubscriptionSnapshotEntityCopyWithImpl<$Res>
    implements _$PaymentSubscriptionSnapshotEntityCopyWith<$Res> {
  __$PaymentSubscriptionSnapshotEntityCopyWithImpl(this._self, this._then);

  final _PaymentSubscriptionSnapshotEntity _self;
  final $Res Function(_PaymentSubscriptionSnapshotEntity) _then;

/// Create a copy of PaymentSubscriptionSnapshotEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? provider = null,Object? currentProductId = null,Object? billingPeriod = null,Object? status = null,Object? currentPeriodStart = null,Object? currentPeriodEnd = null,Object? autoRenewing = null,Object? isTrial = null,Object? hasVerifiedTrialState = null,Object? trialEndsAt = freezed,Object? trialStartEventId = freezed,Object? pendingProductId = freezed,Object? pendingEffectiveAt = freezed,}) {
  return _then(_PaymentSubscriptionSnapshotEntity(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as StorePaymentProvider,currentProductId: null == currentProductId ? _self.currentProductId : currentProductId // ignore: cast_nullable_to_non_nullable
as StoreProductId,billingPeriod: null == billingPeriod ? _self.billingPeriod : billingPeriod // ignore: cast_nullable_to_non_nullable
as StoreBillingPeriod,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StoreSubscriptionStatus,currentPeriodStart: null == currentPeriodStart ? _self.currentPeriodStart : currentPeriodStart // ignore: cast_nullable_to_non_nullable
as String,currentPeriodEnd: null == currentPeriodEnd ? _self.currentPeriodEnd : currentPeriodEnd // ignore: cast_nullable_to_non_nullable
as String,autoRenewing: null == autoRenewing ? _self.autoRenewing : autoRenewing // ignore: cast_nullable_to_non_nullable
as bool,isTrial: null == isTrial ? _self.isTrial : isTrial // ignore: cast_nullable_to_non_nullable
as bool,hasVerifiedTrialState: null == hasVerifiedTrialState ? _self.hasVerifiedTrialState : hasVerifiedTrialState // ignore: cast_nullable_to_non_nullable
as bool,trialEndsAt: freezed == trialEndsAt ? _self.trialEndsAt : trialEndsAt // ignore: cast_nullable_to_non_nullable
as String?,trialStartEventId: freezed == trialStartEventId ? _self.trialStartEventId : trialStartEventId // ignore: cast_nullable_to_non_nullable
as String?,pendingProductId: freezed == pendingProductId ? _self.pendingProductId : pendingProductId // ignore: cast_nullable_to_non_nullable
as StoreProductId?,pendingEffectiveAt: freezed == pendingEffectiveAt ? _self.pendingEffectiveAt : pendingEffectiveAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ConversationQuotaEntity {

/// Asks still available in the current period; never negative.
 int get remaining;/// The account tier's limit for the current period.
 int get limit;
/// Create a copy of ConversationQuotaEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationQuotaEntityCopyWith<ConversationQuotaEntity> get copyWith => _$ConversationQuotaEntityCopyWithImpl<ConversationQuotaEntity>(this as ConversationQuotaEntity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ConversationQuotaEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationQuotaEntity&&(identical(other.remaining, _this.remaining) || other.remaining == _this.remaining)&&(identical(other.limit, _this.limit) || other.limit == _this.limit));
}


@override
int get hashCode {
  final _this = this as ConversationQuotaEntity;
  return Object.hash(runtimeType,_this.remaining,_this.limit);
}

@override
String toString() {
  final _this = this as ConversationQuotaEntity;
  return 'ConversationQuotaEntity(remaining: ${_this.remaining}, limit: ${_this.limit})';
}


}

/// @nodoc
abstract mixin class $ConversationQuotaEntityCopyWith<$Res>  {
  factory $ConversationQuotaEntityCopyWith(ConversationQuotaEntity value, $Res Function(ConversationQuotaEntity) _then) = _$ConversationQuotaEntityCopyWithImpl;
@useResult
$Res call({
 int remaining, int limit
});




}
/// @nodoc
class _$ConversationQuotaEntityCopyWithImpl<$Res>
    implements $ConversationQuotaEntityCopyWith<$Res> {
  _$ConversationQuotaEntityCopyWithImpl(this._self, this._then);

  final ConversationQuotaEntity _self;
  final $Res Function(ConversationQuotaEntity) _then;

/// Create a copy of ConversationQuotaEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? remaining = null,Object? limit = null,}) {
  return _then(ConversationQuotaEntity(
remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ConversationQuotaEntity].
extension ConversationQuotaEntityPatterns on ConversationQuotaEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationQuotaEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationQuotaEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationQuotaEntity value)  $default,){
final _that = this;
switch (_that) {
case _ConversationQuotaEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationQuotaEntity value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationQuotaEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int remaining,  int limit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationQuotaEntity() when $default != null:
return $default(_that.remaining,_that.limit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int remaining,  int limit)  $default,) {final _that = this;
switch (_that) {
case _ConversationQuotaEntity():
return $default(_that.remaining,_that.limit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int remaining,  int limit)?  $default,) {final _that = this;
switch (_that) {
case _ConversationQuotaEntity() when $default != null:
return $default(_that.remaining,_that.limit);case _:
  return null;

}
}

}

/// @nodoc


class _ConversationQuotaEntity extends ConversationQuotaEntity {
  const _ConversationQuotaEntity({required this.remaining, required this.limit}): super._();
  

/// Asks still available in the current period; never negative.
@override final  int remaining;
/// The account tier's limit for the current period.
@override final  int limit;

/// Create a copy of ConversationQuotaEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationQuotaEntityCopyWith<_ConversationQuotaEntity> get copyWith => __$ConversationQuotaEntityCopyWithImpl<_ConversationQuotaEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationQuotaEntity&&(identical(other.remaining, remaining) || other.remaining == remaining)&&(identical(other.limit, limit) || other.limit == limit));
}


@override
int get hashCode {
    return Object.hash(runtimeType,remaining,limit);
}

@override
String toString() {
    return 'ConversationQuotaEntity(remaining: $remaining, limit: $limit)';
}


}

/// @nodoc
abstract mixin class _$ConversationQuotaEntityCopyWith<$Res> implements $ConversationQuotaEntityCopyWith<$Res> {
  factory _$ConversationQuotaEntityCopyWith(_ConversationQuotaEntity value, $Res Function(_ConversationQuotaEntity) _then) = __$ConversationQuotaEntityCopyWithImpl;
@override @useResult
$Res call({
 int remaining, int limit
});




}
/// @nodoc
class __$ConversationQuotaEntityCopyWithImpl<$Res>
    implements _$ConversationQuotaEntityCopyWith<$Res> {
  __$ConversationQuotaEntityCopyWithImpl(this._self, this._then);

  final _ConversationQuotaEntity _self;
  final $Res Function(_ConversationQuotaEntity) _then;

/// Create a copy of ConversationQuotaEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? remaining = null,Object? limit = null,}) {
  return _then(_ConversationQuotaEntity(
remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$PaymentStateSnapshotEntity {

/// Server-calculated entitlement used for every Free/Pro access decision.
 PaymentEntitlementEntity get entitlement;/// Latest verified Store subscription, null before any Store lineage exists.
 PaymentSubscriptionSnapshotEntity? get subscription;/// Conversation asks left in the current period, for display only.
 ConversationQuotaEntity get conversationQuota;/// Proof-specific attribution environment; unknown for old servers or reads.
 VerifiedPurchaseEnvironment get verifiedPurchaseEnvironment;/// Opaque backend identity of the exact matching verified purchase.
 String? get verifiedPurchaseEventId;
/// Create a copy of PaymentStateSnapshotEntity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentStateSnapshotEntityCopyWith<PaymentStateSnapshotEntity> get copyWith => _$PaymentStateSnapshotEntityCopyWithImpl<PaymentStateSnapshotEntity>(this as PaymentStateSnapshotEntity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PaymentStateSnapshotEntity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentStateSnapshotEntity&&(identical(other.entitlement, _this.entitlement) || other.entitlement == _this.entitlement)&&(identical(other.subscription, _this.subscription) || other.subscription == _this.subscription)&&(identical(other.conversationQuota, _this.conversationQuota) || other.conversationQuota == _this.conversationQuota)&&(identical(other.verifiedPurchaseEnvironment, _this.verifiedPurchaseEnvironment) || other.verifiedPurchaseEnvironment == _this.verifiedPurchaseEnvironment)&&(identical(other.verifiedPurchaseEventId, _this.verifiedPurchaseEventId) || other.verifiedPurchaseEventId == _this.verifiedPurchaseEventId));
}


@override
int get hashCode {
  final _this = this as PaymentStateSnapshotEntity;
  return Object.hash(runtimeType,_this.entitlement,_this.subscription,_this.conversationQuota,_this.verifiedPurchaseEnvironment,_this.verifiedPurchaseEventId);
}

@override
String toString() {
  final _this = this as PaymentStateSnapshotEntity;
  return 'PaymentStateSnapshotEntity(entitlement: ${_this.entitlement}, subscription: ${_this.subscription}, conversationQuota: ${_this.conversationQuota}, verifiedPurchaseEnvironment: ${_this.verifiedPurchaseEnvironment}, verifiedPurchaseEventId: ${_this.verifiedPurchaseEventId})';
}


}

/// @nodoc
abstract mixin class $PaymentStateSnapshotEntityCopyWith<$Res>  {
  factory $PaymentStateSnapshotEntityCopyWith(PaymentStateSnapshotEntity value, $Res Function(PaymentStateSnapshotEntity) _then) = _$PaymentStateSnapshotEntityCopyWithImpl;
@useResult
$Res call({
 PaymentEntitlementEntity entitlement, PaymentSubscriptionSnapshotEntity? subscription, ConversationQuotaEntity conversationQuota, VerifiedPurchaseEnvironment verifiedPurchaseEnvironment, String? verifiedPurchaseEventId
});


$PaymentEntitlementEntityCopyWith<$Res> get entitlement;$PaymentSubscriptionSnapshotEntityCopyWith<$Res>? get subscription;$ConversationQuotaEntityCopyWith<$Res> get conversationQuota;

}
/// @nodoc
class _$PaymentStateSnapshotEntityCopyWithImpl<$Res>
    implements $PaymentStateSnapshotEntityCopyWith<$Res> {
  _$PaymentStateSnapshotEntityCopyWithImpl(this._self, this._then);

  final PaymentStateSnapshotEntity _self;
  final $Res Function(PaymentStateSnapshotEntity) _then;

/// Create a copy of PaymentStateSnapshotEntity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entitlement = null,Object? subscription = freezed,Object? conversationQuota = null,Object? verifiedPurchaseEnvironment = null,Object? verifiedPurchaseEventId = freezed,}) {
  return _then(PaymentStateSnapshotEntity(
entitlement: null == entitlement ? _self.entitlement : entitlement // ignore: cast_nullable_to_non_nullable
as PaymentEntitlementEntity,subscription: freezed == subscription ? _self.subscription : subscription // ignore: cast_nullable_to_non_nullable
as PaymentSubscriptionSnapshotEntity?,conversationQuota: null == conversationQuota ? _self.conversationQuota : conversationQuota // ignore: cast_nullable_to_non_nullable
as ConversationQuotaEntity,verifiedPurchaseEnvironment: null == verifiedPurchaseEnvironment ? _self.verifiedPurchaseEnvironment : verifiedPurchaseEnvironment // ignore: cast_nullable_to_non_nullable
as VerifiedPurchaseEnvironment,verifiedPurchaseEventId: freezed == verifiedPurchaseEventId ? _self.verifiedPurchaseEventId : verifiedPurchaseEventId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of PaymentStateSnapshotEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentEntitlementEntityCopyWith<$Res> get entitlement {
  
  return $PaymentEntitlementEntityCopyWith<$Res>(_self.entitlement, (value) {
    return _then(_self.copyWith(entitlement: value));
  });
}/// Create a copy of PaymentStateSnapshotEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentSubscriptionSnapshotEntityCopyWith<$Res>? get subscription {
    if (_self.subscription == null) {
    return null;
  }

  return $PaymentSubscriptionSnapshotEntityCopyWith<$Res>(_self.subscription!, (value) {
    return _then(_self.copyWith(subscription: value));
  });
}/// Create a copy of PaymentStateSnapshotEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationQuotaEntityCopyWith<$Res> get conversationQuota {
  
  return $ConversationQuotaEntityCopyWith<$Res>(_self.conversationQuota, (value) {
    return _then(_self.copyWith(conversationQuota: value));
  });
}
}


/// Adds pattern-matching-related methods to [PaymentStateSnapshotEntity].
extension PaymentStateSnapshotEntityPatterns on PaymentStateSnapshotEntity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentStateSnapshotEntity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentStateSnapshotEntity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentStateSnapshotEntity value)  $default,){
final _that = this;
switch (_that) {
case _PaymentStateSnapshotEntity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentStateSnapshotEntity value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentStateSnapshotEntity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PaymentEntitlementEntity entitlement,  PaymentSubscriptionSnapshotEntity? subscription,  ConversationQuotaEntity conversationQuota,  VerifiedPurchaseEnvironment verifiedPurchaseEnvironment,  String? verifiedPurchaseEventId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentStateSnapshotEntity() when $default != null:
return $default(_that.entitlement,_that.subscription,_that.conversationQuota,_that.verifiedPurchaseEnvironment,_that.verifiedPurchaseEventId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PaymentEntitlementEntity entitlement,  PaymentSubscriptionSnapshotEntity? subscription,  ConversationQuotaEntity conversationQuota,  VerifiedPurchaseEnvironment verifiedPurchaseEnvironment,  String? verifiedPurchaseEventId)  $default,) {final _that = this;
switch (_that) {
case _PaymentStateSnapshotEntity():
return $default(_that.entitlement,_that.subscription,_that.conversationQuota,_that.verifiedPurchaseEnvironment,_that.verifiedPurchaseEventId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PaymentEntitlementEntity entitlement,  PaymentSubscriptionSnapshotEntity? subscription,  ConversationQuotaEntity conversationQuota,  VerifiedPurchaseEnvironment verifiedPurchaseEnvironment,  String? verifiedPurchaseEventId)?  $default,) {final _that = this;
switch (_that) {
case _PaymentStateSnapshotEntity() when $default != null:
return $default(_that.entitlement,_that.subscription,_that.conversationQuota,_that.verifiedPurchaseEnvironment,_that.verifiedPurchaseEventId);case _:
  return null;

}
}

}

/// @nodoc


class _PaymentStateSnapshotEntity extends PaymentStateSnapshotEntity {
  const _PaymentStateSnapshotEntity({required this.entitlement, this.subscription, this.conversationQuota = ConversationQuotaEntity.unknown, this.verifiedPurchaseEnvironment = VerifiedPurchaseEnvironment.unknown, this.verifiedPurchaseEventId}): super._();
  

/// Server-calculated entitlement used for every Free/Pro access decision.
@override final  PaymentEntitlementEntity entitlement;
/// Latest verified Store subscription, null before any Store lineage exists.
@override final  PaymentSubscriptionSnapshotEntity? subscription;
/// Conversation asks left in the current period, for display only.
@override@JsonKey() final  ConversationQuotaEntity conversationQuota;
/// Proof-specific attribution environment; unknown for old servers or reads.
@override@JsonKey() final  VerifiedPurchaseEnvironment verifiedPurchaseEnvironment;
/// Opaque backend identity of the exact matching verified purchase.
@override final  String? verifiedPurchaseEventId;

/// Create a copy of PaymentStateSnapshotEntity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentStateSnapshotEntityCopyWith<_PaymentStateSnapshotEntity> get copyWith => __$PaymentStateSnapshotEntityCopyWithImpl<_PaymentStateSnapshotEntity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentStateSnapshotEntity&&(identical(other.entitlement, entitlement) || other.entitlement == entitlement)&&(identical(other.subscription, subscription) || other.subscription == subscription)&&(identical(other.conversationQuota, conversationQuota) || other.conversationQuota == conversationQuota)&&(identical(other.verifiedPurchaseEnvironment, verifiedPurchaseEnvironment) || other.verifiedPurchaseEnvironment == verifiedPurchaseEnvironment)&&(identical(other.verifiedPurchaseEventId, verifiedPurchaseEventId) || other.verifiedPurchaseEventId == verifiedPurchaseEventId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,entitlement,subscription,conversationQuota,verifiedPurchaseEnvironment,verifiedPurchaseEventId);
}

@override
String toString() {
    return 'PaymentStateSnapshotEntity(entitlement: $entitlement, subscription: $subscription, conversationQuota: $conversationQuota, verifiedPurchaseEnvironment: $verifiedPurchaseEnvironment, verifiedPurchaseEventId: $verifiedPurchaseEventId)';
}


}

/// @nodoc
abstract mixin class _$PaymentStateSnapshotEntityCopyWith<$Res> implements $PaymentStateSnapshotEntityCopyWith<$Res> {
  factory _$PaymentStateSnapshotEntityCopyWith(_PaymentStateSnapshotEntity value, $Res Function(_PaymentStateSnapshotEntity) _then) = __$PaymentStateSnapshotEntityCopyWithImpl;
@override @useResult
$Res call({
 PaymentEntitlementEntity entitlement, PaymentSubscriptionSnapshotEntity? subscription, ConversationQuotaEntity conversationQuota, VerifiedPurchaseEnvironment verifiedPurchaseEnvironment, String? verifiedPurchaseEventId
});


@override $PaymentEntitlementEntityCopyWith<$Res> get entitlement;@override $PaymentSubscriptionSnapshotEntityCopyWith<$Res>? get subscription;@override $ConversationQuotaEntityCopyWith<$Res> get conversationQuota;

}
/// @nodoc
class __$PaymentStateSnapshotEntityCopyWithImpl<$Res>
    implements _$PaymentStateSnapshotEntityCopyWith<$Res> {
  __$PaymentStateSnapshotEntityCopyWithImpl(this._self, this._then);

  final _PaymentStateSnapshotEntity _self;
  final $Res Function(_PaymentStateSnapshotEntity) _then;

/// Create a copy of PaymentStateSnapshotEntity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entitlement = null,Object? subscription = freezed,Object? conversationQuota = null,Object? verifiedPurchaseEnvironment = null,Object? verifiedPurchaseEventId = freezed,}) {
  return _then(_PaymentStateSnapshotEntity(
entitlement: null == entitlement ? _self.entitlement : entitlement // ignore: cast_nullable_to_non_nullable
as PaymentEntitlementEntity,subscription: freezed == subscription ? _self.subscription : subscription // ignore: cast_nullable_to_non_nullable
as PaymentSubscriptionSnapshotEntity?,conversationQuota: null == conversationQuota ? _self.conversationQuota : conversationQuota // ignore: cast_nullable_to_non_nullable
as ConversationQuotaEntity,verifiedPurchaseEnvironment: null == verifiedPurchaseEnvironment ? _self.verifiedPurchaseEnvironment : verifiedPurchaseEnvironment // ignore: cast_nullable_to_non_nullable
as VerifiedPurchaseEnvironment,verifiedPurchaseEventId: freezed == verifiedPurchaseEventId ? _self.verifiedPurchaseEventId : verifiedPurchaseEventId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of PaymentStateSnapshotEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentEntitlementEntityCopyWith<$Res> get entitlement {
  
  return $PaymentEntitlementEntityCopyWith<$Res>(_self.entitlement, (value) {
    return _then(_self.copyWith(entitlement: value));
  });
}/// Create a copy of PaymentStateSnapshotEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentSubscriptionSnapshotEntityCopyWith<$Res>? get subscription {
    if (_self.subscription == null) {
    return null;
  }

  return $PaymentSubscriptionSnapshotEntityCopyWith<$Res>(_self.subscription!, (value) {
    return _then(_self.copyWith(subscription: value));
  });
}/// Create a copy of PaymentStateSnapshotEntity
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationQuotaEntityCopyWith<$Res> get conversationQuota {
  
  return $ConversationQuotaEntityCopyWith<$Res>(_self.conversationQuota, (value) {
    return _then(_self.copyWith(conversationQuota: value));
  });
}
}

// dart format on
