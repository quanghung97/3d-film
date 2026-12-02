// Điều phối camera, tiến trình đọc và các hiệu ứng âm thanh dùng chung.
import { Vector3 } from "three";
import type { FilmChartPayload, FilmSceneTarget } from "./chart";
import { nextReadingId, previousReadingId, readingForChart, readingsForChart, type FilmReading } from "./content";
import { audio, type AudioEvent } from "./audio";
import { sfxEventsForOpening, sfxEventsForScene, sfxEventsForTarget, type FilmSceneBeat } from "./sfx";
import { CLOSING_DURATION, OPENING_DURATION } from "./FilmOpening";
import { BODY_RADII, bodyPos, houseMid } from "../../src/lib/astro";
import { cameraMoveForTarget, cameraTrackForTarget, cameraTwinForTargets, type CameraMove } from "./camera_track";
import { Orbit, type FilmCam } from "./cam";
import { PORTRAIT } from "./layout";
import { focusPointForTarget } from "./project";
import { C, bump, type SceneBeat } from "./store";

export const orbit = new Orbit();
let manualCameraControlActive = false;

export const takeManualCameraControl = () => {
  if ((C.mode === "read" || playbackCameraTrack) && !manualCameraControlActive) {
    if (C.cam) orbit.adopt(C.cam, true);
    playbackCameraTrack = null;
    manualCameraControlActive = true;
  }
};

let shotNumber = 0;
type NarrationSegment = { id: string; start: number; speechDuration: number; duration: number };
type NarrationPlan = { openingDuration: number; closingDuration: number; totalDuration: number; segments: NarrationSegment[] };
let narrationPlan: NarrationPlan | null = null;
let singleNarrationPlan: NarrationPlan | null = null;
let singleNarrationPending = false;
let singleNarrationPlanBeforeExport: NarrationPlan | null = null;
let initialOverviewPending = false;
let initialOverviewStarted = false;
let initialOverviewPendingChart: FilmChartPayload | null = null;
let exportReadingSegment: NarrationSegment | null = null;
let exportReadingId: string | null = null;
let narrationTimelineEnabled = false;
let narrationPosition = 0;
let narrationPositionAt = 0;
let narrationIsPlaying = false;
let playbackIds: string[] = [];
let playbackIndex = -1;
let playbackRemaining = 0;
let playbackChart: FilmChartPayload | null = null;
let playbackOpening = false;
let playbackClosing = false;
let playbackOpeningEvents: AudioEvent[] = [];
let playbackSceneBeats: SceneCue[] = [];
let playbackSceneBeatIndex = -1;
let playbackCameraTrack: PlaybackCameraTrack | null = null;
let playbackEvents: AudioEvent[] = [];

declare global {
  interface Window { AstaraFilmChannel?: { postMessage: (message: string) => void } }
}

const postNative = (message: Record<string, unknown>) => {
  window.AstaraFilmChannel?.postMessage(JSON.stringify(message));
};

const notifyRenderState = () => window.dispatchEvent(new Event("astara-film-render-state"));

type SceneCue = {
  at: number;
  beat: SceneBeat;
  aspectId?: string;
  aspectIds?: string[];
};

type PlaybackCameraTrack = {
  point: Vector3;
  radius: number;
  move: CameraMove;
  durationSeconds: number;
  portrait: boolean;
  start?: FilmCam;
  macroWindow?: readonly [number, number];
  aspectPoints?: Vector3[];
  aspectWindow?: readonly [number, number];
  twinPoints?: [Vector3, Vector3];
  twinRadius?: number;
  twinWindow?: readonly [number, number, number];
  seed: number;
  retrograde: boolean;
  ordinal: number;
};

const shotFor = (target: FilmSceneTarget) => {
  const seed = [...`${target.kind}:${target.id}`].reduce((value, char) => (value * 31 + char.charCodeAt(0)) >>> 0, shotNumber++ * 97);
  const distances = { overview: Orbit.DIST, ascendant: 31, body: 31, house: 39, aspect: 58, period: 34 };
  const pitches = [0.22, 0.39, 0.61, 0.83];
  const rolls = [-0.075, 0, 0.075];
  return {
    distance: distances[target.kind],
    yaw: (((seed % 9) / 8) - 0.5) * 1.8,
    pitch: pitches[seed % pitches.length],
    roll: rolls[Math.floor(seed / 7) % rolls.length],
  };
};

const bodyForTarget = (target: FilmSceneTarget, chart: FilmChartPayload) => {
  if (target.kind === "body") return chart.bodies.find((body) => body.id === (target.bodyId ?? target.id)) ?? null;
  if (target.kind === "period") {
    const period = chart.lifePeriods?.find((item) => item.planet === target.id || item.planet === target.bodyId);
    return chart.bodies.find((body) => body.id === target.bodyId) ?? chart.bodies.find((body) => body.planet === period?.planet) ?? null;
  }
  if (target.kind === "aspect") {
    const aspect = chart.aspects?.find((item) => item.id === target.id);
    return chart.bodies.find((body) => body.planet === aspect?.sourcePlanet) ?? null;
  }
  if (target.kind === "house") return chart.bodies.find((body) => body.houseNumber === target.houseNumber) ?? null;
  return null;
};

const samePlanet = (left: string, right: string) => left.trim().toLowerCase().replace(/[^a-z]/g, "") === right.trim().toLowerCase().replace(/[^a-z]/g, "");

