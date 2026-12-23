// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payment_state_snapshot_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PaymentStateSnapshotModel {

/// `entitlement` contains the sole backend-derived Free or Pro access decision.
 PaymentEntitlementModel get entitlement;/// `subscription` is null before any Store lineage exists for the account.
 PaymentSubscriptionSnapshotModel? get subscription;/// `conversationQuota` is absent on servers older than the quota contract.
 ConversationQuotaModel? get conversationQuota;
/// Create a copy of PaymentStateSnapshotModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentStateSnapshotModelCopyWith<PaymentStateSnapshotModel> get copyWith => _$PaymentStateSnapshotModelCopyWithImpl<PaymentStateSnapshotModel>(this as PaymentStateSnapshotModel, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PaymentStateSnapshotModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentStateSnapshotModel&&(identical(other.entitlement, _this.entitlement) || other.entitlement == _this.entitlement)&&(identical(other.subscription, _this.subscription) || other.subscription == _this.subscription)&&(identical(other.conversationQuota, _this.conversationQuota) || other.conversationQuota == _this.conversationQuota));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PaymentStateSnapshotModel;
  return Object.hash(runtimeType,_this.entitlement,_this.subscription,_this.conversationQuota);
}

@override
String toString() {
  final _this = this as PaymentStateSnapshotModel;
  return 'PaymentStateSnapshotModel(entitlement: ${_this.entitlement}, subscription: ${_this.subscription}, conversationQuota: ${_this.conversationQuota})';
}


}

/// @nodoc
abstract mixin class $PaymentStateSnapshotModelCopyWith<$Res>  {
  factory $PaymentStateSnapshotModelCopyWith(PaymentStateSnapshotModel value, $Res Function(PaymentStateSnapshotModel) _then) = _$PaymentStateSnapshotModelCopyWithImpl;
@useResult
$Res call({
 PaymentEntitlementModel entitlement, PaymentSubscriptionSnapshotModel? subscription, ConversationQuotaModel? conversationQuota
});


$PaymentEntitlementModelCopyWith<$Res> get entitlement;$PaymentSubscriptionSnapshotModelCopyWith<$Res>? get subscription;$ConversationQuotaModelCopyWith<$Res>? get conversationQuota;

}
/// @nodoc
class _$PaymentStateSnapshotModelCopyWithImpl<$Res>
    implements $PaymentStateSnapshotModelCopyWith<$Res> {
  _$PaymentStateSnapshotModelCopyWithImpl(this._self, this._then);

  final PaymentStateSnapshotModel _self;
  final $Res Function(PaymentStateSnapshotModel) _then;

/// Create a copy of PaymentStateSnapshotModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entitlement = null,Object? subscription = freezed,Object? conversationQuota = freezed,}) {
  return _then(PaymentStateSnapshotModel(
entitlement: null == entitlement ? _self.entitlement : entitlement // ignore: cast_nullable_to_non_nullable
as PaymentEntitlementModel,subscription: freezed == subscription ? _self.subscription : subscription // ignore: cast_nullable_to_non_nullable
as PaymentSubscriptionSnapshotModel?,conversationQuota: freezed == conversationQuota ? _self.conversationQuota : conversationQuota // ignore: cast_nullable_to_non_nullable
as ConversationQuotaModel?,
  ));
}
/// Create a copy of PaymentStateSnapshotModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentEntitlementModelCopyWith<$Res> get entitlement {
  
  return $PaymentEntitlementModelCopyWith<$Res>(_self.entitlement, (value) {
    return _then(_self.copyWith(entitlement: value));
  });
}/// Create a copy of PaymentStateSnapshotModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentSubscriptionSnapshotModelCopyWith<$Res>? get subscription {
    if (_self.subscription == null) {
    return null;
  }

  return $PaymentSubscriptionSnapshotModelCopyWith<$Res>(_self.subscription!, (value) {
    return _then(_self.copyWith(subscription: value));
  });
}/// Create a copy of PaymentStateSnapshotModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationQuotaModelCopyWith<$Res>? get conversationQuota {
    if (_self.conversationQuota == null) {
    return null;
  }

  return $ConversationQuotaModelCopyWith<$Res>(_self.conversationQuota!, (value) {
    return _then(_self.copyWith(conversationQuota: value));
  });
}
}


