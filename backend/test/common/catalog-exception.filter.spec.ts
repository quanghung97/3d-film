// @ts-nocheck
import { jest } from '@jest/globals';
import { ArgumentsHost, NotFoundException } from '@nestjs/common';
import { I18nService } from 'nestjs-i18n';

import { AppException } from '@/common/exceptions';
import { AllExceptionsFilter } from '@/common/filters';
import { pinoLoggerStub } from '../config/logger-stub';

type CapturedResponse = {
  statusCode: number | undefined;
  body: unknown;
};

/**
 * Build a fake ArgumentsHost whose switchToHttp() exposes both getResponse()
 * and getRequest(). The optional `user` argument populates req.user so
 * precedence tests can verify that req.user.language overrides the header lang.
 */
function buildHost(user?: { language?: string }): {
  host: ArgumentsHost;
  captured: CapturedResponse;
} {
  const captured: CapturedResponse = { statusCode: undefined, body: undefined };
  const json = jest.fn((body: unknown) => {
    captured.body = body;
  });
  const status = jest.fn((code: number) => {
    captured.statusCode = code;
    return { json };
  });
  const response = { status };
  const request = user !== undefined ? { user } : {};
  const host = {
    switchToHttp: () => ({
      getResponse: () => response,
      getRequest: () => request,
    }),
  } as unknown as ArgumentsHost;
  return { host, captured };
}

/**
 * Fake I18nService: returns a known translation per key, or the key string
 * verbatim (nestjs-i18n's "not found" behaviour) for unknown keys.
 */
const TRANSLATIONS: Record<string, string> = {
  'errors.SRV-001': 'Internal server error',
  'errors.QUOTA-002': 'Quota exceeded',
  'errors.AUTH-005': 'Token invalid',
};

const translateFn = jest.fn(
  (key: string, _opts?: unknown): string => TRANSLATIONS[key] ?? key, // return key verbatim if not found (nestjs-i18n behaviour)
);

const fakeI18n = {
  translate: translateFn,
} as unknown as I18nService;

// I18nContext.current() is called inside the filter to get the lang.
// In unit tests there is no active request context so it returns undefined —
// that is fine; the filter handles undefined lang gracefully.
jest.mock('nestjs-i18n', () => ({
  ...jest.requireActual('nestjs-i18n'),
  I18nContext: { current: () => ({ lang: 'en' }) },
}));

