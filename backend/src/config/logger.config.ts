import { randomUUID } from 'crypto';
import type { ConfigService } from '@nestjs/config';
import type { Params } from 'nestjs-pino';
import type { IncomingMessage, ServerResponse } from 'http';

import { getEnvVar } from '../common/helpers';

/**
 * Paths redacted from logs. Pino uses JSONPath-like syntax. Covers request
 * headers, the auth/IAP request-body fields this backend actually has (no
 * password field — social login + IAP receipt verification only), and
 * response Set-Cookie.
 */
const REDACT_PATHS = [
  'req.headers.authorization',
  'req.headers.cookie',
  'req.headers["x-api-key"]',
  'req.body.id_token',
  'req.body.refresh_token',
  'req.body.receiptData',
  'res.headers["set-cookie"]',
  '*.accessToken',
  '*.refreshToken',
  '*.idToken',
  '*.receiptData',
];

/**
 * nestjs-pino config factory — reads LOG_LEVEL/NODE_ENV via ConfigService
 * (never process.env directly), matching the throttlerConfigFactory shape.
 */
export const loggerConfigFactory = (
  configService: ConfigService<Record<string, unknown>>,
): Params => {
  const nodeEnv = getEnvVar<string>(configService, 'NODE_ENV', 'development');
  const isProd = nodeEnv === 'production';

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
              singleLine: true,
              translateTime: 'HH:MM:ss.l',
              ignore: 'pid,hostname',
            },
          },

      redact: {
        paths: REDACT_PATHS,
        censor: '[REDACTED]',
      },

      serializers: {
        req: (req) => {
          const originalUrl = req.raw?.originalUrl ?? req.url;
          const userId = req.raw?.user?.userId;

          return {
            id: req.id,
            method: req.method,
            url: originalUrl,
            query: req.query,
            params: req.params,
            ...(userId ? { userId } : {}),
            userAgent: req.headers?.['user-agent'],
            ip:
              req.headers?.['x-forwarded-for'] ??
              req.raw?.socket?.remoteAddress,
            body: req.raw?.body,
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
