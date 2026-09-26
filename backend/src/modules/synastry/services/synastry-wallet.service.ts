import { Inject, Injectable, Optional } from '@nestjs/common';
import { EntityManager, LockMode } from '@mikro-orm/postgresql';
import { UniqueConstraintViolationException } from '@mikro-orm/core';

import { AppException } from '@common/exceptions';
import type { SynastryEntitlementTransition } from '@common/security/synastry-entitlement-transition';
import {
  ENTITLEMENT_READER,
  type EntitlementReader,
} from '@common/security/entitlement-reader';

import { SynastryWallet } from '../entities/synastry-wallet.entity';
import { SynastryProfile } from '../entities/synastry-profile.entity';
import { SynastryTurn } from '../entities/synastry-turn.entity';
import {
  SynastryTurnStatus,
  SynastryProfileStatus,
  SynastryTier,
} from '../enums';
import { SynastryWalletDto } from '../dto';
import {
  SYNASTRY_FREE_PROFILE_CAP,
  SYNASTRY_FREE_TURN_CAP,
  SYNASTRY_PAID_PROFILE_CAP,
  SYNASTRY_PAID_TURN_CAP,
  SYNASTRY_YEARLY_TOPUP,
} from '../constants';

/**
 * Owns the per-user synastry entitlement pool (SYNASTRY_WALLET) and the
 * profile/lock state transitions (PRIN-006 / QUOTA-001 / AUTH-003).
 *
 * `ENTITLEMENT_READER` is optional: the API + Worker processes get it from the
 * global `QuotaModule` (which imports `PaymentModule`), but the Schedule
 * process does not (the sync task only calls topup/lock/unlock, never the
 * tier-dependent `profileCapOk`). `@Optional()` keeps this service instantiable
 * there without a payment dependency.
 *
 * All mutations flush eagerly so a caller inside an `em.transactional` (the
 * worker handler) still commits atomically — a flush within an open tx just
 * persists the in-flight changes; the outer tx decides the final commit.
 *
 * Balance-mutating operations (spend/refund/topup/profile-slot reservation,
 * HIGH-16/HIGH-17) additionally wrap the read-check-write in their own
 * `em.transactional` and re-fetch the wallet row under `PESSIMISTIC_WRITE`
 * (`lockedWallet`), closing the race where two concurrent requests both read
 * the same `turnsRemaining`/`profilesUsed` before either writes. `transactional`
 * nests as a SAVEPOINT when the caller (e.g. the worker) already has an open
 * transaction, so this is safe to call from inside `SynastryReplyJob` too.
 */
@Injectable()
export class SynastryWalletService implements SynastryEntitlementTransition {
  constructor(
    private readonly em: EntityManager,
    @Optional()
    @Inject(ENTITLEMENT_READER)
    private readonly entitlement?: EntitlementReader,
  ) {}

  /**
   * Get-or-create the wallet for a user (idempotent). Seeded to the tier's
   * base turn allowance.
   *
   * Check-then-act, so two concurrent first calls for the same user can both
   * miss the `findOne` and both attempt to create — `synastry_wallets_user_id_unique`
   * (entity-level unique constraint) rejects the loser's insert; on that
   * conflict, re-fetch and return the row the other call created instead of
   * throwing (mirrors AskService's session get-or-create).
   */
  async ensureWallet(userId: string): Promise<SynastryWallet> {
    const existing = await this.em.findOne(SynastryWallet, { userId });
    if (existing) return existing;
    const wallet = this.em.create(
      SynastryWallet,
      {
        userId,
        turnsRemaining: await this.turnCap(userId),
        profilesUsed: 0,
      },
      { partial: true },
    );
    this.em.persist(wallet);
    try {
      await this.em.flush();
    } catch (err) {
      if (err instanceof UniqueConstraintViolationException) {
        const again = await this.em.findOne(SynastryWallet, { userId });
        if (again) return again;
      }
      throw err;
    }
    return wallet;
  }

  private async tier(userId: string): Promise<SynastryTier> {
    if (!this.entitlement) return SynastryTier.FREE;
    const tier = (await this.entitlement.getTier(userId)) as string;
    return tier === SynastryTier.PRO ? SynastryTier.PRO : SynastryTier.FREE;
  }

  private async turnCap(userId: string): Promise<number> {
    const t = await this.tier(userId);
    return t === SynastryTier.FREE
      ? SYNASTRY_FREE_TURN_CAP
      : SYNASTRY_PAID_TURN_CAP;
  }

