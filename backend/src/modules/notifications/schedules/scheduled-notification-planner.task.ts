import { Injectable } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { FilterQuery, RequestContext } from '@mikro-orm/core';
import { EntityManager } from '@mikro-orm/postgresql';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import { User } from '@/modules/users/entities/user.entity';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { EventNotificationPlannerService } from '../services/event-notification-planner.service';

@Injectable()
export class ScheduledNotificationPlannerTask {
  constructor(
    private readonly em: EntityManager,
    private readonly planner: EventNotificationPlannerService,
    @InjectPinoLogger(ScheduledNotificationPlannerTask.name)
    private readonly logger: PinoLogger,
  ) {}

  @Cron('0 * * * *')
  async tick(now = new Date()): Promise<void> {
    await RequestContext.create(this.em.fork(), () => this.planUsers({}, now));
  }

  /** Refresh account/chart edits between the full hourly passes. */
  @Cron('*/5 * * * *')
  async replanChanged(now = new Date()): Promise<void> {
    await RequestContext.create(this.em.fork(), async () => {
      const since = new Date(now.getTime() - 10 * 60_000);
      await this.planUsers({ updatedAt: { $gte: since } }, now);
      const em = RequestContext.getEntityManager()! as EntityManager;
      let cursor: string | undefined;
      while (true) {
        const births = await em.find(
          BirthData,
          {
            ownerUserId: { $ne: null },
            updatedAt: { $gte: since },
            ...(cursor ? { id: { $gt: cursor } } : {}),
          },
          { fields: ['id', 'ownerUserId'], limit: 100, orderBy: { id: 'ASC' } },
        );
        if (!births.length) break;
        await this.planUsers(
          { id: { $in: births.map((birth) => birth.ownerUserId!) } },
          now,
        );
        cursor = births[births.length - 1].id;
      }
    });
  }

  private async planUsers(where: FilterQuery<User>, now: Date): Promise<void> {
    const em = RequestContext.getEntityManager()! as EntityManager;
    let cursor: string | undefined;
    while (true) {
      const users = await em.find(
        User,
        cursor ? { $and: [where, { id: { $gt: cursor } }] } : where,
        {
          fields: ['id', 'timezone', 'conversationMode', 'language'],
          limit: 100,
          orderBy: { id: 'ASC' },
        },
      );
      if (!users.length) break;
      const births = await em.find(
        BirthData,
        { ownerUserId: { $in: users.map((user) => user.id) } },
        {
          fields: ['id', 'ownerUserId', 'chartId', 'customerId', 'chartResult'],
          limit: users.length,
        },
      );
      const byUser = new Map(births.map((birth) => [birth.ownerUserId, birth]));
      for (let i = 0; i < users.length; i += 5) {
        const batch = users.slice(i, i + 5);
        const results = await Promise.allSettled(
          batch.map((user) =>
            this.planner.planUser(
              user as User,
              (byUser.get(user.id) as BirthData | undefined) ?? null,
              now,
            ),
          ),
        );
        results.forEach((result, index) => {
          if (result.status === 'rejected')
            this.logger.warn(
              { err: result.reason, userId: batch[index].id },
              'notification replan deferred',
            );
        });
      }
      cursor = users[users.length - 1].id;
      em.clear();
    }
  }
}
