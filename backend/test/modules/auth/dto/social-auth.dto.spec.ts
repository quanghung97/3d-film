// @ts-nocheck
import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';
import { SocialAuthDto } from '@/modules/auth/dto';

describe('SocialAuthDto installationId', () => {
  const body = { provider: 'google', id_token: 'token', language: 'vi' };

  it('accepts omitted installationId from older clients', async () => {
    expect(await validate(plainToInstance(SocialAuthDto, body))).toEqual([]);
  });

  it('accepts the camelCase installationId wire key', async () => {
    expect(
      await validate(
        plainToInstance(SocialAuthDto, {
          ...body,
          installationId: 'install-1',
        }),
      ),
    ).toEqual([]);
  });

  it('rejects empty, non-string, and excessively long installation ids', async () => {
    for (const installationId of ['', 42, 'x'.repeat(256)]) {
      const errors = await validate(
        plainToInstance(SocialAuthDto, { ...body, installationId }),
      );
      expect(errors.some((error) => error.property === 'installationId')).toBe(
        true,
      );
    }
  });
});
