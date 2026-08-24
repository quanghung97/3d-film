// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';
import { UniqueConstraintViolationException } from '@mikro-orm/core';
import { AppException } from '@common/exceptions';

import { SubscriptionService } from '@/modules/payment/services/subscription.service';
import { PlanService } from '@/modules/payment/services/plan.service';
import { WebhookEvent } from '@/modules/payment/entities/webhook-event.entity';
import {
  Subscription,
  subscriptionSchema,
} from '@/modules/payment/entities/subscription.entity';
import { PaymentProvider, SubscriptionStatus } from '@/modules/payment/enums';
import { mockPinoLoggers } from '../../../config/logger-stub';

function buildEm() {
  const persisted: unknown[] = [];
  const created: { entity: unknown; data: Record<string, unknown> }[] = [];

  const txEm = {
    findOne: jest.fn(),
    findOneOrFail: jest.fn(),
    create: jest.fn((entity, data) => {
      const instance = {
        ...data,
        id: 'sub-' + Math.random().toString(36).slice(2),
      };
      created.push({ entity, data: instance });
      return instance;
    }),
    persist: jest.fn((e) => {
      if (Array.isArray(e)) persisted.push(...e);
      else persisted.push(e);
      return txEm;
    }),
    flush: jest.fn(),
  };

  const em = {
    transactional: jest.fn((cb) => cb(txEm)),
    findOne: jest.fn(),
    find: jest.fn(),
    persist: jest.fn(),
    flush: jest.fn(),
  };

  return { em, txEm, persisted, created };
}

const planService = {
  mapProductToPlan: jest.fn(),
};

async function buildService(em: any) {
  const moduleRef = await Test.createTestingModule({
    providers: [
      SubscriptionService,
      { provide: EntityManager, useValue: em },
      { provide: PlanService, useValue: planService },
      ...mockPinoLoggers('SubscriptionService'),
    ],
  }).compile();
  return moduleRef.get(SubscriptionService);
}

