// @ts-nocheck
import { jest } from '@jest/globals';
import { createHash } from 'node:crypto';
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

import { PaymentEnvironment } from '@common/enums';
import type { AppConfig } from '@/config/app.config';
import { pinoLoggerStub } from '../../../../config/logger-stub';

/**
 * Apple adapter unit tests. The cryptographic verification is delegated to
 * Apple's official `SignedDataVerifier` (not re-tested here) — these specs mock
 * that verifier and cover OUR integration: normalized-shape mapping, event
 * mapping, and fail-closed error mapping when verification throws.
 *
 * The adapter never calls Apple's App Store Server API: `verifyStorePurchase`
 * builds its snapshot from the client-submitted transaction JWS alone, and
 * `parseWebhook` builds its snapshot from the signed transaction + renewal info
 * Apple already includes in the webhook payload.
 */

type TxPayload = Record<string, unknown>;
type NotificationPayload = Record<string, unknown>;

const verifyAndDecodeTransaction =
  jest.fn<(jws: string) => Promise<TxPayload>>();
const verifyAndDecodeNotification =
  jest.fn<(jws: string) => Promise<NotificationPayload>>();
const verifyAndDecodeRenewalInfo =
  jest.fn<(jws: string) => Promise<Record<string, unknown>>>();
const signedDataVerifierConstructor = jest.fn();
class MockVerificationException extends Error {
  constructor(readonly status: number) {
    super('verification rejected');
  }
}
const environmentMismatch = () => new MockVerificationException(4);

