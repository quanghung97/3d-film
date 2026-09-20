// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { NotImplementedException } from '@nestjs/common';

import { NotificationsController } from '@/modules/notifications/controllers/notifications.controller';
import { DeviceTokenService } from '@/modules/notifications/services/device-token.service';
import { NotificationService } from '@/modules/notifications/services/notification.service';

describe('NotificationsController', () => {
  let controller: NotificationsController;
  const deviceTokenService = { register: jest.fn(), unregister: jest.fn() };
  const notificationService = {
    getUnreadCount: jest.fn(),
    listFeed: jest.fn(),
    markRead: jest.fn(),
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    const moduleRef = await Test.createTestingModule({
      controllers: [NotificationsController],
      providers: [
        { provide: DeviceTokenService, useValue: deviceTokenService },
        { provide: NotificationService, useValue: notificationService },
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

  describe('GET /notifications/badge', () => {
    it('returns the current user unread notification count', async () => {
      const expected = { unread_count: 2 };
      notificationService.getUnreadCount.mockResolvedValue(expected);

      await expect(controller.badge('user-1')).resolves.toBe(expected);
      expect(notificationService.getUnreadCount).toHaveBeenCalledWith('user-1');
    });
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