describe('SubscriptionService', () => {
  let service: SubscriptionService;

  beforeEach(async () => {
    jest.clearAllMocks();
    const { em } = buildEm();
    const moduleRef = await Test.createTestingModule({
      providers: [
        SubscriptionService,
        { provide: EntityManager, useValue: em },
        { provide: PlanService, useValue: planService },
        ...mockPinoLoggers('SubscriptionService'),
      ],
    }).compile();
    service = moduleRef.get(SubscriptionService);
  });

  describe('verifyAndActivate', () => {
    it('throws PAY-004 when product refs mismatch', async () => {
      await expect(
        service.verifyAndActivate(
          'u1',
          {
            productRef: 'ref_a',
            provider: 'apple',
            status: 'active',
            currentPeriodEnd: new Date(Date.now() + 86400000),
            currentPeriodStart: new Date(),
            autoRenewing: true,
            isTrial: false,
          },
          'ref_b',
        ),
      ).rejects.toMatchObject({ code: 'PAY-004' });
    });

    it('throws PAY-003 when currentPeriodEnd is in the past', async () => {
      await expect(
        service.verifyAndActivate(
          'u1',
          {
            productRef: 'ref_a',
            provider: 'apple',
            status: 'active',
            currentPeriodEnd: new Date(Date.now() - 86400000),
            currentPeriodStart: new Date(Date.now() - 172800000),
            autoRenewing: true,
            isTrial: false,
          },
          'ref_a',
        ),
      ).rejects.toMatchObject({ code: 'PAY-003' });
    });

    it('downgrades trial to active if user already consumed trial', async () => {
      // We need to use the real buildEm for lower-level access
      const { em: emReal, txEm } = buildEm();
      const moduleRef = await Test.createTestingModule({
        providers: [
          SubscriptionService,
          { provide: EntityManager, useValue: emReal },
          { provide: PlanService, useValue: planService },
          ...mockPinoLoggers('SubscriptionService'),
        ],
      }).compile();
      const svc = moduleRef.get(SubscriptionService);

      // hasConsumedTrial returns true
      emReal.findOne.mockResolvedValue({
        trialStart: new Date(),
      } as Subscription);
      planService.mapProductToPlan.mockResolvedValue({ id: 'p1' });

      // We need the transactional to actually invoke the callback
      emReal.transactional.mockImplementationOnce(async (cb) => {
        // stub txEm.findOne (subscription lookup in upsert)
        txEm.findOne.mockResolvedValue(null);
        // stub txEm.create for subscription
        txEm.create.mockReturnValue({
          id: 'new-sub',
          userId: 'u1',
          planId: 'p1',
          provider: 'apple',
          providerSubscriptionId: 'prov-sub-1',
          status: 'active',
          currentPeriodStart: new Date(),
          currentPeriodEnd: new Date(Date.now() + 86400000),
          productRef: 'ref_a',
          autoRenewing: true,
        });
        // stub txEm.findOneOrFail for return
        txEm.findOneOrFail.mockResolvedValue({
          id: 'new-sub',
          userId: 'u1',
          planId: 'p1',
          provider: 'apple',
          providerSubscriptionId: 'prov-sub-1',
          status: SubscriptionStatus.ACTIVE,
          currentPeriodStart: new Date(),
          currentPeriodEnd: new Date(Date.now() + 86400000),
          productRef: 'ref_a',
          autoRenewing: true,
        });

        return cb(txEm);
      });

      const result = await svc.verifyAndActivate(
        'u1',
        {
          productRef: 'ref_a',
          provider: 'apple',
          status: 'active',
          currentPeriodEnd: new Date(Date.now() + 86400000),
          currentPeriodStart: new Date(),
          autoRenewing: true,
          isTrial: true,
        },
        'ref_a',
      );

      expect(result.status).toBe(SubscriptionStatus.ACTIVE);
    });
  });

  describe('crossCheckProductRef', () => {
    it('passes when refs match', () => {
      expect(() => service.crossCheckProductRef('abc', 'abc')).not.toThrow();
    });

    it('throws PAY-004 when refs mismatch', () => {
      expect(() => service.crossCheckProductRef('abc', 'xyz')).toThrow(
        AppException,
      );
    });
  });

  describe('hasConsumedTrial', () => {
    it('returns true when a trial subscription exists', async () => {
      const { em } = buildEm();
      const moduleRef = await Test.createTestingModule({
        providers: [
          SubscriptionService,
          { provide: EntityManager, useValue: em },
          { provide: PlanService, useValue: planService },
          ...mockPinoLoggers('SubscriptionService'),
        ],
      }).compile();
      const svc = moduleRef.get(SubscriptionService);
      em.findOne.mockResolvedValue({ trialStart: new Date() } as Subscription);

      const result = await svc.hasConsumedTrial('u1', PaymentProvider.APPLE);
      expect(result).toBe(true);
    });

    it('returns false when no trial subscription exists', async () => {
      const { em } = buildEm();
      const moduleRef = await Test.createTestingModule({
        providers: [
          SubscriptionService,
          { provide: EntityManager, useValue: em },
          { provide: PlanService, useValue: planService },
          ...mockPinoLoggers('SubscriptionService'),
        ],
      }).compile();
      const svc = moduleRef.get(SubscriptionService);
      em.findOne.mockResolvedValue(null);

      const result = await svc.hasConsumedTrial('u1', PaymentProvider.APPLE);
      expect(result).toBe(false);
    });
  });

  describe('claimWebhookEvent', () => {
    it('returns true on first claim', async () => {
      const { em } = buildEm();
      const moduleRef = await Test.createTestingModule({
        providers: [
          SubscriptionService,
          { provide: EntityManager, useValue: em },
          { provide: PlanService, useValue: planService },
          ...mockPinoLoggers('SubscriptionService'),
        ],
      }).compile();
      const svc = moduleRef.get(SubscriptionService);
      em.persist.mockReturnValue(em);
      em.flush.mockResolvedValue(undefined);

      const result = await svc.claimWebhookEvent(
        PaymentProvider.STRIPE,
        'evt_1',
      );
      expect(result).toBe(true);
      expect(em.persist).toHaveBeenCalledWith(
        expect.objectContaining({
          provider: PaymentProvider.STRIPE,
          eventId: 'evt_1',
        }),
      );
    });

    it('returns false on duplicate (UniqueConstraintViolationException)', async () => {
      const { em } = buildEm();
      const moduleRef = await Test.createTestingModule({
        providers: [
          SubscriptionService,
          { provide: EntityManager, useValue: em },
          { provide: PlanService, useValue: planService },
          ...mockPinoLoggers('SubscriptionService'),
        ],
      }).compile();
      const svc = moduleRef.get(SubscriptionService);
      em.persist.mockReturnValue(em);
      em.flush.mockRejectedValue(
        new UniqueConstraintViolationException('duplicate'),
      );

      const result = await svc.claimWebhookEvent(
        PaymentProvider.STRIPE,
        'evt_1',
      );
      expect(result).toBe(false);
    });

    it('re-throws non-unique DB errors', async () => {
      const { em } = buildEm();
      const moduleRef = await Test.createTestingModule({
        providers: [
          SubscriptionService,
          { provide: EntityManager, useValue: em },
          { provide: PlanService, useValue: planService },
          ...mockPinoLoggers('SubscriptionService'),
        ],
      }).compile();
      const svc = moduleRef.get(SubscriptionService);
      em.persist.mockReturnValue(em);
      em.flush.mockRejectedValue(new Error('Connection lost'));

      await expect(
        svc.claimWebhookEvent(PaymentProvider.STRIPE, 'evt_1'),
      ).rejects.toThrow('Connection lost');
    });
  });

  describe('applyWebhookEvent', () => {
    it('returns null when event type is not purchased and no sub exists', async () => {
      const { em } = buildEm();
      const moduleRef = await Test.createTestingModule({
        providers: [
          SubscriptionService,
          { provide: EntityManager, useValue: em },
          { provide: PlanService, useValue: planService },
          ...mockPinoLoggers('SubscriptionService'),
        ],
      }).compile();
      const svc = moduleRef.get(SubscriptionService);
      em.findOne.mockResolvedValue(null);

      const result = await svc.applyWebhookEvent({
        provider: PaymentProvider.STRIPE,
        eventId: 'evt_1',
        eventType: 'renewed',
        providerSubscriptionId: 'sub_1',
        occurredAt: new Date(),
      });

      expect(result).toBeNull();
    });

    it('throws PAY-009 for purchased event when no sub exists', async () => {
      const { em } = buildEm();
      const moduleRef = await Test.createTestingModule({
        providers: [
          SubscriptionService,
          { provide: EntityManager, useValue: em },
          { provide: PlanService, useValue: planService },
          ...mockPinoLoggers('SubscriptionService'),
        ],
      }).compile();
      const svc = moduleRef.get(SubscriptionService);
      em.findOne.mockResolvedValue(null);

      await expect(
        svc.applyWebhookEvent({
          provider: PaymentProvider.STRIPE,
          eventId: 'evt_2',
          eventType: 'purchased',
          providerSubscriptionId: 'sub_new',
          occurredAt: new Date(),
        }),
      ).rejects.toMatchObject({ code: 'PAY-009' });
    });

    it('applies renewed event to existing subscription', async () => {
      const { em } = buildEm();
      const moduleRef = await Test.createTestingModule({
        providers: [
          SubscriptionService,
          { provide: EntityManager, useValue: em },
          { provide: PlanService, useValue: planService },
          ...mockPinoLoggers('SubscriptionService'),
        ],
      }).compile();
      const svc = moduleRef.get(SubscriptionService);

      const existingSub = {
        id: 'sub_1',
        userId: 'u1',
        status: SubscriptionStatus.ACTIVE,
        currentPeriodStart: new Date(Date.now() - 86400000),
        currentPeriodEnd: new Date(Date.now() + 86400000),
        autoRenewing: true,
        provider: PaymentProvider.STRIPE,
        providerSubscriptionId: 'sub_1',
        productRef: 'price_1',
      } as Subscription;

      em.findOne.mockResolvedValue(existingSub);
      em.flush.mockResolvedValue(undefined);

      // applyEventToSubscription calls em.flush not tx.flush
      const result = await svc.applyWebhookEvent({
        provider: PaymentProvider.STRIPE,
        eventId: 'evt_3',
        eventType: 'renewed',
        providerSubscriptionId: 'sub_1',
        occurredAt: new Date('2026-07-01'),
      });

      expect(result).toBeDefined();
      expect(em.flush).toHaveBeenCalled();
    });

    it('applies canceled event (sets autoRenewing to false)', async () => {
      const { em } = buildEm();
      const moduleRef = await Test.createTestingModule({
        providers: [
          SubscriptionService,
          { provide: EntityManager, useValue: em },
          { provide: PlanService, useValue: planService },
          ...mockPinoLoggers('SubscriptionService'),
        ],
      }).compile();
      const svc = moduleRef.get(SubscriptionService);

      const existingSub = {
        id: 'sub_5',
        userId: 'u1',
        status: SubscriptionStatus.ACTIVE,
        currentPeriodStart: new Date(Date.now() - 86400000),
        currentPeriodEnd: new Date(Date.now() + 86400000),
        autoRenewing: true,
        provider: PaymentProvider.STRIPE,
        providerSubscriptionId: 'sub_5',
        productRef: 'price_1',
      } as Subscription;

      em.findOne.mockResolvedValue(existingSub);
      em.flush.mockResolvedValue(undefined);

      const result = await svc.applyWebhookEvent({
        provider: PaymentProvider.STRIPE,
        eventId: 'evt_cancel',
        eventType: 'canceled',
        providerSubscriptionId: 'sub_5',
        occurredAt: new Date(),
      });

      expect(existingSub.autoRenewing).toBe(false);
      expect(result).toBeDefined();
    });

    it('applies expired event', async () => {
      const { em } = buildEm();
      const moduleRef = await Test.createTestingModule({
        providers: [
          SubscriptionService,
          { provide: EntityManager, useValue: em },
          { provide: PlanService, useValue: planService },
          ...mockPinoLoggers('SubscriptionService'),
        ],
      }).compile();
      const svc = moduleRef.get(SubscriptionService);

      const existingSub = {
        id: 'sub_2',
        userId: 'u1',
        status: SubscriptionStatus.ACTIVE,
        currentPeriodStart: new Date(Date.now() - 86400000),
        currentPeriodEnd: new Date(Date.now() + 86400000),
        autoRenewing: true,
        provider: PaymentProvider.STRIPE,
        providerSubscriptionId: 'sub_2',
        productRef: 'price_1',
      } as Subscription;

      em.findOne.mockResolvedValue(existingSub);
      em.flush.mockResolvedValue(undefined);

      const result = await svc.applyWebhookEvent({
        provider: PaymentProvider.STRIPE,
        eventId: 'evt_4',
        eventType: 'expired',
        providerSubscriptionId: 'sub_2',
        occurredAt: new Date(),
      });

      expect(result).toBeDefined();
    });

    it('applies refunded event', async () => {
      const { em } = buildEm();
      const moduleRef = await Test.createTestingModule({
        providers: [
          SubscriptionService,
          { provide: EntityManager, useValue: em },
          { provide: PlanService, useValue: planService },
          ...mockPinoLoggers('SubscriptionService'),
        ],
      }).compile();
      const svc = moduleRef.get(SubscriptionService);

      const existingSub = {
        id: 'sub_3',
        userId: 'u1',
        status: SubscriptionStatus.ACTIVE,
        currentPeriodStart: new Date(Date.now() - 86400000),
        currentPeriodEnd: new Date(Date.now() + 86400000),
        autoRenewing: true,
        provider: PaymentProvider.STRIPE,
        providerSubscriptionId: 'sub_3',
        productRef: 'price_1',
      } as Subscription;

      em.findOne.mockResolvedValue(existingSub);
      em.flush.mockResolvedValue(undefined);

      const result = await svc.applyWebhookEvent({
        provider: PaymentProvider.STRIPE,
        eventId: 'evt_5',
        eventType: 'refunded',
        providerSubscriptionId: 'sub_3',
        occurredAt: new Date(),
        refund: { reason: 'fraud', at: new Date() },
      });

      expect(result).toBeDefined();
    });

    it('applies grace_period event', async () => {
      const { em } = buildEm();
      const moduleRef = await Test.createTestingModule({
        providers: [
          SubscriptionService,
          { provide: EntityManager, useValue: em },
          { provide: PlanService, useValue: planService },
          ...mockPinoLoggers('SubscriptionService'),
        ],
      }).compile();
      const svc = moduleRef.get(SubscriptionService);

      const existingSub = {
        id: 'sub_4',
        userId: 'u1',
        status: SubscriptionStatus.ACTIVE,
        currentPeriodStart: new Date(Date.now() - 86400000),
        currentPeriodEnd: new Date(Date.now() + 86400000),
        autoRenewing: true,
        provider: PaymentProvider.STRIPE,
        providerSubscriptionId: 'sub_4',
        productRef: 'price_1',
      } as Subscription;

      em.findOne.mockResolvedValue(existingSub);
      em.flush.mockResolvedValue(undefined);

      const result = await svc.applyWebhookEvent({
        provider: PaymentProvider.STRIPE,
        eventId: 'evt_6',
        eventType: 'grace_period',
        providerSubscriptionId: 'sub_4',
        occurredAt: new Date(),
      });

      expect(result).toBeDefined();
    });
  });

  describe('processWebhook (atomic claim + apply)', () => {
    it('returns ok and applies the event when the claim is new', async () => {
      const { em, txEm } = buildEm();
      const svc = await buildService(em);

      const existingSub = {
        id: 'sub_1',
        userId: 'u1',
        status: SubscriptionStatus.ACTIVE,
        currentPeriodStart: new Date(Date.now() - 86400000),
        currentPeriodEnd: new Date(Date.now() + 86400000),
        autoRenewing: true,
        provider: PaymentProvider.STRIPE,
        providerSubscriptionId: 'sub_1',
        productRef: 'price_1',
      } as Subscription;

      // processWebhook runs the whole body in a tx: claim persist+flush, then
      // applyWebhookEvent(event, tx) queries tx.findOne.
      txEm.findOne.mockResolvedValue(existingSub);
      txEm.flush.mockResolvedValue(undefined);

      const result = await svc.processWebhook(PaymentProvider.STRIPE, {
        provider: PaymentProvider.STRIPE,
        eventId: 'evt_1',
        eventType: 'renewed',
        providerSubscriptionId: 'sub_1',
        occurredAt: new Date(),
      });

      expect(result).toEqual({ status: 'ok' });
      // claim row was persisted and flushed, then the apply flushed too.
      expect(txEm.persist).toHaveBeenCalled();
      expect(txEm.flush).toHaveBeenCalled();
    });

    it('returns already_processed on a duplicate claim (unique violation)', async () => {
      const { em, txEm } = buildEm();
      const svc = await buildService(em);
      txEm.flush.mockRejectedValue(
        new UniqueConstraintViolationException('duplicate'),
      );

      const result = await svc.processWebhook(PaymentProvider.STRIPE, {
        provider: PaymentProvider.STRIPE,
        eventId: 'evt_dup',
        eventType: 'renewed',
        providerSubscriptionId: 'sub_1',
        occurredAt: new Date(),
      });

      expect(result).toEqual({ status: 'already_processed' });
    });

    it('creates a subscription from a purchased event carrying userId + productRef', async () => {
      const { em, txEm } = buildEm();
      const svc = await buildService(em);
      txEm.findOne.mockResolvedValue(null); // no existing subscription
      txEm.flush.mockResolvedValue(undefined);
      planService.mapProductToPlan.mockResolvedValue({ id: 'p1' });
      txEm.create.mockReturnValue({
        id: 'sub_new',
        userId: 'u1',
        planId: 'p1',
        status: SubscriptionStatus.ACTIVE,
        currentPeriodStart: new Date(),
        currentPeriodEnd: new Date(Date.now() + 86400000),
        autoRenewing: true,
        provider: PaymentProvider.STRIPE,
        providerSubscriptionId: 'sub_new',
        productRef: 'price_1',
      });

      const result = await svc.processWebhook(PaymentProvider.STRIPE, {
        provider: PaymentProvider.STRIPE,
        eventId: 'evt_new',
        eventType: 'purchased',
        providerSubscriptionId: 'sub_new',
        userId: 'u1',
        productRef: 'price_1',
        occurredAt: new Date(),
      });

      expect(result).toEqual({ status: 'ok' });
      expect(planService.mapProductToPlan).toHaveBeenCalledWith(
        PaymentProvider.STRIPE,
        'price_1',
      );
      expect(txEm.create).toHaveBeenCalled();
    });

    it('throws PAY-009 for a purchased event with no userId/productRef (no row)', async () => {
      const { em, txEm } = buildEm();
      const svc = await buildService(em);
      txEm.findOne.mockResolvedValue(null);
      txEm.flush.mockResolvedValue(undefined);

      await expect(
        svc.processWebhook(PaymentProvider.STRIPE, {
          provider: PaymentProvider.STRIPE,
          eventId: 'evt_orphan',
          eventType: 'purchased',
          providerSubscriptionId: 'sub_orphan',
          occurredAt: new Date(),
        }),
      ).rejects.toMatchObject({ code: 'PAY-009' });
    });
  });

  describe('getActiveSubscription', () => {
    it('returns DTO when active sub exists', async () => {
      const { em } = buildEm();
      const moduleRef = await Test.createTestingModule({
        providers: [
          SubscriptionService,
          { provide: EntityManager, useValue: em },
          { provide: PlanService, useValue: planService },
          ...mockPinoLoggers('SubscriptionService'),
        ],
      }).compile();
      const svc = moduleRef.get(SubscriptionService);

      const sub = {
        id: 'sub_1',
        userId: 'u1',
        planId: 'p1',
        provider: PaymentProvider.STRIPE,
        providerSubscriptionId: 'prov_sub_1',
        status: SubscriptionStatus.ACTIVE,
        currentPeriodStart: new Date(),
        currentPeriodEnd: new Date(Date.now() + 86400000),
        autoRenewing: true,
        productRef: 'price_1',
      } as Subscription;

      em.findOne.mockResolvedValue(sub);

      const result = await svc.getActiveSubscription('u1');
      expect(result).not.toBeNull();
      expect(result.status).toBe(SubscriptionStatus.ACTIVE);
    });

    it('returns null when no active sub', async () => {
      const { em } = buildEm();
      const moduleRef = await Test.createTestingModule({
        providers: [
          SubscriptionService,
          { provide: EntityManager, useValue: em },
          { provide: PlanService, useValue: planService },
          ...mockPinoLoggers('SubscriptionService'),
        ],
      }).compile();
      const svc = moduleRef.get(SubscriptionService);
      em.findOne.mockResolvedValue(null);

      const result = await svc.getActiveSubscription('u1');
      expect(result).toBeNull();
    });
  });

  describe('findAll', () => {
    it('returns all subscriptions as DTOs', async () => {
      const { em } = buildEm();
      const moduleRef = await Test.createTestingModule({
        providers: [
          SubscriptionService,
          { provide: EntityManager, useValue: em },
          { provide: PlanService, useValue: planService },
          ...mockPinoLoggers('SubscriptionService'),
        ],
      }).compile();
      const svc = moduleRef.get(SubscriptionService);

      const subs = [
        {
          id: 's1',
          userId: 'u1',
          planId: 'p1',
          provider: 'stripe',
          providerSubscriptionId: 'ps1',
          status: 'active',
          currentPeriodStart: new Date(),
          currentPeriodEnd: new Date(Date.now() + 86400000),
          autoRenewing: true,
          productRef: 'pr1',
        },
        {
          id: 's2',
          userId: 'u2',
          planId: 'p1',
          provider: 'apple',
          providerSubscriptionId: 'ps2',
          status: 'expired',
          currentPeriodStart: new Date(Date.now() - 86400000),
          currentPeriodEnd: new Date(Date.now() - 1),
          autoRenewing: false,
          productRef: 'pr2',
        },
      ] as Subscription[];

      em.find.mockResolvedValue(subs);

      const result = await svc.findAll();
      expect(result).toHaveLength(2);
      expect(result[0].id).toBe('s1');
      expect(result[1].id).toBe('s2');
    });
  });
});
