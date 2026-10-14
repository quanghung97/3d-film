// @ts-nocheck
import { localizeChartSignatures } from '@/modules/vedic/helpers/chart-signatures.helper';

const signature = {
  id: 'house-cluster:10',
  kind: 'house_cluster',
  evidence: {
    house: 10,
    sign: 'Capricorn',
    planets: ['Mars', 'Saturn', 'Sun'],
    rulers: [],
  },
  content: {
    en: {
      insight: 'You may become a workaholic.',
      question: 'Why might I become a workaholic?',
    },
    vi: {
      insight: 'Bạn có thể là người cuồng công việc.',
      question: 'Vì sao tôi có thể cuồng công việc?',
    },
  },
};

describe('localizeChartSignatures', () => {
  it.each(['en', 'vi'])(
    'passes through Core insight and question verbatim for %s',
    (language) => {
      const input = structuredClone(signature);
      const result = localizeChartSignatures([input], language);

      expect(result).toEqual([
        {
          id: signature.id,
          kind: signature.kind,
          evidence: signature.evidence,
          ...signature.content[language],
        },
      ]);
      expect(result[0]).not.toHaveProperty('content');
      expect(input).toEqual(signature);
    },
  );

  it.each([undefined, 'fr'])(
    'uses English for an absent or unsupported locale (%s)',
    (language) => {
      expect(localizeChartSignatures([signature], language)[0]?.question).toBe(
        signature.content.en.question,
      );
    },
  );

  it('returns an empty list for a chart that predates signatures', () => {
    expect(localizeChartSignatures(undefined, 'vi')).toEqual([]);
  });

  it.each(['en', 'vi'])(
    'retains Core special-aspect energy and source evidence for %s',
    (language) => {
      const input = structuredClone(signature);
      input.evidence.planets = ['Sun', 'Moon'];
      input.evidence.energyCount = 3;
      input.evidence.specialAspects = [
        {
          planet: 'North Node',
          fromHouse: 6,
          houseCount: -9,
          strength: 'STRONG',
        },
      ];
      const original = structuredClone(input);
      const result = localizeChartSignatures([input], language);
      expect(result[0].evidence).toEqual(original.evidence);
      expect(result[0].insight).toBe(original.content[language].insight);
      expect(result[0].question).toBe(original.content[language].question);
      expect(input).toEqual(original);
    },
  );

  it('projects the additive house-influence kind without interpreting it', () => {
    const input = {
      ...signature,
      id: 'house-influence:5',
      kind: 'house_influence',
    };
    expect(localizeChartSignatures([input], 'vi')[0]).toEqual({
      id: input.id,
      kind: input.kind,
      evidence: input.evidence,
      ...input.content.vi,
    });
  });
});
