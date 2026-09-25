// @ts-nocheck
import { buildSynastryTeaser } from '@/modules/synastry/helpers';
import { SYNASTRY_TEASER_LEAK_GUARD_MAX } from '@/modules/synastry/constants';

describe('buildSynastryTeaser', () => {
  it('cuts at the end of the second heading line when there are 2+ headings', () => {
    const text =
      '## Part one\nIntro body for part one.\n\n## Part two\nBody for part two that must not appear.\n\n## Part three\nMore body.';
    const result = buildSynastryTeaser(text);

    expect(result).toBe(
      '## Part one\nIntro body for part one.\n\n## Part two…',
    );
  });

  it('cuts at the second heading even when there are exactly 2 headings total', () => {
    const text =
      '## Part one\nIntro body for part one.\n\n## Part two\nBody for part two that must not appear.';
    const result = buildSynastryTeaser(text);

    expect(result).toBe(
      '## Part one\nIntro body for part one.\n\n## Part two…',
    );
    expect(result).not.toContain('Body for part two that must not appear');
  });

  it('retains all content before the first heading', () => {
    const text =
      'Lead-in narrative before any heading.\n\n## Part one\nBody one.\n\n## Part two\nBody two.\n\n## Part three\nBody three.';
    const result = buildSynastryTeaser(text);

    expect(result.startsWith('Lead-in narrative before any heading.')).toBe(
      true,
    );
    expect(result).toBe(
      'Lead-in narrative before any heading.\n\n## Part one\nBody one.\n\n## Part two…',
    );
  });

  it('falls back to the first two paragraphs when there are no headings', () => {
    const text =
      'First paragraph of the narrative.\n\nSecond paragraph continues it.\n\nThird paragraph must be cut.';
    const result = buildSynastryTeaser(text);

    expect(result).toBe(
      'First paragraph of the narrative.\n\nSecond paragraph continues it.…',
    );
  });

  it('falls back to the paragraph rule when there is exactly one heading', () => {
    const text =
      '## Only heading\nFirst paragraph body.\n\nSecond paragraph body.\n\nThird paragraph must be cut.';
    const result = buildSynastryTeaser(text);

    expect(result).toBe(
      '## Only heading\nFirst paragraph body.\n\nSecond paragraph body.…',
    );
  });

  it('applies the leak-guard character ceiling for a single unbroken blob', () => {
    const text = 'x'.repeat(SYNASTRY_TEASER_LEAK_GUARD_MAX + 400);
    const result = buildSynastryTeaser(text);

    expect(result.length).toBeLessThan(text.length);
    expect(result.length).toBeLessThanOrEqual(
      SYNASTRY_TEASER_LEAK_GUARD_MAX + 1,
    );
    expect(result.endsWith('…')).toBe(true);
  });

  it('returns text shorter than any cut point whole, with no ellipsis', () => {
    const text = 'A short reading with no structure at all.';
    const result = buildSynastryTeaser(text);

    expect(result).toBe(text);
    expect(result.endsWith('…')).toBe(false);
  });

  it('never severs markdown mid-syntax at the cut point', () => {
    const text =
      '## Part one\n**Bold** intro for part one.\n\n## Part two\n**Bold** body for part two.\n\n## Part three\nRest.';
    const result = buildSynastryTeaser(text);

    // The cut lands exactly at the end of the "## Part two" heading line, so
    // no inline emphasis marker or heading marker is split in half.
    expect(result).toBe(
      '## Part one\n**Bold** intro for part one.\n\n## Part two…',
    );
    const asterisks = (result.match(/\*/g) || []).length;
    expect(asterisks % 2).toBe(0);
  });
});
