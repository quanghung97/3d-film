import { Injectable, Optional } from '@nestjs/common';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import { SqsJob } from '@common/sqs/decorators';
import { SqsJobHandler } from '@common/sqs/interfaces';

import {
  AskGenerationService,
  type AskGenerateReplyCommand,
} from '@/modules/ask/services/ask-generation.service';

/**
 * Durable SQS adapter for Ask generation.
 *
 * There is intentionally no `unique: true` here. The worker's unique wrapper
 * would keep one transaction open for the entire gRPC stream, hiding durable
 * partial output. AskGenerationService instead conditionally claims the
 * assistant row with a database lease; duplicate deliveries safely no-op.
 */
@Injectable()
@SqsJob({
  type: 'ask-generate-reply',
  queue: 'ask-generate-reply',
  tries: 3,
  backoff: [10, 30, 60],
  // Keep the handler below the lane's 120s visibility timeout. The service
  // lease is renewed after each committed output batch.
  timeout: 110,
})
export class AskGenerateReplyJob implements SqsJobHandler {
  constructor(
    private readonly generation: AskGenerationService,
    @Optional()
    @InjectPinoLogger(AskGenerateReplyJob.name)
    private readonly logger?: PinoLogger,
  ) {}

  async handle(payload: AskGenerateReplyCommand): Promise<void> {
    if (!payload?.assistantMessageId) {
      this.logger?.warn?.('ask-generate-reply: missing assistantMessageId');
      return;
    }
    await this.generation.generate(payload.assistantMessageId);
  }
}
