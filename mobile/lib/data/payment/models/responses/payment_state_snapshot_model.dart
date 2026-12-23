import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';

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
      snapshot.conversationQuota?.toEntity() ?? ConversationQuotaEntity.unknown,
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
    /// `plan` is `free` or `pro`. An additive value fails closed to `free`,
    /// so an older app can never grant paid access for an unknown tier.
    @JsonKey(unknownEnumValue: PaymentPlan.free) required PaymentPlan plan,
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
    /// `provider` is the verifying Store; unknown values fail fast.
    required StorePaymentProvider provider,

    /// `currentProductId` is one approved Store identifier; unknown values
    /// fail fast rather than inventing a paid product.
    required StoreProductId currentProductId,

    /// `billingPeriod` is monthly or yearly; unknown values fail fast.
    required StoreBillingPeriod billingPeriod,

    /// `status` is a closed persisted lifecycle; unknown values fail fast.
    required StoreSubscriptionStatus status,

    /// `currentPeriodStart` is a UTC ISO-8601 timestamp retained as opaque wire text.
    required String currentPeriodStart,

    /// `currentPeriodEnd` is a UTC ISO-8601 timestamp retained as opaque wire text.
    required String currentPeriodEnd,

    /// `autoRenewing` is the Store-confirmed renewal preference.
    required bool autoRenewing,

    /// Whether this is a verified trial. Null means the server did not report it.
    bool? isTrial,

    /// `trialEndsAt` is a UTC ISO-8601 instant; null outside an active trial or on older servers.
    String? trialEndsAt,

    /// `trialStartEventId` is an opaque stable conversion key; null for unknown/non-trial state and older servers.
    String? trialStartEventId,

    /// `pendingProductId` is null unless the Store confirmed a next product;
    /// an unknown non-null identifier fails fast.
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
        isTrial: isTrial ?? false,
        hasVerifiedTrialState: isTrial != null,
        trialEndsAt: trialEndsAt,
        trialStartEventId: trialStartEventId,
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

    /// Authenticated environment of this proof; unexpected types remain unknown.
    @JsonKey(fromJson: VerifiedPurchaseEnvironment.fromWireValue)
    @Default(VerifiedPurchaseEnvironment.unknown)
    VerifiedPurchaseEnvironment verifiedPurchaseEnvironment,

    /// Opaque matching-purchase identity; missing/malformed suppresses attribution.
    @JsonKey(fromJson: _readPurchaseEventId) String? verifiedPurchaseEventId,

    /// Both proof metadata keys are absent on older verification servers.
    @JsonKey(includeFromJson: false)
    @Default(false)
    bool legacyPurchaseMetadata,
  }) = _PaymentClaimResponseModel;

  factory PaymentClaimResponseModel.fromJson(Map<String, dynamic> json) =>
      _$PaymentClaimResponseModelFromJson(json).copyWith(
        legacyPurchaseMetadata:
            !json.containsKey('verifiedPurchaseEnvironment') &&
            !json.containsKey('verifiedPurchaseEventId'),
      );
}

String? _readPurchaseEventId(Object? value) => value is String ? value : null;
