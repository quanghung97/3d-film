// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { EntityManager } from '@mikro-orm/postgresql';
import { createHash } from 'crypto';

import { SessionService } from '@/modules/auth/services/session.service';
import { AuthSession } from '@/modules/auth/entities';
import { LegacyRefreshConsumption } from '@/modules/auth/entities';
import { mockPinoLoggers } from '../../../config/logger-stub';

const sha256 = (value: string) => createHash('sha256').update(value).digest();

describe('SessionService', () => {
  let em: {
    create: jest.Mock;
    persist: jest.Mock;
    flush: jest.Mock;
    findOne: jest.Mock;
    nativeUpdate: jest.Mock;
  };

  const buildService = async () => {
    const moduleRef = await Test.createTestingModule({
      providers: [
        SessionService,
        { provide: EntityManager, useValue: em },
        ...mockPinoLoggers('SessionService'),
      ],
    }).compile();
    return moduleRef.get(SessionService);
  };

  beforeEach(() => {
    const connection = { execute: jest.fn().mockResolvedValue(undefined) };
    em = {
      transactional: jest.fn(async (callback) => callback(em)),
      getConnection: jest.fn(() => connection),
      getTransactionContext: jest.fn(),
      create: jest.fn((_entity: unknown, data: Record<string, unknown>) => ({
        ...data,
      })),
      persist: jest.fn(),
      flush: jest.fn(() => Promise.resolve()),
      findOne: jest.fn(),
      nativeUpdate: jest.fn(() => Promise.resolve(1)),
    };
  });

  describe('issue()', () => {
    it('creates a new session in a fresh family, storing only the hash of the refresh token', async () => {
      const service = await buildService();
      const expiresAt = new Date('2026-10-01T00:00:00Z');

      const session = await service.issue(
        'user-1',
        'raw-refresh-token',
        expiresAt,
      );

      expect(em.create).toHaveBeenCalledWith(
        AuthSession,
        expect.objectContaining({
          userId: 'user-1',
          expiresAt,
          refreshTokenHash: sha256('raw-refresh-token'),
        }),
        expect.anything(),
      );
      // The raw token must never be persisted anywhere.
      const [, createdData] = em.create.mock.calls[0];
      expect(createdData.refreshTokenHash).not.toEqual(
        Buffer.from('raw-refresh-token'),
      );
      expect(session.familyId).toEqual(expect.any(String));
      expect(em.flush).toHaveBeenCalledTimes(1);
    });

    it('generates a distinct family id per call (no two first-sessions share a family)', async () => {
      const service = await buildService();
      const s1 = await service.issue('user-1', 'token-a', new Date());
      const s2 = await service.issue('user-1', 'token-b', new Date());

      expect(s1.familyId).not.toBe(s2.familyId);
    });
  });

  describe('replaceForLogin()', () => {
    it('serializes on the user and atomically revokes all other live sessions before issuing the new installation session', async () => {
      const service = await buildService();
      const expiresAt = new Date('2026-11-01T00:00:00Z');
      const session = await service.replaceForLogin(
        'user-1',
        'new-token',
        expiresAt,
        'install-1',
      );

      expect(em.transactional).toHaveBeenCalledTimes(1);
      expect(em.getConnection().execute).toHaveBeenCalledWith(
        'select pg_advisory_xact_lock(?, ?)',
        expect.any(Array),
        'all',
        em.getTransactionContext(),
      );
      expect(em.nativeUpdate).toHaveBeenCalledWith(
        AuthSession,
        { userId: 'user-1', revokedAt: null },
        expect.objectContaining({ revokedReason: 'new_login' }),
      );
      expect(em.create).toHaveBeenCalledWith(
        AuthSession,
        expect.objectContaining({
          userId: 'user-1',
          installationId: 'install-1',
        }),
        expect.anything(),
      );
      expect(em.nativeUpdate.mock.invocationCallOrder[0]).toBeLessThan(
        em.create.mock.invocationCallOrder[0],
      );
      expect(session.installationId).toBe('install-1');
    });

    it('accepts older clients with no installation id and still replaces the account session', async () => {
      const service = await buildService();
      await service.replaceForLogin('user-1', 'new-token', new Date());
      expect(em.create).toHaveBeenCalledWith(
        AuthSession,
        expect.objectContaining({ installationId: null }),
        expect.anything(),
      );
    });

    it('never issues a session if revoking the prior sessions fails', async () => {
      em.nativeUpdate.mockRejectedValue(new Error('db update failed'));
      const service = await buildService();

      await expect(
        service.replaceForLogin('user-1', 'new-token', new Date(), 'install-1'),
      ).rejects.toThrow('db update failed');
      expect(em.create).not.toHaveBeenCalled();
    });
  });

  describe('rotate()', () => {
    it('creates a new row copying family_id, sets rotated_from, and revokes the old row', async () => {
      const service = await buildService();
      const current = {
        id: 'session-old',
        userId: 'user-1',
        familyId: 'family-1',
        revokedAt: null,
        revokedReason: null,
        installationId: 'install-1',
      };
      const expiresAt = new Date('2026-11-01T00:00:00Z');

      const next = await service.rotate(current, 'new-raw-token', expiresAt);

      expect(em.create).toHaveBeenCalledWith(
        AuthSession,
        expect.objectContaining({
          userId: 'user-1',
          familyId: 'family-1',
          rotatedFrom: 'session-old',
          installationId: 'install-1',
          refreshTokenHash: sha256('new-raw-token'),
          expiresAt,
        }),
        expect.anything(),
      );
      expect(em.transactional).toHaveBeenCalledTimes(1);
      expect(em.nativeUpdate).toHaveBeenCalledWith(
        AuthSession,
        {
          id: 'session-old',
          revokedAt: null,
          expiresAt: { $gt: expect.any(Date) },
        },
        expect.objectContaining({ revokedReason: 'rotated' }),
      );
      expect(em.getConnection().execute).toHaveBeenCalledWith(
        'select pg_advisory_xact_lock(?, ?)',
        expect.any(Array),
        'all',
        em.getTransactionContext(),
      );
      expect(em.nativeUpdate.mock.invocationCallOrder[0]).toBeLessThan(
        em.create.mock.invocationCallOrder[0],
      );
      expect(next.familyId).toBe('family-1');
      expect(em.flush).toHaveBeenCalledTimes(1);
    });

    it('uses the same per-user lock as login replacement', async () => {
      const service = await buildService();
      await service.replaceForLogin(
        'user-1',
        'login',
        new Date(Date.now() + 60_000),
      );
      const loginKeys = em.getConnection().execute.mock.calls[0][1];
      em.getConnection().execute.mockClear();

      await service.rotate(
        { id: 'session-old', userId: 'user-1', familyId: 'family-1' },
        'refresh',
        new Date(Date.now() + 60_000),
      );
      expect(em.getConnection().execute).toHaveBeenCalledWith(
        'select pg_advisory_xact_lock(?, ?)',
        loginKeys,
        'all',
        em.getTransactionContext(),
      );
    });

    it('does not create a new live session when login revoked the old one after it was read', async () => {
      em.nativeUpdate.mockResolvedValueOnce(0);
      const service = await buildService();

      await expect(
        service.rotate(
          { id: 'session-old', userId: 'user-1', familyId: 'family-1' },
          'refresh',
          new Date(Date.now() + 60_000),
        ),
      ).rejects.toMatchObject({ code: 'AUTH-006' });
      expect(em.create).not.toHaveBeenCalled();
      expect(em.flush).not.toHaveBeenCalled();
    });
  });

  describe('findByRefreshToken()', () => {
    it('looks up a session by the SHA-256 hash of the presented token', async () => {
      const row = { id: 'session-1' };
      em.findOne.mockResolvedValue(row);
      const service = await buildService();

      const result = await service.findByRefreshToken('presented-token');

      expect(em.findOne).toHaveBeenCalledWith(AuthSession, {
        refreshTokenHash: sha256('presented-token'),
      });
      expect(result).toBe(row);
    });
  });

  describe('revoke()', () => {
    it('marks a single session revoked with a reason, only if not already revoked', async () => {
      const service = await buildService();

      await service.revoke('session-1', 'logout');

      expect(em.nativeUpdate).toHaveBeenCalledWith(
        AuthSession,
        { id: 'session-1', revokedAt: null },
        expect.objectContaining({ revokedReason: 'logout' }),
      );
    });
  });

  describe('revokeFamily()', () => {
    it('revokes every unrevoked row in the family with one indexed UPDATE', async () => {
      const service = await buildService();

      await service.revokeFamily('family-1', 'refresh_reuse');

      expect(em.nativeUpdate).toHaveBeenCalledTimes(1);
      expect(em.nativeUpdate).toHaveBeenCalledWith(
        AuthSession,
        { familyId: 'family-1', revokedAt: null },
        expect.objectContaining({ revokedReason: 'refresh_reuse' }),
      );
    });
  });

  describe('revokeAllForUser()', () => {
    it('revokes every live session for the user and returns the count', async () => {
      em.nativeUpdate.mockResolvedValue(3);
      const service = await buildService();

      const count = await service.revokeAllForUser('user-1');

      expect(count).toBe(3);
      expect(em.nativeUpdate).toHaveBeenCalledWith(
        AuthSession,
        { userId: 'user-1', revokedAt: null },
        expect.anything(),
      );
    });

    it('runs against a caller-supplied transactional EntityManager when given', async () => {
      const tx = { nativeUpdate: jest.fn(() => Promise.resolve(2)) };
      const service = await buildService();

      const count = await service.revokeAllForUser('user-1', tx as never);

      expect(count).toBe(2);
      expect(tx.nativeUpdate).toHaveBeenCalledWith(
        AuthSession,
        { userId: 'user-1', revokedAt: null },
        expect.anything(),
      );
      expect(em.nativeUpdate).not.toHaveBeenCalled();
    });
  });

  describe('legacy bridge ledger', () => {
    it('recordLegacyConsumption stores only the hash of the legacy token', async () => {
      const service = await buildService();
      const expiresAt = new Date('2026-10-01T00:00:00Z');

      await service.recordLegacyConsumption(
        'legacy-raw-token',
        'session-new',
        expiresAt,
      );

      expect(em.create).toHaveBeenCalledWith(
        LegacyRefreshConsumption,
        expect.objectContaining({
          legacyTokenHash: sha256('legacy-raw-token'),
          sessionId: 'session-new',
          expiresAt,
        }),
        expect.anything(),
      );
      expect(em.flush).toHaveBeenCalledTimes(1);
    });

    it('findLegacyConsumption looks up by the hash of the presented legacy token', async () => {
      const row = { id: 'consumption-1', sessionId: 'session-new' };
      em.findOne.mockResolvedValue(row);
      const service = await buildService();

      const result = await service.findLegacyConsumption('legacy-raw-token');

      expect(em.findOne).toHaveBeenCalledWith(LegacyRefreshConsumption, {
        legacyTokenHash: sha256('legacy-raw-token'),
      });
      expect(result).toBe(row);
    });
  });
});
