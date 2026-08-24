import {
  Get,
  Post,
  Param,
  Query,
  HttpCode,
  HttpStatus,
  NotFoundException,
} from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { EntityManager } from '@mikro-orm/postgresql';

import {
  PaginatedResponseDto,
  PaginationMeta,
  PaginationQueryDto,
} from '@common/dto';
import { JobDispatcher } from '@common/sqs/services';
import { WorkerFailedJob } from '@common/sqs/entities';

/** Max failed jobs re-dispatched per retry-all call — bounds the request's work. */
const RETRY_ALL_BATCH = 100;

// Disabled: there is no admin management/guard yet, so these endpoints must not
// be exposed. The controller is also unregistered in AdminModule. Re-enable both
// (this decorator + the AdminModule `controllers` entry) once admin auth exists.
// @Controller('admin/failed-jobs')
export class FailedJobsController {
  constructor(
    @InjectPinoLogger(FailedJobsController.name)
    private readonly logger: PinoLogger,
    private readonly em: EntityManager,
    private readonly jobDispatcher: JobDispatcher,
  ) {}

  @Get()
  @HttpCode(HttpStatus.OK)
  async list(
    @Query() query: PaginationQueryDto,
  ): Promise<PaginatedResponseDto<WorkerFailedJob>> {
    const [rows, total] = await this.em.findAndCount(
      WorkerFailedJob,
      {},
      {
        limit: query.limit,
        offset: query.offset,
        orderBy: { failedAt: 'DESC' },
      },
    );

    return new PaginatedResponseDto(
      rows,
      new PaginationMeta(query.page, query.limit, total),
    );
  }

  @Post(':id/retry')
  @HttpCode(HttpStatus.OK)
  async retry(@Param('id') id: string): Promise<void> {
    const job = await this.em.findOne(WorkerFailedJob, { id });
    if (!job) {
      throw new NotFoundException(`Failed job ${id} not found`);
    }

    // Re-dispatch on the normal lane: the stored worker_failed_jobs row carries
    // no lane, and the original QoS is already lost (it failed). Default to normal.
    await this.jobDispatcher.dispatch(job.type, job.payload, {
      lane: 'normal',
    });

    job.retriedAt = new Date();
    await this.em.flush();

    this.logger.info(`Retried failed job id=${id} type="${job.type}"`);
  }

  @Post('retry-all')
  @HttpCode(HttpStatus.OK)
  async retryAll(): Promise<{ retried: number; remaining: number }> {
    // Bounded batch: an unbounded find + per-row dispatch would hang (or HTTP
    // time out) once the DLQ holds thousands of rows. Retry at most RETRY_ALL_BATCH
    // oldest failures per call; `remaining` tells the caller to call again.
    const failed = await this.em.find(
      WorkerFailedJob,
      { retriedAt: null },
      { limit: RETRY_ALL_BATCH, orderBy: { failedAt: 'ASC' } },
    );

    let retried = 0;
    for (const job of failed) {
      try {
        await this.jobDispatcher.dispatch(job.type, job.payload, {
          lane: 'normal',
        });
        job.retriedAt = new Date();
        retried++;
      } catch (err) {
        this.logger.error(`Failed to retry job id=${job.id}: ${String(err)}`);
      }
    }
    await this.em.flush();

    const remaining = await this.em.count(WorkerFailedJob, { retriedAt: null });

    this.logger.info(
      `Retried ${retried}/${failed.length} failed jobs (${remaining} still pending)`,
    );
    return { retried, remaining };
  }
}
