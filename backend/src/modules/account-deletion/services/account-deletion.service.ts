import {
  Inject,
  Injectable,
  ServiceUnavailableException,
} from '@nestjs/common';
import { LockMode } from '@mikro-orm/core';
import { EntityManager } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import { createHash } from 'crypto';

import type { AppConfig } from '@/config/app.config';
import { DeviceToken } from '@/modules/notifications/entities/device-token.entity';
import { User } from '@/modules/users/entities/user.entity';
import { UserActionStatus } from '@/modules/users/enums';
import { AccountDeletionRequest } from '../entities/account-deletion-request.entity';
import { AccountDeletionState, DeletionRequestState } from '../enums';
import { PurgeExecutorService } from './purge-executor.service';
import {
  SESSION_REVOKER,
  type SessionRevoker,
  type DeletionAcceptedResponse,
} from '../interfaces';

/**
 * Deactivates an account and revokes sessions immediately. Data stays intact
 * during the configured recovery window unless the value is 15, which opts
 * into immediate transactional erasure without scheduler or queue dispatch.
 */
@Injectable()
export class AccountDeletionService {
  constructor(
    private readonly em: EntityManager,
    @Inject(SESSION_REVOKER) private readonly sessions: SessionRevoker,
    @InjectPinoLogger(AccountDeletionService.name)
    private readonly logger: PinoLogger,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
    private readonly purgeExecutor: PurgeExecutorService,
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
    devHost = false,
  ): Promise<DeletionAcceptedResponse> {
    // A dev API host always erases at once and does not need the purge gate.
    const eraseNow =
      devHost || this.config.accountDeletion.gracePeriodInSeconds === 15;
    const keyHash = createHash('sha256').update(idempotencyKey).digest();

    return this.em.transactional(async (tx) => {
      // 1. Idempotency first. A retry arrives with a revoked access token, so
      //    the key hash is the only handle it has on the original request.
      const existing =
        (await tx.findOne(AccountDeletionRequest, {
          idempotencyKeyHash: keyHash,
        })) ?? (await tx.findOne(AccountDeletionRequest, { userId }));
      if (existing) return this.replay(existing, tx, now, eraseNow, devHost);

      // The soft-delete filter would hide an already-deleting user, and we must
      // see that row to decide whether this is a duplicate.
      const user = await tx.findOne(
        User,
        { id: userId },
        {
          filters: { softDelete: false },
          lockMode: LockMode.PESSIMISTIC_WRITE,
        },
      );
      if (!user) {
        throw new Error(`account ${userId} not found`);
      }

      // 2. Already past ACTIVE under a different key — still idempotent, and
      //    critically must not enqueue a second purge.
      if (user.deletionState !== AccountDeletionState.ACTIVE) {
        const inFlight = await tx.findOne(AccountDeletionRequest, { userId });
        if (inFlight) return this.replay(inFlight, tx, now, eraseNow, devHost);
        this.logger.warn(
          `account ${userId} is ${user.deletionState} with no deletion request; not re-enqueuing`,
        );
        throw new Error('Deleting account has no deletion request');
      }

      // Exactly 15 is the explicit immediate-delete mode; all other values
      // retain their configured recovery window and scheduler dispatch.
      const deleteImmediately = eraseNow;
      if (
        deleteImmediately &&
        !devHost &&
        !this.config.accountDeletion.purgeEnabled
      ) {
        throw new ServiceUnavailableException();
      }
      const restoreUntil = deleteImmediately
        ? now
        : new Date(
            now.getTime() +
              this.config.accountDeletion.gracePeriodInSeconds * 1000,
          );
      // Hide the inactive account from ordinary reads without erasing its data.
      // Ownership and provider credentials remain intact until final purge.
      user.deletionState = AccountDeletionState.DELETION_PENDING;
      user.deletionRequestedAt = now;
      user.deletedAt = now;

      await this.sessions.revokeAllForUser(userId, tx);

      // No notifications while the account is deactivated.
      await tx.nativeDelete(DeviceToken, { userId });

      const request = tx.create(
        AccountDeletionRequest,
        {
          userId,
          idempotencyKeyHash: keyHash,
          state: DeletionRequestState.PENDING,
          requestedAt: now,
          restoreUntil,
          attempts: 0,
        },
        { partial: true },
      );
      tx.persist(request);
      await tx.flush();

      if (deleteImmediately) {
        await this.purgeExecutor.purgeInTransaction(request.id, tx, devHost);
        return {
          status: UserActionStatus.ACCOUNT_DELETED,
          deletionRequestId: request.id,
        };
      }

      const body: DeletionAcceptedResponse = {
        status: UserActionStatus.ACCOUNT_DELETED,
        deletionRequestId: request.id,
        scheduledDeletionAt: restoreUntil.toISOString(),
      };
      // Stored so a retry replays byte-identically rather than reconstructing.
      request.responseBody = body;

      await tx.flush();
      return body;
    });
  }

  /**
   * Immediate mode finishes pending requests too; deferred retries keep their
   * original deadline. Completed purges retain only the request id.
   */
  private async replay(
    request: AccountDeletionRequest,
    tx: EntityManager,
    now: Date,
    eraseNow: boolean,
    devHost: boolean,
  ): Promise<DeletionAcceptedResponse> {
    if (eraseNow) {
      await tx.refresh(request, { lockMode: LockMode.PESSIMISTIC_WRITE });
      if (request.state !== DeletionRequestState.PURGED) {
        if (
          (!devHost && !this.config.accountDeletion.purgeEnabled) ||
          request.state !== DeletionRequestState.PENDING
        ) {
          throw new ServiceUnavailableException();
        }
        request.restoreUntil = now;
        request.responseBody = null;
        await tx.flush();
        await this.purgeExecutor.purgeInTransaction(request.id, tx, devHost);
        return {
          status: UserActionStatus.ACCOUNT_DELETED,
          deletionRequestId: request.id,
        };
      }
    }
    const stored = request.responseBody as DeletionAcceptedResponse | null;
    if (stored) return stored;
    return {
      status: UserActionStatus.ACCOUNT_DELETED,
      deletionRequestId: request.id,
    };
  }
}
