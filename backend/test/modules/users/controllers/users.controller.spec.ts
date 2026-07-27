// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';

import { UsersController } from '@/modules/users/controllers/users.controller';
import { UsersService } from '@/modules/users/services/users.service';

describe('UsersController', () => {
  let controller: UsersController;
  const usersService = { onboarding: jest.fn(), deleteAccount: jest.fn() };

  beforeEach(async () => {
    jest.clearAllMocks();
    const moduleRef = await Test.createTestingModule({
      controllers: [UsersController],
      providers: [{ provide: UsersService, useValue: usersService }],
    }).compile();
    controller = moduleRef.get(UsersController);
  });

  describe('POST /users/onboarding', () => {
    it('delegates to UsersService.onboarding', async () => {
      const dto = { self_description: 'x'.repeat(60) };
      const expected = { status: 'onboarding_saved', profile_id: 'p-1' };
      usersService.onboarding.mockResolvedValue(expected);

      const result = await controller.onboarding('user-1', dto);

      expect(usersService.onboarding).toHaveBeenCalledWith('user-1', dto);
      expect(result).toBe(expected);
    });
  });

  describe('DELETE /users/me', () => {
    it('delegates to UsersService.deleteAccount', async () => {
      const expected = { status: 'account_deleted' };
      usersService.deleteAccount.mockResolvedValue(expected);

      const result = await controller.deleteAccount('user-1');

      expect(usersService.deleteAccount).toHaveBeenCalledWith('user-1');
      expect(result).toBe(expected);
    });
  });
});
