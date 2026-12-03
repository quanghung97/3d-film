import type { FilmChartPayload, FilmSceneTarget } from "./chart";
import { HOUSE_THEME, PERIOD_THEME, PLANET_FUNCTION } from "./reading-rules";
import { ascendantLongitude } from "../../src/lib/astro";
import { place } from "../../src/storyboard/placement";

export type FilmReading = {
  id: string;
  kind: "fact";
  kicker: string;
  label: string;
  data: string;
  text: string;
  group: string;
  target: FilmSceneTarget;
  leadTarget?: FilmSceneTarget;
  ruleScene?: string;
  locale?: string;
  plainText?: string;
};
export type Reading = FilmReading;
export type ReadingGroup = { title: string; ids: string[] };

const bodyReadingId = (bodyId: string) => `body-${encodeURIComponent(bodyId)}`;
const deeperReadingId = (bodyId: string) => `deeper-${encodeURIComponent(bodyId)}`;
const aspectReadingId = (aspectId: string) => `aspect-${encodeURIComponent(aspectId)}`;
export const houseReading = (number: number) => `house-${number}`;

const bodyFor = (chart: FilmChartPayload, reference: string) => {
  const key = reference.trim().toLowerCase();
  return chart.bodies.find((body) => body.id === reference || body.planet.trim().toLowerCase() === key);
};
const placement = (body: FilmChartPayload["bodies"][number]) => [
  body.sign,
  body.degree,
  body.houseNumber ? `House ${body.houseNumber}` : undefined,
].filter(Boolean).join(" · ");
const ordinal = (number: number) => {
  const mod100 = number % 100;
  if (mod100 >= 11 && mod100 <= 13) return `${number}th`;
  return `${number}${({ 1: "st", 2: "nd", 3: "rd" } as Record<number, string>)[number % 10] ?? "th"}`;
};
const houseRow = (chart: FilmChartPayload, number: number) => chart.houses?.find((house) => house.number === number);
const isVedic = (chart: FilmChartPayload) => chart.mode === "vedic";

const ASC_NAKSHATRA_THEMES: Record<string, string> = {
  Ashwini: "initiative and quick response",
  Bharani: "responsibility and thresholds",
  Krittika: "discernment and refinement",
  Rohini: "nurturing and steady growth",
  Mrigashira: "curiosity and the search for meaning",
  Ardra: "inquiry and change",
  Punarvasu: "renewal and returning to essentials",
  Pushya: "care and dependable structure",
  Ashlesha: "perception and integration",
  Magha: "heritage and presence",
  "Purva Phalguni": "creativity and enjoyment",
  "Uttara Phalguni": "commitment and mutual support",
  Hasta: "craft and practical skill",
  Chitra: "design and expression",
  Swati: "independence and adaptability",
  Vishakha: "focus and reaching milestones",
  Anuradha: "connection and collaboration",
  Jyeshtha: "responsibility and clear boundaries",
  Mula: "inquiry and foundational change",
  "Purva Ashadha": "conviction and momentum",
  "Uttara Ashadha": "perseverance and completion",
  Shravana: "listening and learning",
  Dhanishta: "rhythm and participation",
  Shatabhisha: "research and restoration",
  "Purva Bhadrapada": "intensity and principle",
  "Uttara Bhadrapada": "steadiness and perspective",
  Revati: "guidance and transition",
};

const overviewReading = (chart: FilmChartPayload): FilmReading => {
  const ascendant = chart.ascendant
    ? `Ascendant ${chart.ascendant.sign}${chart.ascendant.degree ? ` ${chart.ascendant.degree}` : ""}`
    : undefined;
  const data = [
    `${chart.bodies.length} chart placements`,
    chart.mode === "vedic" ? "Vedic" : "Western",
    `Reference ${chart.referenceDate}`,
    ascendant,
  ].filter(Boolean).join(" · ");
  const timeNote = chart.birthTimeVerified
    ? "Birth time is marked verified; time-dependent details appear only when the chart supplies them."
    : "Birth time is unverified, so time-dependent details such as the Ascendant, houses and life periods are omitted.";
  return {
    id: "overview", kind: "fact", kicker: "YOUR CHART", label: "A map of this sky",
    data, text: `This ${chart.mode === "vedic" ? "Vedic" : "Western"} chart contains ${chart.bodies.length} supplied planetary placements for ${chart.referenceDate}. ${timeNote} These are chart details, not predictions.`,
    group: "overview", target: { kind: "overview", id: "overview" },
  };
};

const bodyReading = (chart: FilmChartPayload, body: FilmChartPayload["bodies"][number]): FilmReading => {
  const place = placement(body);
  const houseText = body.houseNumber ? ` in the ${ordinal(body.houseNumber)} house` : "";
  const vedicFunction = isVedic(chart) ? PLANET_FUNCTION[body.planet] : undefined;
  const text = vedicFunction
    ? `The chart places ${body.planet} in ${body.sign}${houseText}. In Vedic astrology, ${body.planet} is associated with ${vedicFunction}; this is a symbolic lens for reflection, not a prediction.`
    : `The supplied chart places ${body.planet} in ${body.sign}${body.degree ? ` at ${body.degree}` : ""}${houseText}. This reading reports the provided placement without adding an interpretation unsupported by the chart data.`;
  return {
    id: bodyReadingId(body.id), kind: "fact", kicker: body.planet.toUpperCase(), label: `${body.planet} in ${body.sign}`,
    data: place, text, group: "body", target: { kind: "body", id: body.id, bodyId: body.id },
  };
};

