// @ts-nocheck
import { Test } from '@nestjs/testing';
import { SqsJobRegistry } from '@common/sqs/services';
import { SqsJob } from '@common/sqs/decorators';
import type { SqsJobHandler } from '@common/sqs/interfaces';
import { pinoLoggerStub } from '../../config/logger-stub';

describe('SqsJobRegistry', () => {
  it('registers and retrieves a handler by type', () => {
    @SqsJob('notification')
    class MockJob implements SqsJobHandler {
      async handle(_payload: Record<string, unknown>): Promise<void> {}
    }

    const registry = new SqsJobRegistry(pinoLoggerStub());
    registry.register('notification', new MockJob());

    expect(registry.get('notification')).toBeDefined();
    expect(registry.get('unknown')).toBeUndefined();
  });

  it('throws when handler lacks @SqsJob decorator', () => {
    class Undecorated implements SqsJobHandler {
      async handle(_payload: Record<string, unknown>): Promise<void> {}
    }

    const registry = new SqsJobRegistry(pinoLoggerStub());
    expect(() => registry.register('no-decorator', new Undecorated())).toThrow(
      'Missing @SqsJob decorator',
    );
  });

  it('overwrites on duplicate type', () => {
    @SqsJob('dupe')
    class A implements SqsJobHandler {
      async handle(_payload: Record<string, unknown>): Promise<void> {}
    }
    @SqsJob('dupe')
    class B implements SqsJobHandler {
      async handle(_payload: Record<string, unknown>): Promise<void> {}
    }

    const registry = new SqsJobRegistry(pinoLoggerStub());
    registry.register('dupe', new A());
    registry.register('dupe', new B());
    expect(registry.get('dupe')).toBeInstanceOf(B);
  });
});
