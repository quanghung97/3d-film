// @ts-nocheck
import { jest } from '@jest/globals';
import { randomUUID } from 'node:crypto';
import { execFile } from 'node:child_process';
import { promisify } from 'node:util';
import { Client } from 'pg';
import { MikroORM } from '@mikro-orm/postgresql';
import { NotificationService } from '@/modules/notifications/services/notification.service';
import {
  Notification,
  notificationSchema,
} from '@/modules/notifications/entities/notification.entity';
import { User, userSchema } from '@/modules/users/entities/user.entity';
import {
  BirthData,
  birthDataSchema,
} from '@/modules/identity/entities/birth-data.entity';
import { NotificationType } from '@common/enums';
import { RequestContext } from '@mikro-orm/core';
import { NotificationDispatchTask } from '@/modules/notifications/schedules/notification-dispatch.task';

const enabled = process.env.NOTIFICATION_INTENT_DATABASE_TEST === 'true';
if (
  enabled &&
  !process.env.DATABASE_NAME?.startsWith('astara_notifications_')
) {
  throw new Error(
    'Notification persistence checks require a disposable astara_notifications_ database.',
  );
}
const describeDatabase = enabled ? describe : describe.skip;
const execFileAsync = promisify(execFile);

describeDatabase('Notification intents on PostgreSQL', () => {
  let client;
  let orm;
  let service;
  let dispatch;
  const userId = randomUUID();
  const historicalId = randomUUID();
  const intentMigration = 'Migration20261013044800_NotificationIntents';
  const feedMigration = 'Migration20261013050224_NotificationFeedOrder';
  const leaseMigration = 'Migration20261224022732_NotificationPushLease';
  const feedIndex = 'notifications_user_id_status_sent_at_created_at_id_index';
  const future = new Date('2099-01-01T16:00:00Z');
  const past = new Date('2020-01-01T16:00:00Z');
  const intent = (dedupKey, dueAt = future, overrides = {}) => ({
    dedupKey,
    dueAt,
    payload: {
      userId,
      type: NotificationType.PRO_UPSELL,
      titleKey: 'notifications.pro-upsell.title',
      bodyKey: 'notifications.pro-upsell.body',
      data: { action: { version: 1, type: 'paywall' } },
      ...overrides,
    },
  });
  const migrate = (script) =>
    execFileAsync(
      'npm',
      [
        'run',
        script,
        ...(script === 'db:migration:up' ? ['--', '--to', feedMigration] : []),
      ],
      {
        cwd: process.cwd(),
        env: process.env,
      },
    );
  const migrateLease = (script) =>
    execFileAsync('npm', ['run', script, '--', '--only', leaseMigration], {
      cwd: process.cwd(),
      env: process.env,
    });

  beforeAll(async () => {
    client = new Client({
      host: process.env.DATABASE_HOST,
      port: Number(process.env.DATABASE_PORT),
      database: process.env.DATABASE_NAME,
      user: process.env.DATABASE_USER,
      password: process.env.DATABASE_PASSWORD,
    });
    await client.connect();
    await client.query(
      'insert into users (id,created_at,updated_at,language,timezone) values ($1,now(),now(),$2,$3)',
      [userId, 'en', 'UTC'],
    );
    await client.query(
      'insert into notifications (id,created_at,updated_at,user_id,type,title,body,status,sent_at) values ($1,now(),now(),$2,$3,$4,$5,$6,now())',
      [
        historicalId,
        userId,
        'vedic-tip',
        'historical title',
        'historical body',
        'sent',
      ],
    );
    await migrate('db:migration:up');
    await migrateLease('db:migration:up');
    // Keep the historical notification migration chain isolated while providing
    // the current account planning metadata read by NotificationService.
    await client.query(`
      alter table users
        add column notification_next_plan_at timestamptz default now(),
        add column notification_plan_version int not null default 0,
        add column notification_plan_lease_token uuid,
        add column notification_plan_lease_until timestamptz,
        add column notification_plan_started_at timestamptz,
        add column notification_plan_wakeup_at timestamptz
    `);
    orm = await MikroORM.init({
      host: process.env.DATABASE_HOST,
      port: Number(process.env.DATABASE_PORT),
      dbName: process.env.DATABASE_NAME,
      user: process.env.DATABASE_USER,
      password: process.env.DATABASE_PASSWORD,
      entities: [userSchema, birthDataSchema, notificationSchema],
    });
    dispatch = jest.fn().mockResolvedValue(undefined);
    service = new NotificationService(
      orm.em.fork(),
      { dispatch },
      { translate: (key) => key },
      { error: jest.fn() },
    );
  }, 60_000);

  afterAll(async () => {
    await client?.query('delete from notifications where user_id=$1', [userId]);
    await client?.query('delete from birth_data where owner_user_id=$1', [
      userId,
    ]);
    await client?.query('delete from users where id=$1', [userId]);
    await orm?.close(true);
    await client?.end();
  });

  beforeEach(() => dispatch?.mockClear());

  it('preserves historical rows through migration down/up and never replays them', async () => {
    await migrateLease('db:migration:down');
    const latest = await client.query(
      'select name from mikro_orm_migrations order by id desc limit 1',
    );
    expect(latest.rows[0].name).toBe(feedMigration);
    await migrate('db:migration:down');
    const intentLatest = await client.query(
      'select name from mikro_orm_migrations order by id desc limit 1',
    );
    expect(intentLatest.rows[0].name).toBe(intentMigration);
    const removedIndex = await client.query(
      'select indexname from pg_indexes where indexname=$1',
      [feedIndex],
    );
    expect(removedIndex.rows).toHaveLength(0);
    await migrate('db:migration:down');
    const removedColumns = await client.query(
      "select column_name from information_schema.columns where table_name='notifications' and column_name in ('dedup_key','due_at','next_dispatch_at','push_dispatched_at')",
    );
    expect(removedColumns.rows).toHaveLength(0);
    const old = await client.query(
      'select title,body,status from notifications where id=$1',
      [historicalId],
    );
    expect(old.rows).toEqual([
      { title: 'historical title', body: 'historical body', status: 'sent' },
    ]);
    await migrate('db:migration:up');
    await migrateLease('db:migration:up');
    await service.dispatchPending();
    expect(dispatch).not.toHaveBeenCalled();
    const row = await orm.em.fork().findOne(Notification, { id: historicalId });
    expect(row.dedupKey).toBeNull();
    expect(row.dueAt).toBeNull();
    const restoredIndex = await client.query(
      'select indexdef from pg_indexes where indexname=$1',
      [feedIndex],
    );
    expect(restoredIndex.rows[0].indexdef).toContain(
      '(user_id, status, sent_at DESC NULLS LAST, created_at DESC, id)',
    );
  }, 150_000);

  it('rolls the business mutation and notification back together', async () => {
    await expect(
      orm.em.fork().transactional(async (tx) => {
        await tx.nativeUpdate(User, { id: userId }, { name: 'not committed' });
        await service.recordIntent(tx, userId, intent('rollback'));
        throw new Error('business rollback');
      }),
    ).rejects.toThrow('business rollback');
    expect(
      await orm.em.fork().count(Notification, { userId, dedupKey: 'rollback' }),
    ).toBe(0);
    expect((await orm.em.fork().findOne(User, { id: userId })).name).toBeNull();
    expect(dispatch).not.toHaveBeenCalled();
  });

  it('serializes concurrent duplicate intents and enforces the database unique key', async () => {
    const ids = await Promise.all(
      [1, 2].map(() =>
        orm.em
          .fork()
          .transactional((tx) =>
            service.recordIntent(tx, userId, intent('same')),
          ),
      ),
    );
    expect(ids[0]).toBe(ids[1]);
    expect(
      await orm.em.fork().count(Notification, { userId, dedupKey: 'same' }),
    ).toBe(1);
    await expect(
      client.query(
        'insert into notifications (created_at,updated_at,user_id,type,title,body,status,dedup_key) values (now(),now(),$1,$2,$3,$4,$5,$6)',
        [userId, 'pro-upsell', 't', 'b', 'pending', 'same'],
      ),
    ).rejects.toHaveProperty('code', '23505');
  });

  it('hides future intents and reconciles only managed pending work', async () => {
    await orm.em.fork().transactional(async (tx) => {
      await service.recordIntent(tx, userId, intent('obsolete'));
      await service.recordIntent(tx, userId, intent('wanted'));
      await service.recordIntent(tx, userId, intent('delivered', past));
    });
    const em = orm.em.fork();
    await em.nativeUpdate(
      Notification,
      { userId, dedupKey: 'delivered' },
      { status: 'sent', pushDispatchedAt: new Date() },
    );
    const feed = await service.listFeed(userId, {
      limit: 20,
      offset: 0,
      page: 1,
    });
    expect(
      feed.data.some((row) => row.type === NotificationType.PRO_UPSELL),
    ).toBe(true);
    expect(feed.data).toHaveLength(2);
    await service.reconcileScheduled(
      userId,
      [NotificationType.PRO_UPSELL],
      [
        intent('wanted', future, {
          data: { action: { version: 1, type: 'home', mode: 'vedic' } },
        }),
      ],
    );
    const rows = await em.find(
      Notification,
      { userId },
      { refresh: true, limit: 20 },
    );
    expect(rows.find((row) => row.dedupKey === 'obsolete').status).toBe(
      'cancelled',
    );
    expect(rows.find((row) => row.dedupKey === 'wanted').data.action.mode).toBe(
      'vedic',
    );
    expect(rows.find((row) => row.dedupKey === 'delivered').status).toBe(
      'sent',
    );
    expect(rows.find((row) => row.id === historicalId).status).toBe('sent');
  });

  it('releases a due notification once across scheduler replicas without waiting for the worker', async () => {
    const id = await orm.em
      .fork()
      .transactional((tx) =>
        service.recordIntent(tx, userId, intent('due', past)),
      );
    await Promise.all([service.dispatchPending(), service.dispatchPending()]);
    expect(dispatch).toHaveBeenCalledTimes(1);
    expect(dispatch).toHaveBeenCalledWith(
      'notification',
      { notificationId: id },
      { lane: 'normal' },
    );
    const em = orm.em.fork();
    const row = await em.findOne(Notification, { id });
    expect(row.status).toBe('sent');
    expect(row.pushDispatchedAt).toBeNull();
    expect(row.nextDispatchAt).toBeNull();
    await em.nativeUpdate(Notification, { id }, { nextDispatchAt: past });
    await service.dispatchPending();
    expect(dispatch).toHaveBeenCalledTimes(1);
    await em.nativeUpdate(
      Notification,
      { id },
      { pushDispatchedAt: new Date() },
    );
    await service.dispatchPending();
    expect(dispatch).toHaveBeenCalledTimes(1);
  });

  it('keeps a failed publication visible and never retries it across later sweeps', async () => {
    const id = await orm.em
      .fork()
      .transactional((tx) =>
        service.recordIntent(tx, userId, intent('sqs-rejected', past)),
      );
    dispatch.mockRejectedValueOnce(new Error('SQS unavailable'));
    await expect(service.dispatchPending([id])).resolves.toBeUndefined();
    const row = await orm.em.fork().findOne(Notification, { id });
    expect(row.status).toBe('sent');
    expect(row.sentAt).toBeInstanceOf(Date);
    expect(row.pushDispatchedAt).toBeNull();
    await orm.em
      .fork()
      .nativeUpdate(Notification, { id }, { nextDispatchAt: past });
    await Promise.all([
      service.dispatchPending(),
      service.dispatchPending([id]),
    ]);
    expect(dispatch).toHaveBeenCalledTimes(1);
    const feed = await service.listFeed(userId, { page: 1, limit: 100 });
    expect(feed.data.some((item) => item.id === id)).toBe(true);
  });

  it('releases due pending intents with no retry metadata and leaves future intents hidden', async () => {
    const em = orm.em.fork();
    const dueId = await em.transactional((tx) =>
      service.recordIntent(tx, userId, intent('due-without-lease', past)),
    );
    const futureId = await em.transactional((tx) =>
      service.recordIntent(tx, userId, intent('future-without-lease')),
    );
    await em.nativeUpdate(
      Notification,
      { id: { $in: [dueId, futureId] } },
      { nextDispatchAt: null },
    );
    await service.dispatchPending([dueId, futureId]);
    expect(dispatch).toHaveBeenCalledTimes(1);
    expect(dispatch).toHaveBeenCalledWith(
      'notification',
      { notificationId: dueId },
      { lane: 'normal' },
    );
    const feed = await service.listFeed(userId, { page: 1, limit: 100 });
    expect(feed.data.some((item) => item.id === dueId)).toBe(true);
    expect(feed.data.some((item) => item.id === futureId)).toBe(false);
  });

  it('publishes a completion ahead of a due backlog and drains all scheduled pages in one tick', async () => {
    const em = orm.em.fork();
    const backlog = Array.from({ length: 201 }, (_, index) =>
      em.create(
        Notification,
        {
          userId,
          type: NotificationType.PRO_UPSELL,
          title: 't',
          body: 'b',
          status: 'pending',
          dedupKey: `page:${index}`,
          dueAt: past,
          nextDispatchAt: past,
        },
        { partial: true },
      ),
    );
    em.persist(backlog);
    await em.flush();
    const completionEm = orm.em.fork();
    const completionId = await completionEm.transactional((tx) =>
      service.recordIntent(
        tx,
        userId,
        intent('immediate-completion', new Date(), {
          type: NotificationType.ASK_ANSWERED,
          data: {
            action: {
              version: 1,
              type: 'letters',
              conversationId: randomUUID(),
            },
          },
        }),
      ),
    );
    await service.dispatchPending([completionId]);
    expect(dispatch).toHaveBeenCalledTimes(1);
    expect(dispatch).toHaveBeenCalledWith(
      'notification',
      { notificationId: completionId },
      { lane: 'normal' },
    );
    expect(
      await em.count(Notification, {
        userId,
        dedupKey: { $like: 'page:%' },
        status: 'pending',
      }),
    ).toBe(201);
    dispatch.mockClear();
    await service.dispatchPending();
    expect(dispatch).toHaveBeenCalledTimes(201);
    expect(
      new Set(dispatch.mock.calls.map((call) => call[1].notificationId)).size,
    ).toBe(201);
    expect(
      await em.count(Notification, {
        userId,
        dedupKey: { $like: 'page:%' },
        status: 'sent',
      }),
    ).toBe(201);
  });

  it('keeps a fresh chart schedule when an older asynchronous planner finishes last', async () => {
    const oldContext = {
      chartId: 'chart-old',
      timezone: 'UTC',
      mode: 'western',
      language: 'en',
    };
    const newContext = { ...oldContext, chartId: 'chart-new' };
    const em = orm.em.fork();
    em.persist(
      em.create(
        BirthData,
        { ownerUserId: userId, chartId: oldContext.chartId },
        { partial: true },
      ),
    );
    await em.flush();
    let releaseOldSource;
    const oldSource = new Promise((resolve) => {
      releaseOldSource = resolve;
    });
    const oldPlanner = (async () => {
      const oldIntents = await oldSource;
      await service.reconcileScheduled(
        userId,
        [NotificationType.UPCOMING_EVENT],
        oldIntents,
        oldContext,
      );
    })();
    await em.nativeUpdate(
      BirthData,
      { ownerUserId: userId },
      { chartId: newContext.chartId },
    );
    const planned = (key, context) =>
      intent(key, future, {
        type: NotificationType.UPCOMING_EVENT,
        data: { delivery: { context }, action: { version: 1, type: 'home' } },
      });
    await service.reconcileScheduled(
      userId,
      [NotificationType.UPCOMING_EVENT],
      [planned('fresh-chart', newContext)],
      newContext,
    );
    releaseOldSource([planned('stale-chart', oldContext)]);
    await oldPlanner;
    await service.reconcileScheduled(
      userId,
      [NotificationType.UPCOMING_EVENT],
      [],
      oldContext,
    );
    expect(
      await em.count(Notification, { userId, dedupKey: 'stale-chart' }),
    ).toBe(0);
    const fresh = await em.findOne(
      Notification,
      { userId, dedupKey: 'fresh-chart' },
      { refresh: true },
    );
    expect(fresh.status).toBe('pending');
    expect(fresh.data.delivery.context.chartId).toBe(newContext.chartId);
  });

  it.each([
    ['timezone', 'Asia/Ho_Chi_Minh'],
    ['conversationMode', 'vedic'],
    ['language', 'vi'],
  ])(
    'rejects an empty stale replacement after the account %s changes',
    async (field, value) => {
      const oldContext = {
        chartId: 'chart-new',
        timezone: 'UTC',
        mode: 'western',
        language: 'en',
      };
      const em = orm.em.fork();
      await em.nativeUpdate(User, { id: userId }, { [field]: value });
      try {
        await service.reconcileScheduled(
          userId,
          [NotificationType.UPCOMING_EVENT],
          [],
          oldContext,
        );
        const fresh = await em.findOne(
          Notification,
          { userId, dedupKey: 'fresh-chart' },
          { refresh: true },
        );
        expect(fresh.status).toBe('pending');
      } finally {
        await em.nativeUpdate(
          User,
          { id: userId },
          { timezone: 'UTC', conversationMode: 'western', language: 'en' },
        );
      }
    },
  );

  it('orders a newly sent planned row ahead of newer-created older feed rows', async () => {
    const em = orm.em.fork();
    const newlySentId = randomUUID();
    const olderSentId = randomUUID();
    await client.query(
      'insert into notifications (id,created_at,updated_at,user_id,type,title,body,status,sent_at,push_dispatched_at) values ($1,$2,now(),$3,$4,$5,$6,$7,$8,now()),($9,$10,now(),$3,$4,$5,$6,$7,$11,now())',
      [
        newlySentId,
        '2020-01-01T00:00:00Z',
        userId,
        'vedic-tip',
        't',
        'b',
        'sent',
        '2098-01-02T00:00:00Z',
        olderSentId,
        '2098-01-01T00:00:00Z',
        '2098-01-01T00:00:00Z',
      ],
    );
    const feed = await service.listFeed(userId, {
      limit: 20,
      offset: 0,
      page: 1,
    });
    expect(feed.data[0].id).toBe(newlySentId);
    expect(feed.data[1].id).toBe(olderSentId);
    expect(
      (
        await em.findOne(Notification, { id: newlySentId })
      ).createdAt.getUTCFullYear(),
    ).toBe(2020);
  });

  it('creates a separate ORM request context for every dispatch tick', async () => {
    const contexts = [];
    const task = new NotificationDispatchTask(orm.em, {
      dispatchPending: async () =>
        contexts.push(RequestContext.getEntityManager()),
    });
    await task.tick();
    await task.tick();
    expect(contexts).toHaveLength(2);
    expect(contexts[0]).toBeDefined();
    expect(contexts[0]).not.toBe(contexts[1]);
    expect(contexts[0]).not.toBe(orm.em);
    expect(RequestContext.getEntityManager()).toBeUndefined();
  });

  it('cancels due career work while releasing upcoming work and preserving career history', async () => {
    let careerId;
    let upcomingId;
    const historyId = randomUUID();
    await orm.em.fork().transactional(async (tx) => {
      careerId = await service.recordIntent(
        tx,
        userId,
        intent('retired-career', past, {
          type: NotificationType.CAREER_UPDATE,
          titleKey: 'notifications.career-update.title',
          bodyKey: 'notifications.career-update.body',
        }),
      );
      upcomingId = await service.recordIntent(
        tx,
        userId,
        intent('retained-upcoming', past, {
          type: NotificationType.UPCOMING_EVENT,
          titleKey: 'notifications.upcoming-event.title',
          bodyKey: 'notifications.upcoming-event.body',
        }),
      );
      tx.persist(
        tx.create(
          Notification,
          {
            id: historyId,
            userId,
            type: NotificationType.CAREER_UPDATE,
            title: 'notifications.career-update.title',
            body: 'notifications.career-update.body',
            status: 'sent',
            sentAt: past,
            dueAt: past,
            pushDispatchedAt: past,
          },
          { partial: true },
        ),
      );
    });

    await service.dispatchPending([careerId, upcomingId, historyId]);

    const em = orm.em.fork();
    const career = await em.findOneOrFail(Notification, { id: careerId });
    expect(career.status).toBe('cancelled');
    expect(career.nextDispatchAt).toBeNull();
    expect(career.pushDispatchedAt).toBeNull();
    const upcoming = await em.findOneOrFail(Notification, { id: upcomingId });
    expect(upcoming.status).toBe('sent');
    expect(upcoming.sentAt).toBeInstanceOf(Date);
    expect(dispatch).toHaveBeenCalledTimes(1);
    expect(dispatch).toHaveBeenCalledWith(
      'notification',
      { notificationId: upcomingId },
      { lane: 'normal' },
    );
    const history = await service.getById(userId, historyId, 'en');
    expect(history.type).toBe(NotificationType.CAREER_UPDATE);
    expect(history.title).toBe('notifications.career-update.title');
    expect(history.body).toBe('notifications.career-update.body');
    expect(history.sent_at).toEqual(past);
    const feed = await service.listFeed(userId, {
      page: 1,
      limit: 100,
      offset: 0,
    });
    // Earlier tests exercise a multi-page backlog. The historical item can
    // appear on a later page because feed order uses sentAt.
    const rows = [...feed.data];
    for (let page = 2; page <= feed.meta.totalPages; page++) {
      const next = await service.listFeed(userId, {
        page,
        limit: 100,
        offset: (page - 1) * 100,
      });
      rows.push(...next.data);
    }
    expect(rows.some((row) => row.id === historyId)).toBe(true);
    expect(rows.some((row) => row.id === careerId)).toBe(false);
  });
});
