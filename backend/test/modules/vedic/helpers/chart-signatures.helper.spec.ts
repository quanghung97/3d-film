// @ts-nocheck
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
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
  const fixture = JSON.parse(
    readFileSync(
      resolve(process.cwd(), 'test/fixtures/core-chart-signatures.json'),
      'utf8',
    ),
  );

  it.each([
    ['vedic', 'signaturesByMode'],
    ['western', 'signaturesByMode'],
    ['vedic', 'denseSignaturesByMode'],
    ['western', 'denseSignaturesByMode'],
  ])(
    'preserves complete Core-generated %s meanings and questions from %s for both languages',
    (mode, examples) => {
      const cards = fixture[examples][mode];
      const original = structuredClone(cards);
      if (examples === 'denseSignaturesByMode')
        expect(
          cards.some((card) =>
            Object.values(card.content).some(
              ({ insight }) => insight.length > 500,
            ),
          ),
        ).toBe(true);
      for (const language of ['en', 'vi']) {
        const projected = localizeChartSignatures(cards, language);
        expect(projected).toHaveLength(cards.length);
        projected.forEach((card, index) => {
          expect(card.insight).toBe(cards[index].content[language].insight);
          for (const section of card.insight.split('\n\n').slice(1)) {
            const bullets = section.split('\n').slice(1);
            expect(bullets.length).toBeGreaterThanOrEqual(1);
            expect(bullets.length).toBeLessThanOrEqual(5);
          }
          expect(card.insight).toMatch(/^## [^\n]+\n\n/);
          expect(card.insight.split('\n\n')).toHaveLength(3);
          expect(card.insight).toContain(
            language === 'vi' ? '**Điểm mạnh**\n- ' : '**Strengths**\n- ',
          );
          expect(card.insight).toContain(
            language === 'vi' ? '**Thử thách**\n- ' : '**Challenges**\n- ',
          );
          expect(card.insight).toMatch(/\*\*[^*\n]+\*\*/);
          for (const bullet of card.insight
            .split('\n')
            .filter((line) => line.startsWith('- '))) {
            expect(bullet).toMatch(/\*\*[^*\n]+\*\*/);
          }
          expect(card.question).toBe(cards[index].content[language].question);
          expect(card.question).not.toMatch(/\*\*|\n/);
          expect(card.question.length).toBeLessThanOrEqual(500);
          for (const text of [card.insight, card.question]) {
            expect(text).not.toMatch(
              /\b(?:Sun|Moon|Mercury|Venus|Mars|Jupiter|Saturn|Rahu|Ketu|North Node|South Node|Aries|Capricorn|ascendant|nakshatra|pada|ruler|retrograde|combust|cazimi|house \d+)\b|Mặt Trời|Mặt Trăng|Sao (?:Thủy|Kim|Hỏa|Mộc|Thổ)|Nút (?:Bắc|Nam)|Bạch Dương|Ma Kết|cung mọc|chủ tinh|nghịch hành|cháy sáng|vùng sao|bản đồ sao|nhà \d+/i,
            );
          }
          expect(card.evidence).toEqual(cards[index].evidence);
          expect(card).not.toHaveProperty('content');
        });
      }
      expect(cards).toEqual(original);
    },
  );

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
