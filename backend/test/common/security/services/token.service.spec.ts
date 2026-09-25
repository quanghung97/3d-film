// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { JwtService } from '@nestjs/jwt';

import { TokenService } from '@/common/security/services/token.service';

describe('TokenService', () => {
  let service: TokenService;
  let jwtService: { sign: jest.Mock; verify: jest.Mock; decode: jest.Mock };

  const config = {
    jwt: {
      secret: 'access-secret',
      refreshSecret: 'refresh-secret',
      refreshTokenTtl: '30d',
      expiresIn: 3600,
    },
  };

  beforeEach(async () => {
    jwtService = {
      sign: jest.fn().mockReturnValue('signed-token'),
      verify: jest.fn().mockReturnValue({ sub: 'u1', type: 'user' }),
      decode: jest.fn().mockReturnValue({ sub: 'u1' }),
    };

    const moduleRef = await Test.createTestingModule({
      providers: [
        TokenService,
        { provide: JwtService, useValue: jwtService },
        { provide: 'APP_CONFIG', useValue: config },
      ],
    }).compile();

    service = moduleRef.get(TokenService);
  });

  describe('generateToken', () => {
    it('signs a payload with default JwtService options', () => {
      const result = service.generateToken({ sub: 'u1', type: 'user' });
      expect(result).toBe('signed-token');
      expect(jwtService.sign).toHaveBeenCalledWith({
        sub: 'u1',
        type: 'user',
      });
    });
  });

  describe('generateRefreshToken', () => {
    it('signs with refresh secret and proper expiry', () => {
      const result = service.generateRefreshToken({ sub: 'u1' });
      expect(result).toBe('signed-token');
      expect(jwtService.sign).toHaveBeenCalledWith(
        { sub: 'u1', jti: expect.any(String) },
        expect.objectContaining({
          secret: 'refresh-secret',
          expiresIn: expect.any(Number),
        }),
      );
    });

    it(
      'gives each token a distinct jti, so two sign-ins in the same second ' +
        'cannot collide on auth_sessions.refresh_token_hash (UNIQUE)',
      () => {
        service.generateRefreshToken({ sub: 'u1' });
        service.generateRefreshToken({ sub: 'u1' });

        const [[firstPayload], [secondPayload]] = jwtService.sign.mock.calls;
        // Without jti the payload is just { sub } and JWT stamps iat/exp in
        // whole seconds, so both calls would sign byte-identical tokens — and
        // the second session insert would die on the unique hash with a 500.
        expect(firstPayload.jti).not.toBe(secondPayload.jti);
      },
    );
  });

  describe('verifyToken', () => {
    it('returns payload on valid token', () => {
      const result = service.verifyToken('good-token');
      expect(result).toEqual({ sub: 'u1', type: 'user' });
    });

    it('returns null on invalid token', () => {
      jwtService.verify.mockImplementation(() => {
        throw new Error('jwt expired');
      });
      const result = service.verifyToken('bad-token');
      expect(result).toBeNull();
    });
  });

  describe('verifyRefreshToken', () => {
    it('returns payload on valid refresh token', () => {
      const result = service.verifyRefreshToken('good-refresh-token');
      expect(result).toEqual({ sub: 'u1', type: 'user' });
    });

    it('verifies with refresh secret', () => {
      service.verifyRefreshToken('token');
      expect(jwtService.verify).toHaveBeenCalledWith(
        'token',
        expect.objectContaining({ secret: 'refresh-secret' }),
      );
    });

    it('returns null on invalid refresh token', () => {
      jwtService.verify.mockImplementation(() => {
        throw new Error('invalid');
      });
      const result = service.verifyRefreshToken('bad-refresh');
      expect(result).toBeNull();
    });
  });

  describe('decodeToken', () => {
    it('decodes token without verification', () => {
      const result = service.decodeToken('token');
      expect(result).toEqual({ sub: 'u1' });
    });

    it('returns null on decode failure', () => {
      jwtService.decode.mockImplementation(() => {
        throw new Error('malformed');
      });
      const result = service.decodeToken('bad');
      expect(result).toBeNull();
    });
  });
});
