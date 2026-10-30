// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { AuthService } from '@/modules/auth/services/auth.service';
import { SocialVerifierService } from '@/modules/auth/services/social-verifier.service';
import { ProviderCredentialService } from '@/modules/auth/services/provider-credential.service';
import { SessionService } from '@/modules/auth/services/session.service';
import { TokenService } from '@/common/security/services/token.service';
import { User } from '@/modules/users/entities/user.entity';
import { UserOAuthIdentity } from '@/modules/users/entities/user-oauth-identity.entity';
import { UsersService } from '@/modules/users/services/users.service';
import { Language } from '@/common/enums';
import { mockPinoLoggers } from '../../../config/logger-stub';

/**
 * Capturing the provider refresh token during sign-in.
 *
 * This is the prerequisite for revoking the provider grant on account deletion
 * (App Store Review Guideline 5.1.1(v)). It can only ever protect identities
 * that sign in AFTER it ships, which is why it lands ahead of the deletion work
 * itself.
 *
 * The governing constraint is that capture is strictly best-effort: sign-in
 * must succeed whether or not a credential was obtained.
 */
describe('AuthService — provider credential capture', () => {
  let verifier: { verify: jest.Mock };
  let tokenService: Record<string, jest.Mock>;
  let users: { getCanonicalSnapshot: jest.Mock };
  let credentials: { exchange: jest.Mock };
  let sessions: Record<string, jest.Mock>;

  /** Minimal EM double: no existing identity, so social() takes the create path. */
  function buildEm() {
    const created: { entity: unknown; data: Record<string, unknown> }[] = [];
    const txEm = {
      findOne: jest.fn((entity) =>
        Promise.resolve(
          entity === UserOAuthIdentity && created.length > 0
            ? (created.find((row) => row.entity === UserOAuthIdentity)?.data ??
                null)
            : null,
        ),
      ),
      create: jest.fn((entity: unknown, data: Record<string, unknown>) => {
        const instance = {
          ...(entity === User ? { id: 'new-user-uuid' } : {}),
          ...data,
        };
        created.push({ entity, data: instance });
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
    return { em, created };
  }

  const buildService = async (em: unknown) => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        AuthService,
        { provide: SocialVerifierService, useValue: verifier },
        { provide: ProviderCredentialService, useValue: credentials },
        { provide: SessionService, useValue: sessions },
        { provide: TokenService, useValue: tokenService },
        { provide: EntityManager, useValue: em },
        { provide: 'APP_CONFIG', useValue: { jwt: { expiresIn: 3600 } } },
        { provide: UsersService, useValue: users },
        ...mockPinoLoggers('AuthService'),
      ],
    }).compile();
    return moduleRef.get(AuthService);
  };

  const dto = {
    provider: 'apple',
    id_token: 'provider-jwt',
    language: Language.VI,
    authorization_code: 'auth-code-abc',
  };

  /** The identity row social() created, whichever branch it took. */
  const identityRow = (created: { entity: unknown; data: unknown }[]) =>
    created.find((c) => c.entity === UserOAuthIdentity)?.data as
      | Record<string, unknown>
      | undefined;

  beforeEach(() => {
    verifier = {
      verify: jest.fn(() =>
        Promise.resolve({ providerUserId: 'apple-sub-1', email: 'a@b.com' }),
      ),
    };
    tokenService = {
      generateToken: jest.fn(() => 'access'),
      generateRefreshToken: jest.fn(() => 'refresh'),
      verifyRefreshToken: jest.fn(),
    };
    users = { getCanonicalSnapshot: jest.fn(() => Promise.resolve({})) };
    credentials = { exchange: jest.fn() };
    sessions = {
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
  });

  it('exchanges the authorization code and persists the provider refresh token', async () => {
    credentials.exchange.mockResolvedValue({ refreshToken: 'apple-refresh-1' });
    const { em, created } = buildEm();
    const service = await buildService(em);

    await service.social(dto);

    expect(credentials.exchange).toHaveBeenCalledWith('apple', 'auth-code-abc');
    const row = identityRow(created);
    expect(row?.providerRefreshToken).toBe('apple-refresh-1');
    expect(row?.providerRefreshTokenCapturedAt).toBeInstanceOf(Date);
  });

  it('does not attempt an exchange when the client sends no authorization code', async () => {
    // Older clients omit the field entirely — that must not become an error,
    // and must not cost a pointless provider round trip.
    const { em, created } = buildEm();
    const service = await buildService(em);

    await service.social({ ...dto, authorization_code: undefined });

    expect(credentials.exchange).not.toHaveBeenCalled();
    expect(identityRow(created)?.providerRefreshToken).toBeUndefined();
  });

  it('still signs the user in when the exchange yields no credential', async () => {
    credentials.exchange.mockResolvedValue(null);
    const { em, created } = buildEm();
    const service = await buildService(em);

    const result = await service.social(dto);

    expect(result).toBeDefined();
    expect(identityRow(created)?.providerRefreshToken).toBeUndefined();
  });

  it('still signs the user in when the exchange itself throws', async () => {
    // Defence in depth: ProviderCredentialService already swallows its own
    // failures, but sign-in must not depend on that remaining true.
    credentials.exchange.mockRejectedValue(new Error('provider exploded'));
    const { em } = buildEm();
    const service = await buildService(em);

    await expect(service.social(dto)).resolves.toBeDefined();
  });

  it('never persists the raw authorization code on the identity row', async () => {
    credentials.exchange.mockResolvedValue({ refreshToken: 'r' });
    const { em, created } = buildEm();
    const service = await buildService(em);

    await service.social(dto);

    expect(JSON.stringify(identityRow(created))).not.toContain('auth-code-abc');
  });
});
