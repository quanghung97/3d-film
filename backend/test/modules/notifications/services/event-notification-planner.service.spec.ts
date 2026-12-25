// @ts-nocheck
import { jest } from '@jest/globals';
import { readFileSync } from 'node:fs';
import { EventNotificationPlannerService } from '@/modules/notifications/services/event-notification-planner.service';
import { NotificationType } from '@common/enums';

const now = new Date('2026-10-13T00:00:00Z');
function chart(mode, tier, alias = false) {
  const minor = {
    planet: alias ? 'South Node' : 'Ketu',
    startDate: '2026-10-18',
    endDate: '2026-11-01',
  };
  const sub = {
    planet: 'Saturn',
    startDate: tier === 'pratyantar' ? '2026-01-01' : minor.startDate,
    endDate: '2028-01-01',
  };
  const major = {
    planet: alias ? 'North Node' : 'Rahu',
    startDate: tier === 'maha' ? minor.startDate : '2025-01-01',
    endDate: '2030-01-01',
  };
  const result =
    mode === 'vedic'
      ? {
          mode,
          dasha: {
            vimshottariDasha: { mahadashas: [{ ...major, antardasas: [sub] }] },
          },
        }
      : {
          mode,
          period: {
            planetaryPeriods: {
              majorPeriods: [{ ...major, subPeriods: [sub] }],
            },
          },
        };
  return { result, minor, sub };
}
function setup(
  mode = 'vedic',
  language = 'vi',
  tier = 'pratyantar',
  alias = false,
) {
  const source = chart(mode, tier, alias);
  const user = {
    id: 'u1',
    conversationMode: mode,
    language,
    timezone: 'Asia/Ho_Chi_Minh',
  };
  const birth = {
    chartId: 'chart-1',
    customerId: 'customer-1',
    chartResult: source.result,
  };
  const vedic = {
    computePratyantardasha: jest
      .fn()
      .mockResolvedValue({ pratyantardasas: [source.minor] }),
  };
  const upcoming = { getForPlanning: jest.fn().mockResolvedValue([]) };
  const notifications = {
    reconcileScheduled: jest.fn().mockResolvedValue(true),
  };
  const i18n = {
    translate: jest.fn((key, { lang, args = {} }) => {
      let value = JSON.parse(
        readFileSync(`src/i18n/${lang}/period-notifications.json`, 'utf8'),
      );
      for (const part of key.split('.').slice(1)) value = value?.[part];
      return typeof value === 'string'
        ? value.replace(/\{(\w+)\}/g, (_, name) => args[name] ?? '')
        : key;
    }),
  };
  const logger = { warn: jest.fn(), error: jest.fn() };
  const dailyCalendar = { planUser: jest.fn().mockResolvedValue(true) };
  return {
    user,
    birth,
    vedic,
    upcoming,
    notifications,
    logger,
    dailyCalendar,
    source,
    service: new EventNotificationPlannerService(
      vedic,
      upcoming,
      notifications,
      i18n,
      logger,
      dailyCalendar,
    ),
  };
}
function intents(ctx, type) {
  return (
    ctx.notifications.reconcileScheduled.mock.calls.find(([, types]) =>
      types.includes(type),
    )?.[2] ?? []
  );
}

