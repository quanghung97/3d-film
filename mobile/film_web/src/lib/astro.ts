import { Vector3 } from "three";
import type { FilmChartPayload } from "../../interactive/src/chart";

export const R = 48;
export const ZODIAC_INNER_RADIUS = 42.5;
export const ZODIAC_MAIN_RADIUS = 55.5;
export const ZODIAC_DASH_RADIUS = (ZODIAC_INNER_RADIUS + ZODIAC_MAIN_RADIUS) / 2;
export const NAKSHATRA_RING_RADIUS = 58.75;
export const ZODIAC_OUTER_RADIUS = 64;
export const ZODIAC_GYRO_RADIUS = 74;
export const HOUSE_GLYPH_RADIUS = 38.2;
export const SIGN_ART_SCALE = 6.6;
export const LIFT = 1.6;
export const SATURN_RING_SCALE = 2.3;
export const SATURN_RING_TILT = 0.45;
export const PLANET_HALO_RADIUS_SCALE = 2;
export const PLANET_HALO_LIFT = 0.035;

export const BODY_RADII: Record<string, number> = {
  Sun: 1.86, Moon: 0.9, Mercury: 0.8, Venus: 1.02, Mars: 1.02, Jupiter: 1.54, Saturn: 1.38,
  Uranus: 1.19, Neptune: 1.16, Pluto: 0.99, "North Node": 0.61, "South Node": 0.61,
  Rahu: 0.61, Ketu: 0.61,
};

export const SIGN_GLYPHS = ["♈", "♉", "♊", "♋", "♌", "♍", "♎", "♏", "♐", "♑", "♒", "♓"];
export const SIGN_EN = ["Aries", "Taurus", "Gemini", "Cancer", "Leo", "Virgo", "Libra", "Scorpio", "Sagittarius", "Capricorn", "Aquarius", "Pisces"];
export const SIGN_VI = ["Bạch Dương", "Kim Ngưu", "Song Tử", "Cự Giải", "Sư Tử", "Xử Nữ", "Thiên Bình", "Thiên Yết", "Nhân Mã", "Ma Kết", "Bảo Bình", "Song Ngư"];

const SIGN_ALIASES = new Map<string, number>([
  ...SIGN_EN.map((name, index) => [name.toLowerCase(), index] as const),
  ...SIGN_VI.map((name, index) => [name.toLowerCase(), index] as const),
]);

/** Sign labels in the chart DTO are canonical English names; Vietnamese labels are accepted for older chart sources. */
export const signIndex = (sign: string | undefined) => sign ? SIGN_ALIASES.get(sign.trim().toLowerCase()) ?? null : null;
export const englishSignName = (sign: string) => {
  const index = signIndex(sign);
  return index === null ? sign : SIGN_EN[index];
};