/// Adds pattern-matching-related methods to [PaymentStateSnapshotModel].
extension PaymentStateSnapshotModelPatterns on PaymentStateSnapshotModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentStateSnapshotModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentStateSnapshotModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentStateSnapshotModel value)  $default,){
final _that = this;
switch (_that) {
case _PaymentStateSnapshotModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentStateSnapshotModel value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentStateSnapshotModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PaymentEntitlementModel entitlement,  PaymentSubscriptionSnapshotModel? subscription,  ConversationQuotaModel? conversationQuota)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentStateSnapshotModel() when $default != null:
return $default(_that.entitlement,_that.subscription,_that.conversationQuota);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PaymentEntitlementModel entitlement,  PaymentSubscriptionSnapshotModel? subscription,  ConversationQuotaModel? conversationQuota)  $default,) {final _that = this;
switch (_that) {
case _PaymentStateSnapshotModel():
return $default(_that.entitlement,_that.subscription,_that.conversationQuota);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PaymentEntitlementModel entitlement,  PaymentSubscriptionSnapshotModel? subscription,  ConversationQuotaModel? conversationQuota)?  $default,) {final _that = this;
switch (_that) {
case _PaymentStateSnapshotModel() when $default != null:
return $default(_that.entitlement,_that.subscription,_that.conversationQuota);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PaymentStateSnapshotModel implements PaymentStateSnapshotModel {
  const _PaymentStateSnapshotModel({required this.entitlement, this.subscription, this.conversationQuota});
  factory _PaymentStateSnapshotModel.fromJson(Map<String, dynamic> json) => _$PaymentStateSnapshotModelFromJson(json);

/// `entitlement` contains the sole backend-derived Free or Pro access decision.
@override final  PaymentEntitlementModel entitlement;
/// `subscription` is null before any Store lineage exists for the account.
@override final  PaymentSubscriptionSnapshotModel? subscription;
/// `conversationQuota` is absent on servers older than the quota contract.
@override final  ConversationQuotaModel? conversationQuota;

/// Create a copy of PaymentStateSnapshotModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentStateSnapshotModelCopyWith<_PaymentStateSnapshotModel> get copyWith => __$PaymentStateSnapshotModelCopyWithImpl<_PaymentStateSnapshotModel>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentStateSnapshotModel&&(identical(other.entitlement, entitlement) || other.entitlement == entitlement)&&(identical(other.subscription, subscription) || other.subscription == subscription)&&(identical(other.conversationQuota, conversationQuota) || other.conversationQuota == conversationQuota));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,entitlement,subscription,conversationQuota);
}

@override
String toString() {
    return 'PaymentStateSnapshotModel(entitlement: $entitlement, subscription: $subscription, conversationQuota: $conversationQuota)';
}


}

/// @nodoc
abstract mixin class _$PaymentStateSnapshotModelCopyWith<$Res> implements $PaymentStateSnapshotModelCopyWith<$Res> {
  factory _$PaymentStateSnapshotModelCopyWith(_PaymentStateSnapshotModel value, $Res Function(_PaymentStateSnapshotModel) _then) = __$PaymentStateSnapshotModelCopyWithImpl;
@override @useResult
$Res call({
 PaymentEntitlementModel entitlement, PaymentSubscriptionSnapshotModel? subscription, ConversationQuotaModel? conversationQuota
});


@override $PaymentEntitlementModelCopyWith<$Res> get entitlement;@override $PaymentSubscriptionSnapshotModelCopyWith<$Res>? get subscription;@override $ConversationQuotaModelCopyWith<$Res>? get conversationQuota;

}
/// @nodoc
class __$PaymentStateSnapshotModelCopyWithImpl<$Res>
    implements _$PaymentStateSnapshotModelCopyWith<$Res> {
  __$PaymentStateSnapshotModelCopyWithImpl(this._self, this._then);

  final _PaymentStateSnapshotModel _self;
  final $Res Function(_PaymentStateSnapshotModel) _then;

/// Create a copy of PaymentStateSnapshotModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entitlement = null,Object? subscription = freezed,Object? conversationQuota = freezed,}) {
  return _then(_PaymentStateSnapshotModel(
entitlement: null == entitlement ? _self.entitlement : entitlement // ignore: cast_nullable_to_non_nullable
as PaymentEntitlementModel,subscription: freezed == subscription ? _self.subscription : subscription // ignore: cast_nullable_to_non_nullable
as PaymentSubscriptionSnapshotModel?,conversationQuota: freezed == conversationQuota ? _self.conversationQuota : conversationQuota // ignore: cast_nullable_to_non_nullable
as ConversationQuotaModel?,
  ));
}

/// Create a copy of PaymentStateSnapshotModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentEntitlementModelCopyWith<$Res> get entitlement {
  
  return $PaymentEntitlementModelCopyWith<$Res>(_self.entitlement, (value) {
    return _then(_self.copyWith(entitlement: value));
  });
}/// Create a copy of PaymentStateSnapshotModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentSubscriptionSnapshotModelCopyWith<$Res>? get subscription {
    if (_self.subscription == null) {
    return null;
  }

  return $PaymentSubscriptionSnapshotModelCopyWith<$Res>(_self.subscription!, (value) {
    return _then(_self.copyWith(subscription: value));
  });
}/// Create a copy of PaymentStateSnapshotModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationQuotaModelCopyWith<$Res>? get conversationQuota {
    if (_self.conversationQuota == null) {
    return null;
  }

  return $ConversationQuotaModelCopyWith<$Res>(_self.conversationQuota!, (value) {
    return _then(_self.copyWith(conversationQuota: value));
  });
}
}


/// @nodoc
mixin _$ConversationQuotaModel {

/// `remaining` is the server-counted asks left in the current period.
 int get remaining;/// `limit` is the account tier's allowance for the current period.
 int get limit;
/// Create a copy of ConversationQuotaModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationQuotaModelCopyWith<ConversationQuotaModel> get copyWith => _$ConversationQuotaModelCopyWithImpl<ConversationQuotaModel>(this as ConversationQuotaModel, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ConversationQuotaModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationQuotaModel&&(identical(other.remaining, _this.remaining) || other.remaining == _this.remaining)&&(identical(other.limit, _this.limit) || other.limit == _this.limit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ConversationQuotaModel;
  return Object.hash(runtimeType,_this.remaining,_this.limit);
}

@override
String toString() {
  final _this = this as ConversationQuotaModel;
  return 'ConversationQuotaModel(remaining: ${_this.remaining}, limit: ${_this.limit})';
}


}

