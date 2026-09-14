// @ts-nocheck
import { jest } from '@jest/globals';
import { CallHandler, ExecutionContext } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { of, lastValueFrom } from 'rxjs';

import { TransformInterceptor } from '@/common/interceptors';

const context = {
  getType: () => 'http',
  getHandler: () => undefined,
  getClass: () => undefined,
  switchToHttp: () => ({
    getRequest: () => ({ path: '/users/me' }),
    getResponse: () => ({ locals: {} }),
  }),
} as unknown as ExecutionContext;

const handler = (value: unknown): CallHandler => ({ handle: () => of(value) });

describe('TransformInterceptor', () => {
  it('wraps a normal JSON payload in the canonical success envelope', async () => {
    const reflector = {
      getAllAndOverride: jest.fn().mockReturnValue(false),
    } as unknown as Reflector;
    const interceptor = new TransformInterceptor(reflector);

    await expect(
      lastValueFrom(interceptor.intercept(context, handler({ id: 'user-1' }))),
    ).resolves.toEqual({
      success: true,
      message: 'OK',
      data: { id: 'user-1' },
    });
  });

  it('lifts paginated results into top-level data and meta', async () => {
    const reflector = {
      getAllAndOverride: jest.fn().mockReturnValue(false),
    } as unknown as Reflector;
    const interceptor = new TransformInterceptor(reflector);

    await expect(
      lastValueFrom(
        interceptor.intercept(
          context,
          handler({
            data: [{ id: 'entry-1' }],
            meta: { page: 1, limit: 20, total: 1, totalPages: 1 },
          }),
        ),
      ),
    ).resolves.toEqual({
      success: true,
      message: 'OK',
      data: [{ id: 'entry-1' }],
      meta: { page: 1, limit: 20, total: 1, totalPages: 1 },
    });
  });

  it('preserves a protocol route response when envelope metadata opts out', async () => {
    const reflector = {
      getAllAndOverride: jest.fn().mockReturnValue(true),
    } as unknown as Reflector;
    const interceptor = new TransformInterceptor(reflector);

    await expect(
      lastValueFrom(interceptor.intercept(context, handler({ status: 'ok' }))),
    ).resolves.toEqual({ status: 'ok' });
  });
});
