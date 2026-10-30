import { Inject, Injectable } from '@nestjs/common';
import { LockMode } from '@mikro-orm/core';
import type { EntityManager } from '@mikro-orm/postgresql';

import { AppException } from '@common/exceptions';
import type { AppConfig } from '@/config/app.config';
import { User } from '@/modules/users/entities/user.entity';
import { AccountDeletionRequest } from '../entities/account-deletion-request.entity';
import { AccountDeletionState, DeletionRequestState } from '../enums';
import { ACCOUNT_DELETION_GRACE_PERIOD_MS } from '../constants';

/** A verified provider identifies the account; request -> user locks match purge. */
@Injectable()
export class AccountRecoveryService {
  constructor(@Inject('APP_CONFIG') private readonly config: AppConfig) {}

  async confirmRecovery(
    tx: EntityManager,
    user: User,
    confirmed: boolean,
    now: Date,
  ): Promise<void> {
    const request = await tx.findOne(
      AccountDeletionRequest,
      { userId: user.id },
      { lockMode: LockMode.PESSIMISTIC_WRITE, refresh: true },
    );
    if (!request) throw new AppException('AUTH-011', 409);
    await tx.refresh(user, {
      filters: { softDelete: false },
      lockMode: LockMode.PESSIMISTIC_WRITE,
    });
    if (user.deletionState === AccountDeletionState.ACTIVE && !user.deletedAt)
      return;
    if (
      user.deletionState !== AccountDeletionState.DELETION_PENDING ||
      request?.state !== DeletionRequestState.PENDING ||
      !request.restoreUntil ||
      request.restoreUntil.getTime() <= now.getTime()
    ) {
      throw new AppException('AUTH-011', 409);
    }
    if (!confirmed) {
      throw new AppException('AUTH-015', 409, {
        ACCOUNT_DELETION_GRACE_PERIOD_IN_SECONDS:
          this.config.accountDeletion.gracePeriodInSeconds,
      });
    }

    request.state = DeletionRequestState.CANCELLED;
    request.userId = null;
    request.responseBody = null;
    request.completedAt = now;
    request.expiresAt = new Date(
      now.getTime() + ACCOUNT_DELETION_GRACE_PERIOD_MS,
    );
    user.deletionState = AccountDeletionState.ACTIVE;
    user.deletedAt = undefined;
    user.deletionRequestedAt = undefined;
    await tx.flush();
  }
}
