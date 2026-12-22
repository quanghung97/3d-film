import type { FilmChartPayload, FilmSceneTarget } from "./chart";
import { ascendantLongitude, SIGN_EN, signIndex } from "../../src/lib/astro.ts";
import { PATTERNS } from "../../src/storyboard/placement.ts";
import { planetKey } from "../../src/fullfilm/config.ts";
import { filmLabels, filmLocale, type FilmLocale } from "./film-locales.ts";
import { filmPlanetName, filmSignName } from "./film-astrology-names.ts";
import { NAKSHATRA_ARTICLES } from "./nakshatra-articles.ts";
import type { PlacementCopy, ReadingTranslation } from "./reading-copy";
import en from "./locales/readings-en.ts";
import es from "./locales/readings-es.ts";
import fr from "./locales/readings-fr.ts";
import ja from "./locales/readings-ja.ts";
import ko from "./locales/readings-ko.ts";
import vi from "./locales/readings-vi.ts";
import zh from "./locales/readings-zh.ts";
import nakshatraEs from "./locales/nakshatra-es.ts";
import nakshatraFr from "./locales/nakshatra-fr.ts";
import nakshatraJa from "./locales/nakshatra-ja.ts";
import nakshatraKo from "./locales/nakshatra-ko.ts";
import nakshatraVi from "./locales/nakshatra-vi.ts";
import nakshatraZh from "./locales/nakshatra-zh.ts";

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

const translations: Record<FilmLocale, ReadingTranslation> = { en, es, fr, ja, ko, vi, zh };
const mansionTranslations: Record<Exclude<FilmLocale, "en">, Record<keyof typeof NAKSHATRA_ARTICLES, string>> = {
  es: nakshatraEs, fr: nakshatraFr, ja: nakshatraJa, ko: nakshatraKo, vi: nakshatraVi, zh: nakshatraZh,
};
const mansionIndex = new Map(PATTERNS.map(({ index, name }) => [name, index]));
const traditionalPlanets = ["Sun", "Moon", "Mercury", "Venus", "Mars", "Jupiter", "Saturn"];
const nodes = ["North Node", "South Node"];
const dashaPlanets = [...traditionalPlanets, ...nodes];
const themedPlanets = [...traditionalPlanets, "Uranus", "Neptune", "Pluto", ...nodes];

const bodyReadingId = (bodyId: string) => `body-${encodeURIComponent(bodyId)}`;
const aspectReadingId = (aspectId: string) => `aspect-${encodeURIComponent(aspectId)}`;
export const houseReading = (number: number) => `house-${number}`;

const bodyFor = (chart: FilmChartPayload, reference: string) => {
  const key = planetKey(reference).trim().toLowerCase();
  return chart.bodies.find((body) => body.id === reference || planetKey(body.planet).trim().toLowerCase() === key);
};
const houseRow = (chart: FilmChartPayload, number: number) => chart.houses?.find((house) => house.number === number);

function readingContext(locale: FilmLocale) {
  const { copy, vocabulary } = translations[locale];
  const list = new Intl.ListFormat(locale, { type: "conjunction" });
  const date = new Intl.DateTimeFormat(locale, { dateStyle: "medium", timeZone: "UTC" });
  const planetName = (name: string) => filmPlanetName(name, locale);
  const signName = (name: string) => filmSignName(name, locale);

  return {
    locale, copy, planetName, signName,
    formatDate: (value: string) => date.format(new Date(value)),
    listPlanets: (planets: string[]) => list.format(planets.map(planetName)),
    placement: (body: FilmChartPayload["bodies"][number]): PlacementCopy => ({
      planet: planetName(body.planet), sign: signName(body.sign), degree: body.degree, house: body.houseNumber,
    }),
    planetTheme: (planet: string) => vocabulary.planets[themedPlanets.indexOf(planetKey(planet))],
    houseTheme: (house: number) => vocabulary.houses[house - 1],
    signStyle: (sign: string) => {
      const index = signIndex(sign);
      return index === null ? undefined : vocabulary.signs[index];
    },
    periodTheme: (planet: string) => vocabulary.periods[dashaPlanets.indexOf(planetKey(planet))],
    mansionTheme: (name: string) => {
      const index = mansionIndex.get(name);
      return index === undefined ? undefined : vocabulary.ascendantMansions[index];
    },
  };
}
type ReadingContext = ReturnType<typeof readingContext>;

