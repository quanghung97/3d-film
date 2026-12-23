import { Inject, Injectable, Optional } from '@nestjs/common';
import { LockMode } from '@mikro-orm/core';
import { EntityManager } from '@mikro-orm/postgresql';
import { createHash, createHmac, randomUUID } from 'crypto';

import type { AppConfig } from '@/config/app.config';
import { AppException } from '@common/exceptions';
import {
  SYNASTRY_ENTITLEMENT_TRANSITION,
  type SynastryEntitlementTransition,
} from '@common/security/synastry-entitlement-transition';

import { PaymentGatewayRegistry } from '../adapters/payment-gateway.registry';
import { isStoreProductId } from '../constants';
import type { StoreClaimDto, StoreClaimResultDto } from '../dto';
import { Subscription } from '../entities/subscription.entity';
import { SubscriptionLineage } from '../entities/subscription-lineage.entity';
import { SubscriptionGoogleTokenAlias } from '../entities/subscription-google-token-alias.entity';
import { SubscriptionOwnershipEvent } from '../entities/subscription-ownership-event.entity';
import { WebhookEvent } from '../entities/webhook-event.entity';
import {
  SubscriptionTransactionEvent,
  type StoreNormalizedState,
} from '../entities/subscription-transaction-event.entity';
import { StorePaymentProvider, SubscriptionStatus } from '../enums';
import type {
  NormalizedWebhookEvent,
  VerifiedStoreSubscription,
} from '../interfaces';
import { EntitlementService } from './entitlement.service';
import { PaymentStateService } from './payment-state.service';
import { PlanService } from './plan.service';

/**
 * Stand-in fingerprint for a `manual_release` audit row whose lineage has no
 * verified projection to cite. `store_snapshot_hash` is `varchar(64)` NOT NULL
 * and every real value is a SHA-256 hex digest, so this deliberately
 * non-hex-width marker can never collide with one.
 */
const MANUAL_RELEASE_SNAPSHOT_HASH = 'manual_release';

@Injectable()
export class StoreClaimService {
  constructor(
    private readonly em: EntityManager,
    private readonly registry: PaymentGatewayRegistry,
    private readonly planService: PlanService,
    private readonly paymentState: PaymentStateService,
    private readonly entitlement: EntitlementService,
    @Optional() @Inject('APP_CONFIG') private readonly config?: AppConfig,
    @Optional()
    @Inject(SYNASTRY_ENTITLEMENT_TRANSITION)
    private readonly synastryTransition?: SynastryEntitlementTransition,
  ) {}

