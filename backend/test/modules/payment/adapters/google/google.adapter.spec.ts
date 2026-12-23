// @ts-nocheck
import { jest } from '@jest/globals';
import { createHmac } from 'crypto';

import { PaymentEnvironment } from '@common/enums';
import type { AppConfig } from '@/config/app.config';
import { pinoLoggerStub } from '../../../../config/logger-stub';

/**
 * Google adapter unit tests. Real verification calls the AndroidPublisher API
 * (purchases.subscriptionsv2.get) with a service-account credential and the
 * Pub/Sub RTDN OIDC token is verified — both are mocked here. These specs cover
 * OUR integration: normalized-shape mapping, event mapping, and fail-closed
 * error mapping.
 */

type SubscriptionGetResponse = { data: Record<string, unknown> };

const subscriptionsV2Get =
  jest.fn<
    (params: {
      packageName: string;
      token: string;
    }) => Promise<SubscriptionGetResponse>
  >();
const verifyIdToken = jest.fn<(opts: unknown) => Promise<unknown>>();

// Mock the Google SDKs so no real network / credential parsing runs.
jest.unstable_mockModule('googleapis', () => ({
  google: {
    androidpublisher: () => ({
      purchases: { subscriptionsv2: { get: subscriptionsV2Get } },
    }),
    auth: {
      GoogleAuth: class {
        getClient = jest.fn(async () => ({}));
      },
    },
  },
}));
jest.unstable_mockModule('google-auth-library', () => ({
  OAuth2Client: class {
    verifyIdToken = verifyIdToken;
  },
}));

// Dynamic import is required so the unstable_mockModule calls above are applied
// before GoogleAdapter loads the Google SDKs.
const googleModule: typeof import('@/modules/payment/adapters/google/google.adapter') =
  await import('@/modules/payment/adapters/google/google.adapter');
const { GoogleAdapter } = googleModule;

const enumsModule: typeof import('@/modules/payment/enums') =
  await import('@/modules/payment/enums');
const { PaymentProvider } = enumsModule;

const RTDN_AUDIENCE = 'https://example.com/api/v1/payments/webhooks/google';
const RTDN_SA_EMAIL = 'rtdn-push@harness.iam.gserviceaccount.com';

const config = {
  encryption: { key: 'google-lineage-hmac-test-key' },
  google: {
    clientId: 'g.client',
    packageName: 'com.example.harness',
    // `client_email` here is what the RTDN OIDC `email` claim is verified against.
    serviceAccountJsonBase64: Buffer.from(
      JSON.stringify({ client_email: RTDN_SA_EMAIL, private_key: 'KEY' }),
    ).toString('base64'),
    rtdnOidcAudience: RTDN_AUDIENCE,
  },
  payment: { environment: PaymentEnvironment.SANDBOX, gracePeriodDays: 16 },
} as unknown as AppConfig;

// A fully valid RTDN OIDC payload (correct audience, Google issuer, SA email).
const validRtdnPayload = () => ({
  sub: 'g',
  aud: RTDN_AUDIENCE,
  iss: 'accounts.google.com',
  email: RTDN_SA_EMAIL,
  email_verified: true,
});

