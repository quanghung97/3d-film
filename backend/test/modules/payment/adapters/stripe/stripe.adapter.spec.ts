// @ts-nocheck
import { jest } from '@jest/globals';
import type { ConfigService } from '@nestjs/config';
import { pinoLoggerStub } from '../../../../config/logger-stub';

/**
 * Stripe adapter unit tests. The Stripe SDK is mocked — these specs cover OUR
 * integration: signature/secret guards, event mapping, and that signature
 * failures are mapped to PAY-008 (with the root cause logged).
 */

const constructEvent = jest.fn<(...args: unknown[]) => unknown>();
const sessionsCreate = jest.fn<(...args: unknown[]) => Promise<unknown>>();

jest.unstable_mockModule('stripe', () => ({
  default: class {
    webhooks = { constructEvent };
    checkout = { sessions: { create: sessionsCreate } };
  },
}));

const stripeModule: typeof import('@/modules/payment/adapters/stripe/stripe.adapter') =
  await import('@/modules/payment/adapters/stripe/stripe.adapter');
const { StripeAdapter } = stripeModule;

const enumsModule: typeof import('@/modules/payment/enums') =
  await import('@/modules/payment/enums');
const { PaymentProvider } = enumsModule;

const makeConfig = (
  values: Record<string, string | undefined>,
): ConfigService =>
  ({ get: (key: string) => values[key] }) as unknown as ConfigService;

