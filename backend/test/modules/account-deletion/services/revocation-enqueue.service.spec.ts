// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { RevocationEnqueueService } from '@/modules/account-deletion/services/revocation-enqueue.service';
import { ProviderRevocationJob } from '@/modules/account-deletion/entities/provider-revocation-job.entity';
import { UserOAuthIdentity } from '@/modules/users/entities/user-oauth-identity.entity';
import { mockPinoLoggers } from '../../../config/logger-stub';

/**
 * Copying the Apple credential OUT of `user_oauth_identities` before the purge
 * destroys that row.
 *
 * Without this step revocation is impossible by construction: the purge deletes
 * the identity (and with it the only stored refresh token), so any later retry
 * has nothing to present to Apple. That was the state of the code before this
 * service existed — a table with no producer.
 */
describe('RevocationEnqueueService.enqueueForUser', () => {
  const USER_ID = 'user-uuid-1';
  const REQUEST_ID = 'request-uuid-1';

  function buildTx(identities: unknown[]) {
    const created: Record<string, unknown>[] = [];
    return {
      created,
      tx: {
        find: jest.fn(() => Promise.resolve(identities)),
        create: jest.fn((_e: unknown, data: Record<string, unknown>) => {
          created.push(data);
          return data;
        }),
        persist: jest.fn(function () {
          return this;
        }),
      },
    };
  }

  const buildService = async () => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        RevocationEnqueueService,
        { provide: EntityManager, useValue: {} },
        ...mockPinoLoggers('RevocationEnqueueService'),
      ],
    }).compile();
    return moduleRef.get(RevocationEnqueueService);
  };

  it('creates a revocation job from an Apple identity that has a credential', async () => {
    const { tx, created } = buildTx([
      {
        provider: 'apple',
        providerRefreshToken: 'apple-refresh-1',
      },
    ]);
    const service = await buildService();

    const count = await service.enqueueForUser(tx, USER_ID, REQUEST_ID);

    expect(count).toBe(1);
    expect(created[0]).toEqual(
      expect.objectContaining({
        deletionRequestId: REQUEST_ID,
        provider: 'apple',
        providerRefreshToken: 'apple-refresh-1',
        state: 'pending',
      }),
    );
  });

  it('never writes a userId or provider subject onto the job', async () => {
    // The job deliberately outlives the account. Carrying an identifier would
    // re-introduce exactly what the purge exists to erase.
    const { tx, created } = buildTx([
      {
        provider: 'apple',
        providerUserId: 'apple-sub-1',
        userId: USER_ID,
        providerRefreshToken: 'apple-refresh-1',
      },
    ]);
    const service = await buildService();

    await service.enqueueForUser(tx, USER_ID, REQUEST_ID);

    const serialized = JSON.stringify(created[0]);
    expect(serialized).not.toContain(USER_ID);
    expect(serialized).not.toContain('apple-sub-1');
  });

  it('skips an Apple identity captured before the credential existed', async () => {
    // Every identity that signed in before capture shipped has no token. There
    // is nothing to revoke, and a job with no credential would retry forever.
    const { tx, created } = buildTx([
      { provider: 'apple', providerRefreshToken: null },
    ]);
    const service = await buildService();

    const count = await service.enqueueForUser(tx, USER_ID, REQUEST_ID);

    expect(count).toBe(0);
    expect(created).toHaveLength(0);
  });

  it('ignores non-Apple providers', async () => {
    // Only Apple carries a revocation obligation; Google/Facebook grants are
    // deliberately left alone.
    const { tx, created } = buildTx([
      { provider: 'google', providerRefreshToken: 'google-refresh' },
      { provider: 'facebook', providerRefreshToken: 'fb-token' },
    ]);
    const service = await buildService();

    const count = await service.enqueueForUser(tx, USER_ID, REQUEST_ID);

    expect(count).toBe(0);
    expect(created).toHaveLength(0);
  });

  it('enqueues one job per revocable Apple identity', async () => {
    const { tx, created } = buildTx([
      { provider: 'apple', providerRefreshToken: 'token-a' },
      { provider: 'apple', providerRefreshToken: 'token-b' },
    ]);
    const service = await buildService();

    const count = await service.enqueueForUser(tx, USER_ID, REQUEST_ID);

    expect(count).toBe(2);
    expect(created).toHaveLength(2);
  });

  it('never throws — a provider problem must not block the deletion', async () => {
    const tx = {
      find: jest.fn(() => Promise.reject(new Error('db exploded'))),
      create: jest.fn(),
      persist: jest.fn(),
    };
    const service = await buildService();

    await expect(
      service.enqueueForUser(tx, USER_ID, REQUEST_ID),
    ).resolves.toBe(0);
  });
});
