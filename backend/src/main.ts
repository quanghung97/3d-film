import { NestFactory } from '@nestjs/core';
import { ConfigService } from '@nestjs/config';
import { Logger } from 'nestjs-pino';
import { AppModule } from './app.module';
import { configureApp } from './app.setup';
import * as bodyParser from 'body-parser';
import { Environment } from '@common/enums';

async function bootstrap() {
  // rawBody: true makes NestFactory preserve req.rawBody for Stripe webhook verification.
  // bufferLogs: true holds bootstrap logs until the pino logger below is attached.
  const app = await NestFactory.create(AppModule, {
    rawBody: true,
    bufferLogs: true,
  });
  app.useLogger(app.get(Logger));

  // For the webhook endpoint Stripe requires the raw (unparsed) request body to
  // verify the signature. We register a raw-body parser ONLY for that path so
  // the rest of the API continues to receive parsed JSON.
  app.use('/api/v1/payments/webhooks', bodyParser.raw({ type: '*/*' }));

  // Apply shared bootstrap (global prefix, validation pipe, Swagger)
  configureApp(app);

  // Get ConfigService (injected via GlobalConfigModule)
  const configService = app.get(ConfigService);

  const appPort = configService.get<number>('APP_PORT', 3000);
  const appHost = configService.get<string>('APP_HOST', '0.0.0.0');
  const appName = configService.get<string>('APP_NAME', 'life-light');
  const appVersion = configService.get<string>('APP_VERSION', '1.0.0');

  const nodeEnv = configService.get<string>('NODE_ENV');

  await app.listen(appPort, appHost, () => {
    console.log(
      `🚀 ${appName} v${appVersion} is running on http://${appHost}:${appPort}`,
    );
    if (nodeEnv === Environment.DEVELOPMENT) {
      console.log(
        `📚 Swagger docs available at http://${appHost}:${appPort}/api/v1/docs`,
      );
    }
  });
}

bootstrap().catch((error) => {
  console.error('❌ Failed to start application:', error);
  process.exit(1);
});
