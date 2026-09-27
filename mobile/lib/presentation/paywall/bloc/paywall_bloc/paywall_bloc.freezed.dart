// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'paywall_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PaywallEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PaywallEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PaywallEvent()';
}


}

/// @nodoc
class $PaywallEventCopyWith<$Res>  {
$PaywallEventCopyWith(PaywallEvent _, $Res Function(PaywallEvent) __);
}


/// Adds pattern-matching-related methods to [PaywallEvent].
extension PaywallEventPatterns on PaywallEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PaywallProductsRequested value)?  productsRequested,TResult Function( PaywallViewed value)?  viewed,TResult Function( PaywallPlanSelected value)?  planSelected,TResult Function( PaywallPurchaseRequested value)?  purchaseRequested,TResult Function( PaywallPurchaseUpdated value)?  purchaseUpdated,TResult Function( PaywallRestoreRequested value)?  restoreRequested,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PaywallProductsRequested() when productsRequested != null:
return productsRequested(_that);case PaywallViewed() when viewed != null:
return viewed(_that);case PaywallPlanSelected() when planSelected != null:
return planSelected(_that);case PaywallPurchaseRequested() when purchaseRequested != null:
return purchaseRequested(_that);case PaywallPurchaseUpdated() when purchaseUpdated != null:
return purchaseUpdated(_that);case PaywallRestoreRequested() when restoreRequested != null:
return restoreRequested(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PaywallProductsRequested value)  productsRequested,required TResult Function( PaywallViewed value)  viewed,required TResult Function( PaywallPlanSelected value)  planSelected,required TResult Function( PaywallPurchaseRequested value)  purchaseRequested,required TResult Function( PaywallPurchaseUpdated value)  purchaseUpdated,required TResult Function( PaywallRestoreRequested value)  restoreRequested,}){
final _that = this;
switch (_that) {
case PaywallProductsRequested():
return productsRequested(_that);case PaywallViewed():
return viewed(_that);case PaywallPlanSelected():
return planSelected(_that);case PaywallPurchaseRequested():
return purchaseRequested(_that);case PaywallPurchaseUpdated():
return purchaseUpdated(_that);case PaywallRestoreRequested():
return restoreRequested(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PaywallProductsRequested value)?  productsRequested,TResult? Function( PaywallViewed value)?  viewed,TResult? Function( PaywallPlanSelected value)?  planSelected,TResult? Function( PaywallPurchaseRequested value)?  purchaseRequested,TResult? Function( PaywallPurchaseUpdated value)?  purchaseUpdated,TResult? Function( PaywallRestoreRequested value)?  restoreRequested,}){
final _that = this;
switch (_that) {
case PaywallProductsRequested() when productsRequested != null:
return productsRequested(_that);case PaywallViewed() when viewed != null:
return viewed(_that);case PaywallPlanSelected() when planSelected != null:
return planSelected(_that);case PaywallPurchaseRequested() when purchaseRequested != null:
return purchaseRequested(_that);case PaywallPurchaseUpdated() when purchaseUpdated != null:
return purchaseUpdated(_that);case PaywallRestoreRequested() when restoreRequested != null:
return restoreRequested(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  productsRequested,TResult Function( PaywallTrigger trigger)?  viewed,TResult Function( StoreProductId productId)?  planSelected,TResult Function()?  purchaseRequested,TResult Function( IapPurchase purchase)?  purchaseUpdated,TResult Function()?  restoreRequested,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PaywallProductsRequested() when productsRequested != null:
return productsRequested();case PaywallViewed() when viewed != null:
return viewed(_that.trigger);case PaywallPlanSelected() when planSelected != null:
return planSelected(_that.productId);case PaywallPurchaseRequested() when purchaseRequested != null:
return purchaseRequested();case PaywallPurchaseUpdated() when purchaseUpdated != null:
return purchaseUpdated(_that.purchase);case PaywallRestoreRequested() when restoreRequested != null:
return restoreRequested();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  productsRequested,required TResult Function( PaywallTrigger trigger)  viewed,required TResult Function( StoreProductId productId)  planSelected,required TResult Function()  purchaseRequested,required TResult Function( IapPurchase purchase)  purchaseUpdated,required TResult Function()  restoreRequested,}) {final _that = this;
switch (_that) {
case PaywallProductsRequested():
return productsRequested();case PaywallViewed():
return viewed(_that.trigger);case PaywallPlanSelected():
return planSelected(_that.productId);case PaywallPurchaseRequested():
return purchaseRequested();case PaywallPurchaseUpdated():
return purchaseUpdated(_that.purchase);case PaywallRestoreRequested():
return restoreRequested();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  productsRequested,TResult? Function( PaywallTrigger trigger)?  viewed,TResult? Function( StoreProductId productId)?  planSelected,TResult? Function()?  purchaseRequested,TResult? Function( IapPurchase purchase)?  purchaseUpdated,TResult? Function()?  restoreRequested,}) {final _that = this;
switch (_that) {
case PaywallProductsRequested() when productsRequested != null:
return productsRequested();case PaywallViewed() when viewed != null:
return viewed(_that.trigger);case PaywallPlanSelected() when planSelected != null:
return planSelected(_that.productId);case PaywallPurchaseRequested() when purchaseRequested != null:
return purchaseRequested();case PaywallPurchaseUpdated() when purchaseUpdated != null:
return purchaseUpdated(_that.purchase);case PaywallRestoreRequested() when restoreRequested != null:
return restoreRequested();case _:
  return null;

}
}

}

