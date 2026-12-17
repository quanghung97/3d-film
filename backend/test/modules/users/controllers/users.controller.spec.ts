// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';

import { UsersController } from '@/modules/users/controllers/users.controller';
import { UserMeController } from '@/modules/users/controllers/user-me.controller';
import { UsersService } from '@/modules/users/services/users.service';
import { AccountDeletionService } from '@/modules/account-deletion/services/account-deletion.service';

describe('UsersController', () => {
  let controller: UsersController;
  let userMeController: UserMeController;
  const usersService = {
    deleteAccount: jest.fn(),
    getMe: jest.fn(),
    updateTimezone: jest.fn(),
    updateInterpretationPreferences: jest.fn(),
  };
  const accountDeletion = { requestDeletion: jest.fn() };

  beforeEach(async () => {
    jest.clearAllMocks();
    const moduleRef = await Test.createTestingModule({
      controllers: [UsersController, UserMeController],
      providers: [
        { provide: UsersService, useValue: usersService },
        { provide: AccountDeletionService, useValue: accountDeletion },
      ],
    }).compile();
    controller = moduleRef.get(UsersController);
    userMeController = moduleRef.get(UserMeController);
  });

  describe('DELETE /users/me', () => {
    // Routes to the PERMANENT deletion lifecycle, not the legacy soft delete.
    // Detailed coverage (idempotency-key validation, response shape) lives in
    // users.controller.deletion.spec.ts.
    it('delegates to AccountDeletionService.requestDeletion', async () => {
      const expected = { status: 'account_deleted', deletionRequestId: 'r-1' };
      accountDeletion.requestDeletion.mockResolvedValue(expected);
      const key = 'k'.repeat(43);

      const result = await controller.deleteAccount('user-1', key);

      expect(accountDeletion.requestDeletion).toHaveBeenCalledWith(
        'user-1',
        key,
        expect.any(Date),
        false,
      );
      expect(usersService.deleteAccount).not.toHaveBeenCalled();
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

  describe('PATCH /user/me', () => {
    it('delegates the current user ID and timezone DTO without remapping the snapshot', async () => {
      const expected = { user_id: 'user-1', timezone: 'Asia/Ho_Chi_Minh' };
      const dto = { timezone: 'Asia/Ho_Chi_Minh' };
      usersService.updateTimezone.mockResolvedValue(expected);

      const result = await userMeController.updateTimezone('user-1', dto);

      expect(usersService.updateTimezone).toHaveBeenCalledWith('user-1', dto);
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
