import { readFileSync } from 'fs';
import { join } from 'path';
import { Inject, Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import {
  Environment,
  SignedDataVerifier,
  Type,
  type JWSTransactionDecodedPayload,
  type ResponseBodyV2DecodedPayload,
} from '@apple/app-store-server-library';

import { AppException } from '@common/exceptions';
import { PaymentEnvironment } from '@common/enums';
import type { AppConfig } from '@/config/app.config';

import { PaymentProvider } from '../../enums';
import type {
  PaymentGatewayAdapter,
  RawWebhook,
  VerifyPurchaseInput,
} from '../payment-gateway.adapter';
import type {
  NormalizedSubscription,
  NormalizedWebhookEvent,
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

    const environment =
      this.config.payment.environment === PaymentEnvironment.PRODUCTION
        ? Environment.PRODUCTION
        : Environment.SANDBOX;

    const rootCerts = this.loadRootCertificates();
    // enableOnlineChecks=true → revocation + expiry checked against current date.
    this.verifier = new SignedDataVerifier(
      rootCerts,
      true,
      environment,
      bundleId,
    );
    return this.verifier;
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
      throw new AppException('PAY-002', 400);
    }

    return this.toNormalizedSubscription(tx, input.receiptData);
  }

  async parseWebhook(raw: RawWebhook): Promise<NormalizedWebhookEvent> {
    const signedPayload = this.extractSignedPayload(raw.body);
    if (!signedPayload) {
      throw new AppException('PAY-008', 400);
    }

    const verifier = this.getVerifier();
    let notification: ResponseBodyV2DecodedPayload;
    try {
      notification = await verifier.verifyAndDecodeNotification(signedPayload);
    } catch (err) {
      this.logger.warn(
        `Apple notification verification failed: ${this.errMsg(err)}`,
      );
      throw new AppException('PAY-008', 400);
    }

    const eventType = this.mapNotificationType(
      notification.notificationType ?? '',
    );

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
        throw new AppException('PAY-008', 400);
      }
    }

    const occurredAt = notification.signedDate
      ? new Date(notification.signedDate)
      : new Date();

    return {
      provider: PaymentProvider.APPLE,
      eventId: `${notification.notificationUUID ?? notification.notificationType}_${txInfo?.originalTransactionId ?? ''}`,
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
