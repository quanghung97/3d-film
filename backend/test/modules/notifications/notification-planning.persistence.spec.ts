// @ts-nocheck
import { jest } from '@jest/globals';
import { randomUUID } from 'node:crypto';
import { execFile } from 'node:child_process';
import { promisify } from 'node:util';
import { rm } from 'node:fs/promises';
import { join } from 'node:path';
import { MikroORM } from '@mikro-orm/postgresql';
import { User, userSchema } from '@/modules/users/entities/user.entity';
import {
  BirthData,
  birthDataSchema,
} from '@/modules/identity/entities/birth-data.entity';
import {
  Notification,
  notificationSchema,
} from '@/modules/notifications/entities/notification.entity';
import {
  NotificationPeriodCache,
  notificationPeriodCacheSchema,
} from '@/modules/notifications/entities/notification-period-cache.entity';
import {
  NotificationUpcomingCache,
  notificationUpcomingCacheSchema,
} from '@/modules/notifications/entities/notification-upcoming-cache.entity';
import { NotificationPlanningService } from '@/modules/notifications/services/notification-planning.service';
import { NotificationPeriodCacheService } from '@/modules/notifications/services/notification-period-cache.service';
import { NotificationUpcomingCacheService } from '@/modules/notifications/services/notification-upcoming-cache.service';
import { EventNotificationPlannerService } from '@/modules/notifications/services/event-notification-planner.service';
import { NotificationService } from '@/modules/notifications/services/notification.service';
import { NotificationType } from '@common/enums';
import { reminderSendSchema } from '@/modules/notifications/entities/reminder-send.entity';
import { EngagementPushTask } from '@/modules/notifications/schedules/engagement-push.task';
import { NotificationPlanningSubscriber } from '@/modules/notifications/subscribers/notification-planning.subscriber';
import { UsersService } from '@/modules/users/services/users.service';
import { userOnboardingSchema } from '@/modules/onboarding/entities/user-onboarding.entity';
import { consentSchema } from '@/modules/onboarding/entities/consent.entity';

const enabled = process.env.NOTIFICATION_PLANNING_DATABASE_TEST === 'true';
if (
  enabled &&
  !process.env.DATABASE_NAME?.startsWith('astara_notifications_planning_')
) {
  throw new Error(
    'Planning persistence tests require a disposable astara_notifications_planning_ database.',
  );
}
const describeDatabase = enabled ? describe : describe.skip;
const execFileAsync = promisify(execFile);
const baseMigration = 'Migration20261014064916_NotificationPlanning';
const periodPersistenceMigration =
  'Migration20261016130000_PeriodCachePersistence';
const periodLanguageMigration = 'Migration20261016140000_PeriodCacheLanguage';
const dueIndex = 'users_notification_next_plan_at_id_index';
const future = new Date('2099-01-01T00:00:00Z');