const relatedAspectsFor = (reading: FilmReading, chart: FilmChartPayload, body: FilmChartPayload["bodies"][number] | null) => {
  const aspects = chart.aspects ?? [];
  const selected = reading.target.kind === "aspect" ? aspects.find((aspect) => aspect.id === reading.target.id) : undefined;
  const related = reading.target.kind === "aspect"
    ? selected ? aspects.filter((aspect) => aspect.sourcePlanet === selected.sourcePlanet || aspect.targetHouseNumber === selected.targetHouseNumber) : []
    : reading.target.kind === "house"
      ? aspects.filter((aspect) => aspect.targetHouseNumber === reading.target.houseNumber)
      : body
        ? aspects.filter((aspect) => samePlanet(aspect.sourcePlanet, body.planet))
        : [];
  const ordered = selected ? [selected, ...related.filter((aspect) => aspect.id !== selected.id)] : related;
  const result: NonNullable<FilmChartPayload["aspects"]> = [];
  const seen = new Set<string>();
  const sources = new Set<string>();
  for (const aspect of ordered) {
    const source = aspect.sourcePlanet.trim().toLowerCase();
    if (!seen.has(aspect.id) && !sources.has(source)) {
      result.push(aspect);
      seen.add(aspect.id);
      sources.add(source);
    }
  }
  for (const aspect of ordered) {
    if (result.length >= 6) break;
    if (!seen.has(aspect.id)) { result.push(aspect); seen.add(aspect.id); }
  }
  return result.slice(0, 6);
};

const statusFor = (body: FilmChartPayload["bodies"][number] | null) => body?.statusCategory ?? body?.status;
const isCombustBody = (body: FilmChartPayload["bodies"][number] | null) => !!body?.isCombust || /combust/i.test(body?.combustType ?? "");
const isRetrogradeBody = (body: FilmChartPayload["bodies"][number] | null) => body?.motion === "retrograde" || /retrograde/i.test(`${body?.statusCategory ?? ""} ${body?.status ?? ""}`);

const aspectPointsFor = (aspect: NonNullable<FilmChartPayload["aspects"]>[number], chart: FilmChartPayload) => {
  const body = chart.bodies.find((candidate) => candidate.planet === aspect.sourcePlanet);
  if (!body) return undefined;
  const source = bodyPos(body, chart);
  const destination = houseMid(chart, aspect.targetHouseNumber, 44, 0.1);
  return source && destination ? [source, destination] : undefined;
};

const twinTargetsFor = (body: FilmChartPayload["bodies"][number] | null, chart: FilmChartPayload) => {
  const northNames = new Set(["rahu", "northnode", "ascendingnode"]);
  const southNames = new Set(["ketu", "southnode", "descendingnode"]);
  const nameOf = (candidate: FilmChartPayload["bodies"][number]) => candidate.planet.trim().toLowerCase().replace(/[^a-z]/g, "");
  let pair: [FilmChartPayload["bodies"][number], FilmChartPayload["bodies"][number]] | undefined;
  if (chart.birthTimeVerified && body?.houseNumber !== undefined) {
    const other = chart.bodies.find((candidate) => candidate.id !== body.id && candidate.houseNumber === body.houseNumber);
    if (other) pair = [body, other];
  }
  if (!pair && body) {
    const north = chart.bodies.find((candidate) => northNames.has(nameOf(candidate)));
    const south = chart.bodies.find((candidate) => southNames.has(nameOf(candidate)));
    if (north && south && (north.id === body.id || south.id === body.id)) pair = body.id === south.id ? [south, north] : [north, south];
  }
  if (!pair) return null;
  const first = bodyPos(pair[0], chart);
  const second = bodyPos(pair[1], chart);
  if (!first || !second) return null;
  return {
    points: [first, second] as [Vector3, Vector3],
    radius: Math.max(BODY_RADII[pair[0].planet] ?? 0.72, BODY_RADII[pair[1].planet] ?? 0.72),
  };
};

const mixCamera = (from: FilmCam, to: FilmCam, amount: number): FilmCam => ({
  pos: from.pos.clone().lerp(to.pos, amount),
  look: from.look.clone().lerp(to.look, amount),
  fov: from.fov + (to.fov - from.fov) * amount,
  roll: (from.roll ?? 0) + ((to.roll ?? 0) - (from.roll ?? 0)) * amount,
});

const smooth = (value: number) => { const t = Math.max(0, Math.min(1, value)); return t * t * (3 - 2 * t); };

const cameraTrackForReading = (reading: FilmReading, chart: FilmChartPayload, duration: number, ordinal: number): PlaybackCameraTrack | null => {
  if (reading.target.kind === "overview") return null;
  const point = focusPointForTarget(reading.target, chart);
  if (!point) return null;
  const body = bodyForTarget(reading.target, chart);
  const aspects = relatedAspectsFor(reading, chart, body);
  const aspectPoints = aspects.flatMap((aspect) => aspectPointsFor(aspect, chart) ?? []);
  const twin = twinTargetsFor(body, chart);
  const twinWindow = twin ? [0.21, 0.315, 0.405] as const : undefined;
  const macroWindow = twin ? [0.435, 0.645] as const : [0.24, 0.57] as const;
  const aspectStart = Math.max(twin ? 0.72 : 0.62, duration > 0 ? (duration - 3.2) / duration : 0.62);
  const seed = [...`${reading.target.kind}:${reading.target.id}`].reduce((value, char) => (value * 31 + char.charCodeAt(0)) >>> 0, ordinal + 97);
  const start = C.cam ? { pos: C.cam.pos.clone(), look: C.cam.look.clone(), fov: C.cam.fov, roll: C.cam.roll ?? 0 } : undefined;
  return {
    point,
    radius: body ? BODY_RADII[body.planet] ?? 0.72 : 0.72,
    move: cameraMoveForTarget(reading.target, ordinal),
    durationSeconds: duration,
    portrait: PORTRAIT,
    start,
    macroWindow,
    ...(aspectPoints.length ? { aspectPoints, aspectWindow: [aspectStart, 0.94] as const } : {}),
    ...(twin ? { twinPoints: twin.points, twinRadius: twin.radius, twinWindow } : {}),
    seed,
    retrograde: isRetrogradeBody(body),
    ordinal,
  };
};

