import { useSyncExternalStore } from "react";
import { buildLocalOverviewFilm, resolveFilmManifest, type ResolvedFilm } from "./film-manifest.ts";
import { normalizeLegacyWesternMansion } from "./film-astrology-names.ts";

export type FilmChartPayload = {
  schemaVersion: 1;
  mode: "vedic" | "western";
  locale: string;
  referenceDate: string;
  birthTimeVerified: boolean;
  film?: ResolvedFilm;
  opening?: {
    birthDate: string;
    birthHour: number;
    birthMinute: number;
    timezone: string;
    julianDay: number;
    latitude?: number;
    longitude?: number;
  };
  ascendant?: {
    sign: string;
    degree?: string;
    nakshatra?: string;
    nakshatraLord?: string;
    pada?: number;
    lunarMansion?: string;
    mansionLord?: string;
    mansionQuarter?: number;
  };
  bodies: {
    id: string;
    planet: string;
    sign: string;
    degree?: string;
    houseNumber?: number;
    /** Numeric longitude supplied by the sky projection. */
    longitudeDeg?: number;
    nakshatra?: string;
    pada?: number;
    motion?: "direct" | "retrograde";
    speed?: string;
    status?: string;
    statusCategory?: string;
    isCombust?: boolean;
    combustType?: string;
    sunDistance?: number;
  }[];
  houses?: { id: string; number: number; sign?: string; lord?: string; planets: string[] }[];
  aspects?: { id: string; sourcePlanet: string; targetHouseNumber: number; strength?: string; houseCount?: number }[];
  lifePeriods?: { planet: string; start: string; end: string; meaning?: string }[];
};

export type FilmSceneTarget = {
  kind: "overview" | "ascendant" | "body" | "house" | "sign" | "aspect" | "period" | "nakshatra";
  id: string;
  bodyId?: string;
  houseNumber?: number;
  emphasizeHouse?: boolean;
  focusNakshatra?: boolean;
};

let current: FilmChartPayload | null = null;
const listeners = new Set<() => void>();
const subscribe = (listener: () => void) => { listeners.add(listener); return () => listeners.delete(listener); };
const notify = () => listeners.forEach((listener) => listener());
const isRecord = (value: unknown): value is Record<string, unknown> => typeof value === "object" && value !== null;
const isDate = (value: unknown): value is string => typeof value === "string" && /^\d{4}-\d{2}-\d{2}$/.test(value) && Number.isFinite(Date.parse(value));
const isHouseNumber = (value: unknown): value is number => Number.isInteger(value) && Number(value) >= 1 && Number(value) <= 12;
const isFiniteNumber = (value: unknown): value is number => typeof value === "number" && Number.isFinite(value);
const optionalString = (value: unknown, key: string) => {
  if (value === undefined) return undefined;
  if (typeof value !== "string") throw new TypeError(`Film chart ${key} must be a string`);
  return value;
};

const localDateTimeToJulianDay = (birthDate: string, birthHour: number, birthMinute: number, timezone: string): number | undefined => {
  const [year, month, day] = birthDate.split("-").map(Number);
  if (year < 1000 || year > 9999 || month < 1 || month > 12 || day < 1 || day > 31 || birthHour < 0 || birthHour > 23 || birthMinute < 0 || birthMinute > 59) return undefined;
  const localEpoch = Date.UTC(year, month - 1, day, birthHour, birthMinute);
  const localDate = new Date(localEpoch);
  if (localDate.getUTCFullYear() !== year || localDate.getUTCMonth() + 1 !== month || localDate.getUTCDate() !== day) return undefined;

  let formatter: Intl.DateTimeFormat;
  try {
    formatter = new Intl.DateTimeFormat("en-US", {
      timeZone: timezone,
      year: "numeric",
      month: "2-digit",
      day: "2-digit",
      hour: "2-digit",
      minute: "2-digit",
      second: "2-digit",
      hourCycle: "h23",
    });
  } catch {
    return undefined;
  }
  const zonedParts = (epoch: number) => Object.fromEntries(formatter.formatToParts(new Date(epoch)).map(({ type, value }) => [type, Number(value)]));
  const matchesLocalTime = (epoch: number) => {
    const parts = zonedParts(epoch);
    return parts.year === year && parts.month === month && parts.day === day && parts.hour === birthHour && parts.minute === birthMinute && parts.second === 0;
  };
  const offsets = new Set<number>();
  for (const hours of [-36, -12, 0, 12, 36]) {
    const sampleEpoch = localEpoch + hours * 60 * 60 * 1000;
    const parts = zonedParts(sampleEpoch);
    const zonedAsUtc = Date.UTC(parts.year, parts.month - 1, parts.day, parts.hour, parts.minute, parts.second);
    offsets.add(zonedAsUtc - sampleEpoch);
  }
  const candidates = [...offsets]
    .map((offset) => localEpoch - offset)
    .filter(matchesLocalTime)
    .sort((a, b) => a - b);
  if (!candidates.length) return undefined;
  return candidates[0] / 86_400_000 + 2_440_587.5;
};

