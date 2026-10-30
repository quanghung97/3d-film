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
import { getLoggerToken } from 'nestjs-pino';

describe('NotificationService', () => {
  let service: NotificationService;
  let findOne: jest.Mock;
  let findAndCount: jest.Mock;
  let find: jest.Mock;
  let count: jest.Mock;
  // sendToUser writes inside em.transactional(cb => cb(tx)); create/persist/flush
  // live on that tx. After commit it publishes the identifier once to SQS.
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
    find = jest.fn().mockResolvedValue([]);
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
      find,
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

  describe('immediate notification persistence', () => {
    const payload = {
      userId: 'user-1',
      type: NotificationType.VEDIC_TIP,
      titleKey: 'notifications.vedic-tip.title',
      bodyKey: 'notifications.vedic-tip.body',
      args: { tip: 'Stored interpolation' },
      data: { action: { version: 1, type: 'home' } },
    };

    it('commits the snapshot without a retry deadline, then queues an identifier only', async () => {
      create.mockReturnValue({ id: 'notif-1', userId: 'user-1' });
      await service.sendToUser(payload);
      expect(create).toHaveBeenCalledWith(
        Notification,
        expect.objectContaining({
          userId: 'user-1',
          status: NotificationStatus.SENT,
          dueAt: expect.any(Date),
          nextDispatchAt: null,
          data: expect.objectContaining({
            titleKey: payload.titleKey,
            args: payload.args,
            action: payload.data.action,
          }),
        }),
        { partial: true },
      );
      expect(dispatch).toHaveBeenCalledWith(
        'notification',
        { notificationId: 'notif-1' },
        { lane: 'normal' },
      );
      expect(findOne).not.toHaveBeenCalled();
    });

    it('stores no-argument snapshots and protects their i18n keys from caller overrides', async () => {
      create.mockReturnValue({ id: 'notif-1' });
      await service.sendToUser({
        ...payload,
        args: undefined,
        data: { titleKey: 'invalid', secret: 'stored only' },
      });
      expect(create.mock.calls[0][1].data).toEqual({
        titleKey: payload.titleKey,
        bodyKey: payload.bodyKey,
        args: {},
        secret: 'stored only',
      });
      expect(dispatch.mock.calls[0][1]).toEqual({ notificationId: 'notif-1' });
    });

    it('logs dispatch rejection without failing the caller or scheduling another publish', async () => {
      create.mockReturnValue({ id: 'notif-1', userId: 'user-1' });
      dispatch.mockRejectedValue(new Error('SQS offline'));
      await expect(service.sendToUser(payload)).resolves.toBeUndefined();
      expect(dispatch).toHaveBeenCalledTimes(1);
      expect(create.mock.calls[0][1].status).toBe(NotificationStatus.SENT);
      expect(create.mock.calls[0][1].nextDispatchAt).toBeNull();
      expect(logger.error).toHaveBeenCalledWith(
        expect.objectContaining({
          notificationId: 'notif-1',
          userId: 'user-1',
          err: expect.any(Error),
        }),
        'Notification dispatch rejected',
      );
    });

    it('does not publish when the transaction rolls back', async () => {
      create.mockReturnValue({ id: 'notif-1' });
      flush.mockRejectedValue(new Error('DB error'));
      await expect(service.sendToUser(payload)).rejects.toThrow('DB error');
      expect(dispatch).not.toHaveBeenCalled();
    });

    it('does no work for an empty batch', async () => {
      await service.sendBatchToUsers([]);
      expect(transactional).not.toHaveBeenCalled();
      expect(dispatch).not.toHaveBeenCalled();
    });

    it('persists and publishes notifications for every recipient in a batch', async () => {
      create.mockImplementation((_entity, data) => ({
        id: `notif-${data.userId}`,
        ...data,
      }));
      await service.sendBatchToUsers([
        payload,
        { ...payload, userId: 'user-2' },
      ]);
      expect(create).toHaveBeenCalledTimes(2);
      expect(dispatch.mock.calls).toEqual([
        [
          'notification',
          { notificationId: 'notif-user-1' },
          { lane: 'normal' },
        ],
        [
          'notification',
          { notificationId: 'notif-user-2' },
          { lane: 'normal' },
        ],
      ]);
    });
  });

  describe('listFeed', () => {
    it('returns paginated sent notifications', async () => {
      const rows = [
        {
          id: 'n1',
          userId: 'u1',
          type: NotificationType.VEDIC_TIP,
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
          type: NotificationType.AHA_MOMENT_READY,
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
        {
          userId: 'u1',
          status: NotificationStatus.SENT,
        },
        {
          limit: 20,
          offset: undefined,
          orderBy: { sentAt: 'DESC NULLS LAST', createdAt: 'DESC', id: 'ASC' },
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
          type: NotificationType.VEDIC_TIP,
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
          type: NotificationType.VEDIC_TIP,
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
          type: NotificationType.VEDIC_TIP,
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
          type: NotificationType.VEDIC_TIP,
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
          type: NotificationType.VEDIC_TIP,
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
          type: NotificationType.VEDIC_TIP,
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
            type: NotificationType.AHA_MOMENT_READY,
            // Rows written by sendBatchToUsers persist the KEY, not the text —
            // this is exactly the shape that used to leak to the client.
            title: 'notifications.aha-moment-ready.title',
            body: 'notifications.aha-moment-ready.body',
            data: {
              titleKey: 'notifications.aha-moment-ready.title',
              bodyKey: 'notifications.aha-moment-ready.body',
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
          'notifications.aha-moment-ready.title',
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

  describe('current synastry status', () => {
    const T1 = '11111111-1111-4111-8111-111111111111';
    const T2 = '22222222-2222-4222-8222-222222222222';
    const row = (id: string, type: NotificationType, data: object) =>
      ({
        id,
        userId: 'u1',
        type,
        title: 't',
        body: 'b',
        data: { titleKey: 'tx', bodyKey: 'bx', ...data },
        readAt: null,
        sentAt: null,
        createdAt: new Date(),
      }) as Notification;

    it('batches one owner-scoped projected lookup and overrides stale status', async () => {
      findAndCount.mockResolvedValue([
        [
          row('n1', NotificationType.SYNASTRY_ANSWERED, {
            action: { version: 1, type: 'synastry_letters', turnId: T1 },
            status: 'pending',
            args: { narrative: 'secret' },
          }),
          row('n2', NotificationType.SYNASTRY_ANSWERED, {
            args: { turnId: T2 },
          }),
          row('n3', NotificationType.SYNASTRY_ANSWERED, {
            turnId: T1,
          }),
        ],
        3,
      ]);
      find.mockResolvedValue([
        { id: T1, status: 'answered_opened' },
        { id: T2, status: 'failed' },
      ]);

      const result = await service.listFeed('u1', { page: 1, limit: 20 });

      expect(find).toHaveBeenCalledTimes(1);
      expect(find).toHaveBeenCalledWith(
        expect.anything(),
        { id: { $in: [T1, T2] }, userId: 'u1' },
        { fields: ['id', 'status'] },
      );
      expect(result.data[0].data).toEqual({
        action: { version: 1, type: 'synastry_letters', turnId: T1 },
        status: 'answered_opened',
      });
      expect(result.data[1].data).toEqual({ turnId: T2, status: 'failed' });
      expect(result.data[2].data).toEqual({
        turnId: T1,
        status: 'answered_opened',
      });
      expect(JSON.stringify(result)).not.toContain('secret');
      expect(result.data[0].read_at).toBeNull();
    });

    it('omits stale status when the turn is missing, foreign, or malformed', async () => {
      findAndCount.mockResolvedValue([
        [
          row('n1', NotificationType.SYNASTRY_ANSWERED, {
            action: { turnId: T1 },
            status: 'answered_sealed',
          }),
          row('n2', NotificationType.SYNASTRY_ANSWERED, {
            action: { turnId: 'not-a-uuid' },
            status: 'answered_sealed',
          }),
        ],
        2,
      ]);
      find.mockResolvedValue([]);

      const result = await service.listFeed('u1', { page: 1, limit: 20 });

      expect(find.mock.calls[0][1]).toEqual({
        id: { $in: [T1] },
        userId: 'u1',
      });
      expect(result.data[0].data).toEqual({ action: { turnId: T1 } });
      expect(result.data[1].data).toEqual({ action: { turnId: 'not-a-uuid' } });
    });

    it('skips the lookup for non-answered notifications, including synastry-failed', async () => {
      findAndCount.mockResolvedValue([
        [
          row('n1', NotificationType.VEDIC_TIP, { status: 'keep' }),
          row('n2', NotificationType.SYNASTRY_FAILED, {
            args: { turnId: T1 },
          }),
        ],
        2,
      ]);

      const result = await service.listFeed('u1', { page: 1, limit: 20 });

      expect(find).not.toHaveBeenCalled();
      expect(result.data[0].data).toEqual({ status: 'keep' });
      expect(result.data[1].data).toEqual({ turnId: T1 });
    });

    it('getById applies the current status without changing readAt', async () => {
      findOne.mockResolvedValue(
        row('n1', NotificationType.SYNASTRY_ANSWERED, {
          action: { turnId: T1 },
        }),
      );
      find.mockResolvedValue([{ id: T1, status: 'failed' }]);

      const dto = await service.getById('u1', 'n1');

      expect(dto.data).toEqual({ action: { turnId: T1 }, status: 'failed' });
      expect(dto.read_at).toBeNull();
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
