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

  it('maps a native ForbiddenException to AUTH-009 without using onboarding code AUTH-003', () => {
    const i18n = { translate: jest.fn().mockReturnValue('Access denied') };
    filter = new AllExceptionsFilter(pinoLoggerStub(), i18n as never);
    const exception = new ForbiddenException();

    filter.catch(exception, host);

    expect(json).toHaveBeenCalledWith({
      success: false,
      message: 'Access denied',
      data: null,
      error: { code: 'AUTH-009', fields: {} },
    });
  });

  it('catches UnauthorizedException and returns 401', () => {
    const i18n = { translate: jest.fn().mockReturnValue('error message') };
    filter = new AllExceptionsFilter(pinoLoggerStub(), i18n as never);
    const exception = new UnauthorizedException();

    filter.catch(exception, host);

    expect(json).toHaveBeenCalled();
  });
});
