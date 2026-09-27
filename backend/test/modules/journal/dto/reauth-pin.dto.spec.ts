// @ts-nocheck
import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';

import { ReauthPinDto } from '@/modules/journal/dto';

const WIRE_VALUES = ['apple', 'google', 'facebook'];

const SWAGGER_PROPERTIES = 'swagger/apiModelProperties';

describe('ReauthPinDto provider', () => {
  it.each(WIRE_VALUES)('accepts the exact wire value %s', async (provider) => {
    const errors = await validate(
      plainToInstance(ReauthPinDto, { provider, id_token: 'token' }),
    );

    expect(errors.filter((error) => error.property === 'provider')).toEqual([]);
  });

  it.each(['Apple', 'twitter', '', 42, null])(
    'rejects %p as a provider',
    async (provider) => {
      const errors = await validate(
        plainToInstance(ReauthPinDto, { provider, id_token: 'token' }),
      );

      expect(errors.some((error) => error.property === 'provider')).toBe(true);
    },
  );

  it('documents the same closed provider set as auth sign-in', () => {
    // Journal re-authentication reuses the auth providers, so a provider added
    // for sign-in must never silently be unavailable for PIN recovery.
    const metadata = Reflect.getMetadata(
      SWAGGER_PROPERTIES,
      ReauthPinDto.prototype,
      'provider',
    );

    expect(metadata?.enum && Object.values(metadata.enum)).toEqual(WIRE_VALUES);
  });
});