const normalizeOpening = (value: unknown, birthTimeVerified: boolean): FilmChartPayload["opening"] => {
  if (!birthTimeVerified || !isRecord(value)) return undefined;
  const { birthDate, birthHour, birthMinute, timezone, latitude, longitude } = value;
  if (!isDate(birthDate) || typeof birthHour !== "number" || !Number.isInteger(birthHour) || typeof birthMinute !== "number" || !Number.isInteger(birthMinute) || typeof timezone !== "string" || !timezone.trim()) return undefined;
  const julianDay = localDateTimeToJulianDay(birthDate, birthHour, birthMinute, timezone.trim());
  if (julianDay === undefined) return undefined;
  const hasCoordinates = isFiniteNumber(latitude) && latitude >= -90 && latitude <= 90 && isFiniteNumber(longitude) && longitude >= -180 && longitude <= 180;
  return {
    birthDate,
    birthHour,
    birthMinute,
    timezone: timezone.trim(),
    julianDay,
    ...(hasCoordinates ? { latitude, longitude } : {}),
  };
};

const normalize = (input: unknown): FilmChartPayload => {
  if (!isRecord(input) || input.schemaVersion !== 1) throw new TypeError("Unsupported Film chart schemaVersion");
  if (input.mode !== "vedic" && input.mode !== "western") throw new TypeError("Film chart mode must be vedic or western");
  if (typeof input.locale !== "string" || !input.locale) throw new TypeError("Film chart locale is required");
  if (!isDate(input.referenceDate)) throw new TypeError("Film chart referenceDate must be YYYY-MM-DD");
  if (typeof input.birthTimeVerified !== "boolean") throw new TypeError("Film chart birthTimeVerified is required");
  if (!Array.isArray(input.bodies) || input.bodies.length === 0) throw new TypeError("Film chart needs at least one body");

  const mansionName = (name: string) => input.mode === "western" ? normalizeLegacyWesternMansion(name) : name;
  const bodyIds = new Set<string>();
  const bodies = input.bodies.map((value) => {
    if (!isRecord(value) || typeof value.id !== "string" || !value.id || typeof value.planet !== "string" || !value.planet || typeof value.sign !== "string" || !value.sign) {
      throw new TypeError("Film chart bodies need id, planet, and sign");
    }
    if (bodyIds.has(value.id)) throw new TypeError(`Duplicate Film chart body id: ${value.id}`);
    bodyIds.add(value.id);
    const houseNumber = input.birthTimeVerified ? value.houseNumber : undefined;
    if (houseNumber !== undefined && !isHouseNumber(houseNumber)) throw new TypeError(`Invalid houseNumber for ${value.id}`);
    const motion: "direct" | "retrograde" | undefined = value.motion === "direct" || value.motion === "retrograde" ? value.motion : undefined;
    return {
      id: value.id,
      planet: value.planet,
      sign: value.sign,
      ...(optionalString(value.degree, `bodies.${value.id}.degree`) !== undefined ? { degree: value.degree as string } : {}),
      ...(houseNumber !== undefined ? { houseNumber } : {}),
      ...(typeof value.nakshatra === "string" ? { nakshatra: mansionName(value.nakshatra) } : {}),
      ...(typeof value.pada === "number" ? { pada: value.pada } : {}),
      ...(motion ? { motion } : {}),
      ...(typeof value.speed === "string" ? { speed: value.speed } : {}),
      ...(typeof value.status === "string" ? { status: value.status } : {}),
      ...(typeof value.statusCategory === "string" ? { statusCategory: value.statusCategory } : {}),
      ...(typeof value.isCombust === "boolean" ? { isCombust: value.isCombust } : {}),
      ...(typeof value.combustType === "string" ? { combustType: value.combustType } : {}),
      ...(isFiniteNumber(value.sunDistance) ? { sunDistance: value.sunDistance } : {}),
    };
  });

  const opening = normalizeOpening(input.opening, input.birthTimeVerified);

  let ascendant: FilmChartPayload["ascendant"];
  let houses: FilmChartPayload["houses"];
  let aspects: FilmChartPayload["aspects"];
  let lifePeriods: FilmChartPayload["lifePeriods"];
  if (input.birthTimeVerified) {
    if (input.ascendant !== undefined) {
      if (!isRecord(input.ascendant) || typeof input.ascendant.sign !== "string" || !input.ascendant.sign) throw new TypeError("Film chart ascendant needs a sign");
      if (input.ascendant.pada !== undefined && (!Number.isInteger(input.ascendant.pada) || Number(input.ascendant.pada) < 1 || Number(input.ascendant.pada) > 4)) throw new TypeError("Invalid ascendant pada");
      if (input.ascendant.mansionQuarter !== undefined && (!Number.isInteger(input.ascendant.mansionQuarter) || Number(input.ascendant.mansionQuarter) < 1 || Number(input.ascendant.mansionQuarter) > 4)) throw new TypeError("Invalid ascendant mansionQuarter");
      ascendant = {
        sign: input.ascendant.sign,
        ...(optionalString(input.ascendant.degree, "ascendant.degree") !== undefined ? { degree: input.ascendant.degree as string } : {}),
        ...(optionalString(input.ascendant.nakshatra, "ascendant.nakshatra") !== undefined ? { nakshatra: mansionName(input.ascendant.nakshatra as string) } : {}),
        ...(optionalString(input.ascendant.nakshatraLord, "ascendant.nakshatraLord") !== undefined ? { nakshatraLord: input.ascendant.nakshatraLord as string } : {}),
        ...(input.ascendant.pada !== undefined ? { pada: input.ascendant.pada as number } : {}),
        ...(optionalString(input.ascendant.lunarMansion, "ascendant.lunarMansion") !== undefined ? { lunarMansion: mansionName(input.ascendant.lunarMansion as string) } : {}),
        ...(optionalString(input.ascendant.mansionLord, "ascendant.mansionLord") !== undefined ? { mansionLord: input.ascendant.mansionLord as string } : {}),
        ...(input.ascendant.mansionQuarter !== undefined ? { mansionQuarter: input.ascendant.mansionQuarter as number } : {}),
      };
    }
    if (input.houses !== undefined) {
      if (!Array.isArray(input.houses)) throw new TypeError("Film chart houses must be an array");
      houses = input.houses.map((value) => {
        if (!isRecord(value) || !isHouseNumber(value.number) || !Array.isArray(value.planets) || !value.planets.every((planet) => typeof planet === "string")) throw new TypeError("Invalid Film chart house");
        return { id: typeof value.id === "string" ? value.id : `house-${value.number}`, number: value.number, ...(typeof value.sign === "string" ? { sign: value.sign } : {}), ...(typeof value.lord === "string" ? { lord: value.lord } : {}), planets: value.planets as string[] };
      });
    }
    if (input.aspects !== undefined) {
      if (!Array.isArray(input.aspects)) throw new TypeError("Film chart aspects must be an array");
      aspects = input.aspects.map((value) => {
        if (!isRecord(value) || typeof value.id !== "string" || typeof value.sourcePlanet !== "string" || !isHouseNumber(value.targetHouseNumber)) throw new TypeError("Invalid Film chart aspect");
        return { id: value.id, sourcePlanet: value.sourcePlanet, targetHouseNumber: value.targetHouseNumber, ...(typeof value.strength === "string" ? { strength: value.strength } : {}), ...(typeof value.houseCount === "number" ? { houseCount: value.houseCount } : {}) };
      });
    }
    if (input.lifePeriods !== undefined) {
      if (!Array.isArray(input.lifePeriods)) throw new TypeError("Film chart lifePeriods must be an array");
      lifePeriods = input.lifePeriods.map((value) => {
        if (!isRecord(value) || typeof value.planet !== "string" || !isDate(value.start) || !isDate(value.end)) throw new TypeError("Invalid Film chart life period");
        return { planet: value.planet, start: value.start, end: value.end, ...(typeof value.meaning === "string" ? { meaning: value.meaning } : {}) };
      });
    }
  }

  return {
    schemaVersion: 1,
    mode: input.mode,
    locale: input.locale,
    referenceDate: input.referenceDate,
    birthTimeVerified: input.birthTimeVerified,
    ...(opening ? { opening } : {}),
    bodies,
    ...(ascendant ? { ascendant } : {}),
    ...(houses ? { houses } : {}),
    ...(aspects ? { aspects } : {}),
    ...(lifePeriods ? { lifePeriods } : {}),
  };
};

export const parseFilmChartPayload = normalize;
export const getFilmChart = () => current;
let localOverviewRevision = 0;
export const setFilmChart = (payload: unknown, localOverview = false) => {
  const chart = normalize(payload);
  current = localOverview ? { ...chart, film: buildLocalOverviewFilm(chart, ++localOverviewRevision) } : chart;
  notify();
};
export const setFilmManifest = (manifest: unknown, englishFallback = false) => {
  if (!current) throw new TypeError("The Film chart is unavailable");
  const film = resolveFilmManifest(manifest, current, englishFallback);
  if (current.film?.id === film.id) return;
  current = { ...current, film };
  notify();
};
export const clearFilmChart = () => { current = null; notify(); };
export const useFilmChart = () => useSyncExternalStore(subscribe, () => current, () => current);
