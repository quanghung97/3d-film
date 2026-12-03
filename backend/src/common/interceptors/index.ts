import {
  HttpException,
  Injectable,
  NestInterceptor,
  ExecutionContext,
  CallHandler,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Reflector } from '@nestjs/core';
import type { Request, Response } from 'express';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import { map, Observable, tap } from 'rxjs';

import { SKIP_API_ENVELOPE_KEY } from '@common/decorators';
import type { ApiResponse, PaginatedResponseDto } from '@common/dto';
import { getEnvVar } from '@common/helpers';

export { RequestLogContextInterceptor } from './request-log-context.interceptor';

/** Wraps normal first-party JSON controller responses in the shared API envelope. */
@Injectable()
export class TransformInterceptor implements NestInterceptor {
  constructor(private readonly reflector: Reflector) {}

  intercept(context: ExecutionContext, next: CallHandler): Observable<unknown> {
    const shouldSkip = this.reflector.getAllAndOverride<boolean>(
      SKIP_API_ENVELOPE_KEY,
      [context.getHandler(), context.getClass()],
    );
    const request = context.switchToHttp().getRequest<Request>();
    if (context.getType() !== 'http') {
      return next.handle();
    }

    const response = context.switchToHttp().getResponse<{
      locals?: Record<string, unknown>;
    }>();
    if (shouldSkip || request.path.startsWith('/payments/webhooks/')) {
      response.locals ??= {};
      response.locals[SKIP_API_ENVELOPE_KEY] = true;
      return next.handle();
    }

    return next.handle().pipe(map((value) => this.toResponse(value)));
  }

  private toResponse(value: unknown): ApiResponse<unknown> {
    if (this.isPaginated(value)) {
      return {
        success: true,
        message: 'OK',
        data: value.data,
        meta: value.meta,
      };
    }

    return {
      success: true,
      message: 'OK',
      data: value ?? null,
    };
  }

  private isPaginated(value: unknown): value is PaginatedResponseDto<unknown> {
    return (
      typeof value === 'object' &&
      value !== null &&
      Array.isArray((value as { data?: unknown }).data) &&
      'meta' in value
    );
  }
}

/**
 * Full request/response logger — development only. Registered ahead of
 * `TransformInterceptor` (see app.module.ts) so it observes the final
 * client-facing envelope, not the controller's raw return value. Bindings
 * pass through the same key-name redaction as every other `logger.*()` call
 * (see `config/logger.config.ts` `hooks.logMethod`), so secrets/tokens stay
 * scrubbed even though this is dev-only.
 */
@Injectable()
export class LoggingInterceptor implements NestInterceptor {
  private readonly isDev: boolean;

  constructor(
    @InjectPinoLogger(LoggingInterceptor.name)
    private readonly logger: PinoLogger,
    configService: ConfigService,
  ) {
    const nodeEnv = getEnvVar<string>(configService, 'NODE_ENV', 'development');
    this.isDev = nodeEnv === 'development';
  }

  intercept(context: ExecutionContext, next: CallHandler): Observable<unknown> {
    if (!this.isDev || context.getType() !== 'http') {
      return next.handle();
    }

    const req = context.switchToHttp().getRequest<Request>();
    // Stripe et al. post raw, potentially large binary payloads here — the
    // shared body-part is a Buffer, not JSON worth pretty-printing.
    if (req.path.startsWith('/payments/webhooks/')) {
      return next.handle();
    }

    const res = context.switchToHttp().getResponse<Response>();
    const url = req.originalUrl ?? req.url;
    const logResponseBody = !req.path.endsWith('/vedic/chart-film');
    const startedAt = process.hrtime.bigint();

    this.logger.info(
      {
        method: req.method,
        url,
        headers: req.headers,
        query: req.query,
        params: req.params,
        body: req.body,
      },
      `--> ${req.method} ${url}`,
    );

    return next.handle().pipe(
      tap({
        next: (data) => {
          const durationMs = this.elapsedMs(startedAt);
          this.logger.info(
            {
              method: req.method,
              url,
              statusCode: res.statusCode,
              durationMs,
              ...(logResponseBody ? { body: data } : {}),
            },
            `<-- ${req.method} ${url} ${res.statusCode} ${durationMs}ms`,
          );
        },
        error: (error: unknown) => {
          const durationMs = this.elapsedMs(startedAt);
          // res.statusCode is still whatever it was before the exception
          // filter runs (often the default 200) — an HttpException already
          // knows its real status, so prefer that over the stale response.
          const statusCode =
            error instanceof HttpException ? error.getStatus() : res.statusCode;
          this.logger.error(
            {
              method: req.method,
              url,
              statusCode,
              durationMs,
              requestBody: req.body,
              error: this.describeError(error),
            },
            `<-- ${req.method} ${url} ${statusCode} failed after ${durationMs}ms`,
          );
        },
      }),
    );
  }

  /**
   * `error.message` on an `HttpException` built from a non-string response
   * body (e.g. `AppException`'s `{code, args}`) falls back to a useless
   * humanized class name ("App Exception") — the real detail is in
   * `getResponse()`. Extract both, plus the stack, for anything else.
   */
  private describeError(error: unknown): Record<string, unknown> {
    if (error instanceof HttpException) {
      return {
        name: error.constructor.name,
        status: error.getStatus(),
        response: error.getResponse(),
        stack: error.stack,
      };
    }
    if (error instanceof Error) {
      return {
        name: error.constructor.name,
        message: error.message,
        stack: error.stack,
      };
    }
    return { value: String(error) };
  }

  private elapsedMs(startedAt: bigint): number {
    return Math.round(Number(process.hrtime.bigint() - startedAt) / 1e6);
  }
}
