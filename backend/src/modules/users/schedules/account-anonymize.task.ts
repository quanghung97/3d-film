import { Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { Cron } from '@nestjs/schedule';
import { EntityManager, QueryResult } from '@mikro-orm/postgresql';
import { SOFT_DELETE_WINDOW_MS } from '@/modules/auth/constants';

/**
 * Daily sweep that permanently anonymizes soft-deleted accounts once they fall
 * outside the undelete window. A returning user whose `deleted_at` is still
 * within SOFT_DELETE_WINDOW_MS is undeleted on sign-in (USER_DELETION_CANCELLED);
 * past that window the identity is stripped so the provider subject can never be
 * re-bound to the original account. Idempotent: already-anonymized rows have a
 * `provider_user_id` prefixed with `del_` and are skipped.
 */
@Injectable()
export class AccountAnonymizeTask {
  constructor(
    @InjectPinoLogger(AccountAnonymizeTask.name)
    private readonly logger: PinoLogger,
    private readonly em: EntityManager,
  ) {}

  @Cron('37 4 * * *') // every day at 04:37 UTC
  async handleAnonymize(): Promise<void> {
    const em = this.em.fork();
    await this.anonymizeDeletedAccounts(em);
  }

  private async anonymizeDeletedAccounts(em: EntityManager): Promise<void> {
    try {
      const cutoff = new Date(Date.now() - SOFT_DELETE_WINDOW_MS);

      const result = await em.getConnection().execute<QueryResult>(
        `UPDATE "users"
           SET "provider_user_id" = 'del_' || "id"::text,
               "email" = NULL
           WHERE "deleted_at" IS NOT NULL
             AND "deleted_at" < ?
             AND "provider_user_id" NOT LIKE 'del_%'`,
        [cutoff],
        'run',
      );

      const affected = result.affectedRows;
      if (affected > 0) {
        this.logger.info(`Anonymized ${affected} deleted accounts`);
      }
    } catch (err) {
      this.logger.error('Account anonymize sweep failed', err);
    }
  }
}
