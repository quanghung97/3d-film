// @ts-nocheck
import { jest } from '@jest/globals';

import { PaymentEnvironment } from '@common/enums';
import type { AppConfig } from '@/config/app.config';
import { pinoLoggerStub } from '../../../../config/logger-stub';

/**
 * Apple adapter unit tests. The cryptographic verification is delegated to
 * Apple's official `SignedDataVerifier` (not re-tested here) — these specs mock
 * that verifier and cover OUR integration: normalized-shape mapping, event
 * mapping, and fail-closed error mapping when verification throws.
 */

type TxPayload = Record<string, unknown>;
type NotificationPayload = Record<string, unknown>;

const verifyAndDecodeTransaction =
  jest.fn<(jws: string) => Promise<TxPayload>>();
const verifyAndDecodeNotification =
  jest.fn<(jws: string) => Promise<NotificationPayload>>();

// Mock Apple's library so no real certificate chain / crypto runs.
// HIGH-26: AppleAdapter also imports `Type` (to detect Non-Consumable/lifetime
// transactions) — the mock must carry it too, or the dynamic import below fails
// with "does not provide an export named 'Type'" since unstable_mockModule
// replaces the whole module, not just the members referenced at mock-time.
jest.unstable_mockModule('@apple/app-store-server-library', () => ({
  SignedDataVerifier: class {
    verifyAndDecodeTransaction = verifyAndDecodeTransaction;
    verifyAndDecodeNotification = verifyAndDecodeNotification;
  },
  Environment: { SANDBOX: 'Sandbox', PRODUCTION: 'Production' },
  Type: {
    AUTO_RENEWABLE_SUBSCRIPTION: 'Auto-Renewable Subscription',
    NON_CONSUMABLE: 'Non-Consumable',
    CONSUMABLE: 'Consumable',
    NON_RENEWING_SUBSCRIPTION: 'Non-Renewing Subscription',
  },
}));

// Dynamic import is required so the unstable_mockModule call above is applied
// before AppleAdapter loads the Apple SDK.
const appleModule: typeof import('@/modules/payment/adapters/apple/apple.adapter') =
  await import('@/modules/payment/adapters/apple/apple.adapter');
const { AppleAdapter } = appleModule;

const enumsModule: typeof import('@/modules/payment/enums') =
  await import('@/modules/payment/enums');
const { PaymentProvider } = enumsModule;

const config = {
  apple: {
    clientId: 'com.example.harness',
    privateKeyBase64: undefined,
    bundleId: 'com.example.harness',
    allowSandboxInProd: false,
  },
  payment: { environment: PaymentEnvironment.SANDBOX, gracePeriodDays: 16 },
} as unknown as AppConfig;

