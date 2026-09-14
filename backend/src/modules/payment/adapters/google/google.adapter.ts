import { Inject, Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { google, type androidpublisher_v3 } from 'googleapis';
import { OAuth2Client, type TokenPayload } from 'google-auth-library';
import { createHash, createHmac } from 'crypto';

import { AppException } from '@common/exceptions';
import type { AppConfig } from '@/config/app.config';

import { PaymentProvider } from '../../enums';
import { StorePaymentProvider } from '../../enums';
import {
  isStoreProductId,
  STORE_PRODUCT_BILLING_PERIOD,
} from '../../constants';
import type {
  PaymentGatewayAdapter,
  RawWebhook,
  VerifyStorePurchaseInput,
  VerifyPurchaseInput,
} from '../payment-gateway.adapter';
import type {
  NormalizedSubscription,
  NormalizedWebhookEvent,
  StoreSubscriptionStatus,
  VerifiedStoreSubscription,
} from '../../interfaces';

const ANDROID_PUBLISHER_SCOPE =
  'https://www.googleapis.com/auth/androidpublisher';

interface GoogleSubscriptionNotification {
  version: string;
  notificationType: number;
  purchaseToken: string;
  subscriptionId: string;
}

interface GoogleRtdnPayload {
  packageName?: string;
  eventTimeMillis?: string;
  subscriptionNotification?: GoogleSubscriptionNotification;
  testNotification?: { version: string };
}

/**
 * Google Play Billing adapter.
 *
 * verifyPurchase calls the AndroidPublisher API
 * (purchases.subscriptionsv2.get) with a service-account credential — the
 * purchase token is opaque and can only be validated server-side against
 * Google. parseWebhook verifies the Pub/Sub push OIDC token BEFORE trusting the
 * RTDN body. Neither path has an offline decode fallback.
 */
@Injectable()
export class GoogleAdapter implements PaymentGatewayAdapter {
  readonly provider = PaymentProvider.GOOGLE;
  private publisher: androidpublisher_v3.Androidpublisher | null = null;
  private oauthClient: OAuth2Client | null = null;

  constructor(
    @InjectPinoLogger(GoogleAdapter.name) private readonly logger: PinoLogger,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {}

  /**
   * Lazily build an authenticated AndroidPublisher client so the app boots
   * without Google credentials — it only fails when a purchase is verified.
   */
  private getPublisher(): androidpublisher_v3.Androidpublisher {
    if (this.publisher) return this.publisher;

    const credentials = this.loadServiceAccount();
    const auth = new google.auth.GoogleAuth({
      credentials,
      scopes: [ANDROID_PUBLISHER_SCOPE],
    });
    this.publisher = google.androidpublisher({ version: 'v3', auth });
    return this.publisher;
  }

  protected loadServiceAccount(): Record<string, unknown> {
    const b64 = this.config.google.serviceAccountJsonBase64;
    if (!b64) {
      throw new AppException('PAY-007', 502);
    }
    return JSON.parse(Buffer.from(b64, 'base64').toString('utf-8')) as Record<
      string,
      unknown
    >;
  }

  private getOAuthClient(): OAuth2Client {
    if (!this.oauthClient) {
      this.oauthClient = new OAuth2Client();
    }
    return this.oauthClient;
  }

  /**
   * The service-account email Google signs the RTDN OIDC push token with —
   * taken from `client_email` inside GOOGLE_SERVICE_ACCOUNT_JSON_BASE64.
   * Returns '' (fail-closed) when the JSON is unset or unparseable so the
   * caller rejects the webhook with PAY-008 rather than booting a 502 path.
   */
  private getRtdnServiceAccountEmail(): string {
    const b64 = this.config.google.serviceAccountJsonBase64;
    if (!b64) return '';
    try {
      const parsed = JSON.parse(
        Buffer.from(b64, 'base64').toString('utf-8'),
      ) as { client_email?: string };
      return parsed.client_email ?? '';
    } catch {
      return '';
    }
  }

  async verifyPurchase(
    input: VerifyPurchaseInput,
  ): Promise<NormalizedSubscription> {
    const publisher = this.getPublisher();

    // HIGH-26: a Lifetime purchase on Google Play is a one-time in-app
    // product, not a subscription — it has no entry in subscriptionsv2 and
    // must be verified through the separate Purchases.products API instead.
    // `isLifetime` is resolved by the controller from the Plan catalog
    // (Google itself has no self-describing "type" field on the token like
    // Apple's transaction does).
    if (input.isLifetime) {
      let data: androidpublisher_v3.Schema$ProductPurchase;
      try {
        const res = await publisher.purchases.products.get({
          packageName: this.config.google.packageName,
          productId: input.productRef,
          token: input.receiptData,
        });
        data = res.data;
      } catch (err) {
        this.logger.warn(
          `Google product purchase verification failed: ${this.errMsg(err)}`,
        );
        throw new AppException('PAY-001', 400);
      }

      return this.toNormalizedLifetimePurchase(
        data,
        input.productRef,
        input.receiptData,
      );
    }

    let data: androidpublisher_v3.Schema$SubscriptionPurchaseV2;
    try {
      const res = await publisher.purchases.subscriptionsv2.get({
        packageName: this.config.google.packageName,
        token: input.receiptData,
      });
      data = res.data;
    } catch (err) {
      this.logger.warn(
        `Google subscription verification failed: ${this.errMsg(err)}`,
      );
      throw new AppException('PAY-001', 400);
    }

    return this.toNormalizedSubscription(data, input.receiptData);
  }

  async verifyStorePurchase(
    input: VerifyStorePurchaseInput,
  ): Promise<VerifiedStoreSubscription> {
    const snapshot = await this.fetchStoreSubscription(
      input.receiptData,
      input.productRef,
    );
    if (!snapshot) {
      throw new AppException('PAY-003', 409);
    }
    return snapshot;
  }

  async refetchStoreSubscription(
    purchaseToken: string,
  ): Promise<VerifiedStoreSubscription | null> {
    if (!purchaseToken) {
      throw new AppException('PAY-001', 400);
    }
    return this.fetchStoreSubscription(purchaseToken);
  }

  private async fetchStoreSubscription(
    purchaseToken: string,
    requestedProductId?: string,
  ): Promise<VerifiedStoreSubscription | null> {
    if (!this.config.google.packageName) {
      throw new AppException('PAY-001', 503);
    }

    let data: androidpublisher_v3.Schema$SubscriptionPurchaseV2;
    try {
      const response = await this.getPublisher().purchases.subscriptionsv2.get({
        packageName: this.config.google.packageName,
        token: purchaseToken,
      });
      data = response.data;
    } catch (err) {
      const status = (err as { response?: { status?: number } })?.response
        ?.status;
      this.logger.warn(
        `Google Store claim verification failed (${status ?? 'unknown'})`,
      );
      throw new AppException(
        'PAY-001',
        status === 400 || status === 404 ? 400 : 503,
      );
    }

    if (data.subscriptionState === 'SUBSCRIPTION_STATE_PENDING') {
      return null;
    }

    return this.toVerifiedStoreSubscription(
      data,
      purchaseToken,
      requestedProductId,
    );
  }

  async parseWebhook(raw: RawWebhook): Promise<NormalizedWebhookEvent> {
    // Verify the Pub/Sub push OIDC token BEFORE trusting any body content.
    await this.verifyPushToken(raw);

    const decoded = this.decodeRtdnPayload(raw.body);
    if (!decoded) {
      throw new AppException('PAY-001', 400);
    }
    const { payload, messageId } = decoded;
    if (!messageId) {
      throw new AppException('PAY-001', 400);
    }

    const notif = payload.subscriptionNotification;
    if (!notif) {
      // BEH-6: test notification or non-subscription RTDN — return a no-op event
      // type the subscription state machine ignores (no create/transition,
      // no PAY-009). Use the unique Pub/Sub message id so test notifications
      // can't collide.
      return {
        provider: PaymentProvider.GOOGLE,
        eventId: messageId,
        eventType: 'unknown',
        providerSubscriptionId: '',
        occurredAt: this.eventTime(payload),
      };
    }

    const eventType = this.mapNotificationType(notif.notificationType);
    if (typeof notif.purchaseToken !== 'string' || !notif.purchaseToken.trim()) {
      throw new AppException('PAY-001', 400);
    }
    return {
      provider: PaymentProvider.GOOGLE,
      eventId: messageId,
      eventType,
      providerSubscriptionId: notif.purchaseToken,
      occurredAt: this.eventTime(payload),
      refund:
        eventType === 'refunded'
          ? { reason: 'revoke', at: this.eventTime(payload) }
          : undefined,
    };
  }

  private async verifyPushToken(raw: RawWebhook): Promise<void> {
    // RTDN hardening: audience is deployment configuration, never a request
    // value an attacker can influence through Host/X-Forwarded-* headers.
    const audience = this.config.google.rtdnOidcAudience;
    const serviceAccountEmail = this.getRtdnServiceAccountEmail();
    if (!audience || !serviceAccountEmail) {
      throw new AppException('PAY-001', 401);
    }

    const authHeader =
      raw.headers['authorization'] ?? raw.headers['Authorization'];
    const header = Array.isArray(authHeader) ? authHeader[0] : authHeader;
    const token = header?.startsWith('Bearer ')
      ? header.slice('Bearer '.length)
      : undefined;
    if (!token) {
      throw new AppException('PAY-001', 401);
    }

    let payload: TokenPayload | null;
    try {
      const ticket = await this.getOAuthClient().verifyIdToken({
        idToken: token,
        audience,
      });
      payload = ticket.getPayload() ?? null;
    } catch (err) {
      this.logger.warn('Google RTDN token verification failed');
      throw new AppException('PAY-001', 401);
    }

    // Bind the token to this app and to the Google-signed RTDN service account.
    if (payload?.aud !== audience) {
      throw new AppException('PAY-001', 401);
    }
    if (
      payload?.iss !== 'accounts.google.com' &&
      payload?.iss !== 'https://accounts.google.com'
    ) {
      throw new AppException('PAY-001', 401);
    }
    if (
      payload.email !== serviceAccountEmail ||
      payload.email_verified !== true
    ) {
      throw new AppException('PAY-001', 401);
    }
  }

  private toNormalizedSubscription(
    data: androidpublisher_v3.Schema$SubscriptionPurchaseV2,
    rawReceipt: string,
  ): NormalizedSubscription {
    const lineItem = data.lineItems?.[0];
    const expiryTime = lineItem?.expiryTime
      ? new Date(lineItem.expiryTime)
      : new Date(0);
    const startTime = data.startTime ? new Date(data.startTime) : new Date();
    const autoRenewing = Boolean(lineItem?.autoRenewingPlan?.autoRenewEnabled);

    return {
      provider: PaymentProvider.GOOGLE,
      providerSubscriptionId: data.latestOrderId ?? rawReceipt,
      productRef: lineItem?.productId ?? '',
      status: this.mapSubscriptionState(
        data.subscriptionState ?? '',
        expiryTime,
      ),
      currentPeriodStart: startTime,
      currentPeriodEnd: expiryTime,
      autoRenewing,
      isTrial: Boolean(lineItem?.offerDetails?.offerId),
      rawReceipt,
    };
  }

  private toVerifiedStoreSubscription(
    data: androidpublisher_v3.Schema$SubscriptionPurchaseV2,
    currentPurchaseToken: string,
    requestedProductId?: string,
  ): VerifiedStoreSubscription {
    const lineItem = data.lineItems?.[0];
    const currentProductId = lineItem?.productId ?? undefined;
    const expiryTime = lineItem?.expiryTime ?? undefined;
    const startTime = data.startTime ?? undefined;
    const latestTransactionId =
      lineItem?.latestSuccessfulOrderId ?? data.latestOrderId ?? undefined;
    if (
      !isStoreProductId(currentProductId) ||
      (requestedProductId !== undefined &&
        currentProductId !== requestedProductId) ||
      !expiryTime ||
      !startTime ||
      !latestTransactionId
    ) {
      throw new AppException('PAY-001', 400);
    }

    const currentPeriodStart = new Date(startTime);
    const currentPeriodEnd = new Date(expiryTime);
    if (
      Number.isNaN(currentPeriodStart.getTime()) ||
      Number.isNaN(currentPeriodEnd.getTime())
    ) {
      throw new AppException('PAY-001', 400);
    }

    const mappedStatus = this.toStoreStatus(data.subscriptionState ?? '');
    const requestedPendingProductId =
      lineItem?.deferredItemReplacement?.productId ?? null;
    if (
      requestedPendingProductId !== null &&
      !isStoreProductId(requestedPendingProductId)
    ) {
      throw new AppException('PAY-001', 400);
    }
    const linkedPurchaseToken = data.linkedPurchaseToken ?? null;
    const aliases = [
      { purchaseToken: currentPurchaseToken, isCurrent: true },
      ...(linkedPurchaseToken && linkedPurchaseToken !== currentPurchaseToken
        ? [{ purchaseToken: linkedPurchaseToken, isCurrent: false }]
        : []),
    ];
    const snapshot = {
      provider: StorePaymentProvider.GOOGLE,
      providerSubscriptionId: latestTransactionId,
      providerLineageKey: createHmac('sha256', this.config.encryption.key)
        .update(linkedPurchaseToken ?? currentPurchaseToken)
        .digest('hex'),
      productRef: currentProductId,
      currentProductId,
      billingPeriod: STORE_PRODUCT_BILLING_PERIOD[currentProductId],
      status: mappedStatus.status,
      isEntitling: mappedStatus.isEntitling,
      currentPeriodStart,
      currentPeriodEnd,
      autoRenewing: Boolean(lineItem?.autoRenewingPlan?.autoRenewEnabled),
      pendingProductId: requestedPendingProductId,
      pendingEffectiveAt: requestedPendingProductId ? currentPeriodEnd : null,
      latestTransactionId,
      // SubscriptionPurchaseV2 has no Store-issued monotonic update marker.
      // currentPeriodEnd remains an entitlement-period fact only.
      storeSnapshotAt: null,
      storeSnapshotId: latestTransactionId,
      revokedAt: null,
      revocationReason: null,
      isTrial: Boolean(lineItem?.offerDetails?.offerId),
      googleTokenAliases: aliases,
    } satisfies Omit<VerifiedStoreSubscription, 'storeSnapshotHash'>;

    return {
      ...snapshot,
      storeSnapshotHash: this.snapshotHash(snapshot),
    };
  }

  private toStoreStatus(state: string): {
    status: StoreSubscriptionStatus;
    isEntitling: boolean;
  } {
    switch (state) {
      case 'SUBSCRIPTION_STATE_ACTIVE':
        return { status: 'active', isEntitling: true };
      case 'SUBSCRIPTION_STATE_IN_GRACE_PERIOD':
        return { status: 'grace_period', isEntitling: true };
      case 'SUBSCRIPTION_STATE_CANCELED':
        return { status: 'active', isEntitling: true };
      case 'SUBSCRIPTION_STATE_ON_HOLD':
      case 'SUBSCRIPTION_STATE_PAUSED':
        return { status: 'billing_retry', isEntitling: false };
      case 'SUBSCRIPTION_STATE_EXPIRED':
        return { status: 'expired', isEntitling: false };
      default:
        throw new AppException('PAY-001', 400);
    }
  }

  private snapshotHash(
    snapshot: Omit<VerifiedStoreSubscription, 'storeSnapshotHash'>,
  ): string {
    const {
      googleTokenAliases: _googleTokenAliases,
      storeSnapshotAt: _storeSnapshotAt,
      storeSnapshotId: _storeSnapshotId,
      ...state
    } = snapshot;
    return createHash('sha256')
      .update(
        JSON.stringify({
          ...state,
          currentPeriodStart: state.currentPeriodStart.toISOString(),
          currentPeriodEnd: state.currentPeriodEnd.toISOString(),
          pendingEffectiveAt: state.pendingEffectiveAt?.toISOString() ?? null,
          revokedAt: state.revokedAt?.toISOString() ?? null,
        }),
      )
      .digest('hex');
  }

  /**
   * HIGH-26: normalize a one-time (Lifetime) product purchase from the
   * Purchases.products API. `purchaseState` 0=Purchased, 1=Canceled (refunded
   * or voided), 2=Pending (payment not yet complete — e.g. a pending cash
   * transaction). No `expiresDate` exists for a non-consumable product;
   * `currentPeriodEnd: null` marks it as never-expiring once purchased.
   */
  private toNormalizedLifetimePurchase(
    data: androidpublisher_v3.Schema$ProductPurchase,
    productRef: string,
    rawReceipt: string,
  ): NormalizedSubscription {
    const purchaseTimeMs = data.purchaseTimeMillis
      ? Number(data.purchaseTimeMillis)
      : Date.now();

    let status: NormalizedSubscription['status'];
    if (data.purchaseState === 0) status = 'active';
    else if (data.purchaseState === 1) status = 'canceled';
    else status = 'expired'; // pending or unknown — don't grant premium yet

    return {
      provider: PaymentProvider.GOOGLE,
      providerSubscriptionId: data.orderId ?? rawReceipt,
      productRef: data.productId ?? productRef,
      status,
      currentPeriodStart: new Date(purchaseTimeMs),
      currentPeriodEnd: null,
      autoRenewing: false,
      isTrial: false,
      rawReceipt,
    };
  }

  private mapSubscriptionState(
    state: string,
    expiry: Date,
  ): NormalizedSubscription['status'] {
    switch (state) {
      case 'SUBSCRIPTION_STATE_ACTIVE':
        return 'active';
      case 'SUBSCRIPTION_STATE_IN_GRACE_PERIOD':
      case 'SUBSCRIPTION_STATE_ON_HOLD':
        return 'past_due';
      case 'SUBSCRIPTION_STATE_CANCELED':
        return expiry > new Date() ? 'canceled' : 'expired';
      case 'SUBSCRIPTION_STATE_EXPIRED':
        return 'expired';
      default:
        return expiry > new Date() ? 'active' : 'expired';
    }
  }

  private decodeRtdnPayload(
    body: string | Buffer,
  ): { payload: GoogleRtdnPayload; messageId: string } | null {
    try {
      const str = typeof body === 'string' ? body : body.toString('utf-8');
      const envelope = JSON.parse(str) as {
        message?: { data?: string; messageId?: string; message_id?: string };
      };
      const dataB64 = envelope.message?.data;
      if (!dataB64) return null;
      const decoded = Buffer.from(dataB64, 'base64').toString('utf-8');
      const payload = JSON.parse(decoded) as GoogleRtdnPayload;
      const messageId =
        envelope.message?.messageId ?? envelope.message?.message_id ?? '';
      return { payload, messageId };
    } catch (err) {
      this.logger.warn(
        `Google RTDN payload could not be decoded: ${this.errMsg(err)}`,
      );
      return null;
    }
  }

  private eventTime(payload: GoogleRtdnPayload): Date {
    const ms = Number(payload.eventTimeMillis);
    return Number.isFinite(ms) && ms > 0 ? new Date(ms) : new Date();
  }

  private errMsg(err: unknown): string {
    return err instanceof Error ? err.message : String(err);
  }

  private mapNotificationType(
    notificationType: number,
  ): NormalizedWebhookEvent['eventType'] {
    // Google RTDN subscription notification types.
    switch (notificationType) {
      case 1: // SUBSCRIPTION_RECOVERED
      case 2: // SUBSCRIPTION_RENEWED
      case 7: // SUBSCRIPTION_RESTARTED
        return 'renewed';
      case 3: // SUBSCRIPTION_CANCELED
        return 'canceled';
      case 4: // SUBSCRIPTION_PURCHASED
        return 'purchased';
      case 5: // SUBSCRIPTION_ON_HOLD
      case 6: // SUBSCRIPTION_IN_GRACE_PERIOD
        return 'grace_period';
      case 12: // SUBSCRIPTION_REVOKED
        return 'refunded';
      case 13: // SUBSCRIPTION_EXPIRED
        return 'expired';
      case 20: // SUBSCRIPTION_PRICE_CHANGE_CONFIRMED
        return 'price_changed';
      default:
        // BEH-2: an unrecognized notification type must NOT grant/extend
        // premium. Return the no-op sentinel instead of 'renewed'.
        return 'unknown';
    }
  }
}
