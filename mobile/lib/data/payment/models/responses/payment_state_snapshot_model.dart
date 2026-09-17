import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';

part 'payment_state_snapshot_model.freezed.dart';
part 'payment_state_snapshot_model.g.dart';

/// Raw `PaymentStateSnapshot` response from the authoritative payment API.
@Freezed(fromJson: true, toJson: false)
abstract class PaymentStateSnapshotModel with _$PaymentStateSnapshotModel {
  const factory PaymentStateSnapshotModel({
    /// `entitlement` contains the sole backend-derived Free or Pro access decision.
    required PaymentEntitlementModel entitlement,

    /// `subscription` is null before any Store lineage exists for the account.
    PaymentSubscriptionSnapshotModel? subscription,

    /// `conversationQuota` is absent on servers older than the quota contract.
    ConversationQuotaModel? conversationQuota,
  }) = _PaymentStateSnapshotModel;

  factory PaymentStateSnapshotModel.fromJson(Map<String, dynamic> json) =>
      _$PaymentStateSnapshotModelFromJson(json);
}

/// Maps the raw payment API response into the feature's domain snapshot.
PaymentStateSnapshotEntity paymentStateSnapshotToEntity(
  PaymentStateSnapshotModel snapshot,
) => PaymentStateSnapshotEntity(
  entitlement: snapshot.entitlement.toEntity(),
  subscription: snapshot.subscription?.toEntity(),
  conversationQuota:
      snapshot.conversationQuota?.toEntity() ??
      ConversationQuotaEntity.unknown,
);

/// Raw conversation quota returned inside a payment state snapshot.
@Freezed(fromJson: true, toJson: false)
abstract class ConversationQuotaModel with _$ConversationQuotaModel {
  const ConversationQuotaModel._();

  const factory ConversationQuotaModel({
    /// `remaining` is the server-counted asks left in the current period.
    required int remaining,

    /// `limit` is the account tier's allowance for the current period.
    required int limit,
  }) = _ConversationQuotaModel;

  factory ConversationQuotaModel.fromJson(Map<String, dynamic> json) =>
      _$ConversationQuotaModelFromJson(json);

  ConversationQuotaEntity toEntity() =>
      ConversationQuotaEntity(remaining: remaining, limit: limit);
}

/// Raw nested entitlement object returned inside a payment state snapshot.
@Freezed(fromJson: true, toJson: false)
abstract class PaymentEntitlementModel with _$PaymentEntitlementModel {
  const PaymentEntitlementModel._();

  const factory PaymentEntitlementModel({
    /// `plan` is the exact closed backend entitlement value: `free` or `pro`.
    required PaymentPlan plan,
  }) = _PaymentEntitlementModel;

  factory PaymentEntitlementModel.fromJson(Map<String, dynamic> json) =>
      _$PaymentEntitlementModelFromJson(json);

  PaymentEntitlementEntity toEntity() => PaymentEntitlementEntity(plan: plan);
}

/// Raw verified Store subscription context returned for billing display.
@Freezed(fromJson: true, toJson: false)
abstract class PaymentSubscriptionSnapshotModel
    with _$PaymentSubscriptionSnapshotModel {
  const PaymentSubscriptionSnapshotModel._();

  const factory PaymentSubscriptionSnapshotModel({
    /// `provider` is the Store that verified the current subscription snapshot.
    required StorePaymentProvider provider,

    /// `currentProductId` is one approved Store identifier, not a display label.
    required StoreProductId currentProductId,

    /// `billingPeriod` is the backend's explicit monthly or yearly mapping.
    required StoreBillingPeriod billingPeriod,

    /// `status` is a closed backend lifecycle value for display context only.
    required StoreSubscriptionStatus status,

    /// `currentPeriodStart` is a UTC ISO-8601 timestamp retained as opaque wire text.
    required String currentPeriodStart,

    /// `currentPeriodEnd` is a UTC ISO-8601 timestamp retained as opaque wire text.
    required String currentPeriodEnd,

    /// `autoRenewing` is the Store-confirmed renewal preference.
    required bool autoRenewing,

    /// `pendingProductId` is null unless the Store has confirmed a next product.
    StoreProductId? pendingProductId,

    /// `pendingEffectiveAt` is null unless the Store has confirmed a pending product.
    String? pendingEffectiveAt,
  }) = _PaymentSubscriptionSnapshotModel;

  factory PaymentSubscriptionSnapshotModel.fromJson(
    Map<String, dynamic> json,
  ) => _$PaymentSubscriptionSnapshotModelFromJson(json);

  PaymentSubscriptionSnapshotEntity toEntity() =>
      PaymentSubscriptionSnapshotEntity(
        provider: provider,
        currentProductId: currentProductId,
        billingPeriod: billingPeriod,
        status: status,
        currentPeriodStart: currentPeriodStart,
        currentPeriodEnd: currentPeriodEnd,
        autoRenewing: autoRenewing,
        pendingProductId: pendingProductId,
        pendingEffectiveAt: pendingEffectiveAt,
      );
}

/// Raw successful claim response; only [snapshot] is authoritative to mobile.
@Freezed(fromJson: true, toJson: false)
abstract class PaymentClaimResponseModel with _$PaymentClaimResponseModel {
  const PaymentClaimResponseModel._();

  const factory PaymentClaimResponseModel({
    /// `snapshot` is the required server-authoritative payment state after a claim.
    required PaymentStateSnapshotModel snapshot,
  }) = _PaymentClaimResponseModel;

  factory PaymentClaimResponseModel.fromJson(Map<String, dynamic> json) =>
      _$PaymentClaimResponseModelFromJson(json);
}