/// @nodoc


class PaywallProductsRequested implements PaywallEvent {
  const PaywallProductsRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PaywallProductsRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PaywallEvent.productsRequested()';
}


}




/// @nodoc


class PaywallViewed implements PaywallEvent {
  const PaywallViewed(this.trigger);
  

 final  PaywallTrigger trigger;

/// Create a copy of PaywallEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaywallViewedCopyWith<PaywallViewed> get copyWith => _$PaywallViewedCopyWithImpl<PaywallViewed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PaywallViewed&&(identical(other.trigger, trigger) || other.trigger == trigger));
}


@override
int get hashCode {
    return Object.hash(runtimeType,trigger);
}

@override
String toString() {
    return 'PaywallEvent.viewed(trigger: $trigger)';
}


}

/// @nodoc
abstract mixin class $PaywallViewedCopyWith<$Res> implements $PaywallEventCopyWith<$Res> {
  factory $PaywallViewedCopyWith(PaywallViewed value, $Res Function(PaywallViewed) _then) = _$PaywallViewedCopyWithImpl;
@useResult
$Res call({
 PaywallTrigger trigger
});




}
/// @nodoc
class _$PaywallViewedCopyWithImpl<$Res>
    implements $PaywallViewedCopyWith<$Res> {
  _$PaywallViewedCopyWithImpl(this._self, this._then);

  final PaywallViewed _self;
  final $Res Function(PaywallViewed) _then;

/// Create a copy of PaywallEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? trigger = null,}) {
  return _then(PaywallViewed(
null == trigger ? _self.trigger : trigger // ignore: cast_nullable_to_non_nullable
as PaywallTrigger,
  ));
}


}

/// @nodoc


class PaywallPlanSelected implements PaywallEvent {
  const PaywallPlanSelected(this.productId);
  

 final  StoreProductId productId;

/// Create a copy of PaywallEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaywallPlanSelectedCopyWith<PaywallPlanSelected> get copyWith => _$PaywallPlanSelectedCopyWithImpl<PaywallPlanSelected>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PaywallPlanSelected&&(identical(other.productId, productId) || other.productId == productId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,productId);
}

@override
String toString() {
    return 'PaywallEvent.planSelected(productId: $productId)';
}


}

