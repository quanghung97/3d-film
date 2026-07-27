// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { DeviceTokenService } from '@/modules/notifications/services/device-token.service';
import { DeviceToken } from '@/modules/notifications/entities/device-token.entity';
import { DevicePlatform } from '@/modules/notifications/enums';

describe('DeviceTokenService', () => {
  let service: DeviceTokenService;
  let findOne: jest.Mock;
  let find: jest.Mock;
  let create: jest.Mock;
  let persist: jest.Mock;
  let flush: jest.Mock;
  let nativeDelete: jest.Mock;

  beforeEach(async () => {
    findOne = jest.fn();
    find = jest.fn();
    create = jest.fn();
    persist = jest.fn();
    flush = jest.fn();
    nativeDelete = jest.fn();

    const moduleRef = await Test.createTestingModule({
      providers: [
        DeviceTokenService,
        {
          provide: EntityManager,
          useValue: { findOne, find, create, persist, flush, nativeDelete },
        },
      ],
    }).compile();

    service = moduleRef.get(DeviceTokenService);
  });

  describe('register', () => {
    it('creates a new row when token is unknown', async () => {
      findOne.mockResolvedValue(null);
      const newToken = {
        id: 'uuid-1',
        userId: 'u1',
        token: 'tok',
        platform: DevicePlatform.IOS,
      };
      create.mockReturnValue(newToken);
      persist.mockReturnValue(undefined);
      flush.mockResolvedValue(undefined);

      const result = await service.register('u1', 'tok', DevicePlatform.IOS);

      expect(findOne).toHaveBeenCalledWith(DeviceToken, { token: 'tok' });
      expect(create).toHaveBeenCalledWith(
        DeviceToken,
        expect.objectContaining({
          userId: 'u1',
          token: 'tok',
          platform: DevicePlatform.IOS,
          lastUsedAt: expect.any(Date),
        }),
        { partial: true },
      );
      expect(persist).toHaveBeenCalledWith(newToken);
      expect(flush).toHaveBeenCalled();
      expect(result).toBe(newToken);
    });

    it('upserts when token exists (updates userId/platform/lastUsedAt, does NOT create)', async () => {
      const existing = {
        id: 'uuid-2',
        userId: 'old-user',
        token: 'tok',
        platform: DevicePlatform.ANDROID,
        lastUsedAt: new Date('2025-01-01'),
      };
      findOne.mockResolvedValue(existing);
      flush.mockResolvedValue(undefined);

      const result = await service.register(
        'new-user',
        'tok',
        DevicePlatform.IOS,
      );

      expect(findOne).toHaveBeenCalledWith(DeviceToken, { token: 'tok' });
      expect(create).not.toHaveBeenCalled();
      expect(existing.userId).toBe('new-user');
      expect(existing.platform).toBe(DevicePlatform.IOS);
      expect(existing.lastUsedAt).toBeInstanceOf(Date);
      expect(flush).toHaveBeenCalled();
      expect(result).toBe(existing);
    });
  });

  describe('unregister', () => {
    it('deletes by (userId, token)', async () => {
      nativeDelete.mockResolvedValue(1);

      await service.unregister('u1', 'tok');

      expect(nativeDelete).toHaveBeenCalledWith(DeviceToken, {
        userId: 'u1',
        token: 'tok',
      });
    });
  });

  describe('findByUser', () => {
    it('returns rows for the user', async () => {
      const rows = [{ id: 'dt-1' }, { id: 'dt-2' }];
      find.mockResolvedValue(rows);

      const result = await service.findByUser('u1');

      expect(find).toHaveBeenCalledWith(DeviceToken, { userId: 'u1' });
      expect(result).toBe(rows);
    });
  });

  describe('removeDeadTokens', () => {
    it('is a no-op for empty array', async () => {
      await service.removeDeadTokens([]);

      expect(nativeDelete).not.toHaveBeenCalled();
    });

    it('deletes tokens via $in', async () => {
      nativeDelete.mockResolvedValue(2);
      const tokens = ['tok-a', 'tok-b'];

      await service.removeDeadTokens(tokens);

      expect(nativeDelete).toHaveBeenCalledWith(DeviceToken, {
        token: { $in: tokens },
      });
    });
  });
});
