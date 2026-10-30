import { Injectable } from '@nestjs/common';
import { Cron } from '@nestjs/schedule';
import { RequestContext } from '@mikro-orm/core';
import { EntityManager } from '@mikro-orm/postgresql';
import { NotificationService } from '../services/notification.service';

/** Releases due pending notifications for their first SQS publication. */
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
