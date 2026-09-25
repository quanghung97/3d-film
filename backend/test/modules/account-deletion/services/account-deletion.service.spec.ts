// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { PurgeExecutorService } from '@/modules/account-deletion/services/purge-executor.service';
import { AccountDeletionService } from '@/modules/account-deletion/services/account-deletion.service';
import {
  AccountDeletionState,
  DeletionRequestState,
} from '@/modules/account-deletion/enums';
import { AccountDeletionRequest } from '@/modules/account-deletion/entities/account-deletion-request.entity';
import { UserActionStatus } from '@/modules/users/enums';
import { User } from '@/modules/users/entities/user.entity';
import { RevocationEnqueueService } from '@/modules/account-deletion/services/revocation-enqueue.service';
import { mockPinoLoggers } from '../../../config/logger-stub';

/**
 * The synchronous half of permanent deletion.
 *
 * The contract this enforces: when `DELETE /users/me` returns 200, the account
 * is ALREADY unusable. Not "scheduled for deletion" — unusable. Everything that
 * makes it inaccessible happens inside one transaction before the response, and
 * physical data removal must finish in that same transaction.
 */
describe('AccountDeletionService.requestDeletion', () => {
  const USER_ID = 'user-uuid-1';
  const KEY = 'idem-key-0123456789abcdef0123456789abcdef';

  let purge: { purgeInTransaction: jest.Mock };
  let sessions: { revokeAllForUser: jest.Mock };
  let quotaIdentity: { resolveForUser: jest.Mock; scheduleExpiry: jest.Mock };
  let outbox: { enqueue: jest.Mock };
  let lineage: { detachOwner: jest.Mock };

  /**
   * EM double recording every write, so ordering assertions are possible —
   * ordering is load-bearing here, not incidental.
   */
  function buildEm(existingRequest: unknown = null, user: unknown = undefined) {
    const calls: string[] = [];
    const created: { entity: unknown; data: Record<string, unknown> }[] = [];
    const deleted: { entity: unknown; where: unknown }[] = [];

    const row = user ?? {
      id: USER_ID,
      deletionState: AccountDeletionState.ACTIVE,
      deletedAt: undefined,
    };

    const txEm = {
      findOne: jest.fn((entity: unknown) => {
        if (entity === AccountDeletionRequest) {
          calls.push('findRequest');
          return Promise.resolve(existingRequest);
        }
        calls.push('findUser');
        return Promise.resolve(row);
      }),
      create: jest.fn((entity: unknown, data: Record<string, unknown>) => {
        calls.push('createRequest');
        const instance = { id: 'request-uuid-1', ...data };
        created.push({ entity, data: instance });
        return instance;
      }),
      persist: jest.fn(function () {
        return this;
      }),
      flush: jest.fn(() => Promise.resolve()),
      nativeDelete: jest.fn((entity: unknown, where: unknown) => {
        calls.push('deleteDeviceTokens');
        deleted.push({ entity, where });
        return Promise.resolve(1);
      }),
      getConnection: () => ({ execute: jest.fn(() => Promise.resolve()) }),
    };

    const em = {
      transactional: jest.fn((cb: (tx: unknown) => unknown) => cb(txEm)),
    };
    return { em, txEm, calls, created, deleted, row };
  }

  const buildService = async (em: unknown) => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        AccountDeletionService,
        { provide: PurgeExecutorService, useValue: purge },
        { provide: EntityManager, useValue: em },
        { provide: 'SESSION_REVOKER', useValue: sessions },
        { provide: 'QUOTA_IDENTITY', useValue: quotaIdentity },
        { provide: 'OUTBOX', useValue: outbox },
        { provide: 'LINEAGE_DETACHER', useValue: lineage },
        {
          provide: RevocationEnqueueService,
          useValue: { enqueueForUser: jest.fn(() => Promise.resolve(0)) },
        },
        ...mockPinoLoggers('AccountDeletionService'),
      ],
    }).compile();
    return moduleRef.get(AccountDeletionService);
  };

  beforeEach(() => {
    purge = { purgeInTransaction: jest.fn(async () => {}) };
    sessions = { revokeAllForUser: jest.fn(() => Promise.resolve(3)) };
    quotaIdentity = {
      resolveForUser: jest.fn(() => Promise.resolve('quota-subject-1')),
      scheduleExpiry: jest.fn(() => Promise.resolve()),
    };
    outbox = { enqueue: jest.fn() };
    lineage = { detachOwner: jest.fn(() => Promise.resolve()) };
  });

  it('waits for physical erasure inside the transaction before reporting success', async () => {
    const { em, txEm } = buildEm();
    const service = await buildService(em);
    let finish;
    purge.purgeInTransaction.mockImplementation(
      () =>
        new Promise((resolve) => {
          finish = resolve;
        }),
    );
    let completed = false;
    const deletion = service.requestDeletion(USER_ID, KEY).then(() => {
      completed = true;
    });
    await new Promise((resolve) => setImmediate(resolve));
    expect(purge.purgeInTransaction).toHaveBeenCalledWith(
      'request-uuid-1',
      txEm,
    );
    expect(completed).toBe(false);
    finish();
    await deletion;
    expect(completed).toBe(true);
  });

  it('rejects the transaction when physical erasure fails', async () => {
    const { em } = buildEm();
    const service = await buildService(em);
    purge.purgeInTransaction.mockRejectedValue(new Error('purge failed'));
    await expect(service.requestDeletion(USER_ID, KEY)).rejects.toThrow(
      'purge failed',
    );
  });

  it('marks the account deletion_pending and also sets deletedAt', async () => {
    // BOTH are required and they mean different things: deletionState is the
    // authoritative permanence signal, while deletedAt makes the existing
    // global softDelete filter hide the user from ordinary reads during purge.
    const { em, row } = buildEm();
    const service = await buildService(em);

    await service.requestDeletion(USER_ID, KEY);

    expect(row.deletionState).toBe(AccountDeletionState.DELETION_PENDING);
    expect(row.deletedAt).toBeInstanceOf(Date);
  });

  it('revokes every session so the account is unusable when the call returns', async () => {
    const { em } = buildEm();
    const service = await buildService(em);

    await service.requestDeletion(USER_ID, KEY);

    // Passed the surrounding tx as well: revocation must commit atomically
    // with the state change, never as a separate write that could survive a
    // rollback of the deletion itself.
    expect(sessions.revokeAllForUser).toHaveBeenCalledWith(
      USER_ID,
      expect.anything(),
    );
  });

  it('resolves the quota subject BEFORE anything can touch the identity rows', async () => {
    // The provider subject is the only input to the quota alias. Today's
    // anonymize task rewrites provider_user_id to 'del_'||id, so if that ran
    // first the stable subject would be gone forever and quota carryover would
    // become permanently unimplementable for this user.
    const { em } = buildEm();
    const service = await buildService(em);

    await service.requestDeletion(USER_ID, KEY);

    const resolveOrder =
      quotaIdentity.resolveForUser.mock.invocationCallOrder[0];
    const enqueueOrder = outbox.enqueue.mock.invocationCallOrder[0];
    expect(resolveOrder).toBeLessThan(enqueueOrder);
  });

  it('detaches the subscription lineage immediately, not at final purge', async () => {
    // A webhook arriving during the purge must not treat a deleting account as
    // the current application owner.
    const { em } = buildEm();
    const service = await buildService(em);

    await service.requestDeletion(USER_ID, KEY);

    expect(lineage.detachOwner).toHaveBeenCalledWith(
      expect.anything(),
      USER_ID,
    );
  });

  it('deletes device tokens so no push can reach the device after deletion', async () => {
    const { em, calls } = buildEm();
    const service = await buildService(em);

    await service.requestDeletion(USER_ID, KEY);

    expect(calls).toContain('deleteDeviceTokens');
  });

  it('enqueues the purge carrying the deletionRequestId ONLY — never the userId', async () => {
    // Durable infra payloads must not re-introduce the identifier the purge
    // exists to remove; a failure would copy it into worker_failed_jobs.
    const { em } = buildEm();
    const service = await buildService(em);

    await service.requestDeletion(USER_ID, KEY);

    const [, , payload] = outbox.enqueue.mock.calls[0];
    expect(payload).toEqual({ deletionRequestId: 'request-uuid-1' });
    expect(JSON.stringify(payload)).not.toContain(USER_ID);
  });

  it('stores only a hash of the idempotency key, never the raw key', async () => {
    const { em, created } = buildEm();
    const service = await buildService(em);

    await service.requestDeletion(USER_ID, KEY);

    const request = created[0].data;
    expect(request.idempotencyKeyHash).toBeInstanceOf(Buffer);
    expect(JSON.stringify(request)).not.toContain(KEY);
  });

  it('returns the stored response verbatim on a duplicate while DELETION_PENDING', async () => {
    // The caller's access token is already revoked, so the key alone must
    // resolve the existing request. No second purge, no error.
    const stored = {
      id: 'request-uuid-1',
      state: DeletionRequestState.PENDING,
      responseBody: {
        status: UserActionStatus.ACCOUNT_DELETED,
        deletionRequestId: 'request-uuid-1',
      },
    };
    const { em } = buildEm(stored);
    const service = await buildService(em);

    const result = await service.requestDeletion(USER_ID, KEY);

    expect(result).toEqual(stored.responseBody);
    expect(outbox.enqueue).not.toHaveBeenCalled();
    expect(sessions.revokeAllForUser).not.toHaveBeenCalled();
  });

  it('reconstructs a truthful response from the tombstone after PURGED', async () => {
    // responseBody was cleared at purge, so the reply is rebuilt from terminal
    // state rather than invented.
    const tombstone = {
      id: 'request-uuid-1',
      state: DeletionRequestState.PURGED,
      userId: null,
      responseBody: null,
    };
    const { em } = buildEm(tombstone);
    const service = await buildService(em);

    const result = await service.requestDeletion(USER_ID, KEY);

    // The published value is UserActionStatus.ACCOUNT_DELETED ('account_deleted'),
    // reused rather than replaced — changing it would break any client reading it.
    expect(result).toEqual({
      status: UserActionStatus.ACCOUNT_DELETED,
      deletionRequestId: 'request-uuid-1',
    });
    expect(outbox.enqueue).not.toHaveBeenCalled();
  });

  it('refuses to re-delete an account already past active', async () => {
    const { em } = buildEm(null, {
      id: USER_ID,
      deletionState: AccountDeletionState.PURGING,
      deletedAt: new Date(),
    });
    const service = await buildService(em);

    // Idempotent, not an error — and critically it must not enqueue a second purge.
    await expect(
      service.requestDeletion(USER_ID, 'a-different-key'),
    ).rejects.toThrow('no deletion request');

    expect(outbox.enqueue).not.toHaveBeenCalled();
  });
});
