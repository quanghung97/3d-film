import { Injectable, OnModuleInit } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { DiscoveryService } from '@nestjs/core';
import { ConfigService } from '@nestjs/config';
import { getEnvVar } from '@common/helpers';
import { getSqsJobMetadata } from '@common/sqs/decorators';
import type { SqsJobMetadata } from '@common/sqs/decorators';
import { SqsJobRegistry } from './sqs-job-registry.service';

/**
 * Scans all providers at boot and registers any @SqsJob-annotated instances
 * into SqsJobRegistry automatically, removing the need for per-module
 * useFactory registration boilerplate.
 *
 * After registration it fail-fast validates the discovered jobs so
 * misconfiguration surfaces at boot rather than at the first dispatch:
 *   - a job's `tries` must not exceed the infra RedrivePolicy.maxReceiveCount
 *     (SQS routes to the DLQ at maxReceiveCount, so extra app-level tries never run), and
 *   - every job must declare a `timeout` (an unbounded handler can outrun the
 *     visibility lease and be processed twice).
 *
 * Queue mapping is NOT validated: under the lane model routing is by lane, not
 * by `@SqsJob.queue`, so any `queue` value is harmless (informational only).
 */
@Injectable()
export class SqsBootstrap implements OnModuleInit {
  constructor(
    @InjectPinoLogger(SqsBootstrap.name) private readonly logger: PinoLogger,
    private readonly discovery: DiscoveryService,
    private readonly registry: SqsJobRegistry,
    private readonly configService: ConfigService,
  ) {}

  onModuleInit(): void {
    const registered: Array<{ name: string; meta: SqsJobMetadata }> = [];

    for (const wrapper of this.discovery.getProviders()) {
      const instance = wrapper.instance;
      if (!instance || !instance.constructor) continue;

      const meta = getSqsJobMetadata(instance.constructor);
      if (!meta) continue;

      this.registry.register(meta.type, instance);
      registered.push({ name: instance.constructor.name, meta });
    }

    this.validateJobs(registered);
  }

  /**
   * Fail-fast checks that don't depend on a per-type queue mapping. See class doc.
   */
  private validateJobs(
    jobs: Array<{ name: string; meta: SqsJobMetadata }>,
  ): void {
    const maxReceiveCount = getEnvVar(
      this.configService,
      'SQS_MAX_RECEIVE_COUNT',
      3,
    );

    for (const { name, meta } of jobs) {
      if (meta.tries > maxReceiveCount) {
        // Fail-fast: SQS routes to the DLQ at maxReceiveCount, so app-level tries
        // beyond it silently never run. Rejecting at boot forces the two counters
        // to stay in sync rather than degrading retry behaviour in production.
        throw new Error(
          `SQS job ${name} (type="${meta.type}") has tries=${meta.tries} > ` +
            `maxReceiveCount=${maxReceiveCount}. SQS routes to the DLQ at ` +
            `maxReceiveCount, so retries past ${maxReceiveCount} never run — ` +
            `lower tries or raise the queue's RedrivePolicy.maxReceiveCount ` +
            `(SQS_MAX_RECEIVE_COUNT + infra/localstack/init-sqs.sh).`,
        );
      }

      // A job with no `timeout` can run unbounded: the worker can't abort a
      // stuck handler, and once it outruns the heartbeat lease SQS redelivers
      // the message → double processing. Fail-fast at boot so every handler is
      // forced to declare a bound, rather than warning and hoping the operator
      // set a high enough VisibilityTimeout.
      if (!meta.timeout) {
        throw new Error(
          `SQS job ${name} (@SqsJob type="${meta.type}") has no timeout. ` +
            `An unbounded handler can outrun the visibility lease and be ` +
            `processed twice. Set @SqsJob.timeout to the handler's worst-case ` +
            `seconds (must be < the lane's VisibilityTimeout).`,
        );
      }
    }
  }
}
