import type { FilmChartPayload } from "./chart";
import { groupsForChart, readingForChart } from "./content";
import { filmLabels, filmLocale, supportedFilmLocale } from "./film-locales";
import { filmOverviewReadings, spokenFilmText, spokenWordsIn } from "./film-manifest";
import { sky, type SkyNames } from "./film-sky";
import { upcoming } from "./film-upcoming";
import { sceneMilestones } from "./upcoming-events";
import { upcomingLabels } from "./upcoming-locales";
import { skyLabels } from "./sky-locales";
import { C } from "./store";

const captions = new WeakMap<object, { text: string; end: number }[]>();
function captionFor(key: object, markdown: string, locale: string, elapsed: number, duration: number) {
  if (!duration) return undefined;
  let phrases = captions.get(key);
  if (!phrases) {
    let end = 0;
    phrases = [...new Intl.Segmenter(locale, { granularity: "sentence" }).segment(spokenFilmText(markdown))]
      .map(({ segment }) => ({ text: segment.trim(), end: end += spokenWordsIn(segment, locale) }))
      .filter(({ text }) => text.length > 0);
    captions.set(key, phrases);
  }
  const spoken = Math.min(1, elapsed / duration) * (phrases.at(-1)?.end ?? 0);
  return (phrases.find(({ end }) => end > spoken) ?? phrases.at(-1))?.text;
}

/** Project the animation engine's state without moving its timing into Flutter. */
export function nativeFilmState(chart: FilmChartPayload, names: SkyNames | null, upcomingEnabled: boolean) {
  const film = filmLabels(chart.locale);
  const skyCopy = skyLabels(chart.locale);
  const events = upcomingLabels(chart.locale);
  const opening = !sky.active && !upcoming.active && C.sceneBeat === "opening";
  const closing = !sky.active && !upcoming.active && C.sceneBeat === "closing";
  const reading = C.readingId ? readingForChart(chart, C.readingId) : null;
  const frame = sky.active && !upcoming.active ? sky.frame() : null;
  const selected = frame?.bodies.find(({ planet }) => planet === sky.selectedPlanet);
  const card = upcoming.card;
  const clip = upcoming.playback;
  const position = sky.playing ? Math.floor(sky.utcMs / 3_600_000) * 3_600_000 : sky.utcMs;
  return {
    type: "film.ui",
    view: upcoming.active ? "upcoming" : sky.active ? "sky" : opening ? "opening"
      : closing ? "closing" : C.mode === "read" && reading ? "reading" : "overview",
    chartMode: film.chartMode[chart.mode],
    referenceDate: chart.opening?.birthDate ?? chart.referenceDate,
    active: C.appActive,
    playing: C.playing,
    finished: C.closingFinished,
    speed: C.readingRate,
    muted: C.muted,
    showAspects: C.showAspects,
    hasAspects: (chart.aspects?.length ?? 0) > 0,
    skyEnabled: names !== null,
    upcomingEnabled,
    drawer: C.drawer,
    overviewFilm: filmOverviewReadings(chart.film).length > 0,
    englishFallback: chart.film?.locale === "en" && filmLocale(chart.locale) !== "en",
    playStatus: chart.film ? C.narrationReady || C.narrationError ? "ready" : "preparing"
      : !chart.birthTimeVerified || C.filmRequest === "unavailable" ? "unavailable" : C.filmRequest,
    playLabel: C.playing ? film.pause : C.narrationError ? film.withoutVoice : film.play,
    reading: reading && { id: reading.id, title: reading.label, kicker: reading.kicker, data: reading.data,
      text: reading.text, paced: !!reading.ruleScene,
      caption: C.narrationMode || chart.film?.localOverview
        ? captionFor(reading, reading.text, reading.locale ?? chart.locale, C.readingElapsed, C.speechDuration) : undefined },
    voiceEnabled: !!supportedFilmLocale(chart.locale),
    groups: C.drawer ? groupsForChart(chart).map(({ title, ids }) => ({
      title,
      entries: ids.map((id) => {
        const reading = readingForChart(chart, id);
        return { id, title: reading?.label, description: reading && (reading.data || reading.text) };
      }),
    })) : [],
    sky: sky.active && !upcoming.active ? {
      utcMs: frame ? position : sky.pending?.atUtcMs ?? sky.failure?.atUtcMs,
      range: sky.range, playing: sky.playing, loading: !!sky.pending, failed: !!sky.failure,
      ready: !!frame, selected: sky.selectedPlanet,
      quality: frame?.interpolated ? skyCopy.interpolated : skyCopy.exact,
      planets: frame?.bodies.map(({ planet }) => ({ id: planet, title: names?.planets[planet] ?? planet })),
      detail: selected && {
        name: names?.planets[selected.planet] ?? selected.planet,
        sign: names?.signs[Math.floor(selected.longitudeDeg / 30)],
        degree: Math.floor(selected.longitudeDeg % 30 * 10000) / 10000,
        latitude: selected.latitudeDeg.toFixed(4),
        distance: selected.distanceAu.toFixed(4),
        motion: selected.longitudeSpeedDegPerDay < 0 ? skyCopy.retrograde : skyCopy.direct,
      },
    } : null,
    upcoming: upcoming.active ? {
      loading: upcoming.loading, failed: upcoming.failed, sceneLoading: upcoming.sceneLoading,
      sceneFailed: upcoming.sceneFailed, locale: upcoming.storyLanguage,
      utcMs: upcoming.sceneSample?.utcMs ?? upcoming.deck?.sky.utcMs,
      interpolated: C.upcomingScene?.interpolated ?? false,
      cards: card ? [] : upcoming.deck?.cards.map((event) => ({ id: event.id, title: event.masterTitle,
        at: event.sortAtUtc, timing: event.timing && events.timing[event.timing] })) ?? [],
      firstFutureId: upcoming.firstFutureCardId,
      card: card && { title: card.masterTitle, at: card.sortAtUtc, topics: card.topics, milestones: card.milestones,
        scenes: sceneMilestones(card.scene).map(({ id, at }) => ({ id, at, label: events[id] })) },
      topicId: upcoming.topic?.topicId,
      playback: clip && { state: clip.state,
        caption: upcoming.topic && captionFor(upcoming.topic, upcoming.topic.narrative, upcoming.storyLanguage, clip.elapsed, clip.speechDuration) },
    } : null,
    labels: {
      ...film, sky: skyCopy.sky, chart: skyCopy.chart, skyTimeline: skyCopy.timeline, skyNow: skyCopy.now,
      skyOptions: skyCopy.options, skyPlanet: skyCopy.planet, skyLoading: skyCopy.loading,
      skyFailed: frame ? skyCopy.retained : skyCopy.failed,
      skyRetry: skyCopy.retry, skyPlay: skyCopy.play, skyPause: skyCopy.pause,
      skyLatitude: skyCopy.latitude, skyDistance: skyCopy.distance,
      upcoming: events.upcoming, eventEmpty: events.empty, eventLoading: events.loading,
      eventFailed: events.failed, missingScene: events.missingScene, englishStory: events.englishStory,
      entry: events.entry, exact: events.exact, exit: events.exit,
    },
  };
}
