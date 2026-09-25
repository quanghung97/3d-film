// @ts-nocheck
import 'reflect-metadata';
import { jest } from '@jest/globals';
import { ForbiddenException, UnauthorizedException } from '@nestjs/common';
import type { ArgumentsHost } from '@nestjs/common';

import { AllExceptionsFilter } from '@/common/filters';
import { AppException } from '@/common/exceptions';
import { pinoLoggerStub } from '../../config/logger-stub';

describe('AllExceptionsFilter', () => {
  let filter: AllExceptionsFilter;
  let json: jest.Mock;
  let host: ArgumentsHost;

  beforeEach(() => {
    json = jest.fn();
    host = {
      switchToHttp: () => ({
        getResponse: () => ({ status: jest.fn().mockReturnValue({ json }) }),
        getRequest: () => ({ user: undefined }),
      }),
    } as unknown as ArgumentsHost;
  });

  it('catches AppException and returns its code + status', () => {
    const i18n = { translate: jest.fn().mockReturnValue('error message') };
    filter = new AllExceptionsFilter(pinoLoggerStub(), i18n as never);
    const exception = new AppException('PAY-001', 400);

    filter.catch(exception, host);

    expect(json).toHaveBeenCalledWith(
      expect.objectContaining({
        success: false,
        message: 'error message',
        data: null,
        error: { code: 'PAY-001', fields: {} },
      }),
    );
  });

  // AUTH-014, not AUTH-009: AUTH-009 was repurposed for "session revoked /
  // account being deleted" (401). A generic 403 must not tell a signed-in user
  // their session ended and send them to the login screen. The original intent
  // of this test — a generic 403 never borrows a specific auth code — is
  // unchanged; only the code it maps to moved.
  it('maps a native ForbiddenException to AUTH-014 without using onboarding code AUTH-003', () => {
    const i18n = { translate: jest.fn().mockReturnValue('Access denied') };
    filter = new AllExceptionsFilter(pinoLoggerStub(), i18n as never);
    const exception = new ForbiddenException();

    filter.catch(exception, host);

    expect(json).toHaveBeenCalledWith({
      success: false,
      message: 'Access denied',
      data: null,
      error: { code: 'AUTH-014', fields: {} },
    });
  });

  it('catches UnauthorizedException and returns 401', () => {
    const i18n = { translate: jest.fn().mockReturnValue('error message') };
    filter = new AllExceptionsFilter(pinoLoggerStub(), i18n as never);
    const exception = new UnauthorizedException();

    filter.catch(exception, host);

    expect(json).toHaveBeenCalled();
  });

  it("surfaces an AppException's args in error.meta", () => {
    // Args were previously used only to interpolate the translated message and
    // then dropped, so a machine-readable value like the journal lockout
    // deadline could never reach the client — it could not render a countdown
    // from a localized sentence without parsing prose.
    const i18n = { translate: jest.fn().mockReturnValue('Journal locked') };
    filter = new AllExceptionsFilter(pinoLoggerStub(), i18n as never);
    const lockedUntil = '2026-09-21T12:00:00.000Z';

    filter.catch(new AppException('AUTH-004', 423, { lockedUntil }), host);

    expect(json).toHaveBeenCalledWith({
      success: false,
      message: 'Journal locked',
      data: null,
      error: { code: 'AUTH-004', fields: {}, meta: { lockedUntil } },
    });
  });

  it('omits meta entirely when an AppException carries no args', () => {
    // Existing error bodies must stay byte-identical: `fields` keeps its
    // Record<string, string[]> contract and no new key appears.
    const i18n = { translate: jest.fn().mockReturnValue('error message') };
    filter = new AllExceptionsFilter(pinoLoggerStub(), i18n as never);

    filter.catch(new AppException('PAY-001', 400), host);

    const body = json.mock.calls[0][0];
    expect(body.error).toEqual({ code: 'PAY-001', fields: {} });
    expect('meta' in body.error).toBe(false);
  });
});
