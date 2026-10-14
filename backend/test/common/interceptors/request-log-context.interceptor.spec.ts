// @ts-nocheck
import { jest } from '@jest/globals';
import type { CallHandler, ExecutionContext } from '@nestjs/common';
import { defer, firstValueFrom, of } from 'rxjs';
import { Store, storage } from 'nestjs-pino/storage';
import pino from 'pino';

import { RequestLogContextInterceptor } from '@/common/interceptors';

const contextWith = (request: unknown): ExecutionContext =>
  ({
    getType: () => 'http',
    switchToHttp: () => ({ getRequest: () => request }),
  }) as unknown as ExecutionContext;

const handlerReadingUser = (): CallHandler => ({
  handle: () => defer(() => of(storage.getStore()?.logger.bindings().user_id)),
});

describe('RequestLogContextInterceptor', () => {
  it('tags deferred handler logs without replacing the request store', async () => {
    const requestLog = pino({ enabled: false });
    const store = new Store(requestLog);
    const interceptor = new RequestLogContextInterceptor();

    await storage.run(store, async () => {
      const result = interceptor.intercept(
        contextWith({ log: requestLog, user: { userId: 'user-123' } }),
        handlerReadingUser(),
      );
      expect(await firstValueFrom(result)).toBe('user-123');
      expect(storage.getStore()).toBe(store);
    });
  });

  it('leaves an unauthenticated request without a user binding', async () => {
    const requestLog = pino({ enabled: false });
    const store = new Store(requestLog);
    const interceptor = new RequestLogContextInterceptor();

    await storage.run(store, async () => {
      const result = interceptor.intercept(
        contextWith({ log: requestLog }),
        handlerReadingUser(),
      );
      expect(await firstValueFrom(result)).toBeUndefined();
      expect(storage.getStore()).toBe(store);
    });
  });

  it('passes through requests without a request logger', async () => {
    const interceptor = new RequestLogContextInterceptor();
    const result = interceptor.intercept(
      contextWith({ user: { userId: 'user-123' } }),
      { handle: () => of('ok') },
    );
    expect(await firstValueFrom(result)).toBe('ok');
  });

  it('passes through non-HTTP contexts without reading an HTTP request', async () => {
    const context = { getType: () => 'rpc', switchToHttp: jest.fn() };
    const interceptor = new RequestLogContextInterceptor();
    const result = interceptor.intercept(context, { handle: () => of('ok') });
    expect(await firstValueFrom(result)).toBe('ok');
    expect(context.switchToHttp).not.toHaveBeenCalled();
  });
});
