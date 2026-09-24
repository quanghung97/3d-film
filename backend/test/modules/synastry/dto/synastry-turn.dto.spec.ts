// @ts-nocheck
import { SynastryTurnDto } from '@/modules/synastry/dto/synastry-turn.dto';

describe('SynastryTurnDto', () => {
  it('redacts every protected reading field when a turn is sealed', () => {
    const dto = SynastryTurnDto.fromEntity(
      {
        id: 't1',
        profileId: 'p1',
        relationshipIntent: 'love',
        astrologyMode: 'western',
        dashaWindowPreset: '3y',
        status: 'answered_sealed',
        resultText: 'private narrative',
        result: { ashtaKoota: { total: 30 } },
        dashaTimeline: { points: [{ score: 80 }] },
        createdAt: new Date(),
      },
      { hideResultText: true },
    );

    expect(dto.resultText).toBeUndefined();
    expect(dto.result).toBeUndefined();
    expect(dto.dashaTimeline).toBeUndefined();
    expect(dto.contentAccess).toBe('sealed');
  });

  it('truncates resultText at a markdown boundary when teaser is requested', () => {
    const narrative =
      '## Part one\nIntro body.\n\n## Part two\nHidden body.\n\n## Part three\nMore hidden body.';
    const dto = SynastryTurnDto.fromEntity(
      {
        id: 't1',
        profileId: 'p1',
        relationshipIntent: 'love',
        astrologyMode: 'western',
        dashaWindowPreset: '3y',
        status: 'answered_opened',
        resultText: narrative,
        createdAt: new Date(),
      },
      { teaser: true },
    );

    expect(dto.resultText).toBe('## Part one\nIntro body.\n\n## Part two…');
    expect(dto.resultText).not.toContain('Part three');
  });

  it('returns the full resultText untouched when teaser is not requested', () => {
    const narrative =
      '## Part one\nIntro body.\n\n## Part two\nFull body.\n\n## Part three\nMore body.';
    const dto = SynastryTurnDto.fromEntity({
      id: 't1',
      profileId: 'p1',
      relationshipIntent: 'love',
      astrologyMode: 'western',
      dashaWindowPreset: '3y',
      status: 'answered_opened',
      resultText: narrative,
      createdAt: new Date(),
    });

    expect(dto.resultText).toBe(narrative);
  });
});
