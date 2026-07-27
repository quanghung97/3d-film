// @ts-nocheck
import { Test } from '@nestjs/testing';
import { ConfigService } from '@nestjs/config';

import { JwtStrategy } from '@/common/security/strategies/jwt.strategy';

describe('JwtStrategy', () => {
  const compile = () =>
    Test.createTestingModule({
      providers: [
        JwtStrategy,
        {
          provide: ConfigService,
          useValue: { get: () => 'my-secret' },
        },
      ],
    }).compile();

  it('validates payload and returns formatted user object', async () => {
    const moduleRef = await compile();
    const strategy = moduleRef.get(JwtStrategy);

    const result = await strategy.validate({
      sub: 'user-uuid',
      email: 'test@example.com',
      type: 'employee',
      language: 'en',
    });

    expect(result).toEqual({
      userId: 'user-uuid',
      email: 'test@example.com',
      type: 'employee',
      language: 'en',
    });
  });

  it('handles null email gracefully', async () => {
    const moduleRef = await compile();
    const strategy = moduleRef.get(JwtStrategy);

    const result = await strategy.validate({
      sub: 'user-uuid',
      type: 'employee',
    });

    expect(result.email).toBeNull();
    expect(result.userId).toBe('user-uuid');
  });
});
