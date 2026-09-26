// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';
import { UnauthorizedException } from '@nestjs/common';

import { User } from '@/modules/users/entities/user.entity';
import { NotificationPreferenceService } from '@/modules/notifications/services/notification-preference.service';

describe('NotificationPreferenceService', () => {
  let service: NotificationPreferenceService;
  let findOne: jest.Mock;
  let flush: jest.Mock;

  beforeEach(async () => {
    findOne = jest.fn();
    flush = jest.fn().mockResolvedValue(undefined);
    const moduleRef = await Test.createTestingModule({
      providers: [
        NotificationPreferenceService,
        { provide: EntityManager, useValue: { findOne, flush } },
      ],
    }).compile();
    service = moduleRef.get(NotificationPreferenceService);
  });

  it('returns the persisted account-level preference', async () => {
    findOne.mockResolvedValue({ pushNotificationsEnabled: false });

    await expect(service.get('user-1')).resolves.toEqual({
      push_notifications_enabled: false,
    });
    expect(findOne).toHaveBeenCalledWith(User, { id: 'user-1' });
  });

  it('updates the preference without deleting device tokens', async () => {
    const user = { pushNotificationsEnabled: true };
    findOne.mockResolvedValue(user);

    await expect(
      service.update('user-1', { push_notifications_enabled: false }),
    ).resolves.toEqual({ push_notifications_enabled: false });

    expect(user.pushNotificationsEnabled).toBe(false);
    expect(flush).toHaveBeenCalledTimes(1);
  });

  it('fails closed for delivery when the account no longer exists', async () => {
    findOne.mockResolvedValue(null);

    await expect(service.canReceivePush('user-1')).resolves.toBe(false);
    await expect(service.get('user-1')).rejects.toBeInstanceOf(
      UnauthorizedException,
    );
  });
});