describe('AllExceptionsFilter (catalog envelope, i18n)', () => {
  let filter: AllExceptionsFilter;

  beforeEach(() => {
    translateFn.mockClear();
    filter = new AllExceptionsFilter(pinoLoggerStub(), fakeI18n);
  });

  it('maps an AppException to its status with translated message', () => {
    const { host, captured } = buildHost();

    filter.catch(new AppException('QUOTA-002', 429), host);

    expect(captured.statusCode).toBe(429);
    expect(captured.body).toEqual({
      success: false,
      message: 'Quota exceeded',
      data: null,
      error: { code: 'QUOTA-002', fields: {} },
    });
    expect(translateFn).toHaveBeenCalledWith(
      'errors.QUOTA-002',
      expect.anything(),
    );
    // Lang-passing guarantee: the filter reads I18nContext.current()?.lang and
    // forwards it to translate under the `lang` key — this is the forwarding the
    // resolver-level Option B tests in locale-resolution.spec.ts cannot assert.
    //
    // NOTE: under ts-jest ESM (useESM:true), jest.mock cannot re-bind the
    // statically-imported I18nContext inside the already-loaded filter module, so
    // the filter calls the REAL I18nContext.current(), which returns undefined when
    // there is no active request CLS context. The honest, verifiable invariant is
    // therefore: the filter forwards EXACTLY that context value (undefined here)
    // under the `lang` key — never a hard-coded or dropped value. In a live request
    // the CLS context supplies the resolved locale ('vi'/'en') and it flows through
    // this same path unchanged.
    const realCtxLang = jest
      .requireActual('nestjs-i18n')
      .I18nContext.current()?.lang;
    const [, opts] = translateFn.mock.calls[0] as [
      string,
      { lang?: string; args?: unknown },
    ];
    expect(opts).toHaveProperty('lang');
    expect(opts.lang).toBe(realCtxLang);
  });

  it('forwards args to i18n.translate', () => {
    const { host, captured } = buildHost();
    const args = { limit: 10 };

    filter.catch(new AppException('QUOTA-002', 429, args), host);

    expect(captured.statusCode).toBe(429);
    expect(translateFn).toHaveBeenCalledWith(
      'errors.QUOTA-002',
      expect.objectContaining({ args }),
    );
  });

  it('falls back to SRV-001 message on missing key but keeps the original code', () => {
    const { host, captured } = buildHost();

    // 'errors.AUTH-999' is not in TRANSLATIONS, so translate returns the key string
    filter.catch(new AppException('AUTH-999', 401), host);

    expect(captured.statusCode).toBe(401);
    expect(captured.body).toEqual({
      success: false,
      message: 'Internal server error', // SRV-001 message
      data: null,
      error: { code: 'AUTH-999', fields: {} }, // original code preserved
    });
    expect(translateFn).toHaveBeenCalledWith(
      'errors.SRV-001',
      expect.anything(),
    );
  });

  it('maps a built-in NotFoundException to status 404 and RES-001', () => {
    const { host, captured } = buildHost();

    filter.catch(new NotFoundException('nope'), host);

    expect(captured.statusCode).toBe(404);
    expect(captured.body).toEqual({
      success: false,
      message: 'errors.RES-001',
      data: null,
      error: { code: 'RES-001', fields: {} },
    });
    const body = captured.body as Record<string, unknown>;
    expect(body.stack).toBeUndefined();
  });

  it('scrubs an unknown Error to a generic 500 SRV-001 without a stack', () => {
    const { host, captured } = buildHost();

    filter.catch(new Error('boom'), host);

    expect(captured.statusCode).toBe(500);
    expect(captured.body).toMatchObject({
      success: false,
      message: 'Internal server error',
      data: null,
      error: { code: 'SRV-001', fields: {} },
    });
    const body = captured.body as Record<string, unknown>;
    expect(body.stack).toBeUndefined();
    expect(JSON.stringify(body)).not.toContain('boom');
  });

  it('preserves status and code for an auth AppException', () => {
    const { host, captured } = buildHost();

    filter.catch(new AppException('AUTH-005', 401), host);

    expect(captured.statusCode).toBe(401);
    expect(captured.body).toEqual({
      success: false,
      message: 'Token invalid',
      data: null,
      error: { code: 'AUTH-005', fields: {} },
    });
  });

  it('calls logger.warn on missing i18n key', () => {
    const warnSpy = jest.spyOn(filter['logger'], 'warn');
    const { host } = buildHost();

    filter.catch(new AppException('AUTH-999', 401), host);

    expect(warnSpy).toHaveBeenCalledWith('Missing i18n key: errors.AUTH-999');
    warnSpy.mockRestore();
  });

  it('returns a valid { error, code } body when I18nContext.current() is undefined', () => {
    // Re-mock I18nContext.current() to return undefined for this test only.
    const i18nModule = jest.requireMock('nestjs-i18n');
    const original = i18nModule.I18nContext.current;
    i18nModule.I18nContext.current = () => undefined;

    const { host, captured } = buildHost();
    expect(() =>
      filter.catch(new AppException('QUOTA-002', 429), host),
    ).not.toThrow();
    // Fake translate is lang-agnostic, so QUOTA-002 still resolves to its mapped string.
    expect(captured.body).toEqual({
      success: false,
      message: 'Quota exceeded',
      data: null,
      error: { code: 'QUOTA-002', fields: {} },
    });

    i18nModule.I18nContext.current = original;
  });

  // ── Language precedence tests ────────────────────────────────────────────────
  // These tests verify the fix for the JWT-user-language precedence bug.
  // The filter's catch() runs AFTER guards (req.user is populated), so it is the
  // correct place to apply: req.user.language > I18nContext lang > fallback.
  //
  // NOTE (verified empirically in this repo): the module-level jest.mock above sets
  // I18nContext.current() to { lang: 'en' }, but under ts-jest ESM that mock does NOT
  // reach the filter's statically-imported I18nContext binding. Probing the running
  // filter showed: requireMock => { lang: 'en' }, requireActual => undefined, and the
  // value the FILTER actually forwards => undefined. So inside the filter,
  // I18nContext.current() resolves to the REAL (unmocked) implementation, which returns
  // undefined here (no live CLS request context). The context-lang in these tests is
  // therefore undefined, not 'en'. The key new assertion is #1: req.user.language is
  // forwarded as the `lang` option — proving it overrides the context lang (undefined
  // here) and is no longer ignored, regardless of what the middleware resolver produced.

  it('precedence 1: req.user.language (valid enum value) wins — translate is called with user lang', () => {
    // Authenticated Vietnamese user. In this test the filter's I18nContext lang is
    // undefined (the mock does not reach the filter under ESM — see NOTE above), so
    // this proves req.user.language='vi' overrides an undefined context lang. In a live
    // request the context lang would be the Accept-Language value (e.g. 'en') and the
    // same override path makes 'vi' win over it.
    const { host, captured } = buildHost({ language: 'vi' });

    filter.catch(new AppException('QUOTA-002', 429), host);

    expect(captured.statusCode).toBe(429);
    expect(captured.body).toEqual({
      success: false,
      message: 'Quota exceeded',
      data: null,
      error: { code: 'QUOTA-002', fields: {} },
    });

    // The critical assertion: translate was called with lang: 'vi' — not undefined or 'en'.
    const [, opts] = translateFn.mock.calls[0] as [string, { lang?: string }];
    expect(opts.lang).toBe('vi');
  });

  it('precedence 2: no req.user (anonymous) — translate is called with I18nContext lang (undefined in tests, as documented)', () => {
    // Anonymous request: req has no .user property.
    const { host } = buildHost();

    filter.catch(new AppException('QUOTA-002', 429), host);

    const [, opts] = translateFn.mock.calls[0] as [string, { lang?: string }];
    // In tests I18nContext.current() returns undefined (no CLS), so effectiveLang is also undefined.
    // In production with a live request it would be the Accept-Language resolved value.
    const realCtxLang = jest
      .requireActual('nestjs-i18n')
      .I18nContext.current()?.lang;
    expect(opts.lang).toBe(realCtxLang); // undefined — matches real runtime context
  });

  it('precedence 3: req.user.language with invalid enum value is ignored — falls through to I18nContext lang', () => {
    // 'xx' is not a valid Language enum value; filter must ignore it and use I18nContext lang instead.
    const { host, captured } = buildHost({ language: 'xx' });

    filter.catch(new AppException('QUOTA-002', 429), host);

    expect(captured.body).toEqual({
      success: false,
      message: 'Quota exceeded',
      data: null,
      error: { code: 'QUOTA-002', fields: {} },
    });

    const [, opts] = translateFn.mock.calls[0] as [string, { lang?: string }];
    // 'xx' is invalid → effectiveLang falls to I18nContext.current()?.lang (undefined in tests).
    const realCtxLang = jest
      .requireActual('nestjs-i18n')
      .I18nContext.current()?.lang;
    expect(opts.lang).toBe(realCtxLang); // not 'xx'
    expect(opts.lang).not.toBe('xx');
  });
});
