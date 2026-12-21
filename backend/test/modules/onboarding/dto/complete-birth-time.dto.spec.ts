// @ts-nocheck
import { validate } from 'class-validator';
import { DECORATORS } from '@nestjs/swagger';

import { CompleteBirthTimeDto } from '@/modules/onboarding/dto';

const PLACE = {
  birth_city: 'Hanoi',
  timezone: 'Asia/Ho_Chi_Minh',
  birth_latitude: 21.0285,
  birth_longitude: 105.8542,
};

async function invalidFields(input: object): Promise<string[]> {
  const errors = await validate(
    Object.assign(new CompleteBirthTimeDto(), input),
  );
  return errors.map((e: any) => e.property).sort();
}

describe('CompleteBirthTimeDto', () => {
  it.each(['00:00:00', '10:30:00', '23:59:59'])(
    'accepts birth_time %s',
    async (t) => {
      expect(await invalidFields({ birth_time: t })).toEqual([]);
    },
  );

  it.each([
    undefined,
    null,
    '',
    '10:30',
    '24:00:00',
    '10:60:00',
    '10:30:60',
    '1:30:00',
    'abc',
    1030,
  ])('rejects birth_time %s', async (t) => {
    expect(await invalidFields({ birth_time: t })).toEqual(['birth_time']);
  });

  it('accepts a complete place group', async () => {
    expect(await invalidFields({ birth_time: '10:30:00', ...PLACE })).toEqual(
      [],
    );
  });

  it('treats null place fields as absent', async () => {
    expect(
      await invalidFields({
        birth_time: '10:30:00',
        birth_city: null,
        timezone: null,
        birth_latitude: null,
        birth_longitude: null,
      }),
    ).toEqual([]);
  });

  it.each([
    [
      'city only',
      { birth_city: 'Hanoi' },
      ['birth_latitude', 'birth_longitude', 'timezone'],
    ],
    [
      'latitude only',
      { birth_latitude: 1 },
      ['birth_city', 'birth_longitude', 'timezone'],
    ],
    ['missing timezone', { ...PLACE, timezone: undefined }, ['timezone']],
  ])('rejects a partial place group (%s)', async (_label, place, expected) => {
    expect(await invalidFields({ birth_time: '10:30:00', ...place })).toEqual(
      expected,
    );
  });

  it.each([
    ['blank city', { birth_city: '' }, 'birth_city'],
    ['invalid timezone', { timezone: 'Mars/Olympus' }, 'timezone'],
    ['latitude above range', { birth_latitude: 91 }, 'birth_latitude'],
    ['latitude below range', { birth_latitude: -91 }, 'birth_latitude'],
    ['longitude above range', { birth_longitude: 181 }, 'birth_longitude'],
    ['longitude below range', { birth_longitude: -181 }, 'birth_longitude'],
  ])('rejects %s', async (_label, override, field) => {
    expect(
      await invalidFields({ birth_time: '10:30:00', ...PLACE, ...override }),
    ).toEqual([field]);
  });

  it('documents the request fields for Swagger', () => {
    expect(
      Reflect.getMetadata(
        DECORATORS.API_MODEL_PROPERTIES_ARRAY,
        CompleteBirthTimeDto.prototype,
      ),
    ).toEqual(
      expect.arrayContaining([
        ':birth_time',
        ':birth_city',
        ':timezone',
        ':birth_latitude',
        ':birth_longitude',
      ]),
    );
  });
});
