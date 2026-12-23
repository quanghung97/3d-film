import 'package:freezed_annotation/freezed_annotation.dart';

part 'payment_state_snapshot_entity.freezed.dart';

/// The only server-authoritative entitlement tiers available to mobile.
enum PaymentPlan {
  @JsonValue('free')
  free,
  @JsonValue('pro')
  pro,
}

/// Store providers accepted by the payment claim contract.
enum StorePaymentProvider {
  @JsonValue('apple')
  apple,
  @JsonValue('google')
  google,
}

/// The two Store products accepted by the server.
enum StoreProductId {
  @JsonValue('com.geniport.astara.monthly')
  monthly('com.geniport.astara.monthly'),
  @JsonValue('com.geniport.astara.annual')
  annual('com.geniport.astara.annual');

  const StoreProductId(this.wireValue);

  /// Google Play base plan belonging to the shared Android subscription SKU.
  String get googleBasePlanId => switch (this) {
    StoreProductId.monthly => 'astara-pro-monthly',
    StoreProductId.annual => 'astara-pro-annual',
  };

  /// Exact Store product identifier used by the client and backend contract.
  final String wireValue;

  /// Resolves only the two approved Store product identifiers.
  static StoreProductId? fromWireValue(String value) => switch (value) {
    'com.geniport.astara.monthly' => StoreProductId.monthly,
    'com.geniport.astara.annual' => StoreProductId.annual,
    _ => null,
  };
}

/// Explicit billing periods returned by the backend for an approved product.
enum StoreBillingPeriod {
  @JsonValue('monthly')
  monthly,
  @JsonValue('yearly')
  yearly,
}

/// Server-normalized Store lifecycle states shown as subscription context.
enum StoreSubscriptionStatus {
  @JsonValue('active')
  active,
  @JsonValue('grace_period')
  gracePeriod,
  @JsonValue('billing_retry')
  billingRetry,
  @JsonValue('expired')
  expired,
  @JsonValue('revoked')
  revoked,
  @JsonValue('superseded')
  superseded,
}

/// Server-calculated access decision returned by `/payments` endpoints.
@freezed
abstract class PaymentEntitlementEntity with _$PaymentEntitlementEntity {
  const factory PaymentEntitlementEntity({
    /// Backend-derived Free or Pro tier; the sole mobile access decision.
    required PaymentPlan plan,
  }) = _PaymentEntitlementEntity;
}

/// Latest verified Store subscription context, independent of entitlement.
@freezed
abstract class PaymentSubscriptionSnapshotEntity
    with _$PaymentSubscriptionSnapshotEntity {
  const factory PaymentSubscriptionSnapshotEntity({
    /// Store that verified this subscription snapshot.
    required StorePaymentProvider provider,

    /// Current approved Store product reported by the backend.
    required StoreProductId currentProductId,

    /// Explicit monthly or yearly mapping for [currentProductId].
    required StoreBillingPeriod billingPeriod,

    /// Server-normalized lifecycle status for billing display only.
    required StoreSubscriptionStatus status,

    /// UTC ISO-8601 start of the current or most-recent verified period.
    required String currentPeriodStart,

    /// UTC ISO-8601 end of the current or most-recent verified period.
    required String currentPeriodEnd,

    /// Store-confirmed renewal preference; false does not independently mean Free.
    required bool autoRenewing,

    /// Whether the backend verified this period as an active free trial.
    @Default(false) bool isTrial,

    /// Whether the response explicitly identifies trial or paid status.
    @Default(false) bool hasVerifiedTrialState,

    /// UTC ISO-8601 trial end; null outside a verified active free trial.
    String? trialEndsAt,

    /// Opaque backend identity for deduplicating this verified trial start.
    String? trialStartEventId,

    /// Store-confirmed next product, null when no scheduled change exists.
    StoreProductId? pendingProductId,

    /// UTC ISO-8601 effective instant for [pendingProductId], otherwise null.
    String? pendingEffectiveAt,
  }) = _PaymentSubscriptionSnapshotEntity;
}

/// Server-reported conversation asks left in the current period.
///
/// Display only — the send endpoint stays authoritative, so a UI must treat a
/// non-zero [remaining] as "probably allowed", never as a guarantee.
@freezed
abstract class ConversationQuotaEntity with _$ConversationQuotaEntity {
  const ConversationQuotaEntity._();

  const factory ConversationQuotaEntity({
    /// Asks still available in the current period; never negative.
    required int remaining,

    /// The account tier's limit for the current period.
    required int limit,
  }) = _ConversationQuotaEntity;

  /// Stand-in for a server response that omitted the quota.
  ///
  /// Deliberately exhausted: offering an ask the user does not have is worse
  /// than hiding one they do.
  static const unknown = ConversationQuotaEntity(remaining: 0, limit: 0);

  /// Whether the user still has at least one ask in this period.
  bool get hasRemaining => remaining > 0;
}

/// Environment authenticated by the Store for the exact verified proof.
enum VerifiedPurchaseEnvironment {
  @JsonValue('production')
  production,
  @JsonValue('sandbox')
  sandbox,
  @JsonValue('unknown')
  unknown;

  static VerifiedPurchaseEnvironment fromWireValue(Object? value) =>
      switch (value) {
        'production' => production,
        'sandbox' => sandbox,
        _ => unknown,
      };
}

/// Raw authoritative payment state consumed by authenticated mobile features.
@freezed
abstract class PaymentStateSnapshotEntity with _$PaymentStateSnapshotEntity {
  const PaymentStateSnapshotEntity._();

  const factory PaymentStateSnapshotEntity({
    /// Server-calculated entitlement used for every Free/Pro access decision.
    required PaymentEntitlementEntity entitlement,

    /// Latest verified Store subscription, null before any Store lineage exists.
    PaymentSubscriptionSnapshotEntity? subscription,

    /// Conversation asks left in the current period, for display only.
    @Default(ConversationQuotaEntity.unknown)
    ConversationQuotaEntity conversationQuota,

    /// Proof-specific attribution environment; unknown for old servers or reads.
    @Default(VerifiedPurchaseEnvironment.unknown)
    VerifiedPurchaseEnvironment verifiedPurchaseEnvironment,

    /// Opaque backend identity of the exact matching verified purchase.
    String? verifiedPurchaseEventId,
  }) = _PaymentStateSnapshotEntity;

  /// True only when the server has returned the Pro entitlement tier.
  bool get isPro => entitlement.plan == PaymentPlan.pro;
}
