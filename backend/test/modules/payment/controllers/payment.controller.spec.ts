// @ts-nocheck
import { jest } from '@jest/globals';
import { HttpStatus } from '@nestjs/common';
import { HTTP_CODE_METADATA } from '@nestjs/common/constants';
import { DECORATORS } from '@nestjs/swagger';
import { validate } from 'class-validator';

import { PaymentController } from '@/modules/payment/controllers/payment.controller';
import { PaymentGatewayRegistry } from '@/modules/payment/adapters/payment-gateway.registry';
import { PlanService } from '@/modules/payment/services/plan.service';
import { SubscriptionService } from '@/modules/payment/services/subscription.service';
import { EntitlementService } from '@/modules/payment/services/entitlement.service';
import { VerifyPurchaseDto } from '@/modules/payment/dto/verify-purchase.dto';
import { StoreClaimDto } from '@/modules/payment/dto/store-claim.dto';
import {
  PaymentSubscriptionSnapshotDto,
  PaymentStateSnapshotDto,
  StoreClaimResultDto,
  SubscriptionDto,
} from '@/modules/payment/dto';

describe('PaymentController', () => {
  let controller: PaymentController;
  const registry = { resolve: jest.fn() };
  const planService = { findAll: jest.fn(), findPlanForProduct: jest.fn() };
  const subscriptionService = {
    getActiveSubscription: jest.fn(),
    verifyAndActivate: jest.fn(),
  };
  const entitlement = { invalidate: jest.fn() };
  const storeClaim = { claim: jest.fn() };
  const paymentState = { getSnapshot: jest.fn() };

  beforeEach(() => {
    jest.clearAllMocks();
    controller = new (PaymentController as any)(
      registry,
      planService,
      subscriptionService,
      entitlement,
      storeClaim,
      paymentState,
    );
  });

  describe('strict Store claim DTO', () => {
    it('documents the strict Store request shape', () => {
      const properties = ['provider', 'productRef', 'receiptData', 'orderId'].map(
        (property) =>
          Reflect.getMetadata(
            DECORATORS.API_MODEL_PROPERTIES,
            StoreClaimDto.prototype,
            property,
          ),
      );

      expect(properties).toEqual(
        expect.arrayContaining([
          expect.objectContaining({ enum: ['apple', 'google'] }),
          expect.objectContaining({
            enum: [
              'com.geniport.lifelight.monthly',
              'com.geniport.lifelight.annual',
            ],
          }),
          expect.objectContaining({ type: String }),
          expect.objectContaining({ required: false }),
        ]),
      );
    });

    it('documents the canonical snapshot fields returned to mobile clients', () => {
      for (const [target, property] of [
        [StoreClaimResultDto.prototype, 'snapshot'],
        [PaymentStateSnapshotDto.prototype, 'entitlement'],
        [PaymentStateSnapshotDto.prototype, 'subscription'],
      ]) {
        expect(
          Reflect.getMetadata(
            DECORATORS.API_MODEL_PROPERTIES,
            target,
            property,
          ),
        ).toBeDefined();
      }

      expect(
        Reflect.getMetadata(
          DECORATORS.API_MODEL_PROPERTIES,
          SubscriptionDto.prototype,
          'currentPeriodEnd',
        ),
      ).toEqual(
        expect.objectContaining({
          type: String,
          format: 'date-time',
          nullable: true,
        }),
      );

      expect(
        Reflect.getMetadata(
          DECORATORS.API_MODEL_PROPERTIES,
          PaymentSubscriptionSnapshotDto.prototype,
          'pendingEffectiveAt',
        ),
      ).toEqual(
        expect.objectContaining({
          type: String,
          format: 'date-time',
          nullable: true,
        }),
      );
    });

    it.each([
      ['stripe', 'com.geniport.lifelight.monthly'],
      ['apple', 'com.geniport.lifelight.weekly'],
      ['google', 'lifetime'],
      ['apple', 'mock_product'],
      ['unknown', 'com.geniport.lifelight.monthly'],
    ])('rejects non-Store provider or unapproved SKU %s/%s', async (provider, productRef) => {
      const dto = Object.assign(new VerifyPurchaseDto(), {
        provider,
        productRef,
        receiptData: 'opaque-proof',
      });

      const errors = await validate(dto, {
        whitelist: true,
        forbidNonWhitelisted: true,
      });

      expect(errors).not.toHaveLength(0);
    });

    it('rejects an unknown claim-body field at the strict DTO boundary', async () => {
      const dto = Object.assign(new VerifyPurchaseDto(), {
        provider: 'apple',
        productRef: 'com.geniport.lifelight.monthly',
        receiptData: 'opaque-proof',
        forgedEntitlement: true,
      });

      const errors = await validate(dto, {
        whitelist: true,
        forbidNonWhitelisted: true,
      });

      expect(errors).not.toHaveLength(0);
    });
  });

  describe('POST /payments/verify', () => {
    it('declares the HTTP 200 Store-claim and Swagger response contract', () => {
      const responses = Reflect.getMetadata(
        DECORATORS.API_RESPONSE,
        PaymentController.prototype.verify,
      );

      expect(
        Reflect.getMetadata(
          HTTP_CODE_METADATA,
          PaymentController.prototype.verify,
        ),
      ).toBe(HttpStatus.OK);
      expect(responses[HttpStatus.OK]).toEqual(
        expect.objectContaining({ type: StoreClaimResultDto }),
      );
    });

    it('uses the Store claim service and returns the legacy bridge with its required snapshot', async () => {
      const adapter = {
        verifyPurchase: jest.fn().mockResolvedValue({
          productRef: 'com.geniport.lifelight.monthly',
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
      subscriptionService.verifyAndActivate.mockResolvedValue({
        id: 'legacy-sub-should-not-be-used',
      });
      entitlement.invalidate.mockResolvedValue(undefined);
      const expected = {
        id: 'sub_1',
        userId: 'user-1',
        planId: 'p1',
        provider: 'apple',
        providerSubscriptionId: 'original-1',
        status: 'active',
        currentPeriodStart: new Date('2026-09-12T00:00:00.000Z'),
        currentPeriodEnd: new Date('2026-10-12T00:00:00.000Z'),
        autoRenewing: true,
        productRef: 'com.geniport.lifelight.monthly',
        snapshot: {
          entitlement: { plan: 'pro' },
          subscription: {
            provider: 'apple',
            currentProductId: 'com.geniport.lifelight.monthly',
            billingPeriod: 'monthly',
            status: 'active',
            currentPeriodStart: '2026-09-12T00:00:00.000Z',
            currentPeriodEnd: '2026-10-12T00:00:00.000Z',
            autoRenewing: true,
            pendingProductId: null,
            pendingEffectiveAt: null,
          },
        },
      };
      storeClaim.claim.mockResolvedValue(expected);
      const input = {
        provider: 'apple',
        receiptData: 'base64...',
        productRef: 'com.geniport.lifelight.monthly',
        orderId: 'ord_1',
      };

      const result = await controller.verify('user-1', input);

      expect(storeClaim.claim).toHaveBeenCalledWith('user-1', input);
      expect(subscriptionService.verifyAndActivate).not.toHaveBeenCalled();
      expect(result).toEqual(expected);
    });

    it('rejects a generic Stripe verify request even if the generic registry has an adapter', async () => {
      registry.resolve.mockReturnValue({
        verifyPurchase: jest.fn().mockResolvedValue({
          provider: 'stripe',
          productRef: 'com.geniport.lifelight.monthly',
          status: 'active',
          currentPeriodStart: new Date(),
          currentPeriodEnd: new Date(Date.now() + 86400000),
          autoRenewing: true,
          isTrial: false,
        }),
      });
      planService.findPlanForProduct.mockResolvedValue({
        id: 'p1',
        slug: 'monthly',
      });
      subscriptionService.verifyAndActivate.mockResolvedValue({
        id: 'legacy-sub',
      });

      await expect(
        controller.verify('user-1', {
          provider: 'stripe',
          productRef: 'com.geniport.lifelight.monthly',
          receiptData: 'opaque-proof',
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 400 });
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

  describe('POST /payments/restore', () => {
    it('declares the HTTP 200 Store-restore and Swagger response contract', () => {
      const responses = Reflect.getMetadata(
        DECORATORS.API_RESPONSE,
        PaymentController.prototype.restore,
      );

      expect(
        Reflect.getMetadata(
          HTTP_CODE_METADATA,
          PaymentController.prototype.restore,
        ),
      ).toBe(HttpStatus.OK);
      expect(responses[HttpStatus.OK]).toEqual(
        expect.objectContaining({ type: StoreClaimResultDto }),
      );
    });

    it('uses the same Store claim result as verify', async () => {
      const expected = {
        id: 'sub_1',
        snapshot: { entitlement: { plan: 'pro' }, subscription: null },
      };
      storeClaim.claim.mockResolvedValue(expected);

      const restore = (controller as any).restore;
      expect(restore).toEqual(expect.any(Function));

      const input = {
        provider: 'google',
        productRef: 'com.geniport.lifelight.annual',
        receiptData: 'opaque-proof',
      };
      const result = await restore.call(controller, 'user-1', input);

      expect(storeClaim.claim).toHaveBeenCalledWith('user-1', input);
      expect(result).toEqual(expected);
    });
  });

  describe('GET /payments/entitlement', () => {
    it('declares the canonical snapshot Swagger response contract', () => {
      const responses = Reflect.getMetadata(
        DECORATORS.API_RESPONSE,
        PaymentController.prototype.getEntitlement,
      );

      expect(responses[HttpStatus.OK]).toEqual(
        expect.objectContaining({ type: PaymentStateSnapshotDto }),
      );
    });

    it('returns exactly the canonical payment state snapshot', async () => {
      const expected = {
        entitlement: { plan: 'free' },
        subscription: null,
      };
      paymentState.getSnapshot.mockResolvedValue(expected);

      const getEntitlement = (controller as any).getEntitlement;
      expect(getEntitlement).toEqual(expect.any(Function));

      const result = await getEntitlement.call(controller, 'user-1');

      expect(paymentState.getSnapshot).toHaveBeenCalledWith('user-1');
      expect(result).toEqual(expected);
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
