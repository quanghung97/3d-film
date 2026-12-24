// @ts-nocheck
import { jest } from '@jest/globals';
import { SendNotificationJob } from '@/worker/jobs/handlers/send-notification.job';
import { Notification } from '@/modules/notifications/entities/notification.entity';
import { NotificationType } from '@common/enums';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { getSqsJobMetadata } from '@common/sqs/decorators';

function harness(overrides = {}) {
  const row = {
    id: 'n1',
    userId: 'u1',
    type: NotificationType.ASK_ANSWERED,
    status: 'sent',
    dueAt: new Date('2020-01-01Z'),
    title: 'notifications.ask-answered.title',
    body: 'notifications.ask-answered.body',
    data: {
      titleKey: 'notifications.ask-answered.title',
      bodyKey: 'notifications.ask-answered.body',
      args: {},
      action: { version: 1, type: 'letters', conversationId: 'c1' },
    },
    ...overrides,
  };
  const user = {
    id: 'u1',
    language: 'vi',
    timezone: 'Asia/Ho_Chi_Minh',
    conversationMode: 'western',
  };
  const em = {
    fork: jest.fn(),
    findOne: jest.fn(async (entity, where) =>
      entity === Notification
        ? where.id === row.id
          ? row
          : null
        : entity === User
          ? user
          : entity === BirthData
            ? { chartId: 'chart1' }
            : null,
    ),
    nativeUpdate: jest.fn(async (_entity, where, changes) => {
      if (where.id !== row.id) return 0;
      if (where.pushLeaseToken && where.pushLeaseToken !== row.pushLeaseToken)
        return 0;
      if (
        changes.pushLeaseToken &&
        row.pushLeaseUntil &&
        row.pushLeaseUntil.getTime() > Date.now()
      )
        return 0;
      Object.assign(row, changes);
      return 1;
    }),
    flush: jest.fn().mockResolvedValue(undefined),
  };
  em.fork.mockReturnValue(em);
  const sendEach = jest
    .fn()
    .mockResolvedValue({ responses: [{ success: true }] });
  const canReceivePush = jest.fn().mockResolvedValue(true);
  const findByUser = jest.fn().mockResolvedValue([{ token: 'tok' }]);
  const getTier = jest.fn().mockResolvedValue('free');
  const translate = jest.fn(
    (key: string, opts: { lang: string }) => `${opts.lang}:${key}`,
  );
  const job = new SendNotificationJob(
    { messaging: () => ({ sendEach }) },
    { findByUser, removeDeadTokens: jest.fn() },
    { canReceivePush },
    { translate },
    { warn: jest.fn() },
    em,
    { getTier },
  );
  return {
    job,
    row,
    user,
    em,
    sendEach,
    canReceivePush,
    findByUser,
    getTier,
    translate,
  };
}

