import { Injectable } from '@nestjs/common';
import { isUUID } from 'class-validator';
import { SqsJob, SqsPayloadSchema } from '@common/sqs/decorators';
import { SqsJobHandler, SqsJobExecutionContext } from '@common/sqs/interfaces';
import type { NotificationPlanningCommand } from '@/modules/notifications/interfaces';
import { NotificationPlanningService } from '@/modules/notifications/services/notification-planning.service';

const payloadSchema: SqsPayloadSchema = {
  safeParse(input) {
    const payload = input as Partial<NotificationPlanningCommand> | null;
    if (
      !payload ||
      typeof payload !== 'object' ||
      Array.isArray(payload) ||
      typeof payload.userId !== 'string' ||
      !isUUID(payload.userId) ||
      typeof payload.leaseToken !== 'string' ||
      !isUUID(payload.leaseToken) ||
      !Number.isSafeInteger(payload.version) ||
      (payload.version as number) < 0
    )
      return {
        success: false,
        error: new Error('Invalid notification planning command'),
      };
    return {
      success: true,
      data: {
        userId: payload.userId,
        version: payload.version,
        leaseToken: payload.leaseToken,
      },
    };
  },
};

/** The short application lease avoids holding an advisory-lock transaction during Core calls. */
@Injectable()
@SqsJob({
  type: 'notification-plan',
  tries: 3,
  backoff: [10, 30, 60],
  timeout: 110,
  unique: false,
  fifoGroupBy: ['userId'],
  payloadSchema,
})
export class PlanUserNotificationsJob implements SqsJobHandler {
  constructor(private readonly planning: NotificationPlanningService) {}

  async handle(
    payload: NotificationPlanningCommand,
    context?: SqsJobExecutionContext,
  ): Promise<void> {
    await this.planning.plan(payload, context?.signal);
  }
}
