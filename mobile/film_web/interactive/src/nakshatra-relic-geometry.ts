import { lonToVec, R } from "../../src/lib/astro.ts";
import { NAK_SPAN, place } from "../../src/storyboard/placement.ts";

const RING_RADIUS = R + (1.6 + 9.2) / 2;
const SOURCE_NATAL_SCALE = 5.2 / 7.08;
const RING_SCALE = RING_RADIUS / (7.55 * SOURCE_NATAL_SCALE);
const ARTWORK_HEIGHT = 0.28 * SOURCE_NATAL_SCALE * RING_SCALE;

export const NAKSHATRA_RELIC_SCALE = 0.5 * RING_SCALE;
export const nakshatraCenterLongitude = (index: number) => (index + 0.5) * NAK_SPAN;
export const nakshatraRelicCenter = (index: number) =>
  lonToVec(nakshatraCenterLongitude(index), RING_RADIUS, ARTWORK_HEIGHT);

export const nakshatraRelicPosition = (longitude: number) => nakshatraRelicCenter(place(longitude).idx);