const cameraAtProgress = (progress: number) => {
  if (!playbackCameraTrack) return null;
  const track = playbackCameraTrack;
  const camera = cameraTrackForTarget({ ...track, progress });
  if (!track.twinPoints || !track.twinWindow) return camera;
  const [start, middle, end] = track.twinWindow;
  const twinProgress = smooth((progress - start) / (middle - start));
  const twinCamera = cameraTwinForTargets(
    track.twinPoints[0], track.twinPoints[1], track.twinRadius ?? track.radius, track.move, twinProgress, [0, 1], track.portrait,
  );
  const amount = progress < middle
    ? smooth((progress - start) / (middle - start))
    : 1 - smooth((progress - middle) / (end - middle));
  return mixCamera(camera, twinCamera, amount);
};

const sceneBeatsFor = (reading: FilmReading, chart: FilmChartPayload, duration: number): SceneCue[] => {
  const body = bodyForTarget(reading.target, chart);
  const aspects = relatedAspectsFor(reading, chart, body);
  if (reading.target.kind === "overview") return [{ at: 0, beat: "wide" }];
  const sun = body?.planet.trim().toLowerCase() === "sun" && (reading.target.kind === "body" || reading.target.kind === "period");
  const aspectIds = aspects.map((aspect) => aspect.id);
  const aspectAt = Math.max(duration * 0.5, duration - 3.2);
  return [
    { at: 0, beat: reading.target.kind === "aspect" ? "aspect" : "entry", ...(reading.target.kind === "aspect" && aspectIds.length ? { aspectId: reading.target.id, aspectIds } : {}) },
    { at: duration * 0.32, beat: sun ? "macro-sun" : "macro" },
    { at: aspectIds.length ? aspectAt : duration * 0.76, beat: aspectIds.length ? "aspect" : "wide", ...(aspectIds.length ? { aspectId: aspectIds[0], aspectIds } : {}) },
  ];
};

const eventsForBeats = (reading: FilmReading, chart: FilmChartPayload, beats: SceneCue[], ordinal: number) => {
  const body = bodyForTarget(reading.target, chart);
  const status = body?.status;
  const isCombust = isCombustBody(body);
  const events: AudioEvent[] = [];
  beats.forEach((beat, index) => {
    const cue = {
      kind: reading.target.kind,
      beat: beat.beat as FilmSceneBeat,
      ordinal: ordinal + index,
      hasAspect: !!(beat.aspectIds?.length ?? beat.aspectId ?? (reading.target.kind === "aspect" ? reading.target.id : undefined)),
      status,
      statusCategory: body?.statusCategory,
      combustType: body?.combustType,
      isCombust,
    };
    events.push(...sfxEventsForScene(cue).map((event) => ({ ...event, at: event.at + beat.at })));
    if ((beat.beat === "macro" || beat.beat === "macro-sun") && (status || body?.statusCategory || body?.combustType || isCombust)) {
      events.push(...sfxEventsForScene({ ...cue, beat: "dignity", ordinal: ordinal + index }).map((event) => ({ ...event, at: event.at + beat.at })));
    }
  });
  return events;
};

const playbackScript = (chart: FilmChartPayload) => {
  const readings = readingsForChart(chart);
  const overview = readings.filter((reading) => reading.group === "overview");
  const ascendant = readings.filter((reading) => reading.group === "ascendant");
  const planets = readings.filter((reading) => reading.group === "body").sort((a, b) => Number(b.label.startsWith("Sun ")) - Number(a.label.startsWith("Sun ")));
  const aspects = readings.filter((reading) => reading.group === "aspect");
  const selectedAspects: FilmReading[] = [];
  const aspectSources = new Set<string>();
  for (const reading of aspects) {
    const source = reading.target.bodyId ?? reading.target.id;
    if (!aspectSources.has(source) && selectedAspects.length < 4) {
      selectedAspects.push(reading);
      aspectSources.add(source);
    }
  }
  for (const reading of aspects) {
    if (selectedAspects.length >= 4) break;
    if (!selectedAspects.some((selected) => selected.id === reading.id)) selectedAspects.push(reading);
  }
  const periods = readings.filter((reading) => reading.group === "period" && /^period-\d+$/.test(reading.id)).slice(0, 4);
  return [...overview, ...ascendant, ...planets, ...selectedAspects, ...periods];
};

const durationFor = (reading: FilmReading) => {
  if (exportReadingSegment?.id === reading.id) return exportReadingSegment.duration;
  const activePlan = singleNarrationPlan ?? narrationPlan;
  const narration = activePlan?.segments.find((segment) => segment.id === reading.id);
  if (narration) return narration.duration;
  const words = reading.text.trim().split(/\s+/).length;
  return 2.95 + words * 0.14 + 1.25;
};

