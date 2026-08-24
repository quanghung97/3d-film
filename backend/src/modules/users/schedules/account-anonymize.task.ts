import { Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { Cron } from '@nestjs/schedule';
import { EntityManager, QueryResult } from '@mikro-orm/postgresql';
import { Subscription } from '../../payment/entities/subscription.entity';
import { SubscriptionStatus } from '../../payment/enums';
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
    const cutoff = new Date(Date.now() - SOFT_DELETE_WINDOW_MS);

    try {
      // Run all writes in one transaction so a partial failure can't leave a
      // sentinel'd user with their device tokens or still-live subscription
      // intact. The subqueries must run BEFORE the users UPDATE rewrites
      // provider_user_id to the 'del_' sentinel (which would exclude those rows
      // from the `NOT LIKE 'del_%'` filter).
      await em.transactional(async (tx) => {
        const conn = tx.getConnection();

        await conn.execute(
          `DELETE FROM "device_tokens"
           WHERE "user_id" IN (
             SELECT "id" FROM "users"
             WHERE "deleted_at" IS NOT NULL
               AND "deleted_at" < ?
               AND "provider_user_id" NOT LIKE 'del_%'
           )`,
          [cutoff],
          'run',
        );

        // BEH-8: flip the anonymized users' still-live subscriptions to EXPIRED
        // (same transaction, same user set) so a deleted account stops reporting
        // premium. Read the target user ids before the users UPDATE rewrites
        // provider_user_id to the 'del_' sentinel.
        const anonUsers = await conn.execute<{ id: string }[]>(
          `SELECT "id" FROM "users"
             WHERE "deleted_at" IS NOT NULL
               AND "deleted_at" < ?
               AND "provider_user_id" NOT LIKE 'del_%'`,
          [cutoff],
          'all',
        );
        if (anonUsers.length > 0) {
          await tx.nativeUpdate(
            Subscription,
            {
              userId: { $in: anonUsers.map((u) => u.id) },
              status: {
                $in: [
                  SubscriptionStatus.ACTIVE,
                  SubscriptionStatus.CANCELED,
                  SubscriptionStatus.PAST_DUE,
                  SubscriptionStatus.TRIALING,
                ],
              },
            },
            { status: SubscriptionStatus.EXPIRED },
          );
        }

        const res = await conn.execute<QueryResult>(
          `UPDATE "users"
             SET "provider_user_id" = 'del_' || "id"::text,
                 "email" = NULL
           WHERE "deleted_at" IS NOT NULL
             AND "deleted_at" < ?
             AND "provider_user_id" NOT LIKE 'del_%'`,
          [cutoff],
          'run',
        );

        const affected = res.affectedRows ?? 0;
        if (affected > 0) {
          this.logger.info(`Anonymized ${affected} deleted accounts`);
        }
      });
    } catch (err) {
      this.logger.error('Account anonymize failed', err);
    }
  }
}