  async claim(
    userId: string,
    dto: StoreClaimDto,
  ): Promise<StoreClaimResultDto> {
    this.assertStoreClaim(dto);

    const adapter = this.registry.resolveStore(dto.provider);
    const verify = adapter.verifyStorePurchase ?? adapter.verifyPurchase;
    if (!verify) {
      throw new AppException('PAY-001', 400);
    }

    const snapshot = (await verify.call(adapter, {
      receiptData: dto.receiptData,
      productRef: dto.productRef,
      orderId: dto.orderId,
    })) as VerifiedStoreSubscription;
    this.assertVerifiedSnapshot(dto, snapshot);

    const lockingGoogleTokenAliases = this.googleTokenAliases(snapshot);
    const { subscription, affectedOwnerIds, attribution } =
      await this.retryUniqueClaimConflict(() =>
        this.em.transactional(async (tx) => {
          const existingLockingGoogleTokenAliases =
            lockingGoogleTokenAliases.length
              ? await tx.find(SubscriptionGoogleTokenAlias, {
                  purchaseTokenHash: {
                    $in: lockingGoogleTokenAliases.map(
                      (alias) => alias.purchaseTokenHash,
                    ),
                  },
                })
              : [];
          const aliasLineageIds = existingLockingGoogleTokenAliases.map(
            (alias) => {
              const aliasLineageId = this.aliasLineageId(alias.lineageId);
              if (!aliasLineageId) {
                throw new AppException('PAY-001', 400);
              }
              return aliasLineageId;
            },
          );
          const lockedAliasLineages: SubscriptionLineage[] = [];
          for (const aliasLineageId of [...new Set(aliasLineageIds)].sort()) {
            const lockedAliasLineage = await tx.findOne(
              SubscriptionLineage,
              { id: aliasLineageId },
              { lockMode: LockMode.PESSIMISTIC_WRITE },
            );
            if (!lockedAliasLineage) {
              throw new AppException('PAY-001', 400);
            }
            lockedAliasLineages.push(lockedAliasLineage);
          }
          if (lockedAliasLineages.length > 1) {
            throw new AppException('PAY-001', 400);
          }
          const lockedAliasLineage = lockedAliasLineages[0] ?? null;
          let lineage =
            lockedAliasLineage ??
            (await tx.findOne(
              SubscriptionLineage,
              {
                provider: snapshot.provider,
                providerLineageKey: snapshot.providerLineageKey,
              },
              { lockMode: LockMode.PESSIMISTIC_WRITE },
            ));
          if (!lineage) {
            lineage = tx.create(SubscriptionLineage, {
              id: randomUUID(),
              provider: snapshot.provider,
              providerLineageKey: snapshot.providerLineageKey,
            } as any);
            // Flush the new identity before the Google Store read. This makes
            // the row lock real, so concurrent first claims serialize on the
            // same lineage instead of only sharing an in-memory entity.
            tx.persist(lineage);
            await tx.flush();
            const lockedLineage = await tx.findOne(
              SubscriptionLineage,
              { id: lineage.id },
              { lockMode: LockMode.PESSIMISTIC_WRITE },
            );
            if (!lockedLineage) {
              throw new AppException('PAY-001', 503);
            }
            lineage = lockedLineage;
          }

          let claimSnapshot = snapshot;
          if (snapshot.provider === StorePaymentProvider.GOOGLE) {
            const refetch = adapter.refetchStoreSubscription;
            if (!refetch) {
              throw new AppException('PAY-001', 503);
            }
            const freshSnapshot = await refetch.call(adapter, dto.receiptData);
            if (!freshSnapshot) {
              throw new AppException('PAY-003', 409);
            }
            this.assertVerifiedSnapshot(dto, freshSnapshot);
            await this.assertWebhookSnapshotMatchesLineage(
              tx,
              lineage,
              freshSnapshot,
            );
            claimSnapshot = freshSnapshot;
          }

          const persisted: unknown[] = [];
          const googleTokenAliases = this.googleTokenAliases(claimSnapshot);
          const existingGoogleTokenAliases = googleTokenAliases.length
            ? await tx.find(SubscriptionGoogleTokenAlias, {
                purchaseTokenHash: {
                  $in: googleTokenAliases.map(
                    (alias) => alias.purchaseTokenHash,
                  ),
                },
              })
            : [];
          const aliasesByHash = new Map(
            existingGoogleTokenAliases.map((alias) => [
              alias.purchaseTokenHash,
              alias,
            ]),
          );
          const seenAt = new Date();
          for (const alias of googleTokenAliases) {
            const existingAlias = aliasesByHash.get(alias.purchaseTokenHash);
            if (existingAlias) {
              existingAlias.lineageId = lineage.id;
              existingAlias.lastSeenAt = seenAt;
              if (alias.isCurrent) {
                existingAlias.lastSeenAsCurrentAt = seenAt;
              }
              persisted.push(existingAlias);
              continue;
            }

            persisted.push(
              tx.create(SubscriptionGoogleTokenAlias, {
                lineageId: lineage.id,
                purchaseTokenHash: alias.purchaseTokenHash,
                purchaseToken: alias.purchaseToken,
                firstSeenAt: seenAt,
                lastSeenAt: seenAt,
                lastSeenAsCurrentAt: alias.isCurrent ? seenAt : undefined,
              } as any),
            );
          }

          // Subscription.lineageId is a composite m:1 relation (joinColumns:
          // ['lineage_id', 'provider']) — a bare scalar here makes MikroORM
          // build an anonymous composite-type comparison, which Postgres
          // rejects. Filter by the full referenced key instead.
          // Locked like the webhook path's equivalent read (:432-436) — the
          // lineage lock plus UNIQUE (lineage_id) serializes this in practice,
          // but that asymmetry was implicit; make it explicit.
          const projection = await tx.findOne(
            Subscription,
            {
              lineageId: { id: lineage.id, provider: lineage.provider },
            },
            { lockMode: LockMode.PESSIMISTIC_WRITE },
          );
          let comparison = projection
            ? this.compareVerifiedStoreSnapshot(projection, claimSnapshot)
            : 'applied';
          // A transaction-only Apple proof cannot describe renewal preferences.
          // For the exact retained transaction/period, authenticate ownership but
          // preserve the projection (including revocation and webhook state).
          const retainedAppleTransaction =
            projection &&
            claimSnapshot.provider === StorePaymentProvider.APPLE &&
            lineage.providerLineageKey === claimSnapshot.providerLineageKey &&
            Boolean(claimSnapshot.latestTransactionId) &&
            !claimSnapshot.revokedAt &&
            projection.storeSnapshotAt &&
            claimSnapshot.storeSnapshotAt &&
            claimSnapshot.storeSnapshotAt <= projection.storeSnapshotAt &&
            projection.latestTransactionId ===
              claimSnapshot.latestTransactionId &&
            projection.currentProductId === claimSnapshot.currentProductId &&
            projection.currentPeriodStart?.getTime() ===
              claimSnapshot.currentPeriodStart.getTime() &&
            projection.currentPeriodEnd?.getTime() ===
              claimSnapshot.currentPeriodEnd.getTime();
          if (retainedAppleTransaction) comparison = 'noop';
          if (comparison === 'conflict') {
            const refetch = adapter.refetchStoreSubscription;
            if (!refetch) {
              throw new AppException('PAY-001', 503);
            }
            const freshSnapshot = await refetch.call(
              adapter,
              claimSnapshot.providerLineageKey,
            );
            if (!freshSnapshot) {
              throw new AppException('PAY-001', 503);
            }
            this.assertVerifiedSnapshot(dto, freshSnapshot);
            await this.assertWebhookSnapshotMatchesLineage(
              tx,
              lineage,
              freshSnapshot,
            );
            claimSnapshot = freshSnapshot;
            comparison = this.compareVerifiedStoreSnapshot(
              projection!,
              claimSnapshot,
            );
            if (comparison === 'conflict') {
              throw new AppException('PAY-001', 503);
            }
          }
          const priorOwnerId = this.ownerId(lineage.currentOwnerUserId);
          // A pure ownership claim onto an unowned lineage must not be gated
          // by snapshot recency (C3) — freshness protects the retained
          // projection from being overwritten by older data, it must not
          // veto binding ownership after account deletion. A lineage with a
          // live owner keeps today's freshness gate unchanged.
          if (comparison === 'stale' && priorOwnerId) {
            throw new AppException('PAY-001', 503);
          }
          const markerAdvanced =
            comparison === 'noop' &&
            !retainedAppleTransaction &&
            projection &&
            this.advanceAppleSnapshotMarker(projection, claimSnapshot);
          const priorEntitling = projection?.isEntitling === true;
          const isSameOwner = priorOwnerId === userId;
          // Automatic binding only onto an unowned lineage. A live owner is
          // never displaced automatically, even when this lineage no longer
          // entitles them (CR-20260929-strict-purchase-ownership).
          if (priorOwnerId && !isSameOwner) {
            throw new AppException('PAY-002', 409);
          }

          const ownershipChanged =
            !priorOwnerId &&
            (retainedAppleTransaction
              ? projection.isEntitling
              : claimSnapshot.isEntitling) === true;
          if (ownershipChanged) {
            lineage.currentOwnerUserId = userId;
          }

          const latestOwnerId = this.ownerId(lineage.currentOwnerUserId);
          const shouldApply = comparison === 'applied';

          let resolvedProjection = projection;
          if (ownershipChanged || !projection) {
            persisted.push(lineage);
          }
          if (markerAdvanced) {
            persisted.push(projection);
          }

          if (shouldApply) {
            const yearlyRenewalPeriodStart = this.yearlyRenewalPeriod(
              projection,
              claimSnapshot,
            );
            const verifiedEventType = this.eventType(projection, claimSnapshot);
            const plan = await this.planService.mapProductToPlan(
              claimSnapshot.provider as any,
              claimSnapshot.currentProductId,
            );
            const state = this.toNormalizedState(claimSnapshot);
            resolvedProjection =
              projection ?? tx.create(Subscription, {} as any);
            Object.assign(resolvedProjection, {
              userId: latestOwnerId ?? priorOwnerId ?? userId,
              planId: plan.id,
              provider: claimSnapshot.provider,
              providerSubscriptionId: claimSnapshot.providerSubscriptionId,
              status: claimSnapshot.status,
              currentPeriodStart: claimSnapshot.currentPeriodStart,
              currentPeriodEnd: claimSnapshot.currentPeriodEnd,
              trialStart: claimSnapshot.isTrial
                ? claimSnapshot.currentPeriodStart
                : (projection?.trialStart ?? null),
              trialEnd: claimSnapshot.isTrial
                ? claimSnapshot.currentPeriodEnd
                : null,
              productRef: claimSnapshot.currentProductId,
              autoRenewing: claimSnapshot.autoRenewing,
              lineageId: lineage.id,
              currentProductId: claimSnapshot.currentProductId,
              billingPeriod: claimSnapshot.billingPeriod,
              pendingProductId: claimSnapshot.pendingProductId,
              pendingEffectiveAt: claimSnapshot.pendingEffectiveAt,
              latestTransactionId: claimSnapshot.latestTransactionId,
              storeSnapshotAt: claimSnapshot.storeSnapshotAt,
              storeSnapshotId: claimSnapshot.storeSnapshotId,
              storeSnapshotHash: claimSnapshot.storeSnapshotHash,
              isEntitling: claimSnapshot.isEntitling,
              revokedAt: claimSnapshot.revokedAt,
              revocationReason: claimSnapshot.revocationReason,
            });
            if (this.synastryTransition) {
              await this.synastryTransition.apply(tx, {
                previousOwnerId: priorOwnerId,
                previousEntitling: priorEntitling,
                nextOwnerId: latestOwnerId ?? priorOwnerId ?? userId,
                nextEntitling: claimSnapshot.isEntitling === true,
                lineageId: lineage.id,
                ...(yearlyRenewalPeriodStart
                  ? { yearlyRenewalPeriodStart }
                  : {}),
              });
            }
            persisted.push(resolvedProjection);
            persisted.push(
              tx.create(SubscriptionTransactionEvent, {
                lineageId: lineage.id,
                storeSnapshotHash: claimSnapshot.storeSnapshotHash,
                storeSnapshotAt: claimSnapshot.storeSnapshotAt,
                storeSnapshotId: claimSnapshot.storeSnapshotId,
                eventType: verifiedEventType,
                latestTransactionId: claimSnapshot.latestTransactionId,
                normalizedState: state,
                inAppOwnershipType: claimSnapshot.inAppOwnershipType,
              } as any),
            );
          }

          if (ownershipChanged) {
            // ownershipChanged only fires for an unowned lineage (see the
            // gate above), so `initial_claim` is the only automatic
            // ownership event now; `ownership_transfer` is never emitted by
            // this claim path (CR-20260929-strict-purchase-ownership).
            persisted.push(
              tx.create(SubscriptionOwnershipEvent, {
                lineageId: lineage.id,
                toUserId: userId,
                eventType: 'initial_claim',
                storeSnapshotId: claimSnapshot.storeSnapshotId,
                storeSnapshotHash: claimSnapshot.storeSnapshotHash,
              } as any),
            );
          }

          if (persisted.length > 0) {
            tx.persist(persisted as any);
            await tx.flush();
          }

          const environment = snapshot.verifiedPurchaseEnvironment;
          const verifiedPurchaseEnvironment =
            (environment === 'production' || environment === 'sandbox') &&
            environment === claimSnapshot.verifiedPurchaseEnvironment
              ? environment
              : null;
          // Only attribute the exact direct proof, not a newer projection or
          // another Store order observed by Google's under-lock refetch.
          const matchesPurchase =
            verifiedPurchaseEnvironment !== null &&
            snapshot.isEntitling &&
            snapshot.status === 'active' &&
            snapshot.latestTransactionId ===
              claimSnapshot.latestTransactionId &&
            snapshot.currentProductId === claimSnapshot.currentProductId &&
            snapshot.isTrial === claimSnapshot.isTrial &&
            claimSnapshot.isEntitling &&
            claimSnapshot.status === 'active' &&
            claimSnapshot.currentPeriodStart.getTime() ===
              snapshot.currentPeriodStart.getTime() &&
            claimSnapshot.currentPeriodEnd.getTime() ===
              snapshot.currentPeriodEnd.getTime() &&
            resolvedProjection?.isEntitling === true &&
            resolvedProjection.status === SubscriptionStatus.ACTIVE &&
            resolvedProjection.latestTransactionId ===
              snapshot.latestTransactionId &&
            resolvedProjection.currentProductId === snapshot.currentProductId &&
            resolvedProjection.currentPeriodStart.getTime() ===
              snapshot.currentPeriodStart.getTime() &&
            resolvedProjection.currentPeriodEnd?.getTime() ===
              snapshot.currentPeriodEnd.getTime();
          return {
            subscription: resolvedProjection!,
            attribution: {
              verifiedPurchaseEnvironment,
              verifiedPurchaseEventId: matchesPurchase
                ? createHash('sha256')
                    .update(
                      `astara:purchase:${snapshot.provider}:${snapshot.latestTransactionId}`,
                    )
                    .digest('hex')
                : null,
            },
            affectedOwnerIds: [priorOwnerId, latestOwnerId].filter(
              (ownerId): ownerId is string => Boolean(ownerId),
            ),
          };
        }),
      );

    await Promise.all(
      [...new Set(affectedOwnerIds)].map((ownerId) =>
        this.entitlement.invalidate(ownerId),
      ),
    );

    const paymentSnapshot = await this.paymentState.getSnapshot(
      userId,
      subscription.id,
    );
    const active = paymentSnapshot.subscription;
    const matchesResponse =
      paymentSnapshot.entitlement.plan === 'pro' &&
      active?.provider === snapshot.provider &&
      active.status === 'active' &&
      active.currentProductId === snapshot.currentProductId &&
      active.currentPeriodStart === snapshot.currentPeriodStart.toISOString() &&
      active.currentPeriodEnd === snapshot.currentPeriodEnd.toISOString() &&
      active.isTrial === snapshot.isTrial;
    return {
      ...this.toSubscriptionDto(subscription, userId),
      snapshot: paymentSnapshot,
      verifiedPurchaseEnvironment: attribution.verifiedPurchaseEnvironment,
      verifiedPurchaseEventId: matchesResponse
        ? attribution.verifiedPurchaseEventId
        : null,
    };
  }

