import { HttpException } from '@nestjs/common';

// Base catalog exception. Carries a machine `code` (08-error-catalog.md), an
// HTTP status, and optional interpolation args. The human message is resolved by
// the global filter via I18nService — no free-text message is stored here.
export class AppException extends HttpException {
  constructor(
    public readonly code: string,
    status: number,
    public readonly args?: Record<string, unknown>,
  ) {
    super({ code, args }, status);
  }
}

// Minimal domain factories for the MVP foundation/identity prefixes only (YAGNI).
export class AuthException extends AppException {
  constructor(code: string, status = 401, args?: Record<string, unknown>) {
    super(code, status, args);
  }
}

export class QuotaException extends AppException {
  constructor(code: string, status = 429, args?: Record<string, unknown>) {
    super(code, status, args);
  }
}
