import { fromMarkdown } from "mdast-util-from-markdown";
import type { FilmChartPayload, FilmSceneTarget } from "./chart";
import { readingsForChart, type FilmReading } from "./content.ts";
import { filmLabels, filmLocale, type FilmLocale } from "./film-locales.ts";
import { normalizeLegacyWesternMansion } from "./film-astrology-names.ts";

const SECTIONS = {
  intro: "intro", identity: "overview", personality: "overview", strengths: "overview", weaknesses: "overview",
  dasha_theme: "current_dasha", dasha_opportunities: "current_dasha", dasha_challenges: "current_dasha", outro: "outro",
} as const;
type Slot = keyof typeof SECTIONS;
type Section = typeof SECTIONS[Slot];
const slots = Object.keys(SECTIONS) as Slot[];
const overviewScenes = ["PLANET_HOUSE_SIGN", "PLANET_NAKSHATRA", "PLANET_ASPECT", "HOUSE_LORD"];
const dashaScenes = ["PLANET_HOUSE_SIGN", "PLANET_NAKSHATRA", "HOUSE_LORD"];
const introScenes = (mode: FilmChartPayload["mode"]) => [
  "SKY", "ASC", "HOUSE_LORD", mode === "vedic" ? "PLANET_NAKSHATRA" : "PLANET_HOUSE_SIGN",
];
const record = (v: unknown): v is Record<string, unknown> => typeof v === "object" && v !== null && !Array.isArray(v);
const lower = (v: unknown) => typeof v === "string" ? v.trim().toLowerCase() : "";
const same = (a: unknown, b: unknown) => lower(a) !== "" && lower(a) === lower(b);
const westernMansionBase = (v: unknown) => typeof v === "string" ? normalizeLegacyWesternMansion(v).split(" (")[0] : undefined;
const houseTarget = (houseNumber: number): FilmSceneTarget => ({ kind: "house", id: String(houseNumber), houseNumber });

export type ResolvedFilm = { id: string; locale: FilmLocale; localOverview?: true; readings: (FilmReading & { section: Section })[] };
export const filmOverviewReadings = (film?: ResolvedFilm) =>
  film?.readings.filter(({ section }) => section === "overview") ?? [];

function chapterTitle(section: Section, locale: FilmLocale) {
  const labels = filmLabels(locale);
  if (section === "intro") return labels.opening;
  if (section === "current_dasha") return labels.periods;
  return labels[section];
}

// Published prose permits Markdown emphasis only. Keep glyphs in the UI and
// pass plain spoken words to the text clock and native TTS.
type MarkdownNode = { type: string; value?: string; children?: MarkdownNode[] };
const spokenNode = (node: MarkdownNode): string => {
  if (node.type === "text") return node.value ?? "";
  if (node.type === "break") return " ";
  return (node.children ?? []).map(spokenNode).join(["root", "blockquote", "list", "listItem"].includes(node.type) ? " " : "");
};
export const spokenFilmText = (markdown: string) => spokenNode(fromMarkdown(markdown)).replace(/\s+/g, " ").trim();

export const filmSentences = (plainText: string, locale: string) =>
  Array.from(new Intl.Segmenter(locale, { granularity: "sentence" }).segment(plainText),
    ({ segment }) => segment.trim()).filter(Boolean);

/** Assemble a short overview from chart facts, independent of the server manifest. */
export function buildLocalOverviewFilm(chart: FilmChartPayload, revision = 0): ResolvedFilm {
  const locale = filmLocale(chart.locale);
  const source = chart.birthTimeVerified ? chart : {
    ...chart, ascendant: undefined,
    bodies: chart.bodies.map((body) => ({ ...body, houseNumber: undefined })),
  };
  const readings = readingsForChart(source);
  const overview = readings[0];
  const ascendant = readings.find(({ target }) => target.kind === "ascendant");
  const bodies = readings.filter(({ target }) => target.kind === "body");
  const mainBodies = ["sun", "moon"].flatMap((planet) => {
    const body = source.bodies.find((entry) => lower(entry.planet) === planet);
    return bodies.filter(({ target }) => target.bodyId === body?.id);
  });
  const selected = [overview, ...(ascendant ? [ascendant] : []), ...(mainBodies.length ? mainBodies : bodies.slice(0, 1))];
  return {
    id: `local-overview:${locale}:${revision}`, locale, localOverview: true,
    readings: selected.map((reading) => {
      // The next sentence of the manual overview invites the user to tap a planet.
      const text = reading === overview
        ? new Intl.Segmenter(locale, { granularity: "sentence" }).segment(reading.text)[Symbol.iterator]().next().value?.segment.trim() ?? reading.text
        : reading.text;
      return {
        ...reading, id: `local-film-${reading.id}`, section: "overview",
        label: reading === overview ? filmLabels(locale).overview : reading.label,
        text, plainText: spokenFilmText(text),
      };
    }),
  };
}

