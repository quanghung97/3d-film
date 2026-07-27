// @ts-nocheck
import { jest } from '@jest/globals';
import { NotificationType } from '@common/enums';
import { ReminderScheduler } from '@/modules/notifications/schedulers/reminder.scheduler';

// now = 2026-06-29T13:00:00Z
// Asia/Ho_Chi_Minh (UTC+7) local = 20:00
const FIXED_NOW = new Date('2026-06-29T13:00:00Z');

// UTC local at 13:00Z = "13:00"
const FIXED_NOW_UTC_HHMM = '13:00';

function makeEm(settingsList: object[], usersList: object[], locked = true) {
  let callCount = 0;
  const find = jest.fn().mockImplementation(() => {
    callCount++;
    if (callCount === 1) return Promise.resolve(settingsList);
    if (callCount === 2) return Promise.resolve(usersList);
    return Promise.resolve([]);
  });

  // The mock tx handed to the transactional callback: only needs getConnection()
  // (for the advisory-lock probe) + getTransactionContext() (4th execute arg).
  const txMock = {
    getConnection: () => ({
      execute: jest.fn().mockResolvedValue([{ locked }]),
    }),
    getTransactionContext: () => undefined,
  };

  const em = {
    find,
    // tick() forks a contextual EM per run; the fork shares the same query API.
    fork: jest.fn(() => em),
    // tick() wraps the sweep in em.transactional so the advisory lock is held for
    // its duration. Invoke the callback with a tx stub the lock probe can use.
    transactional: jest.fn((cb: (tx: typeof txMock) => Promise<void>) =>
      cb(txMock),
    ),
  };
  return em;
}

function makeNotificationService() {
  return { sendToUser: jest.fn().mockResolvedValue(undefined) };
}

describe('ReminderScheduler', () => {
  beforeEach(() => jest.clearAllMocks());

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
    const scheduler = new ReminderScheduler(
      em as any,
      notificationService as any,
    );

    await scheduler.tick(FIXED_NOW);

    expect(notificationService.sendToUser).toHaveBeenCalledTimes(1);
    expect(notificationService.sendToUser).toHaveBeenCalledWith({
      userId,
      type: NotificationType.PRACTICE_REMINDER,
      titleKey: 'notifications.practice_reminder.title',
      bodyKey: 'notifications.practice_reminder.body',
    });
  });

  it('does not fire when minute differs', async () => {
    const userId = 'user-2';
    // setting.time is 20:01 but local time is 20:00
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
    const scheduler = new ReminderScheduler(
      em as any,
      notificationService as any,
    );

    await scheduler.tick(FIXED_NOW);

    expect(notificationService.sendToUser).not.toHaveBeenCalled();
  });

  it('uses UTC fallback when timezone is missing/invalid', async () => {
    const userId = 'user-3';
    // At FIXED_NOW (2026-06-29T13:00:00Z), UTC = 13:00
    const settings = [
      {
        userId,
        type: NotificationType.INSPIRATIONAL,
        time: FIXED_NOW_UTC_HHMM,
        enabled: true,
      },
    ];
    // User has an invalid timezone
    const users = [{ id: userId, timezone: 'Bad/Zone' }];

    const em = makeEm(settings, users);
    const notificationService = makeNotificationService();
    const scheduler = new ReminderScheduler(
      em as any,
      notificationService as any,
    );

    await scheduler.tick(FIXED_NOW);

    expect(notificationService.sendToUser).toHaveBeenCalledTimes(1);
    expect(notificationService.sendToUser).toHaveBeenCalledWith({
      userId,
      type: NotificationType.INSPIRATIONAL,
      titleKey: 'notifications.inspirational.title',
      bodyKey: 'notifications.inspirational.body',
    });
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
    const scheduler = new ReminderScheduler(
      em as any,
      notificationService as any,
    );

    await scheduler.tick(FIXED_NOW);

    expect(notificationService.sendToUser).toHaveBeenCalledTimes(2);
    expect(notificationService.sendToUser).toHaveBeenCalledWith({
      userId: userId1,
      type: NotificationType.INSPIRATIONAL,
      titleKey: 'notifications.inspirational.title',
      bodyKey: 'notifications.inspirational.body',
    });
    expect(notificationService.sendToUser).toHaveBeenCalledWith({
      userId: userId2,
      type: NotificationType.PRACTICE_REMINDER,
      titleKey: 'notifications.practice_reminder.title',
      bodyKey: 'notifications.practice_reminder.body',
    });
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
    const scheduler = new ReminderScheduler(
      em as any,
      notificationService as any,
    );

    await scheduler.tick(FIXED_NOW);

    expect(notificationService.sendToUser).not.toHaveBeenCalled();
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
    // User map is empty — userId not present
    const users: object[] = [];

    const em = makeEm(settings, users);
    const notificationService = makeNotificationService();
    const scheduler = new ReminderScheduler(
      em as any,
      notificationService as any,
    );

    // Should NOT throw
    await expect(scheduler.tick(FIXED_NOW)).resolves.toBeUndefined();
    expect(notificationService.sendToUser).not.toHaveBeenCalled();
  });

  it('skips the whole tick when another pod holds the advisory lock', async () => {
    // Match would normally fire, but lock probe returns locked=false → sweep skipped.
    const userId = 'user-busy';
    const settings = [
      {
        userId,
        type: NotificationType.PRACTICE_REMINDER,
        time: '20:00',
        enabled: true,
      },
    ];
    const users = [{ id: userId, timezone: 'Asia/Ho_Chi_Minh' }];

    const em = makeEm(settings, users, /* locked */ false);
    const notificationService = makeNotificationService();
    const scheduler = new ReminderScheduler(
      em as any,
      notificationService as any,
    );

    await scheduler.tick(FIXED_NOW);

    // Lock busy ⇒ no settings query and no sends.
    expect(em.find).not.toHaveBeenCalled();
    expect(notificationService.sendToUser).not.toHaveBeenCalled();
  });
});
