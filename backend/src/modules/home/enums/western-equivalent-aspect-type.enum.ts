/**
 * Display-level Western equivalent of a Parashara Drishti aspect.
 *
 * **This is NOT a longitude-based Western aspect calculation.** The partner
 * engine (core-vedic) emits pure Parashara Drishti — `aspectType: '7th House'`,
 * `aspectHouse: 7` — and every timing (`entryAt*`, `exactAt*`, `exitAt*`) plus
 * `orb` on the same payload is Drishti-derived. This value is computed here
 * purely so a Western-mode client has familiar wording for the same fact; it
 * carries no independent degree math and must never be treated as one.
 */
export enum WesternEquivalentAspectType {
  CONJUNCTION = 'CONJUNCTION',
  SEXTILE = 'SEXTILE',
  SQUARE = 'SQUARE',
  TRINE = 'TRINE',
  OPPOSITION = 'OPPOSITION',
  QUINCUNX = 'QUINCUNX',
  UNKNOWN = 'UNKNOWN',
}

/**
 * Provenance marker carried alongside [WesternEquivalentAspectType].
 *
 * Unused by the UI. It exists so future code reading an aspect cannot mistake
 * the derived equivalent type for a genuine Western-engine result.
 */
export const ASPECT_SOURCE_PARASHARA_DRISHTI = 'PARASHARA_DRISHTI';

/**
 * Maps a whole-sign Drishti house to its Western geometric equivalent.
 *
 * House N sits (N−1)×30° from the aspecting planet's sign, so: 1 → 0°
 * (conjunction), 3/11 → 60° (sextile), 4/10 → 90° (square), 5/9 → 120°
 * (trine), 7 → 180° (opposition). The 8th house lands on 210°, whose 150°
 * family is the quincunx — the nearest real Western aspect, and worth labelling
 * because Mars casts 4th and 8th Drishti routinely. Anything else (an engine
 * value this build does not know) falls back to `UNKNOWN` rather than guessing.
 */
export function toWesternEquivalentAspectType(
  aspectHouse: number,
): WesternEquivalentAspectType {
  switch (aspectHouse) {
    case 1:
      return WesternEquivalentAspectType.CONJUNCTION;
    case 3:
    case 11:
      return WesternEquivalentAspectType.SEXTILE;
    case 4:
    case 10:
      return WesternEquivalentAspectType.SQUARE;
    case 5:
    case 9:
      return WesternEquivalentAspectType.TRINE;
    case 7:
      return WesternEquivalentAspectType.OPPOSITION;
    case 8:
      return WesternEquivalentAspectType.QUINCUNX;
    default:
      return WesternEquivalentAspectType.UNKNOWN;
  }
}
