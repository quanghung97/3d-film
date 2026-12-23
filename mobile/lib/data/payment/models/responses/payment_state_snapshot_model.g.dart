// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_state_snapshot_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PaymentStateSnapshotModel _$PaymentStateSnapshotModelFromJson(
  Map<String, dynamic> json,
) => _PaymentStateSnapshotModel(
  entitlement: PaymentEntitlementModel.fromJson(
    json['entitlement'] as Map<String, dynamic>,
  ),
  subscription: json['subscription'] == null
      ? null
      : PaymentSubscriptionSnapshotModel.fromJson(
          json['subscription'] as Map<String, dynamic>,
        ),
  conversationQuota: json['conversationQuota'] == null
      ? null
      : ConversationQuotaModel.fromJson(
          json['conversationQuota'] as Map<String, dynamic>,
        ),
);

_ConversationQuotaModel _$ConversationQuotaModelFromJson(
  Map<String, dynamic> json,
) => _ConversationQuotaModel(
  remaining: (json['remaining'] as num).toInt(),
  limit: (json['limit'] as num).toInt(),
);

_PaymentEntitlementModel _$PaymentEntitlementModelFromJson(
  Map<String, dynamic> json,
) => _PaymentEntitlementModel(
  plan: $enumDecode(
    _$PaymentPlanEnumMap,
    json['plan'],
    unknownValue: PaymentPlan.free,
  ),
);

const _$PaymentPlanEnumMap = {PaymentPlan.free: 'free', PaymentPlan.pro: 'pro'};

_PaymentSubscriptionSnapshotModel _$PaymentSubscriptionSnapshotModelFromJson(
  Map<String, dynamic> json,
) => _PaymentSubscriptionSnapshotModel(
  provider: $enumDecode(_$StorePaymentProviderEnumMap, json['provider']),
  currentProductId: $enumDecode(
    _$StoreProductIdEnumMap,
    json['currentProductId'],
  ),
  billingPeriod: $enumDecode(
    _$StoreBillingPeriodEnumMap,
    json['billingPeriod'],
  ),
  status: $enumDecode(_$StoreSubscriptionStatusEnumMap, json['status']),
  currentPeriodStart: json['currentPeriodStart'] as String,
  currentPeriodEnd: json['currentPeriodEnd'] as String,
  autoRenewing: json['autoRenewing'] as bool,
  isTrial: json['isTrial'] as bool?,
  trialEndsAt: json['trialEndsAt'] as String?,
  trialStartEventId: json['trialStartEventId'] as String?,
  pendingProductId: $enumDecodeNullable(
    _$StoreProductIdEnumMap,
    json['pendingProductId'],
  ),
  pendingEffectiveAt: json['pendingEffectiveAt'] as String?,
);

const _$StorePaymentProviderEnumMap = {
  StorePaymentProvider.apple: 'apple',
  StorePaymentProvider.google: 'google',
};

const _$StoreProductIdEnumMap = {
  StoreProductId.monthly: 'com.geniport.astara.monthly',
  StoreProductId.annual: 'com.geniport.astara.annual',
};

const _$StoreBillingPeriodEnumMap = {
  StoreBillingPeriod.monthly: 'monthly',
  StoreBillingPeriod.yearly: 'yearly',
};

const _$StoreSubscriptionStatusEnumMap = {
  StoreSubscriptionStatus.active: 'active',
  StoreSubscriptionStatus.gracePeriod: 'grace_period',
  StoreSubscriptionStatus.billingRetry: 'billing_retry',
  StoreSubscriptionStatus.expired: 'expired',
  StoreSubscriptionStatus.revoked: 'revoked',
  StoreSubscriptionStatus.superseded: 'superseded',
};

_PaymentClaimResponseModel _$PaymentClaimResponseModelFromJson(
  Map<String, dynamic> json,
) => _PaymentClaimResponseModel(
  snapshot: PaymentStateSnapshotModel.fromJson(
    json['snapshot'] as Map<String, dynamic>,
  ),
  verifiedPurchaseEnvironment: json['verifiedPurchaseEnvironment'] == null
      ? VerifiedPurchaseEnvironment.unknown
      : VerifiedPurchaseEnvironment.fromWireValue(
          json['verifiedPurchaseEnvironment'],
        ),
  verifiedPurchaseEventId: _readPurchaseEventId(
    json['verifiedPurchaseEventId'],
  ),
);
