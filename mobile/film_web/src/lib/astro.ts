import { Vector3 } from "three";
import type { FilmChartPayload } from "../../interactive/src/chart";

export const R = 48;
export const LIFT = 1.6;

export const BODY_RADII: Record<string, number> = {
  Sun: 1.86, Moon: 1.1, Mercury: 0.8, Venus: 1.02, Mars: 1.02, Jupiter: 1.54, Saturn: 1.38,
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

const PLANET_POSITION_ORDER = ["Sun", "Moon", "Mercury", "Venus", "Mars", "Jupiter", "Saturn", "Uranus", "Neptune", "Pluto", "Rahu", "Ketu"];
const VEDIC_RADIAL_OFFSETS: Record<string, number> = {
  Sun: -0.22, Moon: -0.29, Mars: -0.32, Mercury: -0.15, Jupiter: 0.15,
  Venus: 0.32, Saturn: 0, Rahu: 0.29, Ketu: 0.22,
};
const WESTERN_RADIAL_OFFSETS: Record<string, number> = {
  Sun: -1.4, Moon: 0.4, Mercury: 1.1, Venus: -0.5, Mars: 0.9, Jupiter: -1.0,
  Saturn: 0.2, Uranus: 1.5, Neptune: -0.2, Pluto: 0.7, Rahu: 1.4, Ketu: -1.2,
};
const NATAL_LAYOUT_SCALE = 5.2 / 7.08;
const FILM_TO_NATAL_SCALE = R / (4.96 * NATAL_LAYOUT_SCALE);
const NATAL_RADIAL_STEP = 0.025 * NATAL_LAYOUT_SCALE * FILM_TO_NATAL_SCALE;
const NATAL_BODY_GAP = 0.012 * NATAL_LAYOUT_SCALE * FILM_TO_NATAL_SCALE;
const POSITION_BODY_RADII: Record<string, number> = {
  Sun: BODY_RADII.Sun, Moon: BODY_RADII.Moon, Mars: BODY_RADII.Mars, Mercury: BODY_RADII.Mercury,
  Jupiter: BODY_RADII.Jupiter, Venus: BODY_RADII.Venus, Saturn: BODY_RADII.Saturn * 2.3,
  Uranus: BODY_RADII.Uranus, Neptune: BODY_RADII.Neptune, Pluto: BODY_RADII.Pluto,
  Rahu: BODY_RADII.Rahu, Ketu: BODY_RADII.Ketu,
};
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

const bodyPositionsForChart = (chart: FilmChartPayload) => {
  const cached = bodyPositionCache.get(chart);
  if (cached) return cached;

  const bodies = chart.bodies.flatMap((body, index) => {
    const planet = vedicPlanetName(body.planet);
    const longitude = bodyLongitude(body);
    return planet && longitude !== null ? [{ body, index, planet, longitude }] : [];
  }).sort((a, b) => PLANET_POSITION_ORDER.indexOf(a.planet) - PLANET_POSITION_ORDER.indexOf(b.planet) || a.index - b.index);
  const result = new Map<string, NatalBodyPosition>();
  const placed: { point: Vector3; radius: number }[] = [];

  for (const body of bodies) {
    const ownRadius = POSITION_BODY_RADII[body.planet] ?? BODY_RADII[body.planet];
    const preferredRadius = R + (chart.mode === "vedic"
      ? (VEDIC_RADIAL_OFFSETS[body.planet] ?? 0) * 0.45 * NATAL_LAYOUT_SCALE * FILM_TO_NATAL_SCALE
      : WESTERN_RADIAL_OFFSETS[body.planet] ?? 0);
    let step = 0;
    while (true) {
      const offset = step === 0 ? 0 : Math.ceil(step / 2) * NATAL_RADIAL_STEP * (step % 2 === 1 ? 1 : -1);
      const radius = preferredRadius + offset;
      step++;
      if (radius <= ownRadius) continue;
      const point = lonToVec(body.longitude, radius);
      const overlaps = placed.some((other) => {
        const dx = point.x - other.point.x;
        const dz = point.z - other.point.z;
        const minimum = ownRadius + other.radius + NATAL_BODY_GAP;
        return dx * dx + dz * dz < minimum * minimum;
      });
      if (!overlaps) {
        result.set(body.body.id, {
          radius,
          height: chart.mode === "vedic"
            ? LIFT + PLANET_POSITION_ORDER.indexOf(body.planet) * 0.085 * NATAL_LAYOUT_SCALE * FILM_TO_NATAL_SCALE
            : LIFT + PLANET_POSITION_ORDER.indexOf(body.planet) * 0.035,
        });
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
export const HOUSE_GLYPH_RADIUS = 38.2;

/** Core Vedic's verified Vedic and Western chart outputs both use whole-sign houses. */
export const houseMid = (chart: FilmChartPayload, number: number, r = R - 1.6, y = 0) => {
  const index = houseSignIndex(chart, number);
  return index === null ? null : lonToVec(index * 30 + 15, r, y);
};

export const lensFov = (mm: number) => (2 * Math.atan(12 / mm) * 180) / Math.PI;
