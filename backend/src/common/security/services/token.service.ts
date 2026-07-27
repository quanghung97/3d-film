import { Inject, Injectable } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import ms from 'ms';

import type { AppConfig } from '@/config/app.config';
import type { JwtPayload } from '../interfaces';

@Injectable()
export class TokenService {
  constructor(
    private readonly jwtService: JwtService,
    @Inject('APP_CONFIG') private readonly config: AppConfig,
  ) {}

  /**
   * Generate access JWT token (short-lived).
   */
  generateToken(payload: JwtPayload): string {
    return this.jwtService.sign(payload);
  }

  /**
   * Generate a long-lived refresh token.
   */
  generateRefreshToken(payload: { sub: string }): string {
    return this.jwtService.sign(payload, {
      secret: this.config.jwt.refreshSecret,
      expiresIn: ms(this.config.jwt.refreshTokenTtl as ms.StringValue) / 1000,
    });
  }

  /**
   * Verify access JWT token.
   */
  verifyToken(token: string): JwtPayload | null {
    try {
      return this.jwtService.verify<JwtPayload>(token);
    } catch {
      return null;
    }
  }

  /**
   * Verify a refresh token.
   */
  verifyRefreshToken(token: string): { sub: string } | null {
    try {
      return this.jwtService.verify<{ sub: string }>(token, {
        secret: this.config.jwt.refreshSecret,
      });
    } catch {
      return null;
    }
  }

  /**
   * Decode JWT token without verification.
   */
  decodeToken(token: string): JwtPayload | null {
    try {
      return this.jwtService.decode<JwtPayload>(token);
    } catch {
      return null;
    }
  }
}
