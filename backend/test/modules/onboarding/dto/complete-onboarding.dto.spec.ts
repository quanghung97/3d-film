// @ts-nocheck
import { getMetadataStorage, validate } from 'class-validator';

import { CompleteOnboardingDto } from '@/modules/onboarding/dto/complete-onboarding.dto';
import {
  InterpretationLength,
  InterpretationStyle,
} from '@/modules/onboarding/enums';

function validBaseDto(): CompleteOnboardingDto {
  const dto = new CompleteOnboardingDto();
  dto.name = 'Alice';
  dto.gender = 'male';
  dto.sexual_orientation = 'heterosexuality';
  dto.selected_interest = 'career';
  dto.birth_time_known = false;
  dto.birth_date = '1990-01-01';
  dto.birth_city = 'Hanoi';
  dto.timezone = 'Asia/Ho_Chi_Minh';
  dto.tos_accepted = true;
  dto.finance_disclaimer_shown = true;
  return dto;
}

async function errorsFor(dto: object): Promise<string[]> {
  const errs = await validate(dto);
  return errs.flatMap((e: any) => Object.keys(e.constraints ?? {}));
}

describe('CompleteOnboardingDto.profile validation', () => {
  it.each(['male', 'female', 'prefer_not_to_say'])(
    'accepts canonical gender %s',
    async (gender) => {
      const dto = validBaseDto();
      dto.gender = gender;

      expect(await errorsFor(dto)).toEqual([]);
    },
  );

  it.each([
    'heterosexuality',
    'homosexuality',
    'bisexuality',
    'asexuality',
    'prefer_not_to_say',
  ])('accepts canonical sexual orientation %s', async (sexualOrientation) => {
    const dto = validBaseDto();
    dto.sexual_orientation = sexualOrientation;

    expect(await errorsFor(dto)).toEqual([]);
  });

  it.each([
    ['gender', undefined],
    ['gender', null],
    ['gender', ''],
    ['gender', 'other'],
    ['gender', 'preferNotToSay'],
    ['gender', 'unknown'],
    ['sexual_orientation', undefined],
    ['sexual_orientation', null],
    ['sexual_orientation', ''],
    ['sexual_orientation', 'straight'],
    ['sexual_orientation', 'gayLesbian'],
    ['sexual_orientation', 'other'],
    ['sexual_orientation', 'preferNotToSay'],
    ['sexual_orientation', 'unknown'],
  ])('rejects invalid profile value %s=%p', async (field, value) => {
    const dto = validBaseDto();
    dto[field] = value;

    expect(await errorsFor(dto)).not.toEqual([]);
  });
});

describe('CompleteOnboardingDto.interpretation preferences', () => {
  it('uses enum validation metadata for the closed preference catalogs', () => {
    const metadata = getMetadataStorage().getTargetValidationMetadatas(
      CompleteOnboardingDto,
      '',
      true,
      false,
    );
    const validatorFor = (propertyName: string) =>
      metadata.find(
        (entry) =>
          entry.propertyName === propertyName &&
          entry.type === 'customValidation',
      );

    const styleValidator = validatorFor('preferred_interpretation_style');
    const lengthValidator = validatorFor('preferred_interpretation_length');

    expect(Array.isArray(styleValidator.constraints[0])).toBe(false);
    expect(Object.values(styleValidator.constraints[0])).toEqual(
      expect.arrayContaining(Object.values(InterpretationStyle)),
    );
    expect(Array.isArray(lengthValidator.constraints[0])).toBe(false);
    expect(Object.values(lengthValidator.constraints[0])).toEqual(
      expect.arrayContaining(Object.values(InterpretationLength)),
    );
  });
});

describe('CompleteOnboardingDto.selected_interest validation', () => {
  it('accepts each MVP domain chip (career/health/finance/love/spiritual)', async () => {
    for (const value of ['career', 'health', 'finance', 'love', 'spiritual']) {
      const dto = validBaseDto();
      dto.selected_interest = value;
      const codes = (await errorsFor(dto)).filter((c) =>
        c.toLowerCase().includes('in'),
      );
      expect(codes).toEqual([]);
    }
  });

  it('rejects "summary" — not a selectable onboarding chip (docs/srs/06-domains-mvp.md)', async () => {
    const dto = validBaseDto();
    dto.selected_interest = 'summary';
    const codes = await errorsFor(dto);
    expect(codes).toContain('isIn');
  });

  it('rejects an arbitrary/unknown value instead of silently accepting free text', async () => {
    const dto = validBaseDto();
    dto.selected_interest = 'not-a-real-domain';
    const codes = await errorsFor(dto);
    expect(codes).toContain('isIn');
  });
});
