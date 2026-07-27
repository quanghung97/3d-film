import { NestFactory } from '@nestjs/core';
import { WorkerModule } from './worker.module';
import { SqsWorkerService } from './common/sqs/services';
import { Logger } from '@nestjs/common';

/**
 * Standalone worker process for polling SQS queues.
 *
 * No HTTP server — just an ApplicationContext that
 * imports the feature modules whose queues it must serve.
 */
async function bootstrap(): Promise<void> {
  const logger = new Logger('WorkerBootstrap');
  logger.log('Starting worker application context');

  const app = await NestFactory.createApplicationContext(WorkerModule, {
    bufferLogs: false,
  });
  logger.log('Worker application context created');

  app.enableShutdownHooks();

  // Start the polling loop (blocks until shutdown)
  const worker = app.get(SqsWorkerService);
  logger.log('QueueWorkerService resolved, starting workers');

  await worker.start();

  logger.log('QueueWorkerService.start() returned');
}

bootstrap().catch((err) => {
  console.error('Worker failed:', err);
  process.exit(1);
});
