// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { AuthService } from '@/modules/auth/services/auth.service';
import { SocialVerifierService } from '@/modules/auth/services/social-verifier.service';
import { SessionService } from '@/modules/auth/services/session.service';
import { TokenService } from '@/common/security/services/token.service';
import { ENTITLEMENT_READER } from '@common/security/entitlement-reader';
import { User } from '@/modules/users/entities/user.entity';
import { UserOnboarding } from '@/modules/onboarding/entities/user-onboarding.entity';
import { UserOAuthIdentity } from '@/modules/users/entities/user-oauth-identity.entity';
import { NotificationSetting } from '@/modules/users/entities/notification-setting.entity';
import { AppException } from '@/common/exceptions';
import { Language } from '@/common/enums';
import { SocialAuthDto } from '@/modules/auth/dto';
import { LinkProviderDto } from '@/modules/auth/dto';
import { UsersService } from '@/modules/users/services/users.service';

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
    // HIGH-02: unlink() now runs its count-check + delete inside
    // em.transactional with a pg_advisory_xact_lock — the tx stub needs
    // count/nativeDelete plus a connection for the lock statement.
    count: jest.fn(() => Promise.resolve(0)),
    nativeDelete: jest.fn(() => Promise.resolve(0)),
    getConnection: () => ({
      execute: jest.fn().mockResolvedValue(undefined),
    }),
    getTransactionContext: jest.fn(),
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

function canonicalSnapshot(
  userId: string,
  overrides: Record<string, unknown> = {},
) {
  return {
    user_id: userId,
    is_new_user: false,
    has_completed_onboarding: false,
    language: 'vi',
    timezone: 'Asia/Ho_Chi_Minh',
    email: 'a@example.com',
    name: null,
    name_source: null,
    avatar_url: null,
    mode: 'western',
    access_mode: null,
    gender: null,
    birth_date: null,
    birth_city: null,
    birth_timezone: null,
    birth_latitude: null,
    birth_longitude: null,
    birth_time_knowledge: null,
    birth_hour: null,
    birth_minute: null,
    interests: [],
    reading_voice: 'beginner_friendly',
    reading_length: 'brief',
    consent_accepted: false,
    profile_submitted_at: null,
    last_submitted_checkpoint: null,
    next_required_checkpoint: 'profile',
    is_pro: false,
    has_journal_pin: false,
    ...overrides,
  };
}

