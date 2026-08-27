// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';
import { UniqueConstraintViolationException } from '@mikro-orm/core';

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

    it('#41: returns the winning row instead of leaking UniqueConstraintViolationException on a concurrent double-register', async () => {
      const winner = {
        id: 'uuid-3',
        userId: 'other-user',
        token: 'tok',
        platform: DevicePlatform.ANDROID,
      };
      // First findOne (the check) misses; flush hits the unique constraint the
      // other concurrent call already won; the re-fetch after catch finds it.
      findOne.mockResolvedValueOnce(null).mockResolvedValueOnce(winner);
      create.mockReturnValue({
        userId: 'u1',
        token: 'tok',
        platform: DevicePlatform.IOS,
      });
      persist.mockReturnValue(undefined);
      flush.mockRejectedValueOnce(
        new UniqueConstraintViolationException(new Error('duplicate')),
      );

      const result = await service.register('u1', 'tok', DevicePlatform.IOS);

      expect(findOne).toHaveBeenCalledTimes(2);
      expect(findOne).toHaveBeenNthCalledWith(2, DeviceToken, {
        token: 'tok',
      });
      expect(result).toBe(winner);
    });

    it('#41: rethrows UniqueConstraintViolationException when the winning row cannot be found', async () => {
      findOne.mockResolvedValueOnce(null).mockResolvedValueOnce(null);
      create.mockReturnValue({
        userId: 'u1',
        token: 'tok',
        platform: DevicePlatform.IOS,
      });
      persist.mockReturnValue(undefined);
      flush.mockRejectedValueOnce(
        new UniqueConstraintViolationException(new Error('duplicate')),
      );

      await expect(
        service.register('u1', 'tok', DevicePlatform.IOS),
      ).rejects.toBeInstanceOf(UniqueConstraintViolationException);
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
