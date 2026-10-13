import { Injectable } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { RequestContext } from '@mikro-orm/core';
import { EntityManager } from '@mikro-orm/postgresql';
import { NotificationService } from '../services/notification.service';

/** Repairs durable notification dispatch after commit or transient delivery failures. */
@Injectable()
export class NotificationDispatchTask {
  constructor(
    private readonly em: EntityManager,
    private readonly notifications: NotificationService,
  ) {}

  @Cron('*/5 * * * *')
  async tick(): Promise<void> {
    await RequestContext.create(this.em, () =>
      this.notifications.dispatchPending(),
    );
  }
}
