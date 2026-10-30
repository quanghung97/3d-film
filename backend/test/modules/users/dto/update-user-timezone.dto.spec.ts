// @ts-nocheck
import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';

import { UpdateUserTimezoneDto } from '@/modules/users/dto';

const validationOptions = { whitelist: true, forbidNonWhitelisted: true };

describe('UpdateUserTimezoneDto', () => {
  it.each(['UTC', 'Asia/Ho_Chi_Minh', 'US/Eastern', 'Etc/GMT+7', 'Etc/GMT-7'])(
    'accepts %s without canonicalizing the identifier',
    async (timezone) => {
      const dto = plainToInstance(UpdateUserTimezoneDto, { timezone });
      await expect(validate(dto, validationOptions)).resolves.toEqual([]);
      expect(dto.timezone).toBe(timezone);
    },
  );

  it.each([undefined, null, '', ' ', 7, false, [], {}, 'Bad/Zone'])(
    'rejects invalid timezone %j',
    async (timezone) => {
      const dto = plainToInstance(UpdateUserTimezoneDto, { timezone });
      const errors = await validate(dto, validationOptions);
      expect(errors).toEqual(
        expect.arrayContaining([
          expect.objectContaining({
            property: 'timezone',
            constraints: expect.any(Object),
          }),
        ]),
      );
    },
  );

  it.each(['+07:00', '-07:00', '+0700', '-07', '+00:00'])(
    'rejects raw signed offset %s at the DTO boundary',
    async (timezone) => {
      const errors = await validate(
        plainToInstance(UpdateUserTimezoneDto, { timezone }),
        validationOptions,
      );
      expect(errors[0].constraints.matches).toBe('VAL-001');
    },
  );

  it('enforces the 255-character limit independently of timezone recognition', async () => {
    const atLimit = await validate(
      plainToInstance(UpdateUserTimezoneDto, { timezone: 'A'.repeat(255) }),
    );
    const overLimit = await validate(
      plainToInstance(UpdateUserTimezoneDto, { timezone: 'A'.repeat(256) }),
    );
    expect(atLimit[0].constraints).not.toHaveProperty('maxLength');
    expect(overLimit[0].constraints.maxLength).toBe('VAL-001');
  });

  it('rejects unknown identity, birth, profile, and schedule fields', async () => {
    for (const field of [
      'user_id',
      'birth_timezone',
      'name',
      'notification_settings',
    ]) {
      const errors = await validate(
        plainToInstance(UpdateUserTimezoneDto, {
          timezone: 'UTC',
          [field]: 'not-allowed',
        }),
        validationOptions,
      );
      expect(errors).toEqual(
        expect.arrayContaining([
          expect.objectContaining({
            property: field,
            constraints: expect.objectContaining({
              whitelistValidation: expect.any(String),
            }),
          }),
        ]),
      );
    }
  });
});
