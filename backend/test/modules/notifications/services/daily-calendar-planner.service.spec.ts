// @ts-nocheck
import { jest } from '@jest/globals';
import { DailyCalendarPlannerService } from '@/modules/notifications/services/daily-calendar-planner.service';

const user = {
  id: 'user-1',
  timezone: 'Asia/Ho_Chi_Minh',
  language: 'vi',
  conversationMode: 'western',
  notificationPlanVersion: 4,
};
const birth = {
  chartId: 'chart-1',
  customerId: 'customer-1',
  chartResultExpiresAt: new Date('2026-11-03T00:00:00Z'),
};
const day = (date, tag = 'supportive') => ({
  date,
  dayTags: [{ tag: 'neutral', startTime: '00:00:00', endTime: '24:00:00' }],
  personalPeriods: [{ tag, startTime: '06:00:00', endTime: '23:00:00' }],
});
function setup(days = [day('2026-10-30'), day('2026-10-31')]) {
  const calendar = {
    queueMonth: jest.fn(async (_, month) => ({
      days: days.filter((d) => d.date.startsWith(month)),
    })),
  };
  const notifications = {
    reconcileScheduled: jest.fn().mockResolvedValue(true),
  };
  return {
    calendar,
    notifications,
    service: new DailyCalendarPlannerService(calendar, notifications),
  };
}

