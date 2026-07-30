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
  return { body, rawBody } as unknown as Request;
}

describe('PaymentWebhookController', () => {
  let controller: PaymentWebhookController;
  const registry = { resolve: jest.fn() };
  const subscriptionService = {
    claimWebhookEvent: jest.fn(),
    applyWebhookEvent: jest.fn(),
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

  it('parses webhook, claims event, applies and invalidates cache', async () => {
    const adapter = {
      parseWebhook: jest.fn().mockResolvedValue({
        provider: 'stripe',
        eventId: 'evt_1',
        eventType: 'renewed',
        providerSubscriptionId: 'sub_1',
        occurredAt: new Date(),
      }),
    };
    registry.resolve.mockReturnValue(adapter);
    subscriptionService.claimWebhookEvent.mockResolvedValue(true);
    subscriptionService.applyWebhookEvent.mockResolvedValue({
      id: 'sub_1',
      userId: 'u1',
      status: 'active',
      planId: 'p1',
      provider: 'stripe',
      providerSubscriptionId: 'sub_1',
      currentPeriodStart: new Date(),
      currentPeriodEnd: new Date(Date.now() + 86400000),
      autoRenewing: true,
      productRef: 'price_1',
    });
    entitlement.invalidate.mockResolvedValue(undefined);

    const result = await controller.handleWebhook(
      'stripe',
      mockReq({}, Buffer.from('{}')),
      { 'stripe-signature': 'sig' },
    );

    expect(result).toEqual({ status: 'ok' });
    expect(adapter.parseWebhook).toHaveBeenCalled();
    expect(subscriptionService.claimWebhookEvent).toHaveBeenCalledWith(
      'stripe',
      'evt_1',
    );
    expect(subscriptionService.applyWebhookEvent).toHaveBeenCalled();
    expect(entitlement.invalidate).toHaveBeenCalledWith('u1');
  });

  it('returns already_processed when event was previously claimed', async () => {
    const adapter = {
      parseWebhook: jest.fn().mockResolvedValue({
        provider: 'stripe',
        eventId: 'evt_dup',
        eventType: 'canceled',
        providerSubscriptionId: 'sub_1',
        occurredAt: new Date(),
      }),
    };
    registry.resolve.mockReturnValue(adapter);
    subscriptionService.claimWebhookEvent.mockResolvedValue(false);

    const result = await controller.handleWebhook(
      'stripe',
      mockReq({}, Buffer.from('{}')),
      { 'stripe-signature': 'sig' },
    );

    expect(result).toEqual({ status: 'already_processed' });
    expect(subscriptionService.applyWebhookEvent).not.toHaveBeenCalled();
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