  private async profileCap(userId: string): Promise<number> {
    const t = await this.tier(userId);
    return t === SynastryTier.FREE
      ? SYNASTRY_FREE_PROFILE_CAP
      : SYNASTRY_PAID_PROFILE_CAP;
  }

  /** Returns the mobile-facing wallet controls and current accumulated balance. */
  async getSnapshot(userId: string): Promise<SynastryWalletDto> {
    const wallet = await this.ensureWallet(userId);
    const tier = await this.tier(userId);
    const turnGrant =
      tier === SynastryTier.FREE
        ? SYNASTRY_FREE_TURN_CAP
        : SYNASTRY_PAID_TURN_CAP;
    const profileCap =
      tier === SynastryTier.FREE
        ? SYNASTRY_FREE_PROFILE_CAP
        : SYNASTRY_PAID_PROFILE_CAP;
    return SynastryWalletDto.fromEntity(wallet, tier, turnGrant, profileCap);
  }

  /**
   * Re-fetch (or create) the wallet under `PESSIMISTIC_WRITE`, inside the
   * caller's transaction (HIGH-16). Only call this from within
   * `this.em.transactional(...)`, passing that block's forked `tx` — a
   * brand-new row is already exclusive to `tx` until commit, so the create
   * path needs no separate lock step.
   */
  private async lockedWallet(
    tx: EntityManager,
    userId: string,
    initialTurnsRemaining?: number,
  ): Promise<SynastryWallet> {
    const existing = await tx.findOne(
      SynastryWallet,
      { userId },
      { lockMode: LockMode.PESSIMISTIC_WRITE },
    );
    if (existing) return existing;
    const wallet = tx.create(
      SynastryWallet,
      {
        userId,
        turnsRemaining: initialTurnsRemaining ?? (await this.turnCap(userId)),
        profilesUsed: 0,
      },
      { partial: true },
    );
    tx.persist(wallet);
    await tx.flush();
    return wallet;
  }

  /** True when the user has Pro entitlement — drives generation length. */
  async isPremiumTier(userId: string): Promise<boolean> {
    return (await this.tier(userId)) !== 'free';
  }

  /**
   * Spend one turn. Throws AUTH-003 (401) when the user's content is locked
   * (subscription dropped) and QUOTA-001 (402) when the pool is empty.
   *
   * Runs inside its own `em.transactional` and re-fetches the wallet under
   * `PESSIMISTIC_WRITE` (HIGH-16) so two concurrent turns from the same user
   * can't both read `turnsRemaining === 1` and both proceed to spend it.
   */
  async spend(userId: string): Promise<SynastryWallet> {
    return this.em.transactional(async (tx) => {
      const wallet = await this.lockedWallet(tx, userId);
      if (wallet.contentLocked) {
        throw new AppException('AUTH-003', 401);
      }
      if (wallet.turnsRemaining <= 0) {
        throw new AppException('QUOTA-001', 402);
      }
      wallet.turnsRemaining -= 1;
      await tx.flush();
      return wallet;
    });
  }

  /**
   * Refund one turn idempotently (PRIN-007) — only a still-`pending` turn is
   * refunded, so an SQS redelivery after a partial failure never double-adds.
   * Mutates the wallet + marks the turn `failed`; caller commits the tx.
   *
   * Locks the wallet row the same way as `spend` (HIGH-16) — this nests as a
   * SAVEPOINT when called from inside the worker's own `em.transactional`.
   */
  async refund(turn: SynastryTurn): Promise<void> {
    if (turn.status !== SynastryTurnStatus.PENDING) return;
    await this.em.transactional(async (tx) => {
      const wallet = await this.lockedWallet(tx, turn.userId);
      wallet.turnsRemaining += 1;
      turn.status = SynastryTurnStatus.FAILED;
      turn.answeredAt = new Date();
      await tx.flush();
    });
  }

  /**
   * Atomically enforce the per-tier saved-profile cap and record the new
   * profile against the pool (HIGH-17 — replaces the former separate
   * `assertProfileCap` + `bumpProfilesUsed`, whose check and increment could
   * interleave across two concurrent requests and both pass the cap check).
   * Free = 5, Pro = 10. Throws QUOTA-001 (402) when exceeded.
   */
  async reserveProfileSlot(userId: string): Promise<void> {
    const cap = await this.profileCap(userId);
    await this.em.transactional(async (tx) => {
      const wallet = await this.lockedWallet(tx, userId);
      if (wallet.profilesUsed >= cap) {
        throw new AppException('QUOTA-001', 402);
      }
      wallet.profilesUsed += 1;
      await tx.flush();
    });
  }

