// @ts-nocheck
import { jest } from '@jest/globals';
import { NotificationType } from '@common/enums';
import { ReminderTask } from '@/modules/notifications/schedules/reminder.task';
import { pinoLoggerStub } from '../../config/logger-stub';

// now = 2026-06-29T13:00:00Z
// Asia/Ho_Chi_Minh (UTC+7) local = 20:00
const FIXED_NOW = new Date('2026-06-29T13:00:00Z');

// UTC local at 13:00Z = "13:00"
const FIXED_NOW_UTC_HHMM = '13:00';

function makeEm(settingsList: object[], usersList: object[]) {
  let callCount = 0;
  const find = jest.fn().mockImplementation(() => {
    callCount++;
    if (callCount === 1) return Promise.resolve(settingsList);
    if (callCount === 2) return Promise.resolve(usersList);
    return Promise.resolve([]);
  });
  // INSERT ... RETURNING echoes the inserted (user_id, notification_type,
  // scheduled_local_date) triples so the sweep dispatches exactly the rows it
  // recorded; the advisory-lock SELECT returns nothing.
  const execute = jest
    .fn()
    .mockImplementation((sql: string, params: unknown[]) => {
      if (
        typeof sql === 'string' &&
        sql.includes('INSERT INTO reminder_sends')
      ) {
        const rows: Array<{
          user_id: string;
          notification_type: string;
          scheduled_local_date: string;
        }> = [];
        for (let i = 0; i + 2 < params.length; i += 3) {
          rows.push({
            user_id: params[i] as string,
            notification_type: params[i + 1] as string,
            scheduled_local_date: params[i + 2] as string,
          });
        }
        return Promise.resolve(rows);
      }
      return Promise.resolve(undefined);
    });

  // The task acquires the advisory lock + records the idempotency rows inside
  // ONE per-page em.transactional(cb); the callback uses tx.execute(...) for the
  // lock SELECT and the INSERT ... RETURNING, and returns the rows to dispatch.
  // Reads (settings + users) run OUTSIDE the transaction, on em directly.
  const tx = { find, execute };
  const transactional = jest.fn((cb: (tx: unknown) => unknown) => cb(tx));

  const em = { find, execute, transactional };
  em.fork = jest.fn().mockReturnValue(em);
  return em;
}

function makeNotificationService() {
  return { sendBatchToUsers: jest.fn().mockResolvedValue(undefined) };
}