/// @nodoc
abstract mixin class $PaywallPlanSelectedCopyWith<$Res> implements $PaywallEventCopyWith<$Res> {
  factory $PaywallPlanSelectedCopyWith(PaywallPlanSelected value, $Res Function(PaywallPlanSelected) _then) = _$PaywallPlanSelectedCopyWithImpl;
@useResult
$Res call({
 StoreProductId productId
});




}
/// @nodoc
class _$PaywallPlanSelectedCopyWithImpl<$Res>
    implements $PaywallPlanSelectedCopyWith<$Res> {
  _$PaywallPlanSelectedCopyWithImpl(this._self, this._then);

  final PaywallPlanSelected _self;
  final $Res Function(PaywallPlanSelected) _then;

/// Create a copy of PaywallEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? productId = null,}) {
  return _then(PaywallPlanSelected(
null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as StoreProductId,
  ));
}


}

/// @nodoc


class PaywallPurchaseRequested implements PaywallEvent {
  const PaywallPurchaseRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PaywallPurchaseRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PaywallEvent.purchaseRequested()';
}


}




/// @nodoc


class PaywallPurchaseUpdated implements PaywallEvent {
  const PaywallPurchaseUpdated(this.purchase);
  

 final  IapPurchase purchase;

/// Create a copy of PaywallEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaywallPurchaseUpdatedCopyWith<PaywallPurchaseUpdated> get copyWith => _$PaywallPurchaseUpdatedCopyWithImpl<PaywallPurchaseUpdated>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PaywallPurchaseUpdated&&(identical(other.purchase, purchase) || other.purchase == purchase));
}


@override
int get hashCode {
    return Object.hash(runtimeType,purchase);
}

@override
String toString() {
    return 'PaywallEvent.purchaseUpdated(purchase: $purchase)';
}


}

/// @nodoc
abstract mixin class $PaywallPurchaseUpdatedCopyWith<$Res> implements $PaywallEventCopyWith<$Res> {
  factory $PaywallPurchaseUpdatedCopyWith(PaywallPurchaseUpdated value, $Res Function(PaywallPurchaseUpdated) _then) = _$PaywallPurchaseUpdatedCopyWithImpl;
@useResult
$Res call({
 IapPurchase purchase
});




}
/// @nodoc
class _$PaywallPurchaseUpdatedCopyWithImpl<$Res>
    implements $PaywallPurchaseUpdatedCopyWith<$Res> {
  _$PaywallPurchaseUpdatedCopyWithImpl(this._self, this._then);

  final PaywallPurchaseUpdated _self;
  final $Res Function(PaywallPurchaseUpdated) _then;

/// Create a copy of PaywallEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? purchase = null,}) {
  return _then(PaywallPurchaseUpdated(
null == purchase ? _self.purchase : purchase // ignore: cast_nullable_to_non_nullable
as IapPurchase,
  ));
}


}

/// @nodoc


class PaywallRestoreRequested implements PaywallEvent {
  const PaywallRestoreRequested();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PaywallRestoreRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PaywallEvent.restoreRequested()';
}


}




/// @nodoc
mixin _$PaywallState {

 AppBlocStatus get purchaseStatus; AppBlocStatus get loadProductsStatus; List<IapProduct> get products; StoreProductId? get selectedProductId; ApiException? get error; PaymentStateSnapshotEntity? get paymentState;
/// Create a copy of PaywallState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaywallStateCopyWith<PaywallState> get copyWith => _$PaywallStateCopyWithImpl<PaywallState>(this as PaywallState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PaywallState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaywallState&&(identical(other.purchaseStatus, _this.purchaseStatus) || other.purchaseStatus == _this.purchaseStatus)&&(identical(other.loadProductsStatus, _this.loadProductsStatus) || other.loadProductsStatus == _this.loadProductsStatus)&&const DeepCollectionEquality().equals(other.products, _this.products)&&(identical(other.selectedProductId, _this.selectedProductId) || other.selectedProductId == _this.selectedProductId)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.paymentState, _this.paymentState) || other.paymentState == _this.paymentState));
}


@override
int get hashCode {
  final _this = this as PaywallState;
  return Object.hash(runtimeType,_this.purchaseStatus,_this.loadProductsStatus,const DeepCollectionEquality().hash(_this.products),_this.selectedProductId,_this.error,_this.paymentState);
}

