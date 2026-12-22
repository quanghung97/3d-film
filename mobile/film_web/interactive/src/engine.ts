// Điều phối camera, tiến trình đọc và các hiệu ứng âm thanh dùng chung.
import { Vector3 } from "three";
import type { FilmChartPayload, FilmSceneTarget } from "./chart";
import { chartAtSkySample, sky, skyChart } from "./film-sky";
import { upcoming } from "./film-upcoming";
import { cameraForUpcoming, upcomingCue, upcomingMotionProgress, upcomingMotionSample, upcomingStage, upcomingStillShot, upcomingTimeline, type UpcomingStage } from "./upcoming-direction";
import { sceneMilestones, type EventCard, type EventTopic } from "./upcoming-events";
import type { SkySample } from "./sky-timeline";
import { nextReadingId, previousReadingId, readingForChart, readingsForChart, type FilmReading } from "./content";
import { audio, type AudioEvent } from "./audio";
import { sfxEventsForOpening, sfxEventsForScene, sfxEventsForTarget, type FilmSceneBeat } from "./sfx";
import { CLOSING_DURATION, OPENING_DURATION } from "./FilmOpening";
import { BODY_RADII, HOUSE_MARKER_RADIUS, SIGN_ART_SCALE, ascendantLongitude, bodyLongitude, bodyPos, houseMid, skyBodyPositions } from "../../src/lib/astro";
import {
  CAMERA_ENTRY_SECONDS, EXTERIOR_ENTRY_SHARE, cameraAspectForFilm, cameraExteriorForReading, cameraFlyArc, cameraMacroForTarget, cameraMoveForTarget, cameraNakshatraForFilm, cameraPacingForScene,
  cameraReadingDeparture, cameraReadingFlight, cameraReadingFlightSeconds, cameraRestForTarget, cameraSkyForFilm, cameraTrackForTarget, cameraTwinForTargets,
  differentReadingSectors, needsExteriorReadingFlight, pickCameraVariant, type CameraMove,
} from "./camera_track";
import { cloneCam, mixCam, Orbit, type FilmCam } from "./cam";
import { PORTRAIT } from "./layout";
import { aspectCurve, focusPointForTarget, type ChartHit } from "./project";
import { filmChapterTitles, filmOverviewReadings, filmParagraphStarts, filmReadingSeconds, filmSentences, spokenFilmText } from "./film-manifest";
import { C, bump, type SceneBeat } from "./store";
import { NarrationClock } from "./narration-clock";
import { extendsFilmNarration, matchesFilmNarration, type NarrationPlan } from "./narration-plan";
import { nakshatraRelicPosition } from "./nakshatra-relic-geometry";
import { chartReadingShots, type ChartReadingShot } from "./chart-reading-shots";

export const orbit = new Orbit();
const BODY_FOCUS_DISTANCE = 31;
const HOUSE_FOCUS_RADIUS = SIGN_ART_SCALE / 2;
let manualCameraControlActive = false;
let pendingManualTarget: FilmSceneTarget | null = null;

const completeManualDeparture = () => {
  if (pendingManualTarget) C.activeTarget = pendingManualTarget;
  pendingManualTarget = null;
};

export const takeManualCameraControl = () => {
  if ((C.mode === "read" || playbackCameraTrack) && !manualCameraControlActive) {
    completeManualDeparture();
    if (C.cam) orbit.adopt(C.cam, true);
    playbackCameraTrack = null;
    chartReadingCamera = null;
    manualCameraControlActive = true;
  }
};

export const holdChartReading = () => {
  if (chartReadingCamera && C.activeTarget?.kind !== "nakshatra") {
    chartReadingCamera.shots.splice(chartReadingCamera.index + 1);
  }
};

let shotNumber = 0;
const NATIVE_CLOCK_RESOLUTION = 0.001; // Player positions can be rounded to milliseconds.
const LORDSHIP_HOUSE_ENTRY_SECONDS = 1.25;
const LORDSHIP_HOUSE_PHASE_SECONDS = LORDSHIP_HOUSE_ENTRY_SECONDS + 2;
const LORDSHIP_MINIMUM_SECONDS = LORDSHIP_HOUSE_PHASE_SECONDS + CAMERA_ENTRY_SECONDS + 3;
let narrationPlan: NarrationPlan | null = null;
let singleNarrationPlan: NarrationPlan | null = null;
let singleNarrationPending = false;
let overviewNarrationPlan: NarrationPlan | null = null;
let playingOverview = false;
let narrationTimelineEnabled = false;
let narrationPosition = 0;
let narrationIsPlaying = false;
const narrationClock = new NarrationClock();
let playbackIds: string[] = [];
let playbackIndex = -1;
let playbackRemaining = 0;
let playbackChart: FilmChartPayload | null = null;
let playbackOpening = false;
let openingStartedAt = 0;
let openingRequest = 0;
let pendingOpening: number | null = null;
let lastCheckpointAt = -Infinity;
let checkpointFilm: string | null = null;
let checkpointPlaying = false;
let playbackClosing = false;
let playbackSceneBeats: SceneCue[] = [];
let playbackSceneBeatIndex = -1;
let playbackCameraTrack: PlaybackCameraTrack | null = null;
let chartReadingCamera: {
  shots: ChartReadingShot[]; index: number; elapsed: number; from: FilmCam; velocity?: Vector3; flight?: number; destination?: FilmCam;
} | null = null;
let playbackEvents: AudioEvent[] = [];
let filmReturnPoint: { filmId: string; clock: number; elapsed: number; index: number; opening: boolean; narration: boolean } | null = null;
const readingCameraChoices = new Map<string, { variant: number; start?: FilmCam; startVelocity?: Vector3 }>();
const lastVariantByScene = new Map<string, number>();
let cameraSeed = 0;

declare global {
  interface Window { AstaraFilmChannel?: { postMessage: (message: string) => void } }
}

const postNative = (message: Record<string, unknown>) => {
  window.AstaraFilmChannel?.postMessage(JSON.stringify(message));
};

/** Retain the latest full-Film position in Flutter in case the renderer dies. */
const publishPlaybackCheckpoint = (force = false) => {
  const filmId = playbackChart?.film?.id;
  if (!filmId || playingOverview || singleNarrationPlan || !narrationPlan ||
      (!C.playing && !C.playbackPaused && !playbackOpening)) {
    if (checkpointFilm !== null) postNative({ type: "film.playback", active: false });
    checkpointFilm = null;
    return;
  }
  const now = performance.now();
  if (!force && checkpointFilm === filmId && checkpointPlaying === C.playing && now - lastCheckpointAt < 500) return;
  checkpointFilm = filmId;
  checkpointPlaying = C.playing;
  lastCheckpointAt = now;
  postNative({
    type: "film.playback", active: true, filmId,
    seconds: playbackOpening ? C.readingElapsed : narrationPosition,
    playing: C.playing, opening: playbackOpening,
  });
};

const activeNarrationPlan = () => singleNarrationPlan ?? overviewNarrationPlan ?? narrationPlan;

export const isFilmPlaying = () => C.playing && playbackChart !== null && !singleNarrationPlan;

/** Read ahead in the sequence actually being played, including the shorter Chart Overview. */
export const upcomingFilmReadings = (chart: FilmChartPayload): readonly FilmReading[] => {
  if (playbackChart !== chart) return chart.film?.readings ?? [];
  if (singleNarrationPlan) return [];
  if (!playingOverview) return chart.film?.readings.slice(playbackIndex + 1) ?? [];
  return playbackIds.slice(playbackIndex + 1).map((id) => readingForChart(chart, id)).filter((reading) => reading !== null);
};

const notifyRenderState = () => window.dispatchEvent(new Event("astara-film-render-state"));

