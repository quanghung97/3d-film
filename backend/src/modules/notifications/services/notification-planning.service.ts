import { Inject, Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import { JobDispatcher } from '@common/sqs/services';
import { advisoryLockKeys } from '@common/sqs/helpers';
import type { AppConfig } from '@/config/app.config';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import type {
  NotificationPlanningCommand,
  NotificationPlanningResult,
} from '../interfaces';
import { EventNotificationPlannerService } from './event-notification-planner.service';

const LEASE_MS = 10 * 60_000;
const RETRY_MS = 5 * 60_000;
const WAITING_CALENDAR_RECHECK_MS = 60 * 60_000;
const REFRESH_MS = 24 * 60 * 60_000;
const PUBLISH_CONCURRENCY = 5;

@Injectable()
export class NotificationPlanningService {
  constructor(
    private readonly em: EntityManager,
    private readonly jobs: JobDispatcher,
    private readonly planner: EventNotificationPlannerService,
    @InjectPinoLogger(NotificationPlanningService.name)
    private readonly logger: PinoLogger,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {}

  async dispatchDue(now = new Date()): Promise<number> {
    // Keep a small reservoir of queued/running plans and refill it as jobs finish.
    const maxOutstanding = this.config.notifications.planMaxPerTick;
    const maxQueueBacklog = maxOutstanding * 2;
    let queueCapacity = maxQueueBacklog;
    try {
      queueCapacity = Math.max(
        0,
        maxQueueBacklog - (await this.jobs.getBacklog('normal')),
      );
    } catch (error) {
      // The durable planning lease cap still applies when queue depth is unavailable.
      this.logger.warn(
        { err: error },
        'notification planning queue depth unavailable',
      );
    }
    if (queueCapacity === 0) return 0;

    const commands = await this.em.fork().transactional(async (tx) => {
      // Serialize the capacity check and claim across overlapping scheduler replicas.
      const connection = tx.getConnection();
      const [gate] = await connection.execute<{ locked: boolean }[]>(
        'select pg_try_advisory_xact_lock(?, ?) as locked',
        advisoryLockKeys('notification-plan-dispatch-capacity:v1'),
        'all',
        tx.getTransactionContext(),
      );
      if (!gate?.locked) return [];

      const [outstanding] = await tx.execute<{ count: string }[]>(
        `select count(*) as count from (
          select 1 from users
          where notification_plan_lease_token is not null
            and notification_plan_lease_until > ?
            and deleted_at is null and deletion_state = 'active'
          limit ?
        ) active_plans`,
        [now, maxOutstanding],
      );
      const limit = Math.min(
        queueCapacity,
        maxOutstanding - Number(outstanding.count),
      );
      if (limit <= 0) return [];
      const leaseUntil = new Date(now.getTime() + LEASE_MS);
      // One short claim transaction reserves only the available planning capacity.
      return tx.execute<NotificationPlanningCommand[]>(
        `with due as (
          select id from users
          where notification_next_plan_at <= ?
            and (notification_plan_lease_token is null or notification_plan_lease_until is null or notification_plan_lease_until <= ?)
            and deleted_at is null and deletion_state = 'active'
          order by notification_next_plan_at, id
          limit ? for update skip locked
        )
        update users u set notification_next_plan_at = ?,
          notification_plan_lease_token = gen_random_uuid(),
          notification_plan_lease_until = ?, notification_plan_started_at = null,
          notification_plan_wakeup_at = null
        from due where u.id = due.id
        returning u.id as "userId", u.notification_plan_version as version,
          u.notification_plan_lease_token as "leaseToken"`,
        [now, now, limit, leaseUntil, leaseUntil],
      );
    });

    let dispatched = 0;
    for (let i = 0; i < commands.length; i += PUBLISH_CONCURRENCY) {
      await Promise.all(
        commands.slice(i, i + PUBLISH_CONCURRENCY).map(async (command) => {
          try {
            await this.jobs.dispatch(
              'notification-plan',
              { ...command },
              { lane: 'normal' },
            );
            dispatched++;
          } catch (error) {
            await this.finish(command, false, false, new Date());
            this.logger.warn(
              { err: error, userId: command.userId },
              'notification planning publication deferred',
            );
          }
        }),
      );
    }
    return dispatched;
  }

  async plan(
    command: NotificationPlanningCommand,
    signal?: AbortSignal,
  ): Promise<void> {
    signal?.throwIfAborted();
    const em = this.em.fork();
    const now = new Date();
    // Duplicate deliveries cannot start the same queued lease twice. Source
    // invalidation or lease recovery also makes an older command a no-op.
    const users = await em.execute<User[]>(
      `update users set notification_plan_started_at = ?
       where id = ? and notification_plan_version = ?
         and notification_plan_lease_token = ? and notification_plan_started_at is null
         and notification_plan_lease_until > ?
         and deleted_at is null and deletion_state = 'active'
       returning id, timezone, language, conversation_mode as "conversationMode",
         notification_plan_version as "notificationPlanVersion"`,
      [now, command.userId, command.version, command.leaseToken, now],
    );
    const user = users[0];
    if (!user) return;
    let result: NotificationPlanningResult = false;
    let hasChart = false;
    try {
      signal?.throwIfAborted();
      const birth = await em.findOne(
        BirthData,
        { ownerUserId: user.id },
        {
          fields: [
            'id',
            'chartId',
            'customerId',
            'chartResult',
            'chartResultExpiresAt',
          ],
        },
      );
      hasChart = !!birth?.chartId;
      signal?.throwIfAborted();
      const planned = await this.planner.planUser(
        user,
        birth as BirthData | null,
        now,
        command,
        signal,
      );
      signal?.throwIfAborted();
      result = planned;
    } catch (error) {
      signal?.throwIfAborted();
      this.logger.warn(
        { err: error, userId: user.id },
        'notification planning deferred',
      );
    } finally {
      await this.finish(command, result, hasChart);
    }
  }

  private async finish(
    command: NotificationPlanningCommand,
    result: NotificationPlanningResult,
    hasChart: boolean,
    now = new Date(),
  ): Promise<void> {
    const next =
      result === true
        ? hasChart
          ? new Date(now.getTime() + REFRESH_MS)
          : null
        : new Date(
            now.getTime() +
              (result === 'waiting-calendar'
                ? WAITING_CALENDAR_RECHECK_MS
                : RETRY_MS),
          );
    await this.em.fork().execute(
      `update users set notification_next_plan_at = least(?::timestamptz, notification_plan_wakeup_at),
         notification_plan_lease_token = null, notification_plan_lease_until = null,
         notification_plan_started_at = null, notification_plan_wakeup_at = null
       where id = ? and notification_plan_version = ? and notification_plan_lease_token = ?`,
      [next, command.userId, command.version, command.leaseToken],
    );
  }
}
