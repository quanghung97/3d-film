// @ts-nocheck
import { validate } from 'class-validator';

import { CreateTurnDto } from '@/modules/synastry/dto/create-turn.dto';

describe('CreateTurnDto', () => {
  it('requires a relationship intent and defaults the current mode and range', async () => {
    const dto = Object.assign(new CreateTurnDto(), {
      profileId: 'p1',
      relationshipIntent: 'love',
    });

    expect(dto.astrologyMode).toBe('western');
    expect(dto.dashaWindowPreset).toBe('3y');
    expect(await validate(dto)).toHaveLength(0);
  });

  it('rejects an unknown intent, astrology mode, or reading range', async () => {
    const dto = Object.assign(new CreateTurnDto(), {
      profileId: 'p1',
      relationshipIntent: 'romance',
      astrologyMode: 'sidereal',
      dashaWindowPreset: '5y',
    });

    expect(await validate(dto)).not.toHaveLength(0);
  });
});
