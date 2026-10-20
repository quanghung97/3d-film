// @ts-nocheck
import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';

import {
  LinkProviderDto,
  ProviderParamDto,
  SocialAuthDto,
} from '@/modules/auth/dto';

/**
 * The public wire values of the social provider contract. Mobile sends these
 * exact lowercase strings; they must never change.
 */
const WIRE_VALUES = ['apple', 'google', 'facebook'];

const SWAGGER_PROPERTIES = 'swagger/apiModelProperties';

const bodyFor = (dto: unknown, provider: unknown) => {
  switch (dto) {
    case SocialAuthDto:
      return { provider, id_token: 'token', language: 'vi' };
    case LinkProviderDto:
      return { provider, id_token: 'token' };
    default:
      return { provider };
  }
};

describe('SocialAuthDto reactivation consent', () => {
  it.each([true, false, undefined])(
    'accepts explicit boolean or absent consent: %p',
    async (reactivate_account) => {
      const errors = await validate(
        plainToInstance(SocialAuthDto, {
          ...bodyFor(SocialAuthDto, 'google'),
          reactivate_account,
        }),
      );
      expect(
        errors.filter((error) => error.property === 'reactivate_account'),
      ).toEqual([]);
    },
  );
  it.each(['true', 'false', 1, {}])(
    'rejects non-boolean consent: %p',
    async (reactivate_account) => {
      const errors = await validate(
        plainToInstance(SocialAuthDto, {
          ...bodyFor(SocialAuthDto, 'google'),
          reactivate_account,
        }),
      );
      expect(
        errors.some((error) => error.property === 'reactivate_account'),
      ).toBe(true);
    },
  );
});

describe.each([
  ['SocialAuthDto', SocialAuthDto],
  ['LinkProviderDto', LinkProviderDto],
  ['ProviderParamDto', ProviderParamDto],
])('%s provider', (_name, dto) => {
  it.each(WIRE_VALUES)('accepts the exact wire value %s', async (provider) => {
    const errors = await validate(plainToInstance(dto, bodyFor(dto, provider)));

    expect(errors.filter((error) => error.property === 'provider')).toEqual([]);
  });

  it.each(['Apple', 'twitter', '', 42, null])(
    'rejects %p as a provider',
    async (provider) => {
      const errors = await validate(
        plainToInstance(dto, bodyFor(dto, provider)),
      );

      expect(errors.some((error) => error.property === 'provider')).toBe(true);
    },
  );

  it('documents the closed provider set in Swagger', () => {
    // Mobile reads the generated OpenAPI to know which providers exist, so
    // every provider input must publish the enum — not only some of them.
    const metadata = Reflect.getMetadata(
      SWAGGER_PROPERTIES,
      dto.prototype,
      'provider',
    );

    expect(metadata?.enum && Object.values(metadata.enum)).toEqual(WIRE_VALUES);
  });
});
