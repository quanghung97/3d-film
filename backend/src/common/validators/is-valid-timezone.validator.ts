import {
  registerDecorator,
  ValidatorConstraint,
  ValidatorConstraintInterface,
  ValidationOptions,
} from 'class-validator';

/**
 * Validates that a string is a recognised IANA timezone identifier.
 *
 * Uses `new Intl.DateTimeFormat('en-GB', { timeZone: tz })` — if the runtime
 * accepts the value without throwing it is a valid IANA zone.  This deliberately
 * avoids `Intl.supportedValuesOf('timeZone')` which only returns canonical names
 * and would wrongly reject valid aliases such as `Asia/Ho_Chi_Minh`.
 */
@ValidatorConstraint({ name: 'isValidTimezone', async: false })
export class IsValidTimezoneConstraint implements ValidatorConstraintInterface {
  validate(value: unknown): boolean {
    if (typeof value !== 'string' || value.trim() === '') return false;
    try {
      new Intl.DateTimeFormat('en-GB', { timeZone: value });
      return true;
    } catch {
      return false;
    }
  }

  defaultMessage(): string {
    return 'timezone must be a valid IANA timezone identifier';
  }
}

export function IsValidTimezone(validationOptions?: ValidationOptions) {
  return function (object: object, propertyName: string) {
    registerDecorator({
      target: object.constructor,
      propertyName,
      options: validationOptions,
      constraints: [],
      validator: IsValidTimezoneConstraint,
    });
  };
}
