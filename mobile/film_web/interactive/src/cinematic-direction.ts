import type { Vector3 } from "three";
import type { FilmCam } from "./cam.ts";
import type { FilmChartPayload } from "./chart.ts";
import type { FilmReading } from "./content.ts";
import {
  CAMERA_ENTRY_SECONDS, EXTERIOR_ENTRY_SHARE, cameraExteriorForReading, cameraReadingFlight,
  cameraReadingFlightSeconds, needsExteriorReadingFlight, orbitBetweenPoses,
} from "./camera_track.ts";
import {
  cameraSubjectForReading, cinematicShotsFor, type AspectPath, type CinematicShot, type ShotKind,
} from "./cinematic-shots.ts";
import { filmParagraphStarts, filmSentences, spokenFilmText, spokenWordsIn } from "./film-manifest.ts";

type CameraOptions = {
  duration: number;
  speechSeconds: number;
  portrait: boolean;
  seed: number;
  start?: FilmCam;
  startVelocity?: Vector3;
  exitSeconds?: number;
  speechOffset?: number;
  paths?: AspectPath[];
  history?: readonly (readonly ShotKind[])[];
  preferred?: readonly ShotKind[];
};

type ScheduledShot = {
  shot: CinematicShot;
  start: number;
  arrival: number;
  end: number;
};

export type CinematicProgram = {
  sequence: ShotKind[];
  shots: ScheduledShot[];
  camera: (seconds: number, approach?: FilmCam) => FilmCam;
};

const MINIMUM_HOLD = 2.25;
const signature = (names: readonly ShotKind[]) => names.join("/");

// The sequences have deliberately different starting scale, order and movement.
// Optional compositions disappear when the chart cannot supply their subjects.
const recipesFor = (reading: FilmReading, shots: Map<ShotKind, CinematicShot>): ShotKind[][] => {
  if (reading.target.kind === "overview") return [
    ["overhead", "wheel-orbit"], ["crane", "overhead", "wheel-orbit"],
    ["wheel-orbit", "crane"], ["overhead", "crane"], ["wheel-orbit", "overhead", "crane"],
    ["overhead"], ["wheel-orbit"], ["crane"],
  ];
  if (reading.target.kind === "aspect" && shots.has("aspect-wide")) return [
    ["aspect-track", "aspect-wide", "aspect-receiver"],
    ["aspect-wide", "aspect-track", "aspect-wide"],
    ["planet-orbit", "aspect-wide", "aspect-receiver"],
    ["aspect-wide", "aspect-receiver", "aspect-track"], ["aspect-track", "aspect-wide"],
    ["aspect-wide", "aspect-track"], ["planet-orbit", "aspect-wide"], ["aspect-wide"],
  ];
  if (shots.has("mansion-pair")) return [
    ["mansion-reveal", "relic-detail", "mansion-pair"],
    ["mansion-pair", "mansion-reveal", "relic-detail", "mansion-pair"],
    ["relic-detail", "mansion-reveal", "mansion-pair"],
    ["mansion-pair", "relic-detail"], ["mansion-reveal", "mansion-pair"],
    ["mansion-pair", "mansion-reveal"], ["mansion-pair"], ["mansion-reveal"],
  ];
  if (reading.target.kind === "nakshatra") return [
    ["mansion-reveal", "ring-glide", "relic-detail"], ["ring-glide", "relic-detail"],
    ["mansion-reveal", "relic-detail"], ["mansion-reveal"], ["ring-glide"], ["relic-detail"],
  ];
  if (reading.target.kind === "sign") return [
    ["house-exterior", "ring-glide", "sign-insert"], ["sign-insert", "two-shot", "house-exterior"],
    ["ring-glide", "sign-insert"], ["two-shot", "sign-insert"], ["house-exterior"], ["sign-insert"], ["ring-glide"],
  ];
  const detail = shots.has("portrait") ? "portrait" : "house-insert";
  return [
    ["house-exterior", "ring-glide", detail],
    [detail, "house-exterior", "house-insert", "planet-orbit"],
    ["ring-glide", "house-exterior", detail],
    ["house-insert", "house-exterior", detail],
    ["foreground", detail, "house-exterior"],
    ["two-shot", "house-exterior", detail],
    ["house-exterior", detail, "two-shot"],
    ["planet-orbit", "house-exterior", detail],
    ["house-insert", "two-shot", "house-exterior", detail],
    ["house-exterior", "planet-orbit", "house-insert", detail],
    ["ring-glide", "house-insert", "house-exterior", detail],
    ["two-shot", detail, "house-exterior", "house-insert"],
    [detail, "ring-glide", "house-exterior", "two-shot"],
    ["house-exterior", detail, "ring-glide"],
    ["house-insert", detail, "house-exterior"],
    ["foreground", "house-exterior", detail, "two-shot"],
    [detail, "house-exterior"], ["house-exterior", detail], ["ring-glide", detail],
    ["two-shot", detail], ["foreground", detail],
    ...(shots.has("aspect-wide") ? [
      [detail, "house-exterior", "aspect-wide"],
      ["house-exterior", detail, "aspect-wide"],
      ["foreground", detail, "house-exterior", "aspect-wide"],
      ["two-shot", "house-exterior", detail, "aspect-wide"],
      ["house-insert", "house-exterior", detail, "aspect-wide"],
      ["ring-glide", "house-exterior", detail, "aspect-wide"],
      ["ring-glide", detail, "aspect-wide"],
      ["foreground", detail, "aspect-wide"],
      ["planet-orbit", "aspect-wide"],
    ] as ShotKind[][] : []),
    ...Array.from(shots.values())
      .filter(({ kind, beat }) => beat !== "aspect" && (kind !== "house-insert" || !shots.has("portrait")))
      .map(({ kind }): ShotKind[] => [kind]),
  ];
};

