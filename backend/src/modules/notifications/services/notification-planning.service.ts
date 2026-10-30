import { Injectable } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import { JobDispatcher } from '@common/sqs/services';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import type { NotificationPlanningCommand } from '../interfaces';
import { EventNotificationPlannerService } from './event-notification-planner.service';

const LEASE_MS = 10 * 60_000;
const RETRY_MS = 5 * 60_000;
const REFRESH_MS = 24 * 60 * 60_000;
const PAGE_SIZE = 100;
const MAX_PAGES_PER_TICK = 10;

@Injectable()
export class NotificationPlanningService {
  constructor(
    private readonly em: EntityManager,
    private readonly jobs: JobDispatcher,
    private readonly planner: EventNotificationPlannerService,
    @InjectPinoLogger(NotificationPlanningService.name)
    private readonly logger: PinoLogger,
  ) {}

  async dispatchDue(now = new Date()): Promise<number> {
    const em = this.em.fork();
    let dispatched = 0;
    for (let page = 0; page < MAX_PAGES_PER_TICK; page++) {
      // One statement claims only due accounts and leaves a durable recovery
      // time before publication. No chart blobs or network calls under a lock.
      const commands = await em.execute<NotificationPlanningCommand[]>(
        `with due as (
          select id from users
          where notification_next_plan_at <= ?
            and deleted_at is null and deletion_state = 'active'
          order by notification_next_plan_at, id
          limit ? for update skip locked
        )
        update users u set notification_next_plan_at = ?,
          notification_plan_lease_token = gen_random_uuid(),
          notification_plan_lease_until = ?, notification_plan_started_at = null
        from due where u.id = due.id
        returning u.id as "userId", u.notification_plan_version as version,
          u.notification_plan_lease_token as "leaseToken"`,
        [
          now,
          PAGE_SIZE,
          new Date(now.getTime() + LEASE_MS),
          new Date(now.getTime() + LEASE_MS),
        ],
      );
      if (!commands.length) break;
      // Bound concurrent SQS sends while filling the scalable worker lane.
      for (let i = 0; i < commands.length; i += 10) {
        await Promise.all(
          commands.slice(i, i + 10).map(async (command) => {
            try {
              await this.jobs.dispatch(
                'notification-plan',
                { ...command },
                { lane: 'low' },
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
      if (commands.length < PAGE_SIZE) break;
    }
    return dispatched;
  }

  async plan(command: NotificationPlanningCommand): Promise<void> {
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
    let complete = false;
    let hasChart = false;
    try {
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
      complete = await this.planner.planUser(
        user,
        birth as BirthData | null,
        now,
        command,
      );
    } catch (error) {
      this.logger.warn(
        { err: error, userId: user.id },
        'notification planning deferred',
      );
    } finally {
      await this.finish(command, complete, hasChart);
    }
  }

  private async finish(
    command: NotificationPlanningCommand,
    complete: boolean,
    hasChart: boolean,
    now = new Date(),
  ): Promise<void> {
    const next = complete
      ? hasChart
        ? new Date(now.getTime() + REFRESH_MS)
        : null
      : new Date(now.getTime() + RETRY_MS);
    await this.em.fork().execute(
      `update users set notification_next_plan_at = ?, notification_plan_lease_token = null,
         notification_plan_lease_until = null, notification_plan_started_at = null
       where id = ? and notification_plan_version = ? and notification_plan_lease_token = ?`,
      [next, command.userId, command.version, command.leaseToken],
    );
  }
}
