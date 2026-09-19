import { Injectable } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { EntityManager } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import { ProviderCredentialService } from '@/modules/auth/services/provider-credential.service';
import { ProviderRevocationJob } from '../entities/provider-revocation-job.entity';
import { REVOCATION_MAX_ATTEMPTS } from '../services/revocation-enqueue.service';

/** How many jobs one tick handles. Keeps a backlog from starving the lane. */
const BATCH_SIZE = 20;

/** Backoff per attempt, minutes. Last value repeats once exhausted. */
const BACKOFF_MINUTES = [1, 5, 30, 120, 360];

/**
 * Actually calls Apple to revoke the grants collected during account deletion.
 *
 * Runs out of band from the purge on purpose: a provider being slow or down
 * must never hold up erasing a user's data. The purge completes regardless, and
 * this task keeps retrying against a credential that deliberately outlives the
 * account.
 *
 * Terminal states, both of which delete the credential:
 *   succeeded — Apple accepted (or reported the grant already dead)
 *   abandoned — attempts exhausted or past `expires_at`
 *
 * `abandoned` is a COMPLIANCE MISS, not a silent tidy-up: App Store Review
 * Guideline 5.1.1(v) expects the grant to be revoked. It is logged at error so
 * it can be alerted on rather than discovered during review.
 */
@Injectable()
export class ProviderRevocationTask {
  constructor(
    private readonly em: EntityManager,
    private readonly credentials: ProviderCredentialService,
    @InjectPinoLogger(ProviderRevocationTask.name)
    private readonly logger: PinoLogger,
  ) {}

  @Cron('*/2 * * * *') // every 2 minutes
  async run(now: Date = new Date()): Promise<void> {
    const em = this.em.fork();

    const due = await em.find(
      ProviderRevocationJob,
      { state: 'pending', nextAttemptAt: { $lte: now } },
      { limit: BATCH_SIZE, orderBy: { nextAttemptAt: 'ASC' } },
    );
    if (due.length === 0) return;

    for (const job of due) {
      // Past its bounded lifetime: stop trying and say so loudly.
      if (job.expiresAt <= now) {
        this.abandon(job, 'expired before the provider accepted revocation');
        continue;
      }

      const revoked = await this.credentials.revokeApple(
        job.providerRefreshToken,
      );

      if (revoked) {
        job.state = 'succeeded';
        // Destroy the credential the moment it is no longer needed — holding a
        // live provider token for an account that no longer exists is exactly
        // the kind of retention this feature exists to avoid.
        job.providerRefreshToken = '';
        job.lastError = null;
        continue;
      }

      job.attempts += 1;
      if (job.attempts >= REVOCATION_MAX_ATTEMPTS) {
        this.abandon(job, `provider refused ${job.attempts} attempts`);
        continue;
      }

      const minutes =
        BACKOFF_MINUTES[Math.min(job.attempts - 1, BACKOFF_MINUTES.length - 1)];
      job.nextAttemptAt = new Date(now.getTime() + minutes * 60 * 1000);
      job.lastError = 'provider did not accept the revocation';
    }

    await em.flush();
  }

  private abandon(job: ProviderRevocationJob, reason: string): void {
    job.state = 'abandoned';
    job.providerRefreshToken = '';
    job.lastError = reason;
    this.logger.error(
      `provider revocation ABANDONED for request ${job.deletionRequestId}: ${reason}. ` +
        'The provider grant was NOT revoked — App Store Guideline 5.1.1(v) expects it to be.',
    );
  }
}