const transitionSeconds = (from: FilmCam, to: FilmCam) => {
  const a = from.pos.clone().sub(from.look), b = to.pos.clone().sub(to.look);
  return Math.min(4.3, 1.15 + a.angleTo(b) / Math.PI * 1.85 + from.pos.distanceTo(to.pos) / 65);
};

const entrySeconds = (start: FilmCam | undefined, destination: FilmCam, duration: number) =>
  start ? Math.min(duration, cameraReadingFlightSeconds(start, destination),
    Math.max(CAMERA_ENTRY_SECONDS, duration * (needsExteriorReadingFlight(start, destination) ? EXTERIOR_ENTRY_SHARE : 0.35))) : 0;

/** Sentence/paragraph boundaries estimate speech timing without changing the native narration. */
const narrationBoundaries = (reading: FilmReading, { speechSeconds, speechOffset = 0 }: CameraOptions) => {
  const locale = reading.locale ?? "en";
  const sentences = filmSentences(reading.plainText ?? spokenFilmText(reading.text), locale);
  const words = sentences.map((sentence) => spokenWordsIn(sentence, locale));
  const total = words.reduce((sum, count) => sum + count, 0);
  let consumed = 0;
  const boundaries = words.slice(0, -1).map((count) => (consumed += count) / total);
  return [...boundaries, ...filmParagraphStarts(reading.text, locale)]
    .map((fraction) => fraction * (speechSeconds + speechOffset) - speechOffset)
    .filter((seconds) => Number.isFinite(seconds) && seconds > 0 && seconds < speechSeconds);
};

const dwellWeight = (kind: ShotKind) => {
  if (kind === "house-insert" || kind === "sign-insert" || kind === "relic-detail") return 0.72;
  if (kind === "aspect-track" || kind === "overhead" || kind === "portrait") return 1.35;
  return 1;
};

const mixSeed = (value: number) => {
  value = Math.imul(value ^ (value >>> 16), 0x45d9f3b);
  value = Math.imul(value ^ (value >>> 16), 0x45d9f3b);
  return (value ^ (value >>> 16)) >>> 0;
};