const applyReading = (readingId: string, chart: FilmChartPayload) => {
  const reading = readingForChart(chart, readingId);
  if (!reading) return false;

  playbackOpening = false;
  manualCameraControlActive = false;
  audio.ensure();
  C.drawer = false;
  C.hover = null;
  C.mode = "read";
  C.readingId = reading.id;
  C.narrationMode = narrationTimelineEnabled;
  const activePlan = singleNarrationPlan ?? narrationPlan;
  C.speechDuration = activePlan?.segments.find((segment) => segment.id === reading.id)?.speechDuration ?? 0;
  C.activeTarget = reading.target;
  C.sceneT = 0;
  C.readingElapsed = 0;
  const duration = durationFor(reading);
  playbackSceneBeats = C.playing
    ? sceneBeatsFor(reading, chart, duration)
    : [{ at: 0, beat: "manual", ...(reading.target.kind === "aspect" ? { aspectId: reading.target.id } : {}) }];
  playbackSceneBeatIndex = 0;
  C.sceneBeat = playbackSceneBeats[0].beat;
  C.sceneAspectId = playbackSceneBeats[0].aspectId ?? null;
  C.sceneAspectIds = playbackSceneBeats[0].aspectIds ?? (C.sceneAspectId ? [C.sceneAspectId] : []);
  C.closingFinished = false;

  const point = focusPointForTarget(reading.target, chart);
  playbackCameraTrack = C.playing && !C.reduced ? cameraTrackForReading(reading, chart, duration, Math.max(0, playbackIndex)) : null;
  if (playbackCameraTrack) C.cam = cameraAtProgress(0);
  else {
    const shot = shotFor(reading.target);
    if (C.cam) orbit.adopt(C.cam);
    orbit.focus(point, shot.distance, shot.yaw, shot.pitch, shot.roll);
    C.cam = orbit.step(0, C.reduced);
  }
  playbackEvents = C.playing
    ? eventsForBeats(reading, chart, playbackSceneBeats, Math.max(0, playbackIndex) * 7)
    : sfxEventsForTarget(reading.target, shotNumber);
  if (!C.playing) {
    const body = bodyForTarget(reading.target, chart);
    if (body && (statusFor(body) || body.combustType || isCombustBody(body))) {
      playbackEvents.push(...sfxEventsForScene({ kind: reading.target.kind, beat: "dignity", ordinal: shotNumber, status: body.status, statusCategory: body.statusCategory, combustType: body.combustType, isCombust: isCombustBody(body) }));
    }
  }
  audio.schedule(playbackEvents, 0);
  if (C.playing) playbackRemaining = duration;
  bump();
  return true;
};

export const start = (id: string, chart: FilmChartPayload) => {
  manualCameraControlActive = false;
  if (narrationTimelineEnabled) postNative({ type: "narration.stop" });
  singleNarrationPlan = null;
  singleNarrationPending = false;
  initialOverviewPending = false;
  initialOverviewPendingChart = null;
  narrationTimelineEnabled = false;
  C.narrationMode = false;
  C.playing = false;
  C.playbackPaused = false;
  playbackChart = null;
  playbackIds = [];
  playbackIndex = -1;
  playbackRemaining = 0;
  playbackOpening = false;
  playbackClosing = false;
  playbackOpeningEvents = [];
  playbackSceneBeats = [];
  playbackSceneBeatIndex = -1;
  playbackCameraTrack = null;
  audio.stop();
  applyReading(id, chart);
};

const playScriptIndex = (index: number, chart: FilmChartPayload) => {
  const id = playbackIds[index];
  if (!id) {
    playbackOpening = false;
    playbackClosing = !C.reduced;
    playbackIndex = playbackIds.length;
    playbackRemaining = playbackClosing ? CLOSING_DURATION : 0;
    playbackSceneBeats = [];
    playbackSceneBeatIndex = -1;
    playbackCameraTrack = null;
    C.sceneT = C.reduced ? CLOSING_DURATION : 0;
    C.readingElapsed = C.reduced ? CLOSING_DURATION : 0;
    C.closingFinished = C.reduced;
    C.sceneBeat = "closing";
    C.sceneAspectId = null;
    C.sceneAspectIds = [];
    if (playbackClosing) {
      C.playing = true;
      C.playbackPaused = false;
      playbackEvents = sfxEventsForScene({ kind: "overview", beat: "closing", ordinal: playbackIndex });
      audio.schedule(playbackEvents, 0);
    } else {
      C.playing = false;
      C.playbackPaused = true;
      playbackEvents = [];
      audio.stop();
    }
    bump();
    return;
  }
  playbackIndex = index;
  applyReading(id, chart);
};

