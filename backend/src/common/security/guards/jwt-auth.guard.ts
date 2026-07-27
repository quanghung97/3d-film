import { Injectable } from '@nestjs/common';
import {
  ExecutionContext,
  UnauthorizedException,
  ForbiddenException,
} from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';

type AuthenticatedUser = {
  type?: string;
};

type RequestWithUser = {
  user?: AuthenticatedUser;
};

/**
 * JWT Guard - Validates JWT token from Authorization header
 * Usage: @UseGuards(JwtAuthGuard)
 */
@Injectable()
export class JwtAuthGuard extends AuthGuard('jwt') {
  canActivate(context: ExecutionContext): boolean | Promise<boolean> {
    return super.canActivate(context) as boolean | Promise<boolean>;
  }

  handleRequest<TUser = unknown>(
    err: unknown,
    user: TUser | false | null | undefined,
    info: unknown,
    context: ExecutionContext,
    status?: unknown,
  ): TUser {
    void info;
    void context;
    void status;
    if (err instanceof Error) {
      throw err;
    }
    if (err || !user) {
      throw new UnauthorizedException('No valid JWT token provided');
    }
    return user;
  }
}

/**
 * Admin Guard - Only admin/user can access
 * Usage: @UseGuards(JwtAuthGuard, AdminGuard)
 */
@Injectable()
export class AdminGuard {
  canActivate(context: ExecutionContext): boolean {
    const request = context.switchToHttp().getRequest<RequestWithUser>();
    const user = request.user;

    if (!user) {
      throw new UnauthorizedException('No user found');
    }

    if (user.type !== 'admin') {
      throw new ForbiddenException('Only admin users can access this resource');
    }

    return true;
  }
}

/**
 * Employee Guard - Only employees can access
 * Usage: @UseGuards(JwtAuthGuard, EmployeeGuard)
 */
@Injectable()
export class EmployeeGuard {
  canActivate(context: ExecutionContext): boolean {
    const request = context.switchToHttp().getRequest<RequestWithUser>();
    const user = request.user;

    if (!user) {
      throw new UnauthorizedException('No user found');
    }

    if (user.type !== 'employee') {
      throw new ForbiddenException('Only employees can access this resource');
    }

    return true;
  }
}
