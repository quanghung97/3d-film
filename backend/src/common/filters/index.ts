import {
  ExceptionFilter,
  Catch,
  ArgumentsHost,
  HttpException,
  HttpStatus,
} from '@nestjs/common';
import { PinoLogger, InjectPinoLogger } from 'nestjs-pino';
import { Request, Response } from 'express';
import { I18nService, I18nContext } from 'nestjs-i18n';
import { Language } from '@common/enums';
import { AppException } from '../exceptions';

// Catalog envelope — the only error body shape the API emits (08-error-catalog.md).
type CatalogEnvelope = { error: string; code: string };

const FALLBACK_CODE = 'SRV-001';

// Global exception filter — the single sink that builds every error body.
// @Catch() with no argument catches EVERYTHING (HttpException + unknown throws).
@Catch()
export class AllExceptionsFilter implements ExceptionFilter {
  constructor(
    @InjectPinoLogger(AllExceptionsFilter.name)
    private readonly logger: PinoLogger,
    private readonly i18n: I18nService,
  ) {}

  catch(exception: unknown, host: ArgumentsHost) {
    const http = host.switchToHttp();
    const res = http.getResponse<Response>();

    // Compute effective lang with the correct precedence:
    //   1. req.user.language (JWT-authenticated; runs AFTER guards, so req.user is populated here)
    //   2. I18nContext.current()?.lang  (set by Accept-Language resolver via nestjs-i18n middleware)
    //   3. undefined  → I18nService falls back to fallbackLanguage ('en')
    const req = http.getRequest<Request & { user?: { language?: string } }>();
    const userLang = req?.user?.language;
    const LANGUAGE_VALUES = Object.values(Language) as string[];
    const effectiveLang: string | undefined =
      userLang !== undefined && LANGUAGE_VALUES.includes(userLang)
        ? userLang
        : (I18nContext.current()?.lang ?? undefined);

    const { status, body } = this.resolve(exception, effectiveLang);

    if (status >= Number(HttpStatus.INTERNAL_SERVER_ERROR)) {
      // Server-side only — never leak the stack to the client (NFR-OBSERV-001:
      // log the error/stack, not request bodies/PII).
      this.logger.error(
        exception instanceof Error ? exception.stack : String(exception),
      );
    }

    res.status(status).json(body);
  }

  private resolve(
    exception: unknown,
    lang: string | undefined,
  ): {
    status: number;
    body: CatalogEnvelope;
  } {
    // AppException carries a catalog code and optional interpolation args.
    // The human message is resolved here via I18nService.
    if (exception instanceof AppException) {
      const { code, args } = exception.getResponse() as {
        code: string;
        args?: Record<string, unknown>;
      };
      const translated = this.i18n.translate(`errors.${code}`, { lang, args });
      // nestjs-i18n returns the key string unchanged when the key is not found.
      const isMissing = translated === `errors.${code}`;
      let error: string;
      if (isMissing) {
        this.logger.warn(`Missing i18n key: errors.${code}`);
        error = this.i18n.translate(`errors.${FALLBACK_CODE}`, {
          lang,
        });
      } else {
        error = translated;
      }
      return { status: exception.getStatus(), body: { error, code } };
    }

    // Built-in HttpException (NotFound/BadRequest/…): keep the real HTTP status,
    // but there is no catalog code on it — emit the generic SRV-001.
    if (exception instanceof HttpException) {
      return {
        status: exception.getStatus(),
        body: {
          error: this.i18n.translate(`errors.${FALLBACK_CODE}`, {
            lang,
          }),
          code: FALLBACK_CODE,
        },
      };
    }

    // Unknown error / anything else — scrub to a generic 500. Internals stay
    // server-side (logged above); the client gets a fixed message.
    return {
      status: HttpStatus.INTERNAL_SERVER_ERROR,
      body: {
        error: this.i18n.translate(`errors.${FALLBACK_CODE}`, {
          lang,
        }),
        code: FALLBACK_CODE,
      },
    };
  }
}
