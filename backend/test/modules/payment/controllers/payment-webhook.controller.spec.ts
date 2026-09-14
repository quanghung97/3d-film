// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { THROTTLER_SKIP } from '@nestjs/throttler/dist/throttler.constants';
import type { Request } from 'express';

import { PaymentWebhookController } from '@/modules/payment/controllers/payment-webhook.controller';
import { PaymentGatewayRegistry } from '@/modules/payment/adapters/payment-gateway.registry';
import { StoreClaimService } from '@/modules/payment/services/store-claim.service';
import { SubscriptionService } from '@/modules/payment/services/subscription.service';
import { EntitlementService } from '@/modules/payment/services/entitlement.service';
import { AppException } from '@common/exceptions';
import { mockPinoLoggers } from '../../../config/logger-stub';

function mockReq(body: unknown, rawBody?: Buffer): Request {
  return { body, rawBody } as unknown as Request;
}

describe('PaymentWebhookController', () => {
  let controller: PaymentWebhookController;
  const registry = { resolve: jest.fn(), resolveStore: jest.fn() };
  const storeClaim = { processStoreWebhook: jest.fn() };
  const subscriptionService = { processWebhook: jest.fn() };
  const entitlement = { invalidate: jest.fn() };

  beforeEach(async () => {
    jest.clearAllMocks();
    const moduleRef = await Test.createTestingModule({
      controllers: [PaymentWebhookController],
      providers: [
        { provide: PaymentGatewayRegistry, useValue: registry },
        { provide: StoreClaimService, useValue: storeClaim },
        { provide: SubscriptionService, useValue: subscriptionService },
        { provide: EntitlementService, useValue: entitlement },
        ...mockPinoLoggers('PaymentWebhookController'),
      ],
    }).compile();
    controller = moduleRef.get(PaymentWebhookController);
  });

  it('subjects Apple and Google webhooks to the global throttler while Stripe remains exempt', () => {
    expect(
      Reflect.getMetadata(
        `${THROTTLER_SKIP}default`,
        PaymentWebhookController.prototype.handleAppleWebhook,
      ),
    ).toBeUndefined();
    expect(
      Reflect.getMetadata(
        `${THROTTLER_SKIP}default`,
        PaymentWebhookController.prototype.handleGoogleWebhook,
      ),
    ).toBeUndefined();
    expect(
      Reflect.getMetadata(
        `${THROTTLER_SKIP}default`,
        PaymentWebhookController.prototype.handleStripeWebhook,
      ),
    ).toBe(true);
  });

  it('handles Apple at its static route with verified parsing and a fresh Store refetch', async () => {
    const event = {
      provider: 'apple',
      eventId: 'apple-notification-1',
      eventType: 'renewed',
      providerSubscriptionId: 'orig-tx-1',
      occurredAt: new Date(),
    };
    const snapshot = { provider: 'apple', storeSnapshotHash: 'a'.repeat(64) };
    const adapter = {
      parseWebhook: jest.fn().mockResolvedValue(event),
      refetchStoreSubscription: jest.fn().mockResolvedValue(snapshot),
    };
    registry.resolveStore.mockReturnValue(adapter);
    storeClaim.processStoreWebhook.mockResolvedValue({ status: 'ok' });
    const rawBody = Buffer.from('{"signedPayload":"verified"}');

    const result = await controller.handleAppleWebhook(
      mockReq({}, rawBody),
      {},
    );

    expect(result).toEqual({ status: 'ok' });
    expect(registry.resolveStore).toHaveBeenCalledWith('apple');
    expect(adapter.parseWebhook).toHaveBeenCalledWith(
      expect.objectContaining({ body: rawBody }),
    );
    expect(storeClaim.processStoreWebhook).toHaveBeenCalledWith(
      'apple',
      event,
      expect.any(Function),
    );
    const refetch = storeClaim.processStoreWebhook.mock.calls[0][2];
    await expect(refetch()).resolves.toBe(snapshot);
    expect(adapter.refetchStoreSubscription).toHaveBeenCalledWith('orig-tx-1');
    expect(subscriptionService.processWebhook).not.toHaveBeenCalled();
  });

  it('handles Google at its static route with verified parsing and a fresh Store refetch', async () => {
    const event = {
      provider: 'google',
      eventId: 'pubsub-message-1',
      eventType: 'renewed',
      providerSubscriptionId: 'purchase-token-1',
      occurredAt: new Date(),
    };
    const adapter = {
      parseWebhook: jest.fn().mockResolvedValue(event),
      refetchStoreSubscription: jest.fn().mockResolvedValue(null),
    };
    registry.resolveStore.mockReturnValue(adapter);
    storeClaim.processStoreWebhook.mockResolvedValue({ status: 'ignored_noop' });

    await expect(
      controller.handleGoogleWebhook(mockReq({}), {
        authorization: 'Bearer signed.oidc.jwt',
      }),
    ).resolves.toEqual({ status: 'ignored_noop' });

    expect(storeClaim.processStoreWebhook).toHaveBeenCalledWith(
      'google',
      event,
      expect.any(Function),
    );
  });

  it('retains Stripe as a separate static legacy transport endpoint', async () => {
    const event = {
      provider: 'stripe',
      eventId: 'evt_1',
      eventType: 'renewed',
      providerSubscriptionId: 'sub_1',
      userId: 'u1',
      occurredAt: new Date(),
    };
    const adapter = { parseWebhook: jest.fn().mockResolvedValue(event) };
    registry.resolve.mockReturnValue(adapter);
    subscriptionService.processWebhook.mockResolvedValue({ status: 'ok' });
    entitlement.invalidate.mockResolvedValue(undefined);

    await expect(
      controller.handleStripeWebhook(mockReq({}, Buffer.from('{}')), {
        'stripe-signature': 'sig',
      }),
    ).resolves.toEqual({ status: 'ok' });

    expect(registry.resolve).toHaveBeenCalledWith('stripe');
    expect(subscriptionService.processWebhook).toHaveBeenCalledWith(
      'stripe',
      event,
    );
    expect(entitlement.invalidate).toHaveBeenCalledWith('u1');
  });

  it('re-throws provider authentication failures unchanged', async () => {
    registry.resolveStore.mockReturnValue({
      parseWebhook: jest
        .fn()
        .mockRejectedValue(new AppException('PAY-001', 401)),
    });

    await expect(
      controller.handleGoogleWebhook(mockReq({}), {}),
    ).rejects.toMatchObject({ code: 'PAY-001', status: 401 });
  });

  it('maps unexpected malformed Store parser failures to PAY-001/400', async () => {
    registry.resolveStore.mockReturnValue({
      parseWebhook: jest.fn().mockRejectedValue(new Error('Unexpected error')),
    });

    await expect(
      controller.handleAppleWebhook(mockReq({}), {}),
    ).rejects.toMatchObject({ code: 'PAY-001', status: 400 });
  });

  it('re-throws retryable Store processing failures as PAY-001/503', async () => {
    const event = {
      provider: 'apple',
      eventId: 'apple-retryable-failure',
      eventType: 'renewed',
      providerSubscriptionId: 'orig-tx-1',
      occurredAt: new Date(),
    };
    registry.resolveStore.mockReturnValue({
      parseWebhook: jest.fn().mockResolvedValue({
        ...event,
      }),
      refetchStoreSubscription: jest.fn(),
    });
    storeClaim.processStoreWebhook.mockRejectedValue(
      new AppException('PAY-001', 503),
    );

    await expect(
      controller.handleAppleWebhook(mockReq({}), {}),
    ).rejects.toMatchObject({ code: 'PAY-001', status: 503 });

    expect(storeClaim.processStoreWebhook).toHaveBeenCalledWith(
      'apple',
      event,
      expect.any(Function),
    );
  });
});
