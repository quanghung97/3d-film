import { Injectable, Optional } from '@nestjs/common';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';

import { SqsJob } from '@common/sqs/decorators';
import { SqsJobHandler, SqsJobExecutionContext } from '@common/sqs/interfaces';

import {
  ConversationGenerationService,
  type ConversationGenerateReplyCommand,
} from '@/modules/conversation/services/conversation-generation.service';

/**
 * Durable SQS adapter for Conversation generation.
 *
 * There is intentionally no `unique: true` here. The worker's unique wrapper
 * would keep one transaction open for the entire gRPC stream, hiding durable
 * partial output. ConversationGenerationService instead conditionally claims the
 * assistant row with a database lease; duplicate deliveries safely no-op.
 */
@Injectable()
@SqsJob({
  type: 'conversation-generate-reply',
  queue: 'conversation-generate-reply',
  tries: 3,
  backoff: [10, 30, 60],
  // Keep the handler below the lane's 120s visibility timeout. The service
  // lease is renewed after each committed output batch.
  timeout: 110,
})
export class ConversationGenerateReplyJob implements SqsJobHandler {
  constructor(
    private readonly generation: ConversationGenerationService,
    @Optional()
    @InjectPinoLogger(ConversationGenerateReplyJob.name)
    private readonly logger?: PinoLogger,
  ) {}

  async handle(
    payload: ConversationGenerateReplyCommand,
    context?: SqsJobExecutionContext,
  ): Promise<void> {
    if (!payload?.assistantMessageId) {
      this.logger?.warn?.(
        'conversation-generate-reply: missing assistantMessageId',
      );
      return;
    }
    await this.generation.generate(payload.assistantMessageId, context?.signal);
  }
}
