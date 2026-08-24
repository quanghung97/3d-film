import { Inject, Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { UniqueConstraintViolationException } from '@mikro-orm/core';

import { TokenService } from '@common/security/services/token.service';
import { AppException } from '@common/exceptions';
import { NotificationType } from '@common/enums';
import type { AppConfig } from '@/config/app.config';
import { User } from '@/modules/users/entities/user.entity';
import { NotificationSetting } from '@/modules/users/entities/notification-setting.entity';
import { UserRole } from '@/modules/users/enums/user-role.enum';
import type { SocialAuthDto } from '../dto';
import type { SocialAuthResult } from '../interfaces';
import { SOFT_DELETE_WINDOW_MS } from '../constants';
import { SocialVerifierService } from './social-verifier.service';

/**
 * Mobile social sign-in. Verifies the provider token server-side, then
 * create-or-loads the USER atomically (new user also gets 2 NOTIFICATION_SETTING
 * rows). Returns the auth.md envelope with an issued JWT.
 */
@Injectable()
export class AuthService {
  constructor(
    private readonly verifier: SocialVerifierService,
    private readonly tokenService: TokenService,
    private readonly em: EntityManager,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {}

  async social(
    dto: SocialAuthDto,
    now: Date = new Date(),
  ): Promise<SocialAuthResult> {
    const identity = await this.verifier.verify(dto.provider, dto.id_token);
    const providerUserId = identity.providerUserId?.trim();
    if (!providerUserId) {
      throw new AppException('AUTH-005', 401);
    }
    const email = this.normalizeEmail(identity.email);

    const { user, isNewUser } = await this.em.transactional(async (tx) => {
      // Provider subject is the stable OAuth identity. Disable softDelete so a
      // soft-deleted row is returned and routed through the undelete branch below.
      const existing = await tx.findOne(
        User,
        { authProvider: dto.provider, providerUserId },
        { filters: { softDelete: false } },
      );

      if (existing) {
        let shouldFlush = false;
        if (email && !existing.email) {
          const emailOwner = await tx.findOne(
            User,
            { email },
            { filters: { softDelete: false } },
          );
          if (emailOwner && emailOwner.id !== existing.id) {
            throw new AppException('AUTH-002', 409);
          }
          existing.email = email;
          shouldFlush = true;
        }

        // Soft-deleted within the 30-day window → undelete (USER_DELETION_CANCELLED).
        if (existing.deletedAt) {
          const elapsed = now.getTime() - existing.deletedAt.getTime();
          if (elapsed <= SOFT_DELETE_WINDOW_MS) {
            existing.deletedAt = undefined;
            shouldFlush = true;
          }
        }

        // Refresh timezone when the client sends one that changed (travel / a
        // first-time value after registering without it). Only when explicitly
        // provided — never overwrite a stored zone with the omitted default.
        if (dto.timezone && dto.timezone !== existing.timezone) {
          existing.timezone = dto.timezone;
          shouldFlush = true;
        }

        // REQ-JOUR-001 forgot-pin-reauth: a successful re-auth clears any active
        // journal PIN lock so the user can set a new PIN via /journal/pin/reset.
        if (existing.journalPinLockedUntil) {
          existing.journalPinLockedUntil = undefined;
          shouldFlush = true;
        }

        if (shouldFlush) await tx.flush();
        return { user: existing, isNewUser: false };
      }

      if (email) {
        // Same email under a different provider identity → conflict (cannot auto-link).
        // Also disable softDelete so a soft-deleted cross-provider row is caught.
        const otherProvider = await tx.findOne(
          User,
          { email },
          { filters: { softDelete: false } },
        );
        if (otherProvider) {
          throw new AppException('AUTH-002', 409);
        }
      }

      // BEH-9: a first-login race (two concurrent requests for the same social
      // identity) can both pass the `existing` check above, then both try to
      // insert the same (authProvider, providerUserId) unique key. The loser
      // throws UniqueConstraintViolationException on flush — recover idempotently
      // by loading the now-existing row instead of surfacing a 500.
      try {
        const created = tx.create(
          User,
          {
            email,
            authProvider: dto.provider,
            providerUserId,
            language: dto.language,
            timezone: dto.timezone ?? 'UTC',
          },
          { partial: true },
        );

        // Flush the USER first so the DB-generated uuid PK is populated before the
        // NOTIFICATION_SETTING FKs reference it. Still one transaction → atomic.
        tx.persist(created);
        await tx.flush();

        const settings = [
          { type: NotificationType.INSPIRATIONAL, time: '07:00' },
          { type: NotificationType.PRACTICE_REMINDER, time: '20:00' },
        ].map((s) =>
          tx.create(
            NotificationSetting,
            { userId: created.id, type: s.type, time: s.time, enabled: true },
            { partial: true },
          ),
        );

        tx.persist(settings);
        await tx.flush();

        return { user: created, isNewUser: true };
      } catch (error) {
        if (error instanceof UniqueConstraintViolationException) {
          const loaded = await tx.findOne(
            User,
            { authProvider: dto.provider, providerUserId },
            { filters: { softDelete: false } },
          );
          if (loaded) {
            return { user: loaded, isNewUser: false };
          }
        }
        throw error;
      }
    });

    // A soft-deleted account past the undelete window cannot sign in (its
    // provider identity is scheduled for anonymization). Mirrors refresh().
    if (user.deletedAt) {
      throw new AppException('AUTH-006', 401);
    }

    // A brand-new user can never have completed onboarding.
    const hasCompletedOnboarding = isNewUser ? false : user.onboardingCompleted;

    const access_token = this.tokenService.generateToken({
      sub: user.id,
      email: user.email ?? null,
      type: this.deriveTokenType(user),
      language: user.language,
    });

    const refresh_token = this.tokenService.generateRefreshToken({
      sub: user.id,
    });

    return {
      access_token,
      refresh_token,
      token_type: 'Bearer',
      expires_in: this.config.jwt.expiresIn,
      user: {
        user_id: user.id,
        is_new_user: isNewUser,
        has_completed_onboarding: hasCompletedOnboarding,
        language: user.language,
      },
    };
  }

  /**
   * Exchange a valid refresh token for new access + refresh tokens.
   */
  async refresh(refreshToken: string): Promise<SocialAuthResult> {
    const payload = this.tokenService.verifyRefreshToken(refreshToken);
    if (!payload) {
      throw new AppException('AUTH-006', 401);
    }

    const user = await this.em.findOne(
      User,
      { id: payload.sub },
      { filters: { softDelete: false } },
    );
    if (!user || user.deletedAt) {
      throw new AppException('AUTH-006', 401);
    }

    // REQ-JOUR-001 forgot-pin-reauth: a successful re-auth (refresh) clears any
    // active journal PIN lock so the user can set a new PIN.
    if (user.journalPinLockedUntil) {
      user.journalPinLockedUntil = undefined;
      await this.em.flush();
    }

    const hasCompletedOnboarding = user.onboardingCompleted;

    const access_token = this.tokenService.generateToken({
      sub: user.id,
      email: user.email ?? null,
      type: this.deriveTokenType(user),
      language: user.language,
    });

    const new_refresh_token = this.tokenService.generateRefreshToken({
      sub: user.id,
    });

    return {
      access_token,
      refresh_token: new_refresh_token,
      token_type: 'Bearer',
      expires_in: this.config.jwt.expiresIn,
      user: {
        user_id: user.id,
        is_new_user: false,
        has_completed_onboarding: hasCompletedOnboarding,
        language: user.language,
      },
    };
  }

  /**
   * Derive the JWT `type` from the persisted `role`. Fail-closed: only an
   * explicit `admin` role yields `'admin'`; everything else is `'user'`.
   */
  private deriveTokenType(user: User): 'admin' | 'user' {
    return user.role === UserRole.ADMIN ? 'admin' : 'user';
  }

  private normalizeEmail(email?: string): string | null {
    const normalized = email?.trim().toLowerCase();
    return normalized ? normalized : null;
  }
}