describe('GoogleAdapter', () => {
  let adapter: InstanceType<typeof GoogleAdapter>;

  beforeEach(() => {
    jest.clearAllMocks();
    adapter = new GoogleAdapter(pinoLoggerStub(), config);
  });

  it('exposes the google provider', () => {
    expect(adapter.provider).toBe(PaymentProvider.GOOGLE);
  });

  it('throws PAY-007 when the service account is not configured', async () => {
    const noCreds = {
      ...config,
      google: { ...config.google, serviceAccountJsonBase64: undefined },
    } as unknown as AppConfig;
    const a = new GoogleAdapter(pinoLoggerStub(), noCreds);

    await expect(
      a.verifyPurchase({ receiptData: 'tok', productRef: 'premium_monthly' }),
    ).rejects.toMatchObject({ code: 'PAY-007' });
  });

  describe('verifyPurchase', () => {
    it('maps an active AndroidPublisher subscription to a NormalizedSubscription', async () => {
      const start = new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString();
      const expiry = new Date(
        Date.now() + 30 * 24 * 60 * 60 * 1000,
      ).toISOString();
      subscriptionsV2Get.mockResolvedValue({
        data: {
          subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE',
          startTime: start,
          latestOrderId: 'order-1',
          lineItems: [
            {
              productId: 'premium_monthly',
              expiryTime: expiry,
              autoRenewingPlan: { autoRenewEnabled: true },
            },
          ],
        },
      });

      const result = await adapter.verifyPurchase({
        receiptData: 'purchase-token-xyz',
        productRef: 'premium_monthly',
      });

      expect(subscriptionsV2Get).toHaveBeenCalledWith({
        packageName: 'com.example.harness',
        token: 'purchase-token-xyz',
      });
      expect(result).toMatchObject({
        provider: PaymentProvider.GOOGLE,
        providerSubscriptionId: 'order-1',
        productRef: 'premium_monthly',
        status: 'active',
        autoRenewing: true,
      });
      expect(result.currentPeriodEnd).toEqual(new Date(expiry));
    });

    it('throws PAY-001 when the AndroidPublisher lookup fails', async () => {
      subscriptionsV2Get.mockRejectedValue(new Error('404 not found'));

      await expect(
        adapter.verifyPurchase({
          receiptData: 'forged-token',
          productRef: 'premium_monthly',
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 400 });
    });

    it('does not log the Google purchase token when the Store lookup fails', async () => {
      const logger = pinoLoggerStub();
      const a = new GoogleAdapter(logger, config);
      const purchaseToken = 'sensitive-google-purchase-token';
      subscriptionsV2Get.mockRejectedValue(
        Object.assign(new Error(`request failed for ${purchaseToken}`), {
          response: { status: 503 },
        }),
      );

      await expect(
        a.refetchStoreSubscription(purchaseToken),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 503 });

      expect(logger.warn).toHaveBeenCalled();
      expect(logger.warn.mock.calls.flat().join(' ')).not.toContain(
        purchaseToken,
      );
    });
  });

  describe('verifyStorePurchase', () => {
    it.each([
      [{}, 'sandbox'],
      [undefined, 'production'],
      [null, undefined],
    ])(
      'classifies testPurchase from the verified Google response',
      async (testPurchase, expected) => {
        subscriptionsV2Get.mockResolvedValue({
          data: {
            subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE',
            startTime: '2026-09-01T00:00:00Z',
            latestOrderId: 'GPA.verified-order',
            testPurchase,
            lineItems: [
              {
                productId: 'com.geniport.astara.monthly',
                expiryTime: '2027-09-01T00:00:00Z',
                autoRenewingPlan: { autoRenewEnabled: true },
              },
            ],
          },
        });
        const result = await adapter.verifyStorePurchase({
          receiptData: 'verified-token',
          productRef: 'com.geniport.astara.monthly',
        });
        expect(result.verifiedPurchaseEnvironment).toBe(expected);
      },
    );

    it('maps the shared Android product and annual base plan to the canonical annual SKU', async () => {
      subscriptionsV2Get.mockResolvedValue({
        data: {
          subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE',
          startTime: '2026-09-01T00:00:00.000Z',
          latestOrderId: 'GPA.1234-5678',
          lineItems: [
            {
              productId: 'com.geniport.astara.pro.subscription',
              offerDetails: { basePlanId: 'astara-pro-annual' },
              expiryTime: '2027-09-01T00:00:00.000Z',
              latestSuccessfulOrderId: 'GPA.1234-5678',
            },
          ],
        },
      });

      const result = await adapter.verifyStorePurchase({
        receiptData: 'current-verified-token',
      });
      expect(result).toMatchObject({
        currentProductId: 'com.geniport.astara.annual',
        billingPeriod: 'yearly',
      });
    });

    it('rejects a mismatched or unknown Android base plan', async () => {
      subscriptionsV2Get.mockResolvedValue({
        data: {
          subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE',
          startTime: '2026-09-01T00:00:00.000Z',
          latestOrderId: 'GPA.1234-5678',
          lineItems: [
            {
              productId: 'com.geniport.astara.pro.subscription',
              offerDetails: { basePlanId: 'unknown-plan' },
              expiryTime: '2027-09-01T00:00:00.000Z',
            },
          ],
        },
      });
      await expect(
        adapter.verifyStorePurchase({
          receiptData: 'current-verified-token',
          productRef: 'com.geniport.astara.annual',
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 400 });
    });

    it('does not trust a claimed monthly plan over a verified annual base plan', async () => {
      subscriptionsV2Get.mockResolvedValue({
        data: {
          subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE',
          startTime: '2026-09-01T00:00:00.000Z',
          latestOrderId: 'GPA.1234-5678',
          lineItems: [
            {
              productId: 'com.geniport.astara.pro.subscription',
              offerDetails: { basePlanId: 'astara-pro-annual' },
              expiryTime: '2027-09-01T00:00:00.000Z',
            },
          ],
        },
      });
      const result = await adapter.verifyStorePurchase({
        receiptData: 'current-verified-token',
        productRef: 'com.geniport.astara.monthly',
      });
      expect(result).toMatchObject({
        currentProductId: 'com.geniport.astara.annual',
        billingPeriod: 'yearly',
      });
    });

    it('refetches a monthly base plan and drops an ambiguous shared-product deferred change', async () => {
      subscriptionsV2Get.mockResolvedValue({
        data: {
          subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE',
          startTime: '2026-09-01T00:00:00.000Z',
          latestOrderId: 'GPA.1234-5678',
          lineItems: [
            {
              productId: 'com.geniport.astara.pro.subscription',
              offerDetails: { basePlanId: 'astara-pro-monthly' },
              deferredItemReplacement: {
                productId: 'com.geniport.astara.pro.subscription',
              },
              expiryTime: '2026-10-01T00:00:00.000Z',
            },
          ],
        },
      });
      const result = await adapter.refetchStoreSubscription('rtdn-token');
      expect(result).toMatchObject({
        currentProductId: 'com.geniport.astara.monthly',
        billingPeriod: 'monthly',
        pendingProductId: null,
        pendingEffectiveAt: null,
      });
    });

    it('rejects a shared Android purchase with no verified base plan', async () => {
      subscriptionsV2Get.mockResolvedValue({
        data: {
          subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE',
          startTime: '2026-09-01T00:00:00.000Z',
          latestOrderId: 'GPA.1234-5678',
          lineItems: [
            {
              productId: 'com.geniport.astara.pro.subscription',
              expiryTime: '2026-10-01T00:00:00.000Z',
            },
          ],
        },
      });
      await expect(
        adapter.verifyStorePurchase({
          receiptData: 'current-verified-token',
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 400 });
    });

    it('throws PAY-001/503 when the configured Google package is missing', async () => {
      const noPackage = {
        ...config,
        google: { ...config.google, packageName: '' },
      };
      const a = new GoogleAdapter(pinoLoggerStub(), noPackage);

      await expect(
        a.verifyStorePurchase({
          receiptData: 'current-verified-token',
          productRef: 'com.geniport.astara.monthly',
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 503 });
    });

    it('maps a pending Google purchase to PAY-003/409', async () => {
      subscriptionsV2Get.mockResolvedValue({
        data: { subscriptionState: 'SUBSCRIPTION_STATE_PENDING' },
      });

      await expect(
        adapter.verifyStorePurchase({
          receiptData: 'current-verified-token',
          productRef: 'com.geniport.astara.monthly',
        }),
      ).rejects.toMatchObject({ code: 'PAY-003', status: 409 });
    });

    it('HMACs the canonical Google purchase-token lineage outside the snapshot', async () => {
      subscriptionsV2Get.mockResolvedValue({
        data: {
          subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE',
          startTime: '2026-09-01T00:00:00.000Z',
          latestOrderId: 'GPA.1234-5678',
          linkedPurchaseToken: 'older-verified-token',
          lineItems: [
            {
              productId: 'com.geniport.astara.annual',
              expiryTime: '2027-09-01T00:00:00.000Z',
              latestSuccessfulOrderId: 'GPA.1234-5678',
              autoRenewingPlan: { autoRenewEnabled: true },
            },
          ],
        },
      });

      const result = await adapter.verifyStorePurchase({
        receiptData: 'current-verified-token',
        productRef: 'com.geniport.astara.annual',
      });

      expect(subscriptionsV2Get).toHaveBeenCalledWith({
        packageName: 'com.example.harness',
        token: 'current-verified-token',
      });
      const expectedProviderLineageKey = createHmac(
        'sha256',
        config.encryption.key,
      )
        .update('older-verified-token')
        .digest('hex');
      expect(result).toMatchObject({
        provider: 'google',
        providerSubscriptionId: 'GPA.1234-5678',
        providerLineageKey: expectedProviderLineageKey,
        currentProductId: 'com.geniport.astara.annual',
        billingPeriod: 'yearly',
        status: 'active',
        isEntitling: true,
      });
      expect(result.googleTokenAliases).toEqual([
        { purchaseToken: 'current-verified-token', isCurrent: true },
        { purchaseToken: 'older-verified-token', isCurrent: false },
      ]);
      expect(result.storeSnapshotAt).toBeNull();
      expect(result.currentPeriodEnd).toEqual(
        new Date('2027-09-01T00:00:00.000Z'),
      );
      const { googleTokenAliases: _googleTokenAliases, ...snapshot } = result;
      expect(JSON.stringify(snapshot)).not.toContain('current-verified-token');
      expect(JSON.stringify(snapshot)).not.toContain('older-verified-token');
      expect(result).not.toHaveProperty('receiptData');
      expect(result).not.toHaveProperty('rawReceipt');
    });

    it('records a null ownership type — Google has no Family Sharing equivalent (C5)', async () => {
      subscriptionsV2Get.mockResolvedValue({
        data: {
          subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE',
          startTime: '2026-09-01T00:00:00.000Z',
          latestOrderId: 'GPA.1234-5678',
          lineItems: [
            {
              productId: 'com.geniport.astara.monthly',
              expiryTime: '2026-10-01T00:00:00.000Z',
              latestSuccessfulOrderId: 'GPA.1234-5678',
              autoRenewingPlan: { autoRenewEnabled: true },
            },
          ],
        },
      });

      const result = await adapter.verifyStorePurchase({
        receiptData: 'current-verified-token',
        productRef: 'com.geniport.astara.monthly',
      });

      expect(result.inAppOwnershipType).toBeNull();
    });

    it('rejects mismatched and unapproved Store product IDs', async () => {
      subscriptionsV2Get.mockResolvedValue({
        data: {
          subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE',
          startTime: '2026-09-01T00:00:00.000Z',
          latestOrderId: 'GPA.1234-5678',
          lineItems: [
            {
              productId: 'com.geniport.astara.monthly',
              expiryTime: '2026-10-01T00:00:00.000Z',
            },
          ],
        },
      });

      await expect(
        adapter.verifyStorePurchase({
          receiptData: 'current-verified-token',
          productRef: 'com.geniport.astara.annual',
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 400 });
    });

    it('refetches the current Store snapshot from an authenticated RTDN purchase token', async () => {
      subscriptionsV2Get.mockResolvedValue({
        data: {
          subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE',
          startTime: '2026-09-01T00:00:00.000Z',
          latestOrderId: 'GPA.1234-5678',
          linkedPurchaseToken: 'older-verified-token',
          lineItems: [
            {
              productId: 'com.geniport.astara.monthly',
              expiryTime: '2026-10-01T00:00:00.000Z',
              latestSuccessfulOrderId: 'GPA.1234-5678',
              autoRenewingPlan: { autoRenewEnabled: true },
            },
          ],
        },
      });

      const result = await adapter.refetchStoreSubscription('rtdn-token');

      expect(subscriptionsV2Get).toHaveBeenCalledWith({
        packageName: 'com.example.harness',
        token: 'rtdn-token',
      });
      expect(result).toMatchObject({
        provider: 'google',
        currentProductId: 'com.geniport.astara.monthly',
        googleTokenAliases: expect.arrayContaining([
          { purchaseToken: 'rtdn-token', isCurrent: true },
          { purchaseToken: 'older-verified-token', isCurrent: false },
        ]),
      });
    });
  });

  describe('parseWebhook', () => {
    const rtdnBody = (data: object, messageId = 'pubsub-message-1') =>
      JSON.stringify({
        message: {
          data: Buffer.from(JSON.stringify(data)).toString('base64'),
          messageId,
        },
      });

    it('verifies the OIDC token then maps a renewal RTDN to a renewed event', async () => {
      verifyIdToken.mockResolvedValue({ getPayload: () => validRtdnPayload() });

      const event = await adapter.parseWebhook({
        body: rtdnBody({
          subscriptionNotification: {
            notificationType: 2, // SUBSCRIPTION_RENEWED
            purchaseToken: 'tok-1',
            subscriptionId: 'premium_monthly',
          },
        }),
        headers: { authorization: 'Bearer signed.oidc.jwt' },
        url: RTDN_AUDIENCE,
      });

      expect(verifyIdToken).toHaveBeenCalledWith({
        idToken: 'signed.oidc.jwt',
        audience: RTDN_AUDIENCE,
      });
      expect(event).toMatchObject({
        provider: PaymentProvider.GOOGLE,
        eventId: 'pubsub-message-1',
        eventType: 'renewed',
        providerSubscriptionId: 'tok-1',
      });
    });

    it('uses the fixed configured OIDC audience instead of the incoming request URL', async () => {
      verifyIdToken.mockResolvedValue({ getPayload: () => validRtdnPayload() });

      await expect(
        adapter.parseWebhook({
          body: rtdnBody({
            subscriptionNotification: {
              notificationType: 2,
              purchaseToken: 'tok-1',
              subscriptionId: 'com.geniport.astara.monthly',
            },
          }),
          headers: { authorization: 'Bearer signed.oidc.jwt' },
          url: 'https://attacker.example.com/payments/webhooks/google',
        }),
      ).resolves.toMatchObject({ providerSubscriptionId: 'tok-1' });

      expect(verifyIdToken).toHaveBeenCalledWith({
        idToken: 'signed.oidc.jwt',
        audience: RTDN_AUDIENCE,
      });
    });

    it('throws PAY-001 when the OIDC token is invalid (forged webhook)', async () => {
      verifyIdToken.mockRejectedValue(new Error('invalid token'));

      await expect(
        adapter.parseWebhook({
          body: rtdnBody({
            subscriptionNotification: {
              notificationType: 2,
              purchaseToken: 'tok-1',
              subscriptionId: 'premium_monthly',
            },
          }),
          headers: { authorization: 'Bearer forged' },
          url: RTDN_AUDIENCE,
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 401 });
    });

    it('does not log the bearer token when OIDC verification fails', async () => {
      const logger = pinoLoggerStub();
      const a = new GoogleAdapter(logger, config);
      const bearerToken = 'sensitive-bearer-jwt';
      verifyIdToken.mockRejectedValue(new Error(`invalid ${bearerToken}`));

      await expect(
        a.parseWebhook({
          body: rtdnBody({
            subscriptionNotification: {
              notificationType: 2,
              purchaseToken: 'tok-1',
            },
          }),
          headers: { authorization: `Bearer ${bearerToken}` },
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 401 });

      expect(logger.warn.mock.calls.flat().join(' ')).not.toContain(
        bearerToken,
      );
    });

    it('throws PAY-001 when the Authorization header is missing', async () => {
      await expect(
        adapter.parseWebhook({
          body: rtdnBody({
            subscriptionNotification: {
              notificationType: 2,
              purchaseToken: 'tok-1',
              subscriptionId: 'premium_monthly',
            },
          }),
          headers: {},
          url: RTDN_AUDIENCE,
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 401 });
    });

    it('acknowledges a test notification (no subscriptionNotification) as a no-op', async () => {
      verifyIdToken.mockResolvedValue({ getPayload: () => validRtdnPayload() });

      const event = await adapter.parseWebhook({
        body: rtdnBody({ testNotification: { version: '1.0' } }),
        headers: { authorization: 'Bearer signed.oidc.jwt' },
        url: RTDN_AUDIENCE,
      });

      expect(event.providerSubscriptionId).toBe('');
      expect(event.eventId).toBe('pubsub-message-1');
    });

    it('rejects a subscription notification without a purchase token', async () => {
      verifyIdToken.mockResolvedValue({ getPayload: () => validRtdnPayload() });

      await expect(
        adapter.parseWebhook({
          body: rtdnBody({
            subscriptionNotification: {
              notificationType: 2,
              subscriptionId: 'com.geniport.astara.monthly',
            },
          }),
          headers: { authorization: 'Bearer signed.oidc.jwt' },
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 400 });
    });

    it('throws PAY-001 when the RTDN envelope cannot be decoded', async () => {
      verifyIdToken.mockResolvedValue({ getPayload: () => validRtdnPayload() });

      await expect(
        adapter.parseWebhook({
          body: 'not-json',
          headers: { authorization: 'Bearer signed.oidc.jwt' },
          url: RTDN_AUDIENCE,
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 400 });
    });

    it('rejects an authenticated RTDN without a Pub/Sub messageId', async () => {
      verifyIdToken.mockResolvedValue({ getPayload: () => validRtdnPayload() });

      await expect(
        adapter.parseWebhook({
          body: JSON.stringify({
            message: {
              data: Buffer.from(
                JSON.stringify({
                  subscriptionNotification: {
                    notificationType: 2,
                    purchaseToken: 'tok-1',
                  },
                }),
              ).toString('base64'),
            },
          }),
          headers: { authorization: 'Bearer signed.oidc.jwt' },
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 400 });
    });

    it.each([
      [1, 'renewed'], // SUBSCRIPTION_RECOVERED
      [3, 'canceled'],
      [4, 'purchased'],
      [5, 'grace_period'], // SUBSCRIPTION_ON_HOLD
      [6, 'grace_period'],
      [7, 'renewed'], // SUBSCRIPTION_RESTARTED
      [12, 'refunded'],
      [13, 'expired'],
      [20, 'price_changed'],
      [99, 'unknown'],
    ])('maps notificationType %s → %s', async (notificationType, expected) => {
      verifyIdToken.mockResolvedValue({ getPayload: () => validRtdnPayload() });

      const event = await adapter.parseWebhook({
        body: rtdnBody({
          subscriptionNotification: {
            notificationType,
            purchaseToken: 'tok-1',
            subscriptionId: 'premium_monthly',
          },
        }),
        headers: { authorization: 'Bearer signed.oidc.jwt' },
        url: RTDN_AUDIENCE,
      });

      expect(event.eventType).toBe(expected);
    });
  });

  describe('subscription state mapping', () => {
    const futureExpiry = () =>
      new Date(Date.now() + 30 * 24 * 60 * 60 * 1000).toISOString();
    const pastExpiry = () =>
      new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString();

    it.each([
      ['SUBSCRIPTION_STATE_IN_GRACE_PERIOD', futureExpiry(), 'past_due'],
      ['SUBSCRIPTION_STATE_ON_HOLD', futureExpiry(), 'past_due'],
      ['SUBSCRIPTION_STATE_CANCELED', futureExpiry(), 'canceled'],
      ['SUBSCRIPTION_STATE_CANCELED', pastExpiry(), 'expired'],
      ['SUBSCRIPTION_STATE_EXPIRED', pastExpiry(), 'expired'],
      ['UNKNOWN_STATE', futureExpiry(), 'active'],
      ['UNKNOWN_STATE', pastExpiry(), 'expired'],
    ])('state %s maps to %s', async (state, expiry, expected) => {
      subscriptionsV2Get.mockResolvedValue({
        data: {
          subscriptionState: state,
          startTime: new Date().toISOString(),
          latestOrderId: 'order-1',
          lineItems: [{ productId: 'premium_monthly', expiryTime: expiry }],
        },
      });

      const result = await adapter.verifyPurchase({
        receiptData: 'tok',
        productRef: 'premium_monthly',
      });

      expect(result.status).toBe(expected);
    });
  });

  describe('trial detection', () => {
    it.each([
      [{ freeTrial: {} }, true],
      [{ introductoryPrice: {} }, false],
      [{ basePrice: {} }, false],
      [undefined, false],
    ])(
      'uses the current offer phase %j instead of offer ID',
      async (offerPhase, expected) => {
        subscriptionsV2Get.mockResolvedValue({
          data: {
            subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE',
            startTime: new Date().toISOString(),
            latestOrderId: 'trial-order',
            lineItems: [
              {
                productId: 'com.geniport.astara.monthly',
                expiryTime: new Date(Date.now() + 60000).toISOString(),
                autoRenewingPlan: { autoRenewEnabled: true },
                offerDetails: { offerId: 'some-offer' },
                offerPhase,
              },
            ],
          },
        });
        expect(
          (
            await adapter.verifyStorePurchase({
              receiptData: 'token',
              productRef: 'com.geniport.astara.monthly',
            })
          ).isTrial,
        ).toBe(expected);
        expect(
          (
            await adapter.verifyPurchase({
              receiptData: 'token',
              productRef: 'com.geniport.astara.monthly',
            })
          ).isTrial,
        ).toBe(expected);
      },
    );

    it('marks a subscription in the free trial offer phase as trial', async () => {
      const expiry = new Date(
        Date.now() + 30 * 24 * 60 * 60 * 1000,
      ).toISOString();
      subscriptionsV2Get.mockResolvedValue({
        data: {
          subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE',
          startTime: new Date().toISOString(),
          latestOrderId: 'order-2',
          lineItems: [
            {
              productId: 'premium_monthly',
              expiryTime: expiry,
              autoRenewingPlan: { autoRenewEnabled: true },
              offerDetails: { offerId: 'free_trial' },
              offerPhase: { freeTrial: {} },
            },
          ],
        },
      });

      const result = await adapter.verifyPurchase({
        receiptData: 'tok',
        productRef: 'premium_monthly',
      });

      expect(result.isTrial).toBe(true);
    });

    it('marks a subscription without offerDetails as non-trial', async () => {
      const expiry = new Date(
        Date.now() + 30 * 24 * 60 * 60 * 1000,
      ).toISOString();
      subscriptionsV2Get.mockResolvedValue({
        data: {
          subscriptionState: 'SUBSCRIPTION_STATE_ACTIVE',
          startTime: new Date().toISOString(),
          latestOrderId: 'order-3',
          lineItems: [
            {
              productId: 'premium_monthly',
              expiryTime: expiry,
              autoRenewingPlan: { autoRenewEnabled: true },
            },
          ],
        },
      });

      const result = await adapter.verifyPurchase({
        receiptData: 'tok',
        productRef: 'premium_monthly',
      });

      expect(result.isTrial).toBe(false);
    });
  });

  describe('verifyPushToken (RTDN OIDC hardening)', () => {
    const signedBody = (data: object) =>
      JSON.stringify({
        message: {
          data: Buffer.from(JSON.stringify(data)).toString('base64'),
          messageId: 'pubsub-message-1',
        },
      });

    const parseWith = (
      adapter: InstanceType<typeof GoogleAdapter>,
      payload: object,
    ) =>
      adapter.parseWebhook({
        body: signedBody({
          subscriptionNotification: {
            notificationType: 2, // SUBSCRIPTION_RENEWED
            purchaseToken: 'tok-1',
            subscriptionId: 'premium_monthly',
          },
        }),
        headers: { authorization: 'Bearer signed.oidc.jwt' },
        url: RTDN_AUDIENCE,
      });

    it('throws PAY-001 when the service-account JSON is missing (email cannot be derived, fail-closed)', async () => {
      const noConfig = {
        ...config,
        google: {
          ...config.google,
          serviceAccountJsonBase64: undefined,
        },
      } as unknown as AppConfig;
      const a = new GoogleAdapter(pinoLoggerStub(), noConfig);

      await expect(parseWith(a, validRtdnPayload())).rejects.toMatchObject({
        code: 'PAY-001',
        status: 401,
      });
    });

    it('uses the configured audience when the webhook request URL is missing', async () => {
      const a = new GoogleAdapter(pinoLoggerStub(), config);
      verifyIdToken.mockResolvedValue({ getPayload: () => validRtdnPayload() });

      await expect(
        a.parseWebhook({
          body: signedBody({
            subscriptionNotification: {
              notificationType: 2, // SUBSCRIPTION_RENEWED
              purchaseToken: 'tok-1',
              subscriptionId: 'premium_monthly',
            },
          }),
          headers: { authorization: 'Bearer signed.oidc.jwt' },
        }),
      ).resolves.toMatchObject({ providerSubscriptionId: 'tok-1' });
    });

    it('throws PAY-001 when the audience does not match', async () => {
      verifyIdToken.mockResolvedValue({
        getPayload: () => ({
          ...validRtdnPayload(),
          aud: 'https://evil.example.com/webhook',
        }),
      });

      await expect(
        parseWith(adapter, validRtdnPayload()),
      ).rejects.toMatchObject({
        code: 'PAY-001',
        status: 401,
      });
    });

    it('throws PAY-001 when the service-account email does not match', async () => {
      verifyIdToken.mockResolvedValue({
        getPayload: () => ({
          ...validRtdnPayload(),
          email: 'other-sa@evil.iam.gserviceaccount.com',
        }),
      });

      await expect(
        parseWith(adapter, validRtdnPayload()),
      ).rejects.toMatchObject({
        code: 'PAY-001',
        status: 401,
      });
    });

    it('throws PAY-001 when the email is missing or not verified', async () => {
      verifyIdToken.mockResolvedValue({
        getPayload: () => ({
          ...validRtdnPayload(),
          email: undefined,
          email_verified: false,
        }),
      });

      await expect(
        parseWith(adapter, validRtdnPayload()),
      ).rejects.toMatchObject({
        code: 'PAY-001',
        status: 401,
      });

      verifyIdToken.mockResolvedValue({
        getPayload: () => ({ ...validRtdnPayload(), email_verified: false }),
      });

      await expect(
        parseWith(adapter, validRtdnPayload()),
      ).rejects.toMatchObject({
        code: 'PAY-001',
        status: 401,
      });
    });

    it('accepts a valid token (correct audience, issuer, email, verified)', async () => {
      verifyIdToken.mockResolvedValue({ getPayload: () => validRtdnPayload() });

      const event = await parseWith(adapter, validRtdnPayload());

      expect(verifyIdToken).toHaveBeenCalledWith({
        idToken: 'signed.oidc.jwt',
        audience: RTDN_AUDIENCE,
      });
      expect(event).toMatchObject({
        provider: PaymentProvider.GOOGLE,
        eventType: 'renewed',
        providerSubscriptionId: 'tok-1',
      });
    });
  });
});
