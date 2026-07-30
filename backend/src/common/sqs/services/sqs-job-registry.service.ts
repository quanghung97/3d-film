import { Injectable } from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { SqsJobHandler } from '@common/sqs/interfaces';
import { getSqsJobMetadata } from '@common/sqs/decorators';

/**
 * Singleton registry for @SqsJob-annotated handlers.
 *
 * Handlers are auto-registered at boot by SqsBootstrap, which scans all
 * providers via DiscoveryService. A module only needs to:
 *   1. put the `@SqsJob(...)` decorator on the handler class, and
 *   2. list the handler in the module's `providers`.
 *
 * No per-module registration factory is required.
 */
@Injectable()
export class SqsJobRegistry {
  private readonly map = new Map<string, SqsJobHandler>();

  constructor(
    @InjectPinoLogger(SqsJobRegistry.name)
    private readonly logger: PinoLogger,
  ) {}

  register(type: string, handler: SqsJobHandler): void {
    const meta = getSqsJobMetadata(handler.constructor);
    if (!meta) {
      throw new Error(
        `Missing @SqsJob decorator on ${handler.constructor.name}`,
      );
    }
    if (this.map.has(type)) {
      this.logger.warn(`Duplicate SQS job type "${type}" — overwriting`);
    }
    this.map.set(type, handler);
    this.logger.info(
      `Registered SQS job type="${type}" → ${handler.constructor.name}`,
    );
  }

  get(type: string): SqsJobHandler | undefined {
    return this.map.get(type);
  }
}
