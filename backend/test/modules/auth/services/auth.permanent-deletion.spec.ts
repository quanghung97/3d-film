// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';

import { AuthService } from '@/modules/auth/services/auth.service';
import { SocialVerifierService } from '@/modules/auth/services/social-verifier.service';
import { SessionService } from '@/modules/auth/services/session.service';
import { ProviderCredentialService } from '@/modules/auth/services/provider-credential.service';
import { TokenService } from '@/common/security/services/token.service';
import { UsersService } from '@/modules/users/services/users.service';
import { User } from '@/modules/users/entities/user.entity';
import { UserOAuthIdentity } from '@/modules/users/entities/user-oauth-identity.entity';
import { AppException } from '@/common/exceptions';
import { Language } from '@/common/enums';
import {
  AccountDeletionState,
  DeletionRequestState,
} from '@/modules/account-deletion/enums';
import { AccountRecoveryService } from '@/modules/account-deletion/services/account-recovery.service';
import { AccountDeletionRequest } from '@/modules/account-deletion/entities/account-deletion-request.entity';
import { mockPinoLoggers } from '../../../config/logger-stub';

/**
 * Permanent deletion must be irreversible — including through the one code path
 * that exists specifically to reverse a deletion.
 *
 * The subtlety: a permanent deletion sets BOTH `deletionState` and `deletedAt`
 * (the latter so the global softDelete filter hides the account during purge).
 * The legacy restore branch keys off `deletedAt`, so without an explicit
 * `deletionState` check it would cheerfully undelete a permanently-deleted
 * account on the next sign-in — silently resurrecting an account the user was
 * told was gone forever.
 *
 * Both behaviours must hold at once, which is why they are tested together:
 *   legacy  (deletedAt set, deletionState ACTIVE)   -> still restorable
 *   permanent (deletionState DELETION_PENDING)      -> never restorable
 */
