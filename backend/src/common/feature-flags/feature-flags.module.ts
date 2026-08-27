import { Module, DynamicModule } from '@nestjs/common';
import { FeatureFlagsService } from './feature-flags.service';

export interface FeatureFlagsModuleOptions {
  env: 'dev' | 'staging' | 'prod';
}

export interface FeatureFlagsModuleAsyncOptions {
  useFactory: (
    ...args: any[]
  ) => FeatureFlagsModuleOptions | Promise<FeatureFlagsModuleOptions>;
  inject?: any[];
}

/** NODE_ENV (`Environment` enum: development/production/test/staging) → this
 *  module's own env union. Unrecognized/test values fall back to 'dev' — never
 *  silently treated as 'prod'. */
export function mapNodeEnvToFeatureFlagsEnv(
  nodeEnv: string,
): FeatureFlagsModuleOptions['env'] {
  if (nodeEnv === 'production') return 'prod';
  if (nodeEnv === 'staging') return 'staging';
  return 'dev';
}

/**
 * BROKEN DYNAMIC MODULE - Demonstrates the singleton provider scope bug.
 * Each call to .register() is called in EACH consumer module's imports,
 * creating SEPARATE instances of FeatureFlagsService.
 */
@Module({})
export class FeatureFlagsModuleBroken {
  static register(options: FeatureFlagsModuleOptions): DynamicModule {
    return {
      module: FeatureFlagsModuleBroken,
      providers: [
        {
          provide: FeatureFlagsService,
          useFactory: () => new FeatureFlagsService(options.env),
        },
      ],
      exports: [FeatureFlagsService],
    };
  }
}

/**
 * FIXED DYNAMIC MODULE - Uses @Global() and forRoot() pattern.
 * The service is declared and exported ONCE at the application root,
 * ensuring all consumers inject the SAME instance.
 *
 * Usage: AppModule imports [FeatureFlagsModule.forRoot({env: 'prod'})]
 * Consumer: CheckoutModule imports [FeatureFlagsModule]
 * Consumer: AdminModule imports [FeatureFlagsModule]
 */
@Module({})
export class FeatureFlagsModule {
  static forRoot(options: FeatureFlagsModuleOptions): DynamicModule {
    return {
      module: FeatureFlagsModule,
      global: true, // Makes the exported service available everywhere
      providers: [
        {
          provide: FeatureFlagsService,
          useFactory: () => new FeatureFlagsService(options.env),
        },
      ],
      exports: [FeatureFlagsService],
    };
  }

  /**
   * Async variant — resolves `env` from DI (e.g. `AppConfig`/`ConfigService`)
   * instead of a value that must be known synchronously at import time, so
   * the real `NODE_ENV` can drive it. Mirrors `ThrottlerModule.forRootAsync`.
   */
  static forRootAsync(options: FeatureFlagsModuleAsyncOptions): DynamicModule {
    return {
      module: FeatureFlagsModule,
      global: true,
      providers: [
        {
          provide: FeatureFlagsService,
          useFactory: async (...args: any[]) => {
            const { env } = await options.useFactory(...args);
            return new FeatureFlagsService(env);
          },
          inject: options.inject ?? [],
        },
      ],
      exports: [FeatureFlagsService],
    };
  }

  static register(): DynamicModule {
    return {
      module: FeatureFlagsModule,
      imports: [], // Empty: this module only works when forRoot() is called at root
      // Do NOT re-declare FeatureFlagsService here — rely on parent's forRoot()
    };
  }
}
