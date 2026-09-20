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
    em = {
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

  describe('rotate()', () => {
    it('creates a new row copying family_id, sets rotated_from, and revokes the old row', async () => {
      const service = await buildService();
      const current = {
        id: 'session-old',
        userId: 'user-1',
        familyId: 'family-1',
        revokedAt: null,
        revokedReason: null,
      };
      const expiresAt = new Date('2026-11-01T00:00:00Z');

      const next = await service.rotate(current, 'new-raw-token', expiresAt);

      expect(em.create).toHaveBeenCalledWith(
        AuthSession,
        expect.objectContaining({
          userId: 'user-1',
          familyId: 'family-1',
          rotatedFrom: 'session-old',
          refreshTokenHash: sha256('new-raw-token'),
          expiresAt,
        }),
        expect.anything(),
      );
      expect(current.revokedAt).toBeInstanceOf(Date);
      expect(current.revokedReason).toBe('rotated');
      expect(next.familyId).toBe('family-1');
      expect(em.flush).toHaveBeenCalledTimes(1);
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
