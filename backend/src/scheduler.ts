import { NestFactory } from '@nestjs/core';
import { Logger } from 'nestjs-pino';
import { AppScheduleModule } from './scheduler.module';

async function bootstrap() {
  const app = await NestFactory.createApplicationContext(AppScheduleModule, {
    bufferLogs: true,
  });
  app.useLogger(app.get(Logger));

  const logger = app.get(Logger);
  logger.log('Schedule application context created', 'ScheduleBootstrap');

  app.enableShutdownHooks();
  await app.init();

  logger.log('Schedule process ready — @Cron tasks are now active');
}

bootstrap().catch((err) => {
  console.error('Schedule process failed:', err);
  process.exit(1);
});