describe('ReminderTask', () => {
  beforeEach(() => jest.clearAllMocks());

  it.each([
    ['Asia/Ho_Chi_Minh', '07:00', '2026-10-08T00:00:00Z', '2026-10-08'],
    ['Asia/Ho_Chi_Minh', '20:00', '2026-10-08T13:00:00Z', '2026-10-08'],
    ['Asia/Kathmandu', '07:00', '2026-10-08T01:15:00Z', '2026-10-08'],
    ['America/New_York', '07:00', '2026-01-08T12:00:00Z', '2026-01-08'],
    ['America/New_York', '07:00', '2026-07-08T11:00:00Z', '2026-07-08'],
    ['America/Los_Angeles', '20:00', '2026-01-09T04:00:00Z', '2026-01-08'],
  ])('dispatches %s %s at %s using local-date %s', async (timezone, time, instant, localDate) => {
    const userId = 'timezone-fixture';
    const em = makeEm(
      [{ userId, type: NotificationType.PRACTICE_REMINDER, time, enabled: true }],
      [{ id: userId, timezone }],
    );
    const notificationService = makeNotificationService();
    const task = new ReminderTask(pinoLoggerStub(), em as any, notificationService as any);

    await task.tick(new Date(instant));

    expect(notificationService.sendBatchToUsers).toHaveBeenCalledTimes(1);
    expect(notificationService.sendBatchToUsers).toHaveBeenCalledWith([
      expect.objectContaining({ userId, type: NotificationType.PRACTICE_REMINDER }),
    ]);
    expect(em.execute).toHaveBeenCalledWith(
      expect.stringContaining('INSERT INTO reminder_sends'),
      [userId, NotificationType.PRACTICE_REMINDER, localDate],
      'all',
    );
  });

  it.each([
    ['Asia/Ho_Chi_Minh', '07:00', '2026-10-08T07:00:00Z'],
    ['Asia/Ho_Chi_Minh', '20:00', '2026-10-08T20:00:00Z'],
    ['Asia/Kathmandu', '07:00', '2026-10-08T01:00:00Z'],
    ['America/New_York', '07:00', '2026-01-08T11:00:00Z'],
    ['America/New_York', '07:00', '2026-07-08T12:00:00Z'],
  ])('does not dispatch %s %s at the wrong UTC instant %s', async (timezone, time, instant) => {
    const userId = 'wrong-instant';
    const em = makeEm(
      [{ userId, type: NotificationType.PRACTICE_REMINDER, time, enabled: true }],
      [{ id: userId, timezone }],
    );
    const notificationService = makeNotificationService();
    const task = new ReminderTask(pinoLoggerStub(), em as any, notificationService as any);

    await task.tick(new Date(instant));

    expect(notificationService.sendBatchToUsers).not.toHaveBeenCalled();
    expect(em.transactional).not.toHaveBeenCalled();
  });

  it('preserves local-date dedup across ticks even when UTC is on the next date', async () => {
    const userId = 'local-date-dedup';
    const settings = [{ userId, type: NotificationType.PRACTICE_REMINDER, time: '20:00', enabled: true }];
    const users = [{ id: userId, timezone: 'America/Los_Angeles' }];
    const em = makeEm(settings, users);
    const seen = new Set();
    em.execute.mockImplementation(async (sql, params) => {
      if (!sql.includes('INSERT INTO reminder_sends')) return undefined;
      const key = params.join('|');
      if (seen.has(key)) return [];
      seen.add(key);
      return [{ user_id: params[0], notification_type: params[1], scheduled_local_date: params[2] }];
    });
    const notificationService = makeNotificationService();
    const task = new ReminderTask(pinoLoggerStub(), em as any, notificationService as any);
    const sweep = () => em.find.mockResolvedValueOnce(settings).mockResolvedValueOnce(users).mockResolvedValueOnce([]);

    sweep();
    await task.tick(new Date('2026-01-09T04:00:00Z'));
    sweep();
    await task.tick(new Date('2026-01-09T04:03:00Z'));

    expect(notificationService.sendBatchToUsers).toHaveBeenCalledTimes(1);
    expect(seen).toEqual(new Set([`${userId}|practice_reminder|2026-01-08`]));
  });

  it('fires reminder when user-local time matches setting.time', async () => {
    const userId = 'user-1';
    const settings = [
      {
        userId,
        type: NotificationType.PRACTICE_REMINDER,
        time: '20:00',
        enabled: true,
      },
    ];
    const users = [{ id: userId, timezone: 'Asia/Ho_Chi_Minh' }];

    const em = makeEm(settings, users);
    const notificationService = makeNotificationService();
    const task = new ReminderTask(
      pinoLoggerStub(),
      em as any,
      notificationService as any,
    );

    await task.tick(FIXED_NOW);

    expect(notificationService.sendBatchToUsers).toHaveBeenCalledTimes(1);
    expect(notificationService.sendBatchToUsers).toHaveBeenCalledWith([
      {
        userId,
        type: NotificationType.PRACTICE_REMINDER,
        titleKey: 'notifications.practice_reminder.title',
        bodyKey: 'notifications.practice_reminder.body',
        lang: 'en',
      },
    ]);
  });

  it('fires when setting.time falls inside the trailing window (not just the exact minute)', async () => {
    // FIXED_NOW local = 20:00; window covers the last 5 one-minute marks,
    // i.e. 19:56..20:00 — 19:57 is inside that window.
    const userId = 'user-2b';
    const settings = [
      {
        userId,
        type: NotificationType.PRACTICE_REMINDER,
        time: '19:57',
        enabled: true,
      },
    ];
    const users = [{ id: userId, timezone: 'Asia/Ho_Chi_Minh' }];

    const em = makeEm(settings, users);
    const notificationService = makeNotificationService();
    const task = new ReminderTask(
      pinoLoggerStub(),
      em as any,
      notificationService as any,
    );

    await task.tick(FIXED_NOW);

    expect(notificationService.sendBatchToUsers).toHaveBeenCalledTimes(1);
  });

  it('does not fire when target time is outside the trailing window', async () => {
    const userId = 'user-2';
    const settings = [
      {
        userId,
        type: NotificationType.PRACTICE_REMINDER,
        time: '20:01',
        enabled: true,
      },
    ];
    const users = [{ id: userId, timezone: 'Asia/Ho_Chi_Minh' }];

    const em = makeEm(settings, users);
    const notificationService = makeNotificationService();
    const task = new ReminderTask(
      pinoLoggerStub(),
      em as any,
      notificationService as any,
    );

    await task.tick(FIXED_NOW);

    expect(notificationService.sendBatchToUsers).not.toHaveBeenCalled();
  });

  it('uses UTC fallback when timezone is missing/invalid', async () => {
    const userId = 'user-3';
    const settings = [
      {
        userId,
        type: NotificationType.INSPIRATIONAL,
        time: FIXED_NOW_UTC_HHMM,
        enabled: true,
      },
    ];
    const users = [{ id: userId, timezone: 'Bad/Zone' }];

    const em = makeEm(settings, users);
    const notificationService = makeNotificationService();
    const task = new ReminderTask(
      pinoLoggerStub(),
      em as any,
      notificationService as any,
    );

    await task.tick(FIXED_NOW);

    expect(notificationService.sendBatchToUsers).toHaveBeenCalledTimes(1);
    expect(notificationService.sendBatchToUsers).toHaveBeenCalledWith([
      {
        userId,
        type: NotificationType.INSPIRATIONAL,
        titleKey: 'notifications.inspirational.title',
        bodyKey: 'notifications.inspirational.body',
        lang: 'en',
      },
    ]);
  });

  it('maps inspirational and practice_reminder to correct keys', async () => {
    const userId1 = 'user-4';
    const userId2 = 'user-5';
    const settings = [
      {
        userId: userId1,
        type: NotificationType.INSPIRATIONAL,
        time: '20:00',
        enabled: true,
      },
      {
        userId: userId2,
        type: NotificationType.PRACTICE_REMINDER,
        time: '20:00',
        enabled: true,
      },
    ];
    const users = [
      { id: userId1, timezone: 'Asia/Ho_Chi_Minh' },
      { id: userId2, timezone: 'Asia/Ho_Chi_Minh' },
    ];

    const em = makeEm(settings, users);
    const notificationService = makeNotificationService();
    const task = new ReminderTask(
      pinoLoggerStub(),
      em as any,
      notificationService as any,
    );

    await task.tick(FIXED_NOW);

    expect(notificationService.sendBatchToUsers).toHaveBeenCalledTimes(1);
    expect(notificationService.sendBatchToUsers).toHaveBeenCalledWith([
      {
        userId: userId1,
        type: NotificationType.INSPIRATIONAL,
        titleKey: 'notifications.inspirational.title',
        bodyKey: 'notifications.inspirational.body',
        lang: 'en',
      },
      {
        userId: userId2,
        type: NotificationType.PRACTICE_REMINDER,
        titleKey: 'notifications.practice_reminder.title',
        bodyKey: 'notifications.practice_reminder.body',
        lang: 'en',
      },
    ]);
  });

  it('uses UTC fallback for missing timezone', async () => {
    const userId = 'user-6';
    const settings = [
      {
        userId,
        type: NotificationType.PRACTICE_REMINDER,
        time: '13:01',
        enabled: true,
      },
    ];
    const users = [{ id: userId, timezone: undefined }];

    const em = makeEm(settings, users);
    const notificationService = makeNotificationService();
    const task = new ReminderTask(
      pinoLoggerStub(),
      em as any,
      notificationService as any,
    );

    await task.tick(FIXED_NOW);

    expect(notificationService.sendBatchToUsers).not.toHaveBeenCalled();
  });

  it('skips a setting whose user is not found', async () => {
    const userId = 'user-ghost';
    const settings = [
      {
        userId,
        type: NotificationType.INSPIRATIONAL,
        time: '20:00',
        enabled: true,
      },
    ];
    const users: object[] = [];

    const em = makeEm(settings, users);
    const notificationService = makeNotificationService();
    const task = new ReminderTask(
      pinoLoggerStub(),
      em as any,
      notificationService as any,
    );

    await expect(task.tick(FIXED_NOW)).resolves.toBeUndefined();
    expect(notificationService.sendBatchToUsers).not.toHaveBeenCalled();
  });

  it('acquires a PostgreSQL advisory lock before recording dispatch intent (single-replica guard)', async () => {
    const userId = 'user-lock';
    const settings = [
      {
        userId,
        type: NotificationType.PRACTICE_REMINDER,
        time: '20:00',
        enabled: true,
      },
    ];
    const users = [{ id: userId, timezone: 'Asia/Ho_Chi_Minh' }];

    const em = makeEm(settings, users);
    const notificationService = makeNotificationService();
    const task = new ReminderTask(
      pinoLoggerStub(),
      em as any,
      notificationService as any,
    );

    await task.tick(FIXED_NOW);

    // The idempotent reminder_sends insert runs inside one transaction-scoped
    // advisory lock so a concurrent replica cannot double-send. The lock is
    // released before the (now batched, parallel) dispatch — the slow part.
    expect(em.transactional).toHaveBeenCalledTimes(1);
    expect(em.execute).toHaveBeenCalledWith(
      expect.stringContaining('pg_advisory_xact_lock'),
    );
  });

  it('logs a failed reminder batch once per recipient', async () => {
    const userId = 'user-failure';
    const logger = pinoLoggerStub();
    const em = makeEm(
      [
        {
          userId,
          type: NotificationType.PRACTICE_REMINDER,
          time: '20:00',
          enabled: true,
        },
      ],
      [{ id: userId, timezone: 'Asia/Ho_Chi_Minh' }],
    );
    const notificationService = {
      sendBatchToUsers: jest
        .fn()
        .mockRejectedValue(new Error('dispatch failed')),
    };
    const task = new ReminderTask(
      logger as any,
      em as any,
      notificationService as any,
    );

    await expect(task.tick(FIXED_NOW)).resolves.toBeUndefined();

    expect(logger.error).toHaveBeenCalledWith(
      expect.objectContaining({
        userId,
        notificationType: NotificationType.PRACTICE_REMINDER,
      }),
      'Failed to dispatch reminder',
    );
  });

  it('does not overlap a reminder sweep in the same process', async () => {
    const userId = 'user-single-flight';
    const em = makeEm(
      [
        {
          userId,
          type: NotificationType.PRACTICE_REMINDER,
          time: '20:00',
          enabled: true,
        },
      ],
      [{ id: userId, timezone: 'Asia/Ho_Chi_Minh' }],
    );
    let releaseFind: () => void;
    let findStarted: () => void;
    const started = new Promise<void>((resolve) => {
      findStarted = resolve;
    });
    const originalFind = em.find;
    em.find.mockImplementationOnce(async (...args: unknown[]) => {
      findStarted();
      await new Promise<void>((resolve) => {
        releaseFind = resolve;
      });
      return originalFind(...args);
    });
    const notificationService = makeNotificationService();
    const task = new ReminderTask(
      pinoLoggerStub(),
      em as any,
      notificationService as any,
    );

    const firstTick = task.tick(FIXED_NOW);
    await started;
    const overlappingTick = task.tick(FIXED_NOW);

    await expect(overlappingTick).resolves.toBeUndefined();
    expect(em.find).toHaveBeenCalledTimes(1);
    releaseFind();
    await firstTick;
  });

  it('skips dispatch when the (user,type,local-date) idempotency row already exists', async () => {
    // Simulates a second scheduler replica (or a retry after a crashed peer)
    // sweeping the same (user, type, local-day): ON CONFLICT DO NOTHING makes the
    // INSERT ... RETURNING yield 0 rows, so nothing is dispatched. The task must
    // NOT push a duplicate reminder.
    const userId = 'user-idem';
    const settings = [
      {
        userId,
        type: NotificationType.PRACTICE_REMINDER,
        time: '20:00',
        enabled: true,
      },
    ];
    const users = [{ id: userId, timezone: 'Asia/Ho_Chi_Minh' }];

    const em = makeEm(settings, users);
    // The INSERT RETURNING returns nothing when the (user, type, local-day) row
    // already exists (the unique conflict is absorbed by DO NOTHING).
    em.execute.mockImplementation((sql: string) =>
      typeof sql === 'string' && sql.includes('INSERT INTO reminder_sends')
        ? Promise.resolve([])
        : Promise.resolve(undefined),
    );

    const notificationService = makeNotificationService();
    const task = new ReminderTask(
      pinoLoggerStub(),
      em as any,
      notificationService as any,
    );

    await expect(task.tick(FIXED_NOW)).resolves.toBeUndefined();
    // The conflict is absorbed by ON CONFLICT DO NOTHING — no reminder is sent.
    expect(notificationService.sendBatchToUsers).not.toHaveBeenCalled();
  });
});
