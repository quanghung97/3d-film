import { createParamDecorator, ExecutionContext } from '@nestjs/common';
import type { Request } from 'express';

interface CurrentUserRequest extends Request {
  user?: {
    userId?: string;
    [key: string]: unknown;
  };
}

/**
 * Get current user from JWT token
 * Usage: @CurrentUser() user: any
 */
export const CurrentUser = createParamDecorator(
  (data: unknown, ctx: ExecutionContext) => {
    const request = ctx.switchToHttp().getRequest<CurrentUserRequest>();
    return request.user;
  },
);

/**
 * Get current user ID from JWT token
 * Usage: @CurrentUserId() userId: string
 */
export const CurrentUserId = createParamDecorator(
  (data: unknown, ctx: ExecutionContext) => {
    const request = ctx.switchToHttp().getRequest<CurrentUserRequest>();
    return request.user?.userId;
  },
);
