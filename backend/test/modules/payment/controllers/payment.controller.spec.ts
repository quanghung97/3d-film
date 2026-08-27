// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { APP_GUARD } from '@nestjs/core';
import { ThrottlerModule, ThrottlerGuard } from '@nestjs/throttler';

import { PaymentController } from '@/modules/payment/controllers/payment.controller';
import { PaymentGatewayRegistry } from '@/modules/payment/adapters/payment-gateway.registry';
import { PlanService } from '@/modules/payment/services/plan.service';
import { SubscriptionService } from '@/modules/payment/services/subscription.service';
import { EntitlementService } from '@/modules/payment/services/entitlement.service';
import { AppException } from '@common/exceptions';

describe('PaymentController', () => {
  let controller: PaymentController;
  const registry = { resolve: jest.fn() };
  const planService = { findAll: jest.fn(), findPlanForProduct: jest.fn() };
  const subscriptionService = {
    getActiveSubscription: jest.fn(),
    verifyAndActivate: jest.fn(),
  };
  const entitlement = { invalidate: jest.fn() };

  beforeEach(async () => {
    jest.clearAllMocks();
    const moduleRef = await Test.createTestingModule({
      imports: [
        ThrottlerModule.forRoot({ throttlers: [{ ttl: 60000, limit: 100 }] }),
      ],
      controllers: [PaymentController],
      providers: [
        { provide: PaymentGatewayRegistry, useValue: registry },
        { provide: PlanService, useValue: planService },
        { provide: SubscriptionService, useValue: subscriptionService },
        { provide: EntitlementService, useValue: entitlement },
      ],
    }).compile();
    controller = moduleRef.get(PaymentController);
  });

  describe('POST /payments/verify', () => {
    it('verifies a purchase and invalidates entitlement cache', async () => {
      const adapter = {
        verifyPurchase: jest.fn().mockResolvedValue({
          productRef: 'price_1',
          provider: 'apple',
          status: 'active',
          currentPeriodEnd: new Date(Date.now() + 86400000),
          currentPeriodStart: new Date(),
          autoRenewing: true,
          isTrial: false,
        }),
      };
      registry.resolve.mockReturnValue(adapter);
      planService.findPlanForProduct.mockResolvedValue({
        id: 'p1',
        slug: 'monthly',
      });
      subscriptionService.verifyAndActivate.mockResolvedValue({ id: 'sub_1' });
      entitlement.invalidate.mockResolvedValue(undefined);

      const result = await controller.verify('user-1', {
        provider: 'apple',
        receiptData: 'base64...',
        productRef: 'price_1',
        orderId: 'ord_1',
      });

      expect(registry.resolve).toHaveBeenCalledWith('apple');
      expect(planService.findPlanForProduct).toHaveBeenCalledWith(
        'apple',
        'price_1',
      );
      expect(adapter.verifyPurchase).toHaveBeenCalledWith({
        receiptData: 'base64...',
        productRef: 'price_1',
        orderId: 'ord_1',
        isLifetime: false,
      });
      expect(subscriptionService.verifyAndActivate).toHaveBeenCalled();
      expect(entitlement.invalidate).toHaveBeenCalledWith('user-1');
      expect(result).toEqual({ id: 'sub_1' });
    });

    it('throws PAY-001 when adapter has no verifyPurchase', async () => {
      registry.resolve.mockReturnValue({});

      await expect(
        controller.verify('user-1', {
          provider: 'google',
          receiptData: 'x',
          productRef: 'prod',
        }),
      ).rejects.toMatchObject({ code: 'PAY-001' });
    });
  });

  describe('POST /payments/checkout', () => {
    it('creates a checkout session via adapter', async () => {
      const adapter = {
        createCheckout: jest.fn().mockResolvedValue({
          url: 'https://checkout.stripe.com/cs_test_123',
          sessionId: 'cs_123',
        }),
      };
      registry.resolve.mockReturnValue(adapter);
      planService.findPlanForProduct.mockResolvedValue({
        id: 'p1',
        slug: 'monthly',
      });

      const result = await controller.checkout('user-1', {
        provider: 'stripe',
        productRef: 'price_1',
        successUrl: 'https://app.com/success',
        cancelUrl: 'https://app.com/cancel',
      });

      expect(planService.findPlanForProduct).toHaveBeenCalledWith(
        'stripe',
        'price_1',
      );
      expect(adapter.createCheckout).toHaveBeenCalledWith({
        productRef: 'price_1',
        successUrl: 'https://app.com/success',
        cancelUrl: 'https://app.com/cancel',
        metadata: { userId: 'user-1' },
        isLifetime: false,
      });
      expect(result.url).toBe('https://checkout.stripe.com/cs_test_123');
    });

    it('throws PAY-001 when adapter has no createCheckout', async () => {
      registry.resolve.mockReturnValue({});

      await expect(
        controller.checkout('user-1', { provider: 'apple', productRef: 'x' }),
      ).rejects.toMatchObject({ code: 'PAY-001' });
    });
  });

  describe('GET /payments/subscription', () => {
    it('returns the active subscription', async () => {
      subscriptionService.getActiveSubscription.mockResolvedValue({
        id: 'sub_1',
        status: 'active',
      });

      const result = await controller.getSubscription('user-1');

      expect(subscriptionService.getActiveSubscription).toHaveBeenCalledWith(
        'user-1',
      );
      expect(result).toEqual({ id: 'sub_1', status: 'active' });
    });
  });

  describe('GET /payments/plans', () => {
    it('returns all plans', async () => {
      planService.findAll.mockResolvedValue([{ id: 'p1', slug: 'monthly' }]);

      const result = await controller.getPlans();

      expect(planService.findAll).toHaveBeenCalled();
      expect(result).toEqual([{ id: 'p1', slug: 'monthly' }]);
    });
  });
});