  /**
   * Manual recovery step 1 of 2 (CR-20260929-strict-purchase-ownership).
   * Detaches a lineage from its current owner so a different, still-existing
   * account can claim it through the ordinary verified restore path — this
   * method never binds a lineage to an account itself. Service-method only,
   * with NO controller route: no admin authorization/RolesGuard exists in
   * this codebase yet (see AdminModule/FailedJobsController), so exposing
   * this over HTTP would let any authenticated user detach someone else's
   * purchase and restore it to their own account.
   */
  async releaseLineageOwner(lineageId: string): Promise<void> {
    const priorOwnerId = await this.em.transactional(async (tx) => {
      const lineage = await tx.findOne(
        SubscriptionLineage,
        { id: lineageId },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      );
      if (!lineage) {
        throw new AppException('PAY-001', 404);
      }

      const ownerId = this.ownerId(lineage.currentOwnerUserId);
      if (!ownerId) {
        return undefined;
      }

      // Locked like the claim path's equivalent read — a release and a
      // concurrent claim must not interleave on the same projection.
      const projection = await tx.findOne(
        Subscription,
        { lineageId: { id: lineage.id, provider: lineage.provider } },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      );

      lineage.currentOwnerUserId = null as any;
      tx.persist([
        lineage,
        tx.create(SubscriptionOwnershipEvent, {
          lineageId: lineage.id,
          fromUserId: ownerId,
          toUserId: null,
          eventType: 'manual_release',
          // Both columns are NOT NULL, and an owned lineage can legitimately
          // have no projection: the C3 path binds ownership from a stale
          // snapshot without applying it, so nothing is written. Fall back to
          // an explicit marker instead of letting the insert fail.
          storeSnapshotId: projection?.storeSnapshotId ?? 'manual_release',
          storeSnapshotHash:
            projection?.storeSnapshotHash ?? MANUAL_RELEASE_SNAPSHOT_HASH,
        } as any),
      ]);
      await tx.flush();

      return ownerId;
    });

    // Never call invalidate(undefined) here — that clears the WHOLE cache.
    if (priorOwnerId) {
      await this.entitlement.invalidate(priorOwnerId);
    }
  }