function placementHeading(facts: PlacementCopy, locale: FilmLocale) {
  const { copy } = translations[locale];
  return {
    kicker: facts.planet.toLocaleUpperCase(locale),
    title: copy.title.planet(facts.planet, facts.sign),
    data: [facts.sign, facts.degree, facts.house && copy.house(facts.house)].filter(Boolean).join(" · "),
  };
}

/** Use the scene's resolved planet for the native dock, leaving chapter labels intact. */
export function readingDisplayHeading(chart: FilmChartPayload, reading: FilmReading) {
  const body = reading.ruleScene && reading.target.bodyId
    ? chart.bodies.find(({ id }) => id === reading.target.bodyId) : undefined;
  if (!body) return { title: reading.label, kicker: reading.kicker, data: reading.data };
  const locale = filmLocale(reading.locale ?? chart.locale);
  const heading = placementHeading({
    planet: filmPlanetName(body.planet, locale), sign: filmSignName(body.sign, locale),
    degree: body.degree, house: body.houseNumber,
  }, locale);
  return { ...heading, planetary: true };
}

const overviewReading = (chart: FilmChartPayload, { copy, signName, formatDate, locale }: ReadingContext): FilmReading => {
  const ascendant = chart.ascendant;
  const sign = ascendant ? signName(ascendant.sign) : undefined;
  const data = [
    copy.overview.placements(chart.bodies.length),
    filmLabels(locale).chartMode[chart.mode],
    chart.referenceDate && copy.overview.reference(formatDate(chart.referenceDate)),
    sign && [copy.title.ascendant(sign), ascendant?.degree].filter(Boolean).join(" "),
  ].filter(Boolean).join(" · ");
  const timeNote = chart.birthTimeVerified ? sign && copy.overview.rising(sign) : copy.overview.unverified;
  return {
    id: "overview", kind: "fact", kicker: copy.groups.overview, label: copy.overview.title,
    data, text: [copy.overview.description(chart.bodies.length), timeNote].filter(Boolean).join(" "),
    group: "overview", locale, target: { kind: "overview", id: "overview" },
  };
};

const bodyReading = (body: FilmChartPayload["bodies"][number], context: ReadingContext): FilmReading => {
  const { copy, placement, planetTheme, signStyle, houseTheme, locale } = context;
  const facts = placement(body);
  const { kicker, title, data } = placementHeading(facts, locale);
  const subject = planetTheme(body.planet);
  const style = signStyle(body.sign);
  const theme = facts.house ? houseTheme(facts.house) : undefined;
  const text = [
    copy.placement(facts, true),
    subject && style ? copy.planetMeaning(subject, style, theme) : "",
  ].filter(Boolean).join(" ");
  return {
    id: bodyReadingId(body.id), kind: "fact", kicker, label: title, data,
    text, group: "body", locale, target: { kind: "body", id: body.id, bodyId: body.id },
  };
};

const ascendantReading = (chart: FilmChartPayload, { copy, signName, signStyle, mansionTheme, locale }: ReadingContext): FilmReading | null => {
  const ascendant = chart.ascendant;
  if (!chart.birthTimeVerified || !ascendant || ascendantLongitude(chart) === null) return null;
  const sign = signName(ascendant.sign);
  const mansion = (ascendant.nakshatra ?? ascendant.lunarMansion)?.split(" (")[0];
  const quarterNumber = ascendant.pada ?? ascendant.mansionQuarter;
  const quarter = quarterNumber ? copy.quarter(quarterNumber) : undefined;
  const style = signStyle(ascendant.sign);
  return {
    id: "ascendant", kind: "fact", kicker: copy.groups.ascendant, label: copy.title.ascendant(sign),
    data: [sign, ascendant.degree, mansion, quarter].filter(Boolean).join(" · "),
    text: [
      copy.ascendantPosition(sign, ascendant.degree),
      style ? copy.ascendantMeaning(style) : "",
      mansion ? copy.ascendantMansion(mansion, quarter, mansionTheme(mansion)) : "",
    ].filter(Boolean).join(" "),
    group: "ascendant", locale, target: { kind: "ascendant", id: "ascendant" },
  };
};

