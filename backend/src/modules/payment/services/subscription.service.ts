import { Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { EntityManager, LockMode } from '@mikro-orm/postgresql';
import { UniqueConstraintViolationException } from '@mikro-orm/core';
import { AppException } from '@common/exceptions';
import { WebhookEvent } from '../entities/webhook-event.entity';
import { SubscriptionOwnershipLog } from '../entities/subscription-ownership-log.entity';
import {
  Subscription,
  subscriptionSchema,
} from '../entities/subscription.entity';
import { PaymentProvider, SubscriptionStatus } from '../enums';
import type { NormalizedSubscription } from '../interfaces';
import { PlanService } from './plan.service';
import { EntitlementService } from './entitlement.service';
import type { SubscriptionDto, PlanDto } from '../dto';
import type { NormalizedWebhookEvent } from '../interfaces';

@Injectable()
export class SubscriptionService {
  constructor(
    @InjectPinoLogger(SubscriptionService.name)
    private readonly logger: PinoLogger,
    private readonly em: EntityManager,
    private readonly planService: PlanService,
    private readonly entitlement: EntitlementService,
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
      // BEH-7: downgrading a consumed-trial purchase to a paid 'active'
      // subscription must also clear the trial flag, otherwise trialStart/
      // trialEnd get populated on the downgraded row.
      normalized.status = 'active';
      normalized.isTrial = false;
    }

    // Anti-replay: if currentPeriodEnd is already in the past, reject.
    // HIGH-26: currentPeriodEnd is null for a Lifetime (never-expiring) purchase
    // — there is no "past" to replay-check, so it always passes.
    if (
      normalized.currentPeriodEnd &&
      normalized.currentPeriodEnd <= new Date()
    ) {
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
   *
   * #50: must be called inside an open transaction (processWebhook wraps it
   * in `em.transactional`) — the PESSIMISTIC_WRITE lock below requires one.
   */
  async applyWebhookEvent(
    event: NormalizedWebhookEvent,
    em: EntityManager = this.em,
  ): Promise<SubscriptionDto | null> {
    // BEH-2/BEH-6: a no-op event type (provider test/ping or an unrecognized
    // notification) must not touch subscriptions and must not throw PAY-009. Skip
    // immediately — this also bypasses the "missing providerSubscriptionId +
    // no userId/productRef" branch so test notifications don't 503-loop.
    if (event.eventType === 'unknown') {
      return null;
    }

    // #50: re-fetch under PESSIMISTIC_WRITE (mirrors
    // SynastryWalletService.lockedWallet()) so two concurrent webhook
    // deliveries for the same (provider, providerSubscriptionId) can't both
    // read the same row and race their read-modify-write — the second
    // blocks until the first's transaction commits/rolls back, then reads
    // the up-to-date row.
    const existing = await em.findOne(
      Subscription,
      {
        provider: event.provider,
        providerSubscriptionId: event.providerSubscriptionId,
      },
      { lockMode: LockMode.PESSIMISTIC_WRITE },
    );

    if (existing) {
      return this.applyEventToSubscription(existing, event, em);
    }

    if (event.eventType === 'purchased') {
      // Stripe propagates userId via subscription metadata; create the local
      // subscription so subsequent renewal/cancel webhooks can find it.
      if (event.userId && event.productRef) {
        return this.toDto(await this.createFromWebhook(event, em));
      }
      // Apple/Google initial purchases flow through /verify, not here.
      throw new AppException('PAY-009', 503);
    }

    // F5: a transition event (renewed/canceled/refunded/expired/grace_period)
    // arrived before 'purchased'. Synthesize the subscription from the event so
    // the transition isn't silently dropped. Only synthesize when the event
    // carries enough data (userId + productRef). Otherwise the event has neither
    // a local subscription nor the data to build one (e.g. an Apple/Google
    // transition webhook — those don't carry userId/productRef, which are
    // recovered instead via /verify). Returning null lets the dedup claim commit
    // as 'already_processed' instead of throwing PAY-009, which would roll back
    // the claim and make the provider retry → 503 forever.
    if (event.userId && event.productRef) {
      const created = await this.createFromWebhook(event, em);
      return this.applyEventToSubscription(created, event, em);
    }

    return null;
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
  ): Promise<Subscription> {
    const plan = await this.planService.mapProductToPlan(
      event.provider,
      event.productRef!,
    );

    const now = event.occurredAt;
    // Prefer the period the provider actually supplied (Stripe subscription
    // events) so we don't always fall back to 30 days.
    const periodStart = event.currentPeriodStart ?? now;
    const periodEnd =
      event.currentPeriodEnd ?? this.addPeriod(now, 30 * 24 * 60 * 60 * 1000);
    const sub = em.create<Subscription>(subscriptionSchema, {
      userId: event.userId!,
      planId: plan.id,
      provider: event.provider,
      providerSubscriptionId: event.providerSubscriptionId,
      status: SubscriptionStatus.ACTIVE,
      currentPeriodStart: periodStart,
      currentPeriodEnd: periodEnd,
      autoRenewing: true,
      productRef: event.productRef,
    } as any);
    em.persist(sub);
    await em.flush();

    await this.insertOwnershipLog(em, {
      subscriptionId: sub.id,
      provider: event.provider,
      providerSubscriptionId: event.providerSubscriptionId,
      toUserId: event.userId!,
      reason: 'initial',
    }).catch((err) => this.logger.warn('Ownership log (initial) failed', err)); // non-fatal

    return sub;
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
   *
   * #51: two concurrent /payments/verify calls for the same receipt can both
   * read `existing === null` before either commits, so both take the insert
   * branch below; the second then hits the (provider, providerSubscriptionId)
   * unique constraint on flush. Mirrors the processWebhook/claimWebhookEvent
   * idempotency pattern already in this file: catch the violation and retry
   * once — the retry now finds the row the other call just committed and
   * takes the update-in-place branch instead of surfacing a raw duplicate-row
   * error to the client. `retried` bounds this to a single retry.
   */
  private async upsertFromNormalized(
    userId: string,
    normalized: NormalizedSubscription,
    plan: PlanDto,
    retried = false,
  ): Promise<SubscriptionDto> {
    try {
      return await this.em.transactional(async (tx) => {
        const existing = await tx.findOne(Subscription, {
          provider: normalized.provider,
          providerSubscriptionId: normalized.providerSubscriptionId,
        });

        const prevUserId = existing?.userId;

        if (existing) {
          // SEC-6: a subscription keyed by providerSubscriptionId already belongs
          // to a different user — reject the reassign rather than silently
          // transferring ownership. The original owner's re-verification (same
          // userId) is still allowed (idempotent).
          if (prevUserId && prevUserId !== userId) {
            throw new AppException('PAY-011', 409);
          }

          // Update in place — preserve trial start/end
          existing.status = normalized.status as SubscriptionStatus;
          existing.currentPeriodStart = normalized.currentPeriodStart;
          existing.currentPeriodEnd = normalized.currentPeriodEnd;
          existing.autoRenewing = normalized.autoRenewing;
          existing.productRef = normalized.productRef;
          existing.planId = plan.id;
          if (normalized.rawReceipt)
            existing.rawReceipt = normalized.rawReceipt;

          tx.persist(existing);
          await tx.flush();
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
    } catch (err) {
      if (err instanceof UniqueConstraintViolationException && !retried) {
        return this.upsertFromNormalized(userId, normalized, plan, true);
      }
      throw err; // surface real DB errors, or a second unexpected violation
    }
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
      case 'renewed': {
        // Compute the period length from the OLD subscription BEFORE overwriting
        // currentPeriodStart, otherwise ms collapses to ~0 for an on-time renewal
        // (occurredAt ≈ currentPeriodEnd) and the plan would expire immediately.
        const periodMs = this.subscriptionPeriodMs(sub);
        sub.status = SubscriptionStatus.ACTIVE;
        sub.currentPeriodStart = event.occurredAt;
        sub.currentPeriodEnd = this.addPeriod(event.occurredAt, periodMs);
        sub.autoRenewing = true;
        break;
      }

      case 'canceled':
        if (event.endedAt) {
          // Immediate cancellation (Stripe `customer.subscription.deleted`,
          // possibly prorated): the subscription is gone, so entitlement ends
          // now. `endedAt` is absent for a graceful `cancel_at_period_end`,
          // which keeps premium until the original period end.
          sub.status = SubscriptionStatus.EXPIRED;
          sub.currentPeriodEnd = event.endedAt;
        } else {
          // Graceful cancel_at_period_end: keep premium until period end.
          sub.autoRenewing = false;
        }
        break;

      case 'price_changed': {
        // Upgrade/downgrade: Stripe sends the new price id as `productRef`.
        // Re-map to the plan and persist so /subscription reflects the new tier.
        if (event.productRef) {
          const plan = await this.planService.mapProductToPlan(
            event.provider,
            event.productRef,
          );
          sub.planId = plan.id;
          sub.productRef = event.productRef;
        }
        break;
      }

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

      case 'unknown':
        // No-op: do not mutate the subscription (provider test/ping or an
        // unrecognized notification type). Flushed unchanged below.
        break;
    }

    await em.flush();
    return this.toDto(sub);
  }

  private addPeriod(start: Date, periodMs: number): Date {
    return new Date(start.getTime() + periodMs);
  }

  /**
   * Period length derived from the subscription's own (currentPeriodEnd -
   * currentPeriodStart). Avoids adding a field to the Plan entity / a migration.
   * Falls back to 30 days when the stored span is invalid (<0) or when
   * currentPeriodEnd is null — a Lifetime row should never reach a 'renewed'
   * webhook event (there's no renewal for a one-time purchase), but this
   * keeps the arithmetic safe rather than throwing if one somehow does.
   */
  private subscriptionPeriodMs(sub: Subscription): number {
    if (!sub.currentPeriodEnd) return 30 * 24 * 60 * 60 * 1000;
    const ms =
      sub.currentPeriodEnd.getTime() - sub.currentPeriodStart.getTime();
    return ms > 0 ? ms : 30 * 24 * 60 * 60 * 1000;
  }

  /**
   * Get active subscription for a user (null if none).
   *
   * HIGH-28: delegates to `EntitlementService.resolveActiveSubscription()` —
   * the single canonical "current subscription" selector — instead of running
   * its own `$or`/orderBy query. Previously this used a different active-window
   * definition than `EntitlementService.isPremium()`/`getTier()` (no grace
   * period) and never special-cased a `Plan.slug === 'lifetime'` row among
   * several simultaneously-active subscriptions, so this endpoint could show a
   * different "current" subscription than the one actually granting the
   * user's entitlement.
   */
  async getActiveSubscription(userId: string): Promise<SubscriptionDto | null> {
    const sub = await this.entitlement.resolveActiveSubscription(userId);
    return sub ? this.toDto(sub) : null;
  }

  async findAll(): Promise<SubscriptionDto[]> {
    // PERF-10: bound the load so this method can never scan the whole table if
    // it is ever wired to a caller. No current callers today.
    const subs = await this.em.find(
      Subscription,
      {},
      {
        limit: 100,
        orderBy: { id: 'DESC' },
      },
    );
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
