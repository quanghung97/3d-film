// @ts-nocheck
import { validate } from 'class-validator';
import { DECORATORS } from '@nestjs/swagger';

import { CreateProfileDto } from '@/modules/synastry/dto/create-profile.dto';

async function errorsFor(dto: object): Promise<string[]> {
  const errors = await validate(dto);
  return errors.flatMap((error: any) => Object.keys(error.constraints ?? {}));
}

function validProfile(): CreateProfileDto {
  return Object.assign(new CreateProfileDto(), {
    name: 'Anjali',
    birthDate: '1992-04-18',
    birthTime: '07:30:00',
    birthCity: 'Hanoi',
    timezone: 'Asia/Ho_Chi_Minh',
    latitude: 21.0285,
    longitude: 105.8542,
    gender: 'female',
  });
}

describe('CreateProfileDto', () => {
  it('accepts other gender without orientation', async () => {
    const dto = validProfile();
    dto.gender = 'other';

    expect(await errorsFor(dto)).toEqual([]);
  });

  it('omits orientation from the request schema and rejects it as unknown', async () => {
    expect(
      Reflect.getMetadata(
        DECORATORS.API_MODEL_PROPERTIES_ARRAY,
        CreateProfileDto.prototype,
      ),
    ).not.toContain(':sexualOrientation');
    const dto = validProfile();
    dto.gender = 'other';
    dto.sexualOrientation = 'other';

    const errors = await validate(dto, {
      whitelist: true,
      forbidNonWhitelisted: true,
    });
    expect(errors).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          property: 'sexualOrientation',
          constraints: { whitelistValidation: expect.any(String) },
        }),
      ]),
    );
  });
  it('accepts a complete partner birth profile using the onboarding place shape', async () => {
    expect(await errorsFor(validProfile())).toEqual([]);
  });

  it('defaults astrologyMode to western when omitted', async () => {
    const dto = validProfile();

    expect(dto.astrologyMode).toBe('western');
    expect(await errorsFor(dto)).toEqual([]);
  });

  it('accepts an explicit vedic astrologyMode', async () => {
    const dto = validProfile();
    dto.astrologyMode = 'vedic';

    expect(await errorsFor(dto)).toEqual([]);
  });

  it('rejects an unknown astrologyMode', async () => {
    const dto = validProfile();
    dto.astrologyMode = 'sidereal';

    expect(await errorsFor(dto)).not.toEqual([]);
  });

  it('requires a partner birth time for a complete Synastry chart', async () => {
    const dto = validProfile();
    delete dto.birthTime;

    expect(await errorsFor(dto)).not.toHaveLength(0);
  });

  it.each([
    ['birthDate', '1992-02-30'],
    ['birthTime', '25:00:00'],
    ['timezone', 'Not/A_Timezone'],
    ['latitude', 91],
    ['longitude', 181],
    ['gender', 'unknown'],
  ])('rejects an invalid %s', async (field, value) => {
    const dto = validProfile();
    dto[field] = value;

    expect(await errorsFor(dto)).not.toEqual([]);
  });

  it.each([
    'name',
    'birthDate',
    'birthTime',
    'birthCity',
    'timezone',
    'latitude',
    'longitude',
    'gender',
  ])('requires %s', async (field) => {
    const dto = validProfile();
    delete dto[field];

    expect(await errorsFor(dto)).not.toEqual([]);
  });
});
