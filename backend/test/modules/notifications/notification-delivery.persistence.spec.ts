// @ts-nocheck
import { jest } from '@jest/globals';
import { randomUUID } from 'node:crypto';
import { execFile } from 'node:child_process';
import { promisify } from 'node:util';
import { MikroORM } from '@mikro-orm/postgresql';
import {
  ChangeMessageVisibilityCommand,
  DeleteMessageCommand,
} from '@aws-sdk/client-sqs';
import { SqsWorkerService } from '@common/sqs/services';
import { NotificationType } from '@common/enums';
import { SendNotificationJob } from '@/worker/jobs/handlers/send-notification.job';
import {
  Notification,
  notificationSchema,
} from '@/modules/notifications/entities/notification.entity';
import { userSchema } from '@/modules/users/entities/user.entity';
import { birthDataSchema } from '@/modules/identity/entities/birth-data.entity';

const enabled = process.env.NOTIFICATION_DELIVERY_DATABASE_TEST === 'true';
if (
  enabled &&
  !process.env.DATABASE_NAME?.startsWith('astara_notifications_delivery_')
) {
  throw new Error(
    'Notification delivery persistence requires a disposable astara_notifications_delivery_ database.',
  );
}
const describeDatabase = enabled ? describe : describe.skip;
const execFileAsync = promisify(execFile);
const migration = 'Migration20261224022732_NotificationPushLease';

