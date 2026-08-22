import { Inject, Injectable, Optional } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { AppException } from '@common/exceptions';
import {
  ENTITLEMENT_READER,
  type EntitlementReader,
  type EntitlementTier,
} from '@common/security/entitlement-reader';

import { SynastryWallet } from '../entities/synastry-wallet.entity';
import { SynastryProfile } from '../entities/synastry-profile.entity';
import { SynastryTurn } from '../entities/synastry-turn.entity';
import { SynastryTurnStatus } from '../enums';
import { SynastryProfileStatus } from '../enums';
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
 */
@Injectable()
export class SynastryWalletService {
  constructor(
    private readonly em: EntityManager,
    @Optional()
    @Inject(ENTITLEMENT_READER)
    private readonly entitlement?: EntitlementReader,
  ) {}

  /** Get-or-create the wallet for a user (idempotent). Seeded to the tier's base turn allowance. */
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
    await this.em.flush();
    return wallet;
  }

  private async tier(userId: string): Promise<EntitlementTier> {
    if (!this.entitlement) return 'free';
    return this.entitlement.getTier(userId);
  }

  private async turnCap(userId: string): Promise<number> {
    const t = await this.tier(userId);
    return t === 'free' ? SYNASTRY_FREE_TURN_CAP : SYNASTRY_PAID_TURN_CAP;
  }

  private async profileCap(userId: string): Promise<number> {
    const t = await this.tier(userId);
    return t === 'free' ? SYNASTRY_FREE_PROFILE_CAP : SYNASTRY_PAID_PROFILE_CAP;
  }

  /** True when the user is on a paid (pro/lifetime) tier — drives free-teaser gating. */
  async isPremiumTier(userId: string): Promise<boolean> {
    return (await this.tier(userId)) !== 'free';
  }

  /**
   * Spend one turn. Throws AUTH-003 (401) when the user's content is locked
   * (subscription dropped) and QUOTA-001 (402) when the pool is empty.
   */
  async spend(userId: string): Promise<SynastryWallet> {
    const wallet = await this.ensureWallet(userId);
    if (wallet.contentLocked) {
      throw new AppException('AUTH-003', 401);
    }
    if (wallet.turnsRemaining <= 0) {
      throw new AppException('QUOTA-001', 402);
    }
    wallet.turnsRemaining -= 1;
    await this.em.flush();
    return wallet;
  }

  /**
   * Refund one turn idempotently (PRIN-007) — only a still-`pending` turn is
   * refunded, so an SQS redelivery after a partial failure never double-adds.
   * Mutates the wallet + marks the turn `failed`; caller commits the tx.
   */
  async refund(turn: SynastryTurn): Promise<void> {
    if (turn.status !== SynastryTurnStatus.PENDING) return;
    const wallet = await this.ensureWallet(turn.userId);
    wallet.turnsRemaining += 1;
    turn.status = SynastryTurnStatus.FAILED;
    turn.answeredAt = new Date();
    await this.em.flush();
  }

  /**
   * Enforce the per-tier saved-profile cap before creating a profile. Free = 1,
   * paid (pro/lifetime) = 4. Throws QUOTA-001 (402) when exceeded.
   */
  async assertProfileCap(userId: string): Promise<void> {
    const wallet = await this.ensureWallet(userId);
    const cap = await this.profileCap(userId);
    if (wallet.profilesUsed >= cap) {
      throw new AppException('QUOTA-001', 402);
    }
  }

  /** Record a newly created saved profile against the pool. */
  async bumpProfilesUsed(userId: string): Promise<void> {
    const wallet = await this.ensureWallet(userId);
    wallet.profilesUsed += 1;
    await this.em.flush();
  }

  /**
   * Yearly subscription top-up: +4 turns, uncapped, and bumps `last_topup_at`.
   * Called by the sync task, never by request handlers.
   */
  async applyYearlyTopup(userId: string): Promise<void> {
    const wallet = await this.ensureWallet(userId);
    wallet.turnsRemaining += SYNASTRY_YEARLY_TOPUP;
    wallet.lastTopupAt = new Date();
    await this.em.flush();
  }

  /**
   * Subscription dropped — lock content (AUTH-003 at the wallet) and mark the
   * user's profiles `locked`, newest-created first.
   */
  async applyDropLock(userId: string): Promise<void> {
    const wallet = await this.ensureWallet(userId);
    wallet.contentLocked = true;

    const profiles = await this.em.find(
      SynastryProfile,
      { userId },
      { orderBy: { createdAt: 'DESC' } },
    );
    for (const p of profiles) {
      p.status = SynastryProfileStatus.LOCKED;
    }
    await this.em.flush();
  }

  /** Subscription repurchased after a gap — unlock everything. */
  async applyRepurchaseUnlock(userId: string): Promise<void> {
    const wallet = await this.ensureWallet(userId);
    wallet.contentLocked = false;

    const profiles = await this.em.find(SynastryProfile, {
      userId,
      status: SynastryProfileStatus.LOCKED,
    });
    for (const p of profiles) {
      p.status = SynastryProfileStatus.ACTIVE;
    }
    await this.em.flush();
  }
}
