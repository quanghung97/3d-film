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
});
