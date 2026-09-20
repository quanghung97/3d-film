import { randomUUID } from 'crypto';
import type { ConfigService } from '@nestjs/config';
import type { Params } from 'nestjs-pino';
import type { IncomingMessage, ServerResponse } from 'http';
import type { LogFn } from 'pino';

import { getEnvVar } from '../common/helpers';

const REDACTED = '[REDACTED]';

/**
 * Key-name based redaction (vs. pino's static `redact.paths`, which only
 * matches a fixed path/depth). Matched against every object key at ANY
 * nesting depth, so a sensitive field is caught wherever it appears —
 * including the Journal `pin`/`confirmPin` fields, which a fixed path list
 * would otherwise miss.
 */
const SENSITIVE_KEY_RE =
  /pass(word)?|secret|token|authoriz|cookie|api[-_]?key|receipt|pin|otp|passcode/i;

const isSensitiveKey = (key: string): boolean => SENSITIVE_KEY_RE.test(key);

const shouldSanitize = (key: string): boolean =>
  key !== 'req' && key !== 'res' && key !== 'err';

/**
 * Recursively redacts sensitive fields by key name. `Error` instances pass
 * through unchanged so pino's own `err` serializer still gets the real
 * stack trace, and so do `Date`s (see below). A `Buffer` is summarized instead
 * of dumped raw (multipart/file bodies). A `WeakSet` guards against circular
 * references.
 */
export const sanitizeLogValue = (
  value: unknown,
  seen: WeakSet<object> = new WeakSet(),
): unknown => {
  if (value === null || typeof value !== 'object') return value;
  if (value instanceof Error) return value;
  // A Date has no own enumerable keys, so the Object.entries rebuild below
  // would flatten it to `{}` — making every logged timestamp look like a
  // serialization bug in the response itself. Pass it through intact.
  if (value instanceof Date) return value;
  if (Buffer.isBuffer(value)) {
    return { body_omitted: true, body_size_bytes: value.length };
  }
  if (seen.has(value)) return '[Circular]';
  seen.add(value);

  if (Array.isArray(value)) {
    return value.map((item) => sanitizeLogValue(item, seen));
  }

  return Object.fromEntries(
    Object.entries(value as Record<string, unknown>).map(([key, val]) => [
      key,
      isSensitiveKey(key) ? REDACTED : sanitizeLogValue(val, seen),
    ]),
  );
};

/** Sanitizes the bindings object passed to every logger.*() call, leaving
 * req/res/err alone (those are handled by pinoHttp's own serializers). Checks
 * the top-level key itself for sensitivity too (e.g. `apiKey: '...'`), not
 * just keys nested inside its value. */
const sanitizeLogBindings = (bindings: Record<string, unknown>) =>
  Object.fromEntries(
    Object.entries(bindings).map(([key, val]) => {
      if (!shouldSanitize(key)) return [key, val];
      return [key, isSensitiveKey(key) ? REDACTED : sanitizeLogValue(val)];
    }),
  );

/**
 * The matched Express route pattern (e.g. `/journal/entries/:id`) when
 * available, falling back to the request URL with the querystring stripped.
 * Grouping logs by pattern instead of the raw URL keeps log/dashboard
 * cardinality bounded — every distinct id doesn't become a distinct "URL".
 */
export const routeFromRequest = (req: {
  raw?: { route?: { path?: string }; originalUrl?: string };
  url?: string;
}): string => {
  const routePath = req.raw?.route?.path;
  if (routePath) return routePath;
  const url = req.raw?.originalUrl ?? req.url ?? '';
  return url.split('?')[0];
};

/**
 * nestjs-pino config factory — reads LOG_LEVEL/NODE_ENV via ConfigService
 * (never process.env directly), matching the throttlerConfigFactory shape.
 */
export const loggerConfigFactory = (
  configService: ConfigService<Record<string, unknown>>,
): Params => {
  const nodeEnv = getEnvVar<string>(configService, 'NODE_ENV', 'development');
  const isProd = nodeEnv === 'production';
  const logLevel = getEnvVar<string>(configService, 'LOG_LEVEL', 'info');
  // Only serialize the full req.body when LOG_LEVEL is turned down to debug/trace —
  // logging it on every request at the default 'info' level costs CPU/IO
  // serializing potentially large payloads on the hot path. Sensitive fields
  // are still redacted by key name whenever the body IS included.
  const includeReqBody = logLevel === 'debug' || logLevel === 'trace';

  return {
    pinoHttp: {
      genReqId: (req: IncomingMessage, res: ServerResponse): string => {
        const incoming = req.headers['x-request-id'];
        const id =
          (Array.isArray(incoming) ? incoming[0] : incoming) ?? randomUUID();
        res.setHeader('x-request-id', id);
        return id;
      },

      level: getEnvVar(configService, 'LOG_LEVEL', 'info'),

      transport: isProd
        ? undefined
        : {
            target: 'pino-pretty',
            options: {
              // Multi-line: a request/response body squeezed onto one line is
              // unreadable once it has more than a couple of fields.
              singleLine: false,
              translateTime: 'HH:MM:ss.l',
              ignore: 'pid,hostname',
            },
          },

      // Deep, key-name based redaction (see sanitizeLogValue/sanitizeLogBindings
      // above) applied to EVERY logger.*() call app-wide, not just pinoHttp's
      // own req/res serialization — replaces the old static redact.paths list,
      // which only matched a fixed path/depth.
      hooks: {
        logMethod(inputArgs: Parameters<LogFn>, method: LogFn) {
          const [first, ...rest] = inputArgs;
          if (first && typeof first === 'object') {
            return method.apply(this, [
              sanitizeLogBindings(first as Record<string, unknown>),
              ...rest,
            ] as Parameters<LogFn>);
          }
          return method.apply(this, inputArgs);
        },
      },

      serializers: {
        req: (req) => {
          const originalUrl = req.raw?.originalUrl ?? req.url;
          const userId = req.raw?.user?.userId;

          return {
            id: req.id,
            method: req.method,
            url: originalUrl,
            route: routeFromRequest(req),
            query: sanitizeLogValue(req.query),
            params: sanitizeLogValue(req.params),
            ...(userId ? { userId } : {}),
            userAgent: req.headers?.['user-agent'],
            ip:
              req.headers?.['x-forwarded-for'] ??
              req.raw?.socket?.remoteAddress,
            ...(includeReqBody
              ? { body: sanitizeLogValue(req.raw?.body) }
              : {}),
          };
        },
        res: (res) => ({
          statusCode: res.statusCode,
        }),
      },

      customLogLevel: (_req, res, err) => {
        if (err || res.statusCode >= 500) return 'error';
        if (res.statusCode >= 400) return 'warn';
        return 'info';
      },

      customSuccessMessage: (req, res, responseTime) => {
        const url =
          (req as IncomingMessage & { originalUrl?: string }).originalUrl ??
          req.url;
        return `${req.method} ${url} ${res.statusCode} ${responseTime}ms`;
      },

      customErrorMessage: (req, res, err) => {
        const url =
          (req as IncomingMessage & { originalUrl?: string }).originalUrl ??
          req.url;
        return `${req.method} ${url} ${res.statusCode} - ${err.message}`;
      },

      // Skip health checks so they don't spam access logs.
      autoLogging: {
        ignore: (req) => {
          const url = req.url ?? '';
          return url === '/health' || url === '/favicon.ico';
        },
      },
    },
  };
};
