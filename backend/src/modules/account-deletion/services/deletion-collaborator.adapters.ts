import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

import { QuotaSubject } from '@common/quota/entities';
import { User } from '@/modules/users/entities/user.entity';
import { SubscriptionLineage } from '@/modules/payment/entities/subscription-lineage.entity';
import type { LineageDetacher, QuotaIdentityResolver } from '../interfaces';

/**
 * Bindings for the deletion collaborator ports whose owning services do not
 * already expose a matching method.
 *
 * Adapters rather than changes to the owning services: the deletion flow needs
 * a narrow, deletion-specific view (resolve THE subject this user already owns;
 * give it an expiry), whereas the quota service's own API is built around
 * sign-in and linking. Widening it to serve both would couple two lifecycles
 * that have no reason to move together.
 */

/**
 * The user's quota subject as the deletion flow needs it.
 *
 * Note this deliberately does NOT create a subject when none exists. By the
 * time an account is deleted it has signed in at least once, so a missing
 * subject means either quota-subject keys were never enabled for this user or
 * they genuinely have no quota history — inventing one would create a
 * retention obligation for an identity that never consumed anything.
 */
@Injectable()
export class QuotaIdentityResolverAdapter implements QuotaIdentityResolver {
  async resolveForUser(tx: EntityManager, userId: string): Promise<string> {
    const user = await tx.findOne(
      User,
      { id: userId },
      { filters: { softDelete: false } },
    );
    return user?.quotaSubjectId ?? '';
  }

  /**
   * Give the subject a finite `purge_after` now that the account has left
   * ACTIVE. An ACTIVE account's subject must never carry one — that invariant
   * is what keeps a live user's quota from being swept out from under them.
   *
   * The window is the end of the longest quota period still needing carryover:
   * the current month plus a day of margin, which also covers every daily
   * bucket inside it.
   */
  async scheduleExpiry(
    tx: EntityManager,
    userId: string,
    now: Date,
  ): Promise<void> {
    const user = await tx.findOne(
      User,
      { id: userId },
      { filters: { softDelete: false } },
    );
    const subjectId = user?.quotaSubjectId;
    if (!subjectId) return;

    const subject = await tx.findOne(QuotaSubject, { id: subjectId });
    if (!subject) return;

    const endOfMonth = new Date(
      Date.UTC(now.getUTCFullYear(), now.getUTCMonth() + 1, 1),
    );
    subject.purgeAfter = new Date(endOfMonth.getTime() + 24 * 60 * 60 * 1000);
  }
}

/**
 * Detaches the application owner from any subscription lineage this user owns.
 *
 * Runs at deletion-accept time, not at final purge: a store webhook arriving
 * while the purge is still running must not treat a deleting account as the
 * current application owner. The lineage itself — and the entitlement it
 * represents — survives and stays re-claimable by a future account. That is
 * entitlement continuity, not account restoration.
 */
@Injectable()
export class LineageDetacherAdapter implements LineageDetacher {
  async detachOwner(tx: EntityManager, userId: string): Promise<void> {
    await tx.nativeUpdate(
      SubscriptionLineage,
      { currentOwnerUserId: userId },
      { currentOwnerUserId: null },
    );
  }
}
