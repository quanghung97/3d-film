import { randomUUID } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { AppException } from '@common/exceptions';
import { AuthSession } from '@/modules/auth/entities/auth-session.entity';
import { JournalLease } from '../entities/journal-lease.entity';
import { JOURNAL_UNLOCK_IDLE_MS } from '../constants';

@Injectable()
export class JournalLeaseService {
  constructor(private readonly em: EntityManager) {}

  async familyId(userId: string, sid?: string): Promise<string> {
    if (!sid) throw new AppException('AUTH-013', 401);
    // Never trust a client-provided family id. sid comes only from the verified JWT.
    // Rotation leaves historical sessions revoked; their sid still resolves to the
    // same family while their access JWT remains valid through the auth guard.
    const session = await this.em.findOne(
      AuthSession,
      { id: sid, userId },
      { fields: ['familyId'] },
    );
    if (!session) throw new AppException('AUTH-013', 401);
    return session.familyId;
  }

  async grant(userId: string, sid?: string): Promise<{ leaseId: string }> {
    return this.grantForFamily(userId, await this.familyId(userId, sid));
  }

  async grantForFamily(
    userId: string,
    familyId: string,
  ): Promise<{ leaseId: string }> {
    const leaseId = randomUUID();
    await this.em.upsert(JournalLease, {
      familyId,
      userId,
      leaseId,
      expiresAt: new Date(Date.now() + JOURNAL_UNLOCK_IDLE_MS),
    });
    return { leaseId };
  }

  async status(
    userId: string,
    sid?: string,
  ): Promise<{
    unlocked: boolean;
    leaseId: string | null;
    unlockedUntil: string | null;
  }> {
    if (!sid) return { unlocked: false, leaseId: null, unlockedUntil: null };
    const familyId = await this.familyId(userId, sid);
    const row = await this.em.findOne(JournalLease, { familyId, userId });
    const unlocked = !!row && row.expiresAt.getTime() > Date.now();
    return {
      unlocked,
      leaseId: unlocked ? row.leaseId : null,
      unlockedUntil: unlocked ? row.expiresAt.toISOString() : null,
    };
  }

  /** Atomic compare-and-slide: a stale tab may not revive or extend a newer lease. */
  async assertAndSlide(
    userId: string,
    sid: string | undefined,
    leaseId: string,
  ): Promise<{ unlockedUntil: string }> {
    const familyId = await this.familyId(userId, sid);
    if (!leaseId) throw new AppException('AUTH-013', 401);
    const now = new Date();
    const expiresAt = new Date(now.getTime() + JOURNAL_UNLOCK_IDLE_MS);
    const updated = await this.em.nativeUpdate(
      JournalLease,
      { familyId, userId, leaseId, expiresAt: { $gt: now } },
      { expiresAt },
    );
    if (updated !== 1) throw new AppException('AUTH-013', 401);
    return { unlockedUntil: expiresAt.toISOString() };
  }

  async lock(
    userId: string,
    sid: string | undefined,
    leaseId: string,
  ): Promise<{ locked: true }> {
    const familyId = await this.familyId(userId, sid);
    if (!leaseId) throw new AppException('AUTH-013', 401);
    await this.em.nativeUpdate(
      JournalLease,
      { familyId, userId, leaseId, expiresAt: { $gt: new Date() } },
      { expiresAt: new Date(0) },
    );
    // A late lock from an older view is idempotent; its compare-and-set must
    // never overwrite a newer unlock or another family's lease.
    return { locked: true };
  }
}
