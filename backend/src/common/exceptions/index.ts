export * from './app.exception';

// Custom exceptions
export class BusinessException extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'BusinessException';
  }
}

export class TenantException extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'TenantException';
  }
}

export class ValidationException extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'ValidationException';
  }
}
