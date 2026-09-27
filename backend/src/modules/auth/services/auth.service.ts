import { Inject, Injectable, Optional } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { UniqueConstraintViolationException } from '@mikro-orm/core';
import ms from 'ms';

import { TokenService } from '@common/security/services/token.service';
import { AppException } from '@common/exceptions';
import { NotificationType } from '@common/enums';
import { advisoryLockKeys } from '@common/sqs/helpers';
import {
  ENTITLEMENT_READER,
  type EntitlementReader,
} from '@common/security/entitlement-reader';
import type { AppConfig } from '@/config/app.config';
import { User } from '@/modules/users/entities/user.entity';
import { UsersService } from '@/modules/users/services/users.service';
import { UserNameSource } from '@/modules/users/enums';
import { UserOAuthIdentity } from '@/modules/users/entities/user-oauth-identity.entity';
import { NotificationSetting } from '@/modules/users/entities/notification-setting.entity';
import { UserOnboarding } from '@/modules/onboarding/entities/user-onboarding.entity';
import { UserRole } from '@/modules/users/enums/user-role.enum';
import { AccountDeletionState } from '@/modules/account-deletion/enums';
import { QuotaIdentityService } from '@common/quota';
import type { AuthSession } from '../entities';
import type { SocialAuthDto, LinkProviderDto } from '../dto';
import type {
  SocialAuthResult,
  LinkProviderResult,
  UnlinkProviderResult,
  SocialIdentity,
  EntitlementSnapshot,
} from '../interfaces';
import type { SocialProvider } from '../enums';
import { SOFT_DELETE_WINDOW_MS } from '../constants';
import { SocialVerifierService } from './social-verifier.service';
import { ProviderCredentialService } from './provider-credential.service';
import { SessionService } from './session.service';

/** The per-provider columns we snapshot on `user_oauth_identities`. */
type IdentitySnapshot = Pick<
  UserOAuthIdentity,
  | 'email'
  | 'emailVerified'
  | 'displayName'
  | 'firstName'
  | 'lastName'
  | 'avatarUrl'
  | 'locale'
  | 'metadata'
  | 'lastUsedAt'