describe('AppleAdapter', () => {
  let adapter: InstanceType<typeof AppleAdapter>;

  beforeEach(() => {
    jest.clearAllMocks();
    adapter = new AppleAdapter(pinoLoggerStub(), config);
    // Root-cert files load via __dirname at runtime (CommonJS build); stub the
    // seam so the mocked verifier path never touches the filesystem under ESM.
    jest
      .spyOn(
        adapter as unknown as { loadRootCertificates: () => Buffer[] },
        'loadRootCertificates',
      )
      .mockReturnValue([]);
  });

  it('exposes the apple provider', () => {
    expect(adapter.provider).toBe(PaymentProvider.APPLE);
  });

  describe('getVerifier (construction)', () => {
    it('throws PAY-007 when bundleId is not configured', async () => {
      const noBundle = {
        ...config,
        apple: { ...config.apple, bundleId: '' },
      };
      const a = new AppleAdapter(pinoLoggerStub(), noBundle);
      jest
        .spyOn(
          a as unknown as { loadRootCertificates: () => Buffer[] },
          'loadRootCertificates',
        )
        .mockReturnValue([]);

      await expect(
        a.verifyPurchase({ receiptData: 'x', productRef: 'p' }),
      ).rejects.toMatchObject({ code: 'PAY-007' });
    });

    it('builds the verifier once and caches it', async () => {
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'o',
        productId: 'p',
        purchaseDate: Date.now(),
        expiresDate: Date.now() + 1000,
      });
      const loadSpy = jest.spyOn(
        adapter as unknown as { loadRootCertificates: () => Buffer[] },
        'loadRootCertificates',
      );

      await adapter.verifyPurchase({ receiptData: 'a', productRef: 'p' });
      await adapter.verifyPurchase({ receiptData: 'b', productRef: 'p' });

      // Certs loaded only on first build (verifier cached thereafter).
      expect(loadSpy).toHaveBeenCalledTimes(1);
    });
  });

  describe('verifyPurchase', () => {
    it('maps a verified transaction to a NormalizedSubscription', async () => {
      const purchase = Date.now() - 24 * 60 * 60 * 1000; // yesterday
      const expires = Date.now() + 30 * 24 * 60 * 60 * 1000; // +30d (active)
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'orig-tx-1',
        transactionId: 'tx-1',
        productId: 'premium_monthly',
        purchaseDate: purchase,
        expiresDate: expires,
        environment: 'Sandbox',
      });

      const result = await adapter.verifyPurchase({
        receiptData: 'signed.jws.token',
        productRef: 'premium_monthly',
      });

      expect(verifyAndDecodeTransaction).toHaveBeenCalledWith(
        'signed.jws.token',
      );
      expect(result).toMatchObject({
        provider: PaymentProvider.APPLE,
        providerSubscriptionId: 'orig-tx-1',
        productRef: 'premium_monthly',
        status: 'active',
        autoRenewing: true,
        isTrial: false,
      });
      expect(result.currentPeriodStart).toEqual(new Date(purchase));
      expect(result.currentPeriodEnd).toEqual(new Date(expires));
    });

    it('marks an introductory-offer transaction as a trial', async () => {
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'orig-tx-2',
        productId: 'premium_monthly',
        purchaseDate: Date.UTC(2026, 0, 1),
        expiresDate: Date.UTC(2026, 1, 1),
        environment: 'Sandbox',
        offerType: 1, // INTRODUCTORY_OFFER
      });

      const result = await adapter.verifyPurchase({
        receiptData: 'signed.jws.token',
        productRef: 'premium_monthly',
      });

      expect(result.isTrial).toBe(true);
    });

    // HIGH-26: a Non-Consumable (lifetime) transaction has no expiresDate and
    // must not be read as "already expired" by the expiresDate heuristic.
    it('maps a Non-Consumable (lifetime) transaction with no expiry', async () => {
      const purchase = Date.now() - 24 * 60 * 60 * 1000; // yesterday
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'orig-tx-lifetime',
        productId: 'lifetime_unlock',
        purchaseDate: purchase,
        type: 'Non-Consumable',
      });

      const result = await adapter.verifyPurchase({
        receiptData: 'signed.jws.token',
        productRef: 'lifetime_unlock',
      });

      expect(result).toMatchObject({
        provider: PaymentProvider.APPLE,
        providerSubscriptionId: 'orig-tx-lifetime',
        productRef: 'lifetime_unlock',
        status: 'active',
        autoRenewing: false,
        isTrial: false,
      });
      expect(result.currentPeriodStart).toEqual(new Date(purchase));
      expect(result.currentPeriodEnd).toBeNull();
    });

    it('throws PAY-002 when verification fails (forged/invalid receipt)', async () => {
      verifyAndDecodeTransaction.mockRejectedValue(
        new Error('verification failed'),
      );

      await expect(
        adapter.verifyPurchase({
          receiptData: 'forged.jws.token',
          productRef: 'premium_monthly',
        }),
      ).rejects.toMatchObject({ code: 'PAY-002' });
    });
  });

  describe('parseWebhook', () => {
    it('maps a verified DID_RENEW notification to a renewed event', async () => {
      verifyAndDecodeNotification.mockResolvedValue({
        notificationType: 'DID_RENEW',
        notificationUUID: 'uuid-1',
        data: { signedTransactionInfo: 'signed-tx' },
      });
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'orig-tx-1',
        productId: 'premium_monthly',
      });

      const event = await adapter.parseWebhook({
        body: JSON.stringify({ signedPayload: 'signed.notification.jws' }),
        headers: {},
      });

      expect(event).toMatchObject({
        provider: PaymentProvider.APPLE,
        eventType: 'renewed',
        providerSubscriptionId: 'orig-tx-1',
      });
      expect(event.eventId).toContain('uuid-1');
    });

    it('maps a REFUND notification to a refunded event', async () => {
      verifyAndDecodeNotification.mockResolvedValue({
        notificationType: 'REFUND',
        notificationUUID: 'uuid-2',
        data: { signedTransactionInfo: 'signed-tx' },
      });
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'orig-tx-1',
        productId: 'premium_monthly',
      });

      const event = await adapter.parseWebhook({
        body: JSON.stringify({ signedPayload: 'signed.notification.jws' }),
        headers: {},
      });

      expect(event.eventType).toBe('refunded');
      expect(event.refund).toBeDefined();
    });

    it('throws PAY-008 when the notification signature is invalid', async () => {
      verifyAndDecodeNotification.mockRejectedValue(new Error('bad signature'));

      await expect(
        adapter.parseWebhook({
          body: JSON.stringify({ signedPayload: 'forged' }),
          headers: {},
        }),
      ).rejects.toMatchObject({ code: 'PAY-008' });
    });

    it('throws PAY-008 when the body has no signedPayload', async () => {
      await expect(
        adapter.parseWebhook({ body: JSON.stringify({}), headers: {} }),
      ).rejects.toMatchObject({ code: 'PAY-008' });
      expect(verifyAndDecodeNotification).not.toHaveBeenCalled();
    });

    it('throws PAY-008 when the body is not valid JSON', async () => {
      await expect(
        adapter.parseWebhook({ body: 'not-json', headers: {} }),
      ).rejects.toMatchObject({ code: 'PAY-008' });
    });

    it.each([
      ['SUBSCRIBED', 'purchased'],
      ['DID_RENEW', 'renewed'],
      ['RENEWAL_EXTENDED', 'renewed'],
      ['EXPIRED', 'expired'],
      ['REFUND', 'refunded'],
      ['REVOKE', 'refunded'],
      ['DID_CHANGE_RENEWAL_STATUS', 'canceled'],
      ['DID_CHANGE_RENEWAL_PREF', 'price_changed'],
      ['GRACE_PERIOD_EXPIRED', 'grace_period'],
      ['DID_FAIL_TO_RENEW', 'grace_period'],
      ['PRICE_INCREASE', 'price_changed'],
      ['UNKNOWN_TYPE', 'unknown'],
    ])('maps notification %s → %s', async (notificationType, expected) => {
      verifyAndDecodeNotification.mockResolvedValue({
        notificationType,
        notificationUUID: 'uuid-x',
        data: { signedTransactionInfo: 'signed-tx' },
      });
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'orig-tx-1',
      });

      const event = await adapter.parseWebhook({
        body: JSON.stringify({ signedPayload: 'signed.jws' }),
        headers: {},
      });

      expect(event.eventType).toBe(expected);
    });

    it('handles a notification with no transaction info', async () => {
      verifyAndDecodeNotification.mockResolvedValue({
        notificationType: 'DID_RENEW',
        notificationUUID: 'uuid-z',
        data: {},
      });

      const event = await adapter.parseWebhook({
        body: JSON.stringify({ signedPayload: 'signed.jws' }),
        headers: {},
      });

      expect(event.providerSubscriptionId).toBe('');
      expect(verifyAndDecodeTransaction).not.toHaveBeenCalled();
    });
  });
});
