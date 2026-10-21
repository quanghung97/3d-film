// @ts-nocheck
import { randomBytes, randomUUID } from 'node:crypto';
import { jest } from '@jest/globals';
import { MikroORM } from '@mikro-orm/postgresql';

import { AccountDeletionService } from '@/modules/account-deletion/services/account-deletion.service';
import { PurgeExecutorService } from '@/modules/account-deletion/services/purge-executor.service';
import { ResidueCheckerService } from '@/modules/account-deletion/services/residue-checker.service';
import { RevocationEnqueueService } from '@/modules/account-deletion/services/revocation-enqueue.service';
import {
  LineageDetacherAdapter,
  QuotaIdentityResolverAdapter,
} from '@/modules/account-deletion/services/deletion-collaborator.adapters';
import { AccountDeletionRequest } from '@/modules/account-deletion/entities/account-deletion-request.entity';
import { DeletionRequestState } from '@/modules/account-deletion/enums';
import { SessionService } from '@/modules/auth/services/session.service';
import { AuthSession } from '@/modules/auth/entities/auth-session.entity';
import { User } from '@/modules/users/entities/user.entity';
import { DeviceToken } from '@/modules/notifications/entities/device-token.entity';
import { Interest } from '@/modules/onboarding/entities/interest.entity';
import { OutboxMessage } from '@common/outbox/entities/outbox-message.entity';

const enabled = process.env.ACCOUNT_DELETION_DATABASE_TEST === 'true';
if (
  enabled &&
  !process.env.DATABASE_NAME?.startsWith('lifelight_account_deletion_')
) {
  throw new Error(
    'Account deletion tests require a disposable lifelight_account_deletion_ database.',
  );
}
const describeDatabase = enabled ? describe : describe.skip;

describeDatabase('Immediate account deletion PostgreSQL', () => {
  let orm;
  const logger = {
    info: jest.fn(),
    warn: jest.fn(),
    error: jest.fn(),
    debug: jest.fn(),
  };
  const config = {
    accountDeletion: { gracePeriodInSeconds: 15, purgeEnabled: true },
  };

  beforeAll(async () => {
    orm = await MikroORM.init({
      host: process.env.DATABASE_HOST ?? 'localhost',
      port: Number(process.env.DATABASE_PORT ?? 5432),
      user: process.env.DATABASE_USER ?? 'postgres',
      password: process.env.DATABASE_PASSWORD ?? 'postgres',
      dbName: process.env.DATABASE_NAME,
      entities: ['src/**/*.entity.ts'],
      pool: { min: 0, max: 4 },
    });
    await orm.schema.create();
  }, 30000);
  afterAll(async () => orm?.close(true));

  async function fixture() {
    const em = orm.em.fork();
    const userId = randomUUID();
    em.persist(
      em.create(
        User,
        { id: userId, language: 'en', timezone: 'UTC' },
        { partial: true },
      ),
    );
    em.persist(
      em.create(
        DeviceToken,
        { userId, token: randomUUID(), platform: 'ios' },
        { partial: true },
      ),
    );
    em.persist(
      em.create(
        AuthSession,
        {
          userId,
          familyId: randomUUID(),
          refreshTokenHash: randomBytes(32),
          expiresAt: new Date(Date.now() + 86400000),
        },
        { partial: true },
      ),
    );
    em.persist(
      em.create(Interest, { userId, interestKey: 'career' }, { partial: true }),
    );
    await em.flush();
    return { userId, key: randomBytes(32).toString('base64url') };
  }

  function service(residue = new ResidueCheckerService(orm.em, logger)) {
    const executor = new PurgeExecutorService(
      orm.em,
      residue,
      config,
      logger,
      new RevocationEnqueueService(logger),
      new QuotaIdentityResolverAdapter(),
      new LineageDetacherAdapter(),
    );
    return new AccountDeletionService(
      orm.em.fork(),
      new SessionService(orm.em, logger),
      logger,
      config,
      executor,
    );
  }

  it('removes the user and session before responding, leaves a tombstone and never dispatches purge', async () => {
    const { userId, key } = await fixture();
    const deletion = service();
    const result = await deletion.requestDeletion(userId, key);
    const em = orm.em.fork();

    expect(result).toEqual({
      status: 'account_deleted',
      deletionRequestId: expect.any(String),
    });
    expect(
      await em.count(User, { id: userId }, { filters: { softDelete: false } }),
    ).toBe(0);
    expect(await em.count(AuthSession, { userId })).toBe(0);
    expect(await em.count(DeviceToken, { userId })).toBe(0);
    expect(await em.count(Interest, { userId })).toBe(0);
    expect(await em.count(OutboxMessage, { type: 'account-purge' })).toBe(0);
    const request = await em.findOneOrFail(AccountDeletionRequest, {
      id: result.deletionRequestId,
    });
    expect(request.state).toBe(DeletionRequestState.PURGED);
    expect(request.userId).toBeNull();
    expect(request.responseBody).toBeNull();
    expect(request.completedAt).toBeInstanceOf(Date);
    expect(request.residueCheckedAt).toBeInstanceOf(Date);
    await expect(service().requestDeletion(userId, key)).resolves.toEqual(
      result,
    );
  });

  it('rolls back deactivation, revoked sessions, token removal and the request if certification fails', async () => {
    const { userId, key } = await fixture();
    const residue = {
      verify: jest.fn(async () => ({
        clean: false,
        residues: [{ table: 'journal_entries', rows: 1 }],
      })),
    };

    await expect(service(residue).requestDeletion(userId, key)).rejects.toThrow(
      'Account deletion residue check failed',
    );

    const em = orm.em.fork();
    const user = await em.findOneOrFail(
      User,
      { id: userId },
      { filters: { softDelete: false } },
    );
    expect(user.deletionState).toBe('active');
    expect(user.deletedAt).toBeNull();
    expect(user.deletionRequestedAt).toBeNull();
    expect(
      (await em.findOneOrFail(AuthSession, { userId })).revokedAt,
    ).toBeNull();
    expect(await em.count(DeviceToken, { userId })).toBe(1);
    expect(await em.count(Interest, { userId })).toBe(1);
    expect(await em.count(AccountDeletionRequest, { userId })).toBe(0);
    expect(await em.count(OutboxMessage, { type: 'account-purge' })).toBe(0);
    // A failed request leaves its key reusable rather than a partial deletion.
    await expect(service().requestDeletion(userId, key)).resolves.toMatchObject(
      {
        status: 'account_deleted',
      },
    );
  });
});