const ascendantReading = (chart: FilmChartPayload): FilmReading | null => {
  const ascendant = chart.ascendant;
  const longitude = ascendantLongitude(chart);
  if (!chart.birthTimeVerified || !ascendant || longitude === null) return null;
  const nakshatra = place(longitude);
  const theme = ASC_NAKSHATRA_THEMES[nakshatra.name];
  const data = [ascendant.sign, ascendant.degree, `${nakshatra.name} · Pada ${nakshatra.pada}`].filter(Boolean).join(" · ");
  return {
    id: "ascendant", kind: "fact", kicker: "ASC", label: `ASC in ${nakshatra.name}`,
    data,
    text: `The chart places ASC, its rising point, in ${ascendant.sign}${ascendant.degree ? ` at ${ascendant.degree}` : ""}. On the shared 27-Nakshatra wheel, this position falls in ${nakshatra.name}, Pada ${nakshatra.pada}. This temporary rule-based reading uses ${theme} as a symbolic lens for how you begin and meet new situations. It is for reflection, not prediction.`,
    group: "ascendant", target: { kind: "ascendant", id: "ascendant" },
  };
};

const houseReadingFor = (chart: FilmChartPayload, number: number): FilmReading => {
  const row = houseRow(chart, number);
  const mapped = row?.planets.map((reference) => bodyFor(chart, reference)?.planet ?? reference) ?? [];
  const placed = chart.bodies.filter((body) => body.houseNumber === number).map((body) => body.planet);
  const planets = [...new Set([...mapped, ...placed])];
  const sign = row?.sign;
  const contents = planets.length ? planets.join(" · ") : "No planets listed in supplied house data";
  const title = sign ? `House ${number} in ${sign}` : `House ${number}`;
  const theme = isVedic(chart) ? HOUSE_THEME[number] : undefined;
  const text = theme
    ? `The supplied chart lists ${contents.toLowerCase()} for the ${ordinal(number)} house${sign ? ` in ${sign}` : ""}. In Vedic astrology, this house is associated with ${theme}. This traditional theme is symbolic and does not predict an event.`
    : `The supplied chart lists ${contents.toLowerCase()} for House ${number}${sign ? ` in ${sign}` : ""}. This reading reports house data without adding an interpretation unsupported by the chart mode or supplied details.`;
  return {
    id: houseReading(number), kind: "fact", kicker: `HOUSE ${number}`, label: title,
    data: [sign, planets.length ? planets.join(" · ") : "No listed planets"].filter(Boolean).join(" · "), text,
    group: "house", target: { kind: "house", id: String(number), houseNumber: number },
  };
};

const aspectReadingFor = (chart: FilmChartPayload, aspect: NonNullable<FilmChartPayload["aspects"]>[number]): FilmReading => {
  const body = bodyFor(chart, aspect.sourcePlanet);
  const source = body?.planet ?? aspect.sourcePlanet;
  const theme = isVedic(chart) && body ? PLANET_FUNCTION[body.planet] : undefined;
  const houseTheme = isVedic(chart) ? HOUSE_THEME[aspect.targetHouseNumber] : undefined;
  const data = [
    `${source} → House ${aspect.targetHouseNumber}`,
    aspect.strength ? `Strength ${aspect.strength}` : undefined,
    aspect.houseCount !== undefined ? `${aspect.houseCount} houses` : undefined,
  ].filter(Boolean).join(" · ");
  const text = theme && houseTheme
    ? `The supplied chart records an aspect from ${source}${body?.houseNumber ? ` in House ${body.houseNumber}` : ""} to House ${aspect.targetHouseNumber}. In Vedic astrology, this can be read symbolically as a connection between ${theme} and ${houseTheme}; it is not a prediction.`
    : `The supplied chart records ${source} connected to House ${aspect.targetHouseNumber}${aspect.strength ? ` with the listed strength ${aspect.strength}` : ""}. No additional angle, orb or interpretation is inferred.`;
  return {
    id: aspectReadingId(aspect.id), kind: "fact", kicker: "ASPECT", label: `${source} to House ${aspect.targetHouseNumber}`,
    data, text, group: "aspect",
    target: { kind: "aspect", id: aspect.id, ...(body ? { bodyId: body.id } : {}), houseNumber: aspect.targetHouseNumber },
  };
};