/// @nodoc
abstract mixin class $ConversationQuotaModelCopyWith<$Res>  {
  factory $ConversationQuotaModelCopyWith(ConversationQuotaModel value, $Res Function(ConversationQuotaModel) _then) = _$ConversationQuotaModelCopyWithImpl;
@useResult
$Res call({
 int remaining, int limit
});




}
/// @nodoc
class _$ConversationQuotaModelCopyWithImpl<$Res>
    implements $ConversationQuotaModelCopyWith<$Res> {
  _$ConversationQuotaModelCopyWithImpl(this._self, this._then);

  final ConversationQuotaModel _self;
  final $Res Function(ConversationQuotaModel) _then;

/// Create a copy of ConversationQuotaModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? remaining = null,Object? limit = null,}) {
  return _then(ConversationQuotaModel(
remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ConversationQuotaModel].
extension ConversationQuotaModelPatterns on ConversationQuotaModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationQuotaModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationQuotaModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationQuotaModel value)  $default,){
final _that = this;
switch (_that) {
case _ConversationQuotaModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationQuotaModel value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationQuotaModel() when $default != null:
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
case _ConversationQuotaModel() when $default != null:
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
case _ConversationQuotaModel():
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
case _ConversationQuotaModel() when $default != null:
return $default(_that.remaining,_that.limit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ConversationQuotaModel extends ConversationQuotaModel {
  const _ConversationQuotaModel({required this.remaining, required this.limit}): super._();
  factory _ConversationQuotaModel.fromJson(Map<String, dynamic> json) => _$ConversationQuotaModelFromJson(json);

/// `remaining` is the server-counted asks left in the current period.
@override final  int remaining;
/// `limit` is the account tier's allowance for the current period.
@override final  int limit;

/// Create a copy of ConversationQuotaModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationQuotaModelCopyWith<_ConversationQuotaModel> get copyWith => __$ConversationQuotaModelCopyWithImpl<_ConversationQuotaModel>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationQuotaModel&&(identical(other.remaining, remaining) || other.remaining == remaining)&&(identical(other.limit, limit) || other.limit == limit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,remaining,limit);
}

@override
String toString() {
    return 'ConversationQuotaModel(remaining: $remaining, limit: $limit)';
}


}

/// @nodoc
abstract mixin class _$ConversationQuotaModelCopyWith<$Res> implements $ConversationQuotaModelCopyWith<$Res> {
  factory _$ConversationQuotaModelCopyWith(_ConversationQuotaModel value, $Res Function(_ConversationQuotaModel) _then) = __$ConversationQuotaModelCopyWithImpl;
@override @useResult
$Res call({
 int remaining, int limit
});




}
/// @nodoc
class __$ConversationQuotaModelCopyWithImpl<$Res>
    implements _$ConversationQuotaModelCopyWith<$Res> {
  __$ConversationQuotaModelCopyWithImpl(this._self, this._then);

  final _ConversationQuotaModel _self;
  final $Res Function(_ConversationQuotaModel) _then;

/// Create a copy of ConversationQuotaModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? remaining = null,Object? limit = null,}) {
  return _then(_ConversationQuotaModel(
remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as int,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PaymentEntitlementModel {

/// `plan` is `free` or `pro`. An additive value fails closed to `free`,
/// so an older app can never grant paid access for an unknown tier.
@JsonKey(unknownEnumValue: PaymentPlan.free) PaymentPlan get plan;
/// Create a copy of PaymentEntitlementModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentEntitlementModelCopyWith<PaymentEntitlementModel> get copyWith => _$PaymentEntitlementModelCopyWithImpl<PaymentEntitlementModel>(this as PaymentEntitlementModel, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PaymentEntitlementModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentEntitlementModel&&(identical(other.plan, _this.plan) || other.plan == _this.plan));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PaymentEntitlementModel;
  return Object.hash(runtimeType,_this.plan);
}

@override
String toString() {
  final _this = this as PaymentEntitlementModel;
  return 'PaymentEntitlementModel(plan: ${_this.plan})';
}


}

/// @nodoc
abstract mixin class $PaymentEntitlementModelCopyWith<$Res>  {
  factory $PaymentEntitlementModelCopyWith(PaymentEntitlementModel value, $Res Function(PaymentEntitlementModel) _then) = _$PaymentEntitlementModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: PaymentPlan.free) PaymentPlan plan
});




}
/// @nodoc
class _$PaymentEntitlementModelCopyWithImpl<$Res>
    implements $PaymentEntitlementModelCopyWith<$Res> {
  _$PaymentEntitlementModelCopyWithImpl(this._self, this._then);

  final PaymentEntitlementModel _self;
  final $Res Function(PaymentEntitlementModel) _then;

/// Create a copy of PaymentEntitlementModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? plan = null,}) {
  return _then(PaymentEntitlementModel(
plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as PaymentPlan,
  ));
}

}


/// Adds pattern-matching-related methods to [PaymentEntitlementModel].
extension PaymentEntitlementModelPatterns on PaymentEntitlementModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentEntitlementModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentEntitlementModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentEntitlementModel value)  $default,){
final _that = this;
switch (_that) {
case _PaymentEntitlementModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentEntitlementModel value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentEntitlementModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: PaymentPlan.free)  PaymentPlan plan)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentEntitlementModel() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: PaymentPlan.free)  PaymentPlan plan)  $default,) {final _that = this;
switch (_that) {
case _PaymentEntitlementModel():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: PaymentPlan.free)  PaymentPlan plan)?  $default,) {final _that = this;
switch (_that) {
case _PaymentEntitlementModel() when $default != null:
return $default(_that.plan);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PaymentEntitlementModel extends PaymentEntitlementModel {
  const _PaymentEntitlementModel({@JsonKey(unknownEnumValue: PaymentPlan.free) required this.plan}): super._();
  factory _PaymentEntitlementModel.fromJson(Map<String, dynamic> json) => _$PaymentEntitlementModelFromJson(json);

/// `plan` is `free` or `pro`. An additive value fails closed to `free`,
/// so an older app can never grant paid access for an unknown tier.
@override@JsonKey(unknownEnumValue: PaymentPlan.free) final  PaymentPlan plan;

/// Create a copy of PaymentEntitlementModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentEntitlementModelCopyWith<_PaymentEntitlementModel> get copyWith => __$PaymentEntitlementModelCopyWithImpl<_PaymentEntitlementModel>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentEntitlementModel&&(identical(other.plan, plan) || other.plan == plan));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,plan);
}

@override
String toString() {
    return 'PaymentEntitlementModel(plan: $plan)';
}


}

/// @nodoc
abstract mixin class _$PaymentEntitlementModelCopyWith<$Res> implements $PaymentEntitlementModelCopyWith<$Res> {
  factory _$PaymentEntitlementModelCopyWith(_PaymentEntitlementModel value, $Res Function(_PaymentEntitlementModel) _then) = __$PaymentEntitlementModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: PaymentPlan.free) PaymentPlan plan
});




}
/// @nodoc
class __$PaymentEntitlementModelCopyWithImpl<$Res>
    implements _$PaymentEntitlementModelCopyWith<$Res> {
  __$PaymentEntitlementModelCopyWithImpl(this._self, this._then);

  final _PaymentEntitlementModel _self;
  final $Res Function(_PaymentEntitlementModel) _then;

/// Create a copy of PaymentEntitlementModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? plan = null,}) {
  return _then(_PaymentEntitlementModel(
plan: null == plan ? _self.plan : plan // ignore: cast_nullable_to_non_nullable
as PaymentPlan,
  ));
}


}


