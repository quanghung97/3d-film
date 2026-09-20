// @ts-nocheck
import { jest } from '@jest/globals';
import { NotificationType } from '@common/enums';
import { EngagementPushTask } from '@/modules/notifications/schedules/engagement-push.task';
import { pinoLoggerStub } from '../../config/logger-stub';

// 2026-06-30T07:00:00Z is a TUESDAY.
// Asia/Ho_Chi_Minh (UTC+7) local = Tuesday 14:00 → matches PRO_UPSELL.
const PRO_UPSELL_NOW = new Date('2026-06-30T07:00:00Z');

// 2026-06-29T02:00:00Z is a MONDAY.
// Asia/Ho_Chi_Minh local = Monday 09:00 → matches CAREER_UPDATE.
const CAREER_NOW = new Date('2026-06-29T02:00:00Z');

// 2026-07-02T02:00:00Z is a THURSDAY.
// Asia/Ho_Chi_Minh local = Thursday 09:00 → would match VEDIC_TIP.
const VEDIC_TIP_NOW = new Date('2026-07-02T02:00:00Z');

const TZ = 'Asia/Ho_Chi_Minh';

/**
 * EM stub. `find` returns one page of users then drains, so the keyset loop
 * terminates. `execute` echoes back the reminder_sends rows the sweep inserts,
 * mimicking ON CONFLICT ... RETURNING with no prior sends.
 */
function makeEm(usersList: object[], options = {}) {
  const { alreadySent = [] } = options;
  let userCallCount = 0;

  const find = jest.fn().mockImplementation(() => {
    userCallCount++;
    return Promise.resolve(userCallCount === 1 ? usersList : []);
  });

  const execute = jest.fn().mockImplementation((sql, params) => {
    if (typeof sql === 'string' && sql.includes('INSERT INTO reminder_sends')) {
      const rows = [];
      for (let i = 0; i < params.length; i += 3) {
        const key = `${params[i]}|${params[i + 1]}`;
        // A key in `alreadySent` conflicts, so it is NOT returned.
        if (alreadySent.includes(key)) continue;
        rows.push({
          user_id: params[i],
          notification_type: params[i + 1],
          scheduled_local_date: params[i + 2],
        });
      }
      return Promise.resolve(rows);
    }
    return Promise.resolve(undefined);
  });

  const tx = { find, execute };
  const transactional = jest.fn((cb) => cb(tx));
  const em = { find, execute, transactional };
  em.fork = jest.fn().mockReturnValue(em);
  return em;
}

function makeNotificationService() {
  return { sendBatchToUsers: jest.fn().mockResolvedValue(undefined) };
}

const build = (em, notificationService, entitlement, transitNews) =>
  new EngagementPushTask(
    pinoLoggerStub(),
    em,
    notificationService,
    entitlement,
    transitNews,
  );

