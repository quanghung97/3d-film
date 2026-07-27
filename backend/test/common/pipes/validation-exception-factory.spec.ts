// @ts-nocheck
import 'reflect-metadata';
import { ValidationError } from '@nestjs/common';
import { validationExceptionFactory } from '@/common/pipes';

describe('validationExceptionFactory', () => {
  it('formats a single validation error', () => {
    const errors: ValidationError[] = [
      {
        property: 'email',
        constraints: { isEmail: 'email must be a valid email' },
      },
    ];

    const exception = validationExceptionFactory(errors);
    expect(exception.getStatus()).toBe(400);
  });

  it('formats multiple validation errors', () => {
    const errors: ValidationError[] = [
      {
        property: 'email',
        constraints: { isEmail: 'email must be a valid email' },
      },
      {
        property: 'password',
        constraints: {
          minLength: 'password must be at least 6 characters',
        },
      },
    ];

    const exception = validationExceptionFactory(errors);
    expect(exception.getStatus()).toBe(400);
  });
});
