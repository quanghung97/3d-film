import { Injectable } from '@nestjs/common';
import type { EntityManager } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import { UserOAuthIdentity } from '@/modules/users/entities/user-oauth-identity.entity';
import { ProviderRevocationJob } from '../entities/provider-revocation-job.entity';

/** Bounded retry policy for a provider that keeps refusing. */
export const REVOCATION_MAX_ATTEMPTS = 5;
export const REVOCATION_TTL_DAYS = 7;

/**
 * Copies the Apple credential OUT of `user_oauth_identities` into a standalone
 * revocation job, inside the same transaction that accepts the deletion.
 *
 * Why here and not later: the purge deletes the identity row, and with it the
 * only stored refresh token. A revocation attempted after that point has
 * nothing to present to Apple — retry would be impossible by construction. So
 * the credential moves to a record that deliberately outlives the account,
 * carrying no userId and no provider subject.
 *
 * Apple only. App Store Review Guideline 5.1.1(v) obliges revoking a Sign in
 * with Apple grant on deletion; Google and Facebook carry no equivalent
 * requirement, so their grants are left alone rather than stored for nothing.
 *
 * Never throws. Losing revocability is a real cost, but blocking a user's
 * account deletion because a table read failed is a larger one.
 */
@Injectable()
export class RevocationEnqueueService {
  constructor(
    @InjectPinoLogger(RevocationEnqueueService.name)
    private readonly logger: PinoLogger,
  ) {}

  /** @returns how many revocation jobs were created. */
  async enqueueForUser(
    tx: EntityManager,
    userId: string,
    deletionRequestId: string,
    now: Date = new Date(),
  ): Promise<number> {
    try {
      const identities = await tx.find(
        UserOAuthIdentity,
        { userId },
        { filters: { softDelete: false } },
      );

      const revocable = identities.filter(
        (identity) =>
          identity.provider === 'apple' &&
          typeof identity.providerRefreshToken === 'string' &&
          identity.providerRefreshToken.length > 0,
      );

      if (revocable.length === 0) {
        // Normal for any identity that signed in before capture shipped: it
        // has no token and never will. Logged so the size of that historical
        // gap stays visible as it shrinks.
        this.logger.debug(
          `no revocable apple identity for deletion request ${deletionRequestId}`,
        );
        return 0;
      }

      for (const identity of revocable) {
        const job = tx.create(
          ProviderRevocationJob,
          {
            deletionRequestId,
            provider: identity.provider,
            providerRefreshToken: identity.providerRefreshToken as string,
            state: 'pending',
            attempts: 0,
            nextAttemptAt: now,
            expiresAt: new Date(
              now.getTime() + REVOCATION_TTL_DAYS * 24 * 60 * 60 * 1000,
            ),
          },
          { partial: true },
        );
        tx.persist(job);
      }

      return revocable.length;
    } catch (err) {
      this.logger.error(
        `could not enqueue provider revocation for request ${deletionRequestId}: ${
          err instanceof Error ? err.message : String(err)
        }`,
      );
      return 0;
    }
  }
}
