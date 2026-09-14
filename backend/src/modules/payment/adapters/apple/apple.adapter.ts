import { readFileSync } from 'fs';
import { join } from 'path';
import { createHash } from 'crypto';
import { Inject, Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import {
  Environment,
  AppStoreServerAPIClient,
  AutoRenewStatus,
  SignedDataVerifier,
  Status,
  Type,
  type JWSRenewalInfoDecodedPayload,
  type JWSTransactionDecodedPayload,
  type ResponseBodyV2DecodedPayload,
  type StatusResponse,
} from '@apple/app-store-server-library';

import { AppException } from '@common/exceptions';
import { PaymentEnvironment } from '@common/enums';
import type { AppConfig } from '@/config/app.config';

import { PaymentProvider } from '../../enums';
import { StorePaymentProvider } from '../../enums';
import {
  isStoreProductId,
  STORE_PRODUCT_BILLING_PERIOD,
  type StoreProductId,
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

/** DER-encoded Apple Root CA certificates (vendored from Apple PKI). */
const APPLE_ROOT_CERT_FILES = [
  'AppleRootCA-G3.cer',
  'AppleRootCA-G2.cer',
  'AppleIncRootCertificate.cer',
  'AppleComputerRootCertificate.cer',
];

/**
 * Apple App Store In-App Purchase adapter.
 *
 * Verifies StoreKit JWS receipts and App Store Server Notification V2 payloads
 * with Apple's official `SignedDataVerifier` (full x5c certificate-chain check
 * against the bundled Apple root CAs). A forged or tampered receipt throws —
 * there is NO decode-only fallback.
 */
@Injectable()
export class AppleAdapter implements PaymentGatewayAdapter {
  readonly provider = PaymentProvider.APPLE;
  private verifier: SignedDataVerifier | null = null;
  private serverApiClient: AppStoreServerAPIClient | null = null;

  constructor(
    @InjectPinoLogger(AppleAdapter.name) private readonly logger: PinoLogger,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {}

  /**
   * Lazily build the verifier so the app boots without Apple config — it only
   * fails when an Apple purchase is actually verified.
   */
  private getVerifier(): SignedDataVerifier {
    if (this.verifier) return this.verifier;

    const { bundleId } = this.config.apple;
    if (!bundleId) {
      throw new AppException('PAY-007', 502);
    }

    const rootCerts = this.loadRootCertificates();
    // enableOnlineChecks=true → revocation + expiry checked against current date.
    const environment = this.storeEnvironment();
    const appAppleId = this.config.apple.appAppleId;
    if (environment === Environment.PRODUCTION) {
      if (
        typeof appAppleId !== 'number' ||
        !Number.isInteger(appAppleId) ||
        appAppleId <= 0
      ) {
        throw new AppException('PAY-001', 503);
      }
      this.verifier = new SignedDataVerifier(
        rootCerts,
        true,
        environment,
        bundleId,
        appAppleId,
      );
    } else {
      this.verifier = new SignedDataVerifier(
        rootCerts,
        true,
        environment,
        bundleId,
      );
    }
    return this.verifier;
  }

  private getServerApiClient(): AppStoreServerAPIClient {
    if (this.serverApiClient) return this.serverApiClient;

    const {
      appStoreIssuerId,
      appStoreKeyId,
      appStorePrivateKey,
      bundleId,
    } = this.config.apple;
    if (
      !appStoreIssuerId ||
      !appStoreKeyId ||
      !appStorePrivateKey ||
      !bundleId
    ) {
      throw new AppException('PAY-001', 503);
    }

    this.serverApiClient = new AppStoreServerAPIClient(
      appStorePrivateKey,
      appStoreKeyId,
      appStoreIssuerId,
      bundleId,
      this.storeEnvironment(),
    );
    return this.serverApiClient;
  }

  private storeEnvironment(): Environment {
    return this.config.payment.environment === PaymentEnvironment.PRODUCTION
      ? Environment.PRODUCTION
      : Environment.SANDBOX;
  }

  /**
   * Load the vendored DER root certificates. Protected so it stays the single
   * seam for the cert directory; the build emits CommonJS so `__dirname`
   * resolves to this adapter's compiled folder (next to `certs/`).
   */
  protected loadRootCertificates(): Buffer[] {
    return APPLE_ROOT_CERT_FILES.map((file) =>
      readFileSync(join(__dirname, 'certs', file)),
    );
  }

  async verifyPurchase(
    input: VerifyPurchaseInput,
  ): Promise<NormalizedSubscription> {
    const verifier = this.getVerifier();
    let tx: JWSTransactionDecodedPayload;
    try {
      tx = await verifier.verifyAndDecodeTransaction(input.receiptData);
    } catch (err) {
      this.logger.warn(
        `Apple transaction verification failed: ${this.errMsg(err)}`,
      );
      throw new AppException('PAY-001', 400);
    }

    return this.toNormalizedSubscription(tx, input.receiptData);
  }

  async verifyStorePurchase(
    input: VerifyStorePurchaseInput,
  ): Promise<VerifiedStoreSubscription> {
    // Store claims need the Server API credentials as well as the local JWS
    // verifier. Check them first so a missing bundle ID follows the Store claim
    // error contract rather than the legacy verifier's PAY-007 path.
    this.getServerApiClient();
    const verifier = this.getVerifier();
    let directTransaction: JWSTransactionDecodedPayload;
    try {
      directTransaction = await verifier.verifyAndDecodeTransaction(
        input.receiptData,
      );
    } catch (err) {
      this.logger.warn(
        `Apple Store claim transaction verification failed: ${this.errMsg(err)}`,
      );
      throw new AppException('PAY-001', 400);
    }

    const originalTransactionId = directTransaction.originalTransactionId;
    const directProductId = directTransaction.productId;
    if (
      !originalTransactionId ||
      !isStoreProductId(directProductId) ||
      directProductId !== input.productRef
    ) {
      throw new AppException('PAY-001', 400);
    }

    const snapshot = await this.refetchStoreSubscription(originalTransactionId);
    if (snapshot.currentProductId !== input.productRef) {
      throw new AppException('PAY-001', 400);
    }
    return snapshot;
  }

  async refetchStoreSubscription(
    originalTransactionId: string,
  ): Promise<VerifiedStoreSubscription> {
    if (!originalTransactionId) {
      throw new AppException('PAY-001', 400);
    }

    const serverApiClient = this.getServerApiClient();
    const verifier = this.getVerifier();
    let response: StatusResponse;
    try {
      response = await serverApiClient.getAllSubscriptionStatuses(
        originalTransactionId,
      );
    } catch (err) {
      this.logger.warn('Apple Store claim status fetch failed');
      throw new AppException('PAY-001', 503);
    }

    const lastTransaction = response.data
      ?.flatMap((group) => group.lastTransactions ?? [])
      .find((item) => item.originalTransactionId === originalTransactionId);
    if (
      !lastTransaction?.signedTransactionInfo ||
      !lastTransaction.signedRenewalInfo
    ) {
      throw new AppException('PAY-001', 400);
    }

    let transaction: JWSTransactionDecodedPayload;
    let renewal: JWSRenewalInfoDecodedPayload;
    try {
      [transaction, renewal] = await Promise.all([
        verifier.verifyAndDecodeTransaction(
          lastTransaction.signedTransactionInfo,
        ),
        verifier.verifyAndDecodeRenewalInfo(lastTransaction.signedRenewalInfo),
      ]);
    } catch (err) {
      this.logger.warn(
        `Apple Store claim status signature verification failed: ${this.errMsg(err)}`,
      );
      throw new AppException('PAY-001', 400);
    }

    if (
      transaction.originalTransactionId !== originalTransactionId ||
      !isStoreProductId(transaction.productId)
    ) {
      throw new AppException('PAY-001', 400);
    }

    return this.toVerifiedStoreSubscription(
      transaction,
      renewal,
      lastTransaction.status,
    );
  }

  async parseWebhook(raw: RawWebhook): Promise<NormalizedWebhookEvent> {
    const signedPayload = this.extractSignedPayload(raw.body);
    if (!signedPayload) {
      throw new AppException('PAY-001', 400);
    }

    const verifier = this.getVerifier();
    let notification: ResponseBodyV2DecodedPayload;
    try {
      notification = await verifier.verifyAndDecodeNotification(signedPayload);
    } catch (err) {
      this.logger.warn(
        `Apple notification verification failed: ${this.errMsg(err)}`,
      );
      throw new AppException('PAY-001', 401);
    }

    const eventType = this.mapNotificationType(
      notification.notificationType ?? '',
    );
    const eventId = notification.notificationUUID;
    if (!eventId) {
      throw new AppException('PAY-001', 400);
    }

    // The transaction info inside the notification is itself a signed JWS.
    let txInfo: JWSTransactionDecodedPayload | undefined;
    const signedTx = notification.data?.signedTransactionInfo;
    if (signedTx) {
      try {
        txInfo = await verifier.verifyAndDecodeTransaction(signedTx);
      } catch (err) {
        this.logger.warn(
          `Apple notification transaction verification failed: ${this.errMsg(err)}`,
        );
        throw new AppException('PAY-001', 401);
      }
    }

    const occurredAt = notification.signedDate
      ? new Date(notification.signedDate)
      : new Date();

    return {
      provider: PaymentProvider.APPLE,
      eventId,
      eventType,
      providerSubscriptionId: txInfo?.originalTransactionId ?? '',
      occurredAt,
      refund:
        eventType === 'refunded'
          ? { reason: 'refund', at: occurredAt }
          : undefined,
    };
  }

  private toNormalizedSubscription(
    tx: JWSTransactionDecodedPayload,
    rawReceipt: string,
  ): NormalizedSubscription {
    const now = Date.now();

    // HIGH-26: a Non-Consumable purchase (the Lifetime product on Apple) has
    // no `expiresDate` at all — it never renews and never expires. Detect it
    // via the transaction's own `type` field (self-detecting; does not rely
    // on the controller's `isLifetime` input, which Apple's adapter ignores)
    // and short-circuit before the expiresDate-based status heuristic below,
    // which would otherwise read the missing expiresDate as "already expired".
    if (tx.type === Type.NON_CONSUMABLE) {
      return {
        provider: PaymentProvider.APPLE,
        providerSubscriptionId: tx.originalTransactionId ?? '',
        productRef: tx.productId ?? '',
        status: 'active',
        currentPeriodStart: new Date(tx.purchaseDate ?? now),
        currentPeriodEnd: null,
        autoRenewing: false,
        isTrial: false,
        rawReceipt,
      };
    }

    const expiresMs = tx.expiresDate ?? 0;

    // BEH-4: honor Apple's transaction `status` when present so grace/on-hold/
    // revoked states survive normalization (1 active, 2 expired, 3 past_due/
    // grace, 4 past_due/revoked). The decoded JWS transaction does not always
    // carry `status`, so fall back to the expiresDate heuristic when absent.
    const appleStatus = (tx as { status?: number }).status;
    let status: NormalizedSubscription['status'];
    if (appleStatus === 1) status = 'active';
    else if (appleStatus === 2) status = 'expired';
    else if (appleStatus === 3 || appleStatus === 4) status = 'past_due';
    else status = expiresMs > now ? 'active' : 'expired';

    return {
      provider: PaymentProvider.APPLE,
      providerSubscriptionId: tx.originalTransactionId ?? '',
      productRef: tx.productId ?? '',
      status,
      currentPeriodStart: new Date(tx.purchaseDate ?? now),
      currentPeriodEnd: new Date(expiresMs),
      autoRenewing: true,
      // offerType 1 = INTRODUCTORY_OFFER (free-trial style intro period).
      isTrial: tx.offerType === 1,
      rawReceipt,
    };
  }

  private toVerifiedStoreSubscription(
    transaction: JWSTransactionDecodedPayload,
    renewal: JWSRenewalInfoDecodedPayload,
    appleStatus: Status | number | undefined,
  ): VerifiedStoreSubscription {
    const currentProductId = transaction.productId;
    const originalTransactionId = transaction.originalTransactionId;
    const latestTransactionId = transaction.transactionId;
    const expiresDate = transaction.expiresDate;
    const purchaseDate = transaction.purchaseDate;
    const transactionSignedDate = transaction.signedDate;
    const renewalSignedDate = renewal.signedDate;
    if (
      !isStoreProductId(currentProductId) ||
      !originalTransactionId ||
      !latestTransactionId ||
      !expiresDate ||
      !purchaseDate ||
      typeof transactionSignedDate !== 'number' ||
      !Number.isFinite(transactionSignedDate) ||
      typeof renewalSignedDate !== 'number' ||
      !Number.isFinite(renewalSignedDate)
    ) {
      throw new AppException('PAY-001', 400);
    }

    const mappedStatus = this.toStoreStatus(appleStatus);
    const requestedPendingProductId = renewal.autoRenewProductId;
    let pendingProductId: StoreProductId | null = null;
    if (
      requestedPendingProductId &&
      requestedPendingProductId !== currentProductId
    ) {
      if (!isStoreProductId(requestedPendingProductId)) {
        throw new AppException('PAY-001', 400);
      }
      pendingProductId = requestedPendingProductId;
    }

    const snapshot = {
      provider: StorePaymentProvider.APPLE,
      providerSubscriptionId: originalTransactionId,
      providerLineageKey: originalTransactionId,
      productRef: currentProductId,
      currentProductId,
      billingPeriod: STORE_PRODUCT_BILLING_PERIOD[currentProductId],
      status: mappedStatus.status,
      isEntitling: mappedStatus.isEntitling,
      currentPeriodStart: new Date(purchaseDate),
      currentPeriodEnd: new Date(expiresDate),
      autoRenewing: renewal.autoRenewStatus === AutoRenewStatus.ON,
      pendingProductId,
      pendingEffectiveAt: pendingProductId
        ? new Date(renewal.renewalDate ?? expiresDate)
        : null,
      latestTransactionId,
      storeSnapshotAt: new Date(
        Math.max(transactionSignedDate, renewalSignedDate),
      ),
      storeSnapshotId: latestTransactionId,
      revokedAt: transaction.revocationDate
        ? new Date(transaction.revocationDate)
        : null,
      revocationReason: transaction.revocationReason
        ? String(transaction.revocationReason)
        : null,
      isTrial: transaction.offerType === 1,
    } satisfies Omit<VerifiedStoreSubscription, 'storeSnapshotHash'>;

    return {
      ...snapshot,
      storeSnapshotHash: this.snapshotHash(snapshot),
    };
  }

  private toStoreStatus(status: Status | number | undefined): {
    status: StoreSubscriptionStatus;
    isEntitling: boolean;
  } {
    switch (status) {
      case Status.ACTIVE:
        return { status: 'active', isEntitling: true };
      case Status.BILLING_GRACE_PERIOD:
        return { status: 'grace_period', isEntitling: true };
      case Status.BILLING_RETRY:
        return { status: 'billing_retry', isEntitling: false };
      case Status.REVOKED:
        return { status: 'revoked', isEntitling: false };
      case Status.EXPIRED:
      default:
        return { status: 'expired', isEntitling: false };
    }
  }

  private snapshotHash(
    snapshot: Omit<VerifiedStoreSubscription, 'storeSnapshotHash'>,
  ): string {
    const {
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
          pendingEffectiveAt:
            state.pendingEffectiveAt?.toISOString() ?? null,
          revokedAt: state.revokedAt?.toISOString() ?? null,
        }),
      )
      .digest('hex');
  }

  private extractSignedPayload(body: string | Buffer): string | null {
    try {
      const str = typeof body === 'string' ? body : body.toString('utf-8');
      const parsed = JSON.parse(str) as { signedPayload?: string };
      return parsed.signedPayload ?? null;
    } catch (err) {
      this.logger.warn(
        `Apple webhook body is not valid JSON: ${this.errMsg(err)}`,
      );
      return null;
    }
  }

  private errMsg(err: unknown): string {
    return err instanceof Error ? err.message : String(err);
  }

  private mapNotificationType(
    type: string,
  ): NormalizedWebhookEvent['eventType'] {
    switch (type) {
      case 'SUBSCRIBED':
        return 'purchased';
      case 'DID_RENEW':
      case 'RENEWAL_EXTENDED':
        return 'renewed';
      case 'EXPIRED':
        return 'expired';
      case 'REFUND':
      case 'REVOKE':
        return 'refunded';
      case 'DID_CHANGE_RENEWAL_PREF':
      case 'PRICE_INCREASE':
        return 'price_changed';
      case 'GRACE_PERIOD_EXPIRED':
      case 'DID_FAIL_TO_RENEW':
        return 'grace_period';
      case 'DID_CHANGE_RENEWAL_STATUS':
        return 'canceled';
      default:
        // BEH-2: an unrecognized notification type must NOT grant/extend
        // premium. Return the no-op sentinel instead of 'renewed'.
        return 'unknown';
    }
  }
}