/** Starts a short chart-specific film using the supplied reading data. */
export const startAutoplay = (chart: FilmChartPayload) => {
  if (playbackChart === chart && C.playing && playbackIds.length > 0) return;
  manualCameraControlActive = false;
  postNative({ type: "narration.initialOverviewPlayed" });
  if (narrationPlan) {
    singleNarrationPlan = null;
    singleNarrationPending = false;
    audio.stop();
    playbackChart = chart;
    playbackIds = narrationPlan.segments.map((segment) => segment.id);
    playbackIndex = -1;
    playbackRemaining = 0;
    playbackOpening = true;
    playbackClosing = false;
    playbackOpeningEvents = [];
    playbackSceneBeats = [];
    playbackSceneBeatIndex = -1;
    playbackCameraTrack = null;
    narrationTimelineEnabled = true;
    C.narrationMode = true;
    C.playing = true;
    C.playbackPaused = false;
    C.closingFinished = false;
    C.mode = "explore";
    C.readingId = null;
    C.activeTarget = null;
    C.sceneBeat = "opening";
    C.sceneT = 0;
    C.readingElapsed = 0;
    C.sceneAspectId = null;
    C.sceneAspectIds = [];
    setNarrationClock(0, true);
    postNative({ type: "narration.playFilm", seconds: 0 });
    return;
  }
  narrationTimelineEnabled = false;
  audio.stop();
  playbackChart = chart;
  playbackIds = playbackScript(chart).map((reading) => reading.id);
  playbackIndex = -1;
  playbackRemaining = 0;
  playbackOpening = false;
  playbackClosing = false;
  playbackOpeningEvents = [];
  playbackSceneBeats = [];
  playbackSceneBeatIndex = -1;
  playbackCameraTrack = null;
  C.playing = playbackIds.length > 0;
  C.playbackPaused = false;
  C.closingFinished = false;
  C.sceneAspectId = null;
  C.sceneAspectIds = [];
  if (!C.playing) { bump(); return; }
  if (C.reduced) { playScriptIndex(0, chart); return; }
  playbackOpening = true;
  C.mode = "explore";
  C.readingId = null;
  C.activeTarget = null;
  C.readingElapsed = 0;
  C.sceneT = 0;
  C.sceneBeat = "opening";
  C.sceneAspectId = null;
  playbackOpeningEvents = sfxEventsForOpening();
  playbackEvents = playbackOpeningEvents;
  audio.ensure();
  audio.schedule(playbackOpeningEvents, 0);
  bump();
};

export const startNarrationReading = (readingId: string, chart: FilmChartPayload) => {
  const reading = readingForChart(chart, readingId);
  if (!reading || !narrationPlan || singleNarrationPending) return;
  manualCameraControlActive = false;

  const withBookends = readingId === "overview";
  if (withBookends) postNative({ type: "narration.initialOverviewPlayed" });
  singleNarrationPending = true;
  singleNarrationPlan = null;
  narrationTimelineEnabled = false;
  playbackChart = chart;
  playbackIds = [reading.id];
  playbackIndex = -1;
  playbackOpening = withBookends && narrationPlan.openingDuration > 0;
  playbackClosing = false;
  playbackOpeningEvents = [];
  playbackSceneBeats = [];
  playbackSceneBeatIndex = -1;
  playbackCameraTrack = null;
  C.drawer = false;
  C.playing = false;
  C.playbackPaused = true;
  C.closingFinished = false;
  C.narrationMode = true;
  C.sceneT = 0;
  C.readingElapsed = 0;
  if (playbackOpening) {
    C.mode = "explore";
    C.readingId = null;
    C.activeTarget = null;
    C.sceneBeat = "opening";
  } else {
    C.mode = "read";
    C.readingId = reading.id;
    C.activeTarget = reading.target;
  }
  postNative({
    type: "narration.playReading",
    readingId,
    openingDuration: withBookends ? narrationPlan.openingDuration : 0,
    closingDuration: withBookends ? narrationPlan.closingDuration : 0,
  });
  bump();
};

export const installSingleNarrationPlan = (
  plan: { readingId: string; openingDuration: number; closingDuration: number; speechDuration: number; duration: number },
  chart: FilmChartPayload,
) => {
  singleNarrationPending = false;
  singleNarrationPlan = {
    openingDuration: plan.openingDuration,
    closingDuration: plan.closingDuration,
    totalDuration: plan.openingDuration + plan.duration + plan.closingDuration,
    segments: [{
      id: plan.readingId,
      start: plan.openingDuration,
      speechDuration: plan.speechDuration,
      duration: plan.duration,
    }],
  };
  playbackChart = chart;
  playbackIds = [plan.readingId];
  playbackIndex = -1;
  narrationTimelineEnabled = true;
  narrationPosition = 0;
  setNarrationClock(0, true);
};

export const startInitialOverview = (chart: FilmChartPayload) => {
  if (initialOverviewStarted) return;
  initialOverviewPending = true;
  initialOverviewPendingChart = chart;
  if (!C.appActive) return;
  initialOverviewPending = false;
  initialOverviewPendingChart = null;
  initialOverviewStarted = true;
  if (C.playing || C.mode !== "explore") {
    if (C.playing && C.sceneBeat === "opening") {
      postNative({ type: "narration.initialOverviewPlayed" });
    }
    return;
  }
  if (narrationPlan) startNarrationReading("overview", chart);
  else startAutoplay(chart);
};

export const togglePlayback = (chart: FilmChartPayload) => {
  if (narrationPlan) {
    if (singleNarrationPending) return;
    if (C.playing) postNative({ type: "narration.pause" });
    else if (narrationTimelineEnabled && singleNarrationPlan && narrationPosition >= singleNarrationPlan.totalDuration) {
      startNarrationReading(singleNarrationPlan.segments[0].id, chart);
    } else if (narrationTimelineEnabled && narrationPosition >= narrationPlan.totalDuration) {
      startAutoplay(chart);
    } else if (narrationTimelineEnabled) postNative({ type: "narration.play", seconds: narrationPosition });
    else if (C.readingId) startNarrationReading(C.readingId, chart);
    else startAutoplay(chart);
    return;
  }
  if (C.playing) {
    C.playing = false;
    C.playbackPaused = true;
    audio.stop();
    bump();
    return;
  }
  if (playbackChart === chart && (playbackOpening || playbackClosing || playbackIndex >= 0 && playbackIndex < playbackIds.length)) {
    audio.setActive(C.appActive);
    audio.ensure();
    C.playing = true;
    C.playbackPaused = false;
    audio.schedule(playbackOpening ? playbackOpeningEvents : playbackEvents, C.readingElapsed);
    bump();
    return;
  }
  startAutoplay(chart);
};