type Period = NonNullable<FilmChartPayload["lifePeriods"]>[number];
const periodReadings = (chart: FilmChartPayload): FilmReading[] => {
  if (!chart.birthTimeVerified || !chart.lifePeriods?.length) return [];
  return chart.lifePeriods.map((period: Period, index) => {
    const path = `${index + 1}`;
    const body = bodyFor(chart, period.planet);
    const theme = PERIOD_THEME[period.planet];
    const meaning = period.meaning?.trim() ? period.meaning : undefined;
    return {
      id: `period-${path}`, kind: "fact", kicker: `LIFE CHAPTER ${path}`, label: `${period.planet} period`,
      data: `${period.start} → ${period.end}`,
      text: meaning
        ? meaning
        : isVedic(chart) && theme
          ? `The supplied Vedic chart lists a ${period.planet} period from ${period.start} to ${period.end}. Traditional Vedic astrology associates ${period.planet} periods with ${theme}; treat this as a symbolic theme, not a promised event.`
          : `The supplied ${isVedic(chart) ? "Vedic" : "Western"} chart lists a ${period.planet} major period from ${period.start} to ${period.end}. This is a time range from the chart, not a prediction.`,
      group: "period", target: { kind: "period", id: path, ...(body ? { bodyId: body.id } : {}) },
    };
  });
};

const deeperReading = (chart: FilmChartPayload, body: FilmChartPayload["bodies"][number]): FilmReading => {
  const place = placement(body);
  const functionText = isVedic(chart) ? PLANET_FUNCTION[body.planet] : undefined;
  return {
    id: deeperReadingId(body.id), kind: "fact", kicker: `${body.planet.toUpperCase()} · DETAIL`, label: `Explore ${body.planet}`,
    data: place,
    text: functionText
      ? `The chart records ${body.planet} in ${body.sign}${body.houseNumber ? ` in House ${body.houseNumber}` : ""}. In Vedic astrology, ${body.planet} is associated with ${functionText}. Read this alongside the supplied house and aspect details as a symbolic framework, not a prediction.`
      : `The chart records ${body.planet} in ${body.sign}${body.houseNumber ? ` in House ${body.houseNumber}` : ""}${body.degree ? ` at ${body.degree}` : ""}. This detail stays with the supplied placement and does not infer missing house or aspect information.`,
    group: "deeper", target: { kind: "body", id: body.id, bodyId: body.id },
  };
};

export const readingsForChart = (chart: FilmChartPayload): FilmReading[] => {
  const ascendant = ascendantReading(chart);
  const bodies = chart.bodies.map((body) => bodyReading(chart, body));
  const periods = periodReadings(chart);
  const houses = (chart.houses ?? [])
    .map((house) => house.number)
    .filter((number, index, numbers) => Number.isInteger(number) && number >= 1 && number <= 12 && numbers.indexOf(number) === index)
    .sort((a, b) => a - b)
    .map((number) => houseReadingFor(chart, number));
  const aspects = (chart.aspects ?? []).map((aspect) => aspectReadingFor(chart, aspect));
  const deeper = chart.bodies.map((body) => deeperReading(chart, body));
  return [overviewReading(chart), ...(ascendant ? [ascendant] : []), ...bodies, ...periods, ...houses, ...aspects, ...deeper];
};

export const groupsForChart = (chart: FilmChartPayload): ReadingGroup[] => {
  const readings = readingsForChart(chart);
  const houseIds = readings.filter((reading) => reading.group === "house").map((reading) => reading.id);
  const groups: ReadingGroup[] = [
    { title: "CHART OVERVIEW", ids: readings.filter((reading) => reading.group === "overview").map((reading) => reading.id) },
    { title: "ASC", ids: readings.filter((reading) => reading.group === "ascendant").map((reading) => reading.id) },
    { title: "PLANETS", ids: readings.filter((reading) => reading.group === "body").map((reading) => reading.id) },
    { title: "LIFE CHAPTERS", ids: readings.filter((reading) => reading.group === "period").map((reading) => reading.id) },
    { title: houseIds.length === 12 ? "THE 12 HOUSES" : "HOUSES", ids: houseIds },
    { title: "ASPECTS", ids: readings.filter((reading) => reading.group === "aspect").map((reading) => reading.id) },
    { title: "GOING DEEPER", ids: readings.filter((reading) => reading.group === "deeper").map((reading) => reading.id) },
  ];
  return groups.filter((group) => group.ids.length > 0);
};

export const readingForChart = (chart: FilmChartPayload, id: string) =>
  chart.film?.readings.find((reading) => reading.id === id) ??
  readingsForChart(chart).find((reading) => reading.id === id) ?? null;
const readingOrder = (chart: FilmChartPayload, id: string) =>
  chart.film?.readings.some((reading) => reading.id === id)
    ? chart.film.readings.map((reading) => reading.id)
    : groupsForChart(chart).flatMap((group) => group.ids);
export const nextReadingId = (chart: FilmChartPayload, id: string) => {
  const order = readingOrder(chart, id), index = order.indexOf(id);
  return index >= 0 && index < order.length - 1 ? order[index + 1] : null;
};
export const previousReadingId = (chart: FilmChartPayload, id: string) => {
  const order = readingOrder(chart, id), index = order.indexOf(id);
  return index > 0 ? order[index - 1] : null;
};

export const bodyReadingIdFor = bodyReadingId;
export const deeperReadingIdFor = deeperReadingId;
export const aspectReadingIdFor = aspectReadingId;