describe('AuthService.social', () => {
  let verifier: { verify: jest.Mock };
  let tokenService: {
    generateToken: jest.Mock;
    generateRefreshToken: jest.Mock;
    verifyRefreshToken: jest.Mock;
  };
  let users: { getCanonicalSnapshot: jest.Mock };
  let sessions: {
    issue: jest.Mock;
    rotate: jest.Mock;
    findByRefreshToken: jest.Mock;
    findById: jest.Mock;
    revoke: jest.Mock;
    revokeFamily: jest.Mock;
    revokeAllForUser: jest.Mock;
    replaceForLogin: jest.Mock;
    findLegacyConsumption: jest.Mock;
    recordLegacyConsumption: jest.Mock;
  };

  const buildService = async (
    em: unknown,
    entitlementReader?: unknown,
    configOverrides: Record<string, unknown> = {},
  ) => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        AuthService,
        { provide: SocialVerifierService, useValue: verifier },
        { provide: TokenService, useValue: tokenService },
        { provide: SessionService, useValue: sessions },
        { provide: EntityManager, useValue: em },
        {
          provide: 'APP_CONFIG',
          useValue: {
            jwt: { expiresIn: 3600 },
            auth: { legacyBridgeUntil: undefined },
            ...configOverrides,
          },
        },
        { provide: UsersService, useValue: users },
        // REQ-AUTH-02: ENTITLEMENT_READER is @Optional() on AuthService — most
        // tests omit it (undefined injected) to prove the 'free' fallback;
        // pass entitlementReader explicitly to test a resolved tier.
        ...(entitlementReader
          ? [{ provide: ENTITLEMENT_READER, useValue: entitlementReader }]
          : []),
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
    users = {
      getCanonicalSnapshot: jest.fn((userId: string) =>
        Promise.resolve(canonicalSnapshot(userId)),
      ),
    };
    sessions = {
      issue: jest.fn((userId: string) =>
        Promise.resolve({
          id: 'session-uuid',
          familyId: 'family-uuid',
          userId,
          expiresAt: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000),
          revokedAt: null,
        }),
      ),
      rotate: jest.fn(
        (current: { familyId: string; id: string; userId: string }) =>
          Promise.resolve({
            id: 'session-rotated',
            familyId: current.familyId,
            userId: current.userId,
            rotatedFrom: current.id,
            expiresAt: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000),
            revokedAt: null,
          }),
      ),
      findByRefreshToken: jest.fn(() => Promise.resolve(null)),
      findById: jest.fn(() => Promise.resolve(null)),
      revoke: jest.fn(() => Promise.resolve()),
      revokeFamily: jest.fn(() => Promise.resolve()),
      revokeAllForUser: jest.fn(() => Promise.resolve(0)),
      replaceForLogin: jest.fn((userId: string) =>
        Promise.resolve({
          id: 'new-login-session',
          userId,
          familyId: 'new-family',
          revokedAt: null,
        }),
      ),
      findLegacyConsumption: jest.fn(() => Promise.resolve(null)),
      recordLegacyConsumption: jest.fn(() => Promise.resolve()),
    };
  });

  describe('social()', () => {
    it('creates a USER and its first identity and returns is_new_user=true', async () => {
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
      expect(settings).toHaveLength(0);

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
      // REQ-AUTH-02: a not-yet-onboarded new user has no access_mode yet
      // (MED-2 — set only by onboarding consent).
      expect(result.user.access_mode).toBeNull();
      // No ENTITLEMENT_READER provided in this test's module → @Optional()
      // fallback to the 'free' tier.
      expect(result.entitlement.plan).toBe('free');
    });

    it('replaces other account sessions on social login, passing an optional installationId to the session issuer', async () => {
      const { em } = buildEm(() => null);
      const service = await buildService(em);

      await service.social({ ...baseDto, installationId: 'install-1' });

      expect(sessions.replaceForLogin).toHaveBeenCalledWith(
        'created-user-uuid',
        'signed.refresh.token',
        expect.any(Date),
        'install-1',
      );
      expect(tokenService.generateToken).toHaveBeenCalledWith(
        expect.objectContaining({ sid: 'new-login-session' }),
      );
      expect(sessions.issue).not.toHaveBeenCalled();

      await service.social(baseDto);
      expect(sessions.replaceForLogin).toHaveBeenLastCalledWith(
        'created-user-uuid',
        'signed.refresh.token',
        expect.any(Date),
        undefined,
      );
    });

    it('records social_default provenance when a provider creates the display name', async () => {
      verifier.verify = jest.fn(() =>
        Promise.resolve({
          providerUserId: 'g-123',
          email: 'A@Example.COM ',
          displayName: 'Provider Alice',
        }),
      );
      const { em, created } = buildEm(() => null);
      const service = await buildService(em);

      await service.social(baseDto);

      expect(
        created.find((entry) => entry.entity === User)?.data,
      ).toMatchObject({
        name: 'Provider Alice',
        nameSource: 'social_default',
      });
    });

    it('REQ-AUTH-02: returns the full entitlement snapshot + access_mode for a returning user', async () => {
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
        accessMode: 'life_map',
        preferredInterpretationStyle: 'expert',
        preferredInterpretationLength: 'detailed',
        ahaConsumed: true,
      };
      const { em } = buildEm((entity, where) => {
        const w = where as { providerUserId?: string; id?: string };
        if (entity === UserOAuthIdentity && w.providerUserId === 'g-123')
          return identity;
        if (entity === User && w.id === 'user-uuid') return user;
        return null;
      });
      users.getCanonicalSnapshot.mockResolvedValue(
        canonicalSnapshot('user-uuid', {
          has_completed_onboarding: true,
          access_mode: 'life_map',
        }),
      );
      const service = await buildService(em);

      const result = await service.social(baseDto);

      expect(result.user.access_mode).toBe('life_map');
      expect(result.entitlement).toEqual({
        plan: 'free',
        preferred_interpretation_style: 'expert',
        preferred_interpretation_length: 'detailed',
        aha_consumed: true,
      });
    });

    it('HIGH-28: resolves entitlement.plan via the injected EntitlementReader port', async () => {
      const { em } = buildEm(() => null);
      const entitlementReader = {
        getTier: jest.fn(() => Promise.resolve('pro')),
      };
      const service = await buildService(em, entitlementReader);

      const result = await service.social(baseDto);

      expect(entitlementReader.getTier).toHaveBeenCalledWith(
        'created-user-uuid',
      );
      expect(result.entitlement.plan).toBe('pro');
    });

    it('MED-17-AUTH-03: consolidates the new-user creation writes into 2 flushes (not 3)', async () => {
      const { em, txEm } = buildEm(() => null);
      const service = await buildService(em);

      await service.social(baseDto);

      expect(txEm.flush).toHaveBeenCalledTimes(2);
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

    it('persists returning-login language before issuing the session and token', async () => {
      const identity = {
        userId: 'user-uuid',
        provider: 'google',
        providerUserId: 'g-123',
      };
      const user = {
        id: 'user-uuid',
        email: 'a@example.com',
        language: 'en',
        timezone: 'UTC',
        name: 'Existing',
        deletionState: 'active',
      };
      const { em, txEm, created } = buildEm((entity, where) => {
        if (entity === UserOAuthIdentity && where.providerUserId === 'g-123')
          return identity;
        if (entity === User && where.id === user.id) return user;
        return null;
      });
      txEm.flush.mockImplementation(async () => {
        expect(user.language).toBe('fr');
      });
      const service = await buildService(em);
      await service.social({ ...baseDto, language: Language.FR });
      expect(em.transactional).toHaveBeenCalledTimes(1);
      expect(txEm.flush).toHaveBeenCalled();
      expect(tokenService.generateToken).toHaveBeenCalledWith(
        expect.objectContaining({ language: 'fr', sub: user.id }),
      );
      expect(user.timezone).toBe('UTC');
      expect(user.name).toBe('Existing');
      expect(created.filter((c) => c.entity === User)).toHaveLength(0);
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
      users.getCanonicalSnapshot.mockResolvedValue(
        canonicalSnapshot('user-uuid', { has_completed_onboarding: true }),
      );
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

    it('marks an existing provider-name backfill as social_default when Profile has not been submitted', async () => {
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
        name: null,
        nameSource: undefined,
      };
      verifier.verify = jest.fn(() =>
        Promise.resolve({
          providerUserId: 'g-123',
          displayName: 'Provider Alice',
        }),
      );
      const { em } = buildEm((entity, where) => {
        const w = where as { providerUserId?: string; id?: string };
        if (entity === UserOAuthIdentity && w.providerUserId === 'g-123')
          return identity;
        if (entity === User && w.id === 'user-uuid') return user;
        if (entity === UserOnboarding) return null;
        return null;
      });
      const service = await buildService(em);

      await service.social(baseDto);

      expect(user).toMatchObject({
        name: 'Provider Alice',
        nameSource: 'social_default',
      });
    });

    it('falls back to the client-supplied full_name when Apple omits the name', async () => {
      // Apple returns givenName/familyName ONLY on the first authorization, and
      // never inside the identity token, so the verified identity carries no
      // name at all. Without the client-supplied fallback every Apple account
      // would be created with name: null.
      verifier.verify = jest.fn(() =>
        Promise.resolve({
          providerUserId: 'apple-123',
          email: 'a@example.com',
        }),
      );
      const { em, created } = buildEm(() => null);
      const service = await buildService(em);

      await service.social({
        ...baseDto,
        provider: 'apple',
        full_name: 'Apple Alice',
      });

      expect(
        created.find((entry) => entry.entity === User)?.data,
      ).toMatchObject({
        name: 'Apple Alice',
        nameSource: 'social_default',
      });
    });

    it('prefers the verified provider name over a client-supplied full_name', async () => {
      // full_name is unverified client input. It is a fallback only — it must
      // never override a name the provider actually attested to.
      verifier.verify = jest.fn(() =>
        Promise.resolve({
          providerUserId: 'g-123',
          email: 'a@example.com',
          displayName: 'Provider Alice',
        }),
      );
      const { em, created } = buildEm(() => null);
      const service = await buildService(em);

      await service.social({ ...baseDto, full_name: 'Spoofed Mallory' });

      expect(
        created.find((entry) => entry.entity === User)?.data,
      ).toMatchObject({ name: 'Provider Alice' });
    });

    it('never replaces an onboarding-authored name when a provider later returns one', async () => {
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
        name: 'Onboarding Alice',
        nameSource: 'onboarding',
      };
      verifier.verify = jest.fn(() =>
        Promise.resolve({
          providerUserId: 'g-123',
          displayName: 'Provider Alice',
        }),
      );
      const { em } = buildEm((entity, where) => {
        const w = where as { providerUserId?: string; id?: string };
        if (entity === UserOAuthIdentity && w.providerUserId === 'g-123')
          return identity;
        if (entity === User && w.id === 'user-uuid') return user;
        if (entity === UserOnboarding)
          return { userId: 'user-uuid', profileSubmittedAt: new Date() };
        return null;
      });
      const service = await buildService(em);

      await service.social(baseDto);

      expect(user).toMatchObject({
        name: 'Onboarding Alice',
        nameSource: 'onboarding',
      });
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

    it('stamps journalReauthAt on a successful social re-auth, proving freshness to resetPin()', async () => {
      const identity = {
        userId: 'user-uuid',
        provider: 'google',
        providerUserId: 'g-123',
      };
      // No active lock — the stamp is written on EVERY successful social
      // re-auth, not only when there is a lock to clear. resetPin() consumes
      // it as its one-shot proof of a live IdP verification.
      const user = {
        id: 'user-uuid',
        email: 'a@example.com',
        language: 'vi',
        timezone: 'UTC',
        deletedAt: undefined,
        journalReauthAt: undefined,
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

      expect(user.journalReauthAt).toBeInstanceOf(Date);
      expect(txEm.flush).toHaveBeenCalled();
    });
  });

  describe('refresh()', () => {
    it('rotates an existing session: hashes+looks up by the presented token, new row copies family_id, old row revoked', async () => {
      const existingSession = {
        id: 'session-old',
        familyId: 'family-1',
        userId: 'user-uuid',
        expiresAt: new Date(Date.now() + 60_000),
        revokedAt: null,
      };
      sessions.findByRefreshToken.mockResolvedValue(existingSession);
      tokenService.generateToken.mockReturnValue('new.access.token');
      tokenService.generateRefreshToken.mockReturnValue('new.refresh.token');

      const { em } = buildEm(() => null);
      em.findOne.mockResolvedValue({
        id: 'user-uuid',
        email: 'a@example.com',
        language: 'vi',
        deletedAt: undefined,
        accessMode: 'journal',
        preferredInterpretationStyle: 'beginner_friendly',
        preferredInterpretationLength: 'brief',
        ahaConsumed: false,
      });
      users.getCanonicalSnapshot.mockResolvedValue(
        canonicalSnapshot('user-uuid', {
          access_mode: 'journal',
          has_completed_onboarding: true,
        }),
      );
      const service = await buildService(em);

      const result = await service.refresh('old.refresh.token');

      expect(sessions.findByRefreshToken).toHaveBeenCalledWith(
        'old.refresh.token',
      );
      expect(sessions.rotate).toHaveBeenCalledWith(
        existingSession,
        'new.refresh.token',
        expect.any(Date),
      );
      expect(result.access_token).toBe('new.access.token');
      expect(result.refresh_token).toBe('new.refresh.token');
      expect(result.user.is_new_user).toBe(false);
      // REQ-AUTH-02: refresh() carries the same envelope shape as social().
      expect(result.user.access_mode).toBe('journal');
      expect(result.entitlement).toEqual({
        plan: 'free',
        preferred_interpretation_style: 'beginner_friendly',
        preferred_interpretation_length: 'brief',
        aha_consumed: false,
      });
    });

    it('replaying an already-rotated (revoked) refresh token revokes the whole family and throws AUTH-010', async () => {
      const revokedSession = {
        id: 'session-old',
        familyId: 'family-1',
        userId: 'user-uuid',
        expiresAt: new Date(Date.now() + 60_000),
        revokedAt: new Date(),
      };
      sessions.findByRefreshToken.mockResolvedValue(revokedSession);
      const { em } = buildEm(() => null);
      const service = await buildService(em);

      await expect(
        service.refresh('reused.refresh.token'),
      ).rejects.toMatchObject({ code: 'AUTH-010' });
      expect(sessions.revokeFamily).toHaveBeenCalledWith(
        'family-1',
        'refresh_reuse',
      );
      expect(sessions.rotate).not.toHaveBeenCalled();
    });

    it('throws AUTH-006 when the found session has expired', async () => {
      const expiredSession = {
        id: 'session-old',
        familyId: 'family-1',
        userId: 'user-uuid',
        expiresAt: new Date(Date.now() - 1000),
        revokedAt: null,
      };
      sessions.findByRefreshToken.mockResolvedValue(expiredSession);
      const { em } = buildEm(() => null);
      const service = await buildService(em);

      await expect(
        service.refresh('expired.refresh.token'),
      ).rejects.toMatchObject({ code: 'AUTH-006' });
    });

    it('throws AUTH-006 when the session user is gone or soft-deleted', async () => {
      const session = {
        id: 'session-old',
        familyId: 'family-1',
        userId: 'deleted-user',
        expiresAt: new Date(Date.now() + 60_000),
        revokedAt: null,
      };
      sessions.findByRefreshToken.mockResolvedValue(session);
      const { em } = buildEm(() => null);
      em.findOne.mockResolvedValue(null);
      const service = await buildService(em);

      await expect(service.refresh('token')).rejects.toMatchObject({
        code: 'AUTH-006',
      });
    });

    describe('legacy bridge (pre-session refresh tokens)', () => {
      it('exchanges a valid legacy token once into a new session (new family) and records the consumption', async () => {
        sessions.findByRefreshToken.mockResolvedValue(null);
        sessions.findLegacyConsumption.mockResolvedValue(null);
        tokenService.verifyRefreshToken.mockReturnValue({ sub: 'user-uuid' });
        tokenService.generateRefreshToken.mockReturnValue(
          'exchanged.refresh.token',
        );
        tokenService.generateToken.mockReturnValue('exchanged.access.token');
        const { em } = buildEm(() => null);
        em.findOne.mockResolvedValue({
          id: 'user-uuid',
          email: 'a@example.com',
          language: 'vi',
          deletedAt: undefined,
        });
        const bridgeUntil = new Date(Date.now() + 60_000);
        const service = await buildService(em, undefined, {
          auth: { legacyBridgeUntil: bridgeUntil },
        });

        const result = await service.refresh('legacy.raw.token');

        expect(sessions.issue).toHaveBeenCalledWith(
          'user-uuid',
          'exchanged.refresh.token',
          expect.any(Date),
        );
        expect(sessions.recordLegacyConsumption).toHaveBeenCalledWith(
          'legacy.raw.token',
          'session-uuid',
          expect.any(Date),
        );
        expect(result.access_token).toBe('exchanged.access.token');
        expect(result.refresh_token).toBe('exchanged.refresh.token');
      });

      it('replaying an already-consumed legacy token revokes the family it produced and throws AUTH-010', async () => {
        sessions.findByRefreshToken.mockResolvedValue(null);
        sessions.findLegacyConsumption.mockResolvedValue({
          id: 'consumption-1',
          sessionId: 'session-from-legacy',
        });
        sessions.findById.mockResolvedValue({
          id: 'session-from-legacy',
          familyId: 'family-from-legacy',
        });
        const { em } = buildEm(() => null);
        const service = await buildService(em);

        await expect(service.refresh('legacy.raw.token')).rejects.toMatchObject(
          { code: 'AUTH-010' },
        );
        expect(sessions.revokeFamily).toHaveBeenCalledWith(
          'family-from-legacy',
          'refresh_reuse',
        );
        expect(sessions.issue).not.toHaveBeenCalled();
      });

      it('refuses legacy exchange after the bridge window has closed', async () => {
        sessions.findByRefreshToken.mockResolvedValue(null);
        sessions.findLegacyConsumption.mockResolvedValue(null);
        tokenService.verifyRefreshToken.mockReturnValue({ sub: 'user-uuid' });
        const { em } = buildEm(() => null);
        const pastWindow = new Date(Date.now() - 60_000);
        const service = await buildService(em, undefined, {
          auth: { legacyBridgeUntil: pastWindow },
        });

        await expect(service.refresh('legacy.raw.token')).rejects.toMatchObject(
          { code: 'AUTH-006' },
        );
        expect(sessions.issue).not.toHaveBeenCalled();
      });

      it('refuses legacy exchange when no bridge window is configured', async () => {
        sessions.findByRefreshToken.mockResolvedValue(null);
        sessions.findLegacyConsumption.mockResolvedValue(null);
        const { em } = buildEm(() => null);
        const service = await buildService(em);

        await expect(service.refresh('legacy.raw.token')).rejects.toMatchObject(
          { code: 'AUTH-006' },
        );
      });

      it('refuses an unrecognized/garbage token even during an open bridge window', async () => {
        sessions.findByRefreshToken.mockResolvedValue(null);
        sessions.findLegacyConsumption.mockResolvedValue(null);
        tokenService.verifyRefreshToken.mockReturnValue(null);
        const { em } = buildEm(() => null);
        const service = await buildService(em, undefined, {
          auth: { legacyBridgeUntil: new Date(Date.now() + 60_000) },
        });

        await expect(service.refresh('garbage')).rejects.toMatchObject({
          code: 'AUTH-006',
        });
      });
    });

    it('SEC Vuln1: a rotated refresh() does NOT clear an active journal PIN lock', async () => {
      // refresh() only proves possession of a long-lived (30d) refresh token,
      // sent silently by the client — not a genuine re-authentication. If it
      // cleared the lock, a stolen refresh token could repeatedly reset the
      // 3-hour journal PIN lockout and brute-force the PIN. Only a fresh IdP
      // re-verification (social()) may clear it.
      const session = {
        id: 'session-old',
        familyId: 'family-1',
        userId: 'user-uuid',
        expiresAt: new Date(Date.now() + 60_000),
        revokedAt: null,
      };
      sessions.findByRefreshToken.mockResolvedValue(session);
      const lockedUntil = new Date(Date.now() + 3 * 60 * 60 * 1000);
      const mockUser = {
        id: 'user-uuid',
        email: 'a@example.com',
        language: 'vi',
        deletedAt: undefined,
        journalPinLockedUntil: lockedUntil,
        journalReauthAt: undefined,
      };
      const { em } = buildEm(() => null);
      em.findOne.mockResolvedValue(mockUser);
      const service = await buildService(em);

      await service.refresh('old.refresh.token');

      expect(mockUser.journalPinLockedUntil).toBe(lockedUntil);
      // Same reasoning for the resetPin() proof-of-reauth stamp: a silent
      // token refresh must never mint the credential that lets the PIN be
      // overwritten without knowing the old one.
      expect(mockUser.journalReauthAt).toBeUndefined();
      expect(em.flush).not.toHaveBeenCalled();
    });
  });

  describe('logout()', () => {
    it('revokes the calling session when a sid is provided', async () => {
      const { em } = buildEm(() => null);
      const service = await buildService(em);

      await service.logout('session-1');

      expect(sessions.revoke).toHaveBeenCalledWith('session-1', 'logout');
    });

    it('no-ops when no sid is provided (legacy grace-period access token)', async () => {
      const { em } = buildEm(() => null);
      const service = await buildService(em);

      await service.logout(undefined);

      expect(sessions.revoke).not.toHaveBeenCalled();
    });
  });

  describe('issueSession()', () => {
    it('issues a full token pair with the canonical user snapshot after consent', async () => {
      const user = {
        id: 'completed-user',
        email: 'a@example.com',
        language: 'vi',
        role: 'user',
        onboardingCompleted: true,
        preferredInterpretationStyle: 'warm_friend',
        preferredInterpretationLength: 'balanced',
        ahaConsumed: false,
      };
      const canonical = {
        ...(await users.getCanonicalSnapshot(user.id)),
        user_id: user.id,
        has_completed_onboarding: true,
        access_mode: 'journal',
        next_required_checkpoint: null,
      };
      users.getCanonicalSnapshot.mockResolvedValue(canonical);
      const { em } = buildEm(() => null);
      em.findOne.mockResolvedValue(user);
      const service = await buildService(em, {
        getTier: jest.fn(() => Promise.resolve('free')),
      });

      const result = await service.issueSession(user.id);

      expect(tokenService.generateToken).toHaveBeenCalledWith(
        expect.objectContaining({ sub: user.id, email: user.email }),
      );
      expect(tokenService.generateRefreshToken).toHaveBeenCalledWith({
        sub: user.id,
      });
      expect(result.user).toEqual({ ...canonical, is_new_user: false });
      expect(result.user.timezone).toBe('Asia/Ho_Chi_Minh');
      expect(result.user.birth_timezone).toBeNull();
      expect(result.entitlement).toMatchObject({ plan: 'free' });
      // Consent grants full scope on the existing login; it is not a new login.
      expect(sessions.replaceForLogin).not.toHaveBeenCalled();
      expect(sessions.issue).toHaveBeenCalled();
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
      const { em, txEm } = buildEm(() => null);
      txEm.count.mockResolvedValue(2);
      const service = await buildService(em);

      const result = await service.unlink('user-1', 'google');

      // HIGH-02: count-check + delete run inside the transactional advisory
      // lock, so both are asserted against `tx`, not the outer `em`.
      expect(txEm.nativeDelete).toHaveBeenCalledWith(UserOAuthIdentity, {
        userId: 'user-1',
        provider: 'google',
      });
      expect(result.provider).toBe('google');
      expect(result.unlinked).toBe(true);
    });

    it('throws AUTH-008 when unlinking would remove the last sign-in method', async () => {
      const { em, txEm } = buildEm(() => null);
      txEm.count.mockResolvedValue(1); // only one linked identity
      const service = await buildService(em);

      await expect(service.unlink('user-1', 'google')).rejects.toMatchObject({
        code: 'AUTH-008',
      });
      expect(txEm.nativeDelete).not.toHaveBeenCalled();
    });

    it('serializes via a per-user advisory lock (HIGH-02)', async () => {
      const { em, txEm } = buildEm(() => null);
      txEm.count.mockResolvedValue(2);
      const service = await buildService(em);

      await service.unlink('user-1', 'google');

      expect(em.transactional).toHaveBeenCalledTimes(1);
      expect(txEm.count).toHaveBeenCalledWith(
        UserOAuthIdentity,
        { userId: 'user-1' },
        expect.objectContaining({ filters: { softDelete: false } }),
      );
    });
  });
});
