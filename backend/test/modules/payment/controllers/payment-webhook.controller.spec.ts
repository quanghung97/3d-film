// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import type { Request } from 'express';

import { PaymentWebhookController } from '@/modules/payment/controllers/payment-webhook.controller';
import { PaymentGatewayRegistry } from '@/modules/payment/adapters/payment-gateway.registry';
import { SubscriptionService } from '@/modules/payment/services/subscription.service';
import { EntitlementService } from '@/modules/payment/services/entitlement.service';
import { AppException } from '@common/exceptions';
import { mockPinoLoggers } from '../../../config/logger-stub';

function mockReq(body: unknown, rawBody?: Buffer): Request {
  return {
    body,
    rawBody,
    protocol: 'http',
    originalUrl: '/api/v1/payments/webhooks/stripe',
    get: () => 'localhost',
  } as unknown as Request;
}

describe('PaymentWebhookController', () => {
  let controller: PaymentWebhookController;
  const registry = { resolve: jest.fn() };
  const subscriptionService = {
    processWebhook: jest.fn(),
  };
  const entitlement = { invalidate: jest.fn() };

  beforeEach(async () => {
    jest.clearAllMocks();
    const moduleRef = await Test.createTestingModule({
      controllers: [PaymentWebhookController],
      providers: [
        { provide: PaymentGatewayRegistry, useValue: registry },
        { provide: SubscriptionService, useValue: subscriptionService },
        { provide: EntitlementService, useValue: entitlement },
        ...mockPinoLoggers('PaymentWebhookController'),
      ],
    }).compile();
    controller = moduleRef.get(PaymentWebhookController);
  });

  it('parses webhook, atomically claims+applies, and invalidates cache on ok', async () => {
    const parsedEvent = {
      provider: 'stripe',
      eventId: 'evt_1',
      eventType: 'renewed',
      providerSubscriptionId: 'sub_1',
      userId: 'u1',
      productRef: 'price_1',
      occurredAt: new Date(),
    };
    const adapter = {
      parseWebhook: jest.fn().mockResolvedValue(parsedEvent),
    };
    registry.resolve.mockReturnValue(adapter);
    subscriptionService.processWebhook.mockResolvedValue({ status: 'ok' });
    entitlement.invalidate.mockResolvedValue(undefined);

    const result = await controller.handleWebhook(
      'stripe',
      mockReq({}, Buffer.from('{}')),
      { 'stripe-signature': 'sig' },
    );

    expect(result).toEqual({ status: 'ok' });
    expect(adapter.parseWebhook).toHaveBeenCalled();
    // Atomic: the whole claim+apply happens inside processWebhook (no separate
    // claim/apply calls), and the user id recovered from the event drives cache
    // invalidation.
    expect(subscriptionService.processWebhook).toHaveBeenCalledWith(
      'stripe',
      parsedEvent,
    );
    expect(entitlement.invalidate).toHaveBeenCalledWith('u1');
  });

  it('does NOT invalidate cache when the event has no userId', async () => {
    const adapter = {
      parseWebhook: jest.fn().mockResolvedValue({
        provider: 'google',
        eventId: 'evt_2',
        eventType: 'renewed',
        providerSubscriptionId: 'tok_1',
        occurredAt: new Date(),
      }),
    };
    registry.resolve.mockReturnValue(adapter);
    subscriptionService.processWebhook.mockResolvedValue({ status: 'ok' });

    const result = await controller.handleWebhook(
      'google',
      mockReq({}, Buffer.from('{}')),
      { authorization: 'Bearer x' },
    );

    expect(result).toEqual({ status: 'ok' });
    expect(entitlement.invalidate).not.toHaveBeenCalled();
  });

  it('returns already_processed and skips cache invalidation when already handled', async () => {
    const adapter = {
      parseWebhook: jest.fn().mockResolvedValue({
        provider: 'stripe',
        eventId: 'evt_dup',
        eventType: 'canceled',
        providerSubscriptionId: 'sub_1',
        userId: 'u1',
        occurredAt: new Date(),
      }),
    };
    registry.resolve.mockReturnValue(adapter);
    subscriptionService.processWebhook.mockResolvedValue({
      status: 'already_processed',
    });

    const result = await controller.handleWebhook(
      'stripe',
      mockReq({}, Buffer.from('{}')),
      { 'stripe-signature': 'sig' },
    );

    expect(result).toEqual({ status: 'already_processed' });
    expect(entitlement.invalidate).not.toHaveBeenCalled();
  });

  it('re-throws AppException from parseWebhook', async () => {
    const adapter = {
      parseWebhook: jest
        .fn()
        .mockRejectedValue(new AppException('PAY-008', 400)),
    };
    registry.resolve.mockReturnValue(adapter);

    await expect(
      controller.handleWebhook('stripe', mockReq({}), {}),
    ).rejects.toMatchObject({ code: 'PAY-008' });
  });

  it('wraps unexpected parse errors as PAY-008', async () => {
    const adapter = {
      parseWebhook: jest.fn().mockRejectedValue(new Error('Unexpected error')),
    };
    registry.resolve.mockReturnValue(adapter);

    await expect(
      controller.handleWebhook('stripe', mockReq({}), {}),
    ).rejects.toMatchObject({ code: 'PAY-008' });
  });
});