/// @nodoc
mixin _$PaymentSubscriptionSnapshotModel {

/// `provider` is the verifying Store; unknown values fail fast.
 StorePaymentProvider get provider;/// `currentProductId` is one approved Store identifier; unknown values
/// fail fast rather than inventing a paid product.
 StoreProductId get currentProductId;/// `billingPeriod` is monthly or yearly; unknown values fail fast.
 StoreBillingPeriod get billingPeriod;/// `status` is a closed persisted lifecycle; unknown values fail fast.
 StoreSubscriptionStatus get status;/// `currentPeriodStart` is a UTC ISO-8601 timestamp retained as opaque wire text.
 String get currentPeriodStart;/// `currentPeriodEnd` is a UTC ISO-8601 timestamp retained as opaque wire text.
 String get currentPeriodEnd;/// `autoRenewing` is the Store-confirmed renewal preference.
 bool get autoRenewing;/// Whether this is a verified trial. Null means the server did not report it.
 bool? get isTrial;/// `trialEndsAt` is a UTC ISO-8601 instant; null outside an active trial or on older servers.
 String? get trialEndsAt;/// `trialStartEventId` is an opaque stable conversion key; null for unknown/non-trial state and older servers.
 String? get trialStartEventId;/// `pendingProductId` is null unless the Store confirmed a next product;
/// an unknown non-null identifier fails fast.
 StoreProductId? get pendingProductId;/// `pendingEffectiveAt` is null unless the Store has confirmed a pending product.
 String? get pendingEffectiveAt;
/// Create a copy of PaymentSubscriptionSnapshotModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentSubscriptionSnapshotModelCopyWith<PaymentSubscriptionSnapshotModel> get copyWith => _$PaymentSubscriptionSnapshotModelCopyWithImpl<PaymentSubscriptionSnapshotModel>(this as PaymentSubscriptionSnapshotModel, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PaymentSubscriptionSnapshotModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentSubscriptionSnapshotModel&&(identical(other.provider, _this.provider) || other.provider == _this.provider)&&(identical(other.currentProductId, _this.currentProductId) || other.currentProductId == _this.currentProductId)&&(identical(other.billingPeriod, _this.billingPeriod) || other.billingPeriod == _this.billingPeriod)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.currentPeriodStart, _this.currentPeriodStart) || other.currentPeriodStart == _this.currentPeriodStart)&&(identical(other.currentPeriodEnd, _this.currentPeriodEnd) || other.currentPeriodEnd == _this.currentPeriodEnd)&&(identical(other.autoRenewing, _this.autoRenewing) || other.autoRenewing == _this.autoRenewing)&&(identical(other.isTrial, _this.isTrial) || other.isTrial == _this.isTrial)&&(identical(other.trialEndsAt, _this.trialEndsAt) || other.trialEndsAt == _this.trialEndsAt)&&(identical(other.trialStartEventId, _this.trialStartEventId) || other.trialStartEventId == _this.trialStartEventId)&&(identical(other.pendingProductId, _this.pendingProductId) || other.pendingProductId == _this.pendingProductId)&&(identical(other.pendingEffectiveAt, _this.pendingEffectiveAt) || other.pendingEffectiveAt == _this.pendingEffectiveAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PaymentSubscriptionSnapshotModel;
  return Object.hash(runtimeType,_this.provider,_this.currentProductId,_this.billingPeriod,_this.status,_this.currentPeriodStart,_this.currentPeriodEnd,_this.autoRenewing,_this.isTrial,_this.trialEndsAt,_this.trialStartEventId,_this.pendingProductId,_this.pendingEffectiveAt);
}

@override
String toString() {
  final _this = this as PaymentSubscriptionSnapshotModel;
  return 'PaymentSubscriptionSnapshotModel(provider: ${_this.provider}, currentProductId: ${_this.currentProductId}, billingPeriod: ${_this.billingPeriod}, status: ${_this.status}, currentPeriodStart: ${_this.currentPeriodStart}, currentPeriodEnd: ${_this.currentPeriodEnd}, autoRenewing: ${_this.autoRenewing}, isTrial: ${_this.isTrial}, trialEndsAt: ${_this.trialEndsAt}, trialStartEventId: ${_this.trialStartEventId}, pendingProductId: ${_this.pendingProductId}, pendingEffectiveAt: ${_this.pendingEffectiveAt})';
}


}

