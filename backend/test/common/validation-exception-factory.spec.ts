// @ts-nocheck
/**
 * Unit tests for validationExceptionFactory.
 * No Nest app boot, no env, no DB required — purely functional.
 */

import { ValidationError } from 'class-validator';
import { validationExceptionFactory } from '@common/pipes';
import { AppException } from '@common/exceptions';

function makeError(constraints: Record<string, string>): ValidationError {
  const e = new ValidationError();
  e.property = 'field';
  e.constraints = constraints;
  return e;
}

describe('validationExceptionFactory', () => {
  it('returns AppException(VAL-001, 400) for a generic constraint message', () => {
    const errors = [makeError({ isString: 'x must be a string' })];
    const result = validationExceptionFactory(errors);
    expect(result).toBeInstanceOf(AppException);
    expect(result.code).toBe('VAL-001');
    expect(result.getStatus()).toBe(400);
  });

  it('returns AppException with the VAL-tagged code when a constraint message matches', () => {
    const errors = [makeError({ maxLength: 'VAL-003' })];
    const result = validationExceptionFactory(errors);
    expect(result).toBeInstanceOf(AppException);
    expect(result.code).toBe('VAL-003');
    expect(result.getStatus()).toBe(400);
  });

  it('picks the first VAL-tagged field in declaration order when multiple errors exist', () => {
    // Second error has VAL-002, third has VAL-003 — first match should be VAL-002
    const errors = [
      makeError({ isString: 'must be a string' }), // no VAL code
      makeError({ arrayMaxSize: 'VAL-002' }), // first VAL code
      makeError({ maxLength: 'VAL-003' }), // would be picked if above absent
    ];
    const result = validationExceptionFactory(errors);
    expect(result.code).toBe('VAL-002');
  });

  it('returns VAL-001 for empty constraints object', () => {
    const e = new ValidationError();
    e.property = 'field';
    e.constraints = {};
    const result = validationExceptionFactory([e]);
    expect(result.code).toBe('VAL-001');
  });

  it('returns VAL-001 for empty errors array', () => {
    const result = validationExceptionFactory([]);
    expect(result.code).toBe('VAL-001');
  });

  it('returns VAL-001 when error has no constraints property', () => {
    const e = new ValidationError();
    e.property = 'field';
    // constraints intentionally left undefined
    const result = validationExceptionFactory([e]);
    expect(result.code).toBe('VAL-001');
  });

  it('picks up VAL code from a nested child error', () => {
    const parent = new ValidationError();
    parent.property = 'nested';
    parent.constraints = undefined;
    const child = makeError({ maxLength: 'VAL-003' });
    parent.children = [child];

    const result = validationExceptionFactory([parent]);
    expect(result.code).toBe('VAL-003');
  });

  it('does NOT match partial VAL-code strings (e.g. "value is VAL-003" as message)', () => {
    // The regex requires the full string to be exactly /^VAL-\d+$/
    const errors = [makeError({ maxLength: 'value is VAL-003 or something' })];
    const result = validationExceptionFactory(errors);
    expect(result.code).toBe('VAL-001');
  });
});
