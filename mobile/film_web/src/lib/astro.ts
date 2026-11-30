import { Vector3 } from "three";
import type { FilmChartPayload } from "../../interactive/src/chart";

export const R = 48;
export const LIFT = 1.6;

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
  const sign = signIndex(body.sign), degree = degreeValue(body.degree);
  return sign === null || degree === null ? null : sign * 30 + degree;
};

export const ascendantLongitude = (chart: FilmChartPayload) => {
  const sign = signIndex(chart.ascendant?.sign), degree = degreeValue(chart.ascendant?.degree);
  return sign === null || degree === null ? null : sign * 30 + degree;
};

export const houseSignIndex = (chart: FilmChartPayload, number: number) => {
  if (chart.mode !== "vedic" || !chart.birthTimeVerified) return null;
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

export const bodyPos = (body: FilmChartPayload["bodies"][number], r = R, y = LIFT) => {
  const longitude = bodyLongitude(body);
  return longitude === null ? null : lonToVec(longitude, r, y);
};

export const HOUSE_MARKER_RADIUS = 29.2;

/** Only verified Vedic whole-sign houses have a supported geometric anchor in this DTO. */
export const houseMid = (chart: FilmChartPayload, number: number, r = R - 1.6, y = 0) => {
  const index = houseSignIndex(chart, number);
  return index === null ? null : lonToVec(index * 30 + 15, r, y);
};

export const lensFov = (mm: number) => (2 * Math.atan(12 / mm) * 180) / Math.PI;