/// @nodoc
abstract mixin class $PaymentSubscriptionSnapshotModelCopyWith<$Res>  {
  factory $PaymentSubscriptionSnapshotModelCopyWith(PaymentSubscriptionSnapshotModel value, $Res Function(PaymentSubscriptionSnapshotModel) _then) = _$PaymentSubscriptionSnapshotModelCopyWithImpl;
@useResult
$Res call({
 StorePaymentProvider provider, StoreProductId currentProductId, StoreBillingPeriod billingPeriod, StoreSubscriptionStatus status, String currentPeriodStart, String currentPeriodEnd, bool autoRenewing, bool? isTrial, String? trialEndsAt, String? trialStartEventId, StoreProductId? pendingProductId, String? pendingEffectiveAt
});




}
/// @nodoc
class _$PaymentSubscriptionSnapshotModelCopyWithImpl<$Res>
    implements $PaymentSubscriptionSnapshotModelCopyWith<$Res> {
  _$PaymentSubscriptionSnapshotModelCopyWithImpl(this._self, this._then);

  final PaymentSubscriptionSnapshotModel _self;
  final $Res Function(PaymentSubscriptionSnapshotModel) _then;

/// Create a copy of PaymentSubscriptionSnapshotModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? provider = null,Object? currentProductId = null,Object? billingPeriod = null,Object? status = null,Object? currentPeriodStart = null,Object? currentPeriodEnd = null,Object? autoRenewing = null,Object? isTrial = freezed,Object? trialEndsAt = freezed,Object? trialStartEventId = freezed,Object? pendingProductId = freezed,Object? pendingEffectiveAt = freezed,}) {
  return _then(PaymentSubscriptionSnapshotModel(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as StorePaymentProvider,currentProductId: null == currentProductId ? _self.currentProductId : currentProductId // ignore: cast_nullable_to_non_nullable
as StoreProductId,billingPeriod: null == billingPeriod ? _self.billingPeriod : billingPeriod // ignore: cast_nullable_to_non_nullable
as StoreBillingPeriod,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StoreSubscriptionStatus,currentPeriodStart: null == currentPeriodStart ? _self.currentPeriodStart : currentPeriodStart // ignore: cast_nullable_to_non_nullable
as String,currentPeriodEnd: null == currentPeriodEnd ? _self.currentPeriodEnd : currentPeriodEnd // ignore: cast_nullable_to_non_nullable
as String,autoRenewing: null == autoRenewing ? _self.autoRenewing : autoRenewing // ignore: cast_nullable_to_non_nullable
as bool,isTrial: freezed == isTrial ? _self.isTrial : isTrial // ignore: cast_nullable_to_non_nullable
as bool?,trialEndsAt: freezed == trialEndsAt ? _self.trialEndsAt : trialEndsAt // ignore: cast_nullable_to_non_nullable
as String?,trialStartEventId: freezed == trialStartEventId ? _self.trialStartEventId : trialStartEventId // ignore: cast_nullable_to_non_nullable
as String?,pendingProductId: freezed == pendingProductId ? _self.pendingProductId : pendingProductId // ignore: cast_nullable_to_non_nullable
as StoreProductId?,pendingEffectiveAt: freezed == pendingEffectiveAt ? _self.pendingEffectiveAt : pendingEffectiveAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PaymentSubscriptionSnapshotModel].
extension PaymentSubscriptionSnapshotModelPatterns on PaymentSubscriptionSnapshotModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentSubscriptionSnapshotModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentSubscriptionSnapshotModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentSubscriptionSnapshotModel value)  $default,){
final _that = this;
switch (_that) {
case _PaymentSubscriptionSnapshotModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentSubscriptionSnapshotModel value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentSubscriptionSnapshotModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( StorePaymentProvider provider,  StoreProductId currentProductId,  StoreBillingPeriod billingPeriod,  StoreSubscriptionStatus status,  String currentPeriodStart,  String currentPeriodEnd,  bool autoRenewing,  bool? isTrial,  String? trialEndsAt,  String? trialStartEventId,  StoreProductId? pendingProductId,  String? pendingEffectiveAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentSubscriptionSnapshotModel() when $default != null:
return $default(_that.provider,_that.currentProductId,_that.billingPeriod,_that.status,_that.currentPeriodStart,_that.currentPeriodEnd,_that.autoRenewing,_that.isTrial,_that.trialEndsAt,_that.trialStartEventId,_that.pendingProductId,_that.pendingEffectiveAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( StorePaymentProvider provider,  StoreProductId currentProductId,  StoreBillingPeriod billingPeriod,  StoreSubscriptionStatus status,  String currentPeriodStart,  String currentPeriodEnd,  bool autoRenewing,  bool? isTrial,  String? trialEndsAt,  String? trialStartEventId,  StoreProductId? pendingProductId,  String? pendingEffectiveAt)  $default,) {final _that = this;
switch (_that) {
case _PaymentSubscriptionSnapshotModel():
return $default(_that.provider,_that.currentProductId,_that.billingPeriod,_that.status,_that.currentPeriodStart,_that.currentPeriodEnd,_that.autoRenewing,_that.isTrial,_that.trialEndsAt,_that.trialStartEventId,_that.pendingProductId,_that.pendingEffectiveAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( StorePaymentProvider provider,  StoreProductId currentProductId,  StoreBillingPeriod billingPeriod,  StoreSubscriptionStatus status,  String currentPeriodStart,  String currentPeriodEnd,  bool autoRenewing,  bool? isTrial,  String? trialEndsAt,  String? trialStartEventId,  StoreProductId? pendingProductId,  String? pendingEffectiveAt)?  $default,) {final _that = this;
switch (_that) {
case _PaymentSubscriptionSnapshotModel() when $default != null:
return $default(_that.provider,_that.currentProductId,_that.billingPeriod,_that.status,_that.currentPeriodStart,_that.currentPeriodEnd,_that.autoRenewing,_that.isTrial,_that.trialEndsAt,_that.trialStartEventId,_that.pendingProductId,_that.pendingEffectiveAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PaymentSubscriptionSnapshotModel extends PaymentSubscriptionSnapshotModel {
  const _PaymentSubscriptionSnapshotModel({required this.provider, required this.currentProductId, required this.billingPeriod, required this.status, required this.currentPeriodStart, required this.currentPeriodEnd, required this.autoRenewing, this.isTrial, this.trialEndsAt, this.trialStartEventId, this.pendingProductId, this.pendingEffectiveAt}): super._();
  factory _PaymentSubscriptionSnapshotModel.fromJson(Map<String, dynamic> json) => _$PaymentSubscriptionSnapshotModelFromJson(json);

/// `provider` is the verifying Store; unknown values fail fast.
@override final  StorePaymentProvider provider;
/// `currentProductId` is one approved Store identifier; unknown values
/// fail fast rather than inventing a paid product.
@override final  StoreProductId currentProductId;
/// `billingPeriod` is monthly or yearly; unknown values fail fast.
@override final  StoreBillingPeriod billingPeriod;
/// `status` is a closed persisted lifecycle; unknown values fail fast.
@override final  StoreSubscriptionStatus status;
/// `currentPeriodStart` is a UTC ISO-8601 timestamp retained as opaque wire text.
@override final  String currentPeriodStart;
/// `currentPeriodEnd` is a UTC ISO-8601 timestamp retained as opaque wire text.
@override final  String currentPeriodEnd;
/// `autoRenewing` is the Store-confirmed renewal preference.
@override final  bool autoRenewing;
/// Whether this is a verified trial. Null means the server did not report it.
@override final  bool? isTrial;
/// `trialEndsAt` is a UTC ISO-8601 instant; null outside an active trial or on older servers.
@override final  String? trialEndsAt;
/// `trialStartEventId` is an opaque stable conversion key; null for unknown/non-trial state and older servers.
@override final  String? trialStartEventId;
/// `pendingProductId` is null unless the Store confirmed a next product;
/// an unknown non-null identifier fails fast.
@override final  StoreProductId? pendingProductId;
/// `pendingEffectiveAt` is null unless the Store has confirmed a pending product.
@override final  String? pendingEffectiveAt;

/// Create a copy of PaymentSubscriptionSnapshotModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentSubscriptionSnapshotModelCopyWith<_PaymentSubscriptionSnapshotModel> get copyWith => __$PaymentSubscriptionSnapshotModelCopyWithImpl<_PaymentSubscriptionSnapshotModel>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentSubscriptionSnapshotModel&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.currentProductId, currentProductId) || other.currentProductId == currentProductId)&&(identical(other.billingPeriod, billingPeriod) || other.billingPeriod == billingPeriod)&&(identical(other.status, status) || other.status == status)&&(identical(other.currentPeriodStart, currentPeriodStart) || other.currentPeriodStart == currentPeriodStart)&&(identical(other.currentPeriodEnd, currentPeriodEnd) || other.currentPeriodEnd == currentPeriodEnd)&&(identical(other.autoRenewing, autoRenewing) || other.autoRenewing == autoRenewing)&&(identical(other.isTrial, isTrial) || other.isTrial == isTrial)&&(identical(other.trialEndsAt, trialEndsAt) || other.trialEndsAt == trialEndsAt)&&(identical(other.trialStartEventId, trialStartEventId) || other.trialStartEventId == trialStartEventId)&&(identical(other.pendingProductId, pendingProductId) || other.pendingProductId == pendingProductId)&&(identical(other.pendingEffectiveAt, pendingEffectiveAt) || other.pendingEffectiveAt == pendingEffectiveAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,provider,currentProductId,billingPeriod,status,currentPeriodStart,currentPeriodEnd,autoRenewing,isTrial,trialEndsAt,trialStartEventId,pendingProductId,pendingEffectiveAt);
}

@override
String toString() {
    return 'PaymentSubscriptionSnapshotModel(provider: $provider, currentProductId: $currentProductId, billingPeriod: $billingPeriod, status: $status, currentPeriodStart: $currentPeriodStart, currentPeriodEnd: $currentPeriodEnd, autoRenewing: $autoRenewing, isTrial: $isTrial, trialEndsAt: $trialEndsAt, trialStartEventId: $trialStartEventId, pendingProductId: $pendingProductId, pendingEffectiveAt: $pendingEffectiveAt)';
}


}

/// @nodoc
abstract mixin class _$PaymentSubscriptionSnapshotModelCopyWith<$Res> implements $PaymentSubscriptionSnapshotModelCopyWith<$Res> {
  factory _$PaymentSubscriptionSnapshotModelCopyWith(_PaymentSubscriptionSnapshotModel value, $Res Function(_PaymentSubscriptionSnapshotModel) _then) = __$PaymentSubscriptionSnapshotModelCopyWithImpl;
@override @useResult
$Res call({
 StorePaymentProvider provider, StoreProductId currentProductId, StoreBillingPeriod billingPeriod, StoreSubscriptionStatus status, String currentPeriodStart, String currentPeriodEnd, bool autoRenewing, bool? isTrial, String? trialEndsAt, String? trialStartEventId, StoreProductId? pendingProductId, String? pendingEffectiveAt
});




}
/// @nodoc
class __$PaymentSubscriptionSnapshotModelCopyWithImpl<$Res>
    implements _$PaymentSubscriptionSnapshotModelCopyWith<$Res> {
  __$PaymentSubscriptionSnapshotModelCopyWithImpl(this._self, this._then);

  final _PaymentSubscriptionSnapshotModel _self;
  final $Res Function(_PaymentSubscriptionSnapshotModel) _then;

/// Create a copy of PaymentSubscriptionSnapshotModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? provider = null,Object? currentProductId = null,Object? billingPeriod = null,Object? status = null,Object? currentPeriodStart = null,Object? currentPeriodEnd = null,Object? autoRenewing = null,Object? isTrial = freezed,Object? trialEndsAt = freezed,Object? trialStartEventId = freezed,Object? pendingProductId = freezed,Object? pendingEffectiveAt = freezed,}) {
  return _then(_PaymentSubscriptionSnapshotModel(
provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as StorePaymentProvider,currentProductId: null == currentProductId ? _self.currentProductId : currentProductId // ignore: cast_nullable_to_non_nullable
as StoreProductId,billingPeriod: null == billingPeriod ? _self.billingPeriod : billingPeriod // ignore: cast_nullable_to_non_nullable
as StoreBillingPeriod,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StoreSubscriptionStatus,currentPeriodStart: null == currentPeriodStart ? _self.currentPeriodStart : currentPeriodStart // ignore: cast_nullable_to_non_nullable
as String,currentPeriodEnd: null == currentPeriodEnd ? _self.currentPeriodEnd : currentPeriodEnd // ignore: cast_nullable_to_non_nullable
as String,autoRenewing: null == autoRenewing ? _self.autoRenewing : autoRenewing // ignore: cast_nullable_to_non_nullable
as bool,isTrial: freezed == isTrial ? _self.isTrial : isTrial // ignore: cast_nullable_to_non_nullable
as bool?,trialEndsAt: freezed == trialEndsAt ? _self.trialEndsAt : trialEndsAt // ignore: cast_nullable_to_non_nullable
as String?,trialStartEventId: freezed == trialStartEventId ? _self.trialStartEventId : trialStartEventId // ignore: cast_nullable_to_non_nullable
as String?,pendingProductId: freezed == pendingProductId ? _self.pendingProductId : pendingProductId // ignore: cast_nullable_to_non_nullable
as StoreProductId?,pendingEffectiveAt: freezed == pendingEffectiveAt ? _self.pendingEffectiveAt : pendingEffectiveAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PaymentClaimResponseModel {

/// `snapshot` is the required server-authoritative payment state after a claim.
 PaymentStateSnapshotModel get snapshot;/// Authenticated environment of this proof; unexpected types remain unknown.
@JsonKey(fromJson: VerifiedPurchaseEnvironment.fromWireValue) VerifiedPurchaseEnvironment get verifiedPurchaseEnvironment;/// Opaque matching-purchase identity; missing/malformed suppresses attribution.
@JsonKey(fromJson: _readPurchaseEventId) String? get verifiedPurchaseEventId;/// Both proof metadata keys are absent on older verification servers.
@JsonKey(includeFromJson: false) bool get legacyPurchaseMetadata;
/// Create a copy of PaymentClaimResponseModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentClaimResponseModelCopyWith<PaymentClaimResponseModel> get copyWith => _$PaymentClaimResponseModelCopyWithImpl<PaymentClaimResponseModel>(this as PaymentClaimResponseModel, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PaymentClaimResponseModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentClaimResponseModel&&(identical(other.snapshot, _this.snapshot) || other.snapshot == _this.snapshot)&&(identical(other.verifiedPurchaseEnvironment, _this.verifiedPurchaseEnvironment) || other.verifiedPurchaseEnvironment == _this.verifiedPurchaseEnvironment)&&(identical(other.verifiedPurchaseEventId, _this.verifiedPurchaseEventId) || other.verifiedPurchaseEventId == _this.verifiedPurchaseEventId)&&(identical(other.legacyPurchaseMetadata, _this.legacyPurchaseMetadata) || other.legacyPurchaseMetadata == _this.legacyPurchaseMetadata));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PaymentClaimResponseModel;
  return Object.hash(runtimeType,_this.snapshot,_this.verifiedPurchaseEnvironment,_this.verifiedPurchaseEventId,_this.legacyPurchaseMetadata);
}

@override
String toString() {
  final _this = this as PaymentClaimResponseModel;
  return 'PaymentClaimResponseModel(snapshot: ${_this.snapshot}, verifiedPurchaseEnvironment: ${_this.verifiedPurchaseEnvironment}, verifiedPurchaseEventId: ${_this.verifiedPurchaseEventId}, legacyPurchaseMetadata: ${_this.legacyPurchaseMetadata})';
}


}

/// @nodoc
abstract mixin class $PaymentClaimResponseModelCopyWith<$Res>  {
  factory $PaymentClaimResponseModelCopyWith(PaymentClaimResponseModel value, $Res Function(PaymentClaimResponseModel) _then) = _$PaymentClaimResponseModelCopyWithImpl;
@useResult
$Res call({
 PaymentStateSnapshotModel snapshot,@JsonKey(fromJson: VerifiedPurchaseEnvironment.fromWireValue) VerifiedPurchaseEnvironment verifiedPurchaseEnvironment,@JsonKey(fromJson: _readPurchaseEventId) String? verifiedPurchaseEventId,@JsonKey(includeFromJson: false) bool legacyPurchaseMetadata
});


$PaymentStateSnapshotModelCopyWith<$Res> get snapshot;

}
/// @nodoc
class _$PaymentClaimResponseModelCopyWithImpl<$Res>
    implements $PaymentClaimResponseModelCopyWith<$Res> {
  _$PaymentClaimResponseModelCopyWithImpl(this._self, this._then);

  final PaymentClaimResponseModel _self;
  final $Res Function(PaymentClaimResponseModel) _then;

/// Create a copy of PaymentClaimResponseModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? snapshot = null,Object? verifiedPurchaseEnvironment = null,Object? verifiedPurchaseEventId = freezed,Object? legacyPurchaseMetadata = null,}) {
  return _then(PaymentClaimResponseModel(
snapshot: null == snapshot ? _self.snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as PaymentStateSnapshotModel,verifiedPurchaseEnvironment: null == verifiedPurchaseEnvironment ? _self.verifiedPurchaseEnvironment : verifiedPurchaseEnvironment // ignore: cast_nullable_to_non_nullable
as VerifiedPurchaseEnvironment,verifiedPurchaseEventId: freezed == verifiedPurchaseEventId ? _self.verifiedPurchaseEventId : verifiedPurchaseEventId // ignore: cast_nullable_to_non_nullable
as String?,legacyPurchaseMetadata: null == legacyPurchaseMetadata ? _self.legacyPurchaseMetadata : legacyPurchaseMetadata // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of PaymentClaimResponseModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentStateSnapshotModelCopyWith<$Res> get snapshot {
  
  return $PaymentStateSnapshotModelCopyWith<$Res>(_self.snapshot, (value) {
    return _then(_self.copyWith(snapshot: value));
  });
}
}


/// Adds pattern-matching-related methods to [PaymentClaimResponseModel].
extension PaymentClaimResponseModelPatterns on PaymentClaimResponseModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentClaimResponseModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentClaimResponseModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentClaimResponseModel value)  $default,){
final _that = this;
switch (_that) {
case _PaymentClaimResponseModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentClaimResponseModel value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentClaimResponseModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PaymentStateSnapshotModel snapshot, @JsonKey(fromJson: VerifiedPurchaseEnvironment.fromWireValue)  VerifiedPurchaseEnvironment verifiedPurchaseEnvironment, @JsonKey(fromJson: _readPurchaseEventId)  String? verifiedPurchaseEventId, @JsonKey(includeFromJson: false)  bool legacyPurchaseMetadata)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentClaimResponseModel() when $default != null:
return $default(_that.snapshot,_that.verifiedPurchaseEnvironment,_that.verifiedPurchaseEventId,_that.legacyPurchaseMetadata);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PaymentStateSnapshotModel snapshot, @JsonKey(fromJson: VerifiedPurchaseEnvironment.fromWireValue)  VerifiedPurchaseEnvironment verifiedPurchaseEnvironment, @JsonKey(fromJson: _readPurchaseEventId)  String? verifiedPurchaseEventId, @JsonKey(includeFromJson: false)  bool legacyPurchaseMetadata)  $default,) {final _that = this;
switch (_that) {
case _PaymentClaimResponseModel():
return $default(_that.snapshot,_that.verifiedPurchaseEnvironment,_that.verifiedPurchaseEventId,_that.legacyPurchaseMetadata);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PaymentStateSnapshotModel snapshot, @JsonKey(fromJson: VerifiedPurchaseEnvironment.fromWireValue)  VerifiedPurchaseEnvironment verifiedPurchaseEnvironment, @JsonKey(fromJson: _readPurchaseEventId)  String? verifiedPurchaseEventId, @JsonKey(includeFromJson: false)  bool legacyPurchaseMetadata)?  $default,) {final _that = this;
switch (_that) {
case _PaymentClaimResponseModel() when $default != null:
return $default(_that.snapshot,_that.verifiedPurchaseEnvironment,_that.verifiedPurchaseEventId,_that.legacyPurchaseMetadata);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _PaymentClaimResponseModel extends PaymentClaimResponseModel {
  const _PaymentClaimResponseModel({required this.snapshot, @JsonKey(fromJson: VerifiedPurchaseEnvironment.fromWireValue) this.verifiedPurchaseEnvironment = VerifiedPurchaseEnvironment.unknown, @JsonKey(fromJson: _readPurchaseEventId) this.verifiedPurchaseEventId, @JsonKey(includeFromJson: false) this.legacyPurchaseMetadata = false}): super._();
  factory _PaymentClaimResponseModel.fromJson(Map<String, dynamic> json) => _$PaymentClaimResponseModelFromJson(json);

/// `snapshot` is the required server-authoritative payment state after a claim.
@override final  PaymentStateSnapshotModel snapshot;
/// Authenticated environment of this proof; unexpected types remain unknown.
@override@JsonKey(fromJson: VerifiedPurchaseEnvironment.fromWireValue) final  VerifiedPurchaseEnvironment verifiedPurchaseEnvironment;
/// Opaque matching-purchase identity; missing/malformed suppresses attribution.
@override@JsonKey(fromJson: _readPurchaseEventId) final  String? verifiedPurchaseEventId;
/// Both proof metadata keys are absent on older verification servers.
@override@JsonKey(includeFromJson: false) final  bool legacyPurchaseMetadata;

/// Create a copy of PaymentClaimResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentClaimResponseModelCopyWith<_PaymentClaimResponseModel> get copyWith => __$PaymentClaimResponseModelCopyWithImpl<_PaymentClaimResponseModel>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentClaimResponseModel&&(identical(other.snapshot, snapshot) || other.snapshot == snapshot)&&(identical(other.verifiedPurchaseEnvironment, verifiedPurchaseEnvironment) || other.verifiedPurchaseEnvironment == verifiedPurchaseEnvironment)&&(identical(other.verifiedPurchaseEventId, verifiedPurchaseEventId) || other.verifiedPurchaseEventId == verifiedPurchaseEventId)&&(identical(other.legacyPurchaseMetadata, legacyPurchaseMetadata) || other.legacyPurchaseMetadata == legacyPurchaseMetadata));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,snapshot,verifiedPurchaseEnvironment,verifiedPurchaseEventId,legacyPurchaseMetadata);
}

@override
String toString() {
    return 'PaymentClaimResponseModel(snapshot: $snapshot, verifiedPurchaseEnvironment: $verifiedPurchaseEnvironment, verifiedPurchaseEventId: $verifiedPurchaseEventId, legacyPurchaseMetadata: $legacyPurchaseMetadata)';
}


}

/// @nodoc
abstract mixin class _$PaymentClaimResponseModelCopyWith<$Res> implements $PaymentClaimResponseModelCopyWith<$Res> {
  factory _$PaymentClaimResponseModelCopyWith(_PaymentClaimResponseModel value, $Res Function(_PaymentClaimResponseModel) _then) = __$PaymentClaimResponseModelCopyWithImpl;
@override @useResult
$Res call({
 PaymentStateSnapshotModel snapshot,@JsonKey(fromJson: VerifiedPurchaseEnvironment.fromWireValue) VerifiedPurchaseEnvironment verifiedPurchaseEnvironment,@JsonKey(fromJson: _readPurchaseEventId) String? verifiedPurchaseEventId,@JsonKey(includeFromJson: false) bool legacyPurchaseMetadata
});


@override $PaymentStateSnapshotModelCopyWith<$Res> get snapshot;

}
/// @nodoc
class __$PaymentClaimResponseModelCopyWithImpl<$Res>
    implements _$PaymentClaimResponseModelCopyWith<$Res> {
  __$PaymentClaimResponseModelCopyWithImpl(this._self, this._then);

  final _PaymentClaimResponseModel _self;
  final $Res Function(_PaymentClaimResponseModel) _then;

/// Create a copy of PaymentClaimResponseModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? snapshot = null,Object? verifiedPurchaseEnvironment = null,Object? verifiedPurchaseEventId = freezed,Object? legacyPurchaseMetadata = null,}) {
  return _then(_PaymentClaimResponseModel(
snapshot: null == snapshot ? _self.snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as PaymentStateSnapshotModel,verifiedPurchaseEnvironment: null == verifiedPurchaseEnvironment ? _self.verifiedPurchaseEnvironment : verifiedPurchaseEnvironment // ignore: cast_nullable_to_non_nullable
as VerifiedPurchaseEnvironment,verifiedPurchaseEventId: freezed == verifiedPurchaseEventId ? _self.verifiedPurchaseEventId : verifiedPurchaseEventId // ignore: cast_nullable_to_non_nullable
as String?,legacyPurchaseMetadata: null == legacyPurchaseMetadata ? _self.legacyPurchaseMetadata : legacyPurchaseMetadata // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of PaymentClaimResponseModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentStateSnapshotModelCopyWith<$Res> get snapshot {
  
  return $PaymentStateSnapshotModelCopyWith<$Res>(_self.snapshot, (value) {
    return _then(_self.copyWith(snapshot: value));
  });
}
}

// dart format on
