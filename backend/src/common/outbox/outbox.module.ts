import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { outboxMessageSchema } from './entities';
import { OutboxService, OutboxRelay } from './services';

/**
 * Transactional outbox. Producers inject OutboxService and call
 * `enqueue(tx, type, payload)` inside their own transaction; OutboxRelay (a
 * @Cron) publishes PENDING rows to SQS via JobDispatcher.
 *
 * Lives in the API process (AppModule) — that's where producers write and where
 * ScheduleModule.forRoot is wired. JobDispatcher comes from the @Global SqsModule.
 */
@Module({
  imports: [MikroOrmModule.forFeature([outboxMessageSchema])],
  providers: [OutboxService, OutboxRelay],
  exports: [OutboxService],
})
export class OutboxModule {}
