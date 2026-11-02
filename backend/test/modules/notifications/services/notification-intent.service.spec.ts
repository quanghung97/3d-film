// @ts-nocheck
import { jest } from '@jest/globals';
import { NotFoundException } from '@nestjs/common';
import { NotificationService } from '@/modules/notifications/services/notification.service';
import { Notification } from '@/modules/notifications/entities/notification.entity';
import { NotificationStatus } from '@/modules/notifications/enums';
import { NotificationType } from '@common/enums';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';

function harness() {
  const em = {
    fork: jest.fn(),
    transactional: jest.fn(async (work) => work(em)),
    findOne: jest.fn(async (entity) =>
      entity === User ? { id: 'u1', deletionState: 'active' } : null,
    ),
    find: jest.fn().mockResolvedValue([]),
    create: jest.fn((entity, data) => ({ id: 'n1', ...data })),
    persist: jest.fn(),
    nativeUpdate: jest.fn().mockResolvedValue(1),
    flush: jest.fn().mockResolvedValue(undefined),
  };
  em.fork.mockReturnValue(em);
  const dispatch = jest.fn().mockResolvedValue(undefined);
  const logger = { error: jest.fn() };
  const service = new NotificationService(
    em,
    { dispatch },
    { translate: (key) => key },
    logger,
  );
  return { em, dispatch, logger, service };
}

const future = new Date('2099-01-01T16:00:00Z');
const past = new Date('2020-01-01T16:00:00Z');
const payload = {
  userId: 'u1',
  type: NotificationType.PRO_UPSELL,
  titleKey: 'notifications.pro-upsell.title',
  bodyKey: 'notifications.pro-upsell.body',
  data: { action: { version: 1, type: 'paywall' } },
};
const intent = { dedupKey: 'weekly:2026-10-13', dueAt: future, payload };

