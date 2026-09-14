// @ts-nocheck
import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';

import { BirthPlaceSearchQueryDto } from '@/modules/onboarding/dto';

describe('BirthPlaceSearchQueryDto', () => {
  it('trims and accepts a two-character search query', async () => {
    const dto = plainToInstance(BirthPlaceSearchQueryDto, { q: '  Hà  ' });

    expect(dto.q).toBe('Hà');
    expect(await validate(dto)).toEqual([]);
  });

  it('rejects blank and overlong queries', async () => {
    const blank = plainToInstance(BirthPlaceSearchQueryDto, { q: ' ' });
    const long = plainToInstance(BirthPlaceSearchQueryDto, {
      q: 'a'.repeat(101),
    });

    expect(await validate(blank)).not.toEqual([]);
    expect(await validate(long)).not.toEqual([]);
  });
});
