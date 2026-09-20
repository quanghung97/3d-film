// @ts-nocheck
import { jest } from '@jest/globals';
import { CallHandler, ExecutionContext, HttpException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { of, throwError, lastValueFrom } from 'rxjs';

import { LoggingInterceptor } from '@/common/interceptors';

const buildLogger = () => ({
  info: jest.fn(),
  error: jest.fn(),
});

const buildContext = (path = '/users/me'): ExecutionContext =>
  ({
    getType: () => 'http',
    switchToHttp: () => ({
      getRequest: () => ({
        method: 'GET',
        originalUrl: path,
        path,
        headers: { authorization: 'Bearer secret' },
        query: {},
        params: {},
        body: {},
      }),
      getResponse: () => ({ statusCode: 200 }),
    }),
  }) as unknown as ExecutionContext;

const configService = (nodeEnv: string) =>
  ({
    get: (key: string) => (key === 'NODE_ENV' ? nodeEnv : undefined),
  }) as unknown as ConfigService;

const handler = (value: unknown): CallHandler => ({ handle: () => of(value) });
const failingHandler = (error: unknown): CallHandler => ({
  handle: () => throwError(() => error),
});

describe('LoggingInterceptor', () => {
  it('logs the request and the final response body in development', async () => {
    const logger = buildLogger();
    const interceptor = new LoggingInterceptor(
      logger as never,
      configService('development'),
    );

    await expect(
      lastValueFrom(
        interceptor.intercept(
          buildContext(),
          handler({ success: true, message: 'OK', data: { id: 'user-1' } }),
        ),
      ),
    ).resolves.toEqual({
      success: true,
      message: 'OK',
      data: { id: 'user-1' },
    });

    expect(logger.info).toHaveBeenCalledTimes(2);
    expect(logger.info.mock.calls[0][0]).toMatchObject({ method: 'GET' });
    expect(logger.info.mock.calls[1][0]).toMatchObject({
      statusCode: 200,
      body: { success: true, message: 'OK', data: { id: 'user-1' } },
    });
  });

  it('logs a failed request instead of swallowing the error', async () => {
    const logger = buildLogger();
    const interceptor = new LoggingInterceptor(
      logger as never,
      configService('development'),
    );
    const error = new Error('boom');

    await expect(
      lastValueFrom(
        interceptor.intercept(buildContext(), failingHandler(error)),
      ),
    ).rejects.toThrow('boom');

    expect(logger.error).toHaveBeenCalledTimes(1);
    expect(logger.error.mock.calls[0][0]).toMatchObject({
      requestBody: {},
      error: { name: 'Error', message: 'boom' },
    });
  });

  it('logs the real status and response body of an HttpException, not the stale res.statusCode', async () => {
    const logger = buildLogger();
    const interceptor = new LoggingInterceptor(
      logger as never,
      configService('development'),
    );
    const error = new HttpException({ code: 'AUTH-001', args: {} }, 401);

    await expect(
      lastValueFrom(
        interceptor.intercept(buildContext(), failingHandler(error)),
      ),
    ).rejects.toThrow(HttpException);

    expect(logger.error.mock.calls[0][0]).toMatchObject({
      // buildContext() fixes res.statusCode at 200 — the logged status must
      // come from the exception itself, not that stale default.
      statusCode: 401,
      error: {
        name: 'HttpException',
        status: 401,
        response: { code: 'AUTH-001', args: {} },
      },
    });
  });

  it('does nothing outside development', async () => {
    const logger = buildLogger();
    const interceptor = new LoggingInterceptor(
      logger as never,
      configService('production'),
    );

    await expect(
      lastValueFrom(
        interceptor.intercept(buildContext(), handler({ ok: true })),
      ),
    ).resolves.toEqual({ ok: true });

    expect(logger.info).not.toHaveBeenCalled();
  });

  it('skips webhook paths to avoid dumping raw binary payloads', async () => {
    const logger = buildLogger();
    const interceptor = new LoggingInterceptor(
      logger as never,
      configService('development'),
    );

    await expect(
      lastValueFrom(
        interceptor.intercept(
          buildContext('/payments/webhooks/stripe'),
          handler(Buffer.from('raw')),
        ),
      ),
    ).resolves.toEqual(Buffer.from('raw'));

    expect(logger.info).not.toHaveBeenCalled();
  });
});