/** Convert a displayed degree such as `10° 12′` to degrees inside a sign. */
export const degreeValue = (value: string | undefined) => {
  if (!value) return null;
  const decimal = value.trim().match(/^(-?\d+(?:\.\d+)?)$/);
  if (decimal) {
    const degree = Number(decimal[1]);
    return degree >= 0 && degree < 30 ? degree : null;
  }
  const dms = value.match(/(-?\d+(?:\.\d+)?)\s*°(?:\s*(\d+(?:\.\d+)?)\s*[′']?)?(?:\s*(\d+(?:\.\d+)?)\s*[″"]?)?/);
  if (!dms) return null;
  const degree = Number(dms[1]), minutes = Number(dms[2] ?? 0), seconds = Number(dms[3] ?? 0);
  const result = degree + minutes / 60 + seconds / 3600;
  return result >= 0 && result < 30 ? result : null;
};

export const bodyLongitude = (body: FilmChartPayload["bodies"][number]) => {
  if (body.longitudeDeg !== undefined) return body.longitudeDeg;
  const sign = signIndex(body.sign), degree = degreeValue(body.degree);
  return sign === null || degree === null ? null : sign * 30 + degree;
};

export const ascendantLongitude = (chart: FilmChartPayload) => {
  const sign = signIndex(chart.ascendant?.sign), degree = degreeValue(chart.ascendant?.degree);
  return sign === null || degree === null ? null : sign * 30 + degree;
};

export const houseSignIndex = (chart: FilmChartPayload, number: number) => {
  if (!chart.birthTimeVerified) return null;
  const ascendant = signIndex(chart.ascendant?.sign);
  const house = signIndex(chart.houses?.find((entry) => entry.number === number)?.sign);
  if (ascendant === null || house === null || house !== (ascendant + number - 1) % 12) return null;
  return house;
};

/** Ecliptic longitude (degrees) → point on the shared zodiac wheel (XZ plane). */
export const lonToVec = (lon: number, r = R, y = 0) => {
  const angle = (lon * Math.PI) / 180;
  return new Vector3(r * Math.cos(angle), y, -r * Math.sin(angle));
};

/** Tilt Saturn's ring normal away from the chart center so the ring clears the lower Jupiter track. */
export const saturnRingYaw = (point: Vector3) => Math.atan2(point.x, point.z);

const LUNAR_NODE_ORBIT = [49.102, LIFT] as const;

// Fixed Sky tracks and starting positions for birth charts.
const BODY_ORBITS: Readonly<Record<string, readonly [number, number]>> = {
  Sun: [42.5, LIFT], Mercury: [45.010, 3], Venus: [46.485, LIFT], Moon: [48.096, 3],
  Rahu: LUNAR_NODE_ORBIT, Ketu: LUNAR_NODE_ORBIT,
  Mars: [50.302, 3], Jupiter: [52.696, LIFT], Saturn: [55.5, 3],
  Uranus: [63, 1.8], Neptune: [67, 2.4], Pluto: [71, 2.9],
};

const PLANET_POSITION_ORDER = ["Sun", "Moon", "Mercury", "Venus", "Mars", "Jupiter", "Saturn", "Uranus", "Neptune", "Pluto", "Rahu", "Ketu"];
const NATAL_RADIAL_STEP = 0.025 * R / 4.96;
const NATAL_BODY_GAP = 0.012 * R / 4.96;
type NatalBodyPosition = { radius: number; height: number };
const bodyPositionCache = new WeakMap<FilmChartPayload, Map<string, NatalBodyPosition>>();

const vedicPlanetName = (planet: string) => {
  const name = planet.trim().toLowerCase();
  if (name === "sun") return "Sun";
  if (name === "moon") return "Moon";
  if (name === "mars") return "Mars";
  if (name === "uranus") return "Uranus";
  if (name === "neptune") return "Neptune";
  if (name === "pluto") return "Pluto";
  if (name === "mercury") return "Mercury";
  if (name === "jupiter") return "Jupiter";
  if (name === "venus") return "Venus";
  if (name === "saturn") return "Saturn";
  if (name === "rahu" || name === "north node") return "Rahu";
  if (name === "ketu" || name === "south node") return "Ketu";
  return null;
};

export const skyOrbitPoint = (body: FilmChartPayload["bodies"][number]) => {
  if (body.longitudeDeg === undefined) return null;
  const planet = vedicPlanetName(body.planet) ?? body.planet;
  const [radius, height] = BODY_ORBITS[planet] ?? [ZODIAC_DASH_RADIUS, LIFT];
  return lonToVec(body.longitudeDeg, radius, height);
};

const skyPositionCache = new WeakMap<FilmChartPayload, Map<string, Vector3>>();

export const skyBodyPositions = (chart: FilmChartPayload) => {
  const cached = skyPositionCache.get(chart);
  if (cached) return cached;
  const positions = new Map<string, Vector3>();
  for (const body of chart.bodies) {
    const point = skyOrbitPoint(body);
    if (point) positions.set(body.id, point);
  }
  skyPositionCache.set(chart, positions);
  return positions;
};

const bodyPositionsForChart = (chart: FilmChartPayload) => {
  const cached = bodyPositionCache.get(chart);
  if (cached) return cached;

  const bodies = chart.bodies.flatMap((body, index) => {
    const planet = vedicPlanetName(body.planet);
    const longitude = bodyLongitude(body);
    if (!planet || longitude === null) return [];
    const node = planet === "Rahu" || planet === "Ketu";
    return [{ body, index, planet, longitude, node, order: PLANET_POSITION_ORDER.indexOf(planet) }];
  }).sort((a, b) => Number(b.node) - Number(a.node) || a.order - b.order || a.index - b.index);
  const result = new Map<string, NatalBodyPosition>();
  const placed: { point: Vector3; radius: number }[] = [];

  for (const body of bodies) {
    const ownRadius = BODY_RADII[body.planet];
    const [preferredRadius, height] = BODY_ORBITS[body.planet];
    if (body.node) {
      result.set(body.body.id, { radius: preferredRadius, height });
      placed.push({ point: lonToVec(body.longitude, preferredRadius, height), radius: ownRadius });
      continue;
    }
    let step = 0;
    while (true) {
      const offset = step === 0 ? 0 : Math.ceil(step / 2) * NATAL_RADIAL_STEP * (step % 2 === 1 ? 1 : -1);
      const radius = preferredRadius + offset;
      step++;
      if (radius <= ownRadius) continue;
      const point = lonToVec(body.longitude, radius, height);
      const overlaps = placed.some((other) => {
        const minimum = ownRadius + other.radius + NATAL_BODY_GAP;
        return point.distanceToSquared(other.point) < minimum * minimum;
      });
      if (!overlaps) {
        result.set(body.body.id, { radius, height });
        placed.push({ point, radius: ownRadius });
        break;
      }
    }
  }

  bodyPositionCache.set(chart, result);
  return result;
};

export const bodyPos = (body: FilmChartPayload["bodies"][number], chart?: FilmChartPayload) => {
  const longitude = bodyLongitude(body);
  if (longitude === null) return null;
  if (body.longitudeDeg !== undefined) {
    // Give each moving body a stable radial offset through conjunctions.
    const index = PLANET_POSITION_ORDER.indexOf(body.planet);
    const offset = (index - (PLANET_POSITION_ORDER.length - 1) / 2) * 0.62;
    return lonToVec(longitude, R + offset, LIFT);
  }
  const position = chart ? bodyPositionsForChart(chart).get(body.id) : undefined;
  return lonToVec(longitude, position?.radius ?? R, position?.height ?? LIFT);
};

export const HOUSE_MARKER_RADIUS = 29.2;

/** Core Vedic's verified Vedic and Western chart outputs both use whole-sign houses. */
export const houseMid = (chart: FilmChartPayload, number: number, r = R - 1.6, y = 0) => {
  const index = houseSignIndex(chart, number);
  return index === null ? null : lonToVec(index * 30 + 15, r, y);
};

export const lensFov = (mm: number) => (2 * Math.atan(12 / mm) * 180) / Math.PI;
