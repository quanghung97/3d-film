import { Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { EntityManager } from '@mikro-orm/postgresql';
import { UniqueConstraintViolationException } from '@mikro-orm/core';
import { AppException } from '@common/exceptions';
import { WebhookEvent } from '../entities/webhook-event.entity';
import { SubscriptionOwnershipLog } from '../entities/subscription-ownership-log.entity';
import {
  Subscription,
  subscriptionSchema,
} from '../entities/subscription.entity';
import { Plan } from '../entities/plan.entity';
import { PaymentProvider, SubscriptionStatus } from '../enums';
import type { NormalizedSubscription } from '../interfaces';
import { PlanService } from './plan.service';
import type { SubscriptionDto } from '../dto';
import type { NormalizedWebhookEvent } from '../interfaces';

@Injectable()
export class SubscriptionService {
  constructor(
    @InjectPinoLogger(SubscriptionService.name)
    private readonly logger: PinoLogger,
    private readonly em: EntityManager,
    private readonly planService: PlanService,
  ) {}

  /**
   * Verify and activate a subscription from a normalized provider result.
   * Performs product-ref cross-check, trial gate, anti-replay, and upsert.
   */
  async verifyAndActivate(
    userId: string,
    normalized: NormalizedSubscription,
    clientProductRef: string,
  ): Promise<SubscriptionDto> {
    // Product ref cross-check: receipt must match what the client sent
    if (normalized.productRef !== clientProductRef) {
      throw new AppException('PAY-004', 400);
    }

    // Trial gate: if user already consumed a trial on this provider, downgrade to active
    const consumedTrial = await this.hasConsumedTrial(
      userId,
      normalized.provider,
    );
    if (consumedTrial && normalized.isTrial) {
      normalized.status = 'active';
    }

    // Anti-replay: if currentPeriodEnd is already in the past, reject
    if (normalized.currentPeriodEnd <= new Date()) {
      throw new AppException('PAY-003', 400);
    }

    const plan = await this.planService.mapProductToPlan(
      normalized.provider,
      normalized.productRef,
    );

    return this.upsertFromNormalized(userId, normalized, plan);
  }

  /**
   * Upsert subscription from a normalized event (called by webhook).
   * Returns the SubscriptionDto or null if the subscription was not found for purchased events.
   */
  async applyWebhookEvent(
    event: NormalizedWebhookEvent,
    em: EntityManager = this.em,
  ): Promise<SubscriptionDto | null> {
    // Lock subscription row
    const existing = await em.findOne(Subscription, {
      provider: event.provider,
      providerSubscriptionId: event.providerSubscriptionId,
    });

    if (!existing) {
      if (event.eventType === 'purchased' && event.userId && event.productRef) {
        return this.createFromWebhook(event, em);
      }
      if (event.eventType === 'purchased') {
        throw new AppException('PAY-009', 503);
      }
      return null;
    }

    return this.applyEventToSubscription(existing, event, em);
  }

  /**
   * Atomic claim + apply. Inserts a webhook_event row (the claim) inside a
   * transaction; a unique violation means the event was already processed, so
   * we return early without applying. Otherwise the apply runs in the same
   * transaction, so a failed apply rolls back the claim and the provider
   * retries. Replaces the old claim-then-apply split that double-applied on
   * partial failure.
   */
  async processWebhook(
    provider: PaymentProvider,
    event: NormalizedWebhookEvent,
  ): Promise<{ status: 'ok' | 'already_processed' }> {
    try {
      await this.em.transactional(async (tx) => {
        const claim = Object.assign(new WebhookEvent(), {
          provider,
          eventId: event.eventId,
          eventType: event.eventType,
          receivedAt: new Date(),
        });
        tx.persist(claim);
        await tx.flush();
        await this.applyWebhookEvent(event, tx);
      });
      return { status: 'ok' };
    } catch (err) {
      if (err instanceof UniqueConstraintViolationException) {
        return { status: 'already_processed' };
      }
      throw err; // surface real DB errors so the provider retries
    }
  }

  /**
   * Create a subscription for a `purchased` event whose user/product were not
   * yet known to us (e.g. a Stripe checkout webhook that carries userId +
   * productRef on the subscription metadata).
   */
  private async createFromWebhook(
    event: NormalizedWebhookEvent,
    em: EntityManager,
  ): Promise<SubscriptionDto> {
    const userId = event.userId as string;
    const plan = await this.planService.mapProductToPlan(
      event.provider,
      event.productRef as string,
    );

    const now = new Date();
    const sub = em.create<Subscription>(subscriptionSchema, {
      userId,
      planId: plan.id,
      provider: event.provider,
      providerSubscriptionId: event.providerSubscriptionId,
      status: SubscriptionStatus.ACTIVE,
      currentPeriodStart: now,
      currentPeriodEnd: this.addPeriod(now, now),
      productRef: event.productRef,
      autoRenewing: true,
    } as any);
    em.persist(sub);
    await em.flush();

    await this.insertOwnershipLog(em, {
      subscriptionId: sub.id,
      provider: event.provider,
      providerSubscriptionId: event.providerSubscriptionId,
      toUserId: userId,
      reason: 'initial',
    });

    return this.toDto(sub);
  }

  /**
   * Idempotent claim: insert a webhook_event row; unique violation means already processed.
   */
  async claimWebhookEvent(
    provider: PaymentProvider,
    eventId: string,
  ): Promise<boolean> {
    try {
      const event = Object.assign(new WebhookEvent(), {
        provider,
        eventId,
        receivedAt: new Date(),
      });
      this.em.persist(event);
      await this.em.flush();
      return true;
    } catch (err) {
      if (err instanceof UniqueConstraintViolationException) {
        return false; // already processed — idempotent
      }
      throw err; // surface real DB errors (connection loss, etc.) so the provider retries
    }
  }

  /**
   * Cross-check productRef from receipt matches what the client sent.
   */
  crossCheckProductRef(receiptRef: string, clientRef: string): void {
    if (receiptRef !== clientRef) {
      throw new AppException('PAY-004', 400);
    }
  }

  /**
   * Check if a user has consumed their trial on this provider.
   */
  async hasConsumedTrial(
    userId: string,
    provider: PaymentProvider,
  ): Promise<boolean> {
    const trial = await this.em.findOne(Subscription, {
      userId,
      provider,
      trialStart: { $ne: null },
    });
    return !!trial;
  }

  /**
   * Core upsert with ownership transfer logic.
   */
  private async upsertFromNormalized(
    userId: string,
    normalized: NormalizedSubscription,
    plan: Plan,
  ): Promise<SubscriptionDto> {
    return this.em.transactional(async (tx) => {
      const existing = await tx.findOne(Subscription, {
        provider: normalized.provider,
        providerSubscriptionId: normalized.providerSubscriptionId,
      });

      const prevUserId = existing?.userId;

      if (existing) {
        // Update in place — preserve trial start/end
        existing.status = normalized.status as SubscriptionStatus;
        existing.currentPeriodStart = normalized.currentPeriodStart;
        existing.currentPeriodEnd = normalized.currentPeriodEnd;
        existing.autoRenewing = normalized.autoRenewing;
        existing.productRef = normalized.productRef;
        existing.planId = plan.id;
        if (normalized.rawReceipt) existing.rawReceipt = normalized.rawReceipt;
        if (prevUserId !== userId) {
          existing.userId = userId;
        }

        tx.persist(existing);
        await tx.flush();

        // Ownership transfer log
        if (prevUserId && prevUserId !== userId) {
          this.insertOwnershipLog(tx, {
            subscriptionId: existing.id,
            provider: normalized.provider,
            providerSubscriptionId: normalized.providerSubscriptionId,
            fromUserId: prevUserId,
            toUserId: userId,
            reason: 'transfer',
          }).catch((err) =>
            this.logger.warn('Ownership log (transfer) failed', err),
          ); // non-fatal
        }
      } else {
        const sub = tx.create<Subscription>(subscriptionSchema, {
          userId,
          planId: plan.id,
          provider: normalized.provider,
          providerSubscriptionId: normalized.providerSubscriptionId,
          status: normalized.status,
          currentPeriodStart: normalized.currentPeriodStart,
          currentPeriodEnd: normalized.currentPeriodEnd,
          trialStart: normalized.isTrial
            ? normalized.currentPeriodStart
            : undefined,
          trialEnd: normalized.isTrial
            ? normalized.currentPeriodEnd
            : undefined,
          productRef: normalized.productRef,
          autoRenewing: normalized.autoRenewing,
          rawReceipt: normalized.rawReceipt,
        } as any);
        tx.persist(sub);
        await tx.flush();

        this.insertOwnershipLog(tx, {
          subscriptionId: sub.id,
          provider: normalized.provider,
          providerSubscriptionId: normalized.providerSubscriptionId,
          toUserId: userId,
          reason: 'initial',
        }).catch((err) =>
          this.logger.warn('Ownership log (initial) failed', err),
        );
      }

      return this.toDto(
        existing ??
          (await tx.findOneOrFail(Subscription, {
            provider: normalized.provider,
            providerSubscriptionId: normalized.providerSubscriptionId,
          })),
      );
    });
  }

  private async insertOwnershipLog(
    tx: EntityManager,
    data: {
      subscriptionId?: string;
      provider: PaymentProvider;
      providerSubscriptionId: string;
      fromUserId?: string;
      toUserId?: string;
      reason: string;
    },
  ): Promise<void> {
    const ev = new SubscriptionOwnershipLog();
    Object.assign(ev, {
      subscriptionId: data.subscriptionId,
      provider: data.provider,
      providerSubscriptionId: data.providerSubscriptionId,
      fromUserId: data.fromUserId,
      toUserId: data.toUserId,
      reason: data.reason,
      occurredAt: new Date(),
    });
    tx.persist(ev);
    await tx.flush();
  }

  /**
   * Apply a normalized webhook event type to an existing subscription.
   */
  private async applyEventToSubscription(
    sub: Subscription,
    event: NormalizedWebhookEvent,
    em: EntityManager = this.em,
  ): Promise<SubscriptionDto> {
    const eventType = event.eventType;

    switch (eventType) {
      case 'renewed':
        sub.status = SubscriptionStatus.ACTIVE;
        sub.currentPeriodStart = event.occurredAt;
        sub.currentPeriodEnd = this.addPeriod(
          sub.currentPeriodEnd,
          sub.currentPeriodStart,
        );
        sub.autoRenewing = true;
        break;

      case 'canceled':
        sub.autoRenewing = false;
        break;

      case 'refunded': {
        sub.status = SubscriptionStatus.EXPIRED;
        sub.refundReason = event.refund?.reason ?? 'refund';
        sub.refundedAt = event.refund?.at ?? new Date();
        sub.currentPeriodEnd = event.occurredAt;
        break;
      }

      case 'expired':
        sub.status = SubscriptionStatus.EXPIRED;
        break;

      case 'grace_period':
        sub.status = SubscriptionStatus.PAST_DUE;
        break;
    }

    await em.flush();
    return this.toDto(sub);
  }

  private addPeriod(currentEnd: Date, newStart: Date): Date {
    const ms = currentEnd.getTime() - newStart.getTime();
    return new Date(Date.now() + (ms > 0 ? ms : 30 * 24 * 60 * 60 * 1000));
  }

  /**
   * Get active subscription for a user (null if none).
   */
  async getActiveSubscription(userId: string): Promise<SubscriptionDto | null> {
    const sub = await this.em.findOne(
      Subscription,
      {
        userId,
        status: {
          $in: [
            SubscriptionStatus.ACTIVE,
            SubscriptionStatus.TRIALING,
            SubscriptionStatus.PAST_DUE,
          ],
        },
      },
      { orderBy: { currentPeriodEnd: 'DESC' } },
    );
    return sub ? this.toDto(sub) : null;
  }

  async findAll(): Promise<SubscriptionDto[]> {
    const subs = await this.em.find(Subscription, {});
    return subs.map((s) => this.toDto(s));
  }

  private toDto(sub: Subscription): SubscriptionDto {
    return {
      id: sub.id,
      userId: sub.userId,
      planId: sub.planId,
      provider: sub.provider,
      providerSubscriptionId: sub.providerSubscriptionId,
      status: sub.status,
      currentPeriodStart: sub.currentPeriodStart,
      currentPeriodEnd: sub.currentPeriodEnd,
      autoRenewing: sub.autoRenewing,
      productRef: sub.productRef,
    };
  }
}