/** Keep the screenplay clock in step with the WebView's visible lifecycle. */
export const setFilmActive = (active: boolean) => {
  C.appActive = active;
  notifyRenderState();
  audio.setActive(active);
  if (narrationPlan) {
    postNative({ type: "narration.active", active });
  }
  if (active && initialOverviewPending && narrationPlan) {
    initialOverviewPending = false;
    const chart = initialOverviewPendingChart;
    initialOverviewPendingChart = null;
    initialOverviewStarted = true;
    if (chart && !C.playing && C.mode === "explore") {
      if (narrationPlan) startNarrationReading("overview", chart);
      else startAutoplay(chart);
    } else if (C.playing && C.sceneBeat === "opening") {
      postNative({ type: "narration.initialOverviewPlayed" });
    }
  }
  if (!active && C.playing) {
    C.playing = false;
    C.playbackPaused = true;
    narrationIsPlaying = false;
    audio.stop();
    bump();
  } else if (active && C.playing && !C.playbackPaused) {
    audio.ensure();
    audio.schedule(playbackOpening ? playbackOpeningEvents : playbackEvents, C.readingElapsed);
  }
};

export const selectTarget = (kind: "ascendant" | "body" | "house" | "aspect", id: string, chart: FilmChartPayload) => {
  const reading = readingsForChart(chart).find((candidate) => candidate.target.kind === kind && candidate.target.id === id);
  if (reading) start(reading.id, chart);
};

export const resetForChart = () => {
  if (C.exporting) postNative({ type: "export.cancel" });
  if (narrationPlan) postNative({ type: "narration.stop" });
  narrationPlan = null;
  singleNarrationPlan = null;
  singleNarrationPending = false;
  initialOverviewPending = false;
  initialOverviewPendingChart = null;
  exportReadingSegment = null;
  exportReadingId = null;
  narrationTimelineEnabled = false;
  narrationPosition = 0;
  narrationPositionAt = 0;
  narrationIsPlaying = false;
  audio.stop();
  shotNumber = 0;
  playbackIds = [];
  playbackIndex = -1;
  playbackRemaining = 0;
  playbackChart = null;
  playbackOpening = false;
  playbackClosing = false;
  singleNarrationPlanBeforeExport = null;
  playbackOpeningEvents = [];
  playbackSceneBeats = [];
  playbackSceneBeatIndex = -1;
  playbackCameraTrack = null;
  manualCameraControlActive = false;
  playbackEvents = [];
  C.playing = false;
  C.playbackPaused = false;
  C.readingElapsed = 0;
  C.speechDuration = 0;
  C.narrationMode = false;
  C.narrationReady = false;
  C.narrationError = null;
  Object.assign(orbit, new Orbit());
  C.mode = "explore";
  C.hover = null;
  C.activeTarget = null;
  C.readingId = null;
  C.drawer = false;
  C.showAspects = true;
  C.wall = 0;
  C.sceneT = 0;
  C.sceneBeat = "wide";
  C.sceneAspectId = null;
  C.sceneAspectIds = [];
  C.closingFinished = false;
  C.cam = orbit.step(0, C.reduced);
  bump();
};

export const backToSky = () => {
  if (narrationTimelineEnabled) postNative({ type: "narration.stop" });
  narrationTimelineEnabled = false;
  C.narrationMode = false;
  audio.stop();
  C.playing = false;
  playbackIds = [];
  playbackIndex = -1;
  playbackRemaining = 0;
  playbackChart = null;
  C.playbackPaused = false;
  playbackClosing = false;
  C.readingElapsed = 0;
  playbackOpening = false;
  playbackOpeningEvents = [];
  playbackSceneBeats = [];
  playbackSceneBeatIndex = -1;
  playbackCameraTrack = null;
  manualCameraControlActive = false;
  playbackEvents = [];
  C.mode = "explore";
  C.hover = null;
  C.activeTarget = null;
  C.readingId = null;
  C.sceneBeat = "wide";
  C.sceneAspectId = null;
  C.sceneAspectIds = [];
  C.closingFinished = false;
  if (C.cam) orbit.adopt(C.cam);
  orbit.focus(null);
  bump();
};

export const goNext = (chart: FilmChartPayload) => {
  if (narrationTimelineEnabled) postNative({ type: "narration.stop" });
  narrationTimelineEnabled = false;
  C.narrationMode = false;
  C.playing = false;
  playbackIds = [];
  playbackIndex = -1;
  playbackRemaining = 0;
  playbackChart = null;
  C.playbackPaused = false;
  playbackOpening = false;
  playbackClosing = false;
  playbackOpeningEvents = [];
  playbackSceneBeats = [];
  playbackSceneBeatIndex = -1;
  playbackCameraTrack = null;
  const next = C.readingId && nextReadingId(chart, C.readingId);
  if (next) start(next, chart);
};