describe('EventNotificationPlannerService', () => {
  afterEach(() => jest.useRealTimers());

  it('uses the current clock and UTC defaults for cached upcoming cards without a saved hierarchy', async () => {
    jest.useFakeTimers().setSystemTime(now);
    const ctx = setup('western', 'en');
    delete ctx.user.timezone;
    ctx.birth.chartResult = { mode: 'western' };
    const card = {
      id: 'cached-event',
      timing: 'future',
      title: 'Mars enters Leo',
      narrativeWindow: { startAtUtc: '2026-10-18T02:00:00Z' },
    };
    ctx.upcoming.getForPlanning.mockResolvedValue([card]);
    expect(await ctx.service.planUser(ctx.user, ctx.birth)).toBe(true);
    expect(ctx.vedic.computePratyantardasha).not.toHaveBeenCalled();
    expect(intents(ctx, NotificationType.DASHA_UPCOMING)).toEqual([]);
    expect(intents(ctx, NotificationType.UPCOMING_EVENT)[0]).toEqual(
      expect.objectContaining({
        dueAt: new Date('2026-10-17T16:00:00Z'),
        expiresAt: new Date('2026-10-18T02:00:00Z'),
      }),
    );
  });

  it('reports an incomplete source read so the worker schedules a retry', async () => {
    const ctx = setup();
    ctx.upcoming.getForPlanning.mockRejectedValueOnce(
      new Error('Core unavailable'),
    );
    expect(await ctx.service.planUser(ctx.user, ctx.birth, now)).toBe(false);
    expect(ctx.notifications.reconcileScheduled).toHaveBeenCalledTimes(1);
  });

  it('stops further Core work after reconciliation rejects an obsolete lease', async () => {
    const ctx = setup();
    const lease = { userId: ctx.user.id, version: 4, leaseToken: 'old-lease' };
    ctx.user.notificationPlanVersion = 4;
    ctx.notifications.reconcileScheduled.mockResolvedValueOnce(false);
    expect(await ctx.service.planUser(ctx.user, ctx.birth, now, lease)).toBe(
      false,
    );
    expect(ctx.upcoming.getForPlanning).not.toHaveBeenCalled();
    expect(
      ctx.notifications.reconcileScheduled.mock.calls[0][3].planningVersion,
    ).toBe(4);
    expect(ctx.notifications.reconcileScheduled.mock.calls[0][4]).toBe(lease);
  });

  it('reports a rejected upcoming replacement as incomplete', async () => {
    const ctx = setup();
    ctx.notifications.reconcileScheduled
      .mockResolvedValueOnce(true)
      .mockResolvedValueOnce(false);
    expect(await ctx.service.planUser(ctx.user, ctx.birth, now)).toBe(false);
  });

  it('distinguishes a pending calendar from real planning failures', async () => {
    const ctx = setup();
    ctx.dailyCalendar.planUser.mockResolvedValue('waiting-calendar');
    expect(await ctx.service.planUser(ctx.user, ctx.birth, now)).toBe(
      'waiting-calendar',
    );
    ctx.upcoming.getForPlanning.mockRejectedValue(
      new Error('partner unavailable'),
    );
    expect(await ctx.service.planUser(ctx.user, ctx.birth, now)).toBe(false);
  });

  it('uses UTC, English and Western presentation for unset account preferences', async () => {
    const ctx = setup();
    delete ctx.user.timezone;
    delete ctx.user.language;
    delete ctx.user.conversationMode;
    expect(await ctx.service.planUser(ctx.user, ctx.birth, now)).toBe(true);
    const scheduled = intents(ctx, NotificationType.DASHA_UPCOMING);
    expect(scheduled[0].dueAt.toISOString()).toBe('2026-10-15T16:00:00.000Z');
    expect(scheduled[0].payload.lang).toBe('en');
    expect(scheduled[0].payload.data.action.mode).toBe('western');
  });

  it('does not call the tier-three source until a saved hierarchy is available', async () => {
    const ctx = setup();
    delete ctx.birth.chartResult;
    expect(await ctx.service.planUser(ctx.user, ctx.birth, now)).toBe(true);
    expect(ctx.vedic.computePratyantardasha).not.toHaveBeenCalled();
    expect(intents(ctx, NotificationType.DASHA_UPCOMING)).toEqual([]);
  });

  it('skips invalid hierarchy records and requests only parents overlapping the planning window', async () => {
    const ctx = setup();
    const major = ctx.birth.chartResult.dasha.vimshottariDasha.mahadashas[0];
    ctx.birth.chartResult.dasha.vimshottariDasha.mahadashas = [
      { planet: '', startDate: '2026-01-01', endDate: '2027-01-01' },
      { planet: 'Mars', startDate: 'invalid', endDate: '2027-01-01' },
      {
        ...major,
        antardasas: [
          { planet: 'Mars', startDate: 'invalid', endDate: '2027-01-01' },
          { planet: 'Mars', startDate: '2025-01-01', endDate: '2026-10-10' },
          { planet: 'Mars', startDate: '2027-01-01', endDate: '2028-01-01' },
          ctx.source.sub,
        ],
      },
      { planet: 'Venus', startDate: '2026-11-01', endDate: '2027-01-01' },
    ];
    ctx.vedic.computePratyantardasha.mockResolvedValue({
      pratyantardasas: [
        { planet: 'Mercury', startDate: 'invalid', endDate: '2027-01-01' },
        ctx.source.minor,
        { planet: 'Venus', startDate: '2026-11-01', endDate: '2027-01-01' },
      ],
    });
    await ctx.service.planUser(ctx.user, ctx.birth, now);
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledTimes(1);
    expect(intents(ctx, NotificationType.DASHA_UPCOMING)).toHaveLength(1);
  });

  it.each(
    ['vedic', 'western'].flatMap((mode) =>
      ['vi', 'en'].flatMap((language) =>
        ['maha', 'antar', 'pratyantar'].map((tier) => [mode, language, tier]),
      ),
    ),
  )(
    '%s/%s/%s uses the Core hierarchy, suppresses children and builds the correct draft',
    async (mode, language, tier) => {
      const ctx = setup(mode, language, tier);
      await ctx.service.planUser(ctx.user, ctx.birth, now);
      const scheduled = intents(ctx, NotificationType.DASHA_UPCOMING);
      expect(scheduled).toHaveLength(1);
      const intent = scheduled[0];
      expect(intent.dueAt.toISOString()).toBe('2026-10-15T09:00:00.000Z');
      expect(intent.payload.lang).toBe(language);
      expect(
        ctx.notifications.reconcileScheduled.mock.calls.every(
          (call) =>
            call[3]?.chartId === 'chart-1' &&
            call[3]?.mode === mode &&
            call[3]?.language === language,
        ),
      ).toBe(true);
      expect(intent.payload.data.action).toEqual(
        expect.objectContaining({ version: 1, type: 'ask_prefill', mode }),
      );
      const action = intent.payload.data.action;
      expect(action.periodContext).toEqual(
        expect.objectContaining({
          mode,
          tier,
          startDate: '2026-10-18',
          ancestors: expect.any(Array),
        }),
      );
      expect(action.periodContext.ancestors).toHaveLength(
        tier === 'maha' ? 0 : tier === 'antar' ? 1 : 2,
      );
      expect(action.question).toContain('2026');
      expect(action.question).not.toContain('period-notifications.');
      if (tier === 'pratyantar')
        expect(action.question).toContain(
          language === 'vi'
            ? mode === 'western'
              ? 'Nút Nam'
              : 'Kế Đô'
            : mode === 'western'
              ? 'South Node'
              : 'Ketu',
        );
      if (tier !== 'maha')
        expect(action.question).toContain(
          language === 'vi'
            ? mode === 'western'
              ? 'Nút Bắc'
              : 'La Hầu'
            : mode === 'western'
              ? 'North Node'
              : 'Rahu',
        );
      expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledWith(
        {
          antarPlanet: 'Saturn',
          antarStartDate: ctx.source.sub.startDate,
          antarEndDate: ctx.source.sub.endDate,
          mode,
        },
        undefined,
        undefined,
      );
    },
  );

  it('keeps one source identity across mode, language and node aliases', async () => {
    const vedic = setup('vedic', 'vi', 'pratyantar');
    const western = setup('western', 'en', 'pratyantar', true);
    await vedic.service.planUser(vedic.user, vedic.birth, now);
    await western.service.planUser(western.user, western.birth, now);
    expect(intents(vedic, NotificationType.DASHA_UPCOMING)[0].dedupKey).toBe(
      intents(western, NotificationType.DASHA_UPCOMING)[0].dedupKey,
    );
  });

  it('uses the saved chart source tree when presentation mode has changed', async () => {
    const ctx = setup('vedic', 'en');
    ctx.user.conversationMode = 'western';
    await ctx.service.planUser(ctx.user, ctx.birth, now);
    expect(
      intents(ctx, NotificationType.DASHA_UPCOMING)[0].payload.data.action
        .question,
    ).toContain('Minor period');
    expect(ctx.vedic.computePratyantardasha).toHaveBeenCalledWith(
      expect.objectContaining({ mode: 'western' }),
      undefined,
      undefined,
    );
  });

  it('stops planning subsequent sources when the job deadline aborts a Core calculation', async () => {
    const ctx = setup('vedic', 'en', 'pratyantar');
    const controller = new AbortController();
    ctx.vedic.computePratyantardasha.mockImplementation(
      (_input, _context, signal) =>
        new Promise((_, reject) =>
          signal.addEventListener('abort', () => reject(signal.reason), {
            once: true,
          }),
        ),
    );
    const pending = ctx.service.planUser(
      ctx.user,
      ctx.birth,
      now,
      undefined,
      controller.signal,
    );
    controller.abort(new Error('worker deadline'));
    await expect(pending).rejects.toThrow('worker deadline');
    expect(ctx.upcoming.getForPlanning).not.toHaveBeenCalled();
    expect(ctx.dailyCalendar.planUser).not.toHaveBeenCalled();
    expect(ctx.notifications.reconcileScheduled).not.toHaveBeenCalled();
  });

  it('keeps complete future snapshots, schedules from narrative start, and skips invalid/ongoing cards', async () => {
    const ctx = setup();
    const snapshot = {
      id: 'event-1',
      timing: 'future',
      title: 'Mars enters Leo',
      narrative: 'Story',
      sortAtUtc: '2026-10-13T00:00:00Z',
      narrativeWindow: { startAtUtc: '2026-10-18T02:00:00Z' },
      chatQuestions: ['Why?'],
      why: { mode: 'vedic' },
      milestones: {},
    };
    ctx.upcoming.getForPlanning.mockResolvedValue([
      snapshot,
      { ...snapshot, id: 'event-2' },
      { ...snapshot, id: 'ongoing', timing: 'ongoing' },
      { ...snapshot, id: 'invalid', narrativeWindow: undefined },
      {
        ...snapshot,
        id: 'past-from-cache',
        narrativeWindow: { startAtUtc: '2026-10-12T02:00:00Z' },
      },
      {
        ...snapshot,
        id: 'bad-date',
        narrativeWindow: { startAtUtc: 'invalid' },
      },
      {
        ...snapshot,
        id: 'beyond-notification-window',
        narrativeWindow: { startAtUtc: '2026-11-01T02:00:00Z' },
      },
    ]);
    await ctx.service.planUser(ctx.user, ctx.birth, now);
    const scheduled = intents(ctx, NotificationType.UPCOMING_EVENT);
    expect(scheduled).toHaveLength(2);
    expect(scheduled[0].dueAt.toISOString()).toBe('2026-10-17T09:00:00.000Z');
    expect(scheduled[0].payload.data.action.transitSnapshot).toEqual(snapshot);
  });

  it('cancels all scheduled groups after chart removal', async () => {
    const ctx = setup();
    await ctx.service.planUser(ctx.user, null, now);
    expect(ctx.notifications.reconcileScheduled).toHaveBeenCalledWith(
      'u1',
      [
        NotificationType.DASHA_UPCOMING,
        NotificationType.UPCOMING_EVENT,
        NotificationType.DAILY_CALENDAR,
      ],
      [],
      {
        chartId: null,
        timezone: 'Asia/Ho_Chi_Minh',
        mode: 'vedic',
        language: 'vi',
        planningVersion: 0,
      },
      undefined,
    );
  });

  it('keeps existing period plans on a Core outage while still replanning upcoming', async () => {
    const ctx = setup();
    ctx.vedic.computePratyantardasha.mockRejectedValue(new Error('Core down'));
    await ctx.service.planUser(ctx.user, ctx.birth, now);
    expect(
      ctx.notifications.reconcileScheduled.mock.calls.some(([, types]) =>
        types.includes(NotificationType.DASHA_UPCOMING),
      ),
    ).toBe(false);
    expect(ctx.notifications.reconcileScheduled).toHaveBeenCalledWith(
      'u1',
      [NotificationType.UPCOMING_EVENT],
      [],
      {
        chartId: 'chart-1',
        timezone: 'Asia/Ho_Chi_Minh',
        mode: 'vedic',
        language: 'vi',
        planningVersion: 0,
      },
      undefined,
    );
  });
});