const houseReadingFor = (chart: FilmChartPayload, number: number, { copy, planetName, signName, listPlanets, houseTheme, locale }: ReadingContext): FilmReading => {
  const row = houseRow(chart, number);
  const mapped = row?.planets.map((reference) => bodyFor(chart, reference)?.planet ?? reference) ?? [];
  const placed = chart.bodies.filter((body) => body.houseNumber === number).map((body) => body.planet);
  const planets = [...new Set([...mapped, ...placed])];
  const sign = row?.sign ? signName(row.sign) : undefined;
  const title = copy.title.house(copy.house(number), sign);
  const ruler = row?.lord ? bodyFor(chart, row.lord) : undefined;
  const text = [
    copy.houseMeaning(title, houseTheme(number)),
    planets.length ? copy.occupants(listPlanets(planets), planets.length) : copy.emptyHouse,
    row?.lord ? copy.ruler(planetName(ruler?.planet ?? row.lord), number, ruler?.houseNumber) : "",
  ].filter(Boolean).join(" ");
  return {
    id: houseReading(number), kind: "fact", kicker: copy.house(number).toLocaleUpperCase(locale), label: title,
    data: [sign, planets.length ? planets.map(planetName).join(" · ") : copy.unlistedPlanets].filter(Boolean).join(" · "),
    text, group: "house", locale, target: { kind: "house", id: String(number), houseNumber: number },
  };
};

const signReadingFor = (chart: FilmChartPayload, index: number, context: ReadingContext): FilmReading => {
  const { copy, signName, signStyle, listPlanets, locale } = context;
  const canonical = SIGN_EN[index];
  const name = signName(canonical);
  const occupants = chart.bodies.filter((body) => signIndex(body.sign) === index);
  const text = [
    copy.signMeaning(name, signStyle(canonical)!),
    ...occupants.map((body) => copy.placement({
      ...context.placement(body), house: chart.birthTimeVerified ? body.houseNumber : undefined,
    }, true)),
  ].join(" ");
  return { id: `sign-${index + 1}`, target: { kind: "sign", id: String(index + 1) }, kind: "fact",
    kicker: copy.groups.signs, label: name, data: occupants.length ? listPlanets(occupants.map(body => body.planet)) : copy.unlistedPlanets,
    text, group: "sign", locale };
};

const aspectReadingFor = (chart: FilmChartPayload, aspect: NonNullable<FilmChartPayload["aspects"]>[number], context: ReadingContext): FilmReading => {
  const { copy, planetName, signName, planetTheme, houseTheme, listPlanets, locale } = context;
  const body = bodyFor(chart, aspect.sourcePlanet);
  const source = body?.planet ?? aspect.sourcePlanet;
  const planet = planetName(source);
  const house = houseRow(chart, aspect.targetHouseNumber);
  const houseLabel = copy.house(aspect.targetHouseNumber);
  const target = copy.title.house(houseLabel, house?.sign ? signName(house.sign) : undefined);
  const occupants = house?.planets.map((reference) => bodyFor(chart, reference)?.planet ?? reference) ?? [];
  const subject = planetTheme(source);
  const theme = houseTheme(aspect.targetHouseNumber);
  const data = [
    `${planet} → ${houseLabel}`,
    aspect.strength && copy.strength(aspect.strength),
    aspect.houseCount !== undefined && copy.weight(aspect.houseCount),
  ].filter(Boolean).join(" · ");
  const text = [
    copy.aspect(body ? copy.placement({ ...context.placement(body), degree: undefined }) : planet,
      target, chart.mode === "vedic" ? aspect.houseCount : undefined),
    occupants.length ? copy.occupants(listPlanets(occupants), occupants.length, true) : "",
    subject && theme ? copy.aspectMeaning(subject, theme) : "",
  ].filter(Boolean).join(" ");
  return {
    id: aspectReadingId(aspect.id), kind: "fact", kicker: copy.groups.aspects, label: copy.title.aspect(planet, houseLabel),
    data, text, group: "aspect", locale,
    target: { kind: "aspect", id: aspect.id, ...(body ? { bodyId: body.id } : {}), houseNumber: aspect.targetHouseNumber },
  };
};