@override
String toString() {
  final _this = this as PaywallState;
  return 'PaywallState(purchaseStatus: ${_this.purchaseStatus}, loadProductsStatus: ${_this.loadProductsStatus}, products: ${_this.products}, selectedProductId: ${_this.selectedProductId}, error: ${_this.error}, paymentState: ${_this.paymentState})';
}


}

/// @nodoc
abstract mixin class $PaywallStateCopyWith<$Res>  {
  factory $PaywallStateCopyWith(PaywallState value, $Res Function(PaywallState) _then) = _$PaywallStateCopyWithImpl;
@useResult
$Res call({
 AppBlocStatus purchaseStatus, AppBlocStatus loadProductsStatus, List<IapProduct> products, StoreProductId? selectedProductId, ApiException? error, PaymentStateSnapshotEntity? paymentState
});


$PaymentStateSnapshotEntityCopyWith<$Res>? get paymentState;

}
/// @nodoc
class _$PaywallStateCopyWithImpl<$Res>
    implements $PaywallStateCopyWith<$Res> {
  _$PaywallStateCopyWithImpl(this._self, this._then);

  final PaywallState _self;
  final $Res Function(PaywallState) _then;

/// Create a copy of PaywallState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? purchaseStatus = null,Object? loadProductsStatus = null,Object? products = null,Object? selectedProductId = freezed,Object? error = freezed,Object? paymentState = freezed,}) {
  return _then(PaywallState(
purchaseStatus: null == purchaseStatus ? _self.purchaseStatus : purchaseStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,loadProductsStatus: null == loadProductsStatus ? _self.loadProductsStatus : loadProductsStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as List<IapProduct>,selectedProductId: freezed == selectedProductId ? _self.selectedProductId : selectedProductId // ignore: cast_nullable_to_non_nullable
as StoreProductId?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,paymentState: freezed == paymentState ? _self.paymentState : paymentState // ignore: cast_nullable_to_non_nullable
as PaymentStateSnapshotEntity?,
  ));
}
/// Create a copy of PaywallState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentStateSnapshotEntityCopyWith<$Res>? get paymentState {
    if (_self.paymentState == null) {
    return null;
  }

  return $PaymentStateSnapshotEntityCopyWith<$Res>(_self.paymentState!, (value) {
    return _then(_self.copyWith(paymentState: value));
  });
}
}


/// Adds pattern-matching-related methods to [PaywallState].
extension PaywallStatePatterns on PaywallState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaywallState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaywallState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaywallState value)  $default,){
final _that = this;
switch (_that) {
case _PaywallState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaywallState value)?  $default,){
final _that = this;
switch (_that) {
case _PaywallState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppBlocStatus purchaseStatus,  AppBlocStatus loadProductsStatus,  List<IapProduct> products,  StoreProductId? selectedProductId,  ApiException? error,  PaymentStateSnapshotEntity? paymentState)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaywallState() when $default != null:
return $default(_that.purchaseStatus,_that.loadProductsStatus,_that.products,_that.selectedProductId,_that.error,_that.paymentState);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppBlocStatus purchaseStatus,  AppBlocStatus loadProductsStatus,  List<IapProduct> products,  StoreProductId? selectedProductId,  ApiException? error,  PaymentStateSnapshotEntity? paymentState)  $default,) {final _that = this;
switch (_that) {
case _PaywallState():
return $default(_that.purchaseStatus,_that.loadProductsStatus,_that.products,_that.selectedProductId,_that.error,_that.paymentState);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppBlocStatus purchaseStatus,  AppBlocStatus loadProductsStatus,  List<IapProduct> products,  StoreProductId? selectedProductId,  ApiException? error,  PaymentStateSnapshotEntity? paymentState)?  $default,) {final _that = this;
switch (_that) {
case _PaywallState() when $default != null:
return $default(_that.purchaseStatus,_that.loadProductsStatus,_that.products,_that.selectedProductId,_that.error,_that.paymentState);case _:
  return null;

}
}

}

