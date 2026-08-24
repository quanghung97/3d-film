// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';

import { AuthController } from '@/modules/auth/controllers/auth.controller';
import { AuthService } from '@/modules/auth/services/auth.service';
import { Language } from '@/common/enums';
import { SocialAuthDto } from '@/modules/auth/dto';

describe('AuthController', () => {
  let controller: AuthController;
  const authService = { social: jest.fn(), refresh: jest.fn() };

  beforeEach(async () => {
    jest.clearAllMocks();
    const moduleRef = await Test.createTestingModule({
      controllers: [AuthController],
      providers: [{ provide: AuthService, useValue: authService }],
    }).compile();
    controller = moduleRef.get(AuthController);
  });

  describe('POST /auth/social', () => {
    it('delegates to AuthService.social', async () => {
      const dto: SocialAuthDto = {
        provider: 'google',
        id_token: 'tok',
        language: Language.VI,
      };
      const expected = { access_token: 'jwt' };
      authService.social.mockResolvedValue(expected as never);

      const result = await controller.social(dto);

      expect(authService.social).toHaveBeenCalledWith(dto);
      expect(result).toBe(expected);
    });
  });

  describe('POST /auth/refresh', () => {
    it('delegates to AuthService.refresh with the refresh_token from body', async () => {
      const expected = { access_token: 'new-jwt' };
      authService.refresh.mockResolvedValue(expected as never);

      const result = await controller.refresh({
        refresh_token: 'old-refresh-token',
      });

      expect(authService.refresh).toHaveBeenCalledWith('old-refresh-token');
      expect(result).toBe(expected);
    });
  });
});
