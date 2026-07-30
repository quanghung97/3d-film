import { Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { EntityManager } from '@mikro-orm/postgresql';
import type { RequiredEntityData } from '@mikro-orm/core';
import { WorkerFailedJob } from '@common/sqs/entities';

@Injectable()
export class SqsFailedJobService {
  constructor(
    @InjectPinoLogger(SqsFailedJobService.name)
    private readonly logger: PinoLogger,
    private readonly em: EntityManager,
  ) {}

  /**
   * Record a terminally-failed job. Dedup is enforced at the DB by the
   * (queueUrl, messageId) unique constraint: if another worker pod already
   * recorded this message, the ON CONFLICT DO NOTHING makes this a no-op rather
   * than throwing a duplicate-key error.
   */
  async record(
    type: string,
    queueUrl: string,
    messageId: string,
    payload: Record<string, unknown>,
    error: string,
  ): Promise<void> {
    await this.em
      .createQueryBuilder(WorkerFailedJob)
      // id and failedAt are filled by DB defaults (gen_random_uuid() / now()), so
      // they're intentionally omitted; cast past the QB's RequiredEntityData shape.
      .insert({
        type,
        queueUrl,
        messageId,
        payload,
        error: error.slice(0, 2000),
      } as unknown as RequiredEntityData<WorkerFailedJob>)
      .onConflict(['queueUrl', 'messageId'])
      .ignore()
      .execute();

    this.logger.warn(
      `Recorded failed job type="${type}" queue="${queueUrl}" messageId=${messageId}`,
    );
  }
}
