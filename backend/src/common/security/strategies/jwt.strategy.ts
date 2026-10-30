import { Inject, Injectable } from '@nestjs/common';
import { PassportStrategy } from '@nestjs/passport';
import { ExtractJwt, Strategy } from 'passport-jwt';
import { ConfigService } from '@nestjs/config';
import { EntityManager } from '@mikro-orm/postgresql';
import type { Request } from 'express';

import { AppException } from '@common/exceptions';
import { Language } from '@common/enums';
import type { AppConfig } from '@/config/app.config';
import type { JwtPayload } from '../interfaces';

interface SessionRow {
  revoked_at: Date | string | null;
  expires_at: Date | string;
  deletion_state: string;
  language?: string;
}

interface LegacyUserRow {
  deletion_state: string;
  language?: string;
}

const ACTIVE = 'active';
const LANGUAGE_VALUES = Object.values(Language) as string[];

@Injectable()
export class JwtStrategy extends PassportStrategy(Strategy) {
  constructor(
    private configService: ConfigService,
    private readonly em: EntityManager,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {
    super({
      jwtFromRequest: ExtractJwt.fromAuthHeaderAsBearerToken() as (
        request: Request,
      ) => string | null,
      ignoreExpiration: false,
      secretOrKey: configService.get<string>('JWT_SECRET'),
    });
  }

  /**
   * The request is authenticated only when the session exists, is not
   * revoked, has not expired, and the joined user is `deletion_state =
   * 'active'` — see the api-contract reference §1. ONE indexed query joining
   * `auth_sessions` -> `users`; the guard must never issue a second query for
   * the user (a `findOne(User, ...)` would additionally be hidden by the
   * global softDelete filter for a `deletion_pending` row, turning this into
   * an incidental 404 instead of the required 401).
   *
   * There is no generation/version counter of any kind: a token is valid
   * because its session row is live, not because a number matches.
   */
  async validate(payload: JwtPayload) {
    // Rollback lever: back out session enforcement without a deploy. The
    // legacy path still checks deletion_state, so turning this off never
    // re-opens access to an account that is being deleted — it only stops
    // requiring a live session row.
    // Rollback lever: back out session enforcement without a deploy. Distinct
    // from the legacy-token grace below — this one applies to tokens that DO
    // carry a sid, so it is not gated by AUTH_LEGACY_TOKEN_GRACE_ENABLED.
    // Account state is still checked, so backing out never re-opens access to
    // an account being deleted.
    if (!this.config.accountDeletion?.sessionEnforcementEnabled) {
      return this.validateAccountOnly(payload);
    }

    if (!payload.sid) {
      return this.validateLegacy(payload);
    }

    const rows = await this.em.getConnection().execute<SessionRow[]>(
      `SELECT s.revoked_at, s.expires_at, u.deletion_state, u.language
         FROM auth_sessions s
         JOIN users u ON u.id = s.user_id
         WHERE s.id = ?`,
      [payload.sid],
    );
    const row = rows[0];
    if (
      !row ||
      row.revoked_at !== null ||
      new Date(row.expires_at).getTime() <= Date.now() ||
      row.deletion_state !== ACTIVE
    ) {
      throw new AppException('AUTH-009', 401);
    }

    return {
      userId: payload.sub,
      email: payload.email ?? null,
      type: payload.type,
      language: LANGUAGE_VALUES.includes(row.language ?? '')
        ? row.language
        : undefined,
      sid: payload.sid,
    };
  }

  /**
   * Bounded grace path for an access token minted before session enforcement
   * shipped (no `sid` claim) — api-contract reference §2. Gated by
   * `AUTH_LEGACY_TOKEN_GRACE_ENABLED`; strictly narrower than pre-cutover
   * behavior since it still rejects a deleting user.
   */
  private async validateLegacy(payload: JwtPayload) {
    if (!this.config.auth.legacyTokenGraceEnabled) {
      throw new AppException('AUTH-009', 401);
    }
    return this.validateAccountOnly(payload);
  }

  /**
   * Account-state check with no session requirement. Reached two ways: the
   * bounded legacy-token grace, and the session-enforcement rollback lever.
   * Both still refuse a user whose account is being deleted — that guarantee
   * does not depend on either flag.
   */
  private async validateAccountOnly(payload: JwtPayload) {
    const rows = await this.em
      .getConnection()
      .execute<
        LegacyUserRow[]
      >(`SELECT deletion_state, language FROM users WHERE id = ?`, [payload.sub]);
    const row = rows[0];
    if (!row || row.deletion_state !== ACTIVE) {
      throw new AppException('AUTH-009', 401);
    }

    return {
      userId: payload.sub,
      email: payload.email ?? null,
      type: payload.type,
      language: LANGUAGE_VALUES.includes(row.language ?? '')
        ? row.language
        : undefined,
    };
  }
}
