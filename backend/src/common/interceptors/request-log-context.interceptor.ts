import {
  CallHandler,
  ExecutionContext,
  Injectable,
  NestInterceptor,
} from '@nestjs/common';
import { Observable } from 'rxjs';
import type { Logger } from 'pino';

type AuthenticatedRequest = {
  user?: { userId?: string };
  log?: Logger;
};

/**
 * Adds the authenticated caller after guards run. Pino's request logger is
 * shared by nestjs-pino's request store and its automatic response logging;
 * updating its bindings keeps both log paths associated with the same user.
 */
@Injectable()
export class RequestLogContextInterceptor implements NestInterceptor {
  intercept(context: ExecutionContext, next: CallHandler): Observable<unknown> {
    if (context.getType() !== 'http') return next.handle();

    const request = context.switchToHttp().getRequest<AuthenticatedRequest>();
    const requestLogger = request.log;
    const userId = request.user?.userId;

    if (!requestLogger || !userId) {
      return next.handle();
    }

    requestLogger.setBindings({ user_id: userId });

    return next.handle();
  }
}
