// @ts-nocheck
import { SynastryTurnDto } from '@/modules/synastry/dto/synastry-turn.dto';
import { DECORATORS } from '@nestjs/swagger';
import { readFileSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
import {
  DashaTimelinePointDto,
  SynastryFactsDto,
} from '@/modules/synastry/dto/synastry-compatibility-result.dto';

describe('SynastryTurnDto', () => {
  it('documents lagnaComparison as optional because previews redact premium facts', () => {
    expect(
      Reflect.getMetadata(
        DECORATORS.API_MODEL_PROPERTIES,
        SynastryFactsDto.prototype,
        'lagnaComparison',
      ),
    ).toEqual(expect.objectContaining({ required: false }));
  });

  it('keeps the mobile contract fixture equal to actual serialized preview output', () => {
    const partner = {
      ascSign: 'Leo',
      birthInfo: {
        date: '1992-04-18',
        time: '07:30:00',
        place: 'Hanoi',
        latitude: 21.0285,
        longitude: 105.8542,
        timezone: 'Asia/Ho_Chi_Minh',
      },
    };
    const serialized =
      JSON.stringify(
        SynastryTurnDto.fromEntity(
          {
            id: 'preview-contract',
            profileId: 'partner-contract',
            relationshipIntent: 'friendship',
            astrologyMode: 'western',
            dashaWindowPreset: '3y',
            status: 'answered_opened',
            createdAt: new Date('2026-10-31T00:00:00.000Z'),
            resultText: 'PREMIUM NARRATIVE',
            dashaTimeline: { points: ['PREMIUM'] },
            result: {
              mode: 'western',
              partnerA: partner,
              partnerB: partner,
              ashtaKoota: {
                total: 28.5,
                maxTotal: 36,
                scores: [
                  'Gana',
                  'Yoni',
                  'Varna',
                  'Tara',
                  'Vashya',
                  'Bhakoot',
                  'Nadi',
                ].map((factor) => ({
                  factor: `Display ${factor}`,
                  vedicFactor: factor,
                  score: 1,
                  maxScore: 4,
                  detail: `${factor} detail`,
                })),
              },
              synastry: {
                lagnaComparison: { secret: 'PREMIUM' },
                houseOverlay: ['PREMIUM'],
                crossAspects: ['PREMIUM'],
                tightConjunctions: ['PREMIUM'],
              },
            },
          },
          { preview: true },
        ),
        null,
        2,
      ) + '\n';
    const fixturePath = resolve(
      process.cwd(),
      '../mobile/test/fixtures/synastry/backend-preview.json',
    );
    // Explicit regeneration still passes through the production serializer.
    if (process.env.UPDATE_SYNASTRY_CONTRACT_FIXTURE === 'true')
      writeFileSync(fixturePath, serialized);
    expect(readFileSync(fixturePath, 'utf8')).toBe(serialized);
    expect(serialized).not.toContain('PREMIUM');
  });
  it('Free preview ends after canonical Yoni and never exposes premium fields', () => {
    const dto = SynastryTurnDto.fromEntity(
      {
        id: 't1',
        status: 'answered_opened',
        resultText: 'PREMIUM NARRATIVE',
        result: {
          mode: 'western',
          partnerA: {},
          partnerB: {},
          ashtaKoota: {
            total: 28,
            maxTotal: 36,
            scores: ['Varna', 'Vashya', 'Tara', 'Yoni', 'Gana'].map(
              (factor) => ({ factor, detail: factor }),
            ),
          },
          synastry: {
            lagnaComparison: { secret: true },
            tightConjunctions: ['SECRET'],
          },
        },
        dashaTimeline: { points: ['SECRET'] },
        createdAt: new Date(),
      },
      { preview: true },
    );
    expect(dto.contentAccess).toBe('preview');
    expect(dto.result.ashtaKoota.scores.map((score) => score.factor)).toEqual([
      'Varna',
      'Vashya',
      'Tara',
      'Yoni',
    ]);
    expect(dto.resultText).toBeUndefined();
    expect(dto.dashaTimeline).toBeUndefined();
    expect(JSON.stringify(dto)).not.toContain('SECRET');
    expect(JSON.stringify(dto)).not.toContain('secret');
  });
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