describeDatabase('Notification delivery lease on PostgreSQL', () => {
  let orm;
  const userId = randomUUID();
  const historicalId = randomUUID();
  const sql = (query, params = []) => orm.em.fork().execute(query, params);
  const migrate = (script) =>
    execFileAsync('npm', ['run', script, '--', '--only', migration], {
      cwd: process.cwd(),
      env: process.env,
    });

  beforeAll(async () => {
    orm = await MikroORM.init({
      host: process.env.DATABASE_HOST,
      port: Number(process.env.DATABASE_PORT),
      dbName: process.env.DATABASE_NAME,
      user: process.env.DATABASE_USER,
      password: process.env.DATABASE_PASSWORD,
      pool: { max: 1 },
      entities: [userSchema, birthDataSchema, notificationSchema],
    });
    await orm.schema.create();
    // Build the previous notifications schema and preserve an existing feed row.
    await sql(
      'alter table notifications drop push_lease_token, drop push_lease_until',
    );
    await sql(
      'insert into users (id, language, timezone, created_at, updated_at) values (?, ?, ?, now(), now())',
      [userId, 'en', 'UTC'],
    );
    await sql(
      'insert into notifications (id, user_id, type, title, body, status, created_at, updated_at, sent_at) values (?, ?, ?, ?, ?, ?, now(), now(), now())',
      [
        historicalId,
        userId,
        NotificationType.VEDIC_TIP,
        'Title',
        'Body',
        'sent',
      ],
    );
    await migrate('db:migration:up');
  }, 60_000);

  afterAll(async () => {
    await orm?.close(true);
  });

  it('applies and rolls back only the nullable lease columns without losing historical delivery state', async () => {
    const readHistorical = async () =>
      (
        await sql(
          'select title, status, push_dispatched_at from notifications where id = ?',
          [historicalId],
        )
      )[0];
    const before = await readHistorical();
    expect(
      (
        await sql(
          'select push_lease_token, push_lease_until from notifications where id = ?',
          [historicalId],
        )
      )[0],
    ).toEqual({ push_lease_token: null, push_lease_until: null });
    await migrate('db:migration:down');
    try {
      expect(await readHistorical()).toEqual(before);
      expect(
        await sql(
          "select column_name from information_schema.columns where table_name = 'notifications' and column_name in ('push_lease_token', 'push_lease_until')",
        ),
      ).toHaveLength(0);
    } finally {
      await migrate('db:migration:up');
    }
    expect(await readHistorical()).toEqual(before);
  }, 60_000);

  it('lets ten real worker deliveries await FCM with one DB connection and recovers a busy duplicate on its last receive', async () => {
    const em = orm.em.fork();
    const rows = Array.from({ length: 10 }, () =>
      em.create(Notification, {
        id: randomUUID(),
        userId,
        type: NotificationType.VEDIC_TIP,
        title: 'Title',
        body: 'Body',
        status: 'sent',
        sentAt: new Date(),
      }),
    );
    rows[0].pushLeaseToken = randomUUID();
    rows[0].pushLeaseUntil = new Date(Date.now() - 1000);
    await em.persist(rows).flush();

    let entered = 0;
    let allEntered;
    const started = new Promise<void>((resolve) => {
      allEntered = resolve;
    });
    let releaseFcm;
    const fcmResult = new Promise((resolve) => {
      releaseFcm = resolve;
    });
    const sendEach = jest.fn(async () => {
      if (++entered === rows.length) allEntered();
      return fcmResult;
    });
    let waitingForLease;
    const leaseWaitStarted = new Promise<void>((resolve) => {
      waitingForLease = resolve;
    });
    const logger = {
      warn: jest.fn(),
      info: jest.fn(),
      error: jest.fn(),
      debug: jest.fn((_details, message) => {
        if (
          message === 'SQS job lock busy — waiting under the current receipt'
        ) {
          waitingForLease();
        }
      }),
    };
    const job = new SendNotificationJob(
      { messaging: () => ({ sendEach }) },
      {
        findByUser: async () => [{ token: 'controlled-token' }],
        removeDeadTokens: jest.fn(),
      },
      { canReceivePush: async () => true },
      { translate: (key) => key },
      logger,
      orm.em,
      { getTier: async () => 'free' },
    );
    const lane = { lane: 'normal', queueName: 'jobs-normal' };
    const sqsSend = jest.fn().mockResolvedValue({});
    const recordFailed = jest.fn().mockResolvedValue(undefined);
    const worker = new SqsWorkerService(
      logger,
      { send: sqsSend },
      { get: () => job },
      [lane],
      orm.em,
      { resolve: async () => 'https://sqs.test/jobs-normal' },
      { record: recordFailed },
    );
    const message = (id, receiveCount = '1') => ({
      MessageId: randomUUID(),
      ReceiptHandle: randomUUID(),
      Body: JSON.stringify({
        type: 'notification',
        payload: { notificationId: id },
      }),
      Attributes: { ApproximateReceiveCount: receiveCount },
    });
    const deliveries = rows.map((row) =>
      worker.processOne(lane, message(row.id)),
    );
    const duplicateMessage = message(rows[0].id, '3');
    let duplicate;
    let timer;
    try {
      await Promise.race([
        started,
        new Promise((_, reject) => {
          timer = setTimeout(
            () =>
              reject(
                new Error('Database connection remained pinned during FCM'),
              ),
            5000,
          );
        }),
      ]);
      clearTimeout(timer);
      // Shorten the persisted lease in the disposable database so this test can
      // observe a real in-receipt retry without waiting the production 90s.
      await sql(
        "update notifications set push_lease_until = now() + interval '5 seconds' where id = ?",
        [rows[0].id],
      );
      duplicate = worker.processOne(lane, duplicateMessage);
      await Promise.race([
        leaseWaitStarted,
        duplicate.then(() => {
          throw new Error('Duplicate exited instead of waiting for its lease');
        }),
        new Promise((_, reject) => {
          timer = setTimeout(
            () => reject(new Error('Duplicate did not enter lease wait')),
            5000,
          );
        }),
      ]);
      expect(
        sqsSend.mock.calls.some(
          ([command]) =>
            (command instanceof ChangeMessageVisibilityCommand ||
              command instanceof DeleteMessageCommand) &&
            command.input.ReceiptHandle === duplicateMessage.ReceiptHandle,
        ),
      ).toBe(false);
      expect(sendEach).toHaveBeenCalledTimes(10);
    } finally {
      clearTimeout(timer);
      releaseFcm({ responses: [{ success: true }] });
      await Promise.allSettled(deliveries);
      if (duplicate) await Promise.allSettled([duplicate]);
    }

    expect(await duplicate).toEqual({
      action: 'delete',
      receiptHandle: duplicateMessage.ReceiptHandle,
    });
    expect(recordFailed).not.toHaveBeenCalled();
    expect(await Promise.all(deliveries)).toEqual(
      rows.map(() => expect.objectContaining({ action: 'delete' })),
    );
    const persisted = await orm.em
      .fork()
      .find(Notification, { id: { $in: rows.map((row) => row.id) } });
    expect(persisted).toHaveLength(10);
    expect(
      persisted.every(
        (row) =>
          row.pushDispatchedAt &&
          row.pushLeaseToken == null &&
          row.pushLeaseUntil == null,
      ),
    ).toBe(true);
    expect(await worker.processOne(lane, message(rows[0].id))).toMatchObject({
      action: 'delete',
    });
    expect(sendEach).toHaveBeenCalledTimes(10);
  }, 90_000);
});
