// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';

import { AuthController } from '@/modules/auth/controllers/auth.controller';
import { AuthService } from '@/modules/auth/services/auth.service';
import { Language } from '@/common/enums';
import {
  SocialAuthDto,
  LinkProviderDto,
  ProviderParamDto,
} from '@/modules/auth/dto';

describe('AuthController', () => {
  let controller: AuthController;
  const authService = {
    social: jest.fn(),
    refresh: jest.fn(),
    logout: jest.fn(),
    link: jest.fn(),
    unlink: jest.fn(),
  };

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

  describe('POST /auth/logout', () => {
    it('delegates to AuthService.logout with the calling session id (sid)', async () => {
      const result = await controller.logout({
        user: { userId: 'user-1', sid: 'session-1' },
      } as never);

      expect(authService.logout).toHaveBeenCalledWith('session-1');
      expect(result).toBeUndefined();
    });

    it('passes undefined when the access token carries no sid (legacy grace period)', async () => {
      await controller.logout({ user: { userId: 'user-1' } } as never);

      expect(authService.logout).toHaveBeenCalledWith(undefined);
    });
  });

  describe('POST /auth/link', () => {
    it('delegates to AuthService.link with the authenticated user id and dto', async () => {
      const dto: LinkProviderDto = { provider: 'google', id_token: 'tok' };
      const expected = {
        provider: 'google',
        provider_user_id: 'sub',
        already_linked: false,
      };
      authService.link.mockResolvedValue(expected as never);

      const result = await controller.link(
        { user: { userId: 'user-1' } } as never,
        dto,
      );

      expect(authService.link).toHaveBeenCalledWith('user-1', dto);
      expect(result).toBe(expected);
    });
  });

  describe('DELETE /auth/link/:provider', () => {
    it('delegates to AuthService.unlink with the authenticated user id and provider', async () => {
      const param: ProviderParamDto = { provider: 'google' };
      const expected = { provider: 'google', unlinked: true };
      authService.unlink.mockResolvedValue(expected as never);

      const result = await controller.unlink(
        { user: { userId: 'user-1' } } as never,
        param,
      );

      expect(authService.unlink).toHaveBeenCalledWith('user-1', 'google');
      expect(result).toBe(expected);
    });
  });
});
