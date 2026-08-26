// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { AuthService } from '@/modules/auth/services/auth.service';
import { SocialVerifierService } from '@/modules/auth/services/social-verifier.service';
import { TokenService } from '@/common/security/services/token.service';
import { User } from '@/modules/users/entities/user.entity';
import { UserOAuthIdentity } from '@/modules/users/entities/user-oauth-identity.entity';
import { NotificationSetting } from '@/modules/users/entities/notification-setting.entity';
import { AppException } from '@/common/exceptions';
import { Language } from '@/common/enums';
import { SocialAuthDto } from '@/modules/auth/dto';
import { LinkProviderDto } from '@/modules/auth/dto';

/**
 * Build a fake EntityManager whose `transactional` runs the callback against a
 * transactional EM stub. `findOne` is the index lookup; `create`/`persist`
 * record inserts so the spec can assert the create-or-load branches.
 */
function buildEm(findOneImpl: (entity: unknown, where: unknown) => unknown) {
  const persisted: unknown[] = [];
  const created: { entity: unknown; data: Record<string, unknown> }[] = [];

  const txEm = {
    findOne: jest.fn((entity: unknown, where: unknown) =>
      Promise.resolve(findOneImpl(entity, where)),
    ),
    create: jest.fn((entity: unknown, data: Record<string, unknown>) => {
      const instance = {
        ...(entity === User ? { id: 'created-user-uuid' } : {}),
        ...(entity === UserOAuthIdentity
          ? { id: 'created-identity-uuid' }
          : {}),
        ...data,
      };
      created.push({ entity, data: instance });
      return instance;
    }),
    persist: jest.fn((e: unknown) => {
      if (Array.isArray(e)) persisted.push(...e);
      else persisted.push(e);
      return txEm;
    }),
    flush: jest.fn(() => Promise.resolve()),
  };

  const em = {
    transactional: jest.fn((cb: (tx: typeof txEm) => unknown) => cb(txEm)),
    findOne: jest.fn(),
    count: jest.fn(() => Promise.resolve(0)),
    nativeDelete: jest.fn(() => Promise.resolve(0)),
    flush: jest.fn(() => Promise.resolve()),
  };

  return { em, txEm, persisted, created };
}

const baseDto: SocialAuthDto = {
  provider: 'google',
  id_token: 'provider-jwt',
  language: Language.VI,
};

