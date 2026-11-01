// @ts-nocheck
import { validate } from 'class-validator';

import { CreateTurnDto } from '@/modules/synastry/dto/create-turn.dto';

describe('CreateTurnDto', () => {
  it('requires a relationship intent and defaults the current mode and range', async () => {
    const dto = Object.assign(new CreateTurnDto(), {
      profileId: 'p1',
      relationshipIntent: 'love',
      readingVoice: 'beginner_friendly',
    });

    expect(dto.astrologyMode).toBe('western');
    expect(dto.dashaWindowPreset).toBe('3y');
    expect(await validate(dto)).toHaveLength(0);
  });

  it.each(['en', 'vi', 'fr'])(
    'accepts optional content language %s under the request whitelist',
    async (language) => {
      const dto = Object.assign(new CreateTurnDto(), {
        profileId: 'p1',
        relationshipIntent: 'love',
        readingVoice: 'beginner_friendly',
        language,
      });

      expect(
        await validate(dto, { whitelist: true, forbidNonWhitelisted: true }),
      ).toHaveLength(0);
    },
  );

  it.each(['unsupported', '', 'VI', 'vi-VN', ['vi', 'en'], { language: 'vi' }, 1])(
    'rejects invalid content language %j with the catalog validation code',
    async (language) => {
      const dto = Object.assign(new CreateTurnDto(), {
        profileId: 'p1',
        relationshipIntent: 'love',
        readingVoice: 'beginner_friendly',
        language,
      });

      const errors = await validate(dto, {
        whitelist: true,
        forbidNonWhitelisted: true,
      });
      expect(errors).toEqual([
        expect.objectContaining({
          property: 'language',
          constraints: { isEnum: 'VAL-001' },
        }),
      ]);
    },
  );

  it('requires the reading voice for a turn', async () => {
    const dto = Object.assign(new CreateTurnDto(), {
      profileId: 'p1',
      relationshipIntent: 'love',
    });
    expect(
      (await validate(dto)).some((error) => error.property === 'readingVoice'),
    ).toBe(true);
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