export const goPrev = (chart: FilmChartPayload) => {
  if (narrationTimelineEnabled) postNative({ type: "narration.stop" });
  narrationTimelineEnabled = false;
  C.narrationMode = false;
  C.playing = false;
  playbackIds = [];
  playbackIndex = -1;
  playbackRemaining = 0;
  playbackChart = null;
  C.playbackPaused = false;
  playbackOpening = false;
  playbackClosing = false;
  playbackOpeningEvents = [];
  playbackSceneBeats = [];
  playbackSceneBeatIndex = -1;
  playbackCameraTrack = null;
  const previous = C.readingId && previousReadingId(chart, C.readingId);
  if (previous) start(previous, chart);
};

export const readingTarget = (chart: FilmChartPayload, id: string): FilmSceneTarget | null => readingForChart(chart, id)?.target ?? null;

export const narrationConfigForChart = (chart: FilmChartPayload) => ({
  chartKey: JSON.stringify(chart),
  openingDuration: C.reduced ? 0 : OPENING_DURATION,
  closingDuration: C.reduced ? 0 : CLOSING_DURATION,
  readings: playbackScript(chart).map(({ id, text }) => ({ id, text })),
  exportReadings: readingsForChart(chart).map(({ id, label, text }) => ({ id, label, text })),
});

export const installNarrationPlan = (plan: NarrationPlan) => {
  narrationPlan = plan;
  singleNarrationPlan = null;
  singleNarrationPending = false;
  C.narrationReady = true;
  C.narrationError = null;
  bump();
};

export const setNarrationError = (message: string) => {
  narrationPlan = null;
  singleNarrationPlan = null;
  singleNarrationPending = false;
  initialOverviewPending = false;
  initialOverviewPendingChart = null;
  narrationTimelineEnabled = false;
  C.narrationReady = false;
  C.narrationError = message;
  C.exportError = message;
  bump();
};

const applyNarrationTime = (seconds: number, playing: boolean) => {
  const plan = singleNarrationPlan ?? narrationPlan;
  const chart = playbackChart;
  if (!plan || !chart) return;
  const time = Math.max(0, Math.min(plan.totalDuration, seconds));
  narrationPosition = time;
  narrationPositionAt = performance.now();
  narrationIsPlaying = playing;
  C.wall = time;
  C.playing = playing && time < plan.totalDuration;
  C.playbackPaused = !C.playing;
  C.narrationMode = true;

  if (time < plan.openingDuration) {
    if (!playbackOpening) {
      manualCameraControlActive = false;
      playbackOpening = true;
      playbackClosing = false;
      playbackIndex = -1;
      playbackCameraTrack = null;
      C.mode = "explore";
      C.readingId = null;
      C.activeTarget = null;
      C.sceneBeat = "opening";
      C.closingFinished = false;
    }
    C.sceneT = time;
    C.readingElapsed = time;
    return;
  }

  const segmentIndex = plan.segments.findIndex(
    (segment) => time < segment.start + segment.duration,
  );
  if (segmentIndex >= 0) {
    const segment = plan.segments[segmentIndex];
    if (playbackIndex !== segmentIndex || C.readingId !== segment.id || playbackClosing) {
      playbackOpening = false;
      playbackClosing = false;
      playbackIndex = segmentIndex;
      C.playing = true;
      C.playbackPaused = false;
      applyReading(segment.id, chart);
      C.playing = playing;
      C.playbackPaused = !playing;
    }
    const localTime = Math.max(0, time - segment.start);
    C.playing = playing;
    C.playbackPaused = !playing;
    C.narrationMode = true;
    C.speechDuration = segment.speechDuration;
    C.sceneT = localTime;
    C.readingElapsed = localTime;
    if (playbackCameraTrack) {
      C.cam = cameraAtProgress(localTime / segment.duration);
    }
    while (
      playbackSceneBeatIndex + 1 < playbackSceneBeats.length &&
      localTime >= playbackSceneBeats[playbackSceneBeatIndex + 1].at
    ) {
      playbackSceneBeatIndex++;
      const beat = playbackSceneBeats[playbackSceneBeatIndex];
      C.sceneBeat = beat.beat;
      C.sceneAspectId = beat.aspectId ?? null;
      C.sceneAspectIds = beat.aspectIds ?? (beat.aspectId ? [beat.aspectId] : []);
    }
    return;
  }

  const closingTime = Math.max(0, time - (plan.totalDuration - plan.closingDuration));
  if (plan.closingDuration <= 0) {
    const segment = plan.segments[plan.segments.length - 1];
    if (segment) {
      C.mode = "read";
      C.readingId = segment.id;
      C.activeTarget = readingForChart(chart, segment.id)?.target ?? null;
      C.readingElapsed = segment.duration;
      C.sceneT = segment.duration;
    }
    C.playing = false;
    C.playbackPaused = true;
    playbackOpening = false;
    playbackClosing = false;
    return;
  }
  if (!playbackClosing) {
    manualCameraControlActive = false;
    playbackOpening = false;
    playbackClosing = true;
    playbackIndex = plan.segments.length;
    playbackCameraTrack = null;
    C.mode = "explore";
    C.readingId = null;
    C.activeTarget = null;
    C.sceneBeat = "closing";
    C.sceneAspectId = null;
    C.sceneAspectIds = [];
  }
  C.sceneBeat = "closing";
  C.sceneT = closingTime;
  C.readingElapsed = closingTime;
  C.closingFinished = closingTime >= plan.closingDuration;
  C.playing = playing && !C.closingFinished;
  C.playbackPaused = !C.playing;
};

export const setNarrationClock = (seconds: number, playing: boolean) => {
  if (!narrationPlan && !singleNarrationPlan) return;
  narrationTimelineEnabled = true;
  applyNarrationTime(seconds, playing);
  bump();
};

