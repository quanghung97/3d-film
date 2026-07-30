// @ts-nocheck
import 'reflect-metadata';
import { jest } from '@jest/globals';
import { loggerConfigFactory } from '@/config/logger.config';
import type { ConfigService } from '@nestjs/config';

describe('loggerConfigFactory', () => {
  const makeConfig = (values: Record<string, unknown>) =>
    ({ get: (key: string) => values[key] }) as unknown as ConfigService;

  it('defaults pinoHttp.level to "info" when LOG_LEVEL is unset', () => {
    const result = loggerConfigFactory(makeConfig({}));
    expect(result.pinoHttp.level).toBe('info');
  });

  it('uses LOG_LEVEL from config when set', () => {
    const result = loggerConfigFactory(makeConfig({ LOG_LEVEL: 'debug' }));
    expect(result.pinoHttp.level).toBe('debug');
  });

  it('disables transport (raw JSON) when NODE_ENV=production', () => {
    const result = loggerConfigFactory(makeConfig({ NODE_ENV: 'production' }));
    expect(result.pinoHttp.transport).toBeUndefined();
  });

  it('uses pino-pretty transport when NODE_ENV is not production', () => {
    const result = loggerConfigFactory(makeConfig({ NODE_ENV: 'development' }));
    expect(result.pinoHttp.transport).toMatchObject({ target: 'pino-pretty' });
  });

  it('redacts sensitive request fields', () => {
    const result = loggerConfigFactory(makeConfig({}));
    const paths = result.pinoHttp.redact.paths;
    expect(paths).toEqual(
      expect.arrayContaining([
        'req.headers.authorization',
        'req.headers.cookie',
        'req.body.id_token',
        'req.body.refresh_token',
        'req.body.receiptData',
        'res.headers["set-cookie"]',
      ]),
    );
  });

  describe('pinoHttp.genReqId', () => {
    it('propagates an incoming x-request-id header and echoes it on the response', () => {
      const { genReqId } = loggerConfigFactory(makeConfig({})).pinoHttp;
      const setHeader = jest.fn();
      const req = { headers: { 'x-request-id': 'req-123' } };
      const res = { setHeader };

      const id = genReqId(req, res);

      expect(id).toBe('req-123');
      expect(setHeader).toHaveBeenCalledWith('x-request-id', 'req-123');
    });

    it('generates a request id when the incoming header is missing', () => {
      const { genReqId } = loggerConfigFactory(makeConfig({})).pinoHttp;
      const setHeader = jest.fn();
      const req = { headers: {} };
      const res = { setHeader };

      const id = genReqId(req, res);

      expect(typeof id).toBe('string');
      expect(id.length).toBeGreaterThan(0);
      expect(setHeader).toHaveBeenCalledWith('x-request-id', id);
    });
  });

  describe('pinoHttp.serializers', () => {
    it('req serializer includes userId when req.raw.user.userId is set', () => {
      const { serializers } = loggerConfigFactory(makeConfig({})).pinoHttp;
      const result = serializers.req({
        id: 'r1',
        method: 'GET',
        url: '/x',
        query: {},
        params: {},
        headers: { 'user-agent': 'jest' },
        raw: { user: { userId: 'u1' }, body: { a: 1 } },
      });

      expect(result).toMatchObject({
        id: 'r1',
        method: 'GET',
        url: '/x',
        userId: 'u1',
        userAgent: 'jest',
        body: { a: 1 },
      });
    });

    it('req serializer omits userId when req.raw.user is absent', () => {
      const { serializers } = loggerConfigFactory(makeConfig({})).pinoHttp;
      const result = serializers.req({
        id: 'r2',
        method: 'GET',
        url: '/y',
        query: {},
        params: {},
        headers: {},
        raw: {},
      });

      expect(result).not.toHaveProperty('userId');
    });

    it('res serializer returns only statusCode', () => {
      const { serializers } = loggerConfigFactory(makeConfig({})).pinoHttp;
      expect(serializers.res({ statusCode: 404 })).toEqual({
        statusCode: 404,
      });
    });
  });

  describe('pinoHttp.customLogLevel', () => {
    const { customLogLevel } = loggerConfigFactory(makeConfig({})).pinoHttp;

    it('returns error on 5xx', () => {
      expect(customLogLevel({}, { statusCode: 500 })).toBe('error');
    });

    it('returns error when an err is present regardless of status', () => {
      expect(customLogLevel({}, { statusCode: 200 }, new Error('x'))).toBe(
        'error',
      );
    });

    it('returns warn on 4xx', () => {
      expect(customLogLevel({}, { statusCode: 404 })).toBe('warn');
    });

    it('returns info otherwise', () => {
      expect(customLogLevel({}, { statusCode: 200 })).toBe('info');
    });
  });

  describe('pinoHttp.customSuccessMessage / customErrorMessage', () => {
    it('formats a success message using originalUrl when present', () => {
      const { customSuccessMessage } = loggerConfigFactory(
        makeConfig({}),
      ).pinoHttp;
      const msg = customSuccessMessage(
        { method: 'GET', url: '/fallback', originalUrl: '/real' },
        { statusCode: 200 },
        12,
      );
      expect(msg).toBe('GET /real 200 12ms');
    });

    it('formats an error message using originalUrl when present', () => {
      const { customErrorMessage } = loggerConfigFactory(
        makeConfig({}),
      ).pinoHttp;
      const msg = customErrorMessage(
        { method: 'POST', url: '/fallback', originalUrl: '/real' },
        { statusCode: 500 },
        new Error('boom'),
      );
      expect(msg).toBe('POST /real 500 - boom');
    });
  });

  describe('pinoHttp.autoLogging.ignore', () => {
    const { ignore } = loggerConfigFactory(makeConfig({})).pinoHttp.autoLogging;

    it('ignores /health', () => {
      expect(ignore({ url: '/health' })).toBe(true);
    });

    it('ignores /favicon.ico', () => {
      expect(ignore({ url: '/favicon.ico' })).toBe(true);
    });

    it('does not ignore other routes', () => {
      expect(ignore({ url: '/api/v1/config/app' })).toBe(false);
    });
  });
});
