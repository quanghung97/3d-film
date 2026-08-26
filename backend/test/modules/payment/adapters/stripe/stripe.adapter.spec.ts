// @ts-nocheck
import { jest } from '@jest/globals';
import { ConfigService } from '@nestjs/config';
import { StripeAdapter } from '@/modules/payment/adapters/stripe/stripe.adapter';
import { PaymentProvider } from '@/modules/payment/enums';
import { AppException } from '@common/exceptions';

describe('StripeAdapter', () => {
  let configService: { get: jest.Mock };
  let adapter: StripeAdapter;
  let fakeStripe: {
    checkout: { sessions: { create: jest.Mock } };
    webhooks: { constructEvent: jest.Mock };
  };

  beforeEach(() => {
    jest.clearAllMocks();
    configService = {
      get: jest.fn((k: string) =>
        k === 'STRIPE_SECRET_KEY' ? 'sk_test' : 'whsec',
      ),
    };
    adapter = new StripeAdapter(
      { warn: jest.fn() } as any,
      configService as any,
    );
    fakeStripe = {
      checkout: {
        sessions: {
          create: jest.fn().mockResolvedValue({
            id: 'cs_1',
            url: 'https://stripe.com/cs',
            client_secret: 'sec',
          }),
        },
      },
      webhooks: { constructEvent: jest.fn() },
    };
    // Inject a fake Stripe SDK instance (the `private stripe` field is set so
    // getStripe() returns it directly instead of constructing the real SDK).
    (adapter as any).stripe = fakeStripe;
  });

  describe('provider', () => {
    it('is STRIPE', () => {
      expect(adapter.provider).toBe(PaymentProvider.STRIPE);
    });
  });

  describe('createCheckout', () => {
    it('propagates userId onto subscription_data.metadata', async () => {
      const session = await adapter.createCheckout({
        productRef: 'price_1',
        userId: 'user-abc',
        successUrl: 'https://example.com/ok',
        cancelUrl: 'https://example.com/cancel',
        metadata: { plan: 'pro' },
      });

      expect(session.sessionId).toBe('cs_1');
      expect(fakeStripe.checkout.sessions.create).toHaveBeenCalledTimes(1);
      const [arg] = fakeStripe.checkout.sessions.create.mock.calls[0];
      expect(arg.subscription_data).toEqual({
        metadata: { userId: 'user-abc' },
      });
      expect(arg.mode).toBe('subscription');
      expect(arg.metadata).toEqual({ plan: 'pro' });
    });

    it('omits subscription_data when userId is absent', async () => {
      await adapter.createCheckout({
        productRef: 'price_1',
        successUrl: 'https://example.com/ok',
      });

      const [arg] = fakeStripe.checkout.sessions.create.mock.calls[0];
      expect(arg.subscription_data).toBeUndefined();
    });

    it('throws PAY-005 when productRef is missing', async () => {
      await expect(
        adapter.createCheckout({ productRef: '', userId: 'u1' }),
      ).rejects.toMatchObject({ code: 'PAY-005' });
    });
  });

  describe('parseWebhook', () => {
    function buildEvent(overrides: Record<string, any>) {
      return {
        id: 'evt_1',
        type: 'customer.subscription.created',
        created: 1_700_000_000,
        data: { object: {} },
        ...overrides,
      };
    }

    function mockRaw(body: object): any {
      return {
        headers: { 'stripe-signature': 'sig' },
        body: JSON.stringify(body),
      };
    }

    it('recovers userId and productRef from a customer.subscription.* event', async () => {
      fakeStripe.webhooks.constructEvent.mockReturnValue(
        buildEvent({
          type: 'customer.subscription.created',
          data: {
            object: {
              id: 'sub_1',
              metadata: { userId: 'user-xyz' },
              items: { data: [{ price: { id: 'price_9' } }] },
            },
          },
        }),
      );

      const event = await adapter.parseWebhook(mockRaw({}));

      expect(event.provider).toBe(PaymentProvider.STRIPE);
      expect(event.eventId).toBe('evt_1');
      expect(event.eventType).toBe('purchased');
      expect(event.providerSubscriptionId).toBe('sub_1');
      expect(event.userId).toBe('user-xyz');
      expect(event.productRef).toBe('price_9');
    });

    it('recovers userId from invoice metadata', async () => {
      fakeStripe.webhooks.constructEvent.mockReturnValue(
        buildEvent({
          type: 'invoice.payment_succeeded',
          data: {
            object: {
              subscription: 'sub_inv',
              billing_reason: 'subscription_cycle',
              metadata: { userId: 'inv-user' },
            },
          },
        }),
      );

      const event = await adapter.parseWebhook(mockRaw({}));

      expect(event.eventType).toBe('renewed');
      expect(event.providerSubscriptionId).toBe('sub_inv');
      expect(event.userId).toBe('inv-user');
    });

    it('SEC Vuln4: populates endedAt from a customer.subscription.deleted event so immediate revocation fires', async () => {
      fakeStripe.webhooks.constructEvent.mockReturnValue(
        buildEvent({
          type: 'customer.subscription.deleted',
          data: {
            object: {
              id: 'sub_1',
              metadata: { userId: 'user-xyz' },
              ended_at: 1_700_500_000,
            },
          },
        }),
      );

      const event = await adapter.parseWebhook(mockRaw({}));

      expect(event.eventType).toBe('canceled');
      expect(event.endedAt).toEqual(new Date(1_700_500_000 * 1000));
    });

    it('SEC Vuln4: leaves endedAt undefined for a cancel_at_period_end update (not yet ended)', async () => {
      // A portal "cancel at period end" fires customer.subscription.updated with
      // ended_at still null — premium must be kept until the period actually
      // ends, so endedAt must stay undefined here (see subscription.service.ts
      // applyEventToSubscription's `canceled` branch).
      fakeStripe.webhooks.constructEvent.mockReturnValue(
        buildEvent({
          type: 'customer.subscription.updated',
          data: {
            object: {
              id: 'sub_1',
              metadata: { userId: 'user-xyz' },
              cancel_at_period_end: true,
              ended_at: null,
            },
          },
        }),
      );

      const event = await adapter.parseWebhook(mockRaw({}));

      expect(event.eventType).toBe('canceled');
      expect(event.endedAt).toBeUndefined();
    });

    it('throws PAY-008 when the signature is missing', async () => {
      await expect(
        adapter.parseWebhook({ headers: {}, body: '{}' }),
      ).rejects.toMatchObject({ code: 'PAY-008' });
    });

    it('throws PAY-008 when signature verification fails', async () => {
      fakeStripe.webhooks.constructEvent.mockImplementation(() => {
        throw new Error('bad sig');
      });

      await expect(adapter.parseWebhook(mockRaw({}))).rejects.toMatchObject({
        code: 'PAY-008',
      });
    });
  });
});