export const spokenWordsIn = (text: string, locale: string) =>
  Array.from(new Intl.Segmenter(locale, { granularity: "word" }).segment(text)).filter(({ isWordLike }) => isWordLike).length;

/** Upcoming Stories place the change in the last authored paragraph. */
export function filmParagraphStarts(markdown: string, locale: string) {
  const weights = fromMarkdown(markdown).children.map((part) => spokenWordsIn(spokenNode(part), locale)).filter(Boolean);
  const total = weights.reduce((sum, count) => sum + count, 0);
  let consumed = 0;
  return weights.map((count) => {
    const start = consumed / total;
    consumed += count;
    return start;
  });
}

export function filmReadingSeconds(plainText: string, locale: string, wordsPerMinute?: number, rate = 1) {
  const words = Array.from(new Intl.Segmenter(locale, { granularity: "word" }).segment(plainText))
    .filter(({ isWordLike }) => isWordLike).length;
  return Math.max(4, words / ((wordsPerMinute ?? (locale.startsWith("vi") ? 210 : 165)) * rate) * 60 + 1.25);
}

function resolveTarget(scene: string, p: Record<string, unknown>, chart: FilmChartPayload) {
  const body = (value: unknown) => chart.bodies.find((candidate) => same(candidate.planet, value));
  const house = (value: unknown) => chart.houses?.find((candidate) => candidate.number === value);
  const bodyTarget = (value: NonNullable<ReturnType<typeof body>>): FilmSceneTarget => ({
    kind: "body", id: value.id, bodyId: value.id, houseNumber: value.houseNumber,
  });
  if (scene === "SKY") return { target: { kind: "overview", id: "overview" } as FilmSceneTarget };
  if (scene === "ASC") {
    const asc = chart.ascendant;
    if (p.house !== 1 || !asc || !same(asc.sign, p.sign)) return;
    if (chart.mode === "vedic" && (!same(asc.nakshatra, p.nakshatra) || asc.pada !== p.pada)) return;
    if (chart.mode === "western" && (p.nakshatra !== undefined || p.pada !== undefined)) return;
    return { target: { kind: "ascendant", id: "ascendant", houseNumber: 1 } as FilmSceneTarget };
  }
  if (scene === "PLANET_HOUSE_SIGN") {
    const value = body(p.planet);
    if (value && value.houseNumber === p.house && same(value.sign, p.sign)) return { target: { ...bodyTarget(value), emphasizeHouse: true } };
  }
  if (scene === "PLANET_NAKSHATRA") {
    const value = body(p.planet);
    if (!value || value.pada !== p.pada) return;
    const matchesMansion = chart.mode === "western"
      ? same(westernMansionBase(value.nakshatra), westernMansionBase(p.nakshatra))
      : same(value.nakshatra?.split(" (")[0], p.nakshatra);
    if (matchesMansion) return { target: { ...bodyTarget(value), focusNakshatra: true } };
  }
  if (scene === "HOUSE_LORD") {
    const ruled = house(p.ruledHouse);
    const occupied = body(p.lordPlanet);
    if (ruled && occupied && same(ruled.lord, p.lordPlanet) && same(ruled.sign, p.ruledSign)
      && occupied.houseNumber === p.occupiedHouse && same(occupied.sign, p.occupiedSign))
      return { target: { ...bodyTarget(occupied), emphasizeHouse: true }, leadTarget: ruled.number === occupied.houseNumber ? undefined : houseTarget(ruled.number) };
  }
  if (scene === "PLANET_ASPECT") {
    const source = body(p.sourcePlanet);
    const target = house(p.targetHouse);
    const aspect = chart.aspects?.find((entry) => same(entry.sourcePlanet, p.sourcePlanet)
      && entry.targetHouseNumber === p.targetHouse && entry.houseCount === p.aspectNumber);
    const actual = target?.planets.map(lower).sort().join("|");
    const submitted = Array.isArray(p.targetPlanets) ? p.targetPlanets.map(lower).sort().join("|") : undefined;
    if (source && target && aspect && p.aspectSystem === "parashara_drishti" && same(target.sign, p.targetSign) && actual === submitted)
      return { target: { kind: "aspect", id: aspect.id, bodyId: source.id, houseNumber: target.number } as FilmSceneTarget };
  }
}

