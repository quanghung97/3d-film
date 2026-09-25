import { SYNASTRY_TEASER_LEAK_GUARD_MAX } from '../constants';

/**
 * Free-tier Synastry teaser truncation (confirmed product rule): Free reads
 * the whole first section of the narrative, then sees the SECOND section's
 * heading as a hook, and is cut there — never mid-sentence and never through
 * the middle of markdown syntax.
 *
 * Cut points, tried in order:
 * 1. Two or more ATX headings (`^#{1,6}\s+...`) — cut immediately after the
 *    end of the SECOND heading's line. Everything before it (part 1 in
 *    full, plus part 2's title) is kept; part 2's body is dropped.
 * 2. Fewer than two headings — cut after the first two paragraphs (blocks
 *    separated by a blank line).
 * 3. Leak guard: if neither rule above actually shortened the text — e.g. a
 *    narrative that is one unbroken blob with no headings and no blank
 *    lines — returning it unchanged would ship the entire paid reading as a
 *    "teaser". Fall back to the `SYNASTRY_TEASER_LEAK_GUARD_MAX` character
 *    ceiling, backed off to the nearest word boundary. This is a last
 *    resort, not the primary rule.
 *
 * The `…` marker is appended only when the text was actually shortened.
 */
export function buildSynastryTeaser(text: string): string {
  const cut = cutAtSecondHeading(text) ?? cutAtSecondParagraph(text) ?? text;

  if (cut.length < text.length) {
    return cut.trimEnd() + '…';
  }

  if (text.length > SYNASTRY_TEASER_LEAK_GUARD_MAX) {
    return (
      capAtWordBoundary(text, SYNASTRY_TEASER_LEAK_GUARD_MAX).trimEnd() + '…'
    );
  }

  return text;
}

const HEADING_RE = /^#{1,6}\s+[^\n]*/gm;

function cutAtSecondHeading(text: string): string | null {
  const headings = [...text.matchAll(HEADING_RE)];
  if (headings.length < 2) return null;
  const second = headings[1];
  const end = second.index + second[0].length;
  return text.slice(0, end);
}

const PARAGRAPH_BREAK_RE = /\r?\n[ \t]*\r?\n/g;

function cutAtSecondParagraph(text: string): string | null {
  const breaks = [...text.matchAll(PARAGRAPH_BREAK_RE)];
  // 0 or 1 break means the text already has at most 2 paragraphs — nothing
  // to cut, so let the caller fall through (and hit the leak guard if long).
  if (breaks.length < 2) return null;
  return text.slice(0, breaks[1].index);
}

function capAtWordBoundary(text: string, max: number): string {
  const slice = text.slice(0, max);
  const lastSpace = slice.lastIndexOf(' ');
  return lastSpace > 0 ? slice.slice(0, lastSpace) : slice;
}