  /**
   * Claims an authenticated provider signal and applies its freshly refetched
   * Store snapshot as one transaction. Notification fields are never state.
   */
  async processStoreWebhook(
    provider: StorePaymentProvider,
    event: NormalizedWebhookEvent,
    refetch: () => Promise<VerifiedStoreSubscription | null>,
  ): Promise<{
    status:
      | 'ok'
      | 'already_processed'
      | 'ignored_stale'
      | 'ignored_noop'
      | 'ignored_no_lineage';
  }> {
    try {
      const result = await this.em.transactional(async (tx) => {
        const webhookEvent = tx.create(WebhookEvent, {
          provider,
          eventId: event.eventId,
          eventType: event.eventType,
          receivedAt: new Date(),
        } as any);
        tx.persist(webhookEvent);
        // Detect a duplicate before any Store refetch or projection mutation.
        await tx.flush();

        if (event.eventType === 'unknown' || !event.providerSubscriptionId) {
          return this.finishWebhookEvent(
            tx,
            webhookEvent,
            event,
            'ignored_noop',
          );
        }

        const lineage = await this.findWebhookLineage(tx, provider, event);
        if (!lineage) {
          // C6: an orphaned first purchase (verify failed after Apple already
          // charged the user) must not be silently swallowed. Apple's webhook
          // already carries a verified signed transaction — evidence strong
          // enough to create the lineage from, with zero extra outbound calls.
          // Google's RTDN carries only an opaque purchase-token reference, not
          // a verified snapshot, so there is no equivalent evidence here; leave
          // its orphan case as `ignored_no_lineage`, unchanged.
          if (provider === StorePaymentProvider.APPLE) {
            const orphanSnapshot = await refetch();
            if (orphanSnapshot) {
              this.assertWebhookSnapshot(provider, orphanSnapshot);
              return this.recoverOrphanedAppleLineage(
                tx,
                webhookEvent,
                event,
                orphanSnapshot,
              );
            }
          }
          return this.finishWebhookEvent(
            tx,
            webhookEvent,
            event,
            'ignored_no_lineage',
          );
        }

        let snapshot = await refetch();
        if (!snapshot) {
          return this.finishWebhookEvent(
            tx,
            webhookEvent,
            event,
            'ignored_noop',
          );
        }
        this.assertWebhookSnapshot(provider, snapshot);
        await this.assertWebhookSnapshotMatchesLineage(tx, lineage, snapshot);

        const projection = await tx.findOne(
          Subscription,
          { lineageId: { id: lineage.id, provider: lineage.provider } },
          { lockMode: LockMode.PESSIMISTIC_WRITE },
        );
        if (!projection) {
          return this.finishWebhookEvent(
            tx,
            webhookEvent,
            event,
            'ignored_no_lineage',
            lineage,
            snapshot,
          );
        }

        let outcome = await this.applyVerifiedStoreSnapshot(
          tx,
          lineage,
          projection,
          snapshot,
        );
        if (outcome === 'conflict') {
          // Equal Apple signed markers with a different canonical state are not
          // arrival-order data. Refetch once; an unresolved conflict must roll
          // back the event claim so the provider can retry.
          snapshot = await refetch();
          if (!snapshot) {
            throw new AppException('PAY-001', 503);
          }
          this.assertWebhookSnapshot(provider, snapshot);
          await this.assertWebhookSnapshotMatchesLineage(tx, lineage, snapshot);
          outcome = await this.applyVerifiedStoreSnapshot(
            tx,
            lineage,
            projection,
            snapshot,
          );
          if (outcome === 'conflict') {
            throw new AppException('PAY-001', 503);
          }
        }

        const webhookOutcome =
          outcome === 'applied'
            ? 'applied'
            : outcome === 'stale'
              ? 'ignored_stale'
              : 'ignored_noop';
        if (snapshot) {
          await this.syncGoogleTokenAliases(tx, lineage, snapshot);
        }
        return this.finishWebhookEvent(
          tx,
          webhookEvent,
          event,
          webhookOutcome,
          lineage,
          snapshot ?? undefined,
          outcome === 'applied'
            ? this.ownerId(lineage.currentOwnerUserId)
            : undefined,
        );
      });

      if (result.ownerId) {
        await this.entitlement.invalidate(result.ownerId);
      }
      return { status: result.outcome === 'applied' ? 'ok' : result.outcome };
    } catch (error) {
      if (this.isWebhookDuplicate(error)) {
        return { status: 'already_processed' };
      }
      if (error instanceof AppException) {
        throw error;
      }
      // A database failure must roll back the event claim so the provider can
      // retry instead of seeing a committed duplicate.
      throw new AppException('PAY-001', 503);
    }
  }