export const planCinematicCamera = (reading: FilmReading, chart: FilmChartPayload, options: CameraOptions): CinematicProgram | undefined => {
  const { seed, start, startVelocity, portrait, speechSeconds, history = [], preferred } = options;
  const departurePoint = cameraSubjectForReading(reading, chart);
  if (!departurePoint) return;
  const exitSeconds = options.exitSeconds ?? 0;
  const duration = options.duration - exitSeconds;
  const library = new Map(cinematicShotsFor(reading, chart, portrait, seed, options.paths).map((shot) => [shot.kind, shot]));
  if (!library.size) return;
  let recipes = recipesFor(reading, library);
  const exterior = library.get("house-exterior");
  // A brief cross-house reading keeps the deliberate exterior arrival intact.
  if (duration < 8 && start && exterior && !library.has("mansion-pair") &&
      reading.target.kind !== "aspect" && needsExteriorReadingFlight(start, exterior.camera(0))) {
    recipes = [["house-exterior"]];
  } else if (preferred) {
    recipes.unshift([...preferred]);
  }
  const maxShots = speechSeconds < 7 || duration < 8 ? 1 : duration < 15 ? 2 : duration < 25 ? 3 : 4;
  const desired = maxShots >= 3 && mixSeed(seed) % 3 === 0 ? maxShots - 1 : maxShots;
  const seen = new Set<string>();
  const candidates = recipes.flatMap((recipe) => {
    const names = recipe.filter((name) => library.has(name));
    const sequence = names.filter((name, i) => i === 0 || name !== names[i - 1]);
    const key = signature(sequence);
    if (!sequence.length || sequence.length > maxShots || seen.has(key)) return [];
    seen.add(key);
    const shots = sequence.map((name) => library.get(name)!);
    const flights = shots.map((shot, i) => i === 0
      ? entrySeconds(start, shot.camera(0), duration)
      : transitionSeconds(shots[i - 1].camera(1), shot.camera(0)));
    const totalFlight = flights.reduce((sum, seconds) => sum + seconds, 0);
    if (shots.length > 1 && totalFlight + shots.length * MINIMUM_HOLD > Math.min(duration, speechSeconds + 1.25)) return [];
    return [{ sequence, shots, flights, totalFlight }];
  });
  // On a long placement, preserve the geography and the planet portrait even when
  // the order, angle, intermediate compositions and dwell times vary.
  const linked = !reading.ruleScene && reading.target.kind !== "aspect"
    ? candidates.filter(({ sequence }) => sequence.includes("aspect-wide")) : [];
  const regional = linked.length ? linked : candidates;
  const complete = duration >= 18 && library.has("house-exterior") && library.has("portrait") && !library.has("mansion-pair")
    && reading.target.kind !== "aspect"
    ? regional.filter(({ sequence }) => sequence.includes("house-exterior") && sequence.includes("portrait")) : [];
  const eligible = complete.length ? complete : regional;
  const score = (sequence: ShotKind[]) => {
    const key = signature(sequence);
    const jitter = mixSeed([...key].reduce((hash, char) => (Math.imul(hash, 31) + char.charCodeAt(0)) >>> 0, seed));
    const repetition = history.slice(-8).reverse().reduce((cost, previous, index) =>
      cost + (previous[0] === sequence[0] ? 18 / (index + 1) : 0)
        + (signature(previous) === key ? 22 / (index + 1) : 0)
        + (previous.at(-1) === sequence.at(-1) ? 2 / (index + 1) : 0), 0);
    return -Math.abs(sequence.length - desired) * 5 - repetition + (jitter % 1000) / 250;
  };
  const selected = (preferred && candidates.find(({ sequence }) => signature(sequence) === signature(preferred)))
    || eligible.sort((a, b) => score(b.sequence) - score(a.sequence))[0];
  if (!selected) return;

  const { sequence, shots, flights, totalFlight } = selected;
  const anchors = narrationBoundaries(reading, options);
  const weights = sequence.map((name, i) => dwellWeight(name) * [0.86, 1, 1.28][(seed + i * 2) % 3]);
  const totalWeight = weights.reduce((sum, weight) => sum + weight, 0);
  const spare = Math.max(0, duration - totalFlight - shots.length * MINIMUM_HOLD);
  let cursor = 0;
  const scheduled = shots.map((shot, i): ScheduledShot => {
    const arrival = cursor + flights[i];
    const earliest = arrival + MINIMUM_HOLD;
    const latest = duration - flights.slice(i + 1).reduce((sum, seconds) => sum + seconds + MINIMUM_HOLD, 0);
    const proposed = Math.min(latest, earliest + spare * weights[i] / totalWeight);
    const closest = anchors.filter((at) => at >= earliest && at <= latest && Math.abs(at - proposed) <= 1.8)
      .sort((a, b) => Math.abs(a - proposed) - Math.abs(b - proposed))[0];
    const end = i === shots.length - 1 ? duration : closest ?? proposed;
    const interval = { shot, start: cursor, arrival, end };
    cursor = end;
    return interval;
  });
  const finalPose = shots[shots.length - 1].camera(1);
  const departure = exitSeconds > 0
    ? cameraExteriorForReading({ ...finalPose, look: departurePoint }) : undefined;
  return {
    sequence,
    shots: scheduled,
    camera: (seconds, approach) => {
      const elapsed = Math.max(0, Math.min(options.duration, seconds));
      if (departure && elapsed >= duration) return orbitBetweenPoses(finalPose, departure, (elapsed - duration) / exitSeconds);
      const index = scheduled.findIndex(({ end }) => elapsed < end);
      const current = scheduled[index < 0 ? scheduled.length - 1 : index];
      const destination = current.shot.camera(0);
      if (elapsed < current.arrival) {
        const progress = (elapsed - current.start) / (current.arrival - current.start);
        if (index > 0) return orbitBetweenPoses(shots[index - 1].camera(1), destination, progress);
        if (start) return approach || start.look.distanceTo(destination.look) < 1
          ? orbitBetweenPoses(approach ?? start, destination, progress)
          : cameraReadingFlight(start, destination, progress, startVelocity, current.arrival);
      }
      const progress = (elapsed - current.arrival) / Math.max(1e-6, current.end - current.arrival);
      return current.shot.camera(progress);
    },
  };
};
