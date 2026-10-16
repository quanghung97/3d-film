// @ts-nocheck
import { SynastryTurnDto } from '@/modules/synastry/dto/synastry-turn.dto';
import { DECORATORS } from '@nestjs/swagger';
import { DashaTimelinePointDto } from '@/modules/synastry/dto/synastry-compatibility-result.dto';

describe('SynastryTurnDto', () => {
  it('documents timeline meaning as optional and nullable for saved legacy reports', () => {
    expect(
      Reflect.getMetadata(
        DECORATORS.API_MODEL_PROPERTIES,
        DashaTimelinePointDto.prototype,
        'meaning',
      ),
    ).toEqual(expect.objectContaining({ required: false, nullable: true }));
  });

  it.each([
    { meaning: 'Hai bạn dễ chia sẻ và quan tâm đến nhau.' },
    { meaning: null },
    {},
  ])('preserves optional meaning on an opened report: %j', (point) => {
    const dto = SynastryTurnDto.fromEntity({
      id: 't1',
      profileId: 'p1',
      status: 'answered_opened',
      dashaTimeline: {
        points: [
          { ...point, signals: { relationship: 1, strength: 0, varga: 0 } },
        ],
      },
      createdAt: new Date(),
    });

    expect(dto.dashaTimeline.points[0]).toEqual({
      ...point,
      signals: { relationship: '1', strength: '0', varga: '0' },
    });
  });

  it.each([
    { status: 'answered_sealed' },
    { status: 'answered_locked' },
    { status: 'answered_opened', contentLocked: true },
  ])('redacts timeline meaning for protected access: %j', (access) => {
    const dto = SynastryTurnDto.fromEntity({
      id: 't1',
      profileId: 'p1',
      ...access,
      dashaTimeline: { points: [{ meaning: 'Private timeline meaning.' }] },
      createdAt: new Date(),
    });

    expect(dto.dashaTimeline).toBeUndefined();
  });

  it('documents fail-closed lifecycle and access enum policies', () => {
    expect(
      Reflect.getMetadata(
        DECORATORS.API_MODEL_PROPERTIES,
        SynastryTurnDto.prototype,
        'status',
      ),
    ).toEqual(
      expect.objectContaining({
        description: expect.stringContaining('reject'),
      }),
    );
    expect(
      Reflect.getMetadata(
        DECORATORS.API_MODEL_PROPERTIES,
        SynastryTurnDto.prototype,
        'contentAccess',
      ),
    ).toEqual(
      expect.objectContaining({
        description: expect.stringContaining('fail closed'),
      }),
    );
  });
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

  it('returns the full resultText for every opened turn', () => {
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

  it('normalizes numeric dasha signal values at the API boundary', () => {
    const dto = SynastryTurnDto.fromEntity({
      id: 't1',
      profileId: 'p1',
      relationshipIntent: 'love',
      astrologyMode: 'western',
      dashaWindowPreset: '3y',
      status: 'answered_opened',
      dashaTimeline: {
        windowPreset: '3y',
        granularity: 'year',
        anchorDate: '2026-09-25',
        from: '2023-09-25',
        to: '2029-09-25',
        points: [
          {
            signals: { relationship: 0, strength: 0, varga: 0 },
          },
        ],
      },
      createdAt: new Date(),
    });

    expect(dto.dashaTimeline.points[0].signals).toEqual({
      relationship: '0',
      strength: '0',
      varga: '0',
    });
  });
});