  /**
   * Yearly subscription top-up: +4 turns, uncapped, and bumps `last_topup_at`.
   * Called by the sync task, never by request handlers. Locked (HIGH-16) so a
   * concurrent `spend()` for the same user can't race the top-up.
   */
  async applyYearlyTopup(userId: string): Promise<void> {
    await this.em.transactional(async (tx) => {
      const wallet = await this.lockedWallet(tx, userId);
      wallet.turnsRemaining += SYNASTRY_YEARLY_TOPUP;
      wallet.lastTopupAt = new Date();
      await tx.flush();
    });
  }

  /**
   * Subscription dropped — lock content (AUTH-003 at the wallet) and lock only
   * the profiles beyond the (now-dropped) tier's cap (HIGH-19 — this once
   * locked every profile regardless of cap, over-punishing a free-tier user
   * who never exceeded their own 5-profile allowance).
   *
   * The survivors are the **oldest** `cap` profiles: REQ-SYNA-007 specifies
   * "khóa profile tạo mới nhất trước" (lock the most recently created first),
   * so a user keeps the partner they have had longest rather than whichever
   * they happened to add last before the subscription lapsed.
   */
  async applyDropLock(userId: string): Promise<void> {
    const cap = await this.profileCap(userId);
    await this.em.transactional(async (tx) => {
      await this.applyDropLockInTransaction(tx, userId, cap);
    });
  }

  /** Subscription repurchased after a gap — unlock everything. */
  async applyRepurchaseUnlock(userId: string): Promise<void> {
    await this.em.transactional(async (tx) => {
      await this.applyRepurchaseUnlockInTransaction(tx, userId);
    });
  }

  /**
   * Applies a Store projection's entitlement transition in its transaction.
   * The port deliberately receives the transaction manager so payment's
   * canonical projection and Synastry state commit (or roll back) together.
   */
  async apply(
    tx: EntityManager,
    transition: {
      previousOwnerId?: string | null;
      previousEntitling: boolean;
      nextOwnerId?: string | null;
      nextEntitling: boolean;
    },
  ): Promise<void> {
    const previousOwnerId = transition.previousOwnerId || undefined;
    const nextOwnerId = transition.nextOwnerId || undefined;

    if (
      previousOwnerId &&
      transition.previousEntitling &&
      (!transition.nextEntitling || previousOwnerId !== nextOwnerId)
    ) {
      await this.applyDropLockInTransaction(
        tx,
        previousOwnerId,
        SYNASTRY_FREE_PROFILE_CAP,
      );
    }
    if (
      nextOwnerId &&
      transition.nextEntitling &&
      (!transition.previousEntitling || previousOwnerId !== nextOwnerId)
    ) {
      await this.applyRepurchaseUnlockInTransaction(tx, nextOwnerId);
    }
  }

  private async applyDropLockInTransaction(
    tx: EntityManager,
    userId: string,
    cap: number,
  ): Promise<void> {
    const wallet = await this.lockedWallet(tx, userId, SYNASTRY_FREE_TURN_CAP);
    wallet.contentLocked = true;
    const [profiles, turns] = await Promise.all([
      // Oldest first, so `slice(cap)` leaves the earliest `cap` profiles
      // active and locks the newest — see the REQ-SYNA-007 note above.
      tx.find(SynastryProfile, { userId }, { orderBy: { createdAt: 'ASC' } }),
      tx.find(SynastryTurn, {
        userId,
        status: {
          $in: [
            SynastryTurnStatus.ANSWERED_SEALED,
            SynastryTurnStatus.ANSWERED_OPENED,
          ],
        },
      }),
    ]);
    for (const profile of profiles.slice(cap)) {
      profile.status = SynastryProfileStatus.LOCKED;
    }
    for (const turn of turns) turn.contentLocked = true;
    await tx.flush();
  }

  private async applyRepurchaseUnlockInTransaction(
    tx: EntityManager,
    userId: string,
  ): Promise<void> {
    const wallet = await this.lockedWallet(tx, userId, SYNASTRY_PAID_TURN_CAP);
    wallet.contentLocked = false;
    const [profiles, turns] = await Promise.all([
      tx.find(SynastryProfile, {
        userId,
        status: SynastryProfileStatus.LOCKED,
      }),
      tx.find(SynastryTurn, { userId, contentLocked: true }),
    ]);
    for (const profile of profiles)
      profile.status = SynastryProfileStatus.ACTIVE;
    for (const turn of turns) turn.contentLocked = false;
    await tx.flush();
  }
}
