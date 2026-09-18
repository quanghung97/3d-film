// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';

import { UsersController } from '@/modules/users/controllers/users.controller';
import { UserMeController } from '@/modules/users/controllers/user-me.controller';
import { UsersService } from '@/modules/users/services/users.service';

describe('UsersController', () => {
  let controller: UsersController;
  let userMeController: UserMeController;
  const usersService = {
    deleteAccount: jest.fn(),
    getMe: jest.fn(),
    updateInterpretationPreferences: jest.fn(),
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    const moduleRef = await Test.createTestingModule({
      controllers: [UsersController, UserMeController],
      providers: [{ provide: UsersService, useValue: usersService }],
    }).compile();
    controller = moduleRef.get(UsersController);
    userMeController = moduleRef.get(UserMeController);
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

  describe('PATCH /users/me/interpretation-preferences', () => {
    it('delegates to UsersService.updateInterpretationPreferences with the current user ID and body', async () => {
      const expected = { user_id: 'user-1', reading_voice: 'warm_friend' };
      usersService.updateInterpretationPreferences.mockResolvedValue(expected);
      const dto = { reading_voice: 'warm_friend' };

      const result = await controller.updateInterpretationPreferences(
        'user-1',
        dto,
      );

      expect(usersService.updateInterpretationPreferences).toHaveBeenCalledWith(
        'user-1',
        dto,
      );
      expect(result).toBe(expected);
    });
  });

  describe('GET /user/me', () => {
    it('delegates to UsersService.getMe with the current user ID', async () => {
      const expected = {
        success: true,
        message: 'User profile retrieved',
        data: {
          user_id: 'user-1',
          email: 'user@example.com',
          name_source: 'onboarding',
          next_required_checkpoint: 'birthDate',
        },
      };
      usersService.getMe.mockResolvedValue(expected);

      const result = await userMeController.getMe('user-1');

      expect(usersService.getMe).toHaveBeenCalledWith('user-1');
      expect(result).toBe(expected);
    });
  });
});