describe('AuthService.social', () => {
  let verifier: { verify: jest.Mock };
  let tokenService: {
    generateToken: jest.Mock;
    generateRefreshToken: jest.Mock;
    verifyRefreshToken: jest.Mock;
  };

  const buildService = async (em: unknown) => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        AuthService,
        { provide: SocialVerifierService, useValue: verifier },
        { provide: TokenService, useValue: tokenService },
        { provide: EntityManager, useValue: em },
        { provide: 'APP_CONFIG', useValue: { jwt: { expiresIn: 3600 } } },
      ],
    }).compile();
    return moduleRef.get(AuthService);
  };

  beforeEach(() => {
    verifier = {
      verify: jest.fn(() =>
        Promise.resolve({ providerUserId: 'g-123', email: 'A@Example.COM ' }),
      ),
    };
    tokenService = {
      generateToken: jest.fn(() => 'signed.jwt.token'),
      generateRefreshToken: jest.fn(() => 'signed.refresh.token'),
      verifyRefreshToken: jest.fn(),
    };
  });

  describe('social()', () => {
    it('creates a USER, its first identity row, + 2 NOTIFICATION_SETTING rows for a new user and returns is_new_user=true', async () => {
      const { em, txEm, created } = buildEm(() => null);
      const service = await buildService(em);

      const result = await service.social(baseDto);

      expect(em.transactional).toHaveBeenCalledTimes(1);
      expect(txEm.findOne).toHaveBeenNthCalledWith(
        1,
        UserOAuthIdentity,
        { provider: 'google', providerUserId: 'g-123' },
        { filters: { softDelete: false } },
      );
      const userCreate = created.find((c) => c.entity === User);
      expect(userCreate?.data).toMatchObject({
        email: 'a@example.com',
        language: 'vi',
      });
      const identityCreate = created.find(
        (c) => c.entity === UserOAuthIdentity,
      );
      expect(identityCreate?.data).toMatchObject({
        userId: 'created-user-uuid',
        provider: 'google',
        providerUserId: 'g-123',
      });
      const settings = created.filter((c) => c.entity === NotificationSetting);
      expect(settings).toHaveLength(2);
      const types = settings
        .map((s) => (s.data as { type: string }).type)
        .sort();
      expect(types).toEqual(['inspirational', 'practice_reminder']);

      expect(txEm.persist).toHaveBeenCalled();
      expect(tokenService.generateToken).toHaveBeenCalledWith(
        expect.objectContaining({ email: 'a@example.com' }),
      );
      expect(result.user.is_new_user).toBe(true);
      expect(result.user.language).toBe('vi');
      expect(result.access_token).toBe('signed.jwt.token');
      expect(result.token_type).toBe('Bearer');
      expect(result.expires_in).toBe(3600);

      expect(result.user.has_completed_onboarding).toBe(false);
    });

    it('creates a Facebook user + identity when the provider returns no email', async () => {
      verifier.verify = jest.fn(() =>
        Promise.resolve({ providerUserId: 'fb-123' }),
      );
      const { em } = buildEm(() => null);
      const service = await buildService(em);

      const result = await service.social({ ...baseDto, provider: 'facebook' });

      expect(result.user.is_new_user).toBe(true);
      expect(tokenService.generateToken).toHaveBeenCalledWith(
        expect.objectContaining({ email: null }),
      );
    });

    it('loads an existing user by provider subject and returns is_new_user=false', async () => {
      const identity = {
        userId: 'user-uuid',
        provider: 'google',
        providerUserId: 'g-123',
      };
      const user = {
        id: 'user-uuid',
        email: 'a@example.com',
        language: 'vi',
        deletedAt: undefined,
        onboardingCompleted: false,
      };
      const { em, created } = buildEm((entity, where) => {
        const w = where as { providerUserId?: string; id?: string };
        if (entity === UserOAuthIdentity && w.providerUserId === 'g-123')
          return identity;
        if (entity === User && w.id === 'user-uuid') return user;
        return null;
      });
      const service = await buildService(em);

      const result = await service.social(baseDto);

      expect(created.filter((c) => c.entity === User)).toHaveLength(0);
      expect(result.user.user_id).toBe('user-uuid');
      expect(result.user.is_new_user).toBe(false);
      expect(result.user.has_completed_onboarding).toBe(false);
    });

    it('updates an existing user timezone when the client sends a new one', async () => {
      const identity = {
        userId: 'user-uuid',
        provider: 'google',
        providerUserId: 'g-123',
      };
      const user = {
        id: 'user-uuid',
        email: 'a@example.com',
        language: 'vi',
        timezone: 'UTC',
        deletedAt: undefined,
      };
      const { em } = buildEm((entity, where) => {
        const w = where as { providerUserId?: string; id?: string };
        if (entity === UserOAuthIdentity && w.providerUserId === 'g-123')
          return identity;
        if (entity === User && w.id === 'user-uuid') return user;
        return null;
      });
      const service = await buildService(em);

      await service.social({ ...baseDto, timezone: 'Asia/Ho_Chi_Minh' });

      expect(user.timezone).toBe('Asia/Ho_Chi_Minh');
    });

    it('does not overwrite timezone when the client omits it', async () => {
      const identity = {
        userId: 'user-uuid',
        provider: 'google',
        providerUserId: 'g-123',
      };
      const user = {
        id: 'user-uuid',
        email: 'a@example.com',
        language: 'vi',
        timezone: 'Asia/Ho_Chi_Minh',
        deletedAt: undefined,
      };
      const { em } = buildEm((entity, where) => {
        const w = where as { providerUserId?: string; id?: string };
        if (entity === UserOAuthIdentity && w.providerUserId === 'g-123')
          return identity;
        if (entity === User && w.id === 'user-uuid') return user;
        return null;
      });
      const service = await buildService(em);

      await service.social(baseDto);

      expect(user.timezone).toBe('Asia/Ho_Chi_Minh');
    });

    it('returns has_completed_onboarding=true for a returning user with onboardingCompleted=true', async () => {
      const identity = {
        userId: 'user-uuid',
        provider: 'google',
        providerUserId: 'g-123',
      };
      const user = {
        id: 'user-uuid',
        email: 'a@example.com',
        language: 'vi',
        deletedAt: undefined,
        onboardingCompleted: true,
      };
      const { em } = buildEm((entity, where) => {
        const w = where as { providerUserId?: string; id?: string };
        if (entity === UserOAuthIdentity && w.providerUserId === 'g-123')
          return identity;
        if (entity === User && w.id === 'user-uuid') return user;
        return null;
      });
      const service = await buildService(em);

      const result = await service.social(baseDto);

      expect(result.user.is_new_user).toBe(false);
      expect(result.user.has_completed_onboarding).toBe(true);
    });

    it('backfills email when an existing provider identity later returns one', async () => {
      const identity = {
        userId: 'user-uuid',
        provider: 'facebook',
        providerUserId: 'fb-123',
      };
      const user = {
        id: 'user-uuid',
        email: null,
        language: 'vi',
        deletedAt: undefined,
      };
      verifier.verify = jest.fn(() =>
        Promise.resolve({ providerUserId: 'fb-123', email: 'FB@Example.COM' }),
      );
      const { em, txEm } = buildEm((entity, where) => {
        const w = where as {
          providerUserId?: string;
          id?: string;
          email?: string;
        };
        if (entity === UserOAuthIdentity && w.providerUserId === 'fb-123')
          return identity;
        if (entity === User && w.id === 'user-uuid') return user;
        if (entity === User && w.email === 'fb@example.com') return null;
        return null;
      });
      const service = await buildService(em);

      const result = await service.social({ ...baseDto, provider: 'facebook' });

      expect(user.email).toBe('fb@example.com');
      expect(txEm.flush).toHaveBeenCalled();
      expect(result.user.is_new_user).toBe(false);
    });

    it('clears deletedAt for a soft-deleted user within the 30-day window and returns the user', async () => {
      const deletedAt = new Date('2026-06-01T00:00:00Z');
      const identity = {
        userId: 'user-uuid',
        provider: 'google',
        providerUserId: 'g-123',
      };
      const user = {
        id: 'user-uuid',
        email: 'a@example.com',
        language: 'vi',
        deletedAt,
      };
      const { em, txEm } = buildEm((entity, where) => {
        const w = where as { providerUserId?: string; id?: string };
        if (entity === UserOAuthIdentity && w.providerUserId === 'g-123')
          return identity;
        if (entity === User && w.id === 'user-uuid') return user;
        return null;
      });
      const service = await buildService(em);

      const now = new Date('2026-06-16T00:00:00Z');
      const result = await service.social(baseDto, now);

      expect(user.deletedAt).toBeUndefined();
      expect(txEm.flush).toHaveBeenCalled();
      expect(result.user.is_new_user).toBe(false);
      expect(result.user.user_id).toBe('user-uuid');
    });

    it('throws AUTH-006 when a soft-deleted user is past the 30-day undelete window', async () => {
      // deletedAt ~166 days before `now` → well outside SOFT_DELETE_WINDOW_MS (30 days),
      // so the account is NOT undeleted and sign-in is refused.
      const deletedAt = new Date('2026-01-01T00:00:00Z');
      const identity = {
        userId: 'user-uuid',
        provider: 'google',
        providerUserId: 'g-123',
      };
      const user = {
        id: 'user-uuid',
        email: 'a@example.com',
        language: 'vi',
        deletedAt,
      };
      const { em } = buildEm((entity, where) => {
        const w = where as { providerUserId?: string; id?: string };
        if (entity === UserOAuthIdentity && w.providerUserId === 'g-123')
          return identity;
        if (entity === User && w.id === 'user-uuid') return user;
        return null;
      });
      const service = await buildService(em);

      const now = new Date('2026-06-16T00:00:00Z');

      await expect(service.social(baseDto, now)).rejects.toMatchObject({
        code: 'AUTH-006',
      });
      // The deletion must remain intact — not undeleted, not re-activated.
      expect(user.deletedAt).toBe(deletedAt);
    });

    it('throws AppException AUTH-005 (401) when the provider verifier rejects', async () => {
      verifier.verify = jest.fn(() =>
        Promise.reject(new AppException('AUTH-005', 401)),
      );
      const { em } = buildEm(() => null);
      const service = await buildService(em);

      await expect(service.social(baseDto)).rejects.toMatchObject({
        code: 'AUTH-005',
      });
      await expect(service.social(baseDto)).rejects.toBeInstanceOf(
        AppException,
      );
    });

    it('throws AppException AUTH-005 (401) when the provider returns no subject', async () => {
      verifier.verify = jest.fn(() =>
        Promise.resolve({ providerUserId: '  ', email: 'a@example.com' }),
      );
      const { em } = buildEm(() => null);
      const service = await buildService(em);

      await expect(service.social(baseDto)).rejects.toMatchObject({
        code: 'AUTH-005',
      });
    });

    it('throws AppException AUTH-002 (409) when the email is linked to a different provider identity', async () => {
      const conflicting = {
        id: 'other-uuid',
        email: 'a@example.com',
        language: 'vi',
        deletedAt: undefined,
      };
      const { em } = buildEm((entity, where) => {
        if (entity !== User) return null;
        const w = where as { providerUserId?: string; email?: string };
        if (w.email === 'a@example.com') return conflicting;
        return null;
      });
      const service = await buildService(em);

      await expect(service.social(baseDto)).rejects.toMatchObject({
        code: 'AUTH-002',
      });
    });

    it('throws AUTH-002 when email exists under another identity during email backfill', async () => {
      const identity = {
        userId: 'user-uuid',
        provider: 'facebook',
        providerUserId: 'fb-123',
      };
      const user = {
        id: 'user-uuid',
        email: null,
        language: 'vi',
        deletedAt: undefined,
      };
      const conflicting = {
        id: 'other-uuid',
        email: 'fb@example.com',
        language: 'vi',
        deletedAt: undefined,
      };
      verifier.verify = jest.fn(() =>
        Promise.resolve({ providerUserId: 'fb-123', email: 'FB@Example.COM' }),
      );
      const { em } = buildEm((entity, where) => {
        const w = where as {
          providerUserId?: string;
          id?: string;
          email?: string;
        };
        if (entity === UserOAuthIdentity && w.providerUserId === 'fb-123')
          return identity;
        if (entity === User && w.id === 'user-uuid') return user;
        if (entity === User && w.email === 'fb@example.com') return conflicting;
        return null;
      });
      const service = await buildService(em);

      await expect(
        service.social({ ...baseDto, provider: 'facebook' }),
      ).rejects.toMatchObject({ code: 'AUTH-002' });
    });

    it('social() persists timezone when provided', async () => {
      const { em, created } = buildEm(() => null);
      const service = await buildService(em);

      await service.social({ ...baseDto, timezone: 'Asia/Ho_Chi_Minh' });

      const userCreate = created.find((c) => c.entity === User);
      expect(userCreate?.data).toMatchObject({ timezone: 'Asia/Ho_Chi_Minh' });
    });

    it('social() defaults timezone to UTC when omitted', async () => {
      const { em, created } = buildEm(() => null);
      const service = await buildService(em);

      await service.social(baseDto);

      const userCreate = created.find((c) => c.entity === User);
      expect(userCreate?.data).toMatchObject({ timezone: 'UTC' });
    });

    it('REQ-JOUR-001 forgot-pin-reauth: a successful social re-auth clears an active journal PIN lock', async () => {
      const identity = {
        userId: 'user-uuid',
        provider: 'google',
        providerUserId: 'g-123',
      };
      const user = {
        id: 'user-uuid',
        email: 'a@example.com',
        language: 'vi',
        timezone: 'UTC',
        deletedAt: undefined,
        journalPinLockedUntil: new Date(Date.now() + 3 * 60 * 60 * 1000),
      };
      const { em, txEm } = buildEm((entity, where) => {
        const w = where as { providerUserId?: string; id?: string };
        if (entity === UserOAuthIdentity && w.providerUserId === 'g-123')
          return identity;
        if (entity === User && w.id === 'user-uuid') return user;
        return null;
      });
      const service = await buildService(em);

      await service.social(baseDto);

      expect(user.journalPinLockedUntil).toBeUndefined();
      expect(txEm.flush).toHaveBeenCalled();
    });
  });

  describe('refresh()', () => {
    it('exchanges a valid refresh token for new tokens', async () => {
      tokenService.verifyRefreshToken.mockReturnValue({ sub: 'user-uuid' });
      tokenService.generateToken.mockReturnValue('new.access.token');
      tokenService.generateRefreshToken.mockReturnValue('new.refresh.token');

      const { em } = buildEm(() => null);
      em.findOne.mockResolvedValue({
        id: 'user-uuid',
        email: 'a@example.com',
        language: 'vi',
        deletedAt: undefined,
      });
      const service = await buildService(em);

      const result = await service.refresh('old.refresh.token');

      expect(tokenService.verifyRefreshToken).toHaveBeenCalledWith(
        'old.refresh.token',
      );
      expect(tokenService.generateToken).toHaveBeenCalled();
      expect(tokenService.generateRefreshToken).toHaveBeenCalled();
      expect(result.access_token).toBe('new.access.token');
      expect(result.refresh_token).toBe('new.refresh.token');
      expect(result.user.is_new_user).toBe(false);
    });

    it('throws AUTH-006 when refresh token is invalid', async () => {
      tokenService.verifyRefreshToken.mockReturnValue(null);
      const { em } = buildEm(() => null);
      const service = await buildService(em);

      await expect(service.refresh('bad.token')).rejects.toMatchObject({
        code: 'AUTH-006',
      });
    });

    it('throws AUTH-006 when user not found or soft-deleted', async () => {
      tokenService.verifyRefreshToken.mockReturnValue({ sub: 'deleted-user' });
      const { em } = buildEm(() => null);
      em.findOne.mockResolvedValue(null);
      const service = await buildService(em);

      await expect(service.refresh('token')).rejects.toMatchObject({
        code: 'AUTH-006',
      });
    });

    it('throws AUTH-006 when user is soft-deleted', async () => {
      tokenService.verifyRefreshToken.mockReturnValue({ sub: 'deleted-user' });
      const { em } = buildEm(() => null);
      em.findOne.mockResolvedValue({
        id: 'deleted-user',
        email: 'a@example.com',
        deletedAt: new Date(),
      });
      const service = await buildService(em);

      await expect(service.refresh('token')).rejects.toMatchObject({
        code: 'AUTH-006',
      });
    });

    it('SEC Vuln1: a bare refresh() does NOT clear an active journal PIN lock', async () => {
      // refresh() only proves possession of a long-lived (30d) refresh token,
      // sent silently by the client — not a genuine re-authentication. If it
      // cleared the lock, a stolen refresh token could repeatedly reset the
      // 3-hour journal PIN lockout and brute-force the PIN. Only a fresh IdP
      // re-verification (social()) may clear it.
      tokenService.verifyRefreshToken.mockReturnValue({ sub: 'user-uuid' });
      const lockedUntil = new Date(Date.now() + 3 * 60 * 60 * 1000);
      const mockUser = {
        id: 'user-uuid',
        email: 'a@example.com',
        language: 'vi',
        deletedAt: undefined,
        journalPinLockedUntil: lockedUntil,
      };
      const { em } = buildEm(() => null);
      em.findOne.mockResolvedValue(mockUser);
      const service = await buildService(em);

      await service.refresh('old.refresh.token');

      expect(mockUser.journalPinLockedUntil).toBe(lockedUntil);
      expect(em.flush).not.toHaveBeenCalled();
    });
  });

  describe('link()', () => {
    const linkDto: LinkProviderDto = { provider: 'google', id_token: 'tok' };

    it('creates a UserOAuthIdentity row for a new provider and returns already_linked=false', async () => {
      verifier.verify = jest.fn(() =>
        Promise.resolve({ providerUserId: 'g-2', email: null }),
      );
      const { em, created } = buildEm((entity, where) => {
        if (entity === UserOAuthIdentity) return null;
        if (entity === User) {
          const w = where as { id?: string };
          if (w.id === 'user-1') return { id: 'user-1', email: null };
        }
        return null;
      });
      const service = await buildService(em);

      const result = await service.link('user-1', linkDto);

      expect(created.find((c) => c.entity === UserOAuthIdentity)).toBeDefined();
      expect(result.already_linked).toBe(false);
      expect(result.provider).toBe('google');
      expect(result.provider_user_id).toBe('g-2');
    });

    it('returns already_linked=true when the identity is already bound to this account', async () => {
      verifier.verify = jest.fn(() =>
        Promise.resolve({ providerUserId: 'g-2', email: null }),
      );
      const { em, created } = buildEm((entity, where) => {
        if (entity === UserOAuthIdentity) {
          return {
            userId: 'user-1',
            provider: 'google',
            providerUserId: 'g-2',
          };
        }
        if (entity === User) {
          const w = where as { id?: string };
          if (w.id === 'user-1') return { id: 'user-1', deletedAt: undefined };
        }
        return null;
      });
      const service = await buildService(em);

      const result = await service.link('user-1', linkDto);

      expect(
        created.filter((c) => c.entity === UserOAuthIdentity),
      ).toHaveLength(0);
      expect(result.already_linked).toBe(true);
    });

    it('throws AUTH-007 when the identity is owned by a different account', async () => {
      verifier.verify = jest.fn(() =>
        Promise.resolve({ providerUserId: 'g-2', email: null }),
      );
      const { em } = buildEm((entity, where) => {
        if (entity === UserOAuthIdentity) {
          return { userId: 'other', provider: 'google', providerUserId: 'g-2' };
        }
        if (entity === User) {
          const w = where as { id?: string };
          if (w.id === 'other') return { id: 'other' };
        }
        return null;
      });
      const service = await buildService(em);

      await expect(service.link('user-1', linkDto)).rejects.toMatchObject({
        code: 'AUTH-007',
      });
    });

    it('throws AUTH-006 when the already-linked identity belongs to a soft-deleted account', async () => {
      verifier.verify = jest.fn(() =>
        Promise.resolve({ providerUserId: 'g-2', email: null }),
      );
      const { em } = buildEm((entity, where) => {
        if (entity === UserOAuthIdentity) {
          return {
            userId: 'user-1',
            provider: 'google',
            providerUserId: 'g-2',
          };
        }
        if (entity === User) {
          const w = where as { id?: string };
          if (w.id === 'user-1') return { id: 'user-1', deletedAt: new Date() };
        }
        return null;
      });
      const service = await buildService(em);

      await expect(service.link('user-1', linkDto)).rejects.toMatchObject({
        code: 'AUTH-006',
      });
    });

    it('throws AUTH-006 when the current account is soft-deleted', async () => {
      verifier.verify = jest.fn(() =>
        Promise.resolve({ providerUserId: 'g-2', email: null }),
      );
      const { em } = buildEm((entity, where) => {
        if (entity === UserOAuthIdentity) return null;
        if (entity === User) {
          const w = where as { id?: string };
          if (w.id === 'user-1') return { id: 'user-1', deletedAt: new Date() };
        }
        return null;
      });
      const service = await buildService(em);

      await expect(service.link('user-1', linkDto)).rejects.toMatchObject({
        code: 'AUTH-006',
      });
    });

    it('throws AUTH-002 when the provider email is owned by a different account', async () => {
      verifier.verify = jest.fn(() =>
        Promise.resolve({ providerUserId: 'g-2', email: 'OTHER@Example.COM' }),
      );
      const { em } = buildEm((entity, where) => {
        if (entity === UserOAuthIdentity) return null;
        if (entity === User) {
          const w = where as { id?: string; email?: string };
          if (w.id === 'user-1') return { id: 'user-1', email: null };
          if (w.email === 'other@example.com') return { id: 'other' };
        }
        return null;
      });
      const service = await buildService(em);

      await expect(service.link('user-1', linkDto)).rejects.toMatchObject({
        code: 'AUTH-002',
      });
    });

    it('throws AUTH-005 when the verifier returns no provider subject', async () => {
      verifier.verify = jest.fn(() =>
        Promise.resolve({ providerUserId: '  ', email: null }),
      );
      const { em } = buildEm(() => null);
      const service = await buildService(em);

      await expect(service.link('user-1', linkDto)).rejects.toMatchObject({
        code: 'AUTH-005',
      });
    });
  });

  describe('unlink()', () => {
    it('hard-deletes the identity row when more than one sign-in method is linked', async () => {
      const { em } = buildEm(() => null);
      em.count.mockResolvedValue(2);
      const service = await buildService(em);

      const result = await service.unlink('user-1', 'google');

      expect(em.nativeDelete).toHaveBeenCalledWith(UserOAuthIdentity, {
        userId: 'user-1',
        provider: 'google',
      });
      expect(result.provider).toBe('google');
      expect(result.unlinked).toBe(true);
    });

    it('throws AUTH-008 when unlinking would remove the last sign-in method', async () => {
      const { em } = buildEm(() => null);
      em.count.mockResolvedValue(1); // only one linked identity
      const service = await buildService(em);

      await expect(service.unlink('user-1', 'google')).rejects.toMatchObject({
        code: 'AUTH-008',
      });
      expect(em.nativeDelete).not.toHaveBeenCalled();
    });
  });
});
