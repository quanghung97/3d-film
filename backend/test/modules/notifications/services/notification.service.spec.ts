// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';
import { NotFoundException } from '@nestjs/common';
import { I18nService } from 'nestjs-i18n';

import { NotificationService } from '@/modules/notifications/services/notification.service';
import { JobDispatcher } from '@common/sqs/services';
import { Notification } from '@/modules/notifications/entities/notification.entity';
import { NotificationStatus } from '@/modules/notifications/enums';
import { NotificationType } from '@common/enums';
import { User } from '@/modules/users/entities/user.entity';
import { getLoggerToken } from 'nestjs-pino';

describe('NotificationService', () => {
  let service: NotificationService;
  let findOne: jest.Mock;
  let findAndCount: jest.Mock;
  let count: jest.Mock;
  // sendToUser writes inside em.transactional(cb => cb(tx)); create/persist/flush
  // live on that tx. After commit it dispatches to SQS + nativeUpdates status.
  // listFeed/markRead use the ambient em directly.
  let create: jest.Mock;
  let persist: jest.Mock;
  let flush: jest.Mock;
  let transactional: jest.Mock;
  let dispatch: jest.Mock;
  // listFeed localizes the stored i18n keys at read time. The default echoes
  // the key back — nestjs-i18n's missing-translation behavior — so tests that
  // don't care about text exercise the fallback path.
  let translate: jest.Mock;
  let logger: { error: jest.Mock };

  beforeEach(async () => {
    findOne = jest.fn();
    findAndCount = jest.fn();
    count = jest.fn();
    create = jest.fn();
    persist = jest.fn();
    flush = jest.fn().mockResolvedValue(undefined);
    dispatch = jest.fn().mockResolvedValue(undefined);
    translate = jest.fn((key: string) => key);
    logger = { error: jest.fn() };

    // Run the transactional callback with a tx that exposes create/persist/flush.
    const tx = { create, persist, flush };
    transactional = jest.fn(async (cb: (tx: unknown) => Promise<unknown>) =>
      cb(tx),
    );

    // sendToUser forks the EM; the fork returns the same mock so the ambient
    // findOne/transactional/nativeUpdate calls still resolve against this stub.
    const emValue = {
      transactional,
      flush,
      findOne,
      findAndCount,
      count,
      fork: jest.fn(),
    };
    emValue.fork.mockReturnValue(emValue);

    const moduleRef = await Test.createTestingModule({
      providers: [
        NotificationService,
        {
          provide: EntityManager,
          useValue: emValue,
        },
        {
          provide: JobDispatcher,
          useValue: { dispatch },
        },
        {
          provide: I18nService,
          useValue: { translate },
        },
        { provide: getLoggerToken(NotificationService.name), useValue: logger },
      ],
    }).compile();

    service = moduleRef.get(NotificationService);
  });

  describe('sendToUser (fire-and-forget)', () => {
    const payload = {
      userId: 'user-1',
      type: NotificationType.PRACTICE_REMINDER,
      titleKey: 'notification.practice.title',
      bodyKey: 'notification.practice.body',
      args: { count: 3 },
      data: { deepLink: '/practice' },
    };

    it('works with no data and no args (nullish branches)', async () => {
      const fakeNotification = { id: 'notif-noargs' };
      create.mockReturnValue(fakeNotification);

      await service.sendToUser({
        userId: 'user-1',
        type: NotificationType.INSPIRATIONAL,
        titleKey: 'notification.test.title',
        bodyKey: 'notification.test.body',
      });

      const createdData = create.mock.calls[0][1].data;
      expect(createdData.titleKey).toBe('notification.test.title');
      expect(createdData.args).toEqual({});
      expect(createdData).not.toHaveProperty('deepLink');
    });

    it('persists SENT in a tx and dispatches the command (fire-and-forget)', async () => {
      const fakeNotification = { id: 'notif-1' };
      create.mockReturnValue(fakeNotification);
      findOne.mockResolvedValue({ id: 'user-1', language: 'vi' }); // User read for lang

      await service.sendToUser(payload);

      // SENT row created inside the transaction.
      expect(transactional).toHaveBeenCalledTimes(1);
      expect(create).toHaveBeenCalledWith(
        Notification,
        expect.objectContaining({
          userId: 'user-1',
          type: NotificationType.PRACTICE_REMINDER,
          title: payload.titleKey,
          body: payload.bodyKey,
          status: NotificationStatus.SENT,
          data: expect.objectContaining({
            titleKey: payload.titleKey,
            bodyKey: payload.bodyKey,
            args: payload.args,
          }),
        }),
        { partial: true },
      );
      expect(flush).toHaveBeenCalled();

      // Lang resolved from the User row, then the command (full data, not just the id)
      // is dispatched on the normal lane AFTER the tx commits.
      expect(findOne).toHaveBeenCalledWith(User, { id: 'user-1' });
      expect(dispatch).toHaveBeenCalledTimes(1);
      expect(dispatch).toHaveBeenCalledWith(
        'notification',
        expect.objectContaining({
          notificationId: 'notif-1',
          userId: 'user-1',
          lang: 'vi',
          titleKey: payload.titleKey,
          bodyKey: payload.bodyKey,
          args: payload.args,
        }),
        { lane: 'normal' },
      );
    });

    it('logs settled dispatch rejections with notification identifiers and continues', async () => {
      create
        .mockReturnValueOnce({ id: 'notif-1' })
        .mockReturnValueOnce({ id: 'notif-2' });
      dispatch.mockRejectedValueOnce(new Error('SQS unavailable'));

      await expect(
        service.sendBatchToUsers([
          {
            userId: 'user-1',
            type: NotificationType.INSPIRATIONAL,
            titleKey: 't1',
            bodyKey: 'b1',
          },
          {
            userId: 'user-2',
            type: NotificationType.INSPIRATIONAL,
            titleKey: 't2',
            bodyKey: 'b2',
          },
        ]),
      ).resolves.toBeUndefined();

      expect(logger.error).toHaveBeenCalledWith(
        expect.objectContaining({
          err: expect.any(Error),
          notificationId: 'notif-1',
          userId: 'user-1',
        }),
        'Notification dispatch rejected',
      );
      expect(dispatch).toHaveBeenCalledTimes(2);
    });

    it('dispatches after the notification is flushed (id available)', async () => {
      const callOrder: string[] = [];
      const fakeNotification = { id: 'notif-1' };
      create.mockReturnValue(fakeNotification);
      flush.mockImplementation(async () => {
        callOrder.push('flush');
      });
      dispatch.mockImplementation(async () => {
        callOrder.push('dispatch');
      });

      await service.sendToUser(payload);
      expect(callOrder).toEqual(['flush', 'dispatch']);
    });

    it('does not dispatch when the transaction flush fails', async () => {
      const fakeNotification = { id: 'notif-1' };
      create.mockReturnValue(fakeNotification);
      flush.mockRejectedValue(new Error('DB error'));

      await expect(service.sendToUser(payload)).rejects.toThrow('DB error');
      expect(dispatch).not.toHaveBeenCalled();
    });

    it('dispatches a push data bag the client can route on', async () => {
      create.mockReturnValue({ id: 'notif-1' });

      await service.sendToUser({
        userId: 'user-1',
        type: NotificationType.AHA_MOMENT_READY,
        titleKey: 'notifications.aha-moment-ready.title',
        bodyKey: 'notifications.aha-moment-ready.body',
      });

      expect(dispatch).toHaveBeenCalledWith(
        'notification',
        expect.objectContaining({
          data: {
            type: NotificationType.AHA_MOMENT_READY,
            notificationId: 'notif-1',
          },
        }),
        { lane: 'normal' },
      );
    });

    it('forwards a deep-link turnId from args into the push data', async () => {
      create.mockReturnValue({ id: 'notif-2' });

      await service.sendToUser({
        userId: 'user-1',
        type: NotificationType.SYNASTRY_ANSWERED,
        titleKey: 'notifications.synastry-answered.title',
        bodyKey: 'notifications.synastry-answered.body',
        args: { turnId: 'turn-9' },
      });

      expect(dispatch).toHaveBeenCalledWith(
        'notification',
        expect.objectContaining({
          data: {
            type: NotificationType.SYNASTRY_ANSWERED,
            notificationId: 'notif-2',
            turnId: 'turn-9',
          },
          args: { turnId: 'turn-9' },
        }),
        { lane: 'normal' },
      );
    });

    it('keeps non-identifier caller data out of the durable push payload', async () => {
      // The command lands verbatim in worker_failed_jobs.payload (unencrypted)
      // on terminal failure, so only recognized identifiers may travel.
      create.mockReturnValue({ id: 'notif-3' });

      await service.sendToUser({
        userId: 'user-1',
        type: NotificationType.INSPIRATIONAL,
        titleKey: 'notifications.inspirational.title',
        bodyKey: 'notifications.inspirational.body',
        data: { secretNarrative: 'AI-generated content' },
      });

      const { data } = dispatch.mock.calls[0][1];
      expect(data).not.toHaveProperty('secretNarrative');
      expect(Object.keys(data).sort()).toEqual(['notificationId', 'type']);
    });

    it('caller data cannot clobber the i18n snapshot keys', async () => {
      const fakeNotification = { id: 'notif-1' };
      create.mockReturnValue(fakeNotification);

      await service.sendToUser({
        ...payload,
        data: { titleKey: 'EVIL', foo: 'bar' },
      });

      const createdData = create.mock.calls[0][1].data;
      expect(createdData.titleKey).toBe(payload.titleKey);
      expect(createdData.titleKey).not.toBe('EVIL');
      expect(createdData.foo).toBe('bar');
    });
  });

  describe('listFeed', () => {
    it('returns paginated sent notifications', async () => {
      const rows = [
        {
          id: 'n1',
          userId: 'u1',
          type: NotificationType.PRACTICE_REMINDER,
          title: 'title',
          body: 'body',
          data: null,
          readAt: null,
          sentAt: new Date(),
          createdAt: new Date(),
        },
        {
          id: 'n2',
          userId: 'u1',
          type: NotificationType.INSPIRATIONAL,
          title: 'title2',
          body: 'body2',
          data: { deepLink: '/x' },
          readAt: null,
          sentAt: null,
          createdAt: new Date(),
        },
      ] as Notification[];
      findAndCount.mockResolvedValue([rows, 2]);

      const result = await service.listFeed('u1', { page: 1, limit: 20 });

      expect(findAndCount).toHaveBeenCalledWith(
        Notification,
        { userId: 'u1', status: NotificationStatus.SENT },
        {
          limit: 20,
          offset: undefined,
          orderBy: { createdAt: 'DESC', id: 'ASC' },
        },
      );
      expect(result.data).toHaveLength(2);
      expect(result.data[0].id).toBe('n1');
      expect(result.meta.total).toBe(2);
    });

    it('strips i18n snapshots and omits data when nothing remains', async () => {
      const rows = [
        {
          id: 'n1',
          userId: 'u1',
          type: NotificationType.PRACTICE_REMINDER,
          title: 'title',
          body: 'body',
          data: { titleKey: 'tx', bodyKey: 'bx', args: {} },
          readAt: null,
          sentAt: null,
          createdAt: new Date(),
        },
      ] as Notification[];
      findAndCount.mockResolvedValue([rows, 1]);

      const result = await service.listFeed('u1', { page: 1, limit: 20 });

      expect(result.data[0].data).toBeUndefined();
    });

    it('preserves caller extras in data', async () => {
      const rows = [
        {
          id: 'n1',
          userId: 'u1',
          type: NotificationType.PRACTICE_REMINDER,
          title: 'title',
          body: 'body',
          data: {
            titleKey: 'tx',
            bodyKey: 'bx',
            args: {},
            deepLink: '/practice',
          },
          readAt: null,
          sentAt: null,
          createdAt: new Date(),
        },
      ] as Notification[];
      findAndCount.mockResolvedValue([rows, 1]);

      const result = await service.listFeed('u1', { page: 1, limit: 20 });

      expect(result.data[0].data).toEqual({ deepLink: '/practice' });
    });

    it('forwards args.turnId as the deep-link id, without the rest of args', async () => {
      const rows = [
        {
          id: 'n1',
          userId: 'u1',
          type: NotificationType.PRACTICE_REMINDER,
          title: 'title',
          body: 'body',
          data: {
            titleKey: 'tx',
            bodyKey: 'bx',
            args: { turnId: 'turn-1', preview: 'some preview text' },
          },
          readAt: null,
          sentAt: null,
          createdAt: new Date(),
        },
      ] as Notification[];
      findAndCount.mockResolvedValue([rows, 1]);

      const result = await service.listFeed('u1', { page: 1, limit: 20 });

      expect(result.data[0].data).toEqual({ turnId: 'turn-1' });
    });

    it('an explicit data.turnId takes precedence over args.turnId', async () => {
      const rows = [
        {
          id: 'n1',
          userId: 'u1',
          type: NotificationType.PRACTICE_REMINDER,
          title: 'title',
          body: 'body',
          data: {
            titleKey: 'tx',
            bodyKey: 'bx',
            args: { turnId: 'turn-from-args' },
            turnId: 'turn-from-data',
          },
          readAt: null,
          sentAt: null,
          createdAt: new Date(),
        },
      ] as Notification[];
      findAndCount.mockResolvedValue([rows, 1]);

      const result = await service.listFeed('u1', { page: 1, limit: 20 });

      expect(result.data[0].data).toEqual({ turnId: 'turn-from-data' });
    });

    it('does not forward a non-string or empty-string args.turnId', async () => {
      const rows = [
        {
          id: 'n1',
          userId: 'u1',
          type: NotificationType.PRACTICE_REMINDER,
          title: 'title',
          body: 'body',
          data: { titleKey: 'tx', bodyKey: 'bx', args: { turnId: 123 } },
          readAt: null,
          sentAt: null,
          createdAt: new Date(),
        },
        {
          id: 'n2',
          userId: 'u1',
          type: NotificationType.PRACTICE_REMINDER,
          title: 'title',
          body: 'body',
          data: { titleKey: 'tx', bodyKey: 'bx', args: { turnId: '' } },
          readAt: null,
          sentAt: null,
          createdAt: new Date(),
        },
      ] as Notification[];
      findAndCount.mockResolvedValue([rows, 2]);

      const result = await service.listFeed('u1', { page: 1, limit: 20 });

      expect(result.data[0].data).toBeUndefined();
      expect(result.data[1].data).toBeUndefined();
    });

    describe('read-time localization', () => {
      const keyedRow = (overrides = {}) =>
        [
          {
            id: 'n1',
            userId: 'u1',
            type: NotificationType.INSPIRATIONAL,
            // Rows written by sendBatchToUsers persist the KEY, not the text —
            // this is exactly the shape that used to leak to the client.
            title: 'notifications.inspirational.title',
            body: 'notifications.inspirational.body',
            data: {
              titleKey: 'notifications.inspirational.title',
              bodyKey: 'notifications.inspirational.body',
              args: {},
            },
            readAt: null,
            sentAt: null,
            createdAt: new Date(),
            ...overrides,
          },
        ] as Notification[];

      it('renders the stored i18n keys as localized text', async () => {
        findAndCount.mockResolvedValue([keyedRow(), 1]);
        translate.mockImplementation((key: string) =>
          key.endsWith('.title') ? 'Cảm hứng mỗi ngày' : 'Hãy suy ngẫm.',
        );

        const result = await service.listFeed(
          'u1',
          { page: 1, limit: 20 },
          'vi',
        );

        expect(result.data[0].title).toBe('Cảm hứng mỗi ngày');
        expect(result.data[0].body).toBe('Hãy suy ngẫm.');
      });

      it("translates into the READER's language, not the sender's", async () => {
        findAndCount.mockResolvedValue([keyedRow(), 1]);

        await service.listFeed('u1', { page: 1, limit: 20 }, 'vi');

        expect(translate).toHaveBeenCalledWith(
          'notifications.inspirational.title',
          expect.objectContaining({ lang: 'vi' }),
        );
      });

      it('passes the stored args through for interpolation', async () => {
        findAndCount.mockResolvedValue([
          keyedRow({
            data: {
              titleKey: 'notifications.ask-failed.title',
              bodyKey: 'notifications.ask-failed.body',
              args: { preview: 'my question' },
            },
          }),
          1,
        ]);

        await service.listFeed('u1', { page: 1, limit: 20 }, 'en');

        expect(translate).toHaveBeenCalledWith(
          'notifications.ask-failed.body',
          expect.objectContaining({ args: { preview: 'my question' } }),
        );
      });

      it('falls back to the stored text when the row carries no keys', async () => {
        // Legacy rows, and every row the e2e suite seeds, have no `data` at all.
        findAndCount.mockResolvedValue([
          keyedRow({ title: 'Real title', body: 'Real body', data: null }),
          1,
        ]);

        const result = await service.listFeed(
          'u1',
          { page: 1, limit: 20 },
          'en',
        );

        expect(result.data[0].title).toBe('Real title');
        expect(result.data[0].body).toBe('Real body');
        expect(translate).not.toHaveBeenCalled();
      });

      it('falls back rather than shipping the key when a translation is missing', async () => {
        // nestjs-i18n signals a missing key by echoing it back; returning that
        // verbatim is the original bug.
        findAndCount.mockResolvedValue([
          keyedRow({ title: 'stored fallback', body: 'stored body' }),
          1,
        ]);
        translate.mockImplementation((key: string) => key);

        const result = await service.listFeed(
          'u1',
          { page: 1, limit: 20 },
          'en',
        );

        expect(result.data[0].title).toBe('stored fallback');
        expect(result.data[0].body).toBe('stored body');
      });
    });
  });

  describe('getUnreadCount', () => {
    it('counts only sent, unread notifications for the current user', async () => {
      count.mockResolvedValue(2);

      await expect(service.getUnreadCount('u1')).resolves.toEqual({
        unread_count: 2,
      });
      expect(count).toHaveBeenCalledWith(Notification, {
        userId: 'u1',
        status: NotificationStatus.SENT,
        readAt: null,
      });
    });
  });

  describe('markRead', () => {
    it('marks a notification as read', async () => {
      const n = { id: 'n1', readAt: null } as Notification;
      findOne.mockResolvedValue(n);

      await service.markRead('u1', 'n1');

      expect(n.readAt).toBeInstanceOf(Date);
      expect(flush).toHaveBeenCalled();
    });

    it('throws NotFoundException when notification not found', async () => {
      findOne.mockResolvedValue(null);

      await expect(service.markRead('u1', 'n1')).rejects.toThrow(
        NotFoundException,
      );
      expect(flush).not.toHaveBeenCalled();
    });
  });
});
