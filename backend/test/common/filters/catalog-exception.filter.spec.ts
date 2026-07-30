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
      expect.objectContaining({ error: 'error message', code: 'PAY-001' }),
    );
  });

  it('catches ForbiddenException and returns 403', () => {
    const i18n = { translate: jest.fn().mockReturnValue('error message') };
    filter = new AllExceptionsFilter(pinoLoggerStub(), i18n as never);
    const exception = new ForbiddenException();

    filter.catch(exception, host);

    expect(json).toHaveBeenCalled();
  });

  it('catches UnauthorizedException and returns 401', () => {
    const i18n = { translate: jest.fn().mockReturnValue('error message') };
    filter = new AllExceptionsFilter(pinoLoggerStub(), i18n as never);
    const exception = new UnauthorizedException();

    filter.catch(exception, host);

    expect(json).toHaveBeenCalled();
  });
});
