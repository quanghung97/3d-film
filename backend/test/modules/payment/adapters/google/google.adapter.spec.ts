// @ts-nocheck
import { jest } from '@jest/globals';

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

// RTDN identity (fail-closed push-token verification). Mirrors the production
// wiring — the adapter rejects every push unless the OIDC token binds to BOTH
// this `aud` and this service-account `email`.
const RTDN_AUDIENCE = 'https://example.com/api/v1/payments/webhooks/google';
const RTDN_SA_EMAIL = 'rtdn-push@proj.iam.gserviceaccount.com';

const config = {
  google: {
    clientId: 'g.client',
    packageName: 'com.example.harness',
    serviceAccountJsonBase64: Buffer.from(
      JSON.stringify({ client_email: 'svc@example.iam', private_key: 'KEY' }),
    ).toString('base64'),
    rtdnAudience: RTDN_AUDIENCE,
    rtdnServiceAccountEmail: RTDN_SA_EMAIL,
  },
  payment: { environment: PaymentEnvironment.SANDBOX, gracePeriodDays: 16 },
} as unknown as AppConfig;

// A valid Pub/Sub OIDC push token: binds to our `aud`, signed by the Google
// RTDN service account, and email-verified.
const validToken = () =>
  verifyIdToken.mockResolvedValue({
    getPayload: () => ({
      aud: RTDN_AUDIENCE,
      iss: 'https://accounts.google.com',
      email: RTDN_SA_EMAIL,
      email_verified: true,
      sub: 'g',
    }),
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

    it('throws PAY-002 when the AndroidPublisher lookup fails', async () => {
      subscriptionsV2Get.mockRejectedValue(new Error('404 not found'));

      await expect(
        adapter.verifyPurchase({
          receiptData: 'forged-token',
          productRef: 'premium_monthly',
        }),
      ).rejects.toMatchObject({ code: 'PAY-002' });
    });
  });

  describe('parseWebhook', () => {
    const rtdnBody = (data: object) =>
      JSON.stringify({
        message: {
          data: Buffer.from(JSON.stringify(data)).toString('base64'),
        },
      });

    it('verifies the OIDC token then maps a renewal RTDN to a renewed event', async () => {
      validToken();

      const event = await adapter.parseWebhook({
        body: rtdnBody({
          subscriptionNotification: {
            notificationType: 2, // SUBSCRIPTION_RENEWED
            purchaseToken: 'tok-1',
            subscriptionId: 'premium_monthly',
          },
        }),
        headers: { authorization: 'Bearer signed.oidc.jwt' },
      });

      expect(verifyIdToken).toHaveBeenCalled();
      expect(event).toMatchObject({
        provider: PaymentProvider.GOOGLE,
        eventType: 'renewed',
        providerSubscriptionId: 'tok-1',
      });
    });

    it('throws PAY-008 when the OIDC token is invalid (forged webhook)', async () => {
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
        }),
      ).rejects.toMatchObject({ code: 'PAY-008' });
    });

    it('throws PAY-008 when the Authorization header is missing', async () => {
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
        }),
      ).rejects.toMatchObject({ code: 'PAY-008' });
    });

    it('throws PAY-008 when the verified token is not signed by the RTDN service account (email mismatch)', async () => {
      verifyIdToken.mockResolvedValue({
        getPayload: () => ({
          aud: RTDN_AUDIENCE,
          iss: 'https://accounts.google.com',
          email: 'impostor@evil.iam.gserviceaccount.com',
          email_verified: true,
          sub: 'g',
        }),
      });

      await expect(
        adapter.parseWebhook({
          body: rtdnBody({
            subscriptionNotification: {
              notificationType: 2,
              purchaseToken: 'tok-1',
              subscriptionId: 'premium_monthly',
            },
          }),
          headers: { authorization: 'Bearer signed.oidc.jwt' },
        }),
      ).rejects.toMatchObject({ code: 'PAY-008' });
    });

    it('throws PAY-008 when the verified token audience does not match our RTDN audience', async () => {
      verifyIdToken.mockResolvedValue({
        getPayload: () => ({
          aud: 'https://other-domain.com/webhook',
          iss: 'https://accounts.google.com',
          email: RTDN_SA_EMAIL,
          email_verified: true,
          sub: 'g',
        }),
      });

      await expect(
        adapter.parseWebhook({
          body: rtdnBody({
            subscriptionNotification: {
              notificationType: 2,
              purchaseToken: 'tok-1',
              subscriptionId: 'premium_monthly',
            },
          }),
          headers: { authorization: 'Bearer signed.oidc.jwt' },
        }),
      ).rejects.toMatchObject({ code: 'PAY-008' });
    });

    it('acknowledges a test notification (no subscriptionNotification) as a no-op', async () => {
      validToken();

      const event = await adapter.parseWebhook({
        body: rtdnBody({ testNotification: { version: '1.0' } }),
        headers: { authorization: 'Bearer signed.oidc.jwt' },
      });

      expect(event.providerSubscriptionId).toBe('');
      expect(event.eventId).toContain('test_');
    });

    it('throws PAY-008 when the RTDN envelope cannot be decoded', async () => {
      validToken();

      await expect(
        adapter.parseWebhook({
          body: 'not-json',
          headers: { authorization: 'Bearer signed.oidc.jwt' },
        }),
      ).rejects.toMatchObject({ code: 'PAY-008' });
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
      [99, 'renewed'],
    ])('maps notificationType %s → %s', async (notificationType, expected) => {
      validToken();

      const event = await adapter.parseWebhook({
        body: rtdnBody({
          subscriptionNotification: {
            notificationType,
            purchaseToken: 'tok-1',
            subscriptionId: 'premium_monthly',
          },
        }),
        headers: { authorization: 'Bearer signed.oidc.jwt' },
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
    it('marks a subscription with offerDetails as trial', async () => {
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
});
