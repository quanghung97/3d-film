// @ts-nocheck
import { jest } from '@jest/globals';
import { RequestContext } from '@mikro-orm/core';
import { Test } from '@nestjs/testing';
import { I18nService } from 'nestjs-i18n';
import { Language } from '@common/enums';
import { I18nModule } from '@/i18n/i18n.module';
import { EngagementPushTask } from '@/modules/notifications/schedules/engagement-push.task';
import { notificationDeliveryIsStale } from '@/modules/notifications/helpers/notification-delivery.helper';

const TUESDAY = new Date('2026-06-30T07:00:00Z');
const WEDNESDAY = new Date('2026-08-05T12:30:00Z');
const SUNDAY = new Date('2026-08-09T12:30:00Z');
const MONDAY = new Date('2026-06-29T02:00:00Z');
const WEEK_MS = 7 * 86_400_000;
const user = { id: 'u1', timezone: 'Asia/Ho_Chi_Minh', language: 'vi' };
function setup(users = [user]) {
  let recipients = users;
  const alreadyClaimed = new Set<string>();
  const tx = {
    execute: jest.fn(async (_sql, params) => [{ user_id: params[0] }]),
  };
  const em = {
    fork: jest.fn(),
    execute: jest.fn(async (sql, params = []) => {
      if (sql.includes('distinct timezone'))
        return [...new Set(recipients.map((row) => row.timezone))].map(
          (timezone) => ({ timezone }),
        );
      const [timezone, ...rest] = params;
      const cursor = sql.includes('u.id > ?') ? rest[0] : undefined;
      return recipients
        .filter(
          (row) =>
            row.timezone === timezone &&
            (!cursor || row.id > cursor) &&
            !alreadyClaimed.has(row.id),
        )
        .slice(0, 200);
    }),
    transactional: jest.fn((fn) => fn(tx)),
  };
  em.fork.mockReturnValue(em);
  const notifications = {
    recordIntent: jest.fn(async (_tx, id) => `n${id.slice(1)}`),
    dispatchPending: jest.fn().mockResolvedValue(undefined),
    sendBatchToUsers: jest.fn(),
  };
  const entitlement = { getTier: jest.fn().mockResolvedValue('free') };
  const logger = { warn: jest.fn(), error: jest.fn() };
  return {
    em,
    tx,
    notifications,
    entitlement,
    logger,
    alreadyClaimed,
    setUsers: (value) => {
      recipients = value;
    },
    task: new EngagementPushTask(logger, em, notifications, entitlement),
  };
}
describe('EngagementPushTask durable weekly schedule', () => {
  beforeEach(() =>
    jest
      .spyOn(RequestContext, 'create')
      .mockImplementation((_em, run) => run()),
  );
  afterEach(() => jest.restoreAllMocks());
  it('records Tuesday upsell in the dedup transaction then dispatches', async () => {
    const ctx = setup();
    await ctx.task.tick(TUESDAY);
    expect(ctx.notifications.recordIntent).toHaveBeenCalledWith(
      ctx.tx,
      'u1',
      expect.objectContaining({
        dedupKey: 'weekly:pro-upsell:2026-06-30',
        dueAt: TUESDAY,
        payload: expect.objectContaining({
          type: 'pro-upsell',
          data: expect.objectContaining({
            action: { version: 1, type: 'paywall' },
          }),
        }),
      }),
    );
    expect(ctx.tx.execute).toHaveBeenCalledWith(
      expect.stringContaining('INSERT INTO reminder_sends'),
      ['u1', 'pro-upsell', '2026-06-30'],
      'all',
    );
    expect(ctx.notifications.dispatchPending).toHaveBeenCalledTimes(1);
    expect(ctx.notifications.dispatchPending).toHaveBeenCalledWith(['n1']);
    expect(ctx.notifications.sendBatchToUsers).not.toHaveBeenCalled();
  });
  it('publishes only newly committed notification IDs once per page', async () => {
    const ctx = setup([user, { ...user, id: 'u2' }, { ...user, id: 'u3' }]);
    ctx.tx.execute.mockResolvedValueOnce([]);
    ctx.notifications.recordIntent
      .mockResolvedValueOnce('n2')
      .mockResolvedValueOnce('n3');
    await ctx.task.tick(WEDNESDAY);
    expect(ctx.notifications.recordIntent).toHaveBeenCalledTimes(2);
    expect(ctx.notifications.dispatchPending).toHaveBeenCalledTimes(1);
    expect(ctx.notifications.dispatchPending).toHaveBeenCalledWith([
      'n2',
      'n3',
    ]);
  });
  it('reads only due timezone accounts and skips existing reminder slots', async () => {
    const ctx = setup([
      user,
      { ...user, id: 'u2' },
      { ...user, id: 'u3', timezone: 'UTC' },
    ]);
    ctx.alreadyClaimed.add('u2');
    await ctx.task.tick(WEDNESDAY);
    expect(ctx.em.execute).toHaveBeenCalledTimes(2);
    expect(ctx.em.execute.mock.calls[1][0]).toContain('not exists');
    expect(ctx.em.execute.mock.calls[1][1]).toEqual([
      user.timezone,
      'vedic-tip',
      '2026-08-05',
    ]);
    expect(ctx.notifications.recordIntent).toHaveBeenCalledTimes(1);
    expect(ctx.notifications.recordIntent.mock.calls[0][1]).toBe('u1');
  });
  it('skips overlapping sweeps', async () => {
    const ctx = setup();
    let release;
    ctx.notifications.recordIntent.mockImplementationOnce(
      () =>
        new Promise((resolve) => {
          release = resolve;
        }),
    );
    const first = ctx.task.tick(WEDNESDAY);
    while (!release) await Promise.resolve();
    await ctx.task.tick(WEDNESDAY);
    release('n1');
    await first;
    expect(ctx.notifications.recordIntent).toHaveBeenCalledTimes(1);
  });
  it.each(['pro', 'missing', 'error'])(
    'does not reserve a slot for %s entitlement',
    async (tier) => {
      const ctx = setup();
      if (tier === 'error')
        ctx.entitlement.getTier.mockRejectedValue(new Error('payment down'));
      else ctx.entitlement.getTier.mockResolvedValue(tier);
      await ctx.task.tick(TUESDAY);
      expect(ctx.notifications.recordIntent).not.toHaveBeenCalled();
      expect(ctx.tx.execute).not.toHaveBeenCalled();
    },
  );
  it.each([TUESDAY, WEDNESDAY, SUNDAY])(
    'respects existing dedup records for %s',
    async (instant) => {
      const ctx = setup();
      ctx.tx.execute.mockResolvedValue([]);
      await ctx.task.tick(instant);
      expect(ctx.tx.execute).toHaveBeenCalledTimes(1);
      expect(ctx.notifications.recordIntent).not.toHaveBeenCalled();
    },
  );
  it('schedules consecutive topics on Wednesday and Sunday in the same local week', async () => {
    const ctx = setup([user, { ...user, id: 'u2' }]);
    await ctx.task.tick(WEDNESDAY);
    expect(ctx.notifications.recordIntent).toHaveBeenCalledTimes(2);
    const first = ctx.notifications.recordIntent.mock.calls[0][2];
    expect(first.payload.data.action).toEqual({ version: 1, type: 'home' });
    expect(first.payload.titleKey).toBe(
      'learning-tips.sidereal-zodiac.shock.title',
    );
    expect(first.payload.bodyKey).toBe(
      'learning-tips.sidereal-zodiac.shock.body',
    );
    const second = ctx.notifications.recordIntent.mock.calls[1][2];
    expect(second.payload.titleKey).toBe(first.payload.titleKey);
    expect(second.payload.bodyKey).toBe(first.payload.bodyKey);
    expect(first.dueAt).toEqual(WEDNESDAY);
    expect(first.expiresAt.toISOString()).toBe('2026-08-05T13:30:00.000Z');
    expect(first.dedupKey).toBe('weekly:vedic-tip:2026-08-05');
    ctx.setUsers([user]);
    await ctx.task.tick(SUNDAY);
    const sunday = ctx.notifications.recordIntent.mock.calls[2][2];
    expect(sunday.payload.titleKey).toBe(
      'learning-tips.twelve-signs.curiosity.title',
    );
    expect(sunday.dueAt).toEqual(SUNDAY);
    expect(sunday.expiresAt.toISOString()).toBe('2026-08-09T13:30:00.000Z');
    expect(sunday.dedupKey).toBe('weekly:vedic-tip:2026-08-09');
  });
  it('retries the same copy and expiration within the local send window', async () => {
    const ctx = setup();
    ctx.notifications.recordIntent.mockRejectedValueOnce(
      new Error('insert failed'),
    );
    await ctx.task.tick(WEDNESDAY);
    ctx.setUsers([user]);
    await ctx.task.tick(new Date('2026-08-05T13:25:00Z'));
    expect(ctx.notifications.recordIntent).toHaveBeenCalledTimes(2);
    expect(ctx.notifications.recordIntent.mock.calls[1][2]).toEqual(
      ctx.notifications.recordIntent.mock.calls[0][2],
    );
    expect(ctx.notifications.dispatchPending).toHaveBeenCalledTimes(1);
  });
  it('uses the local date and send window when UTC is already on the next day', async () => {
    const ctx = setup([{ ...user, timezone: 'America/Los_Angeles' }]);
    const localWednesday = new Date('2026-08-06T02:30:00Z');
    await ctx.task.tick(localWednesday);
    expect(ctx.notifications.recordIntent.mock.calls[0][2]).toMatchObject({
      dedupKey: 'weekly:vedic-tip:2026-08-05',
      dueAt: localWednesday,
      expiresAt: new Date('2026-08-06T03:30:00Z'),
      payload: { titleKey: 'learning-tips.sidereal-zodiac.shock.title' },
    });
  });
  it('uses the account mode for localized terms and preserves the weekly delivery context', async () => {
    const users = [
      { ...user, id: 'w1', conversationMode: 'western' },
      { ...user, id: 'v1', conversationMode: 'vedic' },
      { ...user, id: 'w2', conversationMode: 'western', language: 'fr' },
    ];
    const ctx = setup(users);
    await ctx.task.tick(WEDNESDAY);
    expect(ctx.em.execute.mock.calls[1][0]).toContain('conversation_mode');
    expect(ctx.notifications.recordIntent).toHaveBeenCalledTimes(users.length);
    const first = ctx.notifications.recordIntent.mock.calls[0][2].payload;
    for (const recipient of users) {
      const intent = ctx.notifications.recordIntent.mock.calls.find(
        (call) => call[1] === recipient.id,
      )[2];
      expect(intent.payload).toMatchObject({
        titleKey: first.titleKey,
        bodyKey: first.bodyKey,
        lang: recipient.language,
        args: { mode: recipient.conversationMode },
        data: {
          tipId: first.data.tipId,
          delivery: {
            context: {
              language: recipient.language,
              mode: recipient.conversationMode,
            },
          },
        },
      });
      expect(intent.payload.args).toEqual({ mode: recipient.conversationMode });
      expect(intent.dedupKey).toBe('weekly:vedic-tip:2026-08-05');
      expect(intent.payload.data.action).toEqual({ version: 1, type: 'home' });
    }
  });
  it('defaults an unset profile mode to Western and invalidates the tip after a mode change', async () => {
    const ctx = setup();
    await ctx.task.tick(WEDNESDAY);
    const payload = ctx.notifications.recordIntent.mock.calls[0][2].payload;
    expect(payload.args).toEqual({ mode: 'western' });
    expect(notificationDeliveryIsStale(payload.data, user)).toBe(false);
    expect(
      notificationDeliveryIsStale(payload.data, {
        ...user,
        conversationMode: 'vedic',
      }),
    ).toBe(true);
  });
  it('cycles through all 36 tip variants and resolves both modes in every account language', async () => {
    const payloads = [];
    for (let week = 0; week < 18; week++) {
      for (const day of [WEDNESDAY, SUNDAY]) {
        const ctx = setup();
        await ctx.task.tick(new Date(day.getTime() + week * WEEK_MS));
        payloads.push(ctx.notifications.recordIntent.mock.calls[0][2].payload);
      }
      const weeklyTips = payloads.slice(-2);
      expect(
        weeklyTips.filter((p) => p.titleKey.endsWith('.shock.title')).length,
      ).toBeLessThanOrEqual(1);
    }
    const topics = payloads.map((p) => p.data.tipId);
    expect(new Set(topics.slice(0, 12)).size).toBe(12);
    expect(topics.slice(12, 24)).toEqual(topics.slice(0, 12));
    expect(topics.slice(24, 36)).toEqual(topics.slice(0, 12));
    expect(new Set(payloads.map((p) => p.titleKey)).size).toBe(36);
    const nextCycle = setup();
    await nextCycle.task.tick(new Date(WEDNESDAY.getTime() + 18 * WEEK_MS));
    expect(
      nextCycle.notifications.recordIntent.mock.calls[0][2].payload.titleKey,
    ).toBe(payloads[0].titleKey);

    const moduleRef = await Test.createTestingModule({
      imports: [I18nModule],
    }).compile();
    try {
      await moduleRef.init();
      const i18n = moduleRef.get(I18nService);
      const translations = i18n.getTranslations();
      for (const lang of Object.values(Language)) {
        const graphemes = new Intl.Segmenter(lang);
        for (const { titleKey, bodyKey } of payloads) {
          for (const [key, maxLength] of [
            [titleKey, 40],
            [bodyKey, 120],
          ]) {
            const [namespace, tipId, style, field] = key.split('.');
            const catalog = translations[lang]?.[namespace];
            const template = catalog?.[tipId]?.[style]?.[field];
            expect(template).toEqual(expect.any(String));

            for (const mode of ['vedic', 'western']) {
              const copy = i18n.translate(key, { lang, args: { mode } });
              expect(copy).toBe(
                template.replace(
                  /\$t\(learning-tips\.terms\.([a-z-]+)\.\{mode\}\)/g,
                  (_, term) => catalog.terms[term][mode],
                ),
              );
              expect(copy.trim()).not.toBe('');
              expect(copy).not.toMatch(/\$t\(|\{mode\}|^learning-tips\./);
              expect([...graphemes.segment(copy)].length).toBeLessThanOrEqual(
                maxLength,
              );
            }
          }
        }
      }

      const nodes = 'learning-tips.lunar-nodes.curiosity.title';
      expect(
        i18n.translate(nodes, { lang: 'vi', args: { mode: 'vedic' } }),
      ).toBe('Rahu và Ketu thực ra là gì?');
      expect(
        i18n.translate(nodes, { lang: 'vi', args: { mode: 'western' } }),
      ).toBe('Nút Bắc và Nút Nam thực ra là gì?');
      expect(
        i18n.translate(nodes, { lang: 'unknown', args: { mode: 'western' } }),
      ).toBe('What are North Node and South Node?');
      expect(
        i18n.translate('notifications.vedic-tip.body', {
          lang: 'vi',
          args: { tip: 'Nội dung đã lưu' },
        }),
      ).toBe('Nội dung đã lưu');
    } finally {
      await moduleRef.close();
    }
  });
  it.each([
    '2026-08-05T12:29:00Z',
    '2026-08-05T13:30:00Z',
    '2026-08-06T02:00:00Z',
    '2026-08-09T12:29:00Z',
    '2026-08-09T13:30:00Z',
    '2026-08-10T12:30:00Z',
  ])(
    'does not claim a tip slot outside its local send window at %s',
    async (instant) => {
      const ctx = setup();
      await ctx.task.tick(new Date(instant));
      expect(ctx.tx.execute).not.toHaveBeenCalled();
      expect(ctx.notifications.recordIntent).not.toHaveBeenCalled();
    },
  );
  it('does not reserve or dispatch the retired Monday career update', async () => {
    const ctx = setup();
    await ctx.task.tick(MONDAY);
    expect(ctx.tx.execute).not.toHaveBeenCalled();
    expect(ctx.notifications.recordIntent).not.toHaveBeenCalled();
    expect(ctx.notifications.dispatchPending).not.toHaveBeenCalled();
  });
  it('does not dispatch when recording the notification rolls back', async () => {
    const ctx = setup();
    ctx.notifications.recordIntent.mockRejectedValue(
      new Error('insert failed'),
    );
    await ctx.task.tick(TUESDAY);
    expect(ctx.notifications.dispatchPending).not.toHaveBeenCalled();
  });
  it('uses keyset pages and RequestContext', async () => {
    const ctx = setup(
      Array.from({ length: 201 }, (_, i) => ({
        ...user,
        id: `u${String(i).padStart(3, '0')}`,
      })),
    );
    await ctx.task.tick(TUESDAY);
    expect(RequestContext.create).toHaveBeenCalled();
    expect(ctx.em.execute.mock.calls[2][0]).toContain('u.id > ?');
    expect(ctx.em.execute.mock.calls[2][1]).toEqual([
      user.timezone,
      'u199',
      'pro-upsell',
      '2026-06-30',
    ]);
    expect(ctx.notifications.dispatchPending).toHaveBeenCalledTimes(2);
  });
});