export const beginFilmExport = () => {
  C.exporting = true;
  C.exportProgress = 0;
  C.exportError = null;
  bump();
  notifyRenderState();
};

export const beginFilmExportCapture = () => {
  C.exportCapture = true;
  bump();
  notifyRenderState();
};

export const setFilmExportProgress = (progress: number) => {
  C.exportProgress = Math.max(0, Math.min(1, progress));
  bump();
};

export const endFilmExport = () => {
  C.exportCapture = false;
  C.exporting = false;
  C.exportProgress = 0;
  exportReadingSegment = null;
  exportReadingId = null;
  singleNarrationPlan = singleNarrationPlanBeforeExport;
  singleNarrationPlanBeforeExport = null;
  bump();
  notifyRenderState();
};

export const setFilmExportError = (message: string) => {
  C.exportCapture = false;
  C.exporting = false;
  C.exportProgress = 0;
  C.exportError = message;
  exportReadingSegment = null;
  exportReadingId = null;
  singleNarrationPlan = singleNarrationPlanBeforeExport;
  singleNarrationPlanBeforeExport = null;
  bump();
  notifyRenderState();
};

export const setFilmReadingTimeForExport = (
  readingId: string,
  elapsedSeconds: number,
  speechDuration: number,
  readingDuration: number,
  chart: FilmChartPayload,
  openingDuration = 0,
  closingDuration = 0,
) => {
  const reading = readingForChart(chart, readingId);
  if (!reading) return;
  if (exportReadingId !== readingId || playbackChart !== chart) {
    singleNarrationPlanBeforeExport = singleNarrationPlan;
    exportReadingId = readingId;
    exportReadingSegment = { id: readingId, start: openingDuration, speechDuration, duration: readingDuration };
    narrationTimelineEnabled = false;
    singleNarrationPlan = {
      openingDuration,
      closingDuration,
      totalDuration: openingDuration + readingDuration + closingDuration,
      segments: [{ id: readingId, start: openingDuration, speechDuration, duration: readingDuration }],
    };
    playbackChart = chart;
    playbackIndex = 0;
    playbackOpening = openingDuration > 0;
    playbackClosing = false;
    C.playing = true;
    C.playbackPaused = false;
    audio.stop();
    applyReading(readingId, chart);
    audio.stop();
    C.playing = false;
    C.playbackPaused = true;
    C.narrationMode = true;
    C.speechDuration = speechDuration;
  }
  const localTime = Math.max(0, Math.min(singleNarrationPlan!.totalDuration, elapsedSeconds));
  applyNarrationTime(localTime, true);
  C.playing = false;
  C.playbackPaused = true;
  C.narrationMode = true;
  C.speechDuration = speechDuration;
  bump();
};

export const clearFilmExportError = () => {
  C.exportError = null;
  C.narrationError = null;
  bump();
};

let fpsAcc = 0;
let fpsFrames = 0;
/** Called once per R3F frame. */
export const step = (dt: number) => {
  if (!C.appActive || C.playbackPaused) return;
  if (narrationTimelineEnabled && narrationPlan) {
    const elapsed = narrationIsPlaying ? (performance.now() - narrationPositionAt) / 1000 : 0;
    applyNarrationTime(narrationPosition + elapsed, narrationIsPlaying);
    if (manualCameraControlActive && !playbackCameraTrack) C.cam = orbit.step(dt, C.reduced);
    if (!C.freeze) bump();
    return;
  }
  dt = Math.min(dt, 0.1);
  C.wall += dt;
  if (!C.reduced || playbackOpening) C.sceneT += dt;
  fpsAcc += dt;
  fpsFrames++;
  if (fpsAcc > 0.5) {
    C.fps = fpsFrames / fpsAcc;
    fpsAcc = 0;
    fpsFrames = 0;
  }

  if (!C.playing || playbackOpening || !playbackCameraTrack) C.cam = orbit.step(dt, C.reduced);
  if (C.playing && C.appActive) {
    C.readingElapsed += dt;
    if (playbackOpening) {
      if (C.readingElapsed >= OPENING_DURATION && playbackChart) playScriptIndex(0, playbackChart);
    } else if (playbackClosing) {
      if (C.readingElapsed >= CLOSING_DURATION) {
        C.sceneT = CLOSING_DURATION;
        C.playing = false;
        C.playbackPaused = true;
        C.closingFinished = true;
        playbackClosing = false;
        audio.stop();
        bump();
      }
    } else {
      if (playbackCameraTrack) C.cam = cameraAtProgress(C.readingElapsed / playbackCameraTrack.durationSeconds);
      while (playbackSceneBeatIndex + 1 < playbackSceneBeats.length && C.readingElapsed >= playbackSceneBeats[playbackSceneBeatIndex + 1].at) {
        playbackSceneBeatIndex++;
        const beat = playbackSceneBeats[playbackSceneBeatIndex];
        C.sceneBeat = beat.beat;
        C.sceneAspectId = beat.aspectId ?? null;
        C.sceneAspectIds = beat.aspectIds ?? (beat.aspectId ? [beat.aspectId] : []);
      }
      playbackRemaining -= dt;
      if (playbackRemaining <= 0 && playbackChart) {
        if (playbackCameraTrack) C.cam = cameraAtProgress(1);
        playScriptIndex(playbackIndex + 1, playbackChart);
      }
    }
  }
  if (!C.freeze) bump();
};