describe('durable notification intents', () => {
  it('does not record an intent for a missing account', async () => {
    const ctx = harness();
    ctx.em.findOne.mockResolvedValue(null);
    expect(await ctx.service.recordIntent(ctx.em, 'u1', intent)).toBeNull();
    expect(ctx.em.create).not.toHaveBeenCalled();
  });

  it('accepts an empty reconciliation without querying the account', async () => {
    const ctx = harness();
    expect(await ctx.service.reconcileScheduled('u1', [], [])).toBe(true);
    expect(ctx.em.findOne).not.toHaveBeenCalled();
  });

  it.each([null, { id: 'u1', deletionState: 'deletion_pending' }])(
    'rejects reconciliation for an unavailable account (%j)',
    async (user) => {
      const ctx = harness();
      ctx.em.findOne.mockResolvedValue(user);
      expect(
        await ctx.service.reconcileScheduled(
          'u1',
          [NotificationType.UPCOMING_EVENT],
          [],
        ),
      ).toBe(false);
      expect(ctx.em.nativeUpdate).not.toHaveBeenCalled();
    },
  );

  it('persists expiry alongside an existing context and supports intents with no action data', async () => {
    const ctx = harness();
    await ctx.service.recordIntent(ctx.em, 'u1', {
      ...intent,
      expiresAt: future,
      payload: {
        ...payload,
        data: { delivery: { context: { planningVersion: 4 } } },
      },
    });
    expect(ctx.em.create.mock.calls[0][1].data.delivery).toEqual({
      context: { planningVersion: 4 },
      expiresAt: future.toISOString(),
    });
    await ctx.service.recordIntent(ctx.em, 'u1', {
      ...intent,
      expiresAt: future,
      payload: { ...payload, data: undefined },
    });
    expect(ctx.em.create.mock.calls[1][1].data.delivery).toEqual({
      expiresAt: future.toISOString(),
    });
  });

  it('accepts a current chartless replacement and leaves delivered identities unchanged', async () => {
    const ctx = harness();
    ctx.em.find.mockResolvedValue([
      { id: 'sent', dedupKey: intent.dedupKey, status: 'sent' },
    ]);
    expect(
      await ctx.service.reconcileScheduled(
        'u1',
        [NotificationType.PRO_UPSELL],
        [intent],
        { chartId: null, timezone: 'UTC', mode: 'western', language: 'en' },
      ),
    ).toBe(true);
    expect(ctx.em.create).not.toHaveBeenCalled();
  });
  it('records a hidden intent in the caller transaction without publishing', async () => {
    const { service, em, dispatch } = harness();
    await expect(service.recordIntent(em, 'u1', intent)).resolves.toBe('n1');
    expect(em.create).toHaveBeenCalledWith(
      Notification,
      expect.objectContaining({
        userId: 'u1',
        dedupKey: intent.dedupKey,
        dueAt: future,
        nextDispatchAt: null,
        status: NotificationStatus.PENDING,
        data: expect.objectContaining({
          action: payload.data.action,
          titleKey: payload.titleKey,
        }),
      }),
      { partial: true },
    );
    expect(dispatch).not.toHaveBeenCalled();
  });

  it('updates the pending snapshot instead of creating a mode duplicate', async () => {
    const { service, em } = harness();
    const existing = {
      id: 'n1',
      status: NotificationStatus.PENDING,
      dueAt: future,
    };
    em.findOne.mockImplementation(async (entity) =>
      entity === User ? { id: 'u1' } : existing,
    );
    await expect(
      service.recordIntent(em, 'u1', {
        ...intent,
        payload: {
          ...payload,
          data: { action: { version: 1, type: 'home', mode: 'vedic' } },
        },
      }),
    ).resolves.toBe('n1');
    expect(em.create).not.toHaveBeenCalled();
    expect(existing.data.action.mode).toBe('vedic');
  });

  it.each([
    { status: NotificationStatus.SENT },
    { status: NotificationStatus.SENT, pushDispatchedAt: past },
  ])(
    'does not re-plan an already delivered/feed-visible intent (%j)',
    async (state) => {
      const { service, em } = harness();
      em.findOne.mockImplementation(async (entity) =>
        entity === User ? { id: 'u1' } : { id: 'n1', ...state },
      );
      await expect(service.recordIntent(em, 'u1', intent)).resolves.toBeNull();
      expect(em.create).not.toHaveBeenCalled();
    },
  );

  it('reconciles pending intents while leaving legacy rows outside cancellation', async () => {
    const { service, em } = harness();
    const kept = {
      id: 'n1',
      dedupKey: intent.dedupKey,
      dueAt: future,
      status: NotificationStatus.PENDING,
    };
    em.find.mockResolvedValue([kept]);
    em.findOne.mockImplementation(async (entity) =>
      entity === User ? { id: 'u1', deletionState: 'active' } : kept,
    );
    await service.reconcileScheduled(
      'u1',
      [NotificationType.PRO_UPSELL],
      [intent],
    );
    expect(kept.status).toBe(NotificationStatus.PENDING);
    expect(em.nativeUpdate).toHaveBeenCalledWith(
      Notification,
      expect.objectContaining({
        userId: 'u1',
        dedupKey: { $ne: null, $nin: [intent.dedupKey] },
        dueAt: { $gt: expect.any(Date) },
        status: NotificationStatus.PENDING,
      }),
      expect.objectContaining({ status: 'cancelled' }),
    );
  });

  it.each([
    { chartId: 'old-chart', timezone: 'UTC', mode: 'western', language: 'en' },
    { chartId: null, timezone: 'UTC', mode: 'western', language: 'en' },
    {
      chartId: 'current-chart',
      timezone: 'Asia/Ho_Chi_Minh',
      mode: 'western',
      language: 'en',
    },
  ])(
    'ignores a stale planner result, including an empty replacement (%j)',
    async (context) => {
      const { service, em } = harness();
      em.findOne.mockImplementation(async (entity) =>
        entity === User
          ? {
              id: 'u1',
              timezone: 'UTC',
              conversationMode: 'western',
              language: 'en',
              deletionState: 'active',
            }
          : entity === BirthData
            ? { chartId: 'current-chart' }
            : null,
      );
      await service.reconcileScheduled(
        'u1',
        [NotificationType.PRO_UPSELL],
        [],
        context,
      );
      expect(em.nativeUpdate).not.toHaveBeenCalled();
      expect(em.create).not.toHaveBeenCalled();
    },
  );

  it('publishes only notification ids after the due rows commit', async () => {
    const { service, em, dispatch } = harness();
    const row = {
      id: 'n1',
      userId: 'u1',
      status: NotificationStatus.PENDING,
      dueAt: past,
    };
    em.find.mockImplementation(async (entity) =>
      entity === Notification
        ? [row]
        : entity === User
          ? [
              {
                id: 'u1',
                timezone: 'UTC',
                language: 'en',
                conversationMode: 'western',
              },
            ]
          : [],
    );
    const order = [];
    em.transactional.mockImplementation(async (work) => {
      const result = await work(em);
      order.push('commit');
      return result;
    });
    dispatch.mockImplementation(async () => {
      order.push('dispatch');
    });
    await service.dispatchPending();
    expect(row.status).toBe(NotificationStatus.SENT);
    expect(dispatch).toHaveBeenCalledWith(
      'notification',
      { notificationId: 'n1' },
      { lane: 'normal' },
    );
    expect(order).toEqual(['commit', 'dispatch']);
    expect(em.find).toHaveBeenCalledWith(
      Notification,
      expect.objectContaining({
        status: NotificationStatus.PENDING,
        dueAt: { $lte: expect.any(Date) },
        pushDispatchedAt: null,
      }),
      expect.objectContaining({ limit: 100 }),
    );
  });

  it('keeps the feed item and never republishes after SQS rejects', async () => {
    const { service, em, dispatch, logger } = harness();
    const row = {
      id: 'n1',
      userId: 'u1',
      status: NotificationStatus.PENDING,
      dueAt: past,
      nextDispatchAt: past,
    };
    em.find.mockImplementation(async (entity, where) => {
      if (entity === Notification) {
        const statuses = Array.isArray(where.status?.$in)
          ? where.status.$in
          : [where.status];
        return statuses.includes(row.status) &&
          (!where.nextDispatchAt ||
            row.nextDispatchAt <= where.nextDispatchAt.$lte)
          ? [row]
          : [];
      }
      return entity === User ? [{ id: 'u1' }] : [];
    });
    dispatch.mockRejectedValue(new Error('SQS unavailable'));
    jest.useFakeTimers({ now: new Date('2026-10-13T10:00:00Z') });
    try {
      await expect(service.dispatchPending()).resolves.toBeUndefined();
      expect(row.status).toBe(NotificationStatus.SENT);
      expect(row.sentAt).toBeInstanceOf(Date);
      jest.setSystemTime(new Date('2026-10-13T10:06:00Z'));
      await service.dispatchPending();
      expect(dispatch).toHaveBeenCalledTimes(1);
      expect(row.nextDispatchAt).toBeNull();
    } finally {
      jest.useRealTimers();
    }
    expect(row.pushDispatchedAt).toBeUndefined();
    expect(logger.error).toHaveBeenCalled();
  });

  it('cancels a persisted career update instead of releasing it to the queue', async () => {
    const { service, em, dispatch } = harness();
    const retired = {
      id: 'retired',
      userId: 'u1',
      type: NotificationType.CAREER_UPDATE,
      status: NotificationStatus.PENDING,
      dueAt: past,
      nextDispatchAt: past,
    };
    const upcoming = {
      ...retired,
      id: 'upcoming',
      type: NotificationType.UPCOMING_EVENT,
    };
    em.find.mockImplementation(async (entity) =>
      entity === Notification
        ? [retired, upcoming]
        : entity === User
          ? [{ id: 'u1', deletionState: 'active' }]
          : [],
    );

    await service.dispatchPending();

    expect(retired.status).toBe(NotificationStatus.CANCELLED);
    expect(retired.nextDispatchAt).toBeNull();
    expect(upcoming.status).toBe(NotificationStatus.SENT);
    expect(dispatch).toHaveBeenCalledTimes(1);
    expect(dispatch).toHaveBeenCalledWith(
      'notification',
      { notificationId: 'upcoming' },
      { lane: 'normal' },
    );
  });

  it('dispatches a newly completed reply immediately without claiming an unrelated due backlog', async () => {
    const { service, em, dispatch } = harness();
    const backlog = Array.from({ length: 100 }, (_, index) => ({
      id: `backlog-${index}`,
      userId: 'u1',
      status: NotificationStatus.PENDING,
      dueAt: past,
      nextDispatchAt: past,
    }));
    const reply = {
      id: 'reply',
      userId: 'u1',
      status: NotificationStatus.PENDING,
      dueAt: past,
      nextDispatchAt: past,
    };
    const all = [...backlog, reply];
    em.find.mockImplementation(async (entity, where, options) =>
      entity === Notification
        ? all
            .filter(
              (row) =>
                row.status === NotificationStatus.PENDING &&
                row.dueAt <= new Date() &&
                (!where.id || where.id.$in.includes(row.id)),
            )
            .slice(0, options.limit)
        : entity === User
          ? [{ id: 'u1' }]
          : [],
    );
    await service.dispatchPending(['reply']);
    expect(dispatch).toHaveBeenCalledTimes(1);
    expect(dispatch).toHaveBeenCalledWith(
      'notification',
      { notificationId: 'reply' },
      { lane: 'normal' },
    );
    expect(
      backlog.every((row) => row.status === NotificationStatus.PENDING),
    ).toBe(true);
  });

  it('drains all due pages in one tick and commits each release before publication', async () => {
    const { service, em, dispatch } = harness();
    const due = Array.from({ length: 201 }, (_, index) => ({
      id: `due-${index}`,
      userId: 'u1',
      status: NotificationStatus.PENDING,
      dueAt: past,
      nextDispatchAt: past,
    }));
    em.find.mockImplementation(async (entity, _where, options) =>
      entity === Notification
        ? due
            .filter(
              (row) =>
                row.status === NotificationStatus.PENDING &&
                row.dueAt <= new Date(),
            )
            .slice(0, options.limit)
        : entity === User
          ? [{ id: 'u1' }]
          : [],
    );
    await service.dispatchPending();
    expect(dispatch).toHaveBeenCalledTimes(201);
    expect(
      new Set(dispatch.mock.calls.map((call) => call[1].notificationId)).size,
    ).toBe(201);
    expect(
      due.every(
        (row) =>
          row.status === NotificationStatus.SENT && row.nextDispatchAt === null,
      ),
    ).toBe(true);
    expect(em.transactional).toHaveBeenCalledTimes(3);
  });

  it('does not claim unrelated work for an empty targeted dispatch', async () => {
    const { service, em, dispatch } = harness();
    await service.dispatchPending([]);
    expect(em.transactional).not.toHaveBeenCalled();
    expect(dispatch).not.toHaveBeenCalled();
  });

  it('never publishes rows from a rolled-back due sweep', async () => {
    const { service, em, dispatch } = harness();
    em.find.mockImplementation(async (entity) =>
      entity === Notification
        ? [
            {
              id: 'n1',
              userId: 'u1',
              status: NotificationStatus.PENDING,
              dueAt: past,
            },
          ]
        : [{ id: 'u1' }],
    );
    em.transactional.mockImplementation(async (work) => {
      await work(em);
      throw new Error('rollback');
    });
    await expect(service.dispatchPending()).rejects.toThrow('rollback');
    expect(dispatch).not.toHaveBeenCalled();
  });

  it.each([
    { expiresAt: '2020-01-01T00:00:00Z' },
    { context: { chartId: 'old-chart' } },
    { context: { timezone: 'Asia/Ho_Chi_Minh' } },
  ])(
    'cancels stale or expired work before exposing it in the feed (%j)',
    async (delivery) => {
      const { service, em, dispatch } = harness();
      const row = {
        id: 'n1',
        userId: 'u1',
        status: NotificationStatus.PENDING,
        dueAt: past,
        data: { delivery },
      };
      em.find.mockImplementation(async (entity) =>
        entity === Notification
          ? [row]
          : entity === User
            ? [
                {
                  id: 'u1',
                  timezone: 'UTC',
                  language: 'en',
                  conversationMode: 'western',
                },
              ]
            : entity === BirthData
              ? [{ ownerUserId: 'u1', chartId: 'current-chart' }]
              : [],
      );
      await service.dispatchPending();
      expect(row.status).toBe(NotificationStatus.CANCELLED);
      expect(row.sentAt).toBeUndefined();
      expect(dispatch).not.toHaveBeenCalled();
    },
  );

  it('fetches only a sent notification owned by the caller and preserves unread state', async () => {
    const { service, em } = harness();
    const row = {
      id: 'n1',
      type: NotificationType.PRO_UPSELL,
      title: 't',
      body: 'b',
      status: NotificationStatus.SENT,
      readAt: null,
      createdAt: past,
      data: {
        action: payload.data.action,
        delivery: { expiresAt: future.toISOString() },
        args: {},
      },
    };
    em.findOne.mockResolvedValue(row);
    const dto = await service.getById('u1', 'n1', 'vi');
    expect(em.findOne).toHaveBeenCalledWith(Notification, {
      id: 'n1',
      userId: 'u1',
      status: NotificationStatus.SENT,
    });
    expect(dto.data).toEqual({ action: payload.data.action });
    expect(row.readAt).toBeNull();
    expect(em.flush).not.toHaveBeenCalled();
  });

  it('does not disclose missing, pending, or other users notifications', async () => {
    const { service, em } = harness();
    em.findOne.mockResolvedValue(null);
    await expect(service.getById('u1', 'foreign')).rejects.toBeInstanceOf(
      NotFoundException,
    );
  });
});
