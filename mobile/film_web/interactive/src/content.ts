import type { FilmChartPayload, FilmSceneTarget } from "./chart";
import { HOUSE_ACTION, HOUSE_THEME, PERIOD_THEME, PLANET_FUNCTION, SIGN_STYLE } from "./reading-rules.ts";
import { ascendantLongitude, englishSignName } from "../../src/lib/astro.ts";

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
const list = new Intl.ListFormat("en", { type: "conjunction" });
const englishDate = new Intl.DateTimeFormat("en", { dateStyle: "medium", timeZone: "UTC" });
const formatDate = (date: string) => englishDate.format(new Date(date));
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
    ? chart.ascendant ? `${englishSignName(chart.ascendant.sign)} was rising at your birth.` : ""
    : "Add a verified birth time to see your rising sign, houses and life periods.";
  return {
    id: "overview", kind: "fact", kicker: "YOUR CHART", label: "A map of this sky",
    data, text: [`Your birth chart shows ${chart.bodies.length} placements. Explore a planet to see how its sign and house shape the way its themes show up.`, timeNote].filter(Boolean).join(" "),
    group: "overview", target: { kind: "overview", id: "overview" },
  };
};

const bodyReading = (body: FilmChartPayload["bodies"][number]): FilmReading => {
  const place = placement(body);
  const sign = englishSignName(body.sign);
  const houseText = body.houseNumber ? ` in the ${ordinal(body.houseNumber)} house` : "";
  const subject = PLANET_FUNCTION[body.planet];
  const style = SIGN_STYLE[sign];
  const theme = body.houseNumber ? HOUSE_THEME[body.houseNumber] : undefined;
  const text = [
    `${body.planet} sits in ${sign}${body.degree ? ` at ${body.degree}` : ""}${houseText}.`,
    subject && style ? `You express ${subject} ${style}${theme ? `, especially in matters involving ${theme}` : ""}.` : "",
  ].filter(Boolean).join(" ");
  return {
    id: bodyReadingId(body.id), kind: "fact", kicker: body.planet.toUpperCase(), label: `${body.planet} in ${sign}`,
    data: place, text, group: "body", target: { kind: "body", id: body.id, bodyId: body.id },
  };
};

const ascendantReading = (chart: FilmChartPayload): FilmReading | null => {
  const ascendant = chart.ascendant;
  const longitude = ascendantLongitude(chart);
  if (!chart.birthTimeVerified || !ascendant || longitude === null) return null;
  const sign = englishSignName(ascendant.sign);
  const mansion = (ascendant.nakshatra ?? ascendant.lunarMansion)?.split(" (")[0];
  const quarter = ascendant.pada ?? ascendant.mansionQuarter;
  const theme = mansion ? ASC_NAKSHATRA_THEMES[mansion] : undefined;
  const style = SIGN_STYLE[sign];
  const data = [sign, ascendant.degree, mansion, quarter ? `Quarter ${quarter}` : undefined].filter(Boolean).join(" · ");
  return {
    id: "ascendant", kind: "fact", kicker: "ASC", label: `${sign} rising`,
    data,
    text: [
      `${sign} was rising when you were born${ascendant.degree ? ` at ${ascendant.degree}` : ""}.`,
      style ? `You tend to meet new situations ${style}.` : "",
      mansion ? `The rising point falls in ${mansion}${quarter ? `, quarter ${quarter}` : ""}${theme ? `, a lunar mansion associated with ${theme}` : ""}.` : "",
    ].filter(Boolean).join(" "),
    group: "ascendant", target: { kind: "ascendant", id: "ascendant" },
  };
};

const houseReadingFor = (chart: FilmChartPayload, number: number): FilmReading => {
  const row = houseRow(chart, number);
  const mapped = row?.planets.map((reference) => bodyFor(chart, reference)?.planet ?? reference) ?? [];
  const placed = chart.bodies.filter((body) => body.houseNumber === number).map((body) => body.planet);
  const planets = [...new Set([...mapped, ...placed])];
  const sign = row?.sign ? englishSignName(row.sign) : undefined;
  const title = sign ? `House ${number} in ${sign}` : `House ${number}`;
  const ruler = row?.lord ? bodyFor(chart, row.lord) : undefined;
  const placeRuler = ruler?.houseNumber === number
    ? "this same house"
    : ruler?.houseNumber ? `the ${ordinal(ruler.houseNumber)} house` : undefined;
  const text = [
    `${title} covers ${HOUSE_THEME[number]}.`,
    planets.length
      ? `${list.format(planets)} ${planets.length === 1 ? "occupies" : "occupy"} this house.`
      : "This house has no planets.",
    row?.lord ? `${row.lord} rules this house${placeRuler ? ` and sits in ${placeRuler}` : ""}.` : "",
  ].filter(Boolean).join(" ");
  return {
    id: houseReading(number), kind: "fact", kicker: `HOUSE ${number}`, label: title,
    data: [sign, planets.length ? planets.join(" · ") : "No listed planets"].filter(Boolean).join(" · "), text,
    group: "house", target: { kind: "house", id: String(number), houseNumber: number },
  };
};

