// @ts-nocheck
import { jest } from '@jest/globals';
import { NotificationType } from '@common/enums';
import { UniqueConstraintViolationException } from '@mikro-orm/core';
import { ReminderTask } from '@/modules/notifications/schedules/reminder.task';
import { pinoLoggerStub } from '../../config/logger-stub';

// now = 2026-06-29T13:00:00Z
// Asia/Ho_Chi_Minh (UTC+7) local = 20:00
const FIXED_NOW = new Date('2026-06-29T13:00:00Z');

// UTC local at 13:00Z = "13:00"
const FIXED_NOW_UTC_HHMM = '13:00';

function makeEm(
  settingsList: object[],
  usersList: object[],
  flushError?: Error,
) {
  let findCount = 0;
  const find = jest.fn().mockImplementation(() => {
    findCount++;
    // Call 1: settings page (non-empty). Call 2: owning users. Call 3+: empty
    // page → loop breaks. The entity arg is ignored by the mock.
    if (findCount === 1) return Promise.resolve(settingsList);
    if (findCount === 2) return Promise.resolve(usersList);
    return Promise.resolve([]);
  });

  const tx = {
    execute: jest.fn().mockResolvedValue(undefined),
    find,
    persist: jest.fn(),
    flush: flushError
      ? jest.fn().mockRejectedValue(flushError)
      : jest.fn().mockResolvedValue(undefined),
  };

  const em = {
    fork: jest.fn().mockImplementation(() => em),
    // The sweep runs the whole body inside a transactional callback that uses
    // `tx` (not the outer em) for every query/persist/flush.
    transactional: jest.fn().mockImplementation((cb: any) => cb(tx)),
  };
  return em;
}

function makeNotificationService() {
  return { sendToUser: jest.fn().mockResolvedValue(undefined) };
}

describe('ReminderTask', () => {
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
    const task = new ReminderTask(
      pinoLoggerStub(),
      em,
      notificationService as any,
    );

    await task.tick(FIXED_NOW);

    expect(notificationService.sendToUser).toHaveBeenCalledTimes(1);
    expect(notificationService.sendToUser).toHaveBeenCalledWith({
      userId,
      type: NotificationType.PRACTICE_REMINDER,
      titleKey: 'notifications.practice_reminder.title',
      bodyKey: 'notifications.practice_reminder.body',
    });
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
      em,
      notificationService as any,
    );

    await task.tick(FIXED_NOW);

    expect(notificationService.sendToUser).toHaveBeenCalledTimes(1);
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
      em,
      notificationService as any,
    );

    await task.tick(FIXED_NOW);

    expect(notificationService.sendToUser).not.toHaveBeenCalled();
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
      em,
      notificationService as any,
    );

    await task.tick(FIXED_NOW);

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
    const task = new ReminderTask(
      pinoLoggerStub(),
      em,
      notificationService as any,
    );

    await task.tick(FIXED_NOW);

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
    const task = new ReminderTask(
      pinoLoggerStub(),
      em,
      notificationService as any,
    );

    await task.tick(FIXED_NOW);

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
    const users: object[] = [];

    const em = makeEm(settings, users);
    const notificationService = makeNotificationService();
    const task = new ReminderTask(
      pinoLoggerStub(),
      em,
      notificationService as any,
    );

    await expect(task.tick(FIXED_NOW)).resolves.toBeUndefined();
    expect(notificationService.sendToUser).not.toHaveBeenCalled();
  });

  it('skips sending when the ReminderSend row already exists (idempotency)', async () => {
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

    // Flush fails as if the (user_id, type, local_date) unique row already exists.
    const em = makeEm(
      settings,
      users,
      new UniqueConstraintViolationException('duplicate'),
    );
    const notificationService = makeNotificationService();
    const task = new ReminderTask(
      pinoLoggerStub(),
      em,
      notificationService as any,
    );

    await expect(task.tick(FIXED_NOW)).resolves.toBeUndefined();
    expect(notificationService.sendToUser).not.toHaveBeenCalled();
  });
});
