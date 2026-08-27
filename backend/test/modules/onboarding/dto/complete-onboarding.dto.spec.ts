// @ts-nocheck
import { validate } from 'class-validator';

import { CompleteOnboardingDto } from '@/modules/onboarding/dto/complete-onboarding.dto';

function validBaseDto(): CompleteOnboardingDto {
  const dto = new CompleteOnboardingDto();
  dto.name = 'Alice';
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
