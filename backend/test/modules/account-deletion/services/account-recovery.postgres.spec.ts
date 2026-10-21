// @ts-nocheck
import { randomUUID, randomBytes } from 'node:crypto';
import { MikroORM } from '@mikro-orm/postgresql';
import { Migration20261020093010_AccountDeletionGracePeriod } from '@/migrations/Migration20261020093010_AccountDeletionGracePeriod';
import { User, userSchema } from '@/modules/users/entities/user.entity';
import {
  AccountDeletionRequest,
  accountDeletionRequestSchema,
} from '@/modules/account-deletion/entities/account-deletion-request.entity';
import {
  AccountDeletionState,
  DeletionRequestState,
} from '@/modules/account-deletion/enums';
import { AccountRecoveryService } from '@/modules/account-deletion/services/account-recovery.service';
import { AccountDeletionTask } from '@/modules/account-deletion/schedules/account-deletion.task';
import { OutboxService } from '@common/outbox/services/outbox.service';
import {
  OutboxMessage,
  outboxMessageSchema,
} from '@common/outbox/entities/outbox-message.entity';

const enabled = process.env.ACCOUNT_RECOVERY_DATABASE_TEST === 'true';
if (
  enabled &&
  !process.env.DATABASE_NAME?.startsWith('lifelight_account_recovery_')
) {
  throw new Error(
    'Account recovery tests require a disposable lifelight_account_recovery_ database.',
  );
}
const describeDatabase = enabled ? describe : describe.skip;

describeDatabase('Account recovery PostgreSQL', () => {
  let orm;
  const now = new Date('2026-10-20T10:00:00Z');
  const sql = (query, params = []) =>
    orm.em.fork().getConnection().execute(query, params);
  beforeAll(async () => {
    orm = await MikroORM.init({
      host: process.env.DATABASE_HOST ?? 'localhost',
      port: Number(process.env.DATABASE_PORT ?? 5432),
      user: process.env.DATABASE_USER ?? 'postgres',
      password: process.env.DATABASE_PASSWORD ?? 'postgres',
      dbName: process.env.DATABASE_NAME,
      entities: [userSchema, accountDeletionRequestSchema, outboxMessageSchema],
      pool: { min: 0, max: 4 },
    });
    await orm.schema.create();
  }, 30000);
  afterAll(async () => orm?.close(true));

  it('migration down/up preserves a cancelled tombstone and existing rows', async () => {
    const id = randomUUID();
    await orm.em.fork().insert(AccountDeletionRequest, {
      id,
      userId: null,
      idempotencyKeyHash: randomBytes(32),
      state: DeletionRequestState.CANCELLED,
      requestedAt: now,
      restoreUntil: new Date('2026-11-19T10:00:00Z'),
      attempts: 0,
    });
    const migration = new Migration20261020093010_AccountDeletionGracePeriod(
      orm.em.getDriver(),
      orm.config,
    );
    await migration.down();
    for (const query of migration.getQueries()) await sql(query);
    expect(
      (
        await sql('select state from account_deletion_requests where id = ?', [
          id,
        ])
      )[0].state,
    ).toBe('purged');
    migration.reset();
    await migration.up();
    for (const query of migration.getQueries()) await sql(query);
    expect(
      (
        await sql(
          'select restore_until from account_deletion_requests where id = ?',
          [id],
        )
      )[0].restore_until,
    ).toBeNull();
    expect(
      (
        await sql(
          'select count(*)::integer as count from account_deletion_requests',
        )
      )[0].count,
    ).toBe(1);
  });

  it('rollback refuses to turn a recoverable deletion into an immediate legacy purge', async () => {
    const id = randomUUID();
    await orm.em.fork().insert(AccountDeletionRequest, {
      id,
      userId: randomUUID(),
      idempotencyKeyHash: randomBytes(32),
      state: DeletionRequestState.PENDING,
      requestedAt: now,
      restoreUntil: new Date('2026-11-19T10:00:00Z'),
      attempts: 0,
    });
    const migration = new Migration20261020093010_AccountDeletionGracePeriod(
      orm.em.getDriver(),
      orm.config,
    );
    await migration.down();
    await expect(sql(migration.getQueries()[0])).rejects.toThrow(
      'Cannot remove recovery deadlines',
    );
    await sql('delete from account_deletion_requests where id = ?', [id]);
  });

  it('concurrent scheduler ticks enqueue each due deletion once and leave future deadlines untouched', async () => {
    const dueId = randomUUID();
    const futureId = randomUUID();
    for (const [id, restoreUntil] of [
      [dueId, now],
      [futureId, new Date(now.getTime() + 86400000)],
    ]) {
      await orm.em.fork().insert(AccountDeletionRequest, {
        id,
        userId: randomUUID(),
        state: DeletionRequestState.PENDING,
        requestedAt: now,
        restoreUntil,
        idempotencyKeyHash: randomBytes(32),
        attempts: 0,
      });
    }
    const task = () =>
      new AccountDeletionTask(orm.em.fork(), new OutboxService(), {
        accountDeletion: { purgeEnabled: true },
      });
    await Promise.all([task().dispatchDue(now), task().dispatchDue(now)]);
    const jobs = await orm.em
      .fork()
      .find(OutboxMessage, { type: 'account-purge' });
    expect(
      jobs.filter((job) => job.payload.deletionRequestId === dueId),
    ).toHaveLength(1);
    expect(jobs.some((job) => job.payload.deletionRequestId === futureId)).toBe(
      false,
    );
    expect(
      (
        await orm.em
          .fork()
          .findOneOrFail(AccountDeletionRequest, { id: futureId })
      ).state,
    ).toBe(DeletionRequestState.PENDING);
  });

  it('reactivation clears nullable user fields in the database and frees the user request key', async () => {
    const userId = randomUUID();
    const requestId = randomUUID();
    const em = orm.em.fork();
    em.persist(
      em.create(
        User,
        {
          id: userId,
          language: 'en',
          timezone: 'UTC',
          deletedAt: now,
          deletionState: AccountDeletionState.DELETION_PENDING,
          deletionRequestedAt: now,
        },
        { partial: true },
      ),
    );
    em.persist(
      em.create(
        AccountDeletionRequest,
        {
          id: requestId,
          userId,
          state: DeletionRequestState.PENDING,
          requestedAt: now,
          restoreUntil: new Date('2026-11-19T10:00:00Z'),
          idempotencyKeyHash: randomBytes(32),
          attempts: 0,
        },
        { partial: true },
      ),
    );
    await em.flush();
    await em.transactional(async (tx) => {
      const user = await tx.findOneOrFail(
        User,
        { id: userId },
        { filters: { softDelete: false } },
      );
      await new AccountRecoveryService({
        accountDeletion: { gracePeriodInSeconds: 2592000 },
      }).confirmRecovery(tx, user, true, now);
    });
    const [user] = await sql(
      'select deletion_state, deleted_at, deletion_requested_at from users where id = ?',
      [userId],
    );
    expect(user).toEqual({
      deletion_state: 'active',
      deleted_at: null,
      deletion_requested_at: null,
    });
    const [request] = await sql(
      'select state, user_id, response_body from account_deletion_requests where id = ?',
      [requestId],
    );
    expect(request).toEqual({
      state: 'cancelled',
      user_id: null,
      response_body: null,
    });
    await em.fork().insert(AccountDeletionRequest, {
      userId,
      state: DeletionRequestState.PENDING,
      requestedAt: now,
      restoreUntil: new Date('2026-11-19T10:00:00Z'),
      idempotencyKeyHash: randomBytes(32),
      attempts: 0,
    });
  });
});
