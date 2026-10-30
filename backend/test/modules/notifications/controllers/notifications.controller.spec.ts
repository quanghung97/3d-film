// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { NotImplementedException } from '@nestjs/common';

import { NotificationsController } from '@/modules/notifications/controllers/notifications.controller';
import { DeviceTokenService } from '@/modules/notifications/services/device-token.service';
import { NotificationService } from '@/modules/notifications/services/notification.service';
import { NotificationPreferenceService } from '@/modules/notifications/services/notification-preference.service';

describe('NotificationsController', () => {
  let controller: NotificationsController;
  const deviceTokenService = { register: jest.fn(), unregister: jest.fn() };
  const notificationService = {
    getUnreadCount: jest.fn(),
    listFeed: jest.fn(),
    markRead: jest.fn(),
    getById: jest.fn(),
  };
  const notificationPreferenceService = {
    get: jest.fn(),
    update: jest.fn(),
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    const moduleRef = await Test.createTestingModule({
      controllers: [NotificationsController],
      providers: [
        { provide: DeviceTokenService, useValue: deviceTokenService },
        { provide: NotificationService, useValue: notificationService },
        {
          provide: NotificationPreferenceService,
          useValue: notificationPreferenceService,
        },
      ],
    }).compile();
    controller = moduleRef.get(NotificationsController);
  });

  describe('POST /notifications/device-tokens', () => {
    it('registers a device token', async () => {
      await controller.registerDeviceToken('user-1', {
        token: 'tok',
        platform: 'ios',
      });
      expect(deviceTokenService.register).toHaveBeenCalledWith(
        'user-1',
        'tok',
        'ios',
      );
    });
  });

  describe('DELETE /notifications/device-tokens', () => {
    it('unregisters a device token', async () => {
      await controller.unregisterDeviceToken('user-1', { token: 'tok' });
      expect(deviceTokenService.unregister).toHaveBeenCalledWith(
        'user-1',
        'tok',
      );
    });
  });

  describe('GET /notifications', () => {
    it('returns paginated notification feed', async () => {
      const expected = { data: [], meta: { total: 0 } };
      notificationService.listFeed.mockResolvedValue(expected);

      const result = await controller.listFeed(
        { userId: 'user-1', language: 'vi' },
        { page: 1, limit: 20 },
      );

      expect(notificationService.listFeed).toHaveBeenCalledWith(
        'user-1',
        { page: 1, limit: 20 },
        'vi',
      );
      expect(result).toBe(expected);
    });

    it.each(['en', 'es', 'fr', 'zh', 'ja', 'ko', 'vi'])(
      'keeps current profile %s ahead of the resolved request language',
      async (language) => {
        await controller.listFeed(
          { userId: 'user-1', language },
          { page: 1, limit: 20 },
          'de',
        );
        expect(notificationService.listFeed).toHaveBeenCalledWith(
          'user-1',
          { page: 1, limit: 20 },
          language,
        );
      },
    );

    it('uses resolved request language when the strategy has no valid stored language', async () => {
      await controller.listFeed(
        { userId: 'user-1' },
        { page: 1, limit: 20 },
        'vi',
      );
      expect(notificationService.listFeed).toHaveBeenCalledWith(
        'user-1',
        { page: 1, limit: 20 },
        'vi',
      );
    });

    it('passes no language when the token carries none, leaving the fallback to i18n', async () => {
      notificationService.listFeed.mockResolvedValue({ data: [], meta: {} });

      await controller.listFeed({ userId: 'user-1' }, { page: 1, limit: 20 });

      expect(notificationService.listFeed).toHaveBeenCalledWith(
        'user-1',
        { page: 1, limit: 20 },
        undefined,
      );
    });
  });

  describe('GET /notifications/preferences', () => {
    it('returns the account-level push preference', async () => {
      const expected = { push_notifications_enabled: false };
      notificationPreferenceService.get.mockResolvedValue(expected);

      await expect(controller.getPreferences('user-1')).resolves.toBe(expected);
      expect(notificationPreferenceService.get).toHaveBeenCalledWith('user-1');
    });
  });

  describe('PATCH /notifications/preferences', () => {
    it('updates the account-level push preference', async () => {
      const dto = { push_notifications_enabled: false };
      const expected = { push_notifications_enabled: false };
      notificationPreferenceService.update.mockResolvedValue(expected);

      await expect(controller.updatePreferences('user-1', dto)).resolves.toBe(
        expected,
      );
      expect(notificationPreferenceService.update).toHaveBeenCalledWith(
        'user-1',
        dto,
      );
    });
  });

  describe('GET /notifications/badge', () => {
    it('returns the current user unread notification count', async () => {
      const expected = { unread_count: 2 };
      notificationService.getUnreadCount.mockResolvedValue(expected);

      await expect(controller.badge('user-1')).resolves.toBe(expected);
      expect(notificationService.getUnreadCount).toHaveBeenCalledWith('user-1');
    });
  });

  it('fetches one notification for the authenticated owner without marking read', async () => {
    const expected = {
      id: 'n1',
      data: { action: { version: 1, type: 'letters' } },
    };
    notificationService.getById.mockResolvedValue(expected);
    await expect(
      controller.getById({ userId: 'user-1', language: 'vi' }, { id: 'n1' }),
    ).resolves.toBe(expected);
    expect(notificationService.getById).toHaveBeenCalledWith(
      'user-1',
      'n1',
      'vi',
    );
    expect(notificationService.markRead).not.toHaveBeenCalled();
  });

  it('uses resolved request language for a single notification without a profile language', async () => {
    await controller.getById({ userId: 'user-1' }, { id: 'n1' }, 'fr');
    expect(notificationService.getById).toHaveBeenCalledWith(
      'user-1',
      'n1',
      'fr',
    );
  });

  describe('PATCH /notifications/:id/read', () => {
    it('marks notification as read', async () => {
      await controller.markRead('user-1', 'n1');
      expect(notificationService.markRead).toHaveBeenCalledWith('user-1', 'n1');
    });
  });

  describe('POST /notifications/send (admin)', () => {
    it('throws NotImplementedException', async () => {
      await expect(controller.sendNotification()).rejects.toThrow(
        NotImplementedException,
      );
    });
  });
});