describe('EngagementPushTask', () => {
  beforeEach(() => jest.clearAllMocks());

  describe('pro-upsell (N-PAY-05) — Tuesday 14:00 local, Free only', () => {
    it('sends to a Free user when their local weekday + time match', async () => {
      const em = makeEm([{ id: 'u1', timezone: TZ, language: 'vi' }]);
      const notificationService = makeNotificationService();
      const entitlement = { getTier: jest.fn().mockResolvedValue('free') };

      await build(em, notificationService, entitlement).tick(PRO_UPSELL_NOW);

      expect(notificationService.sendBatchToUsers).toHaveBeenCalledTimes(1);
      expect(notificationService.sendBatchToUsers).toHaveBeenCalledWith([
        {
          userId: 'u1',
          type: NotificationType.PRO_UPSELL,
          titleKey: 'notifications.pro-upsell.title',
          bodyKey: 'notifications.pro-upsell.body',
          lang: 'vi',
        },
      ]);
    });

    it('does NOT nag a user who already upgraded to Pro', async () => {
      const em = makeEm([{ id: 'u1', timezone: TZ }]);
      const notificationService = makeNotificationService();
      const entitlement = { getTier: jest.fn().mockResolvedValue('pro') };

      await build(em, notificationService, entitlement).tick(PRO_UPSELL_NOW);

      expect(notificationService.sendBatchToUsers).not.toHaveBeenCalled();
    });

    it('records nothing for a filtered-out user, so an upgrade mid-week is not locked in', async () => {
      const em = makeEm([{ id: 'u1', timezone: TZ }]);
      const entitlement = { getTier: jest.fn().mockResolvedValue('pro') };

      await build(em, makeNotificationService(), entitlement).tick(
        PRO_UPSELL_NOW,
      );

      const inserts = em.execute.mock.calls.filter(([sql]) =>
        String(sql).includes('INSERT INTO reminder_sends'),
      );
      expect(inserts).toHaveLength(0);
    });

    it('skips the user rather than guessing when the tier lookup fails', async () => {
      const em = makeEm([{ id: 'u1', timezone: TZ }]);
      const notificationService = makeNotificationService();
      const entitlement = {
        getTier: jest.fn().mockRejectedValue(new Error('payment down')),
      };

      await build(em, notificationService, entitlement).tick(PRO_UPSELL_NOW);

      expect(notificationService.sendBatchToUsers).not.toHaveBeenCalled();
    });
  });

  describe('career-update (N-CAREER-01) — Monday 09:00 local', () => {
    it('sends only when the user has transit movement to read about', async () => {
      const em = makeEm([{ id: 'u1', timezone: TZ, language: 'en' }]);
      const notificationService = makeNotificationService();
      const transitNews = {
        getEvents: jest.fn().mockResolvedValue({ events: [{ id: 'e1' }] }),
      };

      await build(em, notificationService, undefined, transitNews).tick(
        CAREER_NOW,
      );

      expect(transitNews.getEvents).toHaveBeenCalledWith('u1');
      expect(notificationService.sendBatchToUsers).toHaveBeenCalledWith([
        expect.objectContaining({ type: NotificationType.CAREER_UPDATE }),
      ]);
    });

    it('stays silent when the transit window is empty (no empty promises)', async () => {
      const em = makeEm([{ id: 'u1', timezone: TZ }]);
      const notificationService = makeNotificationService();
      const transitNews = {
        getEvents: jest.fn().mockResolvedValue({ events: [] }),
      };

      await build(em, notificationService, undefined, transitNews).tick(
        CAREER_NOW,
      );

      expect(notificationService.sendBatchToUsers).not.toHaveBeenCalled();
    });

    it('drops the candidate when the partner read throws', async () => {
      const em = makeEm([{ id: 'u1', timezone: TZ }]);
      const notificationService = makeNotificationService();
      const transitNews = {
        getEvents: jest.fn().mockRejectedValue(new Error('partner 503')),
      };

      await build(em, notificationService, undefined, transitNews).tick(
        CAREER_NOW,
      );

      expect(notificationService.sendBatchToUsers).not.toHaveBeenCalled();
    });
  });

  describe('vedic-tip (N-TIP-01) — awaiting content', () => {
    it('sends nothing even when the schedule matches, because no tip content exists', async () => {
      const em = makeEm([{ id: 'u1', timezone: TZ }]);
      const notificationService = makeNotificationService();

      await build(em, notificationService).tick(VEDIC_TIP_NOW);

      expect(notificationService.sendBatchToUsers).not.toHaveBeenCalled();
    });
  });

  describe('scheduling', () => {
    it('does not fire on the wrong local weekday', async () => {
      // Monday 14:00 local — right time, wrong day for pro-upsell.
      const em = makeEm([{ id: 'u1', timezone: TZ }]);
      const notificationService = makeNotificationService();
      const entitlement = { getTier: jest.fn().mockResolvedValue('free') };

      await build(em, notificationService, entitlement).tick(
        new Date('2026-06-29T07:00:00Z'),
      );

      expect(notificationService.sendBatchToUsers).not.toHaveBeenCalled();
    });

    it('does not fire at the wrong local time on the right weekday', async () => {
      // Tuesday 18:00 local — right day, outside the 14:00 window.
      const em = makeEm([{ id: 'u1', timezone: TZ }]);
      const notificationService = makeNotificationService();
      const entitlement = { getTier: jest.fn().mockResolvedValue('free') };

      await build(em, notificationService, entitlement).tick(
        new Date('2026-06-30T11:00:00Z'),
      );

      expect(notificationService.sendBatchToUsers).not.toHaveBeenCalled();
    });

    it("matches each user's OWN timezone, not the server's", async () => {
      // At 07:00Z it is Tue 14:00 in Ho_Chi_Minh but Tue 07:00 in London —
      // only the first user is due.
      const em = makeEm([
        { id: 'u-vn', timezone: TZ },
        { id: 'u-uk', timezone: 'Europe/London' },
      ]);
      const notificationService = makeNotificationService();
      const entitlement = { getTier: jest.fn().mockResolvedValue('free') };

      await build(em, notificationService, entitlement).tick(PRO_UPSELL_NOW);

      expect(notificationService.sendBatchToUsers).toHaveBeenCalledWith([
        expect.objectContaining({ userId: 'u-vn' }),
      ]);
    });

    it('falls back to UTC for a user with no timezone', async () => {
      // 14:00Z on Tuesday → matches for a UTC-defaulted user.
      const em = makeEm([{ id: 'u1', timezone: null }]);
      const notificationService = makeNotificationService();
      const entitlement = { getTier: jest.fn().mockResolvedValue('free') };

      await build(em, notificationService, entitlement).tick(
        new Date('2026-06-30T14:00:00Z'),
      );

      expect(notificationService.sendBatchToUsers).toHaveBeenCalledTimes(1);
    });
  });

  describe('idempotency and concurrency', () => {
    it('takes the advisory lock around the idempotent insert', async () => {
      const em = makeEm([{ id: 'u1', timezone: TZ }]);
      const entitlement = { getTier: jest.fn().mockResolvedValue('free') };

      await build(em, makeNotificationService(), entitlement).tick(
        PRO_UPSELL_NOW,
      );

      expect(em.transactional).toHaveBeenCalledTimes(1);
      expect(em.execute).toHaveBeenCalledWith(
        expect.stringContaining('pg_advisory_xact_lock'),
      );
    });

    it('does not re-send when reminder_sends already holds the row', async () => {
      const em = makeEm([{ id: 'u1', timezone: TZ }], {
        alreadySent: [`u1|${NotificationType.PRO_UPSELL}`],
      });
      const notificationService = makeNotificationService();
      const entitlement = { getTier: jest.fn().mockResolvedValue('free') };

      await build(em, notificationService, entitlement).tick(PRO_UPSELL_NOW);

      expect(notificationService.sendBatchToUsers).not.toHaveBeenCalled();
    });

    it('keeps sweeping when a dispatch fails', async () => {
      const em = makeEm([{ id: 'u1', timezone: TZ }]);
      const notificationService = {
        sendBatchToUsers: jest.fn().mockRejectedValue(new Error('SQS down')),
      };
      const entitlement = { getTier: jest.fn().mockResolvedValue('free') };

      await expect(
        build(em, notificationService, entitlement).tick(PRO_UPSELL_NOW),
      ).resolves.toBeUndefined();
    });
  });

  describe('missing collaborators', () => {
    it('sends no upsell rather than spamming paying users when no entitlement reader is bound', async () => {
      const em = makeEm([{ id: 'u1', timezone: TZ }]);
      const notificationService = makeNotificationService();

      await build(em, notificationService, undefined, undefined).tick(
        PRO_UPSELL_NOW,
      );

      expect(notificationService.sendBatchToUsers).not.toHaveBeenCalled();
    });
  });
});