const periodReadings = (chart: FilmChartPayload, context: ReadingContext): FilmReading[] => {
  if (!chart.birthTimeVerified || !chart.lifePeriods?.length) return [];
  const { copy, planetName, formatDate, periodTheme, locale } = context;
  return chart.lifePeriods.map((period, index) => {
    const path = String(index + 1);
    const body = bodyFor(chart, period.planet);
    const planet = planetName(body?.planet ?? period.planet);
    const theme = periodTheme(body?.planet ?? period.planet);
    const start = formatDate(period.start), end = formatDate(period.end);
    return {
      id: `period-${path}`, kind: "fact", kicker: copy.lifeChapter(index + 1), label: copy.title.period(planet),
      data: `${start} → ${end}`,
      text: [
        copy.period(planet, chart.mode === "vedic", start, end),
        theme ? copy.periodMeaning(theme) : "",
        body ? copy.periodPlacement(copy.placement({ ...context.placement(body), degree: undefined }, true)) : "",
      ].filter(Boolean).join(" "),
      group: "period", locale, target: { kind: "period", id: path, ...(body ? { bodyId: body.id } : {}) },
    };
  });
};

const nakshatraReadings = (locale: FilmLocale): FilmReading[] => PATTERNS.map(({ index, name }) => {
  const key = name as keyof typeof NAKSHATRA_ARTICLES;
  return {
    id: `nakshatra-${index + 1}`, kind: "fact", kicker: "", label: name,
    data: "", text: locale === "en" ? NAKSHATRA_ARTICLES[key] : mansionTranslations[locale][key],
    group: "nakshatra", locale, target: { kind: "nakshatra", id: String(index + 1) },
  };
});

const chartReadings = new WeakMap<FilmChartPayload, FilmReading[]>();
export const readingsForChart = (chart: FilmChartPayload): FilmReading[] => {
  const cached = chartReadings.get(chart);
  if (cached) return cached;
  const context = readingContext(filmLocale(chart.locale));
  const ascendant = ascendantReading(chart, context);
  const bodies = chart.bodies.map((body) => bodyReading(body, context));
  const periods = periodReadings(chart, context);
  const houses = (chart.houses ?? [])
    .map((house) => house.number)
    .filter((number, index, numbers) => Number.isInteger(number) && number >= 1 && number <= 12 && numbers.indexOf(number) === index)
    .sort((a, b) => a - b)
    .map((number) => houseReadingFor(chart, number, context));
  const aspects = (chart.aspects ?? []).map((aspect) => aspectReadingFor(chart, aspect, context));
  const readings = [overviewReading(chart, context), ...(ascendant ? [ascendant] : []), ...bodies, ...periods,
    ...houses, ...SIGN_EN.map((_, index) => signReadingFor(chart, index, context)), ...aspects, ...nakshatraReadings(context.locale)];
  chartReadings.set(chart, readings);
  return readings;
};

export const groupsForChart = (chart: FilmChartPayload): ReadingGroup[] => {
  const readings = readingsForChart(chart);
  const labels = translations[filmLocale(chart.locale)].copy.groups;
  const ids = (group: string) => readings.filter((reading) => reading.group === group).map((reading) => reading.id);
  const houseIds = ids("house");
  const groups: ReadingGroup[] = [
    { title: labels.ascendant, ids: ids("ascendant") },
    { title: labels.planets, ids: ids("body") },
    { title: labels.periods, ids: ids("period") },
    { title: houseIds.length === 12 ? labels.allHouses : labels.houses, ids: houseIds },
    { title: labels.signs, ids: ids("sign") },
    { title: labels.aspects, ids: ids("aspect") },
    { title: filmLabels(chart.locale).mansions[chart.mode], ids: ids("nakshatra") },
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
export const aspectReadingIdFor = aspectReadingId;
