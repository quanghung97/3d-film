import { ValidationError } from 'class-validator';
import { AppException } from '@common/exceptions';

const VAL_CODE_RE = /^VAL-\d+$/;

/**
 * Walks a list of ValidationErrors (plus child errors, arbitrarily deep) for
 * robustness. For each error it inspects the constraint message strings:
 * - If any message matches /^VAL-\d+$/ that code is used (first match wins,
 *   in declaration order).
 * - Otherwise the generic VAL-001 is used.
 *
 * Returns a new AppException(code, 400) suitable for throwing from an
 * exceptionFactory in ValidationPipe.
 */
export function validationExceptionFactory(
  errors: ValidationError[],
): AppException {
  for (const error of errors) {
    const code = extractValCode(error);
    if (code) return new AppException(code, 400);
  }
  return new AppException('VAL-001', 400);
}

function extractValCode(error: ValidationError): string | null {
  // Check own constraints first.
  if (error.constraints) {
    for (const message of Object.values(error.constraints)) {
      if (VAL_CODE_RE.test(message)) return message;
    }
  }
  // Recurse into children (nested DTOs) to find a VAL-tagged constraint.
  if (error.children) {
    for (const child of error.children) {
      const code = extractValCode(child);
      if (code) return code;
    }
  }
  return null;
}
