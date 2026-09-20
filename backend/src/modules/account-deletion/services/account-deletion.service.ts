import { Inject, Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import { createHash } from 'crypto';

import { DeviceToken } from '@/modules/notifications/entities/device-token.entity';
import { User } from '@/modules/users/entities/user.entity';
import { UserActionStatus } from '@/modules/users/enums';
import { AccountDeletionRequest } from '../entities/account-deletion-request.entity';
import { RevocationEnqueueService } from './revocation-enqueue.service';
import { AccountDeletionState, DeletionRequestState } from '../enums';
import {
  ACCOUNT_PURGE_JOB_TYPE,
  LINEAGE_DETACHER,
  OUTBOX,
  QUOTA_IDENTITY,
  SESSION_REVOKER,
  type LineageDetacher,
  type OutboxWriter,
  type QuotaIdentityResolver,
  type SessionRevoker,
} from '../interfaces';

/**
 * The response body returned by DELETE /users/me and replayed on retry.
 *
 * `status` reuses the existing `UserActionStatus.ACCOUNT_DELETED` value
 * (`'account_deleted'`) rather than a new literal: this endpoint already had a
 * published response shape, and silently changing the string would be a
 * breaking contract change for any client that reads it.
 */
export interface DeletionAcceptedResponse extends Record<string, unknown> {
  status: UserActionStatus.ACCOUNT_DELETED;
  deletionRequestId: string;
}

/**
 * The SYNCHRONOUS half of permanent account deletion.
 *
 * The contract: when this returns, the account is already unusable — not
 * "scheduled for deletion". Everything that makes it inaccessible happens here,
 * inside one transaction, before the client sees a response. Only the physical
 * removal of data is deferred to the async purge job.
 *
 * Deliberately NOT a purge: this service never deletes user content. It makes
 * the account permanently unreachable and hands the physical erasure to the
 * worker, so an HTTP request never depends on 24 tables being cleared.
 */
@Injectable()
export class AccountDeletionService {
  constructor(
    private readonly em: EntityManager,
    @Inject(SESSION_REVOKER) private readonly sessions: SessionRevoker,
    @Inject(QUOTA_IDENTITY) private readonly quota: QuotaIdentityResolver,
    @Inject(OUTBOX) private readonly outbox: OutboxWriter,
    @Inject(LINEAGE_DETACHER) private readonly lineage: LineageDetacher,
    private readonly revocation: RevocationEnqueueService,
    @InjectPinoLogger(AccountDeletionService.name)
    private readonly logger: PinoLogger,
  ) {}

  /**
   * @param idempotencyKey client-generated, >=128 bits of entropy. Only its
   *        SHA-256 is persisted; the raw key never touches the database, a log,
   *        a metric, or an error body. After the first call the key is the
   *        ONLY thing that can resolve this request — every session is revoked
   *        — which is why it must survive an app restart on the client.
   */
  async requestDeletion(
    userId: string,
    idempotencyKey: string,
    now: Date = new Date(),
  ): Promise<DeletionAcceptedResponse> {
    const keyHash = createHash('sha256').update(idempotencyKey).digest();

    return this.em.transactional(async (tx) => {
      // 1. Idempotency first. A retry arrives with a revoked access token, so
      //    the key hash is the only handle it has on the original request.
      const existing = await tx.findOne(AccountDeletionRequest, {
        idempotencyKeyHash: keyHash,
      });
      if (existing) return this.replay(existing);

      // The soft-delete filter would hide an already-deleting user, and we must
      // see that row to decide whether this is a duplicate.
      const user = await tx.findOne(
        User,
        { id: userId },
        { filters: { softDelete: false } },
      );
      if (!user) {
        throw new Error(`account ${userId} not found`);
      }

      // 2. Already past ACTIVE under a different key — still idempotent, and
      //    critically must not enqueue a second purge.
      if (user.deletionState !== AccountDeletionState.ACTIVE) {
        const inFlight = await tx.findOne(AccountDeletionRequest, { userId });
        if (inFlight) return this.replay(inFlight);
        this.logger.warn(
          `account ${userId} is ${user.deletionState} with no deletion request; not re-enqueuing`,
        );
        return {
          status: UserActionStatus.ACCOUNT_DELETED,
          deletionRequestId: '',
        };
      }

      // 3. Resolve the quota subject BEFORE anything can touch the identity
      //    rows. The provider subject is the only input to the quota alias, and
      //    the purge destroys it — derive, persist, THEN purge. Reversed, quota
      //    carryover becomes permanently unimplementable for this user.
      await this.quota.resolveForUser(tx, userId);

      // 4. Mark the account. BOTH fields, for different reasons:
      //    deletionState is the authoritative permanence signal; deletedAt lets
      //    the existing global softDelete filter hide the user from every
      //    ordinary application read for the whole duration of the purge.
      user.deletionState = AccountDeletionState.DELETION_PENDING;
      user.deletionRequestedAt = now;
      user.deletedAt = now;

      // 5. Now that the account is non-active, give its quota subject a finite
      //    expiry — an ACTIVE account's subject must never expire.
      await this.quota.scheduleExpiry(tx, userId, now);

      // 6. Revoke every session. This is what makes "the account is unusable
      //    when this returns" true rather than aspirational.
      await this.sessions.revokeAllForUser(userId, tx);

      // 7. Detach the store lineage NOW, not at final purge: a webhook arriving
      //    mid-purge must not treat a deleting account as the current owner.
      //    The entitlement itself survives and stays re-claimable.
      await this.lineage.detachOwner(tx, userId);

      // 8. Drop push tokens so nothing can reach the device post-deletion.
      await tx.nativeDelete(DeviceToken, { userId });

      const request = tx.create(
        AccountDeletionRequest,
        {
          userId,
          idempotencyKeyHash: keyHash,
          state: DeletionRequestState.PENDING,
          requestedAt: now,
          attempts: 0,
        },
        { partial: true },
      );
      tx.persist(request);
      await tx.flush();

      const body: DeletionAcceptedResponse = {
        status: UserActionStatus.ACCOUNT_DELETED,
        deletionRequestId: request.id,
      };
      // Stored so a retry replays byte-identically rather than reconstructing.
      request.responseBody = body;

      // 9. Copy the Apple credential into a standalone revocation job BEFORE
      //    the purge deletes the identity row that holds it. After that point
      //    there is nothing left to present to Apple, so revocation would be
      //    impossible rather than merely delayed.
      await this.revocation.enqueueForUser(tx, userId, request.id, now);

      // 10. Enqueue INSIDE the transaction so "account marked" and "purge owed"
      //    commit atomically. The payload carries the request id ONLY — putting
      //    the userId in a durable queue row would re-introduce the very
      //    identifier this operation exists to erase, and a failure would copy
      //    it into worker_failed_jobs.
      this.outbox.enqueue(tx, ACCOUNT_PURGE_JOB_TYPE, {
        deletionRequestId: request.id,
      });

      await tx.flush();
      return body;
    });
  }

  /**
   * A duplicate request. While PENDING the stored body is returned verbatim;
   * after purge `responseBody` has been cleared with the rest of the row's user
   * linkage, so the reply is reconstructed from terminal state — truthful
   * rather than invented.
   */
  private replay(request: AccountDeletionRequest): DeletionAcceptedResponse {
    const stored = request.responseBody as DeletionAcceptedResponse | null;
    if (stored) return stored;
    return {
      status: UserActionStatus.ACCOUNT_DELETED,
      deletionRequestId: request.id,
    };
  }
}
