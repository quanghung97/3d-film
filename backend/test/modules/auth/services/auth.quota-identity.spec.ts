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
import { AppException } from '@/common/exceptions';
import { QuotaIdentityService } from '@common/quota';
import { Language } from '@/common/enums';
import { mockPinoLoggers } from '../../../config/logger-stub';

/**
 * Task 3/3c wiring — `AuthService.social()`/`link()` resolve each sign-in/
 * link through `QuotaIdentityService.linkAccount`, "every linked provider
 * maps to one subject". `QuotaIdentityService` is `@Optional()` on
 * `AuthService` (QuotaModule is `@Global()`, so it is always real in the
 * running app) — these tests provide a mock to assert the delegation.
 */
describe('AuthService — quota identity wiring (Task 3/3c)', () => {
  let verifier: { verify: jest.Mock };
  let tokenService: Record<string, jest.Mock>;
  let users: { getCanonicalSnapshot: jest.Mock };
  let quotaIdentity: { linkAccount: jest.Mock };
  let sessions: Record<string, jest.Mock>;

  /** Minimal EM double: no existing identity, so social() takes the create path. */
  function buildEmForNewUser() {
    const txEm = {
      findOne: jest.fn(() => Promise.resolve(null)),
      create: jest.fn((entity: unknown, data: Record<string, unknown>) => {
        const instance = {
          ...(entity === User ? { id: 'new-user-uuid' } : {}),
          ...data,
        };
        return instance;
      }),
      persist: jest.fn(function () {
        return this;
      }),
      flush: jest.fn(() => Promise.resolve()),
      count: jest.fn(() => Promise.resolve(0)),
      nativeDelete: jest.fn(() => Promise.resolve(0)),
      getConnection: () => ({ execute: jest.fn(() => Promise.resolve()) }),
      getTransactionContext: jest.fn(),
    };
    const em = {
      transactional: jest.fn((cb: (tx: unknown) => unknown) => cb(txEm)),
      findOne: jest.fn(() => Promise.resolve(null)),
      flush: jest.fn(() => Promise.resolve()),
    };
    return { em, txEm };
  }

  /** EM double for the existing-identity (re-auth) path. */
  function buildEmForExistingIdentity(owner: Record<string, unknown>) {
    const identity = { userId: owner.id, lastUsedAt: null };
    const txEm = {
      findOne: jest.fn((entity: unknown) => {
        if (entity === UserOAuthIdentity) return Promise.resolve(identity);
        if (entity === User) return Promise.resolve(owner);
        return Promise.resolve(null);
      }),
      create: jest.fn(),
      persist: jest.fn(function () {
        return this;
      }),
      flush: jest.fn(() => Promise.resolve()),
      count: jest.fn(() => Promise.resolve(0)),
      nativeDelete: jest.fn(() => Promise.resolve(0)),
      getConnection: () => ({ execute: jest.fn(() => Promise.resolve()) }),
      getTransactionContext: jest.fn(),
    };
    const em = {
      transactional: jest.fn((cb: (tx: unknown) => unknown) => cb(txEm)),
      findOne: jest.fn(() => Promise.resolve(null)),
      flush: jest.fn(() => Promise.resolve()),
    };
    return { em, txEm };
  }

  const buildService = async (em: unknown, quota?: unknown) => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        AuthService,
        { provide: SocialVerifierService, useValue: verifier },
        { provide: TokenService, useValue: tokenService },
        { provide: SessionService, useValue: sessions },
        { provide: EntityManager, useValue: em },
        { provide: 'APP_CONFIG', useValue: { jwt: { expiresIn: 3600 } } },
        { provide: UsersService, useValue: users },
        ...(quota ? [{ provide: QuotaIdentityService, useValue: quota }] : []),
        ...mockPinoLoggers('AuthService'),
      ],
    }).compile();
    return moduleRef.get(AuthService);
  };

  const dto = {
    provider: 'google',
    id_token: 'provider-jwt',
    language: Language.VI,
  };

  beforeEach(() => {
    verifier = {
      verify: jest.fn(() =>
        Promise.resolve({ providerUserId: 'g-123', email: 'a@example.com' }),
      ),
    };
    tokenService = {
      generateToken: jest.fn(() => 'access'),
      generateRefreshToken: jest.fn(() => 'refresh'),
      verifyRefreshToken: jest.fn(),
    };
    users = { getCanonicalSnapshot: jest.fn(() => Promise.resolve({})) };
    quotaIdentity = { linkAccount: jest.fn(() => Promise.resolve('subj-1')) };
    sessions = {
      replaceForLogin: jest.fn(() =>
        Promise.resolve({ id: 'session-uuid' }),
      ),
      issue: jest.fn(() =>
        Promise.resolve({
          id: 'session-uuid',
          familyId: 'family-uuid',
          expiresAt: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000),
          revokedAt: null,
        }),
      ),
    };
  });

  describe('social()', () => {
    it('resolves + persists the quota subject on a brand-new account', async () => {
      const { em, txEm } = buildEmForNewUser();
      const service = await buildService(em, quotaIdentity);

      await service.social(dto);

      expect(quotaIdentity.linkAccount).toHaveBeenCalledWith(
        txEm,
        expect.objectContaining({ id: 'new-user-uuid' }),
        'google',
        'g-123',
        expect.any(Date),
      );
      const createdUserCall = txEm.create.mock.calls.find((c) => c[0] === User);
      // The same object txEm.create returned for User is mutated in place —
      // assert via the identity row's userId that a User was created and
      // that linkAccount ran against it (checked above); here we assert the
      // returned instance actually carries the resolved subject id.
      const createdUser = createdUserCall
        ? txEm.create.mock.results.find(
            (r, i) => txEm.create.mock.calls[i][0] === User,
          )?.value
        : undefined;
      expect(createdUser.quotaSubjectId).toBe('subj-1');
    });

    it('propagates AUTH-012 when linkAccount rejects a conflicting subject (case A/D)', async () => {
      quotaIdentity.linkAccount.mockRejectedValue(
        new AppException('AUTH-012', 409),
      );
      const { em } = buildEmForNewUser();
      const service = await buildService(em, quotaIdentity);

      await expect(service.social(dto)).rejects.toMatchObject({
        code: 'AUTH-012',
        status: 409,
      });
    });

    it('opportunistically backfills the quota subject on an existing-identity re-auth', async () => {
      const owner = {
        id: 'owner-1',
        deletionState: 'active',
        quotaSubjectId: undefined,
      };
      const { em, txEm } = buildEmForExistingIdentity(owner);
      const service = await buildService(em, quotaIdentity);

      await service.social(dto);

      expect(quotaIdentity.linkAccount).toHaveBeenCalledWith(
        txEm,
        owner,
        'google',
        'g-123',
        expect.any(Date),
      );
      expect(owner.quotaSubjectId).toBe('subj-1');
      expect(txEm.flush).toHaveBeenCalled();
    });

    it('still signs in when QuotaIdentityService is not wired (optional dependency)', async () => {
      const { em } = buildEmForNewUser();
      const service = await buildService(em); // no quota provider at all

      await expect(service.social(dto)).resolves.toBeDefined();
    });
  });

  describe('link()', () => {
    function buildEmForLink(current: Record<string, unknown>) {
      const txEm = {
        findOne: jest.fn((entity: unknown, where: Record<string, unknown>) => {
          if (entity === UserOAuthIdentity) return Promise.resolve(null);
          if (entity === User && where.id === current.id)
            return Promise.resolve(current);
          return Promise.resolve(null);
        }),
        create: jest.fn(() => ({})),
        persist: jest.fn(function () {
          return this;
        }),
        flush: jest.fn(() => Promise.resolve()),
        getConnection: () => ({ execute: jest.fn(() => Promise.resolve()) }),
        getTransactionContext: jest.fn(),
      };
      const em = {
        transactional: jest.fn((cb: (tx: unknown) => unknown) => cb(txEm)),
      };
      return { em, txEm };
    }

    it('resolves + persists the quota subject when linking an additional provider', async () => {
      const current = {
        id: 'user-1',
        deletionState: 'active',
        quotaSubjectId: 'subj-existing',
      };
      const { em, txEm } = buildEmForLink(current);
      const service = await buildService(em, quotaIdentity);

      await service.link('user-1', dto);

      expect(quotaIdentity.linkAccount).toHaveBeenCalledWith(
        txEm,
        current,
        'google',
        'g-123',
      );
      expect(current.quotaSubjectId).toBe('subj-1');
    });

    it('propagates AUTH-012 when linkAccount rejects (case A/D) — no identity row is created', async () => {
      quotaIdentity.linkAccount.mockRejectedValue(
        new AppException('AUTH-012', 409),
      );
      const current = { id: 'user-1', deletionState: 'active' };
      const { em, txEm } = buildEmForLink(current);
      const service = await buildService(em, quotaIdentity);

      await expect(service.link('user-1', dto)).rejects.toMatchObject({
        code: 'AUTH-012',
        status: 409,
      });
      expect(txEm.create).not.toHaveBeenCalled();
    });
  });

  describe('end-to-end with the real QuotaIdentityService', () => {
    it('two providers linked to one account resolve to ONE quota subject', async () => {
      // A minimal stateful fake tx shared across two sequential link() calls,
      // modelling the alias/subject tables plus the `users` row `linkAccount`
      // reads via raw SQL.
      const aliases = new Map<string, { quotaSubjectId: string }>();
      const subjects = new Set<string>();
      let nextSubjectId = 1;
      const current = {
        id: 'user-1',
        deletionState: 'active',
        quotaSubjectId: undefined as string | undefined,
      };

      const txEm = {
        findOne: jest.fn((entity: unknown, where: Record<string, unknown>) => {
          if (entity === UserOAuthIdentity) return Promise.resolve(null);
          if (entity === User) return Promise.resolve(current);
          if (where.aliasHash) {
            const key = (where.aliasHash as Buffer).toString('hex');
            return Promise.resolve(
              aliases.has(key) ? { id: key, ...aliases.get(key) } : null,
            );
          }
          if (where.id && subjects.has(where.id as string)) {
            return Promise.resolve({ id: where.id, purgeAfter: null });
          }
          return Promise.resolve(null);
        }),
        create: jest.fn((entity: unknown, data: Record<string, unknown>) => {
          if (entity.name === 'QuotaSubject') {
            const id = `subj-${nextSubjectId++}`;
            subjects.add(id);
            return { id, purgeAfter: null };
          }
          if (entity.name === 'QuotaIdentityAlias') {
            const key = (data.aliasHash as Buffer).toString('hex');
            aliases.set(key, {
              quotaSubjectId: data.quotaSubjectId as string,
            });
            return { id: key, ...data };
          }
          return { id: 'identity-row', ...data };
        }),
        persist: jest.fn(function () {
          return this;
        }),
        flush: jest.fn(() => Promise.resolve()),
        getConnection: () => ({
          execute: jest.fn(async () => []), // no active owner found → adopt/no-op
        }),
        getTransactionContext: jest.fn(() => ({})),
      };
      const em = {
        transactional: jest.fn((cb: (tx: unknown) => unknown) => cb(txEm)),
      };

      const realQuotaIdentity = new QuotaIdentityService({
        quota: { aliasHmacSecret: 'a'.repeat(64), mergeLedgerDays: 35 },
      } as never);
      const service = await buildService(em, realQuotaIdentity);

      await service.link('user-1', { ...dto, provider: 'google' });
      const afterFirst = current.quotaSubjectId;

      verifier.verify.mockResolvedValueOnce({
        providerUserId: 'a-999',
        email: 'a@example.com',
      });
      await service.link('user-1', { ...dto, provider: 'apple' });
      const afterSecond = current.quotaSubjectId;

      expect(afterFirst).toBeDefined();
      expect(afterSecond).toBe(afterFirst);
    });
  });
});
