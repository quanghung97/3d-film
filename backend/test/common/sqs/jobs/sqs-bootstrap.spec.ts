// @ts-nocheck
import { jest } from '@jest/globals';
import { Injectable } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { DiscoveryModule } from '@nestjs/core';
import { ConfigService } from '@nestjs/config';
import { SqsJobRegistry } from '@common/sqs/services';
import { SqsBootstrap } from '@common/sqs/services';
import { SqsJob } from '@common/sqs/decorators';
import type { SqsJobHandler } from '@common/sqs/interfaces';
import { mockPinoLoggers } from '../../../config/logger-stub';

@SqsJob({ type: 'test-type', timeout: 30 })
@Injectable()
class TestJob implements SqsJobHandler {
  async handle(_payload: Record<string, unknown>): Promise<void> {}
}

// queue mapping is no longer validated under the lane model; this job's
// `queue: 'whatever'` is informational only and must NOT fail boot.
@SqsJob({ type: 'ordered', queue: 'whatever', timeout: 30 })
@Injectable()
class AnyQueueJob implements SqsJobHandler {
  async handle(_payload: Record<string, unknown>): Promise<void> {}
}

@SqsJob({ type: 'too-many-tries', tries: 5, timeout: 30 })
@Injectable()
class HighTriesJob implements SqsJobHandler {
  async handle(_payload: Record<string, unknown>): Promise<void> {}
}

// Legacy string form → timeout defaults to 0, which SqsBootstrap rejects.
@SqsJob('no-timeout')
@Injectable()
class NoTimeoutJob implements SqsJobHandler {
  async handle(_payload: Record<string, unknown>): Promise<void> {}
}

@Injectable()
class PlainProvider {
  doSomething(): void {}
}

const configServiceWith = (maxReceiveCount = 3): ConfigService =>
  ({ get: () => maxReceiveCount }) as unknown as ConfigService;

const buildModule = (opts: {
  providers: unknown[];
  maxReceiveCount?: number;
}) =>
  Test.createTestingModule({
    imports: [DiscoveryModule],
    providers: [
      SqsJobRegistry,
      SqsBootstrap,
      ...opts.providers,
      {
        provide: ConfigService,
        useValue: configServiceWith(opts.maxReceiveCount),
      },
      ...mockPinoLoggers('SqsBootstrap', 'SqsJobRegistry'),
    ],
  }).compile();

describe('SqsBootstrap', () => {
  it('registers annotated providers', async () => {
    const moduleRef = await buildModule({ providers: [TestJob] });

    const bootstrap = moduleRef.get(SqsBootstrap);
    bootstrap.onModuleInit();

    const registry = moduleRef.get(SqsJobRegistry);
    expect(registry.get('test-type')).toBeInstanceOf(TestJob);
  });

  it('ignores non-annotated providers', async () => {
    const moduleRef = await buildModule({ providers: [PlainProvider] });

    const bootstrap = moduleRef.get(SqsBootstrap);
    bootstrap.onModuleInit();

    const registry = moduleRef.get(SqsJobRegistry);
    expect(registry.get('plain')).toBeUndefined();
  });

  it('does NOT validate queue mapping under the lane model (any queue value is fine)', async () => {
    const moduleRef = await buildModule({ providers: [AnyQueueJob] });
    const bootstrap = moduleRef.get(SqsBootstrap);
    expect(() => bootstrap.onModuleInit()).not.toThrow();
  });

  it('throws when a job has no timeout (0)', async () => {
    const moduleRef = await buildModule({ providers: [NoTimeoutJob] });
    const bootstrap = moduleRef.get(SqsBootstrap);
    expect(() => bootstrap.onModuleInit()).toThrow(/no timeout/);
  });

  it('throws when tries exceeds maxReceiveCount', async () => {
    const moduleRef = await buildModule({
      providers: [HighTriesJob],
      maxReceiveCount: 3,
    });
    const bootstrap = moduleRef.get(SqsBootstrap);
    expect(() => bootstrap.onModuleInit()).toThrow(/too-many-tries/);
  });
});
