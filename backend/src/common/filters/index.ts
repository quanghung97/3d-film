import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  HttpException,
  HttpStatus,
} from '@nestjs/common';
import { InjectPinoLogger, PinoLogger } from 'nestjs-pino';
import { Request, Response } from 'express';
import { I18nContext, I18nService } from 'nestjs-i18n';

import type { ApiErrorResponse } from '@common/dto';
import { Language } from '@common/enums';
import { AppException } from '../exceptions';
import { routeFromRequest } from '../../config/logger.config';

const FALLBACK_CODE = 'SRV-001';

/** Formats every first-party JSON API failure with the shared response envelope. */
@Catch()
export class AllExceptionsFilter implements ExceptionFilter {
  constructor(
    @InjectPinoLogger(AllExceptionsFilter.name)
    private readonly logger: PinoLogger,
    private readonly i18n: I18nService,
  ) {}

  catch(exception: unknown, host: ArgumentsHost): void {
    const http = host.switchToHttp();
    const res = http.getResponse<Response>();
    const req = http.getRequest<
      Request & { id?: string; user?: { language?: string; userId?: string } }
    >();
    const shouldSkip = this.isRawProtocolRequest(req);
    const { status, body } = this.resolve(exception, req?.user?.language);

    if (status >= Number(HttpStatus.BAD_REQUEST)) {
      const details = {
        ...(req.id ? { request_id: req.id } : {}),
        ...(req.user?.userId ? { user_id: req.user.userId } : {}),
        method: req.method,
        route: routeFromRequest({ raw: req, url: req.url }),
        status_code: status,
        error_code: body.error.code,
      };
      // Explicit fields also cover failures in guards, before interceptors run.
      if (status >= Number(HttpStatus.INTERNAL_SERVER_ERROR)) {
        this.logger.error(
          { ...details, err: exception },
          'HTTP request failed',
        );
      } else {
        this.logger.warn(details, 'HTTP request failed');
      }
    }

    if (shouldSkip) {
      res.status(status).json({ error: body.message, code: body.error.code });
      return;
    }

    res.status(status).json(body);
  }

  private isRawProtocolRequest(req: Request): boolean {
    const path = req.path ?? req.url ?? '';
    return path.includes('/payments/webhooks/') || path === '/health';
  }

  private resolve(
    exception: unknown,
    userLanguage: string | undefined,
  ): { status: number; body: ApiErrorResponse } {
    const languageValues = Object.values(Language) as string[];
    const lang =
      userLanguage !== undefined && languageValues.includes(userLanguage)
        ? userLanguage
        : (I18nContext.current()?.lang ?? undefined);

    if (exception instanceof AppException) {
      const { code, args } = exception.getResponse() as {
        code: string;
        args?: Record<string, unknown>;
      };
      const translated = this.i18n.translate(`errors.${code}`, { lang, args });
      const isMissing = translated === `errors.${code}`;
      if (isMissing) {
        this.logger.warn(`Missing i18n key: errors.${code}`);
      }
      return {
        status: exception.getStatus(),
        body: this.errorBody(
          isMissing
            ? this.i18n.translate(`errors.${FALLBACK_CODE}`, { lang })
            : translated,
          code,
          args,
        ),
      };
    }

    if (exception instanceof HttpException) {
      const code = this.catalogCodeForHttpStatus(exception.getStatus());
      return {
        status: exception.getStatus(),
        body: this.errorBody(
          this.i18n.translate(`errors.${code}`, { lang }),
          code,
        ),
      };
    }

    return {
      status: HttpStatus.INTERNAL_SERVER_ERROR,
      body: this.errorBody(
        this.i18n.translate(`errors.${FALLBACK_CODE}`, { lang }),
        FALLBACK_CODE,
      ),
    };
  }

  private catalogCodeForHttpStatus(status: number): string {
    switch (status) {
      case Number(HttpStatus.BAD_REQUEST):
        return 'VAL-001';
      case Number(HttpStatus.UNAUTHORIZED):
        return 'AUTH-001';
      // AUTH-014, not AUTH-009: AUTH-009 now means "session revoked / account
      // being deleted" (401) and tells the user to sign in again. Reusing it
      // for a generic 403 would tell someone who merely lacks permission that
      // their session ended — wrong, and it would send a signed-in user to the
      // login screen for an authorization failure.
      case Number(HttpStatus.FORBIDDEN):
        return 'AUTH-014';
      case Number(HttpStatus.NOT_FOUND):
        return 'RES-001';
      case Number(HttpStatus.CONFLICT):
        return 'RES-002';
      case Number(HttpStatus.TOO_MANY_REQUESTS):
        return 'QUOTA-001';
      default:
        return FALLBACK_CODE;
    }
  }

  /**
   * `error.meta` carries an AppException's `args` so a client can act on the
   * values a code implies — AUTH-004's `lockedUntil` is the worked example:
   * without it the client would have to parse a localized sentence to render a
   * countdown. Args were previously used only to interpolate the message and
   * then discarded.
   *
   * Deliberately NOT merged into `fields`: that is typed `Record<string,
   * string[]>` here and in mobile's `api_response.dart`, so a scalar there
   * would break the client's parser. `meta` is omitted entirely when there are
   * no args, keeping the body byte-identical for every existing error.
   *
   * Only machine-readable, client-safe values belong in args. Every
   * AppException arg in `src/` today is a static `reason` string or that
   * timestamp.
   */
  private errorBody(
    message: string,
    code: string,
    args?: Record<string, unknown>,
  ): ApiErrorResponse {
    return {
      success: false,
      message,
      data: null,
      error: {
        code,
        fields: {},
        ...(args && Object.keys(args).length > 0 ? { meta: args } : {}),
      },
    };
  }
}
