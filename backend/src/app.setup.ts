import { INestApplication, ValidationPipe } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { setupSwagger } from './config/swagger.config';
import { validationExceptionFactory } from '@common/pipes';

/**
 * Shared application bootstrap. Applies the global API prefix, the global
 * validation pipe, and Swagger so that the production entrypoint (main.ts) and
 * the e2e test harness configure the app identically.
 */
export function configureApp(app: INestApplication): void {
  const configService = app.get(ConfigService);

  // Set global API prefix
  const apiPrefix = configService.get<string>('API_PREFIX', '/api/v1');
  app.setGlobalPrefix(apiPrefix);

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

  // Setup Swagger documentation
  setupSwagger(app);
}