export function resolveFilmManifest(input: unknown, chart: FilmChartPayload, englishFallback = false): ResolvedFilm {
  const locale = englishFallback ? "en" : filmLocale(chart.locale);
  if (!chart.birthTimeVerified || !record(input) || typeof input.filmId !== "string"
    || !input.filmId || input.status !== "committed" || input.registryVersion !== "1.0" || input.policyVersion !== "1.0"
    || input.openingScene !== "OPENING" || input.endingScene !== "ENDING" || !Array.isArray(input.readings)
    || (input.mode ?? "vedic") !== chart.mode || input.locale !== locale)
    throw new TypeError("Unsupported or uncommitted chart film");
  const fixedIntro = introScenes(chart.mode);
  const seen = new Set<string>();
  const covered = new Set<Slot>();
  const intro: string[] = [];
  let previous = -1;
  const readings = input.readings.map((reading): ResolvedFilm["readings"][number] => {
    if (!record(reading) || typeof reading.readingId !== "string" || !reading.readingId || seen.has(reading.readingId)
      || typeof reading.sceneType !== "string" || typeof reading.slot !== "string"
      || typeof reading.markdown !== "string" || !reading.markdown.trim() || !record(reading.sceneParams))
      throw new TypeError("Invalid film reading");
    const slot = reading.slot as Slot;
    const index = slots.indexOf(slot);
    const section = SECTIONS[slot];
    const scene = reading.sceneType;
    const allowed = slot === "intro" ? fixedIntro : slot === "outro" ? ["SKY"]
      : section === "overview" ? overviewScenes : slot === "dasha_theme" ? dashaScenes : [...dashaScenes, "SKY"];
    if (index < 0 || index < previous || reading.section !== section || !allowed.includes(scene))
      throw new TypeError("Unexpected film reading order");
    previous = index;
    if (slot === "intro") {
      if ((scene === "HOUSE_LORD" && reading.sceneParams.ruledHouse !== 1)
        || ((scene === "PLANET_NAKSHATRA" || scene === "PLANET_HOUSE_SIGN") && !same(reading.sceneParams.planet, "Moon")))
        throw new TypeError("Unexpected intro target");
      intro.push(scene);
    }
    if (slot === "outro" && covered.has(slot)) throw new TypeError("Expected one film outro");
    seen.add(reading.readingId);
    covered.add(slot);
    const targets = resolveTarget(scene, reading.sceneParams, chart);
    if (!targets) throw new TypeError("Film scene does not match the displayed chart");
    const heading = chapterTitle(section, locale);
    const plainText = spokenFilmText(reading.markdown);
    if (!plainText) throw new TypeError("Film reading has no narration");
    return {
      id: reading.readingId, kind: "fact", group: section, section, kicker: "",
      label: heading, data: "", text: reading.markdown, plainText,
      ruleScene: scene, locale, ...targets,
    };
  });
  if (covered.size !== slots.length || intro.join() !== fixedIntro.join()) throw new TypeError("Incomplete film");
  return { id: input.filmId, locale, readings };
}

export const filmChapterTitles = (film: ResolvedFilm) =>
  [...new Set(film.readings.map((reading) => reading.section))].map((section) => chapterTitle(section, film.locale));