type SceneCue = {
  at: number;
  beat: SceneBeat;
  aspectId?: string;
  aspectIds?: string[];
  target?: FilmSceneTarget;
};

type ReadingDirection = ReturnType<typeof cameraPacingForScene> & {
  scene: string; variant: number; leadSeconds: number; start?: FilmCam; startVelocity?: Vector3;
};

type PlaybackCameraTrack = {
  point: Vector3;
  lead?: { point: Vector3; move: CameraMove };
  direction?: ReadingDirection;
  radius: number;
  move: CameraMove;
  durationSeconds: number;
  portrait: boolean;
  start?: FilmCam;
  approach?: FilmCam;
  /** Camera velocity at the cut, in world units per second, carried into the entry flight. */
  startVelocity?: Vector3;
  macroWindow?: readonly [number, number];
  exitStart?: number;
  shortExterior?: boolean;
  aspectPoints?: Vector3[];
  aspectWindow?: readonly [number, number];
  nakshatra?: Vector3;
  twinPoints?: [Vector3, Vector3];
  twinRadius?: number;
  twinWindow?: readonly [number, number, number];
  seed: number;
  retrograde: boolean;
  ordinal: number;
};

const shotFor = (target: FilmSceneTarget) => {
  // Start on the same side of the planet as the narrated close-up.
  if (target.kind === "body") return { distance: BODY_FOCUS_DISTANCE, yaw: Math.PI, pitch: 0.42, roll: 0 };
  const seed = [...`${target.kind}:${target.id}`].reduce((value, char) => (value * 31 + char.charCodeAt(0)) >>> 0, shotNumber++ * 97);
  const distances = { overview: Orbit.DIST, ascendant: 31, body: BODY_FOCUS_DISTANCE, house: 39, aspect: 58, period: 34, nakshatra: 24 };
  const pitches = [0.44, 0.55, 0.69, 0.83];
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
  if (reading.ruleScene) return selected ? [selected] : [];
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

const smooth = (value: number) => { const t = Math.max(0, Math.min(1, value)); return t * t * (3 - 2 * t); };

/** Camera pose and velocity of the last rendered frame, so a cut can carry the camera's momentum. */
let cameraMotion: { cam: FilmCam; at: number; velocity: Vector3 } | null = null;
const trackCameraMotion = () => {
  const cam = C.cam;
  if (!cam) { cameraMotion = null; return; }
  const now = performance.now();
  const previous = cameraMotion;
  if (previous?.cam === cam) return;
  const seconds = previous ? (now - previous.at) / 1000 : 0;
  const velocity = previous && seconds > 1e-3 && seconds < 0.25
    ? cam.pos.clone().sub(previous.cam.pos).divideScalar(seconds) : new Vector3();
  cameraMotion = { cam: cloneCam(cam), at: now, velocity: previous ? previous.velocity.lerp(velocity, 0.5) : velocity };
};
const cameraVelocity = () => cameraMotion?.velocity.clone();

const lordshipTransitionAt = (duration: number) => duration < LORDSHIP_MINIMUM_SECONDS
  ? duration * (LORDSHIP_HOUSE_PHASE_SECONDS / LORDSHIP_MINIMUM_SECONDS)
  : Math.max(LORDSHIP_HOUSE_PHASE_SECONDS, duration * 0.32);

const resetCameraDirections = () => {
  readingCameraChoices.clear();
  lastVariantByScene.clear();
  cameraSeed = Math.floor(Math.random() * 0x100000000);
};

const assignCameraVariant = (reading: FilmReading, chart: FilmChartPayload, replay = false) => {
  const scene = reading.ruleScene!;
  const previous = readingCameraChoices.get(reading.id);
  if (!replay && previous) return previous;
  const identity = `${chart.film?.id}:${reading.id}:${reading.target.id}`;
  const seed = replay ? Math.floor(Math.random() * 0x100000000)
    : [...identity].reduce((value, char) => (Math.imul(value, 31) + char.charCodeAt(0)) >>> 0, cameraSeed);
  const variant = pickCameraVariant(seed, replay ? previous?.variant : lastVariantByScene.get(scene));
  const choice = { variant, start: C.cam ? cloneCam(C.cam) : undefined, startVelocity: C.cam ? cameraVelocity() : undefined };
  readingCameraChoices.set(reading.id, choice);
  lastVariantByScene.set(scene, variant);
  return choice;
};

const directionForReading = (reading: FilmReading, chart: FilmChartPayload, duration: number): ReadingDirection | undefined => {
  if (!reading.ruleScene || C.reduced) return;
  const choice = assignCameraVariant(reading, chart);
  const leadSeconds = reading.leadTarget ? lordshipTransitionAt(duration) : 0;
  const spoken = C.speechDuration || filmReadingSeconds(reading.plainText ?? reading.text, reading.locale ?? "en", undefined, C.readingRate) - 1.25;
  return { ...cameraPacingForScene(reading.ruleScene, choice.variant, Math.max(0, spoken - leadSeconds)), ...choice, scene: reading.ruleScene, leadSeconds };
};

const cameraTrackForReading = (
  reading: FilmReading, chart: FilmChartPayload, duration: number, ordinal: number, direction: ReadingDirection | undefined, start?: FilmCam,
  startVelocity?: Vector3,
): PlaybackCameraTrack | null => {
  const overview = reading.target.kind === "overview";
  if (overview && !direction) return null;
  const body = bodyForTarget(reading.target, chart);
  const point = overview ? new Vector3() : direction?.scene === "PLANET_ASPECT" && body
    ? bodyPos(body, chart) : focusPointForTarget(reading.target, chart);
  if (!point) return null;
  const aspects = relatedAspectsFor(reading, chart, body);
  const aspectPoints = aspects.flatMap((aspect) => direction
    ? aspectCurve(aspect, chart)?.getSpacedPoints(10) ?? []
    : aspectPointsFor(aspect, chart) ?? []);
  const twin = reading.ruleScene ? undefined : twinTargetsFor(body, chart);
  const twinWindow = twin ? [0.21, 0.315, 0.405] as const : undefined;
  const macroWindow = twin ? [0.435, 0.645] as const : [0.24, 0.57] as const;
  const aspectStart = Math.max(twin ? 0.72 : 0.62, duration > 0 ? (duration - 3.2) / duration : 0.62);
  const seed = [...`${reading.target.kind}:${reading.target.id}`].reduce((value, char) => (value * 31 + char.charCodeAt(0)) >>> 0, ordinal + 97);
  const leadTarget = reading.leadTarget;
  const leadPoint = leadTarget ? focusPointForTarget(leadTarget, chart) : null;
  const lead = leadPoint && direction ? { point: leadPoint, move: direction.move } : undefined;
  const mansionLongitude = direction?.scene === "ASC" ? ascendantLongitude(chart)
    : direction?.scene === "PLANET_NAKSHATRA" && body ? bodyLongitude(body) : null;
  const nextId = playbackIds[ordinal + 1];
  const nextReading = nextId ? readingForChart(chart, nextId) : null;
  const nextPoint = nextReading ? focusPointForTarget(nextReading.leadTarget ?? nextReading.target, chart) : null;
  const exitStart = direction && !overview && !lead && reading.target.kind !== "aspect" && duration >= 13
    && nextPoint && differentReadingSectors(point, nextPoint) ? 1 - 3 / duration : undefined;
  return {
    point, lead, direction,
    radius: reading.target.kind === "house" ? HOUSE_FOCUS_RADIUS : body ? BODY_RADII[body.planet] ?? 0.72 : 0.72,
    nakshatra: mansionLongitude === null ? undefined : nakshatraRelicPosition(mansionLongitude),
    move: direction?.move ?? (reading.target.focusNakshatra ? "rise" : cameraMoveForTarget(reading.target, ordinal)),
    durationSeconds: duration,
    portrait: PORTRAIT,
    start: direction ? direction.start : start,
    approach: singleNarrationPlan && !direction && reading.target.kind === "body" && orbit.move && !orbit.move.exterior && orbit.targetGoal.equals(point)
      ? start : undefined,
    startVelocity: direction ? direction.startVelocity : startVelocity,
    macroWindow, exitStart,
    shortExterior: !direction && !twin && !aspectPoints.length && reading.target.kind !== "nakshatra",
    ...(aspectPoints.length ? { aspectPoints, aspectWindow: [aspectStart, 0.94] as const } : {}),
    ...(twin ? { twinPoints: twin.points, twinRadius: twin.radius, twinWindow } : {}),
    seed,
    retrograde: isRetrogradeBody(body),
    ordinal,
  };
};

const directedCamera = (track: PlaybackCameraTrack, direction: ReadingDirection, progress: number) => {
  const elapsed = progress * track.durationSeconds;
  const { leadSeconds } = direction;
  const lead = track.lead;
  let start = track.start;
  if (lead) {
    const leadPose = (seconds: number) => cameraRestForTarget(lead.point, HOUSE_FOCUS_RADIUS, lead.move, seconds / leadSeconds, track.portrait);
    const destination = leadPose(0);
    const entryTime = start
      ? Math.min(cameraReadingFlightSeconds(start, destination, LORDSHIP_HOUSE_ENTRY_SECONDS), leadSeconds * 0.6) : 0;
    const remaining = leadSeconds - entryTime;
    const exitSeconds = remaining >= 3 && differentReadingSectors(lead.point, track.point) ? Math.min(2.8, remaining * 0.65) : 0;
    const exitAt = leadSeconds - exitSeconds;
    const leadCam = exitSeconds > 0 && elapsed >= exitAt
      ? cameraReadingDeparture(leadPose(exitAt), (elapsed - exitAt) / exitSeconds)
      : leadPose(elapsed);
    if (elapsed < leadSeconds) {
      return start && elapsed < entryTime
        ? cameraReadingFlight(start, leadCam, elapsed / entryTime, track.startVelocity, entryTime, destination) : leadCam;
    }
    start = leadCam;
  }
  // After a lord's house beat the camera is already moving on its own rest path; no momentum to carry.
  const startVelocity = lead ? undefined : track.startVelocity;
  const seconds = elapsed - leadSeconds;
  const durationSeconds = track.durationSeconds - leadSeconds;
  let camera = directedPose(track, direction, seconds, durationSeconds);
  if (!start) return camera;
  let destination = directedPose(track, direction, 0, durationSeconds);
  if (durationSeconds < 8 && (direction.scene === "PLANET_HOUSE_SIGN" || direction.scene === "HOUSE_LORD")
    && needsExteriorReadingFlight(start, destination)) {
    camera = destination = cameraExteriorForReading(destination);
  }
  if (seconds >= Math.max(CAMERA_ENTRY_SECONDS, durationSeconds * EXTERIOR_ENTRY_SHARE)) return camera;
  const share = needsExteriorReadingFlight(start, destination) ? EXTERIOR_ENTRY_SHARE : 0.35;
  const flight = Math.min(cameraReadingFlightSeconds(start, destination), Math.max(CAMERA_ENTRY_SECONDS, durationSeconds * share));
  return seconds < flight ? cameraReadingFlight(start, camera, seconds / flight, startVelocity, flight, destination) : camera;
};

const directedPose = (track: PlaybackCameraTrack, direction: ReadingDirection, seconds: number, durationSeconds: number) => {
  const { variant, detailAt, pullBackAt, aspectAt } = direction;
  const k = seconds / durationSeconds;
  const detail = detailAt === undefined ? 0 : smooth((seconds - detailAt) / 1.25)
    * (pullBackAt === undefined ? 1 : 1 - smooth((seconds - pullBackAt) / 2.2));
  const reveal = pullBackAt === undefined ? 0 : smooth((seconds - pullBackAt) / 2.2);
  let camera: FilmCam;
  if (aspectAt !== undefined && track.aspectPoints?.length) {
    const link = cameraAspectForFilm(track.aspectPoints, k, track.portrait, variant);
    link.pos.addScaledVector(link.pos.clone().sub(link.look), reveal * 0.24);
    const source = cameraRestForTarget(track.point, track.radius, direction.move, k, track.portrait);
    camera = mixCam(source, link, aspectAt === 0 ? 1 : smooth((seconds - aspectAt + 1.35) / 1.35));
  } else if (direction.scene === "SKY") {
    camera = cameraSkyForFilm(k, track.portrait, variant, detail);
  } else if (track.nakshatra) {
    camera = cameraNakshatraForFilm(track.point, track.nakshatra, track.radius, k, variant, detail, reveal);
  } else {
    const rest = cameraRestForTarget(track.point, track.radius, direction.move, k, track.portrait);
    if (reveal > 0) rest.pos.addScaledVector(rest.pos.clone().sub(rest.look), reveal * 0.55);
    camera = rest;
    if (detailAt !== undefined && detail > 0) {
      const detailProgress = (seconds - detailAt) / (durationSeconds - detailAt);
      const macro = cameraMacroForTarget(track.point, track.radius, detailProgress,
        track.seed, track.portrait, track.retrograde, [-20, 15, -2][variant]);
      const offset = macro.pos.clone().sub(track.point);
      offset.y += track.radius * [0, 1.8, 0.65][variant];
      offset.setLength(Math.max(offset.length(), track.radius * [4.6, 5.8, 5.2][variant]));
      macro.pos.copy(track.point).add(offset);
      camera = mixCam(rest, macro, detail);
    }
  }
  return camera;
};

const cameraForTrackProgress = (track: PlaybackCameraTrack, progress: number) => {
  if (track.direction) return directedCamera(track, track.direction, progress);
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
  return mixCam(camera, twinCamera, amount);
};

const cameraAtProgress = (progress: number) => {
  const track = playbackCameraTrack;
  if (!track) return null;
  if (track.exitStart !== undefined && progress >= track.exitStart) {
    const from = cameraForTrackProgress(track, track.exitStart);
    return cameraReadingDeparture(from, (progress - track.exitStart) / (1 - track.exitStart));
  }
  return cameraForTrackProgress(track, progress);
};

const sceneBeatsFor = (reading: FilmReading, chart: FilmChartPayload, duration: number, direction?: ReadingDirection): SceneCue[] => {
  const body = bodyForTarget(reading.target, chart);
  const aspects = relatedAspectsFor(reading, chart, body);
  if (reading.target.kind === "overview") return [{ at: 0, beat: "wide" }];
  if (reading.ruleScene === "PLANET_ASPECT") {
    const at = direction?.aspectAt ?? 0;
    const link = { at, beat: "aspect" as const, aspectId: reading.target.id };
    return at > 0 ? [{ at: 0, beat: "entry" }, link] : [link];
  }
  if (reading.ruleScene) {
    const lead = direction?.leadSeconds ?? 0;
    const beats: SceneCue[] = [{ at: 0, beat: "entry", target: lead > 0 ? reading.leadTarget : reading.target }];
    if (lead > 0) beats.push({ at: lead, beat: "entry", target: reading.target });
    if (direction?.detailAt !== undefined) beats.push({ at: lead + direction.detailAt, beat: "macro", target: reading.target });
    return beats;
  }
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

const minimumReadingDuration = (reading: FilmReading) => reading.leadTarget && !C.reduced ? LORDSHIP_MINIMUM_SECONDS : 0;

const durationFor = (reading: FilmReading) => {
  const activePlan = activeNarrationPlan();
  const narration = narrationTimelineEnabled ? activePlan?.segments.find((segment) => segment.id === reading.id) : undefined;
  if (narration) return narration.duration;
  if (reading.plainText !== undefined) {
    return Math.max(minimumReadingDuration(reading), filmReadingSeconds(reading.plainText, reading.locale ?? "en", undefined, C.readingRate));
  }
  const words = reading.text.trim().split(/\s+/).length;
  return 2.95 + words * 0.14 + 1.25;
};

const applySceneBeat = (seconds: number) => {
  if (playbackSceneBeats[playbackSceneBeatIndex]?.at > seconds) playbackSceneBeatIndex = -1;
  while (playbackSceneBeatIndex + 1 < playbackSceneBeats.length && seconds >= playbackSceneBeats[playbackSceneBeatIndex + 1].at) {
    const beat = playbackSceneBeats[++playbackSceneBeatIndex];
    if (beat.target) C.activeTarget = beat.target;
    C.sceneBeat = beat.beat;
    C.sceneBeatAt = beat.at;
    C.sceneAspectId = beat.aspectId ?? null;
    C.sceneAspectIds = beat.aspectIds ?? (C.sceneAspectId ? [C.sceneAspectId] : []);
  }
};

const applyChartReadingShot = ({ reading, beat }: ChartReadingShot) => {
  pendingManualTarget = null;
  C.readingId = reading.id;
  C.activeTarget = reading.target;
  C.sceneBeat = beat;
  C.sceneBeatAt = C.sceneT;
  C.sceneAspectId = beat === "aspect" ? reading.target.id : null;
  C.sceneAspectIds = C.sceneAspectId ? [C.sceneAspectId] : [];
};

const stepChartReadingCamera = (dt: number) => {
  const track = chartReadingCamera;
  if (!track) return;
  const shot = track.shots[track.index];
  const destination = track.destination ??= shot.camera(0);
  const exterior = needsExteriorReadingFlight(track.from, destination);
  const flight = track.flight ??= exterior
    ? cameraReadingFlightSeconds(track.from, destination)
    : Math.min(cameraReadingFlightSeconds(track.from, destination, track.index === 0 ? 1.25 : 1.05), shot.duration * 0.6);
  const duration = exterior ? Math.max(shot.duration, flight + shot.duration * 0.4) : shot.duration;
  track.elapsed = Math.min(duration, track.elapsed + dt);
  const pose = shot.camera(track.elapsed / duration);
  const transition = track.elapsed / flight;
  C.cam = transition < 1 ? cameraReadingFlight(track.from, pose, transition, track.velocity, flight, destination) : pose;
  if (track.elapsed < duration) return;

  const next = track.shots[track.index + 1];
  if (next) {
    track.velocity = cameraVelocity();
    track.index++;
    track.elapsed = 0;
    track.flight = undefined;
    track.destination = undefined;
    track.from = C.cam;
    applyChartReadingShot(next);
  } else {
    orbit.adopt(C.cam, true);
    orbit.auto = false;
    chartReadingCamera = null;
  }
};

const applyReading = (readingId: string, chart: FilmChartPayload, soundOffset: number | null = 0) => {
  const reading = readingForChart(chart, readingId);
  if (!reading) return false;

  const previousTarget = C.activeTarget;
  pendingManualTarget = null;
  playbackOpening = false;
  manualCameraControlActive = false;
  audio.ensure();
  C.drawer = false;
  C.hover = null;
  C.mode = "read";
  C.readingId = reading.id;
  C.readingSentence = undefined;
  C.ruleScene = Boolean(reading.ruleScene);
  C.narrationMode = narrationTimelineEnabled;
  const activePlan = activeNarrationPlan();
  C.speechDuration = narrationTimelineEnabled ? activePlan?.segments.find((segment) => segment.id === reading.id)?.speechDuration ?? 0 : 0;
  C.activeTarget = reading.target;
  C.sceneT = 0;
  C.readingElapsed = 0;
  const duration = durationFor(reading);
  if (!narrationTimelineEnabled && playingOverview && chart.film?.localOverview) C.speechDuration = duration;
  const direction = C.playing ? directionForReading(reading, chart, duration) : undefined;
  playbackSceneBeats = C.playing
    ? sceneBeatsFor(reading, chart, duration, direction)
    : [{ at: 0, beat: "manual", ...(reading.target.kind === "aspect" ? { aspectId: reading.target.id } : {}) }];
  playbackSceneBeatIndex = -1;
  applySceneBeat(0);
  C.closingFinished = false;

  const point = focusPointForTarget(reading.target, chart);
  playbackCameraTrack = C.playing && !C.reduced
    ? cameraTrackForReading(reading, chart, duration, Math.max(0, playbackIndex), direction,
      C.cam ? cloneCam(C.cam) : undefined, C.cam ? cameraVelocity() : undefined) : null;
  if (playbackCameraTrack) C.cam = cameraAtProgress(0);
  else {
    const shot = shotFor(reading.target);
    if (C.cam) orbit.adopt(C.cam);
    orbit.focus(point, shot.distance, shot.yaw, shot.pitch, shot.roll, !C.playing && !C.reduced ? C.cam ?? undefined : undefined);
    C.cam = orbit.step(0, C.reduced);
    if (orbit.move?.exterior && previousTarget && previousTarget.kind !== "aspect" && reading.target.kind !== "aspect") {
      // Keep the departing house highlighted until the camera pulls back to the whole chart.
      const houseNumber = previousTarget.houseNumber ?? bodyForTarget(previousTarget, chart)?.houseNumber;
      C.activeTarget = houseNumber ? { ...previousTarget, houseNumber, emphasizeHouse: true } : previousTarget;
      pendingManualTarget = reading.target;
    }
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
  if (soundOffset !== null) audio.schedule(playbackEvents, soundOffset);
  if (C.playing) playbackRemaining = duration;
  bump();
  return true;
};

export const start = (id: string, chart: FilmChartPayload, withCameraSequence = false, restoring = false) => {
  if (isFilmPlaying()) return;
  const reading = readingForChart(chart, id);
  if (!reading) return;
  manualCameraControlActive = false;
  if (narrationTimelineEnabled || singleNarrationPending) postNative({ type: "narration.stop" });
  singleNarrationPlan = null;
  singleNarrationPending = false;
  overviewNarrationPlan = null;
  playingOverview = false;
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
  playbackSceneBeats = [];
  playbackSceneBeatIndex = -1;
  playbackCameraTrack = null;
  chartReadingCamera = null;
  audio.stop();
  const shots = !restoring && (withCameraSequence && !C.reduced || reading.target.kind === "nakshatra")
    ? chartReadingShots(reading, chart) : [];
  const first = shots[0];
  applyReading(first?.reading.id ?? id, chart, restoring ? null : 0);
  if (!restoring && chart.film && narrationPlan && !withCameraSequence) {
    postNative({ type: "narration.prepareReading", filmId: chart.film.id, readingId: id });
  }
  if (!first || !C.cam) return;
  if (C.reduced) {
    const close = shots[shots.length - 1];
    C.cam = close.camera(1);
    applyChartReadingShot(close);
    orbit.adopt(C.cam, true);
    orbit.auto = false;
  } else {
    chartReadingCamera = { shots, index: 0, elapsed: 0, from: C.cam, velocity: cameraVelocity() };
    applyChartReadingShot(first);
  }
  bump();
};

const playScriptIndex = (index: number, chart: FilmChartPayload) => {
  const id = playbackIds[index];
  if (!id) {
    if (playingOverview || C.reduced) {
      finishPlayback();
      return;
    }
    playbackOpening = false;
    playbackClosing = true;
    playbackIndex = playbackIds.length;
    playbackRemaining = CLOSING_DURATION;
    playbackSceneBeats = [];
    playbackSceneBeatIndex = -1;
    playbackCameraTrack = null;
    C.sceneT = C.readingElapsed = 0;
    C.sceneBeat = "closing";
    C.sceneAspectId = null;
    C.sceneAspectIds = [];
    C.playing = true;
    C.playbackPaused = false;
    playbackEvents = sfxEventsForScene({ kind: "overview", beat: "closing", ordinal: playbackIndex });
    audio.schedule(playbackEvents, 0);
    bump();
    return;
  }
  playbackIndex = index;
  applyReading(id, chart);
};

const playFilmNarration = (filmId: string, plan: NarrationPlan, seconds: number) => {
  const segments = playingOverview ? plan.segments.filter(({ id }) => playbackIds.includes(id)) : [];
  const first = segments[0];
  const last = segments.at(-1);
  if (first && last) {
    overviewNarrationPlan = {
      filmId,
      openingDuration: 0,
      closingDuration: 0,
      totalDuration: last.start + last.duration - first.start,
      segments: segments.map((segment) => ({ ...segment, start: segment.start - first.start })),
    };
  }
  playbackOpening = false;
  audio.ensure();
  narrationTimelineEnabled = true;
  setNarrationClock(seconds, true, C.readingRate);
  postNative({
    type: "narration.playFilm", filmId, seconds,
    ...(first && last ? { clipStart: first.start, clipEnd: last.start + last.duration } : {}),
  });
};

/** Starts a short chart-specific film using the supplied reading data. */
export const startAutoplay = (chart: FilmChartPayload, startSeconds = 0, overview = chart.film?.localOverview ?? false) => {
  const film = chart.film;
  if (!film || !C.appActive || isFilmPlaying()) return;
  const readings = overview ? filmOverviewReadings(film) : film.readings;
  if (!readings.length || (playbackChart === chart && C.playing && playingOverview === overview)) return;
  if (overview && narrationPlan?.streaming &&
    !readings.every(({ id }) => narrationPlan?.segments.some((segment) => segment.id === id))) return;
  if (!filmReturnPoint || filmReturnPoint.filmId !== film.id) resetCameraDirections();
  filmReturnPoint = null;
  manualCameraControlActive = false;
  pendingManualTarget = null;
  playingOverview = overview;
  overviewNarrationPlan = null;
  singleNarrationPlan = null;
  singleNarrationPending = false;
  chartReadingCamera = null;
  C.drawer = false;
  playbackChart = chart;
  playbackIds = readings.map(({ id }) => id);
  playbackIndex = -1;
  playbackRemaining = 0;
  playbackOpening = false;
  playbackClosing = false;
  playbackSceneBeats = [];
  playbackSceneBeatIndex = -1;
  playbackCameraTrack = null;
  C.playing = true;
  C.playbackPaused = false;
  C.closingFinished = false;
  C.sceneAspectId = null;
  C.sceneAspectIds = [];
  narrationTimelineEnabled = false;
  narrationIsPlaying = false;
  audio.stop();
  if (C.reduced || overview || startSeconds >= (narrationPlan?.openingDuration ?? OPENING_DURATION)) {
    if (narrationPlan) playFilmNarration(film.id, narrationPlan, startSeconds);
    else playScriptIndex(0, chart);
    return;
  }

  playbackOpening = true;
  C.mode = "explore";
  C.narrationMode = false;
  C.readingId = null;
  C.activeTarget = null;
  C.wall = C.sceneT = C.readingElapsed = startSeconds;
  C.sceneBeat = "opening";
  playbackEvents = sfxEventsForOpening(filmChapterTitles(film).length);
  pendingOpening = ++openingRequest;
  if (window.AstaraFilmChannel) {
    postNative({ type: "narration.playOpening", openingRequest: pendingOpening });
  } else {
    beginOpening(pendingOpening);
  }
  publishPlaybackCheckpoint(true);
  bump();
};

/** Flutter releases the voice runtime before the cinematic clock advances. */
export const beginOpening = (request: number) => {
  if (!playbackOpening || request !== pendingOpening) return;
  pendingOpening = null;
  openingStartedAt = performance.now() - C.readingElapsed * 1000;
  if (C.appActive) audio.schedule(playbackEvents, C.readingElapsed);
  bump();
};

export const restoreFilmPlayback = (chart: FilmChartPayload, filmId: string, seconds: number, playing: boolean) => {
  if (chart.film?.id !== filmId || narrationPlan?.filmId !== filmId || !Number.isFinite(seconds)) return;
  const plan = narrationPlan;
  const position = Math.min(Math.max(0, seconds), Math.max(0, plan.totalDuration - 0.1));
  if (playing && C.appActive) {
    startAutoplay(chart, position);
  } else {
    const opening = position < plan.openingDuration;
    filmReturnPoint = {
      filmId, clock: position, elapsed: position, index: -1, opening, narration: !opening,
    };
    bump();
  }
};

export const startNarrationReading = (readingId: string, chart: FilmChartPayload) => {
  const reading = readingForChart(chart, readingId);
  if (!reading || !narrationPlan || singleNarrationPending) return;
  manualCameraControlActive = false;

  if (!chart.film || !C.appActive) return;
  pendingManualTarget = null;
  chartReadingCamera = null;
  playingOverview = false;
  overviewNarrationPlan = null;
  singleNarrationPending = true;
  singleNarrationPlan = null;
  narrationTimelineEnabled = false;
  playbackChart = chart;
  playbackIds = [reading.id];
  playbackIndex = -1;
  playbackOpening = false;
  playbackClosing = false;
  playbackSceneBeats = [];
  playbackSceneBeatIndex = -1;
  playbackCameraTrack = null;
  C.drawer = false;
  C.playing = false;
  C.playbackPaused = false;
  C.closingFinished = false;
  // Keep the current flight and scene clock running while native audio loads.
  C.narrationMode = false;
  C.mode = "read";
  C.readingId = reading.id;
  C.activeTarget = reading.target;
  postNative({
    type: "narration.playReading",
    readingId,
    filmId: chart.film.id,
  });
  bump();
};

export const installSingleNarrationPlan = (
  plan: { streaming?: boolean; filmId: string; readingId: string; openingDuration: number; closingDuration: number; speechDuration: number; duration: number },
  chart: FilmChartPayload,
) => {
  if (!singleNarrationPending || chart.film?.id !== plan.filmId || playbackIds[0] !== plan.readingId) return;
  singleNarrationPending = false;
  singleNarrationPlan = {
    streaming: plan.streaming,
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
  setNarrationClock(0, true, C.readingRate);
};

export const togglePlayback = (chart: FilmChartPayload) => {
  if (!C.appActive || playbackOpening) return;
  if (C.mode === "read" && C.readingId && !playbackChart && !narrationPlan) {
    const reading = readingForChart(chart, C.readingId);
    if (reading) replayReading(reading, chart);
    return;
  }
  if (!chart.film) return;
  if (filmReturnPoint?.filmId === chart.film?.id && filmReturnPoint && C.mode === "explore" && !playbackChart) {
    const saved = filmReturnPoint;
    if (narrationPlan) {
      const reading = chart.film?.readings[saved.index];
      const segment = narrationPlan.segments.find((entry) => entry.id === reading?.id);
      const position = saved.narration ? saved.clock : saved.opening ? saved.elapsed
        : segment ? segment.start + Math.min(saved.elapsed, segment.speechDuration)
          : narrationPlan.totalDuration - narrationPlan.closingDuration;
      startAutoplay(chart, position);
    }
    else {
      startAutoplay(chart, saved.opening ? saved.elapsed : 0);
      if (!saved.opening) {
        playScriptIndex(saved.index, chart);
        C.sceneT = saved.elapsed;
        C.readingElapsed = saved.elapsed;
        playbackRemaining = Math.max(0, playbackRemaining - saved.elapsed);
      }
    }
    return;
  }
  if (narrationPlan && (narrationTimelineEnabled || !C.playing && !C.playbackPaused || singleNarrationPending)) {
    if (singleNarrationPending) return;
    if (C.playing) postNative({ type: "narration.pause" });
    else if (narrationTimelineEnabled && singleNarrationPlan && narrationPosition >= singleNarrationPlan.totalDuration) {
      startNarrationReading(singleNarrationPlan.segments[0].id, chart);
    } else if (narrationTimelineEnabled && narrationPosition >= (activeNarrationPlan()?.totalDuration ?? 0)) {
      startAutoplay(chart, 0, playingOverview);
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
  if (playbackChart === chart && (playbackClosing || playbackIndex >= 0 && playbackIndex < playbackIds.length)) {
    if (playingOverview && playbackRemaining <= 0) {
      startAutoplay(chart, 0, true);
      return;
    }
    audio.setActive(C.appActive);
    audio.ensure();
    C.playing = true;
    C.playbackPaused = false;
    audio.schedule(playbackEvents, C.readingElapsed);
    bump();
    return;
  }
  startAutoplay(chart);
};

/** Keep the screenplay clock in step with the WebView's visible lifecycle. */
export const setFilmActive = (active: boolean) => {
  const returnedToFilm = active && !C.appActive;
  C.appActive = active;
  notifyRenderState();
  audio.setActive(active);
  postNative({ type: "narration.active", active });
  if (playbackOpening) {
    if (returnedToFilm && pendingOpening === null) {
      openingStartedAt = performance.now() - C.readingElapsed * 1000;
      audio.schedule(playbackEvents, C.readingElapsed);
    }
    publishPlaybackCheckpoint(true);
    bump();
    return;
  }
  if (!active && C.playing) {
    C.playing = false;
    C.playbackPaused = true;
    narrationIsPlaying = false;
    audio.stop();
    bump();
  } else if (active && C.playing && !C.playbackPaused) {
    audio.ensure();
    audio.schedule(playbackEvents, C.readingElapsed);
  }
  publishPlaybackCheckpoint(true);
};

export const selectTarget = (kind: ChartHit["kind"], id: string, chart: FilmChartPayload) => {
  const reading = readingsForChart(chart).find((candidate) => candidate.target.kind === kind && candidate.target.id === id);
  if (reading) start(reading.id, chart, true);
};

export const resetForChart = () => {
  if (narrationPlan) postNative({ type: "narration.stop" });
  narrationPlan = null;
  filmReturnPoint = null;
  singleNarrationPlan = null;
  singleNarrationPending = false;
  overviewNarrationPlan = null;
  playingOverview = false;
  narrationTimelineEnabled = false;
  narrationPosition = 0;
  narrationIsPlaying = false;
  audio.stop();
  shotNumber = 0;
  resetCameraDirections();
  playbackIds = [];
  playbackIndex = -1;
  playbackRemaining = 0;
  playbackChart = null;
  playbackOpening = false;
  pendingOpening = null;
  playbackClosing = false;
  playbackSceneBeats = [];
  playbackSceneBeatIndex = -1;
  playbackCameraTrack = null;
  chartReadingCamera = null;
  manualCameraControlActive = false;
  pendingManualTarget = null;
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
  C.ruleScene = false;
  C.drawer = false;
  C.wall = 0;
  C.sceneT = 0;
  C.sceneBeat = "wide";
  C.sceneBeatAt = 0;
  C.sceneAspectId = null;
  C.sceneAspectIds = [];
  C.closingFinished = false;
  C.cam = orbit.step(0, C.reduced);
  publishPlaybackCheckpoint(true);
  bump();
};

const returnToSky = (rememberPosition = true) => {
  if (!rememberPosition) filmReturnPoint = null;
  else if (!playingOverview && playbackChart?.film && !C.closingFinished && (C.playing || C.playbackPaused)
    && (playbackOpening || playbackClosing || C.readingId && playbackChart.film.readings.some((item) => item.id === C.readingId))) {
    filmReturnPoint = {
      filmId: playbackChart.film.id, clock: narrationPosition, elapsed: C.readingElapsed,
      index: playbackIndex, opening: playbackOpening, narration: narrationTimelineEnabled,
    };
  }
  if (narrationTimelineEnabled || singleNarrationPending) postNative({ type: "narration.stop" });
  singleNarrationPending = false;
  overviewNarrationPlan = null;
  playingOverview = false;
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
  pendingOpening = null;
  playbackSceneBeats = [];
  playbackSceneBeatIndex = -1;
  playbackCameraTrack = null;
  chartReadingCamera = null;
  manualCameraControlActive = false;
  pendingManualTarget = null;
  playbackEvents = [];
  C.mode = "explore";
  C.hover = null;
  C.activeTarget = null;
  C.readingId = null;
  C.ruleScene = false;
  C.sceneBeat = "wide";
  C.sceneBeatAt = 0;
  C.sceneAspectId = null;
  C.sceneAspectIds = [];
  C.closingFinished = false;
  if (C.cam) orbit.adopt(C.cam);
  orbit.focus(null);
  publishPlaybackCheckpoint(true);
  bump();
};

const finishPlayback = () => {
  const readingId = singleNarrationPlan?.segments[0]?.id;
  if (readingId && playbackChart) start(readingId, playbackChart, false, true);
  else returnToSky(false);
};

export const backToSky = () => {
  if (!isFilmPlaying()) returnToSky();
};

export const leaveFilmPlayback = () => {
  if (playbackOpening) postNative({ type: "narration.stop" });
  returnToSky();
};

export const skipClosing = () => {
  if (C.sceneBeat === "closing") returnToSky();
};

const jumpWithinFilm = (chart: FilmChartPayload, direction: -1 | 1) => {
  if (isFilmPlaying()) return true;
  const readings = playingOverview ? filmOverviewReadings(chart.film) : chart.film?.readings ?? [];
  const current = readings.findIndex((entry) => entry.id === C.readingId);
  if (current < 0 || !chart.film) return false;
  const index = current + direction;
  const next = readings[index];
  if (index < 0 || !next && direction < 0) return true;
  if (playingOverview && !next) return true;
  const plan = activeNarrationPlan();
  if (narrationTimelineEnabled && plan && !singleNarrationPlan) {
    const time = next
      ? plan.segments.find((entry) => entry.id === next.id)?.start
      : plan.totalDuration - plan.closingDuration;
    if (time === undefined) return true;
    const playing = C.playing;
    setNarrationClock(time, playing, C.readingRate);
    postNative({ type: playing ? "narration.play" : "narration.seek", seconds: time });
  } else if (playbackChart === chart) {
    const playing = C.playing;
    C.playing = true;
    playScriptIndex(index, chart);
    if (!playing) {
      C.playing = false;
      C.playbackPaused = true;
      audio.stop();
    }
  } else if (next) start(next.id, chart);
  return true;
};

export const replayReading = (reading: FilmReading, chart: FilmChartPayload) => {
  if (isFilmPlaying()) return;
  if (!reading.ruleScene || playbackChart !== chart || playbackIds[playbackIndex] !== reading.id) {
    if (narrationPlan) startNarrationReading(reading.id, chart);
    else start(reading.id, chart, !reading.ruleScene);
    return;
  }
  if (!C.reduced) assignCameraVariant(reading, chart, true);
  const plan = activeNarrationPlan();
  if (narrationTimelineEnabled && plan) {
    const segment = plan.segments[playbackIndex];
    playbackIndex = -1;
    setNarrationClock(segment.start, true, C.readingRate);
    postNative({ type: "narration.play", seconds: segment.start });
    return;
  }
  C.playing = true;
  C.playbackPaused = false;
  playScriptIndex(playbackIndex, chart);
};

export const goNext = (chart: FilmChartPayload) => {
  if (jumpWithinFilm(chart, 1)) return;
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
  playbackSceneBeats = [];
  playbackSceneBeatIndex = -1;
  playbackCameraTrack = null;
  const next = C.readingId && nextReadingId(chart, C.readingId);
  if (next) start(next, chart);
};

export const goPrev = (chart: FilmChartPayload) => {
  if (jumpWithinFilm(chart, -1)) return;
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
  playbackSceneBeats = [];
  playbackSceneBeatIndex = -1;
  playbackCameraTrack = null;
  const previous = C.readingId && previousReadingId(chart, C.readingId);
  if (previous) start(previous, chart);
};

export const readingTarget = (chart: FilmChartPayload, id: string): FilmSceneTarget | null => readingForChart(chart, id)?.target ?? null;

const narrationReading = (reading: FilmReading) => ({
  id: reading.id,
  text: reading.plainText ?? reading.text,
  locale: reading.locale ?? "en",
  minimumDuration: minimumReadingDuration(reading) || undefined,
});

export const narrationConfigForChart = (chart: FilmChartPayload) => ({
  chartKey: chart.film?.id,
  filmId: chart.film?.id,
  openingDuration: C.reduced || chart.film?.localOverview ? 0 : OPENING_DURATION,
  closingDuration: C.reduced || chart.film?.localOverview ? 0 : CLOSING_DURATION,
  readings: chart.film?.readings.map(narrationReading) ?? [],
  readingDetails: [...readingsForChart(chart), ...chart.film?.readings ?? []].map((reading) => {
    const detail = narrationReading(reading);
    const text = reading.plainText ?? spokenFilmText(reading.text);
    return { ...detail, sentences: filmSentences(text, detail.locale) };
  }),
});

export const installNarrationPlan = (plan: NarrationPlan, chart: FilmChartPayload) => {
  if (!chart.film || !matchesFilmNarration(plan, chart.film.id, chart.film.readings.map(({ id }) => id))) return false;
  if (narrationPlan?.streaming) {
    if (!extendsFilmNarration(narrationPlan, plan)) return false;
    narrationPlan = plan;
    bump();
    return true;
  }
  narrationPlan = plan;
  singleNarrationPlan = null;
  singleNarrationPending = false;
  C.narrationReady = true;
  C.narrationError = null;
  bump();
  return true;
};

export const cycleReadingRate = (chart: FilmChartPayload) => {
  const options = [0.85, 1, 1.2];
  const reading = C.readingId ? readingForChart(chart, C.readingId) : null;
  const previousDuration = reading ? durationFor(reading) : 0;
  C.readingRate = options[(options.indexOf(C.readingRate) + 1) % options.length];
  postNative({ type: "narration.rate", rate: C.readingRate });
  if (reading && playbackChart === chart && !narrationTimelineEnabled && previousDuration > 0) {
    const duration = durationFor(reading);
    let elapsed = C.readingElapsed / previousDuration * duration;
    if (minimumReadingDuration(reading)) {
      const before = lordshipTransitionAt(previousDuration);
      const after = lordshipTransitionAt(duration);
      elapsed = C.readingElapsed < before
        ? C.readingElapsed / before * after
        : after + (C.readingElapsed - before) / (previousDuration - before) * (duration - after);
    }
    C.sceneT = C.readingElapsed = elapsed;
    playbackRemaining = Math.max(0, duration - C.readingElapsed);
    const direction = directionForReading(reading, chart, duration);
    playbackSceneBeats = sceneBeatsFor(reading, chart, duration, direction);
    playbackSceneBeatIndex = -1;
    applySceneBeat(elapsed);
    if (playbackCameraTrack) {
      playbackCameraTrack.durationSeconds = duration;
      playbackCameraTrack.direction = direction;
      C.cam = cameraAtProgress(elapsed / duration);
    }
    playbackEvents = eventsForBeats(reading, chart, playbackSceneBeats, Math.max(0, playbackIndex) * 7);
    if (C.playing) audio.schedule(playbackEvents, C.readingElapsed);
  }
  bump();
};

export const setNarrationError = (message: string) => {
  if (narrationTimelineEnabled || singleNarrationPending) {
    returnToSky();
    filmReturnPoint = null;
  }
  narrationPlan = null;
  singleNarrationPlan = null;
  singleNarrationPending = false;
  overviewNarrationPlan = null;
  narrationTimelineEnabled = false;
  C.narrationReady = false;
  C.narrationError = message;
  bump();
};

/** Return to preparing so native narration can be generated again. */
export const clearNarrationError = () => {
  C.narrationReady = false;
  C.narrationError = null;
  bump();
};

const applyNarrationTime = (seconds: number, playing: boolean) => {
  const plan = activeNarrationPlan();
  const chart = playbackChart;
  if (!plan || !chart) return;
  // Streaming narration holds the final buffered reading until more audio arrives.
  if (plan.streaming) seconds = Math.min(seconds, plan.totalDuration - 2 * NATIVE_CLOCK_RESOLUTION);
  const time = seconds >= plan.totalDuration - NATIVE_CLOCK_RESOLUTION
    ? plan.totalDuration : Math.max(plan.openingDuration, seconds);
  if (time >= plan.totalDuration) {
    finishPlayback();
    return;
  }
  const boundaryTime = time + NATIVE_CLOCK_RESOLUTION;
  const wasPlaying = narrationIsPlaying;
  if (wasPlaying && !playing) audio.stop();
  narrationPosition = time;
  narrationIsPlaying = playing;
  C.wall = time;
  C.playing = playing;
  C.playbackPaused = !C.playing;
  C.narrationMode = true;

  const segmentIndex = plan.segments.findIndex(
    (segment) => boundaryTime < segment.start + segment.duration,
  );
  if (segmentIndex >= 0) {
    const segment = plan.segments[segmentIndex];
    const localTime = Math.max(0, time - segment.start);
    if (playbackIndex !== segmentIndex || C.readingId !== segment.id || playbackClosing) {
      playbackOpening = false;
      playbackClosing = false;
      playbackIndex = segmentIndex;
      C.playing = true;
      C.playbackPaused = false;
      applyReading(segment.id, chart, playing ? localTime : null);
      C.playing = playing;
      C.playbackPaused = !playing;
    } else if (playing && (!wasPlaying || localTime < C.readingElapsed - 0.15)) {
      audio.schedule(playbackEvents, localTime);
    }
    C.playing = playing;
    C.playbackPaused = !playing;
    C.narrationMode = true;
    C.speechDuration = segment.speechDuration;
    C.sceneT = localTime;
    C.readingElapsed = localTime;
    if (playbackCameraTrack) {
      C.cam = cameraAtProgress(localTime / segment.duration);
    }
    applySceneBeat(localTime);
    return;
  }

  if (plan.closingDuration <= 0 && (playingOverview || singleNarrationPlan)) {
    return;
  }
  const closingTime = plan.closingDuration > 0
    ? Math.max(0, time - (plan.totalDuration - plan.closingDuration))
    : CLOSING_DURATION;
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
    playbackEvents = sfxEventsForScene({ kind: "overview", beat: "closing", ordinal: playbackIndex });
    if (playing) audio.schedule(playbackEvents, closingTime);
  } else if (playing && !wasPlaying) {
    audio.schedule(playbackEvents, closingTime);
  }
  C.sceneBeat = "closing";
  C.sceneT = closingTime;
  C.readingElapsed = closingTime;
  C.playing = playing;
  C.playbackPaused = !C.playing;
};

export const setNarrationClock = (seconds: number, playing: boolean, rate = 1, completed = false, sentence?: number, buffering = false) => {
  if (!narrationTimelineEnabled || !playbackChart || (!narrationPlan && !singleNarrationPlan)) return;
  // The native player's completion can precede the planned end timestamp.
  if (completed) {
    finishPlayback();
    return;
  }
  C.readingRate = rate;
  narrationTimelineEnabled = true;
  const now = performance.now();
  narrationClock.sync(seconds, playing, rate, now);
  applyNarrationTime(narrationClock.read(now), playing);
  if (buffering && playbackChart) {
    C.playing = true;
    C.playbackPaused = true;
  }
  C.readingSentence = singleNarrationPlan ? sentence : undefined;
  publishPlaybackCheckpoint();
  bump();
};

let fpsAcc = 0;
let fpsFrames = 0;
let eventCamera: {
  chart: FilmChartPayload; card: EventCard; topic: EventTopic; sample: SkySample; stage: UpcomingStage;
  paragraphs: number[]; speech: number; timeline: ReturnType<typeof upcomingTimeline> | null;
  clipId?: number; motion: typeof upcoming.motionSamples;
} | null = null;

function stepUpcomingCamera(chart: FilmChartPayload, dt: number) {
  upcoming.advance(dt);
  const { card, topic, sceneSample: exact, playback: clip } = upcoming;
  if (card && topic && exact && (eventCamera?.chart !== chart || eventCamera.card !== card ||
    eventCamera.topic !== topic || eventCamera.sample !== exact)) {
    const phase = sceneMilestones(card.scene).find(({ at }) => at === exact.utcMs)?.id ?? "event";
    const stage = upcomingStage(chartAtSkySample(chart, exact), card, topic.topicId, phase, exact);
    eventCamera = stage ? { chart, card, topic, sample: exact, stage, motion: null,
      paragraphs: filmParagraphStarts(topic.narrative, upcoming.storyLanguage), speech: 0, timeline: null } : null;
  } else if (!card || !topic || !exact) {
    eventCamera = null;
  }

  if (!eventCamera || !exact) {
    if (C.upcomingScene && C.cam) {
      orbit.adopt(C.cam);
      orbit.focus(null);
    }
    C.upcomingScene = null;
    C.cam = orbit.step(dt, C.reduced);
    return;
  }

  orbit.releaseFollow();
  const scene = eventCamera;
  const { stage } = scene;
  const still = C.reduced || !clip || (clip.state === "preparing" && clip.elapsed === 0);
  if (scene.clipId !== clip?.clipId) {
    scene.clipId = clip?.clipId;
    scene.motion = clip ? upcoming.motionSamples : null;
  }
  const motion = clip && !C.reduced ? scene.motion : null;
  let sample = exact, direction, motionProgress = 0.5, shotProgress = 0;
  if (still) {
    direction = cameraForUpcoming(stage, upcomingStillShot(stage), 0, PORTRAIT, undefined, true);
  } else {
    const speech = Math.max(2, clip.speechDuration);
    if (!scene.timeline || speech !== scene.speech) {
      scene.timeline = upcomingTimeline(stage.family, speech, scene.paragraphs);
      scene.speech = speech;
    }
    const cue = upcomingCue(scene.timeline, clip.elapsed);
    shotProgress = cue.progress;
    let live: FilmChartPayload | undefined;
    if (motion) {
      motionProgress = upcomingMotionProgress(scene.timeline, clip.elapsed);
      sample = upcomingMotionSample(motion, motionProgress);
      live = chartAtSkySample(chart, sample);
    }
    direction = cameraForUpcoming(stage, cue.shot, cue.progress, PORTRAIT, live);
    const prior = scene.timeline[cue.index - 1];
    const blendSeconds = Math.min(0.85, (cue.until - cue.at) * 0.3);
    const sinceCut = clip.elapsed - cue.at;
    if (sinceCut < blendSeconds && !direction.eclipseMaximum) {
      const previous = cameraForUpcoming(stage, prior?.shot ?? upcomingStillShot(stage), prior ? 1 : 0, PORTRAIT, live, !prior);
      if (!previous.eclipseMaximum) direction.cam = cameraFlyArc(previous.cam, direction.cam, sinceCut / blendSeconds);
    }
  }
  if (!C.reduced) C.sceneT = clip?.elapsed ?? 0;
  C.cam = direction.cam;
  C.upcomingScene = { stage, direction, sample, interpolated: Boolean(motion && sample !== exact && sample !== motion[0] && sample !== motion[2]), motion, motionProgress, shotProgress };
}

/** Called once per R3F frame. */
export const step = (dt: number, chart: FilmChartPayload | null) => {
  if (!C.appActive || C.playbackPaused) {
    cameraMotion = null;
    return;
  }
  if (!C.reduced) C.visualTime += Math.min(dt, 0.1);
  stepFrame(dt, chart);
  publishPlaybackCheckpoint();
  trackCameraMotion();
};

const stepFrame = (dt: number, chart: FilmChartPayload | null) => {
  fpsAcc += Math.min(dt, 0.1);
  fpsFrames++;
  if (fpsAcc > 0.5) {
    C.fps = fpsFrames / fpsAcc;
    fpsAcc = 0;
    fpsFrames = 0;
  }
  if (upcoming.active && chart) {
    stepUpcomingCamera(chart, Math.min(dt, 0.1));
    if (!C.freeze) bump();
    return;
  }
  if (C.upcomingScene) C.upcomingScene = null;
  if (!upcoming.card) eventCamera = null;
  if (!sky.active || !sky.selectedPlanet) orbit.releaseFollow();
  if (playbackOpening && playbackChart?.film) {
    if (pendingOpening !== null) return;
    const duration = narrationPlan?.openingDuration ?? OPENING_DURATION;
    const elapsed = (performance.now() - openingStartedAt) / 1000;
    if (elapsed < duration) {
      C.wall = C.sceneT = C.readingElapsed = elapsed;
      if (!C.freeze) bump();
    } else if (narrationPlan) {
      playFilmNarration(playbackChart.film.id, narrationPlan, duration);
    } else {
      playScriptIndex(0, playbackChart);
    }
    return;
  }
  if (narrationTimelineEnabled && narrationPlan) {
    if (playbackCameraTrack?.approach && orbit.move) {
      playbackCameraTrack.approach = orbit.step(Math.min(dt, 0.1), C.reduced);
    }
    applyNarrationTime(narrationClock.read(performance.now()), narrationIsPlaying);
    if (manualCameraControlActive && !playbackCameraTrack) C.cam = orbit.step(dt, C.reduced);
    if (!C.freeze) bump();
    return;
  }
  if (sky.playing) sky.advance(dt);
  dt = Math.min(dt, chartReadingCamera ? 0.25 : 0.1);
  C.wall += dt;
  if (!C.reduced) C.sceneT += dt;

  if (chartReadingCamera) {
    stepChartReadingCamera(dt);
  } else if (!C.playing || !playbackCameraTrack) {
    if (sky.active && sky.selectedPlanet && chart) {
      const point = skyBodyPositions(skyChart(chart)).get(sky.selectedPlanet);
      if (point) orbit.follow(sky.selectedPlanet, point, BODY_FOCUS_DISTANCE);
    }
    C.cam = orbit.step(dt, C.reduced);
    if (pendingManualTarget && (!orbit.move?.exterior || Math.hypot(C.cam.look.x, C.cam.look.z) < HOUSE_MARKER_RADIUS / 2)) {
      completeManualDeparture();
    }
  }
  if (C.playing && C.appActive) {
    C.readingElapsed += dt;
    if (playbackClosing) {
      if (C.readingElapsed >= CLOSING_DURATION) {
        finishPlayback();
      }
    } else {
      if (playbackCameraTrack) C.cam = cameraAtProgress(C.readingElapsed / playbackCameraTrack.durationSeconds);
      applySceneBeat(C.readingElapsed);
      playbackRemaining -= dt;
      if (playbackRemaining <= 0 && playbackChart) {
        if (playbackCameraTrack) C.cam = cameraAtProgress(1);
        playScriptIndex(playbackIndex + 1, playbackChart);
      }
    }
  }
  if (!C.freeze) bump();
};
