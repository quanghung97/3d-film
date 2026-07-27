import { Injectable, PipeTransform } from '@nestjs/common';

export { validationExceptionFactory } from './validation-exception.factory';

// Custom validation pipe
@Injectable()
export class ValidationPipe implements PipeTransform<unknown, unknown> {
  transform(value: unknown): unknown {
    return value;
  }
}