  /**
   * C6: creates the lineage and its projection straight from a verified Apple
   * webhook snapshot when no lineage exists yet (the client's `verify` call
   * failed after Apple already charged the user). The lineage is created
   * UNOWNED — a webhook must never set `current_owner_user_id`; the next
   * legitimate restore binds it through the existing unowned-claim path.
   * Reuses the 'applied' outcome (no new CHECK-constrained value) because the
   * lineage genuinely is created and applied here, same as a normal claim.
   */
  private async recoverOrphanedAppleLineage(
    tx: EntityManager,
    webhookEvent: WebhookEvent,
    event: NormalizedWebhookEvent,
    snapshot: VerifiedStoreSubscription,
  ): Promise<{
    outcome: NonNullable<WebhookEvent['outcome']>;
    ownerId?: string;
  }> {
    const lineage = tx.create(SubscriptionLineage, {
      id: randomUUID(),
      provider: snapshot.provider,
      providerLineageKey: snapshot.providerLineageKey,
    } as any);
    // Flush before re-reading FOR UPDATE, same as a fresh claim — the lock
    // must be real, not only held on an in-memory entity.
    tx.persist(lineage);
    await tx.flush();
    const lockedLineage = await tx.findOne(
      SubscriptionLineage,
      { id: lineage.id },
      { lockMode: LockMode.PESSIMISTIC_WRITE },
    );
    if (!lockedLineage) {
      throw new AppException('PAY-001', 503);
    }

    const plan = await this.planService.mapProductToPlan(
      snapshot.provider as any,
      snapshot.currentProductId,
    );
    const projection = tx.create(Subscription, {
      planId: plan.id,
      provider: snapshot.provider,
      providerSubscriptionId: snapshot.providerSubscriptionId,
      status: snapshot.status,
      currentPeriodStart: snapshot.currentPeriodStart,
      currentPeriodEnd: snapshot.currentPeriodEnd,
      trialStart: snapshot.isTrial ? snapshot.currentPeriodStart : null,
      trialEnd: snapshot.isTrial ? snapshot.currentPeriodEnd : null,
      productRef: snapshot.currentProductId,
      autoRenewing: snapshot.autoRenewing,
      lineageId: lockedLineage.id,
      currentProductId: snapshot.currentProductId,
      billingPeriod: snapshot.billingPeriod,
      pendingProductId: snapshot.pendingProductId,
      pendingEffectiveAt: snapshot.pendingEffectiveAt,
      latestTransactionId: snapshot.latestTransactionId,
      storeSnapshotAt: snapshot.storeSnapshotAt,
      storeSnapshotId: snapshot.storeSnapshotId,
      storeSnapshotHash: snapshot.storeSnapshotHash,
      isEntitling: snapshot.isEntitling,
      revokedAt: snapshot.revokedAt,
      revocationReason: snapshot.revocationReason,
    } as any);

    tx.persist([
      projection,
      tx.create(SubscriptionTransactionEvent, {
        lineageId: lockedLineage.id,
        storeSnapshotHash: snapshot.storeSnapshotHash,
        storeSnapshotAt: snapshot.storeSnapshotAt,
        storeSnapshotId: snapshot.storeSnapshotId,
        eventType: 'purchase',
        latestTransactionId: snapshot.latestTransactionId,
        normalizedState: this.toNormalizedState(snapshot),
        inAppOwnershipType: snapshot.inAppOwnershipType,
      } as any),
    ] as any);

    return this.finishWebhookEvent(
      tx,
      webhookEvent,
      event,
      'applied',
      lockedLineage,
      snapshot,
    );
  }

