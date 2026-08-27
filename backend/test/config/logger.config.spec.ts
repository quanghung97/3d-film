// @ts-nocheck
import 'reflect-metadata';
import { jest } from '@jest/globals';
import {
  loggerConfigFactory,
  sanitizeLogValue,
  routeFromRequest,
} from '@/config/logger.config';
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

  describe('sanitizeLogValue (deep, key-name based redaction)', () => {
    it('redacts a sensitive field at any nesting depth', () => {
      const result = sanitizeLogValue({
        user: { profile: { accessToken: 'abc', name: 'ok' } },
      });
      expect(result).toEqual({
        user: { profile: { accessToken: '[REDACTED]', name: 'ok' } },
      });
    });

    it('redacts the Journal PIN fields', () => {
      const result = sanitizeLogValue({ pin: '123456', confirmPin: '123456' });
      expect(result).toEqual({ pin: '[REDACTED]', confirmPin: '[REDACTED]' });
    });

    it('recurses into each item of an array', () => {
      const result = sanitizeLogValue([{ token: 'abc' }, { name: 'ok' }]);
      expect(result).toEqual([{ token: '[REDACTED]' }, { name: 'ok' }]);
    });

    it('summarizes a Buffer instead of dumping it raw', () => {
      const buf = Buffer.from('hello');
      expect(sanitizeLogValue(buf)).toEqual({
        body_omitted: true,
        body_size_bytes: 5,
      });
    });

    it('leaves an Error instance untouched for pino\'s own err serializer', () => {
      const err = new Error('boom');
      expect(sanitizeLogValue(err)).toBe(err);
    });

    it('does not infinite-loop on a circular reference', () => {
      const obj: any = { name: 'a' };
      obj.self = obj;
      expect(() => sanitizeLogValue(obj)).not.toThrow();
    });

    it('leaves non-sensitive fields untouched', () => {
      expect(sanitizeLogValue({ question: 'Will I travel?' })).toEqual({
        question: 'Will I travel?',
      });
    });
  });

  describe('routeFromRequest', () => {
    it('prefers the matched Express route pattern when present', () => {
      const route = routeFromRequest({
        url: '/journal/entries/abc-123',
        raw: { route: { path: '/journal/entries/:id' } },
      });
      expect(route).toBe('/journal/entries/:id');
    });

    it('falls back to the URL with the querystring stripped', () => {
      const route = routeFromRequest({ url: '/journal/entries?foo=1' });
      expect(route).toBe('/journal/entries');
    });
  });

  describe('pinoHttp.hooks.logMethod', () => {
    it('deep-redacts sensitive bindings passed to any logger.*() call', () => {
      const { hooks } = loggerConfigFactory(makeConfig({})).pinoHttp;
      const method = jest.fn();
      hooks.logMethod.call(
        {},
        [{ apiKey: 'shh', ctx: { password: 'p' }, ok: 1 }, 'message'],
        method,
      );
      expect(method).toHaveBeenCalledWith(
        { apiKey: '[REDACTED]', ctx: { password: '[REDACTED]' }, ok: 1 },
        'message',
      );
    });

    it('leaves req/res/err bindings alone (handled by their own serializers)', () => {
      const { hooks } = loggerConfigFactory(makeConfig({})).pinoHttp;
      const method = jest.fn();
      const reqStub = { headers: { authorization: 'Bearer x' } };
      hooks.logMethod.call({}, [{ req: reqStub }, 'msg'], method);
      expect(method).toHaveBeenCalledWith({ req: reqStub }, 'msg');
    });

    it('passes through a plain string message unchanged', () => {
      const { hooks } = loggerConfigFactory(makeConfig({})).pinoHttp;
      const method = jest.fn();
      hooks.logMethod.call({}, ['just a message'], method);
      expect(method).toHaveBeenCalledWith('just a message');
    });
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
      });
    });

    it('req serializer omits the full body at the default "info" LOG_LEVEL', () => {
      const { serializers } = loggerConfigFactory(makeConfig({})).pinoHttp;
      const result = serializers.req({
        id: 'r1',
        method: 'POST',
        url: '/x',
        query: {},
        params: {},
        headers: {},
        raw: { body: { email: 'a@b.com' } },
      });

      expect(result).not.toHaveProperty('body');
    });

    it('req serializer includes the body when LOG_LEVEL is turned down to debug', () => {
      const { serializers } = loggerConfigFactory(
        makeConfig({ LOG_LEVEL: 'debug' }),
      ).pinoHttp;
      const result = serializers.req({
        id: 'r1',
        method: 'POST',
        url: '/x',
        query: {},
        params: {},
        headers: {},
        raw: { body: { a: 1 } },
      });

      expect(result.body).toEqual({ a: 1 });
    });

    it('req serializer deep-redacts sensitive body fields at debug level', () => {
      const { serializers } = loggerConfigFactory(
        makeConfig({ LOG_LEVEL: 'debug' }),
      ).pinoHttp;
      const result = serializers.req({
        id: 'r1',
        method: 'POST',
        url: '/journal/pin',
        query: {},
        params: {},
        headers: {},
        raw: { body: { pin: '123456', confirmPin: '123456' } },
      });

      expect(result.body).toEqual({
        pin: '[REDACTED]',
        confirmPin: '[REDACTED]',
      });
    });

    it('req serializer includes a route pattern alongside the raw url', () => {
      const { serializers } = loggerConfigFactory(makeConfig({})).pinoHttp;
      const result = serializers.req({
        id: 'r1',
        method: 'GET',
        url: '/journal/entries/abc-123',
        query: {},
        params: { id: 'abc-123' },
        headers: {},
        raw: { route: { path: '/journal/entries/:id' } },
      });

      expect(result).toMatchObject({
        url: '/journal/entries/abc-123',
        route: '/journal/entries/:id',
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
