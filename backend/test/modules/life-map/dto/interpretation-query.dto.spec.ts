// @ts-nocheck
import { validate } from 'class-validator';
import { InterpretationQueryDto } from '@/modules/life-map/dto/interpretation-query.dto';

describe('InterpretationQueryDto', () => {
  it('requires a supported persona for deep-dive requests', async () => {
    const query = new InterpretationQueryDto();
    query.domain = 'career';
    query.scope = 'day';
    query.date = '2026-09-22';

    expect(
      (await validate(query)).some((error) => error.property === 'personaId'),
    ).toBe(true);

    query.personaId = 'beginner-friendly';
    expect(await validate(query)).toEqual([]);
  });
});
