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
import { SynastryEntitlementBalance } from '../entities/synastry-entitlement-balance.entity';
import {
  SynastryTurnStatus,
  SynastryProfileStatus,
  SynastryTier,
} from '../enums';
import { SynastryWalletDto } from '../dto';
import type { SynastrySpendResult } from '../interfaces';
import {
  SYNASTRY_FREE_PROFILE_CAP,
  SYNASTRY_FREE_TURN_CAP,
  SYNASTRY_PAID_PROFILE_CAP,
  SYNASTRY_PAID_TURN_CAP,
  SYNASTRY_YEARLY_TOPUP,
} from '../constants';

/**
 * Owns the per-user synastry FREE allowance pool (SYNASTRY_WALLET) and the
 * profile/lock state transitions (PRIN-006 / QUOTA-001 / AUTH-003), plus the
 * per-entitlement PAID balance (SYNASTRY_ENTITLEMENT_BALANCE, keyed by
 * `subscription_lineages.id`).
 *
 * The split (C2): the Free turn, `profilesUsed`, and `contentLocked` are
 * user-scoped and hard-deleted with the account. Paid-turn grants,
 * consumption, and top-up history are entitlement-scoped and RETAIN across a
 * purge — a restored purchase must never regain turns it already consumed,
 * and a new account must never re-farm the paid grant by deleting and
 * re-claiming the same lineage. `spend()` draws the free turn first, then the
 * paid balance; `turnsRemaining` on the wire stays the SUM of both (no wire
 * contract change).
 *
 * `ENTITLEMENT_READER` is optional: the API + Worker processes get it from the
 * global `QuotaModule` (which imports `PaymentModule`), but the Schedule
 * process does not (the sync task only calls topup/lock/unlock, never the
 * tier-dependent `profileCapOk`). `@Optional()` keeps this service instantiable
 * there without a payment dependency. The lineage lookup (`resolveLineageId`)
 * is raw SQL against `subscription_lineages` for the same reason — this module
 * does not import payment entities, mirroring how `common/quota` resolves an
 * entitlement-scoped subject id without importing payment entities either.
 *
 * All mutations flush eagerly so a caller inside an `em.transactional` (the
 * worker handler, or the payment claim path via `apply()`) still commits
 * atomically — a flush within an open tx just persists the in-flight changes;
 * the outer tx decides the final commit.
 *
 * Balance-mutating operations (spend/refund/topup/profile-slot reservation,
 * HIGH-16/HIGH-17) additionally wrap the read-check-write in their own
 * `em.transactional` and re-fetch the wallet row under `PESSIMISTIC_WRITE`
 * (`lockedWallet`), closing the race where two concurrent requests both read
 * the same `freeTurnsRemaining`/`profilesUsed` before either writes.
 * `transactional` nests as a SAVEPOINT when the caller (e.g. the worker, or
 * `store-claim.service.ts`'s claim transaction via `apply()`) already has an
 * open transaction. Every method that touches both the balance and the wallet
 * locks the balance FIRST — a stable `balance -> wallet` order that matches
 * the claim path's `lineage -> balance` order and avoids a deadlock between
 * the two.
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
   * Get-or-create the wallet for a user (idempotent). Seeded to the FREE turn
   * allowance only — the paid allowance lives on the entitlement balance, not
   * the wallet.
   *
   * Check-then-act, so two concurrent first calls for the same user can both
   * miss the `findOne` and both attempt to create — `synastry_wallets_user_id_unique`
   * (entity-level unique constraint) rejects the loser's insert; on that
   * conflict, re-fetch and return the row the other call created instead of
   * throwing (mirrors AskService's session get-or-create).
   */
  async ensureWallet(userId: string): Promise<SynastryWallet> {
    const existing = await this.em.findOne(SynastryWallet, { userId });
    if (existing) {
      await this.retainFreeConsumption(this.em, existing);
      return existing;
    }
    const freeTurnsRemaining = await this.durableFreeRemaining(this.em, userId);
    const wallet = this.em.create(
      SynastryWallet,
      {
        userId,
        freeTurnsRemaining,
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

  private async profileCap(userId: string): Promise<number> {
    const t = await this.tier(userId);
    return t === SynastryTier.FREE
      ? SYNASTRY_FREE_PROFILE_CAP
      : SYNASTRY_PAID_PROFILE_CAP;
  }

  /**
   * Resolves the userId's current entitling lineage, if any — deterministic
   * (lowest `id` wins) when an account somehow owns two, mirroring the
   * tie-break `common/quota`'s entitlement-scoped subject resolution uses.
   * Raw SQL against `subscription_lineages` so this module never imports a
   * payment entity (keeps the Schedule/Worker processes payment-independent).
   */
  private async resolveLineageId(
    em: EntityManager,
    userId: string,
  ): Promise<string | undefined> {
    const rows = await em
      .getConnection()
      .execute<
        { id: string }[]
      >('select id from subscription_lineages where current_owner_user_id = ? order by id limit 1', [userId], 'all', em.getTransactionContext());
    return rows[0]?.id;
  }

  /**
   * Re-fetch (or create) the balance row for a lineage under
   * `PESSIMISTIC_WRITE`, inside the caller's transaction. A brand-new row is
   * already exclusive to `tx` until commit, mirroring `lockedWallet` below.
   */
  private async lockedBalance(
    tx: EntityManager,
    lineageId: string,
  ): Promise<SynastryEntitlementBalance> {
    const existing = await tx.findOne(
      SynastryEntitlementBalance,
      { lineageId },
      { lockMode: LockMode.PESSIMISTIC_WRITE },
    );
    if (existing) return existing;
    const balance = tx.create(
      SynastryEntitlementBalance,
      { lineageId, paidTurnsGranted: 0, paidTurnsConsumed: 0 },
      { partial: true },
    );
    tx.persist(balance);
    await tx.flush();
    return balance;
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
    const lineageId = await this.resolveLineageId(this.em, userId);
    const balance = lineageId
      ? await this.em.findOne(SynastryEntitlementBalance, { lineageId })
      : null;
    const paidRemaining = balance
      ? balance.paidTurnsGranted - balance.paidTurnsConsumed
      : 0;
    // Wire contract unchanged (no new fields, no rename): `turnsRemaining` is
    // the SUM of the free wallet turn and the paid entitlement balance.
    const turnsRemaining = wallet.freeTurnsRemaining + paidRemaining;
    return SynastryWalletDto.fromEntity(
      wallet,
      tier,
      turnGrant,
      profileCap,
      turnsRemaining,
      balance?.lastTopupAt,
    );
  }

  /**
   * Re-fetch (or create) the wallet under `PESSIMISTIC_WRITE`, inside the
   * caller's transaction (HIGH-16). Only call this from within
   * `this.em.transactional(...)`, passing that block's forked `tx` — a
   * brand-new row is already exclusive to `tx` until commit, so the create
   * path needs no separate lock step. Always seeds a fresh wallet to the FREE
   * cap — the paid allowance never lives here.
   */
  private async lockedWallet(
    tx: EntityManager,
    userId: string,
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
        freeTurnsRemaining: await this.durableFreeRemaining(tx, userId),
        profilesUsed: 0,
      },
      { partial: true },
    );
    tx.persist(wallet);
    await tx.flush();
    return wallet;
  }

  private async retainFreeConsumption(tx: EntityManager, wallet: SynastryWallet): Promise<void> {
    if (wallet.freeTurnsRemaining > 0) return;
    const key = await this.freeQuotaKey(tx, wallet.userId);
    if (key) await tx.getConnection().execute(
      'insert into quota_counters (key, count) values (?, 1) on conflict (key) do update set count = greatest(quota_counters.count, 1)',
      [key], 'run', tx.getTransactionContext(),
    );
  }

  private async durableFreeRemaining(tx: EntityManager, userId: string): Promise<number> {
    const key = await this.freeQuotaKey(tx, userId);
    if (!key) return SYNASTRY_FREE_TURN_CAP;
    const rows = await tx.getConnection().execute<{ count: number }[]>(
      'select count from quota_counters where key = ?', [key], 'all', tx.getTransactionContext(),
    );
    return rows[0]?.count > 0 ? 0 : SYNASTRY_FREE_TURN_CAP;
  }

  private async freeQuotaKey(tx: EntityManager, userId: string): Promise<string | undefined> {
    // Cross-module quota identity lookup without importing payment/auth models.
    const rows = await tx.getConnection().execute<{ quota_subject_id: string | null }[]>(
      'select quota_subject_id from users where id = ?', [userId], 'all', tx.getTransactionContext(),
    );
    const subject = rows[0]?.quota_subject_id;
    return subject ? `quota:${subject}:synastry-free:lifetime` : undefined;
  }

  /** True when the user has Pro entitlement — drives generation length. */
  async isPremiumTier(userId: string): Promise<boolean> {
    return (await this.tier(userId)) !== 'free';
  }

  /**
   * Spend one turn: the free wallet turn first, then the entitlement's paid
   * balance (if any lineage is owned). Throws AUTH-003 (401) when the user's
   * content is locked and QUOTA-001 (402) when both buckets are empty.
   *
   * Runs inside its own `em.transactional` and re-fetches the balance (if a
   * lineage is owned) and the wallet under `PESSIMISTIC_WRITE` — balance
   * first, then wallet (HIGH-16 + the C2 stable lock order) — so two
   * concurrent turns from the same user can't both read the same remaining
   * count and both proceed to spend it.
   */
  async spend(userId: string): Promise<SynastrySpendResult> {
    return this.em.transactional((tx) => this.spendInTransaction(tx, userId));
  }

  /** Shares the reservation transaction; never holds a lock across Core calls. */
  async spendInTransaction(
    tx: EntityManager,
    userId: string,
  ): Promise<SynastrySpendResult> {
    const lineageId = await this.resolveLineageId(tx, userId);
    const balance = lineageId
      ? await this.lockedBalance(tx, lineageId)
      : undefined;
    const wallet = await this.lockedWallet(tx, userId);
    if (wallet.contentLocked) {
      throw new AppException('AUTH-003', 401);
    }
    let paidTurn = false;
    const freeKey = await this.freeQuotaKey(tx, userId);
    if (wallet.freeTurnsRemaining > 0 && freeKey) {
      // Atomic durable lifetime consumption survives account purge and follows
      // existing quota-subject merges. No date bucket can refill this grant.
      const claimed = await tx.getConnection().execute<{ count: number }[]>(
        'insert into quota_counters (key, count) values (?, 1) on conflict (key) do update set count = 1 where quota_counters.count < 1 returning count',
        [freeKey], 'all', tx.getTransactionContext(),
      );
      if (!claimed.length) wallet.freeTurnsRemaining = 0;
    }
    if (wallet.freeTurnsRemaining > 0) {
      wallet.freeTurnsRemaining -= 1;
    } else if (
      balance &&
      balance.paidTurnsGranted - balance.paidTurnsConsumed > 0
    ) {
      balance.paidTurnsConsumed += 1;
      paidTurn = true;
    } else {
      throw new AppException('QUOTA-001', 402);
    }
    await tx.flush();
    return { wallet, paidTurn, paidLineageId: paidTurn ? lineageId : undefined };
  }

  /**
   * Credits one turn back to whichever bucket `paidTurn` indicates — the paid
   * entitlement balance (resolved fresh for the user's current lineage) or
   * the free wallet. Shared by committed-turn refunds and `refundSpend`.
   */
  private async creditBucket(
    tx: EntityManager,
    userId: string,
    paidTurn: boolean,
    originalLineageId?: string,
  ): Promise<boolean> {
    if (paidTurn) {
      const lineageId = originalLineageId;
      if (!lineageId) return false;
      const balance = await this.lockedBalance(tx, lineageId);
      if (balance.paidTurnsConsumed <= 0) return false;
      balance.paidTurnsConsumed -= 1;
      return true;
    }
    const wallet = await this.lockedWallet(tx, userId);
    const freeKey = await this.freeQuotaKey(tx, userId);
    if (freeKey) await tx.getConnection().execute(
      'update quota_counters set count = greatest(0, count - 1) where key = ?',
      [freeKey], 'run', tx.getTransactionContext(),
    );
    wallet.freeTurnsRemaining += 1;
    return true;
  }

  /**
   * Refund one turn idempotently (PRIN-007) — only a still-`pending` turn is
   * refunded, so an SQS redelivery after a partial failure never double-adds.
   * Credits the bucket `turn.paidTurn` recorded at spend time (C2 — refunds
   * must not leak turns across the free/paid boundary) and marks the turn
   * `failed` in the same transaction.
   */
  async refund(turn: SynastryTurn): Promise<void> {
    await this.em.transactional(async (tx) => {
      const current = await tx.findOne(
        SynastryTurn,
        { id: turn.id },
        { lockMode: LockMode.PESSIMISTIC_WRITE, refresh: true },
      );
      if (!current) return;
      await this.refundInTransaction(tx, current);
      turn.status = current.status;
      turn.answeredAt = current.answeredAt;
    });
  }

  /** Caller locks and fences the turn; refund and failure state commit together. */
  async refundInTransaction(
    tx: EntityManager,
    turn: SynastryTurn,
  ): Promise<boolean> {
    if (turn.status !== SynastryTurnStatus.PENDING) return false;
    const refundApplied = await this.creditBucket(
      tx,
      turn.userId,
      turn.paidTurn,
      turn.paidLineageId,
    );
    if (turn.paidTurn && !turn.paidLineageId) {
      turn.refundReconciliationRequired = true;
    }
    turn.status = SynastryTurnStatus.FAILED;
    turn.answeredAt = new Date();
    await tx.flush();
    return refundApplied;
  }

  /**
   * Immediate undo of a standalone `spend()` before any turn row exists.
   * Credits the same bucket `spend()` reported it drew from.
   */
  async refundSpend(userId: string, paidTurn: boolean, paidLineageId?: string): Promise<void> {
    await this.em.transactional(async (tx) => {
      await this.creditBucket(tx, userId, paidTurn, paidLineageId);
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
   * Legacy clock-triggered entrypoint retained as a no-op. A subscription's
   * age is not proof of a successful renewal; verified Store transitions own
   * all yearly grants.
   */
  async applyYearlyTopup(userId: string, lineageId?: string): Promise<void> {
    // Compatibility no-op for legacy scheduler callers. Only apply() accepts
    // the verified renewal period from the Store projection transaction.
    void userId;
    void lineageId;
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

  /**
   * Subscription repurchased after a gap, or still active — unlock content.
   * The paid cap is granted ONLY once per lineage, gated on
   * `initial_grant_at IS NULL` (C2 — this used to re-grant the full cap on
   * every call, which is exactly how a deleted-and-restored account farmed
   * turns). A lineage that already has a balance row keeps its existing
   * grant untouched; only `contentLocked` toggles.
   */
  async applyRepurchaseUnlock(
    userId: string,
    lineageId?: string,
  ): Promise<void> {
    await this.em.transactional(async (tx) => {
      await this.applyRepurchaseUnlockInTransaction(tx, userId, lineageId);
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
      lineageId: string;
      yearlyRenewalPeriodStart?: Date;
    },
  ): Promise<void> {
    const previousOwnerId = transition.previousOwnerId || undefined;
    const nextOwnerId = transition.nextOwnerId || undefined;
    const renewalPeriod = transition.yearlyRenewalPeriodStart;
    if (transition.nextEntitling && renewalPeriod) {
      const balance = await this.lockedBalance(tx, transition.lineageId);
      // Store period identity is monotonic under the lineage lock. Restores,
      // duplicate signed snapshots and out-of-order delivery cannot refill it.
      if (!balance.lastRenewalPeriodStart || balance.lastRenewalPeriodStart < renewalPeriod) {
        balance.paidTurnsGranted += SYNASTRY_YEARLY_TOPUP;
        balance.lastTopupAt = renewalPeriod;
        balance.lastRenewalPeriodStart = renewalPeriod;
        await tx.flush();
      }
    }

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
      await this.applyRepurchaseUnlockInTransaction(
        tx,
        nextOwnerId,
        transition.lineageId,
      );
    }
  }

  private async applyDropLockInTransaction(
    tx: EntityManager,
    userId: string,
    cap: number,
  ): Promise<void> {
    const wallet = await this.lockedWallet(tx, userId);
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
    lineageId?: string,
  ): Promise<void> {
    // Balance BEFORE wallet — retain the same lock order as spending.
    const balance = lineageId
      ? await this.lockedBalance(tx, lineageId)
      : undefined;
    const wallet = await this.lockedWallet(tx, userId);
    if (balance && !balance.initialGrantAt) {
      // Pro starts with four total turns, including any unused Free turn.
      // Only the initial grant changes; restores retain historical consumption.
      balance.paidTurnsGranted +=
        SYNASTRY_PAID_TURN_CAP - wallet.freeTurnsRemaining;
      balance.initialGrantAt = new Date();
    }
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
