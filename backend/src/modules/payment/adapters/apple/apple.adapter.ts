import { readFileSync } from 'fs';
import { join } from 'path';
import { createHash } from 'crypto';
import { Inject, Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import {
  Environment,
  AutoRenewStatus,
  OfferDiscountType,
  SignedDataVerifier,
  VerificationException,
  VerificationStatus,
  Status,
  type JWSRenewalInfoDecodedPayload,
  type JWSTransactionDecodedPayload,
  type ResponseBodyV2DecodedPayload,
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

/**
 * Apple App Store In-App Purchase adapter.
 *
 * Verifies StoreKit JWS receipts and App Store Server Notification V2 payloads
 * with Apple's official `SignedDataVerifier` (full x5c certificate-chain check
 * against the bundled Apple root CAs). A forged or tampered receipt throws —
 * there is NO decode-only fallback.
 *
 * Deliberately does not call Apple's App Store Server API — no Issuer ID/Key ID/
 * private key required. A client-triggered verify only has the transaction JWS
 * the client sent, so its snapshot uses heuristics (see
 * `toVerifiedStoreSubscriptionFromTransaction`). Webhook notifications get full
 * fidelity: Apple's own push payload already carries the signed renewal info and
 * status alongside the transaction, so `parseWebhook` builds the canonical
 * snapshot straight from what Apple pushed instead of calling back to Apple.
 */
@Injectable()
export class AppleAdapter implements PaymentGatewayAdapter {
  readonly provider = PaymentProvider.APPLE;
  private readonly verifiers = new Map<Environment, SignedDataVerifier>();

  constructor(
    @InjectPinoLogger(AppleAdapter.name) private readonly logger: PinoLogger,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {}

  /**
   * Lazily build the verifier so the app boots without Apple config — it only
   * fails when an Apple purchase is actually verified.
   */
  private getVerifier(
    environment = this.storeEnvironment(),
  ): SignedDataVerifier {
    const cached = this.verifiers.get(environment);
    if (cached) return cached;

    const { bundleId } = this.config.apple;
    if (!bundleId) {
      throw new AppException('PAY-007', 502);
    }

    const rootCerts = this.loadRootCertificates();
    // enableOnlineChecks=true → revocation + expiry checked against current date.
    const appAppleId = this.config.apple.appAppleId;
    let verifier: SignedDataVerifier;
    if (environment === Environment.PRODUCTION) {
      if (
        typeof appAppleId !== 'number' ||
        !Number.isInteger(appAppleId) ||
        appAppleId <= 0
      ) {
        throw new AppException('PAY-001', 503);
      }
      verifier = new SignedDataVerifier(
        rootCerts,
        true,
        environment,
        bundleId,
        appAppleId,
      );
    } else {
      verifier = new SignedDataVerifier(rootCerts, true, environment, bundleId);
    }
    this.verifiers.set(environment, verifier);
    return verifier;
  }

  private async verifySignedData<T>(
    verify: (verifier: SignedDataVerifier) => Promise<T>,
  ): Promise<T> {
    const verifier = this.getVerifier();
    try {
      return await verify(verifier);
    } catch (error) {
      if (
        this.storeEnvironment() !== Environment.PRODUCTION ||
        !this.config.apple.allowSandboxInProd ||
        !(error instanceof VerificationException) ||
        error.status !== VerificationStatus.INVALID_ENVIRONMENT
      ) {
        throw error;
      }
      // The fallback still verifies the signature, chain, bundle and Sandbox
      // environment. Never authorize a purchase from a decode-only payload.
      return verify(this.getVerifier(Environment.SANDBOX));
    }
  }

  private storeEnvironment(): Environment {
    return this.config.payment.environment === PaymentEnvironment.PRODUCTION
      ? Environment.PRODUCTION
      : Environment.SANDBOX;
  }

  /**
   * Load only the roots selected by the build-time Apple PKI sync. The build
   * emits CommonJS, with the manifest and DER assets next to this adapter.
   */
  protected loadRootCertificates(
    directory = join(__dirname, 'certs'),
  ): Buffer[] {
    const manifest = JSON.parse(
      readFileSync(join(directory, 'roots.json'), 'utf8'),
    ) as { certificates: { file: string; sha256: string }[] };
    if (!manifest.certificates.length) {
      throw new Error('Apple root certificate manifest is empty');
    }

    return manifest.certificates.map(({ file, sha256 }) => {
      if (!/^[a-f0-9]{64}$/.test(sha256) || file !== `${sha256}.cer`) {
        throw new Error('Invalid Apple root certificate fingerprint filename');
      }
      const certificate = readFileSync(join(directory, file));
      if (createHash('sha256').update(certificate).digest('hex') !== sha256) {
        throw new Error(`Apple root certificate fingerprint mismatch: ${file}`);
      }
      return certificate;
    });
  }

  async verifyPurchase(
    input: VerifyPurchaseInput,
  ): Promise<NormalizedSubscription> {
    this.getVerifier();
    let tx: JWSTransactionDecodedPayload;
    try {
      tx = await this.verifySignedData((candidate) =>
        candidate.verifyAndDecodeTransaction(input.receiptData),
      );
    } catch (err) {
      this.logVerificationFailure('transaction', err);
      throw new AppException('PAY-001', 400);
    }

    return this.toNormalizedSubscription(tx, input.receiptData);
  }

  async verifyStorePurchase(
    input: VerifyStorePurchaseInput,
  ): Promise<VerifiedStoreSubscription> {
    this.getVerifier();
    let directTransaction: JWSTransactionDecodedPayload;
    try {
      directTransaction = await this.verifySignedData((candidate) =>
        candidate.verifyAndDecodeTransaction(input.receiptData),
      );
    } catch (err) {
      this.logVerificationFailure('store_claim_transaction', err);
      throw new AppException('PAY-001', 400);
    }

    const directProductId = directTransaction.productId;
    if (
      !directTransaction.originalTransactionId ||
      !isStoreProductId(directProductId) ||
      directProductId !== input.productRef
    ) {
      throw new AppException('PAY-001', 400);
    }

    return this.toVerifiedStoreSubscriptionFromTransaction(directTransaction);
  }

  async parseWebhook(raw: RawWebhook): Promise<NormalizedWebhookEvent> {
    const signedPayload = this.extractSignedPayload(raw.body);
    if (!signedPayload) {
      throw new AppException('PAY-001', 400);
    }

    let verifier = this.getVerifier();
    let notification: ResponseBodyV2DecodedPayload;
    try {
      if (
        this.storeEnvironment() === Environment.PRODUCTION &&
        this.config.apple.allowSandboxInProd
      ) {
        // SDK 3.x checks numeric app ID before environment in Production.
        // Sandbox first avoids that ordering trap without relaxing either
        // verifier's identity/signature checks or trusting unsigned claims.
        try {
          notification = await this.getVerifier(
            Environment.SANDBOX,
          ).verifyAndDecodeNotification(signedPayload);
        } catch (error) {
          if (
            !(error instanceof VerificationException) ||
            error.status !== VerificationStatus.INVALID_ENVIRONMENT
          ) {
            throw error;
          }
          notification =
            await verifier.verifyAndDecodeNotification(signedPayload);
        }
      } else {
        notification =
          await verifier.verifyAndDecodeNotification(signedPayload);
      }
    } catch (err) {
      this.logVerificationFailure('notification', err);
      throw new AppException('PAY-001', 401);
    }

    // The environment is trusted only after the outer notification is verified.
    if (notification.data?.environment === Environment.SANDBOX) {
      verifier = this.getVerifier(Environment.SANDBOX);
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
        this.logVerificationFailure(
          'notification_transaction',
          err,
          notification.data?.environment,
        );
        throw new AppException('PAY-001', 401);
      }
    }

    // Subscription-lifecycle notifications also carry the signed renewal info
    // alongside the transaction — enough to build the canonical snapshot
    // without calling back to Apple's Server API.
    let renewalInfo: JWSRenewalInfoDecodedPayload | undefined;
    const signedRenewal = notification.data?.signedRenewalInfo;
    if (signedRenewal) {
      try {
        renewalInfo = await verifier.verifyAndDecodeRenewalInfo(signedRenewal);
      } catch (err) {
        this.logVerificationFailure(
          'notification_renewal',
          err,
          notification.data?.environment,
        );
        throw new AppException('PAY-001', 401);
      }
    }

    const verifiedSnapshot =
      txInfo && renewalInfo
        ? this.toVerifiedStoreSubscription(
            txInfo,
            renewalInfo,
            notification.data?.status,
          )
        : undefined;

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
      verifiedSnapshot,
    };
  }

  private toNormalizedSubscription(
    tx: JWSTransactionDecodedPayload,
    rawReceipt: string,
  ): NormalizedSubscription {
    const now = Date.now();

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
      isTrial: tx.offerDiscountType === OfferDiscountType.FREE_TRIAL,
      rawReceipt,
    };
  }

  /**
   * Builds a canonical snapshot from a single client-submitted transaction JWS
   * only — no renewal info, since a fresh purchase/restore only carries the
   * transaction. `autoRenewing` is assumed true and there is no pending-plan
   * signal; `status` falls back to the expiresDate/revocationDate heuristic
   * instead of Apple's own Status enum (only available via renewal info).
   */
  private toVerifiedStoreSubscriptionFromTransaction(
    transaction: JWSTransactionDecodedPayload,
  ): VerifiedStoreSubscription {
    const currentProductId = transaction.productId;
    const originalTransactionId = transaction.originalTransactionId;
    const latestTransactionId = transaction.transactionId;
    const expiresDate = transaction.expiresDate;
    const purchaseDate = transaction.purchaseDate;
    const transactionSignedDate = transaction.signedDate;
    if (
      !isStoreProductId(currentProductId) ||
      !originalTransactionId ||
      !latestTransactionId ||
      !expiresDate ||
      !purchaseDate ||
      typeof transactionSignedDate !== 'number' ||
      !Number.isFinite(transactionSignedDate)
    ) {
      throw new AppException('PAY-001', 400);
    }

    const revokedAt = transaction.revocationDate
      ? new Date(transaction.revocationDate)
      : null;
    const status: StoreSubscriptionStatus = revokedAt
      ? 'revoked'
      : expiresDate > Date.now()
        ? 'active'
        : 'expired';

    const snapshot = {
      provider: StorePaymentProvider.APPLE,
      providerSubscriptionId: originalTransactionId,
      providerLineageKey: originalTransactionId,
      productRef: currentProductId,
      currentProductId,
      billingPeriod: STORE_PRODUCT_BILLING_PERIOD[currentProductId],
      status,
      isEntitling: status === 'active',
      currentPeriodStart: new Date(purchaseDate),
      currentPeriodEnd: new Date(expiresDate),
      autoRenewing: true,
      pendingProductId: null,
      pendingEffectiveAt: null,
      latestTransactionId,
      storeSnapshotAt: new Date(transactionSignedDate),
      storeSnapshotId: latestTransactionId,
      revokedAt,
      revocationReason: transaction.revocationReason
        ? String(transaction.revocationReason)
        : null,
      isTrial: transaction.offerDiscountType === OfferDiscountType.FREE_TRIAL,
      inAppOwnershipType: transaction.inAppOwnershipType ?? null,
    } satisfies Omit<VerifiedStoreSubscription, 'storeSnapshotHash'>;

    return {
      ...snapshot,
      storeSnapshotHash: this.snapshotHash(snapshot),
      verifiedPurchaseEnvironment:
        transaction.environment === Environment.PRODUCTION
          ? 'production'
          : transaction.environment === Environment.SANDBOX ||
              transaction.environment === Environment.XCODE ||
              transaction.environment === Environment.LOCAL_TESTING
            ? 'sandbox'
            : undefined,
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
      isTrial: transaction.offerDiscountType === OfferDiscountType.FREE_TRIAL,
      inAppOwnershipType: transaction.inAppOwnershipType ?? null,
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
      // Audit-only (C5): must not perturb the replay-idempotency fingerprint —
      // excluded exactly like storeSnapshotAt/storeSnapshotId above.
      inAppOwnershipType: _inAppOwnershipType,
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

  private logVerificationFailure(
    stage: string,
    error: unknown,
    verifiedEnvironment?: string,
  ): void {
    // PinoLogger inherits the existing HTTP request logger/req.id binding.
    const status =
      error instanceof VerificationException ? error.status : undefined;
    this.logger.warn(
      {
        provider: 'apple',
        stage,
        verificationStatus: status,
        verificationStatusName:
          status === undefined ? 'UNKNOWN' : VerificationStatus[status],
        configuredEnvironment: this.storeEnvironment(),
        verifiedEnvironment,
      },
      'Apple signed data verification failed',
    );
  }

  private errMsg(err: unknown): string {
    // Never include provider error messages: they may embed submitted proofs.
    return err instanceof VerificationException
      ? `status=${err.status} name=${VerificationStatus[err.status] ?? 'UNKNOWN'} environment=${this.storeEnvironment()}`
      : 'verification_error';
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