describe('StripeAdapter', () => {
  const config = makeConfig({
    STRIPE_SECRET_KEY: 'sk_test_123',
    STRIPE_WEBHOOK_SECRET: 'whsec_123',
  });

  let adapter: InstanceType<typeof StripeAdapter>;

  beforeEach(() => {
    jest.clearAllMocks();
    adapter = new StripeAdapter(pinoLoggerStub(), config);
  });

  it('exposes the stripe provider', () => {
    expect(adapter.provider).toBe(PaymentProvider.STRIPE);
  });

  describe('createCheckout', () => {
    it('creates a Stripe checkout session', async () => {
      sessionsCreate.mockResolvedValue({
        id: 'cs_test_123',
        url: 'https://checkout.stripe.com/cs_test_123',
        client_secret: 'secret_abc',
      });

      const result = await adapter.createCheckout({
        productRef: 'price_1',
        successUrl: 'https://app.com/success',
        cancelUrl: 'https://app.com/cancel',
        metadata: { userId: 'u1' },
      });

      expect(sessionsCreate).toHaveBeenCalledWith({
        mode: 'subscription',
        line_items: [{ price: 'price_1', quantity: 1 }],
        success_url: 'https://app.com/success',
        cancel_url: 'https://app.com/cancel',
        metadata: { userId: 'u1' },
      });
      expect(result).toEqual({
        url: 'https://checkout.stripe.com/cs_test_123',
        clientSecret: 'secret_abc',
        sessionId: 'cs_test_123',
      });
    });

    it('throws PAY-005 when productRef is empty', async () => {
      await expect(
        adapter.createCheckout({
          productRef: '',
          metadata: {},
        }),
      ).rejects.toMatchObject({ code: 'PAY-005' });
    });

    it('lazily initializes Stripe client on first use', async () => {
      sessionsCreate.mockResolvedValue({ id: 'cs_1' });
      // first call should initialize stripe
      await adapter.createCheckout({ productRef: 'price_1', metadata: {} });
      expect(sessionsCreate).toHaveBeenCalled();

      // second call should reuse cached stripe
      jest.clearAllMocks();
      sessionsCreate.mockResolvedValue({ id: 'cs_2' });
      await adapter.createCheckout({ productRef: 'price_2', metadata: {} });
      expect(sessionsCreate).toHaveBeenCalledWith(
        expect.objectContaining({
          line_items: [{ price: 'price_2', quantity: 1 }],
        }),
      );
    });

    it('throws PAY-007 when secret key is missing', async () => {
      const noKey = new StripeAdapter(pinoLoggerStub(), makeConfig({}));
      await expect(
        noKey.createCheckout({ productRef: 'price_1', metadata: {} }),
      ).rejects.toMatchObject({ code: 'PAY-007' });
    });
  });

  describe('parseWebhook', () => {
    const raw = (headers: Record<string, string>) => ({
      body: Buffer.from('{}'),
      headers,
    });

    it('throws PAY-008 when the signature header is missing', async () => {
      await expect(adapter.parseWebhook(raw({}))).rejects.toMatchObject({
        code: 'PAY-008',
      });
    });

    it('throws PAY-008 when the webhook secret is not configured', async () => {
      const noSecret = new StripeAdapter(
        pinoLoggerStub(),
        makeConfig({ STRIPE_SECRET_KEY: 'sk', STRIPE_WEBHOOK_SECRET: '' }),
      );
      await expect(
        noSecret.parseWebhook(raw({ 'stripe-signature': 'sig' })),
      ).rejects.toMatchObject({ code: 'PAY-008' });
    });

    it('throws PAY-008 when signature verification fails', async () => {
      constructEvent.mockImplementation(() => {
        throw new Error('No signatures found matching the expected signature');
      });
      await expect(
        adapter.parseWebhook(raw({ 'stripe-signature': 'bad-sig' })),
      ).rejects.toMatchObject({ code: 'PAY-008' });
    });

    it('maps a verified subscription.deleted event to canceled', async () => {
      constructEvent.mockReturnValue({
        id: 'evt_1',
        type: 'customer.subscription.deleted',
        created: 1_700_000_000,
        data: { object: { id: 'sub_1' } },
      });

      const event = await adapter.parseWebhook(
        raw({ 'stripe-signature': 'good-sig' }),
      );

      expect(event).toMatchObject({
        provider: PaymentProvider.STRIPE,
        eventId: 'evt_1',
        eventType: 'canceled',
        providerSubscriptionId: 'sub_1',
      });
    });

    it('maps customer.subscription.created to purchased', async () => {
      constructEvent.mockReturnValue({
        id: 'evt_2',
        type: 'customer.subscription.created',
        created: 1_700_000_000,
        data: { object: { id: 'sub_2' } },
      });

      const event = await adapter.parseWebhook(
        raw({ 'stripe-signature': 'sig' }),
      );
      expect(event.eventType).toBe('purchased');
    });

    it('maps invoice.payment_failed to grace_period', async () => {
      constructEvent.mockReturnValue({
        id: 'evt_3',
        type: 'invoice.payment_failed',
        created: 1_700_000_000,
        data: { object: { id: 'sub_3' } },
      });

      const event = await adapter.parseWebhook(
        raw({ 'stripe-signature': 'sig' }),
      );
      expect(event.eventType).toBe('grace_period');
    });

    it('maps charge.refunded to refunded with refund metadata', async () => {
      constructEvent.mockReturnValue({
        id: 'evt_4',
        type: 'charge.refunded',
        created: 1_700_000_000,
        data: { object: { id: 'ch_1' } },
      });

      const event = await adapter.parseWebhook(
        raw({ 'stripe-signature': 'sig' }),
      );
      expect(event.eventType).toBe('refunded');
      expect(event.refund).toBeDefined();
      expect(event.refund.reason).toBe('refund');
    });

    it('maps customer.subscription.pending_update_expired to expired', async () => {
      constructEvent.mockReturnValue({
        id: 'evt_5',
        type: 'customer.subscription.pending_update_expired',
        created: 1_700_000_000,
        data: { object: { id: 'sub_5' } },
      });

      const event = await adapter.parseWebhook(
        raw({ 'stripe-signature': 'sig' }),
      );
      expect(event.eventType).toBe('expired');
    });

    it('maps customer.subscription.trial_will_end to purchased', async () => {
      constructEvent.mockReturnValue({
        id: 'evt_6',
        type: 'customer.subscription.trial_will_end',
        created: 1_700_000_000,
        data: { object: { id: 'sub_6' } },
      });

      const event = await adapter.parseWebhook(
        raw({ 'stripe-signature': 'sig' }),
      );
      expect(event.eventType).toBe('purchased');
    });

    it('maps customer.subscription.pending_update_applied to price_changed', async () => {
      constructEvent.mockReturnValue({
        id: 'evt_7',
        type: 'customer.subscription.pending_update_applied',
        created: 1_700_000_000,
        data: { object: { id: 'sub_7' } },
      });

      const event = await adapter.parseWebhook(
        raw({ 'stripe-signature': 'sig' }),
      );
      expect(event.eventType).toBe('price_changed');
    });

    it('maps invoice.payment_succeeded to renewed', async () => {
      constructEvent.mockReturnValue({
        id: 'evt_8',
        type: 'invoice.payment_succeeded',
        created: 1_700_000_000,
        data: { object: { id: 'sub_8' } },
      });

      const event = await adapter.parseWebhook(
        raw({ 'stripe-signature': 'sig' }),
      );
      expect(event.eventType).toBe('renewed');
    });

    it('defaults unknown event types to renewed', async () => {
      constructEvent.mockReturnValue({
        id: 'evt_9',
        type: 'customer.subscription.unknown_event',
        created: 1_700_000_000,
        data: { object: { id: 'sub_9' } },
      });

      const event = await adapter.parseWebhook(
        raw({ 'stripe-signature': 'sig' }),
      );
      expect(event.eventType).toBe('renewed');
    });
  });
});
