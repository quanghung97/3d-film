// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { ServiceUnavailableException } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { LockMode } from '@mikro-orm/core';
import { appConfigFactory } from '@/config/app.config';
import { validate } from '@/config/config.validation';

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
 * Every accepted deletion makes the account unusable in one transaction.
 * The special 15-second configuration also completes physical erasure inside
 * that transaction; other values retain data through the recovery deadline.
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
      refresh: jest.fn(async () => {}),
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

  const buildService = async (
    em: unknown,
    gracePeriodInSeconds?: string,
    purgeEnabled = true,
  ) => {
    const values = validate({
      AWS_REGION: 'ap-southeast-1',
      JWT_SECRET: 'test-jwt-secret',
      JWT_REFRESH_SECRET: 'test-refresh-secret',
      ENCRYPTION_KEY: 'a'.repeat(64),
      QUOTA_ALIAS_HMAC_SECRET: 'b'.repeat(64),
      STORAGE_ENDPOINT: 'http://localhost:9000',
      STORAGE_BUCKET: 'test-bucket',
      GRPC_TARGET_HOST: 'grpc.example.com',
      PARTNER_API_KEY: 'test-key',
      REST_TARGET_BASE_URL: 'https://rest.example.com',
      ...(gracePeriodInSeconds === undefined
        ? {}
        : { ACCOUNT_DELETION_GRACE_PERIOD_IN_SECONDS: gracePeriodInSeconds }),
    });
    const config = appConfigFactory({ get: (key: string) => values[key] });
    config.accountDeletion.purgeEnabled = purgeEnabled;
    const moduleRef = await Test.createTestingModule({
      providers: [
        AccountDeletionService,
        { provide: PurgeExecutorService, useValue: purge },
        { provide: EntityManager, useValue: em },
        { provide: 'APP_CONFIG', useValue: config },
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

  it('deactivates now but preserves data for exactly 30 days', async () => {
    const { em, created } = buildEm();
    const service = await buildService(em);
    const now = new Date('2026-10-20T10:00:00Z');
    const result = await service.requestDeletion(USER_ID, KEY, now);
    expect(created[0].data.restoreUntil).toEqual(
      new Date('2026-11-19T10:00:00Z'),
    );
    expect(result.scheduledDeletionAt).toBe('2026-11-19T10:00:00.000Z');
    expect(purge.purgeInTransaction).not.toHaveBeenCalled();
  });

  it.each([
    ['14', '2026-10-20T10:00:14.000Z'],
    ['16', '2026-10-20T10:00:16.000Z'],
    ['1296000', '2026-11-04T10:00:00.000Z'],
  ])('schedules deletion after %s seconds', async (seconds, deadline) => {
    const { em, created } = buildEm();
    const service = await buildService(em, seconds);

    const result = await service.requestDeletion(
      USER_ID,
      KEY,
      new Date('2026-10-20T10:00:00Z'),
    );

    expect(created[0].data.restoreUntil).toEqual(new Date(deadline));
    expect(result.scheduledDeletionAt).toBe(deadline);
    expect(purge.purgeInTransaction).not.toHaveBeenCalled();
  });

  it.each([true, false])(
    'erases immediately for a dev host regardless of the purge gate (purgeEnabled=%s)',
    async (purgeEnabled) => {
      const { em, created } = buildEm();
      const service = await buildService(em, undefined, purgeEnabled);
      const now = new Date('2026-10-20T10:00:00Z');

      const result = await service.requestDeletion(USER_ID, KEY, now, true);

      expect(created[0].data.restoreUntil).toEqual(now);
      expect(result.scheduledDeletionAt).toBeUndefined();
      expect(purge.purgeInTransaction).toHaveBeenCalledWith(
        'request-uuid-1',
        expect.anything(),
        true,
      );
    },
  );

  it('still requires the purge gate for the 15-second mode off a dev host', async () => {
    const { em } = buildEm();
    const service = await buildService(em, '15', false);

    await expect(service.requestDeletion(USER_ID, KEY)).rejects.toBeInstanceOf(
      ServiceUnavailableException,
    );
  });

  it('erases immediately in the acceptance transaction only when configured as 15', async () => {
    const { em, txEm, created, row } = buildEm();
    const service = await buildService(em, '15');
    const now = new Date('2026-10-20T10:00:00Z');
    let finishPurge: () => void;
    let startPurge: () => void;
    const started = new Promise<void>((resolve) => {
      startPurge = resolve;
    });
    const purging = new Promise<void>((resolve) => {
      finishPurge = resolve;
    });
    purge.purgeInTransaction.mockImplementation(async () => {
      expect(row.deletionState).toBe(AccountDeletionState.DELETION_PENDING);
      expect(sessions.revokeAllForUser).toHaveBeenCalledWith(USER_ID, txEm);
      startPurge();
      await purging;
    });
    let responded = false;
    const deletion = service
      .requestDeletion(USER_ID, KEY, now)
      .then((result) => {
        responded = true;
        return result;
      });
    await started;
    expect(purge.purgeInTransaction).toHaveBeenCalledWith(
      'request-uuid-1',
      txEm,
      false,
    );
    expect(created[0].data.restoreUntil).toEqual(now);
    expect(responded).toBe(false);
    expect(outbox.enqueue).not.toHaveBeenCalled();

    finishPurge();
    await expect(deletion).resolves.toEqual({
      status: UserActionStatus.ACCOUNT_DELETED,
      deletionRequestId: 'request-uuid-1',
    });
    expect(created[0].data.responseBody).toBeUndefined();
  });

  it('rejects immediate deletion before any writes when purge is disabled', async () => {
    const { em, txEm, row } = buildEm();
    const service = await buildService(em, '15', false);

    await expect(service.requestDeletion(USER_ID, KEY)).rejects.toBeInstanceOf(
      ServiceUnavailableException,
    );

    expect(row.deletionState).toBe(AccountDeletionState.ACTIVE);
    expect(sessions.revokeAllForUser).not.toHaveBeenCalled();
    expect(txEm.nativeDelete).not.toHaveBeenCalled();
    expect(txEm.persist).not.toHaveBeenCalled();
    expect(purge.purgeInTransaction).not.toHaveBeenCalled();
    expect(outbox.enqueue).not.toHaveBeenCalled();
  });

  it('propagates immediate purge failure without reporting deletion success', async () => {
    const { em } = buildEm();
    const service = await buildService(em, '15');
    purge.purgeInTransaction.mockRejectedValue(
      new Error('residue check failed'),
    );

    await expect(service.requestDeletion(USER_ID, KEY)).rejects.toThrow(
      'residue check failed',
    );
    expect(outbox.enqueue).not.toHaveBeenCalled();
  });

  it('finishes a pending deletion before responding after switching to immediate mode', async () => {
    const first = buildEm();
    const service = await buildService(first.em, '1296000');
    const accepted = await service.requestDeletion(
      USER_ID,
      KEY,
      new Date('2026-10-20T10:00:00Z'),
    );
    const pending = { ...first.created[0].data, responseBody: accepted };
    const retry = buildEm(pending);
    const redeployed = await buildService(retry.em, '15');
    const now = new Date('2026-10-21T10:00:00Z');
    let finishPurge: () => void;
    const purging = new Promise<void>((resolve) => {
      finishPurge = resolve;
    });
    purge.purgeInTransaction.mockImplementation(async () => {
      expect(pending.restoreUntil).toEqual(now);
      expect(pending.responseBody).toBeNull();
      await purging;
    });
    let responded = false;
    const deletion = redeployed
      .requestDeletion(USER_ID, KEY, now)
      .then((result) => {
        responded = true;
        return result;
      });
    await new Promise((resolve) => setImmediate(resolve));
    expect(purge.purgeInTransaction).toHaveBeenCalledWith(
      pending.id,
      retry.txEm,
      false,
    );
    expect(responded).toBe(false);

    finishPurge();
    await expect(deletion).resolves.toEqual({
      status: UserActionStatus.ACCOUNT_DELETED,
      deletionRequestId: pending.id,
    });
    expect(retry.created).toHaveLength(0);
    expect(outbox.enqueue).not.toHaveBeenCalled();
  });

  it('finishes a pending deletion submitted again under a different key in immediate mode', async () => {
    const pending = {
      id: 'request-uuid-1',
      userId: USER_ID,
      state: DeletionRequestState.PENDING,
      restoreUntil: new Date('2026-11-19T10:00:00Z'),
      responseBody: { scheduledDeletionAt: '2026-11-19T10:00:00.000Z' },
    };
    const { em, txEm, created } = buildEm(pending, {
      id: USER_ID,
      deletionState: AccountDeletionState.DELETION_PENDING,
    });
    txEm.findOne.mockResolvedValueOnce(null);
    const service = await buildService(em, '15');

    await expect(
      service.requestDeletion(USER_ID, 'a-different-key'),
    ).resolves.toEqual({
      status: UserActionStatus.ACCOUNT_DELETED,
      deletionRequestId: pending.id,
    });
    expect(purge.purgeInTransaction).toHaveBeenCalledWith(
      pending.id,
      txEm,
      false,
    );
    expect(txEm.findOne).not.toHaveBeenCalledWith(
      User,
      expect.anything(),
      expect.anything(),
    );
    expect(txEm.refresh).toHaveBeenCalledWith(pending, {
      lockMode: LockMode.PESSIMISTIC_WRITE,
    });
    expect(created).toHaveLength(0);
  });

  it.each([
    DeletionRequestState.PURGING,
    DeletionRequestState.FAILED,
    DeletionRequestState.RESIDUE_FAILED,
    DeletionRequestState.CANCELLED,
  ])(
    'refuses to report immediate success for a %s request that cannot be certified',
    async (state) => {
      const pending = {
        id: 'request-uuid-1',
        userId: USER_ID,
        state,
        restoreUntil: new Date('2026-11-19T10:00:00Z'),
        responseBody: { scheduledDeletionAt: '2026-11-19T10:00:00.000Z' },
      };
      const { em } = buildEm(pending);
      const service = await buildService(em, '15');

      await expect(
        service.requestDeletion(USER_ID, KEY),
      ).rejects.toBeInstanceOf(ServiceUnavailableException);
      expect(purge.purgeInTransaction).not.toHaveBeenCalled();
    },
  );

  it('rejects a pending immediate deletion without reporting success when purge is disabled', async () => {
    const pending = {
      id: 'request-uuid-1',
      userId: USER_ID,
      state: DeletionRequestState.PENDING,
      restoreUntil: new Date('2026-11-19T10:00:00Z'),
      responseBody: { scheduledDeletionAt: '2026-11-19T10:00:00.000Z' },
    };
    const { em } = buildEm(pending);
    const service = await buildService(em, '15', false);

    await expect(service.requestDeletion(USER_ID, KEY)).rejects.toBeInstanceOf(
      ServiceUnavailableException,
    );
    expect(pending.restoreUntil).toEqual(new Date('2026-11-19T10:00:00Z'));
    expect(purge.purgeInTransaction).not.toHaveBeenCalled();
  });

  it('preserves the accepted deadline when switching between deferred configurations', async () => {
    const stored = {
      id: 'request-uuid-1',
      userId: USER_ID,
      state: DeletionRequestState.PENDING,
      restoreUntil: new Date('2026-11-19T10:00:00Z'),
      responseBody: {
        status: UserActionStatus.ACCOUNT_DELETED,
        deletionRequestId: 'request-uuid-1',
        scheduledDeletionAt: '2026-11-19T10:00:00.000Z',
      },
    };
    const { em } = buildEm(stored);
    const service = await buildService(em, '16');

    await expect(service.requestDeletion(USER_ID, KEY)).resolves.toEqual(
      stored.responseBody,
    );
    expect(stored.restoreUntil).toEqual(new Date('2026-11-19T10:00:00Z'));
    expect(purge.purgeInTransaction).not.toHaveBeenCalled();
  });

  it('does not depend on immediate physical erasure to accept deactivation', async () => {
    const { em } = buildEm();
    const service = await buildService(em);
    purge.purgeInTransaction.mockRejectedValue(new Error('purge failed'));
    await expect(service.requestDeletion(USER_ID, KEY)).resolves.toMatchObject({
      status: UserActionStatus.ACCOUNT_DELETED,
    });
    expect(purge.purgeInTransaction).not.toHaveBeenCalled();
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

  it('keeps quota ownership and subscription lineage through the grace period', async () => {
    const { em } = buildEm();
    const service = await buildService(em);
    await service.requestDeletion(USER_ID, KEY);
    expect(quotaIdentity.scheduleExpiry).not.toHaveBeenCalled();
    expect(lineage.detachOwner).not.toHaveBeenCalled();
  });

  it('deletes device tokens so no push can reach the device after deletion', async () => {
    const { em, calls } = buildEm();
    const service = await buildService(em);

    await service.requestDeletion(USER_ID, KEY);

    expect(calls).toContain('deleteDeviceTokens');
  });

  it('leaves purge dispatch to the due-request scheduler', async () => {
    const { em } = buildEm();
    const service = await buildService(em);
    await service.requestDeletion(USER_ID, KEY);
    expect(outbox.enqueue).not.toHaveBeenCalled();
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