describe('DailyCalendarPlannerService', () => {
  afterEach(() => jest.useRealTimers());

  it('prepares one local 09:00 digest per date from original intervals and persisted context', async () => {
    const ctx = setup();
    const now = new Date('2026-10-30T00:00:00Z');
    const lease = { userId: user.id, version: 4, leaseToken: 'lease' };
    expect(await ctx.service.planUser(user, birth, now, lease)).toBe(true);
    expect(ctx.calendar.queueMonth).toHaveBeenCalledWith(
      expect.objectContaining({
        userId: user.id,
        timezone: user.timezone,
        chartId: birth.chartId,
        sourceRevision: birth.chartResultExpiresAt.toISOString(),
        mode: 'western',
        language: 'vi',
      }),
      '2026-10',
      now,
    );
    const [owner, types, intents, context, actualLease] =
      ctx.notifications.reconcileScheduled.mock.calls[0];
    expect(owner).toBe(user.id);
    expect(types).toEqual(['daily-calendar']);
    expect(intents).toHaveLength(2);
    expect(intents[0]).toMatchObject({
      dedupKey: 'daily-calendar:2026-10-30',
      dueAt: new Date('2026-10-30T02:00:00Z'),
      expiresAt: new Date('2026-10-30T02:15:00Z'),
      payload: {
        type: 'daily-calendar',
        titleKey: 'notifications.daily-calendar.title',
        bodyKey: 'notifications.daily-calendar.body-supportive',
        args: { supportiveWindows: '06:00–23:00', cautionWindows: '' },
        data: {
          action: { version: 1, type: 'calendar', mode: 'western' },
          date: '2026-10-30',
        },
      },
    });
    expect(context).toMatchObject({
      planningVersion: 4,
      timezone: user.timezone,
      chartId: birth.chartId,
    });
    expect(actualLease).toBe(lease);
  });

  it('includes early and late local periods in the same 09:00 digest without changing expiry', async () => {
    const source = day('2026-10-30');
    source.personalPeriods = [
      { tag: 'supportive', startTime: '00:00:00', endTime: '05:59:59' },
      { tag: 'caution', startTime: '22:00:01', endTime: '24:00:00' },
    ];
    const ctx = setup([source]);
    await ctx.service.planUser(user, birth, new Date('2026-10-30T00:00:00Z'));
    expect(ctx.notifications.reconcileScheduled.mock.calls[0][2]).toEqual([
      expect.objectContaining({
        dueAt: new Date('2026-10-30T02:00:00Z'),
        expiresAt: new Date('2026-10-30T02:15:00Z'),
        payload: expect.objectContaining({
          bodyKey: 'notifications.daily-calendar.body-both',
          args: {
            supportiveWindows: '00:00–05:59',
            cautionWindows: '22:00–24:00',
          },
        }),
      }),
    ]);
  });

  it('queues missing data without replacing an existing schedule', async () => {
    const ctx = setup();
    ctx.calendar.queueMonth.mockResolvedValue(null);
    expect(
      await ctx.service.planUser(user, birth, new Date('2026-10-15T00:00:00Z')),
    ).toBe('waiting-calendar');
    expect(ctx.notifications.reconcileScheduled).not.toHaveBeenCalled();
  });

  it('prefetches next month in the final seven days and reconciles cached current days while it prepares', async () => {
    const ctx = setup();
    ctx.calendar.queueMonth.mockImplementation(async (_, month) =>
      month === '2026-10' ? { days: [day('2026-10-30')] } : null,
    );
    expect(
      await ctx.service.planUser(user, birth, new Date('2026-10-30T00:00:00Z')),
    ).toBe('waiting-calendar');
    expect(
      ctx.calendar.queueMonth.mock.calls.map(([, month]) => month),
    ).toEqual(['2026-10', '2026-11']);
    expect(ctx.notifications.reconcileScheduled.mock.calls[0][2]).toHaveLength(
      1,
    );
  });

  it('does not prefetch early in the month', async () => {
    const ctx = setup([day('2026-10-15')]);
    await ctx.service.planUser(user, birth, new Date('2026-10-15T00:00:00Z'));
    expect(ctx.calendar.queueMonth).toHaveBeenCalledTimes(1);
  });

  it('uses the new local month across UTC month boundaries', async () => {
    const ctx = setup([day('2026-11-01')]);
    await ctx.service.planUser(user, birth, new Date('2026-10-31T18:00:00Z'));
    expect(ctx.calendar.queueMonth.mock.calls[0][1]).toBe('2026-11');
  });

  it('uses that date’s DST offset rather than a fixed current offset', async () => {
    const ctx = setup([day('2026-11-01'), day('2026-11-02')]);
    await ctx.service.planUser(
      { ...user, timezone: 'America/New_York' },
      birth,
      new Date('2026-11-01T04:00:00Z'),
    );
    const intents = ctx.notifications.reconcileScheduled.mock.calls[0][2];
    expect(intents.map((i) => i.dueAt.toISOString())).toEqual([
      '2026-11-01T14:00:00.000Z',
      '2026-11-02T14:00:00.000Z',
    ]);
  });

  it('skips expired days, neutral-only days and invalid source dates', async () => {
    const ctx = setup([
      day('2026-10-29'),
      day('2026-10-30'),
      day('2026-10-31', 'neutral'),
      day('2026-10-invalid'),
    ]);
    await ctx.service.planUser(user, birth, new Date('2026-10-30T02:16:00Z'));
    expect(ctx.notifications.reconcileScheduled.mock.calls[0][2]).toEqual([]);
  });

  it('allows a small scheduler catch-up window without sending late digests', async () => {
    const ctx = setup([day('2026-10-30')]);
    await ctx.service.planUser(user, birth, new Date('2026-10-30T02:01:00Z'));
    expect(ctx.notifications.reconcileScheduled.mock.calls[0][2]).toHaveLength(
      1,
    );
  });

  it('selects localized body keys for both and caution-only intervals', async () => {
    const both = day('2026-10-30');
    both.personalPeriods = [
      { tag: 'supportive', startTime: '07:00:00', endTime: '09:00:00' },
      { tag: 'caution', startTime: '10:00:00', endTime: '11:00:00' },
    ];
    const ctx = setup([both, day('2026-10-31', 'caution')]);
    await ctx.service.planUser(user, birth, new Date('2026-10-30T00:00:00Z'));
    expect(
      ctx.notifications.reconcileScheduled.mock.calls[0][2].map(
        (i) => i.payload.bodyKey,
      ),
    ).toEqual([
      'notifications.daily-calendar.body-both',
      'notifications.daily-calendar.body-caution',
    ]);
  });

  it('clears the calendar schedule without chart/customer and never calls Core preparation', async () => {
    const ctx = setup();
    await ctx.service.planUser(user, null, new Date('2026-10-30T00:00:00Z'));
    expect(ctx.calendar.queueMonth).not.toHaveBeenCalled();
    expect(ctx.notifications.reconcileScheduled.mock.calls[0][2]).toEqual([]);
  });

  it('propagates obsolete lease rejection and preserves per-date dedup across context changes', async () => {
    const ctx = setup([day('2026-10-30')]);
    ctx.notifications.reconcileScheduled.mockResolvedValue(false);
    expect(
      await ctx.service.planUser(user, birth, new Date('2026-10-30T00:00:00Z')),
    ).toBe(false);
    const first =
      ctx.notifications.reconcileScheduled.mock.calls[0][2][0].dedupKey;
    await ctx.service.planUser(
      { ...user, language: 'en' },
      birth,
      new Date('2026-10-30T00:00:00Z'),
    );
    expect(
      ctx.notifications.reconcileScheduled.mock.calls[1][2][0].dedupKey,
    ).toBe(first);
  });
});
