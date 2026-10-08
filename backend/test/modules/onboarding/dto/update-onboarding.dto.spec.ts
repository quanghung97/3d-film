// @ts-nocheck
import { validate } from 'class-validator';

import { UpdateOnboardingDto } from '@/modules/onboarding/dto';
import { OnboardingCheckpoint } from '@/modules/onboarding/enums';
import { DECORATORS } from '@nestjs/swagger';

async function errorsFor(dto: object): Promise<string[]> {
  const errors = await validate(dto);
  return errors.flatMap((error: any) => Object.keys(error.constraints ?? {}));
}

describe('UpdateOnboardingDto', () => {
  it.each(['male', 'female', 'other'])(
    'accepts name and %s gender without orientation',
    async (gender) => {
      const dto = Object.assign(new UpdateOnboardingDto(), {
        checkpoint: OnboardingCheckpoint.PROFILE,
        name: 'Alice',
        gender,
      });

      expect(await errorsFor(dto)).toEqual([]);
    },
  );

  it.each([undefined, null, 'unknown'])(
    'still rejects missing or invalid gender %s',
    async (gender) => {
      const dto = Object.assign(new UpdateOnboardingDto(), {
        checkpoint: OnboardingCheckpoint.PROFILE,
        name: 'Alice',
        gender,
      });

      expect(await errorsFor(dto)).toContain('isEnum');
    },
  );

  it('omits orientation from the onboarding request schema and rejects it as unknown', async () => {
    expect(
      Reflect.getMetadata(
        DECORATORS.API_MODEL_PROPERTIES_ARRAY,
        UpdateOnboardingDto.prototype,
      ),
    ).not.toContain(':sexual_orientation');
    const dto = Object.assign(new UpdateOnboardingDto(), {
      checkpoint: OnboardingCheckpoint.PROFILE,
      name: 'Alice',
      gender: 'other',
      sexual_orientation: 'queer',
    });

    const errors = await validate(dto, {
      whitelist: true,
      forbidNonWhitelisted: true,
    });
    expect(errors).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          property: 'sexual_orientation',
          constraints: { whitelistValidation: expect.any(String) },
        }),
      ]),
    );
  });
  it('requires a strict ISO birth date only for the birthDate checkpoint', async () => {
    const valid = new UpdateOnboardingDto();
    valid.checkpoint = OnboardingCheckpoint.BIRTH_DATE;
    valid.birth_date = '1990-01-01';

    expect(await errorsFor(valid)).toEqual([]);

    const missing = new UpdateOnboardingDto();
    missing.checkpoint = OnboardingCheckpoint.BIRTH_DATE;

    expect(await errorsFor(missing)).not.toEqual([]);
  });

  it.each([
    [
      OnboardingCheckpoint.PROFILE,
      {
        name: 'Alice',
        gender: 'female',
      },
    ],
    [OnboardingCheckpoint.BIRTH_DATE, { birth_date: '1990-01-01' }],
    [
      OnboardingCheckpoint.BIRTH_PLACE,
      { birth_city: 'Hanoi', timezone: 'Asia/Ho_Chi_Minh' },
    ],
    [
      OnboardingCheckpoint.BIRTH_TIME_KNOWLEDGE,
      { birth_time_knowledge: 'unknown' },
    ],
    [OnboardingCheckpoint.BIRTH_TIME, { birth_time: '10:30:00' }],
    [
      OnboardingCheckpoint.PREFERENCES,
      { selected_interest: 'career', reading_voice: 'warm_friend' },
    ],
    [OnboardingCheckpoint.READING_LENGTH, { reading_length: 'brief' }],
    [
      OnboardingCheckpoint.CONSENT,
      { tos_accepted: true, finance_disclaimer_shown: true },
    ],
  ])('recognizes the %s checkpoint', async (checkpoint, fields) => {
    const dto = new UpdateOnboardingDto();
    dto.checkpoint = checkpoint;
    Object.assign(dto, fields);

    expect(await errorsFor(dto)).not.toContain('isEnum');
  });

  it('accepts the SRS profile values and one MVP preference selection', async () => {
    const profile = new UpdateOnboardingDto();
    profile.checkpoint = OnboardingCheckpoint.PROFILE;
    profile.name = 'Alice';
    profile.gender = 'other';

    expect(await errorsFor(profile)).toEqual([]);

    const preferences = new UpdateOnboardingDto();
    preferences.checkpoint = OnboardingCheckpoint.PREFERENCES;
    preferences.selected_interest = 'love';
    preferences.reading_voice = 'warm_friend';

    expect(await errorsFor(preferences)).toEqual([]);
  });

  it('rejects explicit nulls for required Profile fields', async () => {
    const profile = new UpdateOnboardingDto();
    profile.checkpoint = OnboardingCheckpoint.PROFILE;
    profile.name = 'Alice';
    profile.gender = null;

    expect(await errorsFor(profile)).toHaveLength(1);
  });

  it('ignores stale profile enum values outside the profile checkpoint', async () => {
    const dto = new UpdateOnboardingDto();
    dto.checkpoint = OnboardingCheckpoint.BIRTH_DATE;
    dto.birth_date = '1990-01-01';
    dto.gender = 'not-a-profile-gender' as any;

    expect(await errorsFor(dto)).toEqual([]);
  });

  it('rejects invalid profile enum values at the profile checkpoint', async () => {
    const profile = new UpdateOnboardingDto();
    profile.checkpoint = OnboardingCheckpoint.PROFILE;
    profile.name = 'Alice';
    profile.gender = 'not-a-profile-gender' as any;

    expect(await errorsFor(profile)).toContain('isEnum');
  });

  it('requires a complete birthplace and a known time only at their own checkpoints', async () => {
    const birthplace = new UpdateOnboardingDto();
    birthplace.checkpoint = OnboardingCheckpoint.BIRTH_PLACE;
    birthplace.birth_city = 'Hanoi';
    birthplace.timezone = 'Asia/Ho_Chi_Minh';
    birthplace.birth_latitude = 21.0285;
    birthplace.birth_longitude = 105.8542;

    expect(await errorsFor(birthplace)).toEqual([]);

    const missingPlace = new UpdateOnboardingDto();
    missingPlace.checkpoint = OnboardingCheckpoint.BIRTH_PLACE;
    expect(await errorsFor(missingPlace)).not.toEqual([]);

    const birthTime = new UpdateOnboardingDto();
    birthTime.checkpoint = OnboardingCheckpoint.BIRTH_TIME;
    birthTime.birth_time = '10:30:00';

    expect(await errorsFor(birthTime)).toEqual([]);
  });

  it('requires both consent checkboxes to be true only at consent', async () => {
    const consent = new UpdateOnboardingDto();
    consent.checkpoint = OnboardingCheckpoint.CONSENT;
    consent.tos_accepted = true;
    consent.finance_disclaimer_shown = true;

    expect(await errorsFor(consent)).toEqual([]);

    consent.finance_disclaimer_shown = false;
    expect(await errorsFor(consent)).not.toEqual([]);
  });
});
