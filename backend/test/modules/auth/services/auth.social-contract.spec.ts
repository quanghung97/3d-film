// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { AuthService } from '@/modules/auth/services/auth.service';
import { SocialVerifierService } from '@/modules/auth/services/social-verifier.service';
import { SessionService } from '@/modules/auth/services/session.service';
import { TokenService } from '@/common/security/services/token.service';
import { User } from '@/modules/users/entities/user.entity';
import { UserOAuthIdentity } from '@/modules/users/entities/user-oauth-identity.entity';
import { UsersService } from '@/modules/users/services/users.service';
import { Language } from '@/common/enums';
import { SocialAuthDto } from '@/modules/auth/dto';

/**
 * Regression guard for the POST /auth/social contract (docs/design/api/auth.md).
 *
 * Mobile onboarding routing depends ENTIRELY on `user.is_new_user`:
 *   - true  → first social register → route to onboarding (MH02)
 *   - false → returning sign-in     → skip onboarding → Home
 *
 * If a future change silently drops or mis-sets this field, mobile routing
 * breaks with no other signal. These cases lock the field to the contract.
 * The social verifier is mocked — no real OAuth provider is contacted.
 */

/**
 * Minimal EntityManager stub. `findOne` decides the create-or-load branch:
 * returning null → new user path; returning a row → returning-user path.
 */
function buildEm(existingUser: Partial<User> | null) {
  const identity = existingUser
    ? { userId: existingUser.id, provider: 'google', providerUserId: 'g-123' }
    : null;
  const txEm = {
    findOne: jest.fn((entity: unknown, where: unknown) => {
      const w = where as {
        providerUserId?: string;
        id?: string;
        email?: string;
      };
      if (entity === UserOAuthIdentity && w.providerUserId) {
        return Promise.resolve(identity);
      }
      if (entity === User && w.id) {
        return Promise.resolve(w.id === existingUser?.id ? existingUser : null);
      }
      if (entity === User && w.email) {
        // No conflicting email on the returning/register path in this contract spec.
        return Promise.resolve(null);
      }
      return Promise.resolve(null);
    }),
    create: jest.fn((_entity: unknown, data: Record<string, unknown>) => ({
      id: 'created-user-uuid',
      ...data,
    })),
    persist: jest.fn(() => txEm),
    flush: jest.fn(() => Promise.resolve()),
  };
  return {
    transactional: jest.fn((cb: (tx: typeof txEm) => unknown) => cb(txEm)),
    // Outer-EM lookup for has_completed_onboarding; no USER_PROFILE here.
    count: jest.fn(() => Promise.resolve(0)),
  };
}

const baseDto: SocialAuthDto = {
  provider: 'google',
  id_token: 'provider-jwt',
  language: Language.VI,
};

describe('POST /auth/social contract — user.is_new_user', () => {
  const verifier = {
    verify: jest.fn(() =>
      Promise.resolve({ providerUserId: 'g-123', email: 'a@example.com' }),
    ),
  };
  const tokenService = {
    generateToken: jest.fn(() => 'signed.jwt.token'),
    generateRefreshToken: jest.fn(() => 'signed.refresh.token'),
  };
  const users = {
    getCanonicalSnapshot: jest.fn((userId: string) =>
      Promise.resolve({
        user_id: userId,
        has_completed_onboarding: false,
        language: 'vi',
      }),
    ),
  };
  const sessions = {
    replaceForLogin: jest.fn(() => Promise.resolve({ id: 'session-uuid' })),
    issue: jest.fn(() =>
      Promise.resolve({
        id: 'session-uuid',
        familyId: 'family-uuid',
        expiresAt: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000),
        revokedAt: null,
      }),
    ),
  };

  const buildService = async (em: unknown) => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        AuthService,
        { provide: SocialVerifierService, useValue: verifier },
        { provide: TokenService, useValue: tokenService },
        { provide: SessionService, useValue: sessions },
        { provide: EntityManager, useValue: em },
        { provide: UsersService, useValue: users },
        { provide: 'APP_CONFIG', useValue: { jwt: { expiresIn: 3600 } } },
      ],
    }).compile();
    return moduleRef.get(AuthService);
  };

  beforeEach(() => {
    verifier.verify.mockResolvedValue({
      providerUserId: 'g-123',
      email: 'a@example.com',
    });
  });

  it('returns is_new_user=true for first social register', async () => {
    const service = await buildService(buildEm(null));

    const result = await service.social(baseDto);

    expect(result.user).toHaveProperty('is_new_user', true);
  });

  it('returns is_new_user=true when Facebook returns no email', async () => {
    verifier.verify.mockResolvedValueOnce({ providerUserId: 'fb-123' });
    const service = await buildService(buildEm(null));

    const result = await service.social({ ...baseDto, provider: 'facebook' });

    expect(result).toMatchObject({
      access_token: 'signed.jwt.token',
      token_type: 'Bearer',
      expires_in: 3600,
      user: {
        is_new_user: true,
        has_completed_onboarding: false,
        language: 'vi',
      },
    });
  });

  it('returns is_new_user=false for returning sign-in', async () => {
    const existing: Partial<User> = {
      id: 'user-uuid',
      email: 'a@example.com',
      language: 'vi',
      deletedAt: undefined,
    };
    const service = await buildService(buildEm(existing));

    const result = await service.social(baseDto);

    expect(result.user).toHaveProperty('is_new_user', false);
  });
  it.each(['en', 'es', 'fr', 'zh', 'ja', 'ko', 'vi'])(
    'persists %s on returning social login in the existing transaction',
    async (language) => {
      const existing = {
        id: 'user-uuid',
        email: 'a@example.com',
        language: 'de',
        timezone: 'Asia/Tokyo',
        name: 'Existing',
        deletionState: 'active',
      };
      const em = buildEm(existing);
      const service = await buildService(em);
      await service.social({ ...baseDto, language });
      expect(existing.language).toBe(language);
      expect(existing.timezone).toBe('Asia/Tokyo');
      expect(existing.name).toBe('Existing');
      expect(em.transactional).toHaveBeenCalledTimes(1);
    },
  );
});
