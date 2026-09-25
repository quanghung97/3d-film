import { Injectable } from '@nestjs/common';
import { AppException } from '@common/exceptions';
import { EntityManager } from '@mikro-orm/postgresql';
import { createHash, randomUUID } from 'crypto';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import { advisoryLockKeys } from '@common/sqs/helpers';
import { AuthSession, LegacyRefreshConsumption } from '../entities';

/**
 * Owns the `auth_sessions` / `legacy_refresh_consumptions` tables (permanent
 * account deletion, Task 2). Only a SHA-256 hash of a refresh token is ever
 * persisted — never the raw token.
 *
 * No generation/version-counter concept anywhere: revocation is the session
 * row itself (`revokedAt`/`revokedReason`); rotation creates a new row rather than
 * incrementing the old one. `familyId` is copied across every rotation so a
 * replayed (already-rotated) refresh token can revoke the whole chain with
 * one indexed `UPDATE ... WHERE family_id = ?` (see `revokeFamily`).
 */
@Injectable()
export class SessionService {
  constructor(
    private readonly em: EntityManager,
    @InjectPinoLogger(SessionService.name)
    private readonly logger: PinoLogger,
  ) {}

  private hash(token: string): Buffer {
    return createHash('sha256').update(token).digest();
  }

  /** Issues a new family for onboarding consent / one-time legacy exchange. */
  async issue(
    userId: string,
    refreshToken: string,
    expiresAt: Date,
  ): Promise<AuthSession> {
    const session = this.em.create(
      AuthSession,
      {
        userId,
        familyId: randomUUID(),
        refreshTokenHash: this.hash(refreshToken),
        expiresAt,
      },
      { partial: true },
    );
    this.em.persist(session);
    await this.em.flush();
    return session;
  }

  /** A login replaces all live sessions for this account, including on this installation. */
  async replaceForLogin(
    userId: string,
    refreshToken: string,
    expiresAt: Date,
    installationId?: string,
  ): Promise<AuthSession> {
    return this.em.transactional(async (tx) => {
      // Serialize concurrent logins for the same user so both cannot commit
      // independently with two live sessions. Hold the lock until commit.
      const [lockA, lockB] = advisoryLockKeys(`auth-login:${userId}`);
      await tx
        .getConnection()
        .execute(
          'select pg_advisory_xact_lock(?, ?)',
          [lockA, lockB],
          'all',
          tx.getTransactionContext(),
        );
      await tx.nativeUpdate(
        AuthSession,
        { userId, revokedAt: null },
        { revokedAt: new Date(), revokedReason: 'new_login' },
      );
      const session = tx.create(
        AuthSession,
        {
          userId,
          familyId: randomUUID(),
          installationId: installationId ?? null,
          refreshTokenHash: this.hash(refreshToken),
          expiresAt,
        },
        { partial: true },
      );
      tx.persist(session);
      await tx.flush();
      return session;
    });
  }

  /** Rotate only while the presented session is still live at the serialized write. */
  async rotate(
    current: AuthSession,
    refreshToken: string,
    expiresAt: Date,
  ): Promise<AuthSession> {
    return this.em.transactional(async (tx) => {
      // Both replacement and rotation hold this lock until commit. A refresh
      // read before login cannot revive that session after login revokes it.
      const [lockA, lockB] = advisoryLockKeys(`auth-login:${current.userId}`);
      await tx
        .getConnection()
        .execute(
          'select pg_advisory_xact_lock(?, ?)',
          [lockA, lockB],
          'all',
          tx.getTransactionContext(),
        );
      const changed = await tx.nativeUpdate(
        AuthSession,
        { id: current.id, revokedAt: null, expiresAt: { $gt: new Date() } },
        { revokedAt: new Date(), revokedReason: 'rotated' },
      );
      if (changed !== 1) throw new AppException('AUTH-006', 401);

      const next = tx.create(
        AuthSession,
        {
          userId: current.userId,
          familyId: current.familyId,
          installationId: current.installationId ?? null,
          refreshTokenHash: this.hash(refreshToken),
          expiresAt,
          rotatedFrom: current.id,
        },
        { partial: true },
      );
      tx.persist(next);
      await tx.flush();
      return next;
    });
  }

  async findByRefreshToken(refreshToken: string): Promise<AuthSession | null> {
    return this.em.findOne(AuthSession, {
      refreshTokenHash: this.hash(refreshToken),
    });
  }

  async findById(sessionId: string): Promise<AuthSession | null> {
    return this.em.findOne(AuthSession, { id: sessionId });
  }

  /** Revoke a single session (e.g. logout), only if not already revoked. */
  async revoke(sessionId: string, reason: string): Promise<void> {
    await this.em.nativeUpdate(
      AuthSession,
      { id: sessionId, revokedAt: null },
      { revokedAt: new Date(), revokedReason: reason },
    );
  }

  /**
   * Revoke every unrevoked row sharing `familyId` — one indexed statement,
   * never a `rotatedFrom` chain-walk. Used for refresh-token reuse detection.
   */
  async revokeFamily(familyId: string, reason: string): Promise<void> {
    this.logger.warn(
      { familyId, reason },
      'auth session family revoked (refresh reuse)',
    );
    await this.em.nativeUpdate(
      AuthSession,
      { familyId, revokedAt: null },
      { revokedAt: new Date(), revokedReason: reason },
    );
  }

  /**
   * Revoke every live session for the user — global (all-device) invalidation.
   * Matches the `SessionRevoker` collaborator port
   * (`@/modules/account-deletion/interfaces`) so the deletion flow can bind
   * this directly; accepts an optional transactional `EntityManager` so it can
   * participate in the deletion's own transaction.
   */
  async revokeAllForUser(userId: string, tx?: EntityManager): Promise<number> {
    const em = tx ?? this.em;
    return em.nativeUpdate(
      AuthSession,
      { userId, revokedAt: null },
      { revokedAt: new Date(), revokedReason: 'account_deletion' },
    );
  }

  /** One-time bridge ledger row recorded alongside the session it produced. */
  async recordLegacyConsumption(
    legacyToken: string,
    sessionId: string,
    expiresAt: Date,
  ): Promise<void> {
    const row = this.em.create(
      LegacyRefreshConsumption,
      {
        legacyTokenHash: this.hash(legacyToken),
        sessionId,
        consumedAt: new Date(),
        expiresAt,
      },
      { partial: true },
    );
    this.em.persist(row);
    await this.em.flush();
  }

  async findLegacyConsumption(
    legacyToken: string,
  ): Promise<LegacyRefreshConsumption | null> {
    return this.em.findOne(LegacyRefreshConsumption, {
      legacyTokenHash: this.hash(legacyToken),
    });
  }
}