const aspectReadingFor = (chart: FilmChartPayload, aspect: NonNullable<FilmChartPayload["aspects"]>[number]): FilmReading => {
  const body = bodyFor(chart, aspect.sourcePlanet);
  const source = body?.planet ?? aspect.sourcePlanet;
  const theme = PLANET_FUNCTION[source];
  const house = houseRow(chart, aspect.targetHouseNumber);
  const houseName = `House ${aspect.targetHouseNumber}`;
  const houseTheme = HOUSE_THEME[aspect.targetHouseNumber];
  const targetSign = house?.sign ? englishSignName(house.sign) : undefined;
  const occupants = house?.planets.map((reference) => bodyFor(chart, reference)?.planet ?? reference) ?? [];
  const data = [
    `${source} → House ${aspect.targetHouseNumber}`,
    aspect.strength ? `Strength ${aspect.strength}` : undefined,
    aspect.houseCount !== undefined ? `${aspect.houseCount} houses` : undefined,
  ].filter(Boolean).join(" · ");
  const text = [
    `${source}${body ? ` in ${englishSignName(body.sign)}${body.houseNumber ? ` in House ${body.houseNumber}` : ""}` : ""} casts ${isVedic(chart) && aspect.houseCount ? `a ${ordinal(aspect.houseCount)}-house` : "an"} aspect to ${houseName}${targetSign ? ` in ${targetSign}` : ""}.`,
    occupants.length ? `${list.format(occupants)} ${occupants.length === 1 ? "occupies" : "occupy"} the receiving house.` : "",
    theme && houseTheme ? `This connects ${theme} with ${houseTheme}.` : "",
  ].filter(Boolean).join(" ");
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
    return {
      id: `period-${path}`, kind: "fact", kicker: `LIFE CHAPTER ${path}`, label: `${period.planet} period`,
      data: `${period.start} → ${period.end}`,
      text: [
        `${period.planet} rules this ${isVedic(chart) ? "Dasha" : "major period"} from ${formatDate(period.start)} to ${formatDate(period.end)}.`,
        theme ? `This chapter brings ${theme} into focus.` : "",
        body ? `In your birth chart, ${period.planet} sits in ${englishSignName(body.sign)}${body.houseNumber ? ` in House ${body.houseNumber}` : ""}.` : "",
      ].filter(Boolean).join(" "),
      group: "period", target: { kind: "period", id: path, ...(body ? { bodyId: body.id } : {}) },
    };
  });
};

const deeperReading = (chart: FilmChartPayload, body: FilmChartPayload["bodies"][number]): FilmReading => {
  const place = placement(body);
  const house = body.houseNumber;
  const ruled = chart.houses?.filter(({ lord }) => lord && bodyFor(chart, lord)?.id === body.id) ?? [];
  const mansion = body.nakshatra?.split(" (")[0];
  const theme = mansion ? ASC_NAKSHATRA_THEMES[mansion] : undefined;
  return {
    id: deeperReadingId(body.id), kind: "fact", kicker: `${body.planet.toUpperCase()} · DETAIL`, label: `Explore ${body.planet}`,
    data: place,
    text: [
      `${body.planet} sits in ${englishSignName(body.sign)}${house ? ` in House ${house}` : ""}.`,
      mansion ? `It falls in ${mansion}${body.pada ? `, quarter ${body.pada}` : ""}${theme ? `, which emphasizes ${theme}` : ""}.` : "",
      ruled.length ? `${body.planet} also rules ${list.format(ruled.map(({ number }) => `House ${number}`))}.` : "",
      body.motion === "retrograde" ? "It was moving retrograde at your birth." : "",
      house && HOUSE_ACTION[house] ? `A practical way to explore this placement is to ${HOUSE_ACTION[house]}.` : "",
    ].filter(Boolean).join(" "),
    group: "deeper", target: { kind: "body", id: body.id, bodyId: body.id },
  };
};

export const readingsForChart = (chart: FilmChartPayload): FilmReading[] => {
  const ascendant = ascendantReading(chart);
  const bodies = chart.bodies.map(bodyReading);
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
