import { status } from '@grpc/grpc-js';
import { EntityManager } from '@mikro-orm/postgresql';
import { Injectable, NotFoundException } from '@nestjs/common';
import { isUUID } from 'class-validator';
import { NotificationType } from '@common/enums';
import { SqsJob, type SqsPayloadSchema } from '@common/sqs/decorators';
import type {
  SqsJobExecutionContext,
  SqsJobHandler,
} from '@common/sqs/interfaces';
import { JobDispatcher } from '@common/sqs/services';
import { CustomerChartResolverService } from '@/modules/identity/services/customer-chart-resolver.service';
import { NotificationService } from '@/modules/notifications/services/notification.service';
import {
  PREPARE_CHART_FILM,
  filmPollDelay,
  type ChartFilmPreparationCommand,
} from '@/modules/vedic/interfaces/chart-film-preparation.interface';
import { VedicChartFilmClient } from '@/modules/vedic/services/vedic-chart-film-client.service';

const payloadSchema: SqsPayloadSchema = {
  safeParse(input) {
    const command = input as Partial<ChartFilmPreparationCommand> | null;
    if (
      !command ||
      typeof command.userId !== 'string' ||
      !isUUID(command.userId) ||
      typeof command.chartId !== 'string' ||
      !command.chartId ||
      (command.locale !== undefined &&
        (typeof command.locale !== 'string' || command.locale.length > 35)) ||
      (command.mode !== undefined &&
        command.mode !== 'vedic' &&
        command.mode !== 'western') ||
      !Number.isSafeInteger(command.expiresAt)
    ) {
      return {
        success: false,
        error: new Error('Invalid Film preparation command'),
      };
    }
    const { userId, chartId, locale, mode, expiresAt } = command;
    return {
      success: true,
      data: { userId, chartId, locale, mode, expiresAt },
    };
  },
};

@Injectable()
@SqsJob({
  type: PREPARE_CHART_FILM,
  timeout: 60,
  backoff: [10, 30, 60],
  payloadSchema,
})
export class PrepareChartFilmJob implements SqsJobHandler {
  constructor(
    private readonly film: VedicChartFilmClient,
    private readonly identity: CustomerChartResolverService,
    private readonly jobs: JobDispatcher,
    private readonly notifications: NotificationService,
    private readonly em: EntityManager,
  ) {}

  async handle(
    command: ChartFilmPreparationCommand,
    context?: SqsJobExecutionContext,
  ): Promise<void> {
    const { userId, chartId, locale, mode, expiresAt } = command;
    const expired = () => Date.now() >= expiresAt || context?.signal.aborted;
    if (expired()) return;
    const chart = await this.identity
      .getVerifiedChartRef(userId)
      .catch((error) => {
        if (error instanceof NotFoundException) return null;
        throw error;
      });
    if (chart?.chartId !== chartId || expired()) return;

    const request = (language?: string) =>
      this.film
        .requestFilm({ ...chart, locale: language, mode })
        .catch((error: unknown) => {
          const code = (error as { code?: number })?.code;
          if (
            code === status.NOT_FOUND ||
            code === status.FAILED_PRECONDITION
          ) {
            return null;
          }
          throw error;
        });
    let language = locale;
    let response = await request(language);
    if (
      response?.status === 'failed' &&
      language &&
      language !== 'en' &&
      !expired()
    ) {
      language = 'en';
      response = await request(language);
    }
    if (!response || expired()) return;
    if (response.status === 'pending') {
      await this.jobs.dispatch(
        PREPARE_CHART_FILM,
        { ...command, locale: language },
        {
          delaySeconds: filmPollDelay(response.retryAfterMs),
        },
      );
      return;
    }
    if (response.status !== 'ready') return;
    const { filmId, status: manifestStatus } = response.manifest ?? {};
    if (manifestStatus !== 'committed' || typeof filmId !== 'string' || !filmId)
      return;

    const type = NotificationType.FILM_READY;
    const notificationId = await this.em.fork().transactional((tx) =>
      this.notifications.recordIntent(tx, userId, {
        dedupKey: `${type}:${filmId}`,
        dueAt: new Date(),
        payload: {
          userId,
          type,
          titleKey: `notifications.${type}.title`,
          bodyKey: `notifications.${type}.body`,
          data: { delivery: { context: { chartId } } },
        },
      }),
    );
    if (notificationId)
      await this.notifications.dispatchPending([notificationId]);
  }
}