describeDatabase('Notification planning on PostgreSQL', () => {
  let orm, legacyBefore;
  const legacyId = randomUUID();
  const logger = { warn: jest.fn(), error: jest.fn() };
  const sql = (query, params = []) => orm.em.fork().execute(query, params);
  const migrate = (script, migration) =>
    execFileAsync('npm', ['run', script, '--', '--only', migration], {
      cwd: process.cwd(),
      env: process.env,
    });
  const tick = async (planning) =>
    planning.dispatchDue(
      new Date(
        (
          await sql("select clock_timestamp() + interval '1 second' as cutoff")
        )[0].cutoff,
      ),
    );
  const fetch = (id) =>
    orm.em.fork().findOneOrFail(User, { id }, { filters: false });
  const edit = async (entity, id, data) => {
    const em = orm.em.fork();
    const row = await em.findOneOrFail(entity, { id }, { filters: false });
    Object.assign(row, data);
    await em.flush();
    return row;
  };
  const seedUser = async (data = {}) => {
    const em = orm.em.fork();
    const user = em.create(
      User,
      {
        id: randomUUID(),
        timezone: 'UTC',
        language: 'en',
        notificationNextPlanAt: future,
        ...data,
      },
      { partial: true },
    );
    await em.persist(user).flush();
    return user;
  };
  const seedBirth = async (user) => {
    const em = orm.em.fork();
    const birth = em.create(
      BirthData,
      {
        ownerUserId: user.id,
        chartId: 'chart-1',
        customerId: 'customer-1',
        chartResult: {
          mode: 'western',
          period: { planetaryPeriods: { majorPeriods: [] } },
        },
      },
      { partial: true },
    );
    await em.persist(birth).flush();
    return birth;
  };
  const setup = (
    planner = { planUser: jest.fn().mockResolvedValue(true) },
    dispatch = jest.fn().mockResolvedValue(undefined),
  ) => ({
    planner,
    dispatch,
    planning: new NotificationPlanningService(
      orm.em,
      { dispatch, getBacklog: jest.fn().mockResolvedValue(0) },
      planner,
      logger,
      { notifications: { planMaxPerTick: 10 } },
    ),
  });
  const notifications = () =>
    new NotificationService(
      orm.em,
      { dispatch: jest.fn() },
      { translate: (key) => key },
      logger,
      { planUser: jest.fn().mockResolvedValue(true) },
    );
  const context = (user, chartId = 'chart-1') => ({
    chartId,
    timezone: user.timezone,
    mode: user.conversationMode,
    language: user.language,
    planningVersion: user.notificationPlanVersion,
  });
  const seedIntent = async (user, dueAt = future) => {
    const em = orm.em.fork();
    const row = em.create(
      Notification,
      {
        userId: user.id,
        type: NotificationType.UPCOMING_EVENT,
        title: 'title',
        body: 'body',
        status: 'pending',
        dedupKey: `keep:${user.id}`,
        dueAt,
        data: { delivery: { context: context(user) } },
      },
      { partial: true },
    );
    await em.persist(row).flush();
    return row;
  };

  beforeAll(async () => {
    orm = await MikroORM.init({
      host: process.env.DATABASE_HOST,
      port: Number(process.env.DATABASE_PORT),
      dbName: process.env.DATABASE_NAME,
      user: process.env.DATABASE_USER,
      password: process.env.DATABASE_PASSWORD,
      entities: [
        userSchema,
        birthDataSchema,
        notificationSchema,
        notificationPeriodCacheSchema,
        notificationUpcomingCacheSchema,
        reminderSendSchema,
        userOnboardingSchema,
        consentSchema,
      ],
      subscribers: [NotificationPlanningSubscriber],
    });
    await sql('drop schema public cascade');
    await sql('create schema public');
    await orm.schema.create();
    // Build the pre-change schema so the migration is tested on existing rows.
    await sql(
      'drop table notification_upcoming_caches, notification_period_caches',
    );
    await sql(
      'alter table birth_data drop chart_result_expires_at, drop chart_result_language',
    );
    await sql(`drop index "${dueIndex}"`);
    await sql(
      'alter table users drop notification_next_plan_at, drop notification_plan_version, drop notification_plan_lease_token, drop notification_plan_lease_until, drop notification_plan_started_at',
    );
    await sql(
      'insert into users (id, language, timezone, created_at, updated_at) values (?, ?, ?, now(), now())',
      [legacyId, 'en', 'UTC'],
    );
    await sql(
      'insert into birth_data (id, owner_user_id, chart_id, created_at, updated_at) values (gen_random_uuid(), ?, ?, now(), now())',
      [legacyId, 'legacy-chart'],
    );
    await sql(
      'insert into notifications (id, user_id, type, title, body, status, created_at, updated_at) values (gen_random_uuid(), ?, ?, ?, ?, ?, now(), now())',
      [
        legacyId,
        NotificationType.UPCOMING_EVENT,
        'old title',
        'old body',
        'sent',
      ],
    );
    legacyBefore = await Promise.all([
      sql(
        'select id, language, timezone, created_at, updated_at from users where id = ?',
        [legacyId],
      ),
      sql('select * from birth_data where owner_user_id = ?', [legacyId]),
      sql('select * from notifications where user_id = ?', [legacyId]),
    ]);
    await migrate('db:migration:up', baseMigration);
    await migrate('db:migration:up', periodPersistenceMigration);
    await migrate('db:migration:up', periodLanguageMigration);
  }, 60_000);

  afterAll(async () => {
    await orm?.close(true);
    await rm(
      join(
        process.cwd(),
        'src/migrations',
        `.snapshot-${process.env.DATABASE_NAME}.json`,
      ),
      { force: true },
    );
  });

  beforeEach(async () => {
    await sql('delete from reminder_sends');
    await sql('delete from notification_upcoming_caches');
    await sql('delete from notification_period_caches');
    await sql('delete from notifications where user_id <> ?', [legacyId]);
    await sql('delete from birth_data where owner_user_id <> ?', [legacyId]);
    await sql('delete from users where id <> ?', [legacyId]);
    await sql(
      'update users set notification_next_plan_at = ?, notification_plan_lease_token = null, notification_plan_lease_until = null, notification_plan_started_at = null, notification_plan_wakeup_at = null where id = ?',
      [future, legacyId],
    );
  });

  // Migration CLI processes include TypeScript startup as well as DDL.
  it('preserves users, birth data and notification rows through migration down/up', async () => {
    await migrate('db:migration:down', periodLanguageMigration);
    await migrate('db:migration:down', periodPersistenceMigration);
    await migrate('db:migration:down', baseMigration);
    const legacyAfter = await Promise.all([
      sql(
        'select id, language, timezone, created_at, updated_at from users where id = ?',
        [legacyId],
      ),
      sql('select * from birth_data where owner_user_id = ?', [legacyId]),
      sql('select * from notifications where user_id = ?', [legacyId]),
    ]);
    expect(legacyAfter).toEqual(legacyBefore);
    await migrate('db:migration:up', baseMigration);
    await migrate('db:migration:up', periodPersistenceMigration);
    await migrate('db:migration:up', periodLanguageMigration);
    const bootstrapped = await fetch(legacyId);
    expect(bootstrapped.notificationPlanVersion).toBe(0);
    expect(bootstrapped.notificationNextPlanAt.getTime()).toBeLessThanOrEqual(
      Date.now() + 1000,
    );
    expect(bootstrapped.notificationPlanLeaseToken).toBeNull();
    expect(
      await sql(`select tgname from pg_trigger
      where tgrelid in ('users'::regclass, 'birth_data'::regclass)
      and not tgisinternal`),
    ).toEqual([]);
    expect(
      await sql(`select proname from pg_proc
      where proname in ('invalidate_user_notification_plan', 'invalidate_birth_notification_plan')`),
    ).toEqual([]);
  }, 120_000);

  it('invalidates relevant account changes atomically without treating activity as a source change', async () => {
    const user = await seedUser({ notificationNextPlanAt: null });
    await edit(User, user.id, { lastActiveAt: new Date() });
    expect((await fetch(user.id)).notificationPlanVersion).toBe(0);
    expect((await fetch(user.id)).notificationNextPlanAt).toBeNull();
    for (const [field, value] of [
      ['timezone', 'Asia/Ho_Chi_Minh'],
      ['language', 'vi'],
      ['conversationMode', 'vedic'],
    ]) {
      const before = await fetch(user.id);
      await edit(User, user.id, { [field]: value });
      const after = await fetch(user.id);
      expect(after.notificationPlanVersion).toBe(
        before.notificationPlanVersion + 1,
      );
      expect(after.notificationNextPlanAt.getTime()).toBeLessThanOrEqual(
        Date.now() + 1000,
      );
      await edit(User, user.id, { [field]: value });
      expect((await fetch(user.id)).notificationPlanVersion).toBe(
        after.notificationPlanVersion,
      );
    }
    const before = await fetch(user.id);
    await expect(
      orm.em.fork().transactional(async (tx) => {
        const source = await tx.findOneOrFail(User, user.id);
        source.timezone = 'Europe/London';
        await tx.flush();
        expect(
          (await tx.findOneOrFail(User, user.id, { refresh: true }))
            .notificationPlanVersion,
        ).toBe(before.notificationPlanVersion + 1);
        throw new Error('rollback source edit');
      }),
    ).rejects.toThrow('rollback source edit');
    expect((await fetch(user.id)).notificationPlanVersion).toBe(
      before.notificationPlanVersion,
    );
    expect((await fetch(user.id)).timezone).toBe(before.timezone);
    await edit(User, user.id, { deletionState: 'deletion_pending' });
    expect((await fetch(user.id)).notificationPlanVersion).toBe(
      before.notificationPlanVersion + 1,
    );
    await edit(User, user.id, { deletedAt: new Date() });
    expect((await fetch(user.id)).notificationPlanVersion).toBe(
      before.notificationPlanVersion + 2,
    );
  });

  it('invalidates chart changes, ownership transfer, soft deletion and removal', async () => {
    const a = await seedUser();
    const b = await seedUser();
    const birth = await seedBirth(a);
    const audit = (await fetch(a.id)).updatedAt;
    expect((await fetch(a.id)).notificationPlanVersion).toBe(1);
    await edit(BirthData, birth.id, {
      timeVerified: true,
      chartResult: birth.chartResult,
    });
    expect((await fetch(a.id)).notificationPlanVersion).toBe(1);
    await edit(BirthData, birth.id, {
      chartResult: { mode: 'western', changed: true },
    });
    expect((await fetch(a.id)).notificationPlanVersion).toBe(2);
    await edit(BirthData, birth.id, { customerId: 'customer-2' });
    await edit(BirthData, birth.id, { deletedAt: new Date() });
    await edit(BirthData, birth.id, { deletedAt: null });
    expect((await fetch(a.id)).notificationPlanVersion).toBe(5);
    await edit(BirthData, birth.id, { ownerUserId: b.id });
    expect((await fetch(a.id)).notificationPlanVersion).toBe(6);
    expect((await fetch(b.id)).notificationPlanVersion).toBe(1);
    const em = orm.em.fork();
    await em.remove(await em.findOneOrFail(BirthData, birth.id)).flush();
    expect((await fetch(b.id)).notificationPlanVersion).toBe(2);
    expect((await fetch(a.id)).updatedAt).toEqual(audit);
  });

  it('invalidates the native timezone update in one write and skips equal timezones', async () => {
    const user = await seedUser({
      notificationNextPlanAt: null,
      notificationPlanVersion: 4,
      notificationPlanLeaseToken: randomUUID(),
      notificationPlanLeaseUntil: future,
      notificationPlanStartedAt: new Date(),
    });
    const service = new UsersService(
      orm.em.fork(),
      { isPremium: async () => false },
      {},
    );
    const snapshot = await service.updateTimezone(user.id, {
      timezone: 'Asia/Ho_Chi_Minh',
    });
    expect(snapshot.timezone).toBe('Asia/Ho_Chi_Minh');
    expect(snapshot).not.toHaveProperty('notification_plan_version');
    const changed = await fetch(user.id);
    expect(changed.notificationPlanVersion).toBe(5);
    expect(changed.notificationNextPlanAt.getTime()).toBeLessThanOrEqual(
      Date.now() + 1000,
    );
    expect(changed.notificationPlanLeaseToken).toBeNull();
    expect(changed.notificationPlanLeaseUntil).toBeNull();
    expect(changed.notificationPlanStartedAt).toBeNull();
    await service.updateTimezone(user.id, { timezone: 'Asia/Ho_Chi_Minh' });
    expect((await fetch(user.id)).notificationPlanVersion).toBe(5);
  });

  it('atomically persists native language and planning invalidation, skips equal language, and refuses old-language delivery', async () => {
    const user = await seedUser({
      notificationNextPlanAt: null,
      notificationPlanVersion: 4,
      notificationPlanLeaseToken: randomUUID(),
      notificationPlanLeaseUntil: future,
      notificationPlanStartedAt: new Date(),
    });
    await seedBirth(user);
    const before = await fetch(user.id);
    const old = await seedIntent(before, new Date(0));
    const version = before.notificationPlanVersion;
    const em = orm.em.fork();
    const update = jest.spyOn(em, 'nativeUpdate');
    const service = new UsersService(em, { isPremium: async () => false }, {});
    expect(
      (await service.updateLanguage(user.id, { language: 'fr' })).language,
    ).toBe('fr');
    const changed = await fetch(user.id);
    expect(changed.language).toBe('fr');
    expect(changed.timezone).toBe(before.timezone);
    expect(changed.notificationPlanVersion).toBe(version + 1);
    expect(changed.notificationNextPlanAt.getTime()).toBeLessThanOrEqual(
      Date.now() + 1000,
    );
    expect(changed.notificationPlanLeaseToken).toBeNull();
    expect(changed.notificationPlanLeaseUntil).toBeNull();
    expect(changed.notificationPlanStartedAt).toBeNull();
    expect(update).toHaveBeenCalledTimes(1);
    expect(update.mock.calls[0][2]).toMatchObject({
      language: 'fr',
      notificationPlanVersion: expect.anything(),
    });
    await service.updateLanguage(user.id, { language: 'fr' });
    expect(update).toHaveBeenCalledTimes(1);
    expect((await fetch(user.id)).notificationPlanVersion).toBe(version + 1);
    await notifications().dispatchPending([old.id]);
    expect(
      (await orm.em.fork().findOneOrFail(Notification, old.id)).status,
    ).toBe('cancelled');
  });

  it('keeps managed planning metadata from overwriting invalidation on a later flush', async () => {
    const user = await seedUser();
    const birth = await seedBirth(user);
    const em = orm.em.fork();
    const managed = await em.findOneOrFail(User, user.id);
    const chart = await em.findOneOrFail(BirthData, birth.id);
    managed.timezone = 'Europe/London';
    chart.chartId = 'chart-2';
    await em.flush();
    expect((await fetch(user.id)).notificationPlanVersion).toBe(3);
    managed.name = 'Updated profile';
    await em.flush();
    await em.flush();
    expect((await fetch(user.id)).notificationPlanVersion).toBe(3);
    expect((await fetch(user.id)).name).toBe('Updated profile');
    await Promise.all([
      edit(User, user.id, { language: 'vi' }),
      edit(BirthData, birth.id, { customerId: 'customer-2' }),
    ]);
    expect((await fetch(user.id)).notificationPlanVersion).toBe(5);
  });

  it('rolls back an implicit source flush if application invalidation fails', async () => {
    const user = await seedUser();
    const em = orm.em.fork();
    const source = await em.findOneOrFail(User, user.id);
    source.timezone = 'Europe/London';
    const failure = jest
      .spyOn(em, 'nativeUpdate')
      .mockRejectedValueOnce(new Error('invalidation failed'));
    await expect(em.flush()).rejects.toThrow('invalidation failed');
    failure.mockRestore();
    const current = await fetch(user.id);
    expect(current.timezone).toBe('UTC');
    expect(current.notificationPlanVersion).toBe(0);
  });

  it('rolls back a chart edit and its planning revision together', async () => {
    const user = await seedUser();
    const birth = await seedBirth(user);
    await expect(
      orm.em.fork().transactional(async (tx) => {
        const chart = await tx.findOneOrFail(BirthData, birth.id);
        chart.chartId = 'rolled-back-chart';
        await tx.flush();
        expect(
          (await tx.findOneOrFail(User, user.id)).notificationPlanVersion,
        ).toBe(2);
        throw new Error('rollback chart edit');
      }),
    ).rejects.toThrow('rollback chart edit');
    expect((await fetch(user.id)).notificationPlanVersion).toBe(1);
    expect(
      (await orm.em.fork().findOneOrFail(BirthData, birth.id)).chartId,
    ).toBe('chart-1');
  });

  it('ignores birth data owned by a profile', async () => {
    const em = orm.em.fork();
    const chart = em.create(
      BirthData,
      { ownerProfileId: randomUUID(), chartId: 'profile-chart' },
      { partial: true },
    );
    await em.persist(chart).flush();
    chart.chartId = 'profile-chart-2';
    await em.flush();
    await em.remove(chart).flush();
    expect(
      await em.count(BirthData, { ownerProfileId: chart.ownerProfileId }),
    ).toBe(0);
  });

  it('queues only due active users in bounded pages and recovers publication failure', async () => {
    const due = new Date(Date.now() - 60_000);
    const em = orm.em.fork();
    const users = Array.from({ length: 101 }, () =>
      em.create(
        User,
        {
          id: randomUUID(),
          language: 'en',
          timezone: 'UTC',
          notificationNextPlanAt: due,
        },
        { partial: true },
      ),
    );
    await em.persist(users).flush();
    await seedUser();
    await seedUser({
      notificationNextPlanAt: due,
      deletionState: 'deletion_pending',
    });
    await seedUser({ notificationNextPlanAt: due, deletedAt: new Date() });
    const failedId = users.map((user) => user.id).sort()[0];
    const dispatch = jest.fn(async (_type, command) => {
      const claimed = await fetch(command.userId);
      expect(claimed.notificationPlanLeaseToken).toBe(command.leaseToken);
      expect(claimed.notificationPlanVersion).toBe(command.version);
      if (command.userId === failedId) throw new Error('SQS unavailable');
    });
    const ctx = setup(undefined, dispatch);
    const replica = setup(undefined, dispatch);
    expect(await tick(ctx.planning)).toBe(9);
    const refills = await Promise.all([
      tick(ctx.planning),
      tick(replica.planning),
    ]);
    expect(refills.reduce((total, count) => total + count, 0)).toBe(1);
    expect(await tick(ctx.planning)).toBe(0);
    expect(dispatch).toHaveBeenCalledTimes(11);
    expect(ctx.planner.planUser).not.toHaveBeenCalled();
    const failed = await fetch(failedId);
    expect(failed.notificationPlanLeaseToken).toBeNull();
    expect(failed.notificationNextPlanAt.getTime()).toBeGreaterThan(Date.now());
    const completed = dispatch.mock.calls
      .map(([, command]) => command)
      .filter((command) => command.userId !== failedId)
      .slice(0, 2);
    await Promise.all(completed.map((command) => ctx.planning.plan(command)));
    expect(await tick(ctx.planning)).toBe(2);
    expect(dispatch).toHaveBeenCalledTimes(13);
    const selected = dispatch.mock.calls.map(([, command]) => command.userId);
    expect(new Set(selected).size).toBe(13);
    expect(selected.every((id) => users.some((user) => user.id === id))).toBe(
      true,
    );
    expect(await tick(ctx.planning)).toBe(0);
  });

  it('retains calendar readiness arriving during an active planning lease', async () => {
    const user = await seedUser();
    await seedBirth(user);
    const planner = {
      planUser: jest.fn(async () => {
        await sql(
          'update users set notification_plan_wakeup_at = now() where id = ?',
          [user.id],
        );
        return 'waiting-calendar';
      }),
    };
    const ctx = setup(planner);
    await tick(ctx.planning);
    await ctx.planning.plan(ctx.dispatch.mock.calls[0][1]);
    const ready = await fetch(user.id);
    expect(ready.notificationPlanWakeupAt).toBeNull();
    expect(ready.notificationPlanLeaseToken).toBeNull();
    expect(ready.notificationNextPlanAt.getTime()).toBeLessThanOrEqual(
      Date.now() + 1000,
    );
    expect(await tick(ctx.planning)).toBe(1);
  });

  it('selects only due accounts without an existing weekly reminder slot on PostgreSQL', async () => {
    const eligible = await seedUser({ timezone: 'Asia/Ho_Chi_Minh' });
    const claimed = await seedUser({ timezone: 'Asia/Ho_Chi_Minh' });
    await seedUser({
      timezone: 'Asia/Ho_Chi_Minh',
      deletionState: 'deletion_pending',
    });
    await seedUser({ timezone: 'UTC' });
    await sql(
      'insert into reminder_sends (user_id, notification_type, scheduled_local_date) values (?, ?, ?)',
      [claimed.id, 'vedic-tip', '2026-12-23'],
    );
    const notifications = {
      recordIntent: jest.fn().mockResolvedValue('intent-1'),
      dispatchPending: jest.fn().mockResolvedValue(undefined),
    };
    const first = new EngagementPushTask(logger, orm.em, notifications);
    const second = new EngagementPushTask(logger, orm.em, notifications);
    const now = new Date('2026-12-23T12:35:00Z');
    await Promise.all([first.tick(now), second.tick(now)]);
    expect(notifications.recordIntent).toHaveBeenCalledTimes(1);
    expect(notifications.recordIntent.mock.calls[0][1]).toBe(eligible.id);
    expect(notifications.dispatchPending).toHaveBeenCalledWith(['intent-1']);
  });

  it('recovers an abandoned lease and rejects its older queued command', async () => {
    const user = await seedUser({ notificationNextPlanAt: new Date(0) });
    const ctx = setup();
    await tick(ctx.planning);
    const first = ctx.dispatch.mock.calls[0][1];
    const claimed = await fetch(user.id);
    await ctx.planning.dispatchDue(
      new Date(claimed.notificationPlanLeaseUntil.getTime() + 1),
    );
    const second = ctx.dispatch.mock.calls[1][1];
    expect(second.leaseToken).not.toBe(first.leaseToken);
    await ctx.planning.plan(first);
    expect(ctx.planner.planUser).not.toHaveBeenCalled();
    await ctx.planning.plan(second);
    expect(ctx.planner.planUser).toHaveBeenCalledTimes(1);
  });

  it('allows only one worker to start and releases the DB lock before Core work', async () => {
    const user = await seedUser();
    await seedBirth(user);
    let release;
    let started;
    const entered = new Promise((resolve) => {
      started = resolve;
    });
    const core = new Promise((resolve) => {
      release = resolve;
    });
    const planner = {
      planUser: jest.fn(async () => {
        started();
        await core;
        return true;
      }),
    };
    const ctx = setup(planner);
    await tick(ctx.planning);
    const command = ctx.dispatch.mock.calls[0][1];
    const first = ctx.planning.plan(command);
    await entered;
    const secondWorker = setup(planner);
    await secondWorker.planning.plan(command);
    expect(planner.planUser).toHaveBeenCalledTimes(1);
    await sql('update users set last_active_at = now() where id = ?', [
      user.id,
    ]);
    release();
    await first;
    expect(
      (await fetch(user.id)).notificationNextPlanAt.getTime(),
    ).toBeGreaterThan(Date.now() + 23 * 60 * 60_000);
    await secondWorker.planning.plan(command);
    expect(planner.planUser).toHaveBeenCalledTimes(1);
  });

  it('idles chartless accounts until a chart insert invalidates them', async () => {
    const user = await seedUser({ notificationNextPlanAt: new Date(0) });
    const ctx = setup();
    await tick(ctx.planning);
    await ctx.planning.plan(ctx.dispatch.mock.calls[0][1]);
    expect((await fetch(user.id)).notificationNextPlanAt).toBeNull();
    await seedBirth(user);
    expect(await tick(ctx.planning)).toBe(1);
    expect(ctx.dispatch.mock.calls[1][1].version).toBe(1);
  });

  it('keeps previous upcoming intents and retries after an incomplete partner read', async () => {
    const user = await seedUser();
    await seedBirth(user);
    const current = await fetch(user.id);
    const old = await seedIntent(current);
    const planner = new EventNotificationPlannerService(
      { computePratyantardasha: jest.fn() },
      {
        getForPlanning: jest
          .fn()
          .mockRejectedValue(new Error('partial Core read')),
      },
      notifications(),
      { translate: (key) => key },
      logger,
    );
    const ctx = setup(planner);
    await tick(ctx.planning);
    await ctx.planning.plan(ctx.dispatch.mock.calls[0][1]);
    expect(
      (await orm.em.fork().findOneOrFail(Notification, old.id)).status,
    ).toBe('pending');
    const retry = (await fetch(user.id)).notificationNextPlanAt;
    expect(retry.getTime()).toBeGreaterThan(Date.now());
    expect(retry.getTime()).toBeLessThan(Date.now() + 6 * 60_000);
  });

  it('rejects a changed chart result with the same chart ID and keeps its new due time', async () => {
    const user = await seedUser();
    const birth = await seedBirth(user);
    const old = await seedIntent(await fetch(user.id));
    const planner = {
      planUser: jest.fn(async (snapshot, source, _now, command) => {
        await edit(BirthData, birth.id, {
          chartResult: { mode: 'western', changed: true },
        });
        return notifications().reconcileScheduled(
          user.id,
          [NotificationType.UPCOMING_EVENT],
          [],
          context(snapshot),
          command,
        );
      }),
    };
    const ctx = setup(planner);
    await tick(ctx.planning);
    await ctx.planning.plan(ctx.dispatch.mock.calls[0][1]);
    const current = await fetch(user.id);
    expect(current.notificationPlanVersion).toBe(2);
    expect(current.notificationPlanLeaseToken).toBeNull();
    expect(current.notificationNextPlanAt.getTime()).toBeLessThanOrEqual(
      Date.now() + 1000,
    );
    expect(
      (await orm.em.fork().findOneOrFail(Notification, old.id)).status,
    ).toBe('pending');
  });

  it('rejects an expired running lease even when source context remains current', async () => {
    const user = await seedUser();
    await seedBirth(user);
    const ctx = setup();
    await tick(ctx.planning);
    const command = ctx.dispatch.mock.calls[0][1];
    await sql(
      'update users set notification_plan_started_at = now(), notification_plan_lease_until = ? where id = ?',
      [new Date(0), user.id],
    );
    expect(
      await notifications().reconcileScheduled(
        user.id,
        [NotificationType.UPCOMING_EVENT],
        [],
        context(await fetch(user.id)),
        command,
      ),
    ).toBe(false);
  });

  it('checks the source revision again before releasing due notifications', async () => {
    const user = await seedUser();
    const birth = await seedBirth(user);
    const row = await seedIntent(await fetch(user.id), new Date(0));
    await edit(BirthData, birth.id, { chartResult: { changed: true } });
    await notifications().dispatchPending();
    expect(
      (await orm.em.fork().findOneOrFail(Notification, row.id)).status,
    ).toBe('cancelled');
  });

  it('shares period calculations across instances, expires them and upserts one row under concurrency', async () => {
    const input = {
      antarPlanet: 'Saturn',
      antarStartDate: '2026-01-01',
      antarEndDate: '2028-01-01',
      mode: 'western',
    };
    const result = {
      pratyantardasas: [
        { planet: 'Ketu', startDate: '2026-10-18', endDate: '2026-11-01' },
      ],
    };
    const vedic = {
      computePratyantardasha: jest.fn().mockResolvedValue(result),
    };
    const a = new NotificationPeriodCacheService(orm.em, vedic);
    const b = new NotificationPeriodCacheService(orm.em, vedic);
    expect(await a.computePratyantardasha(input)).toEqual(result);
    expect(await b.computePratyantardasha(input)).toEqual(result);
    expect(vedic.computePratyantardasha).toHaveBeenCalledTimes(1);
    await sql('update notification_period_caches set expires_at = ?', [
      new Date(0),
    ]);
    expect(
      await Promise.all([
        a.computePratyantardasha(input),
        b.computePratyantardasha(input),
      ]),
    ).toEqual([result, result]);
    expect(await orm.em.fork().count(NotificationPeriodCache, {})).toBe(1);
    await sql('update notification_period_caches set expires_at = ?', [
      new Date(0),
    ]);
    await a.cleanup();
    expect(await orm.em.fork().count(NotificationPeriodCache, {})).toBe(0);
  });

  it('reuses full upcoming snapshots, preserves an expired cache on failure and removes owned data', async () => {
    const user = await seedUser();
    const birth = await seedBirth(user);
    const current = await fetch(user.id);
    const cards = Array.from({ length: 41 }, (_, i) => ({
      id: `event-${i}`,
      timing: 'future',
      title: 'Transit',
      narrativeWindow: { startAtUtc: '2026-10-18T02:00:00Z' },
      chatQuestions: ['Why?'],
    }));
    const source = { getForPlanning: jest.fn().mockResolvedValue(cards) };
    const a = new NotificationUpcomingCacheService(orm.em, source);
    const b = new NotificationUpcomingCacheService(orm.em, source);
    expect(await a.getForPlanning(current, birth)).toEqual(cards);
    expect(await b.getForPlanning(current, birth)).toEqual(cards);
    expect(source.getForPlanning).toHaveBeenCalledTimes(1);
    await sql('update notification_upcoming_caches set expires_at = ?', [
      new Date(0),
    ]);
    source.getForPlanning.mockRejectedValueOnce(new Error('partial refresh'));
    await expect(b.getForPlanning(current, birth)).rejects.toThrow(
      'partial refresh',
    );
    expect(
      (
        await orm.em
          .fork()
          .findOneOrFail(NotificationUpcomingCache, { userId: user.id })
      ).cards,
    ).toEqual(cards);
    await a.cleanup();
    expect(await orm.em.fork().count(NotificationUpcomingCache, {})).toBe(0);
    await b.getForPlanning(current, birth);
    const em = orm.em.fork();
    await em.remove(await em.findOneOrFail(User, user.id)).flush();
    expect(await orm.em.fork().count(NotificationUpcomingCache, {})).toBe(0);
  });

  it('uses a valid partial due-account index for a selective planning page', async () => {
    await sql(
      `insert into users (id, language, timezone, created_at, updated_at, notification_next_plan_at)
      select gen_random_uuid(), 'en', 'UTC', now(), now(), ? from generate_series(1, 10000)`,
      [future],
    );
    await seedUser({ notificationNextPlanAt: new Date(0) });
    await sql('analyze users');
    const plan = await sql(`explain (format json) select id from users
      where notification_next_plan_at <= now() and deleted_at is null and deletion_state = 'active'
      order by notification_next_plan_at, id limit 100`);
    expect(JSON.stringify(plan)).toContain(dueIndex);
    const index = await sql(
      'select indisvalid, indisready from pg_index where indexrelid = ?::regclass',
      [dueIndex],
    );
    expect(index).toEqual([{ indisvalid: true, indisready: true }]);
  });
});