// Mock Apple's library so no real certificate chain / crypto runs.
jest.unstable_mockModule('@apple/app-store-server-library', () => ({
  SignedDataVerifier: class {
    constructor(...args: unknown[]) {
      signedDataVerifierConstructor(...args);
    }

    verifyAndDecodeTransaction = verifyAndDecodeTransaction;
    verifyAndDecodeNotification = verifyAndDecodeNotification;
    verifyAndDecodeRenewalInfo = verifyAndDecodeRenewalInfo;
  },
  Environment: {
    SANDBOX: 'Sandbox',
    PRODUCTION: 'Production',
    XCODE: 'Xcode',
    LOCAL_TESTING: 'LocalTesting',
  },
  VerificationException: MockVerificationException,
  VerificationStatus: { INVALID_ENVIRONMENT: 4 },
  Status: {
    ACTIVE: 1,
    EXPIRED: 2,
    BILLING_RETRY: 3,
    BILLING_GRACE_PERIOD: 4,
    REVOKED: 5,
  },
  AutoRenewStatus: { OFF: 0, ON: 1 },
  OfferDiscountType: { FREE_TRIAL: 'FREE_TRIAL' },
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

  describe('loadRootCertificates', () => {
    let directory: string;

    class CertificateAdapter extends AppleAdapter {
      readCertificates(path: string): Buffer[] {
        return this.loadRootCertificates(path);
      }
    }

    beforeEach(() => {
      directory = mkdtempSync(join(tmpdir(), 'apple-root-loader-'));
    });

    afterEach(() => {
      rmSync(directory, { recursive: true, force: true });
    });

    function publishCertificate(contents = Buffer.from('new Apple root')) {
      const sha256 = createHash('sha256').update(contents).digest('hex');
      const file = `${sha256}.cer`;
      writeFileSync(join(directory, file), contents);
      writeFileSync(
        join(directory, 'roots.json'),
        JSON.stringify({ certificates: [{ file, sha256 }] }),
      );
      return { contents, file };
    }

    it('loads newly published roots from the manifest and ignores unselected files', () => {
      const { contents } = publishCertificate();
      writeFileSync(join(directory, 'unselected.cer'), 'expired legacy root');
      const reader = new CertificateAdapter(pinoLoggerStub(), config);

      expect(
        reader.readCertificates(directory).map((root) => root.toString()),
      ).toEqual([contents.toString()]);
    });

    it('rejects certificate bytes that differ from the manifest fingerprint', () => {
      const { file } = publishCertificate();
      writeFileSync(join(directory, file), 'corrupted root');
      const reader = new CertificateAdapter(pinoLoggerStub(), config);

      expect(() => reader.readCertificates(directory)).toThrow(/fingerprint/i);
    });

    it.each([
      { file: '../outside.cer', sha256: 'a'.repeat(64) },
      { file: 'root.cer', sha256: 'invalid' },
    ])('rejects a noncanonical manifest entry %j', (entry) => {
      writeFileSync(
        join(directory, 'roots.json'),
        JSON.stringify({ certificates: [entry] }),
      );
      const reader = new CertificateAdapter(pinoLoggerStub(), config);

      expect(() => reader.readCertificates(directory)).toThrow(/fingerprint/i);
    });

    it('rejects an empty published root set', () => {
      writeFileSync(
        join(directory, 'roots.json'),
        JSON.stringify({ certificates: [] }),
      );
      const reader = new CertificateAdapter(pinoLoggerStub(), config);

      expect(() => reader.readCertificates(directory)).toThrow(/empty/i);
    });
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

    it('uses the configured bundle identifier and Store environment for verification', async () => {
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'o',
        productId: 'p',
        purchaseDate: Date.now(),
        expiresDate: Date.now() + 1000,
      });

      await adapter.verifyPurchase({ receiptData: 'a', productRef: 'p' });

      expect(signedDataVerifierConstructor).toHaveBeenCalledWith(
        [],
        true,
        'Sandbox',
        config.apple.bundleId,
      );
    });

    it('passes the configured Apple app identifier for production verification', async () => {
      const productionConfig = {
        ...config,
        apple: { ...config.apple, appAppleId: 123456789 },
        payment: {
          ...config.payment,
          environment: PaymentEnvironment.PRODUCTION,
        },
      };
      const a = new AppleAdapter(pinoLoggerStub(), productionConfig);
      jest
        .spyOn(
          a as unknown as { loadRootCertificates: () => Buffer[] },
          'loadRootCertificates',
        )
        .mockReturnValue([]);
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'orig-tx-production',
        productId: 'premium_monthly',
        purchaseDate: Date.now(),
        expiresDate: Date.now() + 1000,
      });

      await a.verifyPurchase({
        receiptData: 'signed.jws',
        productRef: 'premium_monthly',
      });

      expect(signedDataVerifierConstructor).toHaveBeenCalledWith(
        [],
        true,
        'Production',
        productionConfig.apple.bundleId,
        123456789,
      );
    });

    it('fails closed when production verification has no Apple app identifier', async () => {
      const productionConfig = {
        ...config,
        apple: { ...config.apple, appAppleId: undefined },
        payment: {
          ...config.payment,
          environment: PaymentEnvironment.PRODUCTION,
        },
      };
      const a = new AppleAdapter(pinoLoggerStub(), productionConfig);
      jest
        .spyOn(
          a as unknown as { loadRootCertificates: () => Buffer[] },
          'loadRootCertificates',
        )
        .mockReturnValue([]);

      await expect(
        a.verifyPurchase({
          receiptData: 'signed.jws',
          productRef: 'premium_monthly',
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 503 });
    });
  });

  describe('production Sandbox opt-in', () => {
    function productionAdapter() {
      const a = new AppleAdapter(pinoLoggerStub(), {
        ...config,
        apple: { ...config.apple, appAppleId: 123, allowSandboxInProd: true },
        payment: {
          ...config.payment,
          environment: PaymentEnvironment.PRODUCTION,
        },
      });
      jest.spyOn(a as any, 'loadRootCertificates').mockReturnValue([]);
      return a;
    }

    it.each([1, 3, 6])(
      'does not fall back on signature, bundle or certificate failure (%s)',
      async (status) => {
        const a = productionAdapter();
        verifyAndDecodeTransaction.mockRejectedValue(
          new MockVerificationException(status),
        );
        await expect(a.verifyStorePurchase(input)).rejects.toMatchObject({
          code: 'PAY-001',
        });
        expect(verifyAndDecodeTransaction).toHaveBeenCalledTimes(1);
      },
    );

    it('rejects an invalid Sandbox proof after the environment-only fallback', async () => {
      const a = productionAdapter();
      verifyAndDecodeTransaction.mockRejectedValueOnce(environmentMismatch());
      verifyAndDecodeTransaction.mockRejectedValue(
        new MockVerificationException(1),
      );
      await expect(a.verifyStorePurchase(input)).rejects.toMatchObject({
        code: 'PAY-001',
      });
      expect(verifyAndDecodeTransaction).toHaveBeenCalledTimes(2);
    });

    it('keeps production proofs on the production verifier and caches each environment', async () => {
      const a = productionAdapter();
      const tx = {
        originalTransactionId: 'original',
        transactionId: 'transaction',
        productId: 'com.geniport.astara.monthly',
        purchaseDate: Date.now(),
        signedDate: Date.now(),
        expiresDate: Date.now() + 60000,
      };
      verifyAndDecodeTransaction.mockResolvedValue(tx);
      await a.verifyStorePurchase(input);
      expect(signedDataVerifierConstructor).toHaveBeenCalledTimes(1);
      verifyAndDecodeTransaction.mockRejectedValueOnce(environmentMismatch());
      await a.verifyStorePurchase(input);
      verifyAndDecodeTransaction.mockRejectedValueOnce(environmentMismatch());
      await a.verifyStorePurchase(input);
      expect(
        signedDataVerifierConstructor.mock.calls.map((args) => args[2]),
      ).toEqual(['Production', 'Sandbox']);
    });

    it('still rejects a verified Sandbox transaction with an unapproved SKU', async () => {
      const a = productionAdapter();
      verifyAndDecodeTransaction.mockRejectedValueOnce(environmentMismatch());
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'original',
        productId: 'other.sku',
      });
      await expect(a.verifyStorePurchase(input)).rejects.toMatchObject({
        code: 'PAY-001',
      });
    });

    it('uses the verified Sandbox notification environment for its nested signed data', async () => {
      const a = productionAdapter();
      verifyAndDecodeNotification.mockResolvedValue({
        notificationType: 'DID_RENEW',
        notificationUUID: 'notification',
        data: { environment: 'Sandbox', signedTransactionInfo: 'nested.jws' },
      });
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'original',
      });
      await expect(
        a.parseWebhook({
          body: JSON.stringify({ signedPayload: 'outer.jws' }),
        } as any),
      ).resolves.toMatchObject({ eventId: 'notification' });
      expect(
        signedDataVerifierConstructor.mock.calls.map((args) => args[2]),
      ).toEqual(['Production', 'Sandbox']);
      expect(verifyAndDecodeNotification).toHaveBeenCalledTimes(1);
      expect(verifyAndDecodeTransaction).toHaveBeenCalledWith('nested.jws');
    });

    const input = {
      receiptData: 'sandbox.jws',
      productRef: 'com.geniport.astara.monthly',
    };

    it.each([false, true])(
      'accepts Sandbox only with opt-in=%s',
      async (allowSandboxInProd) => {
        const a = new AppleAdapter(pinoLoggerStub(), {
          ...config,
          apple: { ...config.apple, appAppleId: 123, allowSandboxInProd },
          payment: {
            ...config.payment,
            environment: PaymentEnvironment.PRODUCTION,
          },
        });
        jest.spyOn(a as any, 'loadRootCertificates').mockReturnValue([]);
        const invalidEnvironment = environmentMismatch();
        Object.assign(invalidEnvironment, { status: 4 });
        verifyAndDecodeTransaction.mockRejectedValueOnce(invalidEnvironment);
        verifyAndDecodeTransaction.mockResolvedValue({
          originalTransactionId: 'original',
          transactionId: 'transaction',
          productId: input.productRef,
          purchaseDate: Date.now(),
          signedDate: Date.now(),
          expiresDate: Date.now() + 60000,
        });
        if (allowSandboxInProd) {
          await expect(a.verifyStorePurchase(input)).resolves.toMatchObject({
            currentProductId: input.productRef,
          });
          expect(
            signedDataVerifierConstructor.mock.calls.map((args) => args[2]),
          ).toEqual(['Production', 'Sandbox']);
        } else {
          await expect(a.verifyStorePurchase(input)).rejects.toMatchObject({
            code: 'PAY-001',
          });
          expect(signedDataVerifierConstructor).toHaveBeenCalledTimes(1);
        }
      },
    );
  });

  describe('verifyPurchase', () => {
    it.each([
      ['FREE_TRIAL', true],
      ['PAY_AS_YOU_GO', false],
      ['PAY_UP_FRONT', false],
      [undefined, false],
    ])(
      'uses the verified discount payment mode %s for trial detection',
      async (offerDiscountType, expected) => {
        verifyAndDecodeTransaction.mockResolvedValue({
          originalTransactionId: 'original',
          transactionId: 'transaction',
          productId: 'com.geniport.astara.monthly',
          purchaseDate: Date.now(),
          signedDate: Date.now(),
          expiresDate: Date.now() + 60000,
          offerType: 1,
          offerDiscountType,
        });
        const input = {
          receiptData: 'signed.jws',
          productRef: 'com.geniport.astara.monthly',
        };
        expect((await adapter.verifyStorePurchase(input)).isTrial).toBe(
          expected,
        );
        expect((await adapter.verifyPurchase(input)).isTrial).toBe(expected);
      },
    );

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

    it('marks a free introductory-offer transaction as a trial', async () => {
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'orig-tx-2',
        productId: 'premium_monthly',
        purchaseDate: Date.UTC(2026, 0, 1),
        expiresDate: Date.UTC(2026, 1, 1),
        environment: 'Sandbox',
        offerType: 1, // INTRODUCTORY_OFFER
        offerDiscountType: 'FREE_TRIAL',
      });

      const result = await adapter.verifyPurchase({
        receiptData: 'signed.jws.token',
        productRef: 'premium_monthly',
      });

      expect(result.isTrial).toBe(true);
    });

    it('does not elevate a retired product through legacy receipt normalization', async () => {
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'orig-tx-retired',
        productId: 'retired_product',
        purchaseDate: Date.now() - 24 * 60 * 60 * 1000,
        expiresDate: Date.now() - 1,
      });

      const result = await adapter.verifyPurchase({
        receiptData: 'signed.jws.token',
        productRef: 'retired_product',
      });

      expect(result.status).toBe('expired');
      expect(result.currentPeriodEnd).toBeInstanceOf(Date);
    });

    it('throws PAY-001 when verification fails (forged/invalid receipt)', async () => {
      verifyAndDecodeTransaction.mockRejectedValue(
        new Error('verification failed'),
      );

      await expect(
        adapter.verifyPurchase({
          receiptData: 'forged.jws.token',
          productRef: 'premium_monthly',
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 400 });
    });
  });

  describe('verifyStorePurchase', () => {
    it.each([
      ['Production', 'production'],
      ['Sandbox', 'sandbox'],
      ['Xcode', 'sandbox'],
      ['LocalTesting', 'sandbox'],
      [undefined, undefined],
      ['Other', undefined],
    ])(
      'classifies only the verified transaction environment (%s)',
      async (environment, expected) => {
        const now = Date.now();
        verifyAndDecodeTransaction.mockResolvedValue({
          originalTransactionId: 'orig-tx-1',
          transactionId: 'direct-tx-1',
          productId: 'com.geniport.astara.monthly',
          purchaseDate: now - 1000,
          signedDate: now,
          expiresDate: now + 86400000,
          environment,
        });
        const result = await adapter.verifyStorePurchase({
          receiptData: 'verified-jws',
          productRef: 'com.geniport.astara.monthly',
        });
        expect(result.verifiedPurchaseEnvironment).toBe(expected);
      },
    );

    it('maps a verified transaction to a VerifiedStoreSubscription without calling any Server API', async () => {
      const now = Date.now();
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'orig-tx-1',
        transactionId: 'direct-tx-1',
        productId: 'com.geniport.astara.monthly',
        purchaseDate: now - 1000,
        signedDate: now,
        expiresDate: now + 30 * 24 * 60 * 60 * 1000,
      });

      const result = await adapter.verifyStorePurchase({
        receiptData: 'direct-transaction-jws',
        productRef: 'com.geniport.astara.monthly',
      });

      expect(result).toMatchObject({
        provider: 'apple',
        providerLineageKey: 'orig-tx-1',
        currentProductId: 'com.geniport.astara.monthly',
        billingPeriod: 'monthly',
        status: 'active',
        isEntitling: true,
        autoRenewing: true,
        pendingProductId: null,
        pendingEffectiveAt: null,
      });
      expect(result.storeSnapshotHash).toHaveLength(64);
    });

    it('records a FAMILY_SHARED ownership type on the snapshot (C5)', async () => {
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'orig-tx-1',
        transactionId: 'direct-tx-1',
        productId: 'com.geniport.astara.monthly',
        purchaseDate: Date.UTC(2026, 8, 12),
        signedDate: Date.UTC(2026, 8, 12),
        expiresDate: Date.UTC(2026, 9, 12),
        inAppOwnershipType: 'FAMILY_SHARED',
      });

      const result = await adapter.verifyStorePurchase({
        receiptData: 'direct-transaction-jws',
        productRef: 'com.geniport.astara.monthly',
      });

      expect(result.inAppOwnershipType).toBe('FAMILY_SHARED');
    });

    it('records a PURCHASED ownership type on the snapshot', async () => {
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'orig-tx-1',
        transactionId: 'direct-tx-1',
        productId: 'com.geniport.astara.monthly',
        purchaseDate: Date.UTC(2026, 8, 12),
        signedDate: Date.UTC(2026, 8, 12),
        expiresDate: Date.UTC(2026, 9, 12),
        inAppOwnershipType: 'PURCHASED',
      });

      const result = await adapter.verifyStorePurchase({
        receiptData: 'direct-transaction-jws',
        productRef: 'com.geniport.astara.monthly',
      });

      expect(result.inAppOwnershipType).toBe('PURCHASED');
    });

    it('does not change the replay-idempotency hash when ownership type differs (C5)', async () => {
      const baseTransaction = {
        originalTransactionId: 'orig-tx-1',
        transactionId: 'direct-tx-1',
        productId: 'com.geniport.astara.monthly',
        purchaseDate: Date.UTC(2026, 8, 12),
        signedDate: Date.UTC(2026, 8, 12),
        expiresDate: Date.UTC(2026, 9, 12),
      };

      verifyAndDecodeTransaction.mockResolvedValue({
        ...baseTransaction,
        inAppOwnershipType: 'PURCHASED',
      });
      const purchased = await adapter.verifyStorePurchase({
        receiptData: 'direct-transaction-jws',
        productRef: 'com.geniport.astara.monthly',
      });

      verifyAndDecodeTransaction.mockResolvedValue({
        ...baseTransaction,
        inAppOwnershipType: 'FAMILY_SHARED',
      });
      const familyShared = await adapter.verifyStorePurchase({
        receiptData: 'direct-transaction-jws',
        productRef: 'com.geniport.astara.monthly',
      });

      expect(familyShared.storeSnapshotHash).toBe(purchased.storeSnapshotHash);
    });

    it('reports expired for a transaction past its expiry date', async () => {
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'orig-tx-1',
        transactionId: 'direct-tx-1',
        productId: 'com.geniport.astara.monthly',
        purchaseDate: Date.UTC(2026, 7, 1),
        signedDate: Date.UTC(2026, 7, 1),
        expiresDate: Date.UTC(2026, 7, 2), // long past
      });

      const result = await adapter.verifyStorePurchase({
        receiptData: 'direct-transaction-jws',
        productRef: 'com.geniport.astara.monthly',
      });

      expect(result.status).toBe('expired');
      expect(result.isEntitling).toBe(false);
    });

    it('reports revoked when the transaction carries a revocation date', async () => {
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'orig-tx-1',
        transactionId: 'direct-tx-1',
        productId: 'com.geniport.astara.monthly',
        purchaseDate: Date.UTC(2026, 8, 1),
        signedDate: Date.UTC(2026, 8, 1),
        expiresDate: Date.UTC(2027, 8, 1),
        revocationDate: Date.UTC(2026, 8, 5),
        revocationReason: 1,
      });

      const result = await adapter.verifyStorePurchase({
        receiptData: 'direct-transaction-jws',
        productRef: 'com.geniport.astara.monthly',
      });

      expect(result.status).toBe('revoked');
      expect(result.isEntitling).toBe(false);
      expect(result.revokedAt).toEqual(new Date(Date.UTC(2026, 8, 5)));
    });

    it('rejects a client SKU that differs from the Apple-confirmed product', async () => {
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'orig-tx-1',
        transactionId: 'direct-tx-1',
        productId: 'com.geniport.astara.monthly',
        purchaseDate: Date.UTC(2026, 8, 12),
        expiresDate: Date.UTC(2026, 9, 12),
      });

      await expect(
        adapter.verifyStorePurchase({
          receiptData: 'direct-transaction-jws',
          productRef: 'com.geniport.astara.annual',
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 400 });
    });

    it('rejects a transaction missing its originalTransactionId', async () => {
      verifyAndDecodeTransaction.mockResolvedValue({
        productId: 'com.geniport.astara.monthly',
        purchaseDate: Date.UTC(2026, 8, 12),
        expiresDate: Date.UTC(2026, 9, 12),
      });

      await expect(
        adapter.verifyStorePurchase({
          receiptData: 'direct-transaction-jws',
          productRef: 'com.geniport.astara.monthly',
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 400 });
    });

    it('throws PAY-001 when verification fails (forged/invalid receipt)', async () => {
      verifyAndDecodeTransaction.mockRejectedValue(
        new Error('verification failed'),
      );

      await expect(
        adapter.verifyStorePurchase({
          receiptData: 'forged.jws.token',
          productRef: 'com.geniport.astara.monthly',
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 400 });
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
      expect(event.eventId).toBe('uuid-1');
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

    it('rejects an invalid notification signature with 401 before trusting its payload', async () => {
      verifyAndDecodeNotification.mockRejectedValue(new Error('bad signature'));

      await expect(
        adapter.parseWebhook({
          body: JSON.stringify({ signedPayload: 'forged' }),
          headers: {},
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 401 });
    });

    it('throws PAY-001 when the body has no signedPayload', async () => {
      await expect(
        adapter.parseWebhook({ body: JSON.stringify({}), headers: {} }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 400 });
      expect(verifyAndDecodeNotification).not.toHaveBeenCalled();
    });

    it('throws PAY-001 when the body is not valid JSON', async () => {
      await expect(
        adapter.parseWebhook({ body: 'not-json', headers: {} }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 400 });
    });

    it('rejects a verified notification without Apple notificationUUID', async () => {
      verifyAndDecodeNotification.mockResolvedValue({
        notificationType: 'DID_RENEW',
        data: { signedTransactionInfo: 'signed-tx' },
      });
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'orig-tx-1',
      });

      await expect(
        adapter.parseWebhook({
          body: JSON.stringify({ signedPayload: 'signed.jws' }),
          headers: {},
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 400 });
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

    it('records the FAMILY_SHARED ownership type on the webhook verifiedSnapshot (C5)', async () => {
      const now = Date.UTC(2026, 8, 12);
      verifyAndDecodeNotification.mockResolvedValue({
        notificationType: 'SUBSCRIBED',
        notificationUUID: 'uuid-family-shared',
        signedDate: now,
        data: {
          signedTransactionInfo: 'signed-tx',
          signedRenewalInfo: 'signed-renewal',
          status: 1, // Status.ACTIVE
        },
      });
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'orig-tx-1',
        transactionId: 'server-tx-1',
        productId: 'com.geniport.astara.monthly',
        purchaseDate: now - 1000,
        signedDate: now,
        expiresDate: now + 30 * 24 * 60 * 60 * 1000,
        inAppOwnershipType: 'FAMILY_SHARED',
      });
      verifyAndDecodeRenewalInfo.mockResolvedValue({
        autoRenewStatus: 1,
        signedDate: now,
      });

      const event = await adapter.parseWebhook({
        body: JSON.stringify({ signedPayload: 'signed.jws' }),
        headers: {},
      });

      expect(event.verifiedSnapshot.inAppOwnershipType).toBe('FAMILY_SHARED');
    });

    it('builds a verifiedSnapshot from the transaction + renewal info Apple already sent', async () => {
      const now = Date.UTC(2026, 8, 12);
      verifyAndDecodeNotification.mockResolvedValue({
        notificationType: 'DID_RENEW',
        notificationUUID: 'uuid-renewal',
        signedDate: now,
        data: {
          signedTransactionInfo: 'signed-tx',
          signedRenewalInfo: 'signed-renewal',
          status: 1, // Status.ACTIVE
        },
      });
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'orig-tx-1',
        transactionId: 'server-tx-1',
        productId: 'com.geniport.astara.monthly',
        purchaseDate: now - 1000,
        signedDate: now,
        expiresDate: now + 30 * 24 * 60 * 60 * 1000,
      });
      verifyAndDecodeRenewalInfo.mockResolvedValue({
        autoRenewStatus: 1,
        autoRenewProductId: 'com.geniport.astara.annual',
        signedDate: now,
      });

      const event = await adapter.parseWebhook({
        body: JSON.stringify({ signedPayload: 'signed.jws' }),
        headers: {},
      });

      expect(verifyAndDecodeRenewalInfo).toHaveBeenCalledWith('signed-renewal');
      expect(event.verifiedSnapshot).toMatchObject({
        provider: 'apple',
        providerLineageKey: 'orig-tx-1',
        currentProductId: 'com.geniport.astara.monthly',
        status: 'active',
        isEntitling: true,
        autoRenewing: true,
        pendingProductId: 'com.geniport.astara.annual',
      });
    });

    it('omits verifiedSnapshot when the notification carries no renewal info', async () => {
      verifyAndDecodeNotification.mockResolvedValue({
        notificationType: 'DID_RENEW',
        notificationUUID: 'uuid-no-renewal',
        data: { signedTransactionInfo: 'signed-tx' },
      });
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'orig-tx-1',
        productId: 'com.geniport.astara.monthly',
      });

      const event = await adapter.parseWebhook({
        body: JSON.stringify({ signedPayload: 'signed.jws' }),
        headers: {},
      });

      expect(event.verifiedSnapshot).toBeUndefined();
      expect(verifyAndDecodeRenewalInfo).not.toHaveBeenCalled();
    });

    it('rejects a notification whose renewal info signature fails verification', async () => {
      verifyAndDecodeNotification.mockResolvedValue({
        notificationType: 'DID_RENEW',
        notificationUUID: 'uuid-bad-renewal',
        data: {
          signedTransactionInfo: 'signed-tx',
          signedRenewalInfo: 'forged-renewal',
        },
      });
      verifyAndDecodeTransaction.mockResolvedValue({
        originalTransactionId: 'orig-tx-1',
        productId: 'com.geniport.astara.monthly',
      });
      verifyAndDecodeRenewalInfo.mockRejectedValue(new Error('bad signature'));

      await expect(
        adapter.parseWebhook({
          body: JSON.stringify({ signedPayload: 'signed.jws' }),
          headers: {},
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 401 });
    });
  });
});
