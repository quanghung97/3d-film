import { Module, DynamicModule } from '@nestjs/common';
import { FeatureFlagsService } from './feature-flags.service';

export interface FeatureFlagsModuleOptions {
  env: 'dev' | 'staging' | 'prod';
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

  static register(): DynamicModule {
    return {
      module: FeatureFlagsModule,
      imports: [], // Empty: this module only works when forRoot() is called at root
      // Do NOT re-declare FeatureFlagsService here — rely on parent's forRoot()
    };
  }
}
