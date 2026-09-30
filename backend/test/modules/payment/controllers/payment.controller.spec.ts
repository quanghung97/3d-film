// @ts-nocheck
import { jest } from '@jest/globals';
import { HttpStatus } from '@nestjs/common';
import { HTTP_CODE_METADATA } from '@nestjs/common/constants';
import { DECORATORS } from '@nestjs/swagger';
import { validate } from 'class-validator';

import { PaymentController } from '@/modules/payment/controllers/payment.controller';
import { VerifyPurchaseDto } from '@/modules/payment/dto/verify-purchase.dto';
import { StoreClaimDto } from '@/modules/payment/dto/store-claim.dto';
import {
  PaymentEntitlementDto,
  PaymentSubscriptionSnapshotDto,
  PaymentStateSnapshotDto,
  StoreClaimResultDto,
  SubscriptionDto,
} from '@/modules/payment/dto';

describe('PaymentController', () => {
  let controller: PaymentController;
  const storeClaim = { claim: jest.fn() };
  const paymentState = { getSnapshot: jest.fn() };

  beforeEach(() => {
    jest.clearAllMocks();
    controller = new (PaymentController as any)(storeClaim, paymentState);
  });

  describe('strict Store claim DTO', () => {
    it('documents the strict Store request shape', () => {
      const properties = [
        'provider',
        'productRef',
        'receiptData',
        'orderId',
      ].map((property) =>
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

    it('requires an Apple product but allows a Google token without a client-selected plan', async () => {
      const apple = Object.assign(new VerifyPurchaseDto(), {
        provider: 'apple',
        receiptData: 'opaque-proof',
      });
      const google = Object.assign(new VerifyPurchaseDto(), {
        provider: 'google',
        receiptData: 'opaque-proof',
      });
      expect(await validate(apple)).not.toHaveLength(0);
      expect(await validate(google)).toHaveLength(0);
      await expect(
        controller.verify('user-1', google),
      ).resolves.toBeUndefined();
      expect(storeClaim.claim).toHaveBeenCalledWith('user-1', google);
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
          PaymentEntitlementDto.prototype,
          'plan',
        ),
      ).toEqual(
        expect.objectContaining({
          enum: ['free', 'pro'],
          description: expect.stringContaining('fails closed'),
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
      ['apple', 'mock_product'],
      ['unknown', 'com.geniport.lifelight.monthly'],
    ])(
      'rejects non-Store provider or unapproved SKU %s/%s',
      async (provider, productRef) => {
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
      },
    );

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
      expect(result).toEqual(expected);
    });

    it('rejects a generic Stripe verify request', async () => {
      await expect(
        controller.verify('user-1', {
          provider: 'stripe',
          productRef: 'com.geniport.lifelight.monthly',
          receiptData: 'opaque-proof',
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 400 });
    });

    it('throws PAY-001 for an unapproved Store SKU before claiming', async () => {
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
    it('fails closed without resolving Stripe or a legacy catalog product', async () => {
      await expect(
        controller.checkout('user-1', {
          provider: 'stripe',
          productRef: 'price_lifetime',
          successUrl: 'https://app.com/success',
          cancelUrl: 'https://app.com/cancel',
        }),
      ).rejects.toMatchObject({ code: 'PAY-001', status: 400 });
    });
  });

  describe('GET /payments/subscription', () => {
    it('omits the legacy subscription bridge payload', async () => {
      const result = await controller.getSubscription('user-1');

      expect(result).toBeNull();
    });
  });

  describe('GET /payments/plans', () => {
    it('fails closed without exposing the legacy price catalog', async () => {
      await expect(controller.getPlans()).rejects.toMatchObject({
        code: 'PAY-001',
        status: 400,
      });
    });
  });
});
