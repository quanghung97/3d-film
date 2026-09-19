import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { createHash, randomUUID } from 'crypto';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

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

  /** Issues the FIRST session of a brand-new family (sign-in / legacy exchange). */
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

  /** Rotates `current`: new row copying `familyId`, `rotatedFrom` set, old row revoked. */
  async rotate(
    current: AuthSession,
    refreshToken: string,
    expiresAt: Date,
  ): Promise<AuthSession> {
    const next = this.em.create(
      AuthSession,
      {
        userId: current.userId,
        familyId: current.familyId,
        refreshTokenHash: this.hash(refreshToken),
        expiresAt,
        rotatedFrom: current.id,
      },
      { partial: true },
    );
    current.revokedAt = new Date();
    current.revokedReason = 'rotated';
    this.em.persist([next, current]);
    await this.em.flush();
    return next;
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