  private async findWebhookLineage(
    tx: EntityManager,
    provider: StorePaymentProvider,
    event: NormalizedWebhookEvent,
  ): Promise<SubscriptionLineage | null> {
    if (provider === StorePaymentProvider.GOOGLE) {
      const purchaseTokenHash = this.googlePurchaseTokenHash(
        event.providerSubscriptionId,
      );
      const existingAliases = await tx.find(SubscriptionGoogleTokenAlias, {
        purchaseTokenHash,
      });
      const lineageIds = [
        ...new Set(
          existingAliases
            .map((alias) => this.aliasLineageId(alias.lineageId))
            .filter((id): id is string => Boolean(id)),
        ),
      ].sort();
      if (lineageIds.length > 1) {
        // Do not acknowledge an authenticated RTDN when its verified token
        // aliases point at conflicting durable lineages. Throwing rolls back
        // the event claim, preserving the provider's retry opportunity.
        throw new AppException('PAY-001', 503);
      }
      if (lineageIds.length === 1) {
        const lineage = await tx.findOne(
          SubscriptionLineage,
          { id: lineageIds[0] },
          { lockMode: LockMode.PESSIMISTIC_WRITE },
        );
        if (!lineage) {
          throw new AppException('PAY-001', 503);
        }
        return lineage;
      }

      return tx.findOne(
        SubscriptionLineage,
        {
          provider,
          providerLineageKey: purchaseTokenHash,
        },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      );
    }

    return tx.findOne(
      SubscriptionLineage,
      {
        provider,
        providerLineageKey: event.providerSubscriptionId,
      },
      { lockMode: LockMode.PESSIMISTIC_WRITE },
    );
  }

  private async assertWebhookSnapshotMatchesLineage(
    tx: EntityManager,
    lineage: SubscriptionLineage,
    snapshot: VerifiedStoreSubscription,
  ): Promise<void> {
    if (snapshot.provider !== lineage.provider) {
      throw new AppException('PAY-001', 503);
    }
    if (snapshot.provider !== StorePaymentProvider.GOOGLE) {
      if (snapshot.providerLineageKey !== lineage.providerLineageKey) {
        throw new AppException('PAY-001', 503);
      }
      return;
    }

    const aliases = this.googleTokenAliases(snapshot);
    const existingAliases = aliases.length
      ? await tx.find(SubscriptionGoogleTokenAlias, {
          purchaseTokenHash: {
            $in: aliases.map((alias) => alias.purchaseTokenHash),
          },
        })
      : [];
    const lineageIds = [
      ...new Set(
        existingAliases
          .map((alias) => this.aliasLineageId(alias.lineageId))
          .filter((id): id is string => Boolean(id)),
      ),
    ].sort();
    if (
      lineageIds.length > 1 ||
      (lineageIds.length === 1 && lineageIds[0] !== lineage.id)
    ) {
      throw new AppException('PAY-001', 503);
    }
  }

  /**
   * A freshly applied Google snapshot can reveal a successor purchase token.
   * Persist that verified alias while the lineage is locked so delayed RTDNs
   * for either token resolve to the same durable lineage.
   */
  private async syncGoogleTokenAliases(
    tx: EntityManager,
    lineage: SubscriptionLineage,
    snapshot: VerifiedStoreSubscription,
  ): Promise<void> {
    const aliases = this.googleTokenAliases(snapshot);
    if (aliases.length === 0) return;

    const existingAliases = await tx.find(SubscriptionGoogleTokenAlias, {
      purchaseTokenHash: {
        $in: aliases.map((alias) => alias.purchaseTokenHash),
      },
    });
    const aliasesByHash = new Map(
      existingAliases.map((alias) => [alias.purchaseTokenHash, alias]),
    );
    const seenAt = new Date();
    const persisted: SubscriptionGoogleTokenAlias[] = [];

    for (const alias of aliases) {
      const existing = aliasesByHash.get(alias.purchaseTokenHash);
      if (existing) {
        if (this.aliasLineageId(existing.lineageId) !== lineage.id) {
          throw new AppException('PAY-001', 400);
        }
        existing.lastSeenAt = seenAt;
        if (alias.isCurrent) {
          existing.lastSeenAsCurrentAt = seenAt;
        }
        persisted.push(existing);
        continue;
      }

      persisted.push(
        tx.create(SubscriptionGoogleTokenAlias, {
          lineageId: lineage.id,
          purchaseTokenHash: alias.purchaseTokenHash,
          purchaseToken: alias.purchaseToken,
          firstSeenAt: seenAt,
          lastSeenAt: seenAt,
          lastSeenAsCurrentAt: alias.isCurrent ? seenAt : undefined,
        } as any),
      );
    }

    tx.persist(persisted);
  }

  private async applyVerifiedStoreSnapshot(
    tx: EntityManager,
    lineage: SubscriptionLineage,
    projection: Subscription,
    snapshot: VerifiedStoreSubscription,
  ): Promise<'applied' | 'stale' | 'noop' | 'conflict'> {
    const comparison = this.compareVerifiedStoreSnapshot(projection, snapshot);
    if (comparison !== 'applied') {
      if (
        comparison === 'noop' &&
        this.advanceAppleSnapshotMarker(projection, snapshot)
      ) {
        tx.persist(projection);
      }
      return comparison;
    }

    const yearlyRenewalPeriodStart = this.yearlyRenewalPeriod(
      projection,
      snapshot,
    );
    const eventType = this.eventType(projection, snapshot);
    const previousOwnerId = this.ownerId(lineage.currentOwnerUserId);
    const previousEntitling = projection.isEntitling === true;
    Object.assign(projection, {
      userId: this.ownerId(lineage.currentOwnerUserId) ?? projection.userId,
      provider: snapshot.provider,
      providerSubscriptionId: snapshot.providerSubscriptionId,
      status: snapshot.status,
      currentPeriodStart: snapshot.currentPeriodStart,
      currentPeriodEnd: snapshot.currentPeriodEnd,
      // Preserve the start used by hasConsumedTrial after the trial converts.
      trialStart: snapshot.isTrial
        ? snapshot.currentPeriodStart
        : (projection.trialStart ?? null),
      trialEnd: snapshot.isTrial ? snapshot.currentPeriodEnd : null,
      productRef: snapshot.currentProductId,
      autoRenewing: snapshot.autoRenewing,
      currentProductId: snapshot.currentProductId,
      billingPeriod: snapshot.billingPeriod,
      pendingProductId: snapshot.pendingProductId,
      pendingEffectiveAt: snapshot.pendingEffectiveAt,
      latestTransactionId: snapshot.latestTransactionId,
      storeSnapshotAt: snapshot.storeSnapshotAt,
      storeSnapshotId: snapshot.storeSnapshotId,
      storeSnapshotHash: snapshot.storeSnapshotHash,
      isEntitling: snapshot.isEntitling,
      revokedAt: snapshot.revokedAt,
      revocationReason: snapshot.revocationReason,
    });
    if (this.synastryTransition) {
      await this.synastryTransition.apply(tx, {
        previousOwnerId,
        previousEntitling,
        nextOwnerId:
          this.ownerId(lineage.currentOwnerUserId) ?? projection.userId,
        nextEntitling: snapshot.isEntitling === true,
        lineageId: lineage.id,
        ...(yearlyRenewalPeriodStart ? { yearlyRenewalPeriodStart } : {}),
      });
    }
    tx.persist([
      projection,
      tx.create(SubscriptionTransactionEvent, {
        lineageId: lineage.id,
        storeSnapshotHash: snapshot.storeSnapshotHash,
        storeSnapshotAt: snapshot.storeSnapshotAt,
        storeSnapshotId: snapshot.storeSnapshotId,
        eventType,
        latestTransactionId: snapshot.latestTransactionId,
        normalizedState: this.toNormalizedState(snapshot),
        inAppOwnershipType: snapshot.inAppOwnershipType,
      } as any),
    ] as any);
    return 'applied';
  }

