import { INestApplication, ValidationPipe } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { setupSwagger } from './config/swagger.config';
import { validationExceptionFactory } from '@common/pipes';
import { Environment } from '@common/enums';

/**
 * Shared application bootstrap. Applies the global API prefix, the global
 * validation pipe, and Swagger so that the production entrypoint (main.ts) and
 * the e2e test harness configure the app identically.
 */
export function configureApp(app: INestApplication): void {
  const configService = app.get(ConfigService);

  // Trust the upstream proxy/LB so req.protocol / req.get('host') reflect the
  // real scheme+host of the public request. Required to verify the Google RTDN
  // OIDC `aud` (the push-endpoint URL is https). Safe: the reconstructed URL is
  // only compared against Google's signed token, never trusted as input.
  app.getHttpAdapter().getInstance().set('trust proxy', true);

  // Set global API prefix — health check stays unprefixed at bare /health
  // (used by the Docker healthcheck and infra probes without the API prefix).
  const apiPrefix = configService.get<string>('API_PREFIX', '/api/v1');
  app.setGlobalPrefix(apiPrefix, { exclude: ['health'] });

  // Global validation pipe — exceptionFactory converts class-validator failures
  // into AppException with a VAL-* code so the global filter translates them.
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      transform: true,
      forbidNonWhitelisted: true,
      exceptionFactory: validationExceptionFactory,
    }),
  );

  // Swagger docs only in development
  const nodeEnv = configService.get<string>('NODE_ENV');
  if (nodeEnv === Environment.DEVELOPMENT) {
    setupSwagger(app);
  }
}