describe('AuthService.social — permanent vs legacy deletion', () => {
  const IDENTITY = {
    id: 'identity-1',
    userId: 'user-1',
    provider: 'google',
    providerUserId: 'google-sub-1',
  };

  let verifier: { verify: jest.Mock };
  let tokenService: Record<string, jest.Mock>;
  let users: { getCanonicalSnapshot: jest.Mock };
  let sessions: Record<string, jest.Mock>;
  let credentials: { exchange: jest.Mock };

  let deletionRequest;

  function buildEm(owner: Record<string, unknown>) {
    const txEm = {
      refresh: jest.fn(async () => {}),
      findOne: jest.fn((entity: unknown) => {
        if (entity === UserOAuthIdentity) return Promise.resolve(IDENTITY);
        if (entity === User) return Promise.resolve(owner);
        if (entity === AccountDeletionRequest)
          return Promise.resolve(deletionRequest);
        return Promise.resolve(null);
      }),
      create: jest.fn((_e: unknown, data: Record<string, unknown>) => data),
      persist: jest.fn(function () {
        return this;
      }),
      flush: jest.fn(() => Promise.resolve()),
      count: jest.fn(() => Promise.resolve(0)),
      nativeDelete: jest.fn(() => Promise.resolve(0)),
      getConnection: () => ({ execute: jest.fn(() => Promise.resolve()) }),
      getTransactionContext: jest.fn(),
    };
    return {
      transactional: jest.fn((cb: (tx: unknown) => unknown) => cb(txEm)),
      findOne: jest.fn(() => Promise.resolve(null)),
      flush: jest.fn(() => Promise.resolve()),
    };
  }

  const buildService = async (em: unknown) => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        AuthService,
        AccountRecoveryService,
        { provide: SocialVerifierService, useValue: verifier },
        { provide: TokenService, useValue: tokenService },
        { provide: SessionService, useValue: sessions },
        { provide: ProviderCredentialService, useValue: credentials },
        { provide: EntityManager, useValue: em },
        {
          provide: 'APP_CONFIG',
          useValue: {
            jwt: { expiresIn: 3600 },
            accountDeletion: { gracePeriodInSeconds: 2592000 },
          },
        },
        { provide: UsersService, useValue: users },
        ...mockPinoLoggers('AuthService'),
      ],
    }).compile();
    return moduleRef.get(AuthService);
  };

  const dto = {
    provider: 'google',
    id_token: 'jwt',
    language: Language.VI,
  };

  beforeEach(() => {
    deletionRequest = null;
    credentials = {
      exchange: jest.fn(async () => ({
        refreshToken: 'provider-refresh-token',
      })),
    };
    verifier = {
      verify: jest.fn(() =>
        Promise.resolve({ providerUserId: 'google-sub-1', email: 'a@b.com' }),
      ),
    };
    tokenService = {
      generateToken: jest.fn(() => 'access'),
      generateRefreshToken: jest.fn(() => 'refresh'),
      verifyRefreshToken: jest.fn(),
    };
    users = { getCanonicalSnapshot: jest.fn(() => Promise.resolve({})) };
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

  it('requires consent for a recoverable deletion without issuing a session', async () => {
    const now = new Date();
    deletionRequest = {
      id: 'request-1',
      userId: 'user-1',
      state: DeletionRequestState.PENDING,
      restoreUntil: new Date(now.getTime() + 86400000),
    };
    const owner = {
      id: 'user-1',
      deletedAt: now,
      deletionState: AccountDeletionState.DELETION_PENDING,
      timezone: 'UTC',
    };
    const service = await buildService(buildEm(owner));
    await expect(
      service.social({ ...dto, authorization_code: 'one-time-code' }, now),
    ).rejects.toMatchObject({
      code: 'AUTH-015',
    });
    expect(credentials.exchange).not.toHaveBeenCalled();
    expect(owner.deletedAt).toBe(now);
    expect(sessions.replaceForLogin).not.toHaveBeenCalled();
  });

  it('reactivates the same verified identity only after explicit consent', async () => {
    const now = new Date();
    deletionRequest = {
      id: 'request-1',
      userId: 'user-1',
      state: DeletionRequestState.PENDING,
      restoreUntil: new Date(now.getTime() + 86400000),
    };
    const owner = {
      id: 'user-1',
      deletedAt: now,
      deletionState: AccountDeletionState.DELETION_PENDING,
      timezone: 'UTC',
    };
    const service = await buildService(buildEm(owner));
    await service.social(
      { ...dto, authorization_code: 'one-time-code', reactivate_account: true },
      now,
    );
    expect(credentials.exchange).toHaveBeenCalledWith(
      dto.provider,
      'one-time-code',
    );
    expect(owner.deletionState).toBe(AccountDeletionState.ACTIVE);
    expect(owner.deletedAt).toBeUndefined();
    expect(deletionRequest.state).toBe(DeletionRequestState.CANCELLED);
    expect(sessions.replaceForLogin).toHaveBeenCalled();
  });

  it('never restores an account in DELETION_PENDING, even inside the legacy window', async () => {
    // Deleted one minute ago — comfortably inside SOFT_DELETE_WINDOW_MS — but
    // permanently. Sign-in must NOT clear deletedAt.
    const owner = {
      id: 'user-1',
      deletedAt: new Date(Date.now() - 60_000),
      deletionState: AccountDeletionState.DELETION_PENDING,
      timezone: 'UTC',
    };
    const service = await buildService(buildEm(owner));

    await expect(service.social(dto)).rejects.toBeInstanceOf(AppException);
    expect(owner.deletedAt).toBeInstanceOf(Date);
    expect(owner.deletionState).toBe(AccountDeletionState.DELETION_PENDING);
  });

  it('never restores an account already PURGING', async () => {
    const owner = {
      id: 'user-1',
      deletedAt: new Date(Date.now() - 60_000),
      deletionState: AccountDeletionState.PURGING,
      timezone: 'UTC',
    };
    const service = await buildService(buildEm(owner));

    await expect(service.social(dto)).rejects.toBeInstanceOf(AppException);
    expect(owner.deletedAt).toBeInstanceOf(Date);
  });

  it('reports AUTH-011 (deletion in progress), not a generic deleted-account error', async () => {
    // AUTH-006 means "this account was deleted" — final, nothing to wait for.
    // An account mid-purge is a DIFFERENT situation: the identity will become
    // usable again once the purge finishes, at which point it creates a
    // brand-new account. Telling the user "deleted" invites them to give up on
    // an identity that is about to work.
    const owner = {
      id: 'user-1',
      deletedAt: new Date(Date.now() - 60_000),
      deletionState: AccountDeletionState.DELETION_PENDING,
      timezone: 'UTC',
    };
    const service = await buildService(buildEm(owner));

    await expect(service.social(dto)).rejects.toMatchObject({
      code: 'AUTH-011',
    });
  });

  it('still restores a LEGACY soft-deleted account inside its original window', async () => {
    // Decision 2: accounts deleted before cutover keep the restore window they
    // were originally promised. deletionState is ACTIVE because the old path
    // never set it.
    const owner = {
      id: 'user-1',
      deletedAt: new Date(Date.now() - 60_000),
      deletionState: AccountDeletionState.ACTIVE,
      timezone: 'UTC',
    };
    const service = await buildService(buildEm(owner));

    await service.social(dto);

    expect(owner.deletedAt).toBeUndefined();
  });
});