describe('notification-id delivery commands', () => {
  it('uses a row lease without the worker advisory-lock transaction', () => {
    expect(getSqsJobMetadata(SendNotificationJob).unique).toBe(false);
  });

  it('defers a delivery that has an active lease', async () => {
    const { job, sendEach } = harness({
      pushLeaseToken: 'another-worker',
      pushLeaseUntil: new Date(Date.now() + 30_000),
    });
    await expect(job.handle({ notificationId: 'n1' })).rejects.toMatchObject({
      name: 'JobLockBusyError',
      retryAfterSeconds: expect.any(Number),
    });
    expect(sendEach).not.toHaveBeenCalled();
  });

  it('reclaims an expired lease and skips redelivery after completion', async () => {
    const { job, row, sendEach } = harness({
      pushLeaseToken: 'expired-worker',
      pushLeaseUntil: new Date(Date.now() - 1000),
    });
    await job.handle({ notificationId: 'n1' });
    await job.handle({ notificationId: 'n1' });
    expect(sendEach).toHaveBeenCalledTimes(1);
    expect(row).toMatchObject({
      pushDispatchedAt: expect.any(Date),
      pushLeaseToken: null,
      pushLeaseUntil: null,
    });
  });

  it('does not overwrite a newer lease when FCM completes late', async () => {
    const { job, row, sendEach } = harness();
    const newerLease = new Date(Date.now() + 90_000);
    sendEach.mockImplementationOnce(async () => {
      row.pushLeaseToken = 'newer-worker';
      row.pushLeaseUntil = newerLease;
      return { responses: [{ success: true }] };
    });
    await job.handle({ notificationId: 'n1' });
    expect(row).toMatchObject({
      pushLeaseToken: 'newer-worker',
      pushLeaseUntil: newerLease,
    });
    expect(row.pushDispatchedAt).toBeUndefined();
  });

  it('does not release a newer lease when the old FCM attempt fails', async () => {
    const { job, row, sendEach } = harness();
    const newerLease = new Date(Date.now() + 90_000);
    sendEach.mockImplementationOnce(async () => {
      row.pushLeaseToken = 'newer-worker';
      row.pushLeaseUntil = newerLease;
      throw new Error('late failure');
    });
    await expect(job.handle({ notificationId: 'n1' })).rejects.toThrow(
      'late failure',
    );
    expect(row).toMatchObject({
      pushLeaseToken: 'newer-worker',
      pushLeaseUntil: newerLease,
    });
  });

  it('does not begin a push after the worker deadline', async () => {
    const { job, row, sendEach, findByUser } = harness();
    const controller = new AbortController();
    findByUser.mockImplementationOnce(async () => {
      controller.abort(new Error('worker deadline'));
      return [{ token: 'tok' }];
    });
    await expect(
      job.handle({ notificationId: 'n1' }, { signal: controller.signal }),
    ).rejects.toThrow('worker deadline');
    expect(sendEach).not.toHaveBeenCalled();
    expect(row.pushLeaseToken).toBeNull();
  });

  const activeTypes = Object.values(NotificationType).filter(
    (type) => type !== NotificationType.CAREER_UPDATE,
  );
  it.each(activeTypes)(
    'uses the full saved template for stored category %s',
    async (type) => {
      const ctx = harness({ type });
      const titleKey = `notifications.${type}.title`;
      const bodyKey = `notifications.${type}.body`;
      const args = { preview: 'Your saved update' };
      ctx.row.data.titleKey = titleKey;
      ctx.row.data.bodyKey = bodyKey;
      ctx.row.data.args = args;
      ctx.translate.mockImplementation(
        (key, options) =>
          `${options.lang}:${key}:${options.args?.preview ?? 'missing'}`,
      );
      await ctx.job.handle({ notificationId: 'n1' });
      expect(ctx.sendEach.mock.calls[0][0][0].notification).toEqual({
        title: `vi:${titleKey}:Your saved update`,
        body: `vi:${bodyKey}:Your saved update`,
      });
      expect(ctx.translate).toHaveBeenCalledWith(titleKey, {
        lang: 'vi',
        args,
      });
      expect(ctx.translate).toHaveBeenCalledWith(bodyKey, { lang: 'vi', args });
      expect(ctx.sendEach.mock.calls[0][0][0].data).toEqual({
        type,
        notificationId: 'n1',
        conversationId: 'c1',
        recipientUserId: 'u1',
      });
    },
  );

  it.each(['vi', 'en', 'ja'])(
    'uses the full stored preview with recipient locale and interpolation (%s)',
    async (lang) => {
      const ctx = harness();
      ctx.user.language = lang;
      ctx.row.data.args = { preview: 'Your saved answer' };
      ctx.translate.mockImplementation(
        (key, options) =>
          `${options.lang}:${key}:${options.args?.preview ?? 'missing'}`,
      );
      await ctx.job.handle({ notificationId: 'n1' });
      expect(ctx.sendEach.mock.calls[0][0][0].notification).toEqual({
        title: `${lang}:notifications.ask-answered.title:Your saved answer`,
        body: `${lang}:notifications.ask-answered.body:Your saved answer`,
      });
      expect(ctx.translate).toHaveBeenCalledWith(
        'notifications.ask-answered.body',
        { lang, args: { preview: 'Your saved answer' } },
      );
      expect(ctx.sendEach.mock.calls[0][0][0].data).toEqual({
        type: 'ask-answered',
        notificationId: 'n1',
        conversationId: 'c1',
        recipientUserId: 'u1',
      });
    },
  );

  it.each([null, 'n1', [], {}, { notificationId: 1 }, { notificationId: '' }])(
    'rejects malformed delivery payloads before any worker side effects (%j)',
    (payload) => {
      const schema = getSqsJobMetadata(SendNotificationJob).payloadSchema;
      expect(schema.safeParse(payload).success).toBe(false);
    },
  );

  it.each([null, { id: 'u1', deletionState: 'deletion_pending' }])(
    'suppresses active legacy event commands when the account is unavailable (%j)',
    async (user) => {
      const ctx = harness({
        id: 'legacy-event',
        type: NotificationType.UPCOMING_EVENT,
      });
      ctx.em.findOne.mockImplementation(async (entity) =>
        entity === Notification ? ctx.row : entity === User ? user : null,
      );
      await ctx.job.handle({
        notificationId: 'legacy-event',
        userId: 'u1',
        lang: 'en',
        titleKey: 'notifications.upcoming-event.title',
        bodyKey: 'notifications.upcoming-event.body',
        args: {},
        data: { type: NotificationType.UPCOMING_EVENT },
      });
      expect(ctx.sendEach).not.toHaveBeenCalled();
      expect(ctx.findByUser).not.toHaveBeenCalled();
    },
  );

  it('cancels stored event delivery when the account no longer exists', async () => {
    const ctx = harness({ type: NotificationType.UPCOMING_EVENT });
    ctx.em.findOne.mockResolvedValueOnce(ctx.row).mockResolvedValueOnce(null);
    await ctx.job.handle({ notificationId: 'n1' });
    expect(ctx.sendEach).not.toHaveBeenCalled();
    expect(ctx.em.nativeUpdate).toHaveBeenCalledWith(
      Notification,
      expect.objectContaining({ id: 'n1', pushLeaseToken: expect.any(String) }),
      expect.objectContaining({ status: 'cancelled' }),
    );
  });

  it('can deliver older stored event rows without snapshot metadata', async () => {
    const ctx = harness({
      type: NotificationType.UPCOMING_EVENT,
      data: undefined,
    });
    await ctx.job.handle({ notificationId: 'n1' });
    expect(ctx.translate).toHaveBeenCalledWith(
      'notifications.ask-answered.title',
      {
        lang: 'vi',
        args: {},
      },
    );
    expect(ctx.sendEach).toHaveBeenCalledWith([
      expect.objectContaining({
        data: {
          type: NotificationType.UPCOMING_EVENT,
          notificationId: 'n1',
          recipientUserId: 'u1',
        },
      }),
    ]);
  });

  it('acknowledges a legacy upsell after upgrade without requiring a stored row', async () => {
    const ctx = harness();
    ctx.getTier.mockResolvedValue('pro');
    await ctx.job.handle({
      notificationId: 'legacy-upsell',
      userId: 'u1',
      lang: 'en',
      titleKey: 'notifications.pro-upsell.title',
      bodyKey: 'notifications.pro-upsell.body',
      args: {},
      data: { type: NotificationType.PRO_UPSELL },
    });
    expect(ctx.sendEach).not.toHaveBeenCalled();
    expect(ctx.em.nativeUpdate).not.toHaveBeenCalled();
  });

  it.each(['missing-notification', 'n1'])(
    'ignores an orphaned or mismatched-owner legacy delivery (%s)',
    async (notificationId) => {
      const { job, sendEach, em } = harness();
      await job.handle({
        notificationId,
        userId: 'other-user',
        lang: 'en',
        titleKey: 'title',
        bodyKey: 'body',
        args: {},
      });
      expect(sendEach).not.toHaveBeenCalled();
      expect(em.nativeUpdate).not.toHaveBeenCalled();
    },
  );

  it.each([{ code: 'messaging/server-unavailable' }, undefined])(
    'keeps stored upcoming delivery retryable for a failed FCM response (%j)',
    async (error) => {
      const ctx = harness({ type: NotificationType.UPCOMING_EVENT });
      ctx.sendEach.mockResolvedValue({
        responses: [{ success: false, error }],
      });
      await expect(ctx.job.handle({ notificationId: 'n1' })).rejects.toThrow(
        'FCM notification delivery failed',
      );
      expect(ctx.row.pushDispatchedAt).toBeUndefined();
      expect(ctx.row.pushLeaseToken).toBeNull();
    },
  );

  it('accepts identifier-only commands and rejects accidental content in the new schema', () => {
    const schema = getSqsJobMetadata(SendNotificationJob).payloadSchema;
    expect(schema.safeParse({ notificationId: 'n1' })).toEqual({
      success: true,
      data: { notificationId: 'n1' },
    });
    expect(
      schema.safeParse({ notificationId: 'n1', question: 'private question' })
        .success,
    ).toBe(false);
  });

  it('resolves content from storage, follows current language and sends identifier-only FCM data', async () => {
    const { job, row, sendEach, translate, em } = harness();
    row.data.action.question = 'private question';
    row.data.secret = 'private narrative';
    row.data.recipientUserId = 'attacker';
    await job.handle({ notificationId: 'n1' });
    expect(translate).toHaveBeenCalledWith('notifications.ask-answered.title', {
      lang: 'vi',
      args: {},
    });
    expect(sendEach).toHaveBeenCalledWith([
      expect.objectContaining({
        data: {
          type: NotificationType.ASK_ANSWERED,
          notificationId: 'n1',
          conversationId: 'c1',
          recipientUserId: 'u1',
        },
      }),
    ]);
    expect(JSON.stringify(sendEach.mock.calls)).not.toContain('private');
    expect(em.nativeUpdate).toHaveBeenCalledWith(
      Notification,
      expect.objectContaining({ id: 'n1', pushLeaseToken: expect.any(String) }),
      expect.objectContaining({ pushDispatchedAt: expect.any(Date) }),
    );
  });

  it.each([NotificationType.ASK_ANSWERED, NotificationType.SYNASTRY_ANSWERED])(
    'delivers completion %s while ordinary account push is disabled',
    async (type) => {
      const { job, canReceivePush, sendEach } = harness({ type });
      canReceivePush.mockResolvedValue(false);
      await job.handle({ notificationId: 'n1' });
      expect(sendEach).toHaveBeenCalledTimes(1);
    },
  );

  it('applies ordinary opt-out before tip delivery', async () => {
    const { job, canReceivePush, sendEach } = harness({
      type: NotificationType.VEDIC_TIP,
    });
    canReceivePush.mockResolvedValue(false);
    await job.handle({ notificationId: 'n1' });
    expect(sendEach).not.toHaveBeenCalled();
  });

  it.each([true, false])(
    'suppresses a queued Free upsell after upgrade when push preference is %s',
    async (receivesPush) => {
      const { job, getTier, canReceivePush, sendEach, em } = harness({
        type: NotificationType.PRO_UPSELL,
      });
      getTier.mockResolvedValue('pro');
      canReceivePush.mockResolvedValue(receivesPush);
      await job.handle({ notificationId: 'n1' });
      expect(getTier).toHaveBeenCalledWith('u1');
      expect(sendEach).not.toHaveBeenCalled();
      expect(em.nativeUpdate).toHaveBeenCalledWith(
        Notification,
        expect.objectContaining({
          id: 'n1',
          pushLeaseToken: expect.any(String),
        }),
        expect.objectContaining({ status: 'cancelled' }),
      );
    },
  );

  it('still delivers the upsell to a Free account after a fresh canonical check', async () => {
    const { job, getTier, sendEach } = harness({
      type: NotificationType.PRO_UPSELL,
    });
    await job.handle({ notificationId: 'n1' });
    expect(getTier).toHaveBeenCalledWith('u1');
    expect(sendEach).toHaveBeenCalledTimes(1);
  });

  it.each([true, false])(
    'cancels a queued career update regardless of push preference (%s)',
    async (receivesPush) => {
      const { job, canReceivePush, sendEach, em, findByUser, translate } =
        harness({ type: NotificationType.CAREER_UPDATE });
      canReceivePush.mockResolvedValue(receivesPush);

      await job.handle({ notificationId: 'n1' });

      expect(sendEach).not.toHaveBeenCalled();
      expect(findByUser).not.toHaveBeenCalled();
      expect(translate).not.toHaveBeenCalled();
      expect(em.nativeUpdate).toHaveBeenCalledWith(
        Notification,
        expect.objectContaining({
          id: 'n1',
          pushLeaseToken: expect.any(String),
        }),
        expect.objectContaining({ status: 'cancelled' }),
      );
    },
  );

  it.each([undefined, { type: NotificationType.CAREER_UPDATE }])(
    'suppresses a legacy career update command (%j)',
    async (data) => {
      const { job, sendEach, findByUser, translate } = harness({
        id: 'legacy-career',
        type: NotificationType.CAREER_UPDATE,
      });

      await job.handle({
        notificationId: 'legacy-career',
        userId: 'u1',
        lang: 'en',
        titleKey: 'notifications.career-update.title',
        bodyKey: 'notifications.career-update.body',
        args: {},
        data,
      });

      expect(sendEach).not.toHaveBeenCalled();
      expect(findByUser).not.toHaveBeenCalled();
      expect(translate).not.toHaveBeenCalled();
    },
  );

  it.each([
    { status: 'cancelled' },
    { status: 'pending', dueAt: new Date('2099-01-01Z') },
    { pushDispatchedAt: new Date() },
    { data: { delivery: { expiresAt: '2020-01-01T00:00:00Z' } } },
  ])(
    'does not deliver cancelled, early, expired or already completed work (%j)',
    async (overrides) => {
      const { job, sendEach } = harness(overrides);
      await job.handle({ notificationId: 'n1' });
      expect(sendEach).not.toHaveBeenCalled();
    },
  );

  it.each([
    { timezone: 'UTC' },
    { chartId: 'old-chart' },
    { mode: 'vedic' },
    { language: 'en' },
  ])(
    'cancels a queued scheduled snapshot whose context became stale (%j)',
    async (changed) => {
      const context = {
        chartId: 'chart1',
        timezone: 'Asia/Ho_Chi_Minh',
        mode: 'western',
        language: 'vi',
        ...changed,
      };
      const { job, sendEach, em } = harness({
        type: NotificationType.UPCOMING_EVENT,
        data: { delivery: { context } },
      });
      await job.handle({ notificationId: 'n1' });
      expect(sendEach).not.toHaveBeenCalled();
      expect(em.nativeUpdate).toHaveBeenCalledWith(
        Notification,
        expect.objectContaining({
          id: 'n1',
          pushLeaseToken: expect.any(String),
        }),
        expect.objectContaining({ status: 'cancelled' }),
      );
    },
  );

  it('leaves delivery retryable when FCM fails transiently', async () => {
    const { job, sendEach, row } = harness();
    sendEach.mockRejectedValue(new Error('FCM timeout'));
    await expect(job.handle({ notificationId: 'n1' })).rejects.toThrow(
      'FCM timeout',
    );
    expect(row.pushDispatchedAt).toBeUndefined();
    expect(row.pushLeaseToken).toBeNull();
  });

  it('does not deliver a completion notification to an account pending deletion', async () => {
    const { job, user, sendEach } = harness();
    user.deletionState = 'deletion_pending';
    await job.handle({ notificationId: 'n1' });
    expect(sendEach).not.toHaveBeenCalled();
  });

  it('normalizes missing account presentation preferences to the planner defaults', async () => {
    const { job, user, sendEach } = harness({
      data: {
        delivery: {
          context: { timezone: 'UTC', mode: 'western', language: 'en' },
        },
      },
    });
    delete user.timezone;
    delete user.conversationMode;
    delete user.language;
    await job.handle({ notificationId: 'n1' });
    expect(sendEach).toHaveBeenCalledTimes(1);
  });
});