>;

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
    // Server-side sessions (permanent account deletion, Task 2) — issues,
    // rotates, and revokes auth_sessions rows. Required (not @Optional()):
    // buildSession()/refresh()/logout() cannot mint a valid `sid` without it.
    private readonly sessions: SessionService,
    private readonly em: EntityManager,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
    // REQ-AUTH-02: resolves the entitlement snapshot's `plan`. @Optional() —
    // same house pattern as OnboardingService/HomeService — so a test module
    // that omits ENTITLEMENT_READER still resolves (fails closed to 'free').
    @Optional()
    @Inject(ENTITLEMENT_READER)
    private readonly entitlement: EntitlementReader | null,
    private readonly users: UsersService,
    // @Optional() for the same reason as ENTITLEMENT_READER: a test module that
    // omits it still resolves, and capture is best-effort by design. The
    // explicit @Inject is required — a `| null` union erases the design:type
    // metadata Nest would otherwise use to resolve the class token.
    @Optional()
    @Inject(ProviderCredentialService)
    private readonly credentials: ProviderCredentialService | null,
    // Task 3/3c: resolves the quota subject each sign-in/link should own.
    // QuotaModule is @Global(), so this is always a real provider in the
    // running app; @Optional() only keeps unit tests that omit it (most of
    // this file's existing spec files) resolving without wiring it in.
    @Optional()
    @Inject(QuotaIdentityService)
    private readonly quotaIdentity: QuotaIdentityService | null,
  ) {}

  /**
   * Best-effort exchange of a sign-in authorization code for the provider
   * refresh token that revocation needs. Returns the snapshot columns to spread
   * onto the identity row, or `{}` when nothing was captured.
   *
   * Never throws: losing revocability for one identity is a real cost, but
   * failing the user's sign-in over it is a much larger one. The raw
   * authorization code is never persisted — only what it was exchanged for.
   */
  private async captureProviderCredential(
    provider: SocialProvider,
    authorizationCode: string | undefined,
    now: Date,
  ): Promise<{
    providerRefreshToken?: string;
    providerRefreshTokenCapturedAt?: Date;
  }> {
    if (!authorizationCode || !this.credentials) return {};
    try {
      const captured = await this.credentials.exchange(
        provider,
        authorizationCode,
      );
      if (!captured) return {};
      return {
        providerRefreshToken: captured.refreshToken,
        providerRefreshTokenCapturedAt: now,
      };
    } catch {
      // ProviderCredentialService already degrades internally; this guard keeps
      // sign-in safe even if that ever stops being true.
      return {};
    }
  }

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

    // Exchanged BEFORE the transaction opens: this is a provider round trip and
    // must never hold a DB transaction open for its duration.
    const credential = await this.captureProviderCredential(
      dto.provider,
      dto.authorization_code,
      now,
    );

    const { user, isNewUser } = await this.em.transactional(async (tx) => {
      // 1) This exact (provider, subject) identity already exists → same USER.
      const existingIdentity = await tx.findOne(
        UserOAuthIdentity,
        { provider: dto.provider, providerUserId },
        { filters: { softDelete: false } },
      );

      if (existingIdentity) {
        const owner = await tx.findOne(
          User,
          { id: existingIdentity.userId },
          { filters: { softDelete: false } },
        );
        // Owner gone (shouldn't happen — identities are never orphaned) → fall
        // through to create a fresh account below.
        if (owner) {
          let shouldFlush = false;

          // Permanent deletion sets BOTH deletionState and deletedAt (the
          // latter so the global softDelete filter hides the account during
          // purge). So `deletedAt` alone can no longer mean "restorable" —
          // only an account still in ACTIVE was soft-deleted under the legacy
          // promise. Without this check, signing in would resurrect an account
          // the user was told was permanently gone.
          // Absent counts as legacy: rows written before the deletion_state
          // column existed carry NULL, and only an EXPLICIT non-active state
          // means "permanently deleted". Defaulting the other way would strand
          // every genuinely restorable pre-migration account.
          const isLegacySoftDelete =
            !owner.deletionState ||
            owner.deletionState === AccountDeletionState.ACTIVE;
          const withinWindow =
            !!owner.deletedAt &&
            isLegacySoftDelete &&
            now.getTime() - owner.deletedAt.getTime() <= SOFT_DELETE_WINDOW_MS;
          const willServe = !owner.deletedAt || withinWindow;

          // A past-window soft-deleted account is rejected after the transaction
          // (AUTH-006), so we must not write to it at all. Only within-window
          // (restored) and active accounts are served — backfill them.
          if (willServe) {
            // Backfill email when missing — but refuse if a DIFFERENT user already
            // owns it, keeping one-email-per-account where possible.
            if (email && !owner.email) {
              const emailOwner = await tx.findOne(
                User,
                { email },
                { filters: { softDelete: false } },
              );
              if (emailOwner && emailOwner.id !== owner.id) {
                throw new AppException('AUTH-002', 409);
              }
              owner.email = email;
              shouldFlush = true;
            }

            // Backfill the USER's display name / avatar from the provider when
            // missing. Apple only emits name/email on the FIRST authorization, so
            // this is the durable place we keep them.
            const providerName = this.deriveName(identity, dto.full_name);
            const providerAvatar = identity.avatarUrl ?? null;
            const onboarding =
              providerName && !owner.name
                ? await tx.findOne(UserOnboarding, { userId: owner.id })
                : null;
            if (
              providerName &&
              !owner.name &&
              !onboarding?.profileSubmittedAt
            ) {
              owner.name = providerName;
              owner.nameSource = UserNameSource.SOCIAL_DEFAULT;
              shouldFlush = true;
            }
            if (providerAvatar && !owner.avatarUrl) {
              owner.avatarUrl = providerAvatar;
              shouldFlush = true;
            }

            // Refresh the persisted identity snapshot: keep the per-provider
            // display name / avatar current across re-auths.
            const refreshed = this.backfillIdentity(existingIdentity, identity);
            if (refreshed) shouldFlush = true;

            // Refresh timezone when the client sends one that changed (travel / a
            // first-time value after registering without it). Only when explicitly
            // provided — never overwrite a stored zone with the omitted default.
            if (dto.timezone && dto.timezone !== owner.timezone) {
              owner.timezone = dto.timezone;
              shouldFlush = true;
            }

            // REQ-JOUR-001 forgot-pin-reauth: a successful re-auth clears any
            // active journal PIN lock so the user can set a new PIN.
            if (owner.journalPinLockedUntil) {
              owner.journalPinLockedUntil = undefined;
              shouldFlush = true;
            }

            // …and stamps the proof-of-reauth that JournalService.resetPin()
            // consumes one-shot. This branch has just re-verified a live IdP
            // id_token, which is exactly the freshness resetPin() needs before
            // it will overwrite a PIN without the old one. Written on every
            // successful social re-auth, not only when a lock was cleared —
            // forgetting the PIN does not require having been locked out.
            owner.journalReauthAt = now;
            shouldFlush = true;

            // Stamp lastUsedAt on every legitimate re-auth.
            existingIdentity.lastUsedAt = now;
            shouldFlush = true;

            // Refresh the revocation credential on re-auth. This is how the
            // historical gap closes: identities that predate capture become
            // revocable the next time their owner signs in. Only overwrite when
            // we actually captured something — a failed exchange must never
            // erase a credential we already hold.
            if (credential.providerRefreshToken) {
              existingIdentity.providerRefreshToken =
                credential.providerRefreshToken;
              existingIdentity.providerRefreshTokenCapturedAt =
                credential.providerRefreshTokenCapturedAt;
            }

            // Task 3/3c: opportunistically resolve/backfill the quota
            // subject on every active sign-in — covers accounts that predate
            // this wiring, converging without a separate migration batch.
            if (this.quotaIdentity) {
              const subjectId = await this.quotaIdentity.linkAccount(
                tx,
                owner,
                dto.provider,
                providerUserId,
                now,
              );
              if (owner.quotaSubjectId !== subjectId) {
                owner.quotaSubjectId = subjectId;
                shouldFlush = true;
              }
            }
          }

          // LEGACY soft-delete within the 30-day window → undelete
          // (USER_DELETION_CANCELLED). Guarded on deletionState: a permanent
          // deletion also carries `deletedAt`, and must never be undone here.
          // This branch is removed entirely once the last legacy window has
          // elapsed (plan Task 13).
          if (owner.deletedAt && isLegacySoftDelete) {
            const elapsed = now.getTime() - owner.deletedAt.getTime();
            if (elapsed <= SOFT_DELETE_WINDOW_MS) {
              owner.deletedAt = undefined;
              shouldFlush = true;
            }
          }

          if (shouldFlush) await tx.flush();
          return { user: owner, isNewUser: false };
        }
      }

      // 2) Same email under a DIFFERENT provider identity → refuse. Auto-merging
      // by email is an account-takeover risk: anyone who controls the same inbox
      // at a provider could hijack a verified owner's account. The (provider,
      // subject) identity — not the email — is the source of truth for "same
      // account". We tell the client to sign in to the existing account and link
      // this provider there (link-account flow) instead of silently merging.
      if (email) {
        const owner = await tx.findOne(
          User,
          { email },
          { filters: { softDelete: false } },
        );
        if (owner) {
          // A soft-deleted (or anonymized) account is only restorable inside the
          // 30-day window, so refuse with AUTH-006 — mirroring refresh().
          if (owner.deletedAt) {
            throw new AppException('AUTH-006', 401);
          }
          throw new AppException('AUTH-002', 409);
        }
      }

      // 3) Brand-new USER + its first provider identity.
      // BEH-9: a first-login race (two concurrent requests for the same social
      // identity) can both pass the checks above, then both try to insert the
      // same (provider, provider_user_id) unique key. The loser throws
      // UniqueConstraintViolationException on flush — recover idempotently by
      // loading the now-existing identity instead of surfacing a 500.
      try {
        const providerName = this.deriveName(identity, dto.full_name);
        const created = tx.create(
          User,
          {
            email,
            language: dto.language,
            timezone: dto.timezone ?? 'UTC',
            name: providerName,
            nameSource: providerName
              ? UserNameSource.SOCIAL_DEFAULT
              : undefined,
            avatarUrl: identity.avatarUrl ?? null,
          },
          { partial: true },
        );

        // Flush the USER first so the DB-generated uuid PK is populated before the
        // NOTIFICATION_SETTING/UserOAuthIdentity FKs reference it. Still one
        // transaction → atomic.
        tx.persist(created);
        await tx.flush();

        // Task 3/3c: resolve this brand-new account's quota subject — the
        // carryover mechanism behind delete → re-register → same quota.
        if (this.quotaIdentity) {
          created.quotaSubjectId = await this.quotaIdentity.linkAccount(
            tx,
            created,
            dto.provider,
            providerUserId,
            now,
          );
        }

        // MED/perf: NOTIFICATION_SETTING rows and the identity row both only
        // need `created.id` (already in memory after the flush above) — no
        // later insert needs a DB-generated value from the other, so they
        // persist + flush together as a single second write instead of two.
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

        const identityRow = tx.create(
          UserOAuthIdentity,
          {
            userId: created.id,
            provider: dto.provider,
            providerUserId,
            ...this.snapshotIdentity(identity, now),
            ...credential,
          },
          { partial: true },
        );

        tx.persist([...settings, identityRow]);
        await tx.flush();

        return { user: created, isNewUser: true };
      } catch (error) {
        if (error instanceof UniqueConstraintViolationException) {
          const loaded = await tx.findOne(
            UserOAuthIdentity,
            { provider: dto.provider, providerUserId },
            { filters: { softDelete: false } },
          );
          if (loaded) {
            const loadedUser = await tx.findOne(
              User,
              { id: loaded.userId },
              { filters: { softDelete: false } },
            );
            if (loadedUser) return { user: loadedUser, isNewUser: false };
          }
        }
        throw error;
      }
    });

    // A soft-deleted account is only restorable inside the 30-day window
    // (cleared in the transaction above). Past that window `user.deletedAt`
    // stays set, so sign-in must be refused here — mirroring `refresh()` —
    // otherwise a logically-deleted account could be re-activated through a
    // social provider and issued a JWT.
    // A purge still in flight is a DIFFERENT situation from "deleted": the
    // identity becomes usable again once it finishes, at which point it creates
    // a brand-new account. AUTH-006 reads as final and would invite the user to
    // abandon an identity that is about to work, so say "in progress" instead.
    // Checked BEFORE deletedAt, since permanent deletion sets both.
    if (
      user.deletionState &&
      user.deletionState !== AccountDeletionState.ACTIVE
    ) {
      throw new AppException('AUTH-011', 409);
    }

    if (user.deletedAt) {
      throw new AppException('AUTH-006', 401);
    }

    const refresh_token = this.tokenService.generateRefreshToken({
      sub: user.id,
    });
    const session = await this.sessions.replaceForLogin(
      user.id,
      refresh_token,
      this.refreshExpiresAt(new Date()),
      dto.installationId,
    );
    return this.issueEnvelope(user, isNewUser, session, refresh_token);
  }

  /**
   * Exchange a refresh token for new access + refresh tokens.
   *
   * Server-side sessions (permanent account deletion, Task 2): a session-
   * backed token is looked up by the hash of the presented token, then
   * either rotated (live) or treated as reuse (already-rotated/revoked — the
   * whole family is killed, AUTH-010). A token with no matching session row
   * falls back to the one-time legacy bridge — see `refreshLegacyToken`.
   */
  async refresh(refreshToken: string): Promise<SocialAuthResult> {
    const session = await this.sessions.findByRefreshToken(refreshToken);
    if (session) {
      return this.rotateSession(session);
    }
    return this.refreshLegacyToken(refreshToken);
  }

  private async rotateSession(session: AuthSession): Promise<SocialAuthResult> {
    if (session.revokedAt) {
      // Replaying an already-rotated (or already-revoked) refresh token is
      // reuse — a pre-cutover token has no legitimate reason to be presented
      // twice. Kill the whole family with one indexed statement.
      await this.sessions.revokeFamily(session.familyId, 'refresh_reuse');
      throw new AppException('AUTH-010', 401);
    }
    if (session.expiresAt.getTime() <= Date.now()) {
      throw new AppException('AUTH-006', 401);
    }

    const user = await this.em.findOne(
      User,
      { id: session.userId },
      { filters: { softDelete: false } },
    );
    if (!user || user.deletedAt) {
      throw new AppException('AUTH-006', 401);
    }

    // SEC: do NOT clear journalPinLockedUntil here. refresh() only proves
    // possession of a long-lived (30d) refresh token — sent silently by the
    // mobile client on every app launch — not a genuine re-authentication.
    // Clearing the lock on a bare refresh would let an attacker holding a
    // stolen refresh token repeatedly reset the 3-hour journal PIN lockout and
    // brute-force the PIN. Only social() (which re-verifies a fresh IdP
    // id_token) may clear this lock — see REQ-JOUR-001 there.

    const refresh_token = this.tokenService.generateRefreshToken({
      sub: user.id,
    });
    const next = await this.sessions.rotate(
      session,
      refresh_token,
      this.refreshExpiresAt(new Date()),
    );
    return this.issueEnvelope(user, false, next, refresh_token);
  }

  /**
   * One-time migration bridge for a pre-`auth_sessions` refresh token
   * (api-contract reference §3). A valid legacy token presented inside
   * `AUTH_LEGACY_BRIDGE_UNTIL` is exchanged ONCE into a fresh session (new
   * family); the hash is recorded so a replay can revoke that family
   * (AUTH-010). Outside the window, or for an unrecognized token, exchange is
   * simply refused (AUTH-006) — no row is ever created for an invalid token.
   */
  private async refreshLegacyToken(
    refreshToken: string,
  ): Promise<SocialAuthResult> {
    const consumed = await this.sessions.findLegacyConsumption(refreshToken);
    if (consumed) {
      const priorSession = await this.sessions.findById(consumed.sessionId);
      if (priorSession) {
        await this.sessions.revokeFamily(
          priorSession.familyId,
          'refresh_reuse',
        );
      }
      throw new AppException('AUTH-010', 401);
    }

    const bridgeUntil = this.config.auth.legacyBridgeUntil;
    const withinBridgeWindow =
      !!bridgeUntil && Date.now() <= bridgeUntil.getTime();
    if (!withinBridgeWindow) {
      throw new AppException('AUTH-006', 401);
    }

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

    const expiresAt = this.refreshExpiresAt(new Date());
    const newRefreshToken = this.tokenService.generateRefreshToken({
      sub: user.id,
    });
    const session = await this.sessions.issue(
      user.id,
      newRefreshToken,
      expiresAt,
    );
    await this.sessions.recordLegacyConsumption(
      refreshToken,
      session.id,
      expiresAt,
    );

    return this.issueEnvelope(user, false, session, newRefreshToken);
  }

  /**
   * Revoke the calling session (permanent account deletion, Task 2). No-ops
   * when the access token carries no `sid` (legacy grace period) — there is
   * no session row to revoke.
   */
  async logout(sid?: string): Promise<void> {
    if (!sid) return;
    await this.sessions.revoke(sid, 'logout');
  }

  /**
   * Issue a normal full-scope session after a completed onboarding transaction.
   */
  async issueSession(userId: string): Promise<SocialAuthResult> {
    const user = await this.em.findOne(
      User,
      { id: userId },
      { filters: { softDelete: false } },
    );
    if (!user || user.deletedAt) {
      throw new AppException('AUTH-006', 401);
    }

    return this.buildSession(user, false);
  }

  /**
   * Link an additional social provider to the already-signed-in account.
   *
   * The (provider, subject) identity — not the email — is the source of truth
   * for "same account", matching `social()`. We refuse to link a provider that
   * is already tied to a different account (AUTH-007) or whose email is claimed
   * by a different account (AUTH-002, mirroring social()'s takeover guard).
   *
   * Email handling: case 1 — the provider's email equals the current account's
   * email → just link. Case 2 — a different email → adopt it only if the
   * account has no email yet ("accept the first email"); never overwrite an
   * existing account email.
   */
  async link(
    currentUserId: string,
    dto: LinkProviderDto,
  ): Promise<LinkProviderResult> {
    const identity = await this.verifier.verify(dto.provider, dto.id_token);
    const providerUserId = identity.providerUserId?.trim();
    if (!providerUserId) {
      throw new AppException('AUTH-005', 401);
    }

    const { alreadyLinked } = await this.em.transactional(async (tx) => {
      // Already linked to THIS user → idempotent success (no duplicate row).
      const existing = await tx.findOne(
        UserOAuthIdentity,
        { provider: dto.provider, providerUserId },
        { filters: { softDelete: false } },
      );
      if (existing) {
        const owner = await tx.findOne(
          User,
          { id: existing.userId },
          { filters: { softDelete: false } },
        );
        if (owner?.id === currentUserId) {
          // A soft-deleted account is rejected (AUTH-006) like social()/refresh(),
          // rather than idempotently reporting an already-linked provider.
          if (owner.deletedAt) throw new AppException('AUTH-006', 401);
          return { alreadyLinked: true };
        }
        // Owned by a different account → refuse (can't steal another's identity).
        if (owner) throw new AppException('AUTH-007', 409);
        // Owner gone (anonymized) → fall through and (re)link below.
      }

      const email = this.normalizeEmail(identity.email);

      // Email already owned by a DIFFERENT account → refuse. Mirrors social()'s
      // AUTH-002 takeover protection: linking a provider whose email is claimed
      // by another account would create a duplicate-email inconsistency.
      if (email) {
        const emailOwner = await tx.findOne(
          User,
          { email },
          { filters: { softDelete: false } },
        );
        if (emailOwner && emailOwner.id !== currentUserId) {
          throw new AppException('AUTH-002', 409);
        }
      }

      const current = await tx.findOne(
        User,
        { id: currentUserId },
        { filters: { softDelete: false } },
      );
      if (!current || current.deletedAt)
        throw new AppException('AUTH-006', 401); // account gone or soft-deleted

      // Backfill the USER's display name / avatar from the linked provider when
      // missing — same source of truth as social()'s Case 1.
      const providerName = this.deriveName(identity);
      const providerAvatar = identity.avatarUrl ?? null;
      const onboarding =
        providerName && !current.name
          ? await tx.findOne(UserOnboarding, { userId: current.id })
          : null;
      if (providerName && !current.name && !onboarding?.profileSubmittedAt) {
        current.name = providerName;
        current.nameSource = UserNameSource.SOCIAL_DEFAULT;
      }
      if (providerAvatar && !current.avatarUrl) {
        current.avatarUrl = providerAvatar;
      }

      // Case 2: a DIFFERENT email — adopt it only if the account has none yet
      // ("accept the first email"). Never overwrite an existing account email.
      if (email && !current.email) {
        current.email = email;
      }
      if (providerName || providerAvatar || email) {
        await tx.flush();
      }

      // Task 3/3c: every linked provider maps to the SAME quota subject the
      // account already owns (or the one it adopts/merges into here).
      if (this.quotaIdentity) {
        const subjectId = await this.quotaIdentity.linkAccount(
          tx,
          current,
          dto.provider,
          providerUserId,
        );
        if (current.quotaSubjectId !== subjectId) {
          current.quotaSubjectId = subjectId;
        }
      }

      tx.create(
        UserOAuthIdentity,
        {
          userId: currentUserId,
          provider: dto.provider,
          providerUserId,
          ...this.snapshotIdentity(identity, new Date()),
        },
        { partial: true },
      );
      await tx.flush();
      return { alreadyLinked: false };
    });

    return {
      provider: dto.provider,
      provider_user_id: providerUserId,
      already_linked: alreadyLinked,
    };
  }

  /**
   * Unlink a social provider from the signed-in account. Hard-deletes the
   * identity row (not a soft delete) so the (provider, subject) can later be
   * linked to another account if the user wants. Refuses to remove the
   * account's last sign-in method (AUTH-008).
   */
  async unlink(
    currentUserId: string,
    provider: SocialProvider,
  ): Promise<UnlinkProviderResult> {
    // HIGH-02: the count-check and the delete used to run outside any lock, so
    // two concurrent unlink() calls for different providers could both read
    // "≥2 identities left" before either delete landed, then both proceed —
    // orphaning the account. Serialize per-user with a transactional advisory
    // lock so a losing concurrent call re-counts AFTER the winner's delete
    // has committed, not before.
    await this.em.transactional(async (tx) => {
      const [lockA, lockB] = advisoryLockKeys(`auth-unlink:${currentUserId}`);
      await tx
        .getConnection()
        .execute(
          'select pg_advisory_xact_lock(?, ?)',
          [lockA, lockB],
          'all',
          tx.getTransactionContext(),
        );

      const linkedCount = await tx.count(
        UserOAuthIdentity,
        { userId: currentUserId },
        { filters: { softDelete: false } },
      );
      // Refuse to remove the account's last sign-in method.
      if (linkedCount <= 1) {
        throw new AppException('AUTH-008', 409);
      }
      // Hard delete — physically remove the identity row (not a soft delete).
      await tx.nativeDelete(UserOAuthIdentity, {
        userId: currentUserId,
        provider,
      });
    });
    return { provider, unlinked: true };
  }

  /**
   * Derive the JWT `type` from the persisted `role`. Fail-closed: only an
   * explicit `admin` role yields `'admin'`; everything else is `'user'`.
   */
  private deriveTokenType(user: User): 'admin' | 'user' {
    return user.role === UserRole.ADMIN ? 'admin' : 'user';
  }

  /**
   * Issues a session after onboarding consent. Social sign-in uses
   * replaceForLogin() instead. `sid` carries the new session's id — no
   * version/generation claim of any kind.
   */
  private async buildSession(
    user: User,
    isNewUser: boolean,
    now: Date = new Date(),
  ): Promise<SocialAuthResult> {
    const refresh_token = this.tokenService.generateRefreshToken({
      sub: user.id,
    });
    const session = await this.sessions.issue(
      user.id,
      refresh_token,
      this.refreshExpiresAt(now),
    );
    return this.issueEnvelope(user, isNewUser, session, refresh_token);
  }

  /** Shared envelope builder for a session that already has an id. */
  private async issueEnvelope(
    user: User,
    isNewUser: boolean,
    session: AuthSession,
    refresh_token: string,
  ): Promise<SocialAuthResult> {
    const canonicalUser = await this.users.getCanonicalSnapshot(user.id);
    const access_token = this.tokenService.generateToken({
      sub: user.id,
      email: user.email ?? null,
      type: this.deriveTokenType(user),
      language: user.language,
      sid: session.id,
    });

    return {
      access_token,
      refresh_token,
      token_type: 'Bearer',
      expires_in: this.config.jwt.expiresIn,
      user: { ...canonicalUser, is_new_user: isNewUser },
      entitlement: await this.buildEntitlementSnapshot(user),
    };
  }

  /** The refresh token's natural expiry — matches `refreshTokenTtl` (default 30d). */
  private refreshExpiresAt(now: Date): Date {
    const ttl = this.config.jwt.refreshTokenTtl ?? '30d';
    return new Date(now.getTime() + ms(ttl as ms.StringValue));
  }

  private normalizeEmail(email?: string): string | null {
    const normalized = email?.trim().toLowerCase();
    return normalized ? normalized : null;
  }

  /**
   * REQ-AUTH-02 — the entitlement snapshot returned alongside social()/
   * refresh()'s auth envelope. `plan` is resolved via the same
   * `EntitlementReader` port used by every other quota/tier check
   * (HIGH-28's canonical resolver); falls back to 'free' when the reader is
   * absent (@Optional()) or resolution fails closed.
   */
  private async buildEntitlementSnapshot(
    user: User,
  ): Promise<EntitlementSnapshot> {
    const plan = (await this.entitlement?.getTier(user.id)) ?? 'free';
    return {
      plan,
      preferred_interpretation_style: user.preferredInterpretationStyle,
      preferred_interpretation_length: user.preferredInterpretationLength,
      aha_consumed: user.ahaConsumed,
    };
  }

  /**
   * Build the per-provider snapshot persisted on the `user_oauth_identities`
   * row from the freshly verified identity. Captured at link / sign-in time
   * because some providers (Apple) only hand over name / email on the FIRST
   * authorization and never again. `lastUsedAt` is stamped on every write.
   *
   * Narrowed to just the snapshot columns (excludes BaseEntity timestamps) so
   * it can be spread into `tx.create` without clashing on `createdAt`/`updatedAt`.
   */
  private snapshotIdentity(
    identity: SocialIdentity,
    now: Date,
  ): IdentitySnapshot {
    return {
      email: identity.email ?? null,
      emailVerified: identity.emailVerified ?? null,
      displayName: identity.displayName ?? null,
      firstName: identity.firstName ?? null,
      lastName: identity.lastName ?? null,
      avatarUrl: identity.avatarUrl ?? null,
      locale: identity.locale ?? null,
      metadata: identity.metadata ?? null,
      lastUsedAt: now,
    };
  }

  /**
   * Derive a display name for the USER from the provider identity: prefer the
   * provider's display name, then "first last".
   *
   * [fallback] is the client-supplied `full_name` and is consulted LAST, only
   * when the verified identity carries no name — Apple omits the name on every
   * authorization after the first, and never puts it in the identity token.
   * Being unverified input it can only fill a gap, never override a
   * provider-attested value.
   */
  private deriveName(
    identity: SocialIdentity,
    fallback?: string,
  ): string | null {
    if (identity.displayName) return identity.displayName;
    const parts = [identity.firstName, identity.lastName].filter(Boolean);
    if (parts.length) return parts.join(' ');
    const trimmed = fallback?.trim();
    return trimmed ? trimmed : null;
  }

  /**
   * Backfill null fields on an existing identity row from a fresh verification.
   * `lastUsedAt` is left to the caller (it is stamped on every legitimate
   * re-auth, but must be skipped for a logically-deleted account we reject).
   * Returns true if any snapshot field was filled (so the caller flushes).
   */
  private backfillIdentity(
    row: UserOAuthIdentity,
    identity: SocialIdentity,
  ): boolean {
    let changed = false;
    const missing = (current: unknown, next: unknown): boolean =>
      (current === null || current === undefined) && next != null;

    if (missing(row.email, identity.email)) {
      row.email = identity.email ?? null;
      changed = true;
    }
    if (missing(row.emailVerified, identity.emailVerified)) {
      row.emailVerified = identity.emailVerified ?? null;
      changed = true;
    }
    if (missing(row.displayName, identity.displayName)) {
      row.displayName = identity.displayName ?? null;
      changed = true;
    }
    if (missing(row.firstName, identity.firstName)) {
      row.firstName = identity.firstName ?? null;
      changed = true;
    }
    if (missing(row.lastName, identity.lastName)) {
      row.lastName = identity.lastName ?? null;
      changed = true;
    }
    if (missing(row.avatarUrl, identity.avatarUrl)) {
      row.avatarUrl = identity.avatarUrl ?? null;
      changed = true;
    }
    if (missing(row.locale, identity.locale)) {
      row.locale = identity.locale ?? null;
      changed = true;
    }
    if (missing(row.metadata, identity.metadata)) {
      row.metadata = identity.metadata ?? null;
      changed = true;
    }
    return changed;
  }
}