/// @nodoc


class _PaywallState implements PaywallState {
  const _PaywallState({this.purchaseStatus = AppBlocStatus.initial, this.loadProductsStatus = AppBlocStatus.initial,  List<IapProduct> products = const <IapProduct>[], this.selectedProductId, this.error, this.paymentState}): _products = products;
  

@override@JsonKey() final  AppBlocStatus purchaseStatus;
@override@JsonKey() final  AppBlocStatus loadProductsStatus;
 final  List<IapProduct> _products;
@override@JsonKey() List<IapProduct> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}

@override final  StoreProductId? selectedProductId;
@override final  ApiException? error;
@override final  PaymentStateSnapshotEntity? paymentState;

/// Create a copy of PaywallState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaywallStateCopyWith<_PaywallState> get copyWith => __$PaywallStateCopyWithImpl<_PaywallState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaywallState&&(identical(other.purchaseStatus, purchaseStatus) || other.purchaseStatus == purchaseStatus)&&(identical(other.loadProductsStatus, loadProductsStatus) || other.loadProductsStatus == loadProductsStatus)&&const DeepCollectionEquality().equals(other.products, _products)&&(identical(other.selectedProductId, selectedProductId) || other.selectedProductId == selectedProductId)&&(identical(other.error, error) || other.error == error)&&(identical(other.paymentState, paymentState) || other.paymentState == paymentState));
}


@override
int get hashCode {
    return Object.hash(runtimeType,purchaseStatus,loadProductsStatus,const DeepCollectionEquality().hash(_products),selectedProductId,error,paymentState);
}

@override
String toString() {
    return 'PaywallState(purchaseStatus: $purchaseStatus, loadProductsStatus: $loadProductsStatus, products: $products, selectedProductId: $selectedProductId, error: $error, paymentState: $paymentState)';
}


}

/// @nodoc
abstract mixin class _$PaywallStateCopyWith<$Res> implements $PaywallStateCopyWith<$Res> {
  factory _$PaywallStateCopyWith(_PaywallState value, $Res Function(_PaywallState) _then) = __$PaywallStateCopyWithImpl;
@override @useResult
$Res call({
 AppBlocStatus purchaseStatus, AppBlocStatus loadProductsStatus, List<IapProduct> products, StoreProductId? selectedProductId, ApiException? error, PaymentStateSnapshotEntity? paymentState
});


@override $PaymentStateSnapshotEntityCopyWith<$Res>? get paymentState;

}
/// @nodoc
class __$PaywallStateCopyWithImpl<$Res>
    implements _$PaywallStateCopyWith<$Res> {
  __$PaywallStateCopyWithImpl(this._self, this._then);

  final _PaywallState _self;
  final $Res Function(_PaywallState) _then;

/// Create a copy of PaywallState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? purchaseStatus = null,Object? loadProductsStatus = null,Object? products = null,Object? selectedProductId = freezed,Object? error = freezed,Object? paymentState = freezed,}) {
  return _then(_PaywallState(
purchaseStatus: null == purchaseStatus ? _self.purchaseStatus : purchaseStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,loadProductsStatus: null == loadProductsStatus ? _self.loadProductsStatus : loadProductsStatus // ignore: cast_nullable_to_non_nullable
as AppBlocStatus,products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<IapProduct>,selectedProductId: freezed == selectedProductId ? _self.selectedProductId : selectedProductId // ignore: cast_nullable_to_non_nullable
as StoreProductId?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as ApiException?,paymentState: freezed == paymentState ? _self.paymentState : paymentState // ignore: cast_nullable_to_non_nullable
as PaymentStateSnapshotEntity?,
  ));
}

/// Create a copy of PaywallState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentStateSnapshotEntityCopyWith<$Res>? get paymentState {
    if (_self.paymentState == null) {
    return null;
  }

  return $PaymentStateSnapshotEntityCopyWith<$Res>(_self.paymentState!, (value) {
    return _then(_self.copyWith(paymentState: value));
  });
}
}

// dart format on
