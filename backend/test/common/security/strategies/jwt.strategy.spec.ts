// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { ConfigService } from '@nestjs/config';
import { EntityManager } from '@mikro-orm/postgresql';

import { JwtStrategy } from '@/common/security/strategies/jwt.strategy';
import { AppException } from '@/common/exceptions';

describe('JwtStrategy', () => {
  let execute: jest.Mock;
  let em: { getConnection: jest.Mock };
  let appConfig: { auth: { legacyTokenGraceEnabled: boolean } };

  const compile = () =>
    Test.createTestingModule({
      providers: [
        JwtStrategy,
        { provide: ConfigService, useValue: { get: () => 'my-secret' } },
        { provide: EntityManager, useValue: em },
        { provide: 'APP_CONFIG', useValue: appConfig },
      ],
    }).compile();

  beforeEach(() => {
    execute = jest.fn();
    em = { getConnection: jest.fn(() => ({ execute })) };
    appConfig = {
      auth: { legacyTokenGraceEnabled: false },
      accountDeletion: { sessionEnforcementEnabled: true },
    };
  });

  describe('session-backed tokens (sid claim present)', () => {
    const payload = {
      sub: 'user-uuid',
      email: 'test@example.com',
      type: 'user',
      language: 'en',
      sid: 'session-1',
    };

    it('authenticates a live session and returns the sid alongside the user', async () => {
      execute.mockResolvedValue([
        {
          revoked_at: null,
          expires_at: new Date(Date.now() + 60_000),
          deletion_state: 'active',
        },
      ]);
      const strategy = (await compile()).get(JwtStrategy);

      const result = await strategy.validate(payload);

      expect(result).toEqual({
        userId: 'user-uuid',
        email: 'test@example.com',
        type: 'user',
        language: 'en',
        sid: 'session-1',
      });
    });

    it('issues exactly ONE DB round trip per authenticated request', async () => {
      execute.mockResolvedValue([
        {
          revoked_at: null,
          expires_at: new Date(Date.now() + 60_000),
          deletion_state: 'active',
        },
      ]);
      const strategy = (await compile()).get(JwtStrategy);

      await strategy.validate(payload);

      expect(execute).toHaveBeenCalledTimes(1);
    });

    it('rejects 401 AUTH-009 when the session is revoked', async () => {
      execute.mockResolvedValue([
        {
          revoked_at: new Date(),
          expires_at: new Date(Date.now() + 60_000),
          deletion_state: 'active',
        },
      ]);
      const strategy = (await compile()).get(JwtStrategy);

      await expect(strategy.validate(payload)).rejects.toMatchObject({
        code: 'AUTH-009',
      });
      await expect(strategy.validate(payload)).rejects.toBeInstanceOf(
        AppException,
      );
    });

    it('rejects 401 AUTH-009 when the session has expired', async () => {
      execute.mockResolvedValue([
        {
          revoked_at: null,
          expires_at: new Date(Date.now() - 1000),
          deletion_state: 'active',
        },
      ]);
      const strategy = (await compile()).get(JwtStrategy);

      await expect(strategy.validate(payload)).rejects.toMatchObject({
        code: 'AUTH-009',
      });
    });

    it('rejects 401 AUTH-009 (not a 404) when the account is deletion_pending', async () => {
      execute.mockResolvedValue([
        {
          revoked_at: null,
          expires_at: new Date(Date.now() + 60_000),
          deletion_state: 'deletion_pending',
        },
      ]);
      const strategy = (await compile()).get(JwtStrategy);

      await expect(strategy.validate(payload)).rejects.toMatchObject({
        code: 'AUTH-009',
      });
    });

    it('rejects 401 AUTH-009 when the account is purging', async () => {
      execute.mockResolvedValue([
        {
          revoked_at: null,
          expires_at: new Date(Date.now() + 60_000),
          deletion_state: 'purging',
        },
      ]);
      const strategy = (await compile()).get(JwtStrategy);

      await expect(strategy.validate(payload)).rejects.toMatchObject({
        code: 'AUTH-009',
      });
    });

    it('rejects 401 AUTH-009 when no session row matches the sid', async () => {
      execute.mockResolvedValue([]);
      const strategy = (await compile()).get(JwtStrategy);

      await expect(strategy.validate(payload)).rejects.toMatchObject({
        code: 'AUTH-009',
      });
    });
  });

  describe('legacy access tokens (no sid claim)', () => {
    const legacyPayload = {
      sub: 'user-uuid',
      email: 'test@example.com',
      type: 'user',
      language: 'en',
    };

    it('rejects when the grace period is disabled', async () => {
      appConfig.auth.legacyTokenGraceEnabled = false;
      const strategy = (await compile()).get(JwtStrategy);

      await expect(strategy.validate(legacyPayload)).rejects.toMatchObject({
        code: 'AUTH-009',
      });
      expect(execute).not.toHaveBeenCalled();
    });

    it('falls back to a direct users.deletion_state lookup when the grace period is enabled', async () => {
      appConfig.auth.legacyTokenGraceEnabled = true;
      execute.mockResolvedValue([{ deletion_state: 'active' }]);
      const strategy = (await compile()).get(JwtStrategy);

      const result = await strategy.validate(legacyPayload);

      expect(result).toEqual({
        userId: 'user-uuid',
        email: 'test@example.com',
        type: 'user',
        language: 'en',
      });
      expect(execute).toHaveBeenCalledTimes(1);
    });

    it('still rejects a deleting user during the grace period', async () => {
      appConfig.auth.legacyTokenGraceEnabled = true;
      execute.mockResolvedValue([{ deletion_state: 'deletion_pending' }]);
      const strategy = (await compile()).get(JwtStrategy);

      await expect(strategy.validate(legacyPayload)).rejects.toMatchObject({
        code: 'AUTH-009',
      });
    });

    it('rejects when the user row no longer exists', async () => {
      appConfig.auth.legacyTokenGraceEnabled = true;
      execute.mockResolvedValue([]);
      const strategy = (await compile()).get(JwtStrategy);

      await expect(strategy.validate(legacyPayload)).rejects.toMatchObject({
        code: 'AUTH-009',
      });
    });
  });

  it('handles a null email gracefully', async () => {
    execute.mockResolvedValue([
      {
        revoked_at: null,
        expires_at: new Date(Date.now() + 60_000),
        deletion_state: 'active',
      },
    ]);
    const strategy = (await compile()).get(JwtStrategy);

    const result = await strategy.validate({
      sub: 'user-uuid',
      type: 'user',
      sid: 'session-1',
    });

    expect(result.email).toBeNull();
    expect(result.userId).toBe('user-uuid');
  });

  describe('rollback lever (AUTH_SESSION_ENFORCEMENT_ENABLED=false)', () => {
    const payload = {
      sub: 'user-uuid',
      email: 'test@example.com',
      type: 'user',
      language: 'en',
      sid: 'session-1',
    };

    beforeEach(() => {
      appConfig.accountDeletion.sessionEnforcementEnabled = false;
    });

    it('skips the session lookup so a rollback does not need a deploy', async () => {
      execute.mockResolvedValue([{ deletion_state: 'active' }]);
      const strategy = (await compile()).get(JwtStrategy);

      const result = await strategy.validate(payload);

      expect(result.userId).toBe('user-uuid');
      // One query for the account state, not the session join.
      const sql = String(execute.mock.calls[0][0]);
      expect(sql).not.toMatch(/auth_sessions/);
    });

    it('STILL refuses an account that is being deleted', async () => {
      // The whole point of the lever is to back out session enforcement, not
      // to re-open access to a deleted account. If turning it off restored a
      // deleting user's access, the rollback would be more dangerous than the
      // bug it works around.
      execute.mockResolvedValue([{ deletion_state: 'deletion_pending' }]);
      const strategy = (await compile()).get(JwtStrategy);

      await expect(strategy.validate(payload)).rejects.toBeInstanceOf(
        AppException,
      );
    });
  });
});
