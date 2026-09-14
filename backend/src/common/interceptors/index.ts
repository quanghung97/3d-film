import {
  Injectable,
  NestInterceptor,
  ExecutionContext,
  CallHandler,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import type { Request } from 'express';
import { map, Observable } from 'rxjs';

import { SKIP_API_ENVELOPE_KEY } from '@common/decorators';
import type { ApiResponse, PaginatedResponseDto } from '@common/dto';

/** Wraps normal first-party JSON controller responses in the shared API envelope. */
@Injectable()
export class TransformInterceptor implements NestInterceptor {
  constructor(private readonly reflector: Reflector) {}

  intercept(
    context: ExecutionContext,
    next: CallHandler,
  ): Observable<ApiResponse<unknown> | unknown> {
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

/** Placeholder for request/response logging wiring. */
@Injectable()
export class LoggingInterceptor implements NestInterceptor {
  intercept(context: ExecutionContext, next: CallHandler): Observable<any> {
    return next.handle();
  }
}