  private advanceAppleSnapshotMarker(
    projection: Subscription,
    snapshot: VerifiedStoreSubscription,
  ): boolean {
    if (
      snapshot.provider !== StorePaymentProvider.APPLE ||
      !snapshot.storeSnapshotAt ||
      (projection.storeSnapshotAt &&
        projection.storeSnapshotAt >= snapshot.storeSnapshotAt)
    ) {
      return false;
    }

    projection.storeSnapshotAt = snapshot.storeSnapshotAt;
    projection.storeSnapshotId = snapshot.storeSnapshotId;
    return true;
  }

  private compareVerifiedStoreSnapshot(
    projection: Subscription,
    snapshot: VerifiedStoreSubscription,
  ): 'applied' | 'stale' | 'noop' | 'conflict' {
    if (snapshot.provider === StorePaymentProvider.GOOGLE) {
      // SubscriptionPurchaseV2 supplies no monotonic update marker. Under the
      // lineage lock, a fresh Store state is authoritative; equality is the
      // canonical-state fingerprint only, never a timestamp/ETag/order sort.
      return projection.storeSnapshotHash === snapshot.storeSnapshotHash
        ? 'noop'
        : 'applied';
    }

    if (projection.storeSnapshotHash === snapshot.storeSnapshotHash) {
      return 'noop';
    }

    const incomingAt = snapshot.storeSnapshotAt;
    if (!incomingAt) {
      throw new AppException('PAY-001', 400);
    }

    const storedAt = projection.storeSnapshotAt;
    if (storedAt) {
      const incomingTime = incomingAt.getTime();
      const storedTime = storedAt.getTime();
      if (incomingTime < storedTime) return 'stale';
      if (incomingTime === storedTime) {
        return projection.storeSnapshotHash === snapshot.storeSnapshotHash
          ? 'noop'
          : 'conflict';
      }
    }
    return 'applied';
  }

  private async finishWebhookEvent(
    tx: EntityManager,
    webhookEvent: WebhookEvent,
    event: NormalizedWebhookEvent,
    outcome: WebhookEvent['outcome'],
    lineage?: SubscriptionLineage,
    snapshot?: VerifiedStoreSubscription,
    ownerId?: string,
  ): Promise<{
    outcome: NonNullable<WebhookEvent['outcome']>;
    ownerId?: string;
  }> {
    Object.assign(webhookEvent, {
      lineageId: lineage?.id,
      storeEventAt: event.occurredAt,
      storeSnapshotAt: snapshot?.storeSnapshotAt,
      storeSnapshotHash: snapshot?.storeSnapshotHash,
      outcome,
      processedAt: new Date(),
    });
    tx.persist(webhookEvent);
    await tx.flush();
    return { outcome: outcome!, ownerId };
  }

  private assertWebhookSnapshot(
    provider: StorePaymentProvider,
    snapshot: VerifiedStoreSubscription,
  ): void {
    if (
      !snapshot ||
      snapshot.provider !== provider ||
      !isStoreProductId(snapshot.currentProductId) ||
      !snapshot.providerLineageKey ||
      !snapshot.latestTransactionId ||
      !snapshot.storeSnapshotId ||
      !snapshot.storeSnapshotHash ||
      !snapshot.currentPeriodStart ||
      !snapshot.currentPeriodEnd ||
      !this.hasValidProviderSnapshotTime(snapshot)
    ) {
      throw new AppException('PAY-001', 400);
    }
  }

  private isWebhookDuplicate(error: unknown): boolean {
    const databaseError = error as { code?: unknown; constraint?: unknown };
    return (
      databaseError?.code === '23505' &&
      databaseError.constraint === 'webhook_event_provider_event_id_unique'
    );
  }

  private assertStoreClaim(dto: StoreClaimDto): void {
    if (
      (dto.provider !== StorePaymentProvider.APPLE &&
        dto.provider !== StorePaymentProvider.GOOGLE) ||
      (dto.provider === StorePaymentProvider.APPLE &&
        !isStoreProductId(dto.productRef)) ||
      (dto.provider === StorePaymentProvider.GOOGLE &&
        dto.productRef !== undefined &&
        !isStoreProductId(dto.productRef)) ||
      !dto.receiptData?.trim()
    ) {
      throw new AppException('PAY-001', 400);
    }
  }

