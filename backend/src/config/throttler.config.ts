import { ThrottlerModuleOptions, seconds } from '@nestjs/throttler';
import { ConfigService } from '@nestjs/config';

import { getEnvVar } from '../common/helpers';

/**
 * Throttler config — one global `default` throttler. Storage is provided via
 * PgThrottlerStorage (bound in GlobalConfigModule) so counters live in PostgreSQL
 * and are shared across replicas without a Redis dependency.
 */
export const throttlerConfigFactory = (
  configService: ConfigService<Record<string, unknown>>,
): ThrottlerModuleOptions => ({
  throttlers: [
    {
      name: 'default',
      ttl: seconds(getEnvVar(configService, 'RATE_LIMIT_WINDOW_S', 60)),
      limit: getEnvVar(configService, 'RATE_LIMIT_MAX_REQUESTS', 100),
    },
  ],
});