  private assertVerifiedSnapshot(
    dto: StoreClaimDto,
    snapshot: VerifiedStoreSubscription,
  ): void {
    if ((snapshot as { status?: string }).status === 'pending') {
      throw new AppException('PAY-003', 409);
    }

    if (
      !snapshot ||
      snapshot.provider !== dto.provider ||
      !isStoreProductId(snapshot.currentProductId) ||
      (dto.productRef !== undefined &&
        snapshot.currentProductId !== dto.productRef) ||
      !snapshot.providerLineageKey ||
      !snapshot.latestTransactionId ||
      !snapshot.storeSnapshotId ||
      !snapshot.storeSnapshotHash ||
      !snapshot.currentPeriodStart ||
      !snapshot.currentPeriodEnd ||
      !this.hasValidProviderSnapshotTime(snapshot)
    ) {
      throw new AppException('PAY-001', 400);
    }
  }

  private hasValidProviderSnapshotTime(
    snapshot: VerifiedStoreSubscription,
  ): boolean {
    if (snapshot.provider === StorePaymentProvider.GOOGLE) {
      return snapshot.storeSnapshotAt === null;
    }

    return (
      snapshot.storeSnapshotAt instanceof Date &&
      !Number.isNaN(snapshot.storeSnapshotAt.getTime())
    );
  }

  private toNormalizedState(
    snapshot: VerifiedStoreSubscription,
  ): StoreNormalizedState {
    return {
      currentProductId: snapshot.currentProductId,
      billingPeriod: snapshot.billingPeriod,
      status: snapshot.status,
      currentPeriodStart: snapshot.currentPeriodStart.toISOString(),
      currentPeriodEnd: snapshot.currentPeriodEnd.toISOString(),
      autoRenewing: snapshot.autoRenewing,
      isEntitling: snapshot.isEntitling,
      pendingProductId: snapshot.pendingProductId,
      pendingEffectiveAt: snapshot.pendingEffectiveAt?.toISOString() ?? null,
      revokedAt: snapshot.revokedAt?.toISOString() ?? null,
      revocationReason: snapshot.revocationReason,
    };
  }

  private yearlyRenewalPeriod(
    previous: Subscription | null,
    snapshot: VerifiedStoreSubscription,
  ): Date | undefined {
    if (
      previous?.billingPeriod === 'yearly' &&
      snapshot.billingPeriod === 'yearly' &&
      snapshot.status === 'active' &&
      snapshot.isEntitling &&
      !snapshot.isTrial &&
      !snapshot.revokedAt &&
      previous.currentPeriodStart &&
      previous.currentPeriodEnd &&
      snapshot.currentPeriodStart > previous.currentPeriodStart &&
      snapshot.currentPeriodStart >= previous.currentPeriodEnd &&
      snapshot.currentPeriodEnd > snapshot.currentPeriodStart &&
      snapshot.latestTransactionId !== previous.latestTransactionId
    )
      return snapshot.currentPeriodStart;
    return undefined;
  }

  private eventType(
    previous: Subscription | null,
    snapshot: VerifiedStoreSubscription,
  ): SubscriptionTransactionEvent['eventType'] {
    if (snapshot.status === 'revoked') return 'refund_or_revocation';
    if (!previous) return 'purchase';
    if (
      previous.currentPeriodStart?.getTime() !==
      snapshot.currentPeriodStart.getTime()
    ) {
      return 'renewal';
    }
    return 'material_state_change';
  }

  private ownerId(
    owner: SubscriptionLineage['currentOwnerUserId'],
  ): string | undefined {
    return typeof owner === 'string' ? owner : owner?.id;
  }

  private aliasLineageId(
    lineageId: SubscriptionGoogleTokenAlias['lineageId'] | undefined,
  ): string | undefined {
    return typeof lineageId === 'string' ? lineageId : lineageId?.id;
  }

  private async retryUniqueClaimConflict<T>(
    claim: () => Promise<T>,
  ): Promise<T> {
    try {
      return await claim();
    } catch (error) {
      if (!this.isClaimUniqueViolation(error)) {
        throw error;
      }
      return claim();
    }
  }

  private isClaimUniqueViolation(error: unknown): boolean {
    const databaseError = error as {
      code?: unknown;
      constraint?: unknown;
    };
    return (
      databaseError?.code === '23505' &&
      (databaseError.constraint ===
        'subscription_lineages_provider_lineage_key_unique' ||
        databaseError.constraint ===
          'subscription_google_token_aliases_purchase_token_hash_unique')
    );
  }

  private googleTokenAliases(snapshot: VerifiedStoreSubscription): Array<{
    purchaseToken: string;
    purchaseTokenHash: string;
    isCurrent: boolean;
  }> {
    if (
      snapshot.provider !== StorePaymentProvider.GOOGLE ||
      !snapshot.googleTokenAliases?.length
    ) {
      return [];
    }

    const aliasesByHash = new Map<
      string,
      { purchaseToken: string; purchaseTokenHash: string; isCurrent: boolean }
    >();
    for (const alias of snapshot.googleTokenAliases) {
      if (!alias.purchaseToken) continue;

      const purchaseTokenHash = this.googlePurchaseTokenHash(
        alias.purchaseToken,
      );
      const existing = aliasesByHash.get(purchaseTokenHash);
      aliasesByHash.set(purchaseTokenHash, {
        purchaseToken: alias.purchaseToken,
        purchaseTokenHash,
        isCurrent: existing?.isCurrent || alias.isCurrent,
      });
    }

    return [...aliasesByHash.values()];
  }

  private googlePurchaseTokenHash(purchaseToken: string): string {
    const encryptionKey = this.config?.encryption.key;
    if (!encryptionKey) throw new AppException('PAY-001', 500);

    return createHmac('sha256', encryptionKey)
      .update(purchaseToken)
      .digest('hex');
  }

  private toSubscriptionDto(subscription: Subscription, ownerId: string) {
    return {
      id: subscription.id,
      userId: subscription.userId ?? ownerId,
      planId: subscription.planId,
      provider: subscription.provider,
      providerSubscriptionId: subscription.providerSubscriptionId,
      status: subscription.status,
      currentPeriodStart: subscription.currentPeriodStart,
      currentPeriodEnd: subscription.currentPeriodEnd,
      autoRenewing: subscription.autoRenewing,
      productRef: subscription.productRef,
    };
  }
}
