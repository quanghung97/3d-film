import { Vector3 } from "three";
import type { FilmChartPayload } from "./chart.ts";
import { BODY_RADII, HOUSE_GLYPH_RADIUS, LIFT, R, SATURN_RING_SCALE, SIGN_ART_SCALE, bodyPos, houseMid, lonToVec, signIndex } from "../../src/lib/astro.ts";
import type { FilmCam } from "./cam.ts";
import { cameraAspectForFilm, cameraReadingFlight, cameraReadingFlightSeconds, needsExteriorReadingFlight, orbitBetweenPoses } from "./camera_track.ts";
import {
  aspectReceiverComposition, aspectTrackComposition, backAt, foregroundCamera, framed,
  pairFacing, pairedComposition, planetComposition, ringGlideComposition, signDetailComposition, wheelComposition,
  type CameraSubject, type ShotKind,
} from "./cinematic-shots.ts";
import { aspectLongitudes, upcomingFamily, type EventCard, type EventAspect, type UpcomingFamily } from "./upcoming-events.ts";
import { interpolateSky, type SkySample } from "./sky-timeline.ts";

const clamp = (x: number, low = 0, high = 1) => Math.max(low, Math.min(high, x));
const smooth = (x: number) => { const t = clamp(x); return t * t * (3 - 2 * t); };
const mod360 = (x: number) => ((x % 360) + 360) % 360;
export const signedSeparation = (from: number, to: number) => mod360(to - from + 180) - 180;
const fromOrigin = new Vector3();

type Body = CameraSubject & { id: string; longitude: number; bodyRadius: number };
const sceneBody = (chart: FilmChartPayload, id: string): Body | undefined => {
  const body = chart.bodies.find((candidate) => candidate.id === id);
  if (body?.longitudeDeg === undefined) return undefined;
  const point = bodyPos(body, chart);
  const bodyRadius = BODY_RADII[body.planet] ?? 0.72;
  return point ? { id, longitude: body.longitudeDeg, point, bodyRadius,
    radius: bodyRadius * (body.planet === "Saturn" ? SATURN_RING_SCALE : 1) } : undefined;
};

export function upcomingAspectPoints(chart: FilmChartPayload, aspect: EventAspect) {
  const from = sceneBody(chart, aspect.actorBodyId), to = sceneBody(chart, aspect.targetBodyId);
  if (!from || !to) return undefined;
  const start = Math.hypot(from.point.x, from.point.z), end = Math.hypot(to.point.x, to.point.z);
  const arc = aspectLongitudes(from.longitude, to.longitude, aspect.targetAngleDeg);
  return arc.map((longitude, i) => {
    const t = i / (arc.length - 1);
    const rise = Math.sin(Math.PI * t);
    const height = from.point.y + (to.point.y - from.point.y) * t;
    return lonToVec(longitude, start + (end - start) * t - 14 * rise, height + 9 * rise);
  });
}

export function upcomingIngressEdge(from: string | undefined, to: string | undefined) {
  const a = signIndex(from), b = signIndex(to);
  if (a === null || b === null) return undefined;
  if ((a + 1) % 12 === b) return { from: a, to: b, longitude: b * 30 };
  if ((b + 1) % 12 === a) return { from: a, to: b, longitude: a * 30 };
  return undefined;
}

const DIRECTIONS = {
  body: ["planet", "zodiac", "house"],
  ingress: ["ingress-lead", "ingress-crossing", "ingress-arrival"],
  "station-retrograde": ["planet", "station-turn", "retrograde-departure"],
  "station-direct": ["station-context", "station-turn", "direct-departure"],
  "combust-entry": ["combust-approach", "combust-threshold", "combust-pair"],
  "combust-exit": ["combust-backlight", "combust-threshold", "combust-release"],
  "new-moon": ["lunar-pair", "moon-dark", "zodiac"],
  "full-moon": ["moon-lit", "lunar-axis", "house"],
  "solar-eclipse": ["lunar-pair", "eclipse-axis", "eclipse-maximum", "eclipse-return"],
  "lunar-eclipse": ["moon-lit", "eclipse-axis", "eclipse-maximum", "eclipse-return"],
  aspect: ["aspect-receiver", "aspect-source", "aspect-arc", "aspect-arrival"],
} as const satisfies Record<UpcomingFamily, readonly string[]>;
export type UpcomingShot = typeof DIRECTIONS[UpcomingFamily][number];
export type UpcomingMilestone = "event" | "entry" | "exact" | "exit";
export type UpcomingComposition = ShotKind | "event-axis" | "eclipse-maximum";
type Cue = { shot: UpcomingShot; composition: UpcomingComposition; seed: number; at: number; until: number; peak: boolean;
  reference?: { start: FilmCam; end: FilmCam } };

const VIEWS = {
  planet: ["planet-orbit", "portrait", "foreground"],
  zodiac: ["ring-glide", "house-exterior", "sign-insert"],
  house: ["house-exterior", "ring-glide", "sign-insert"],
  "ingress-lead": ["ring-glide", "house-exterior", "sign-insert"],
  "ingress-crossing": ["overhead", "ring-glide", "crane"],
  "ingress-arrival": ["house-exterior", "ring-glide", "sign-insert"],
  "station-context": ["overhead", "crane", "ring-glide"],
  "station-turn": ["overhead", "crane", "ring-glide"],
  "retrograde-departure": ["planet-orbit", "ring-glide", "house-exterior"],
  "direct-departure": ["planet-orbit", "ring-glide", "house-exterior"],
  "combust-approach": ["foreground", "two-shot", "crane"],
  "combust-backlight": ["foreground", "ring-glide", "two-shot"],
  "combust-threshold": ["two-shot", "overhead", "crane"],
  "combust-pair": ["two-shot", "crane", "ring-glide"],
  "combust-release": ["portrait", "planet-orbit", "house-exterior"],
  "lunar-pair": ["two-shot", "crane", "ring-glide"],
  "lunar-axis": ["event-axis", "overhead", "crane"],
  "moon-dark": ["portrait", "planet-orbit"],
  "moon-lit": ["portrait", "planet-orbit"],
  "eclipse-axis": ["event-axis", "overhead", "crane"],
  "eclipse-maximum": ["eclipse-maximum"],
  "eclipse-return": ["wheel-orbit", "crane", "event-axis"],
  "aspect-receiver": ["portrait", "planet-orbit", "ring-glide"],
  "aspect-source": ["portrait", "planet-orbit", "foreground"],
  "aspect-arc": ["aspect-wide", "overhead"],
  "aspect-arrival": ["aspect-track", "aspect-receiver", "aspect-wide"],
} as const satisfies Record<UpcomingShot, readonly UpcomingComposition[]>;

const OPENINGS: Record<UpcomingFamily, readonly UpcomingShot[]> = {
  body: ["planet", "house"], ingress: ["ingress-lead", "planet", "zodiac"],
  "station-retrograde": ["planet", "station-context"], "station-direct": ["station-context", "planet"],
  "combust-entry": ["combust-approach", "combust-backlight", "planet"],
  "combust-exit": ["combust-backlight", "combust-approach", "combust-pair"],
  "new-moon": ["lunar-pair", "zodiac"], "full-moon": ["moon-lit", "lunar-pair"],
  "solar-eclipse": ["lunar-pair"], "lunar-eclipse": ["moon-lit"],
  aspect: ["aspect-receiver", "aspect-source"],
};

const singlePlanetEvent = (family: UpcomingFamily) => family === "body" || family === "ingress" || family.startsWith("station-");

const mixSeed = (seed: number) => {
  const x = Math.imul(seed ^ (seed >>> 16), 0x45d9f3b);
  const y = Math.imul(x ^ (x >>> 16), 0x45d9f3b);
  return (y ^ (y >>> 16)) >>> 0;
};

export function upcomingTimeline(
  family: UpcomingFamily, speech: number, paragraphs: number[], seed = 0,
  history: readonly (readonly UpcomingComposition[])[] = [],
): Cue[] {
  const shots: readonly UpcomingShot[] = DIRECTIONS[family];
  const single = singlePlanetEvent(family);
  const peakShot = single && speech < 4.5 ? "planet"
    : family === "aspect" ? "aspect-arc" : family.endsWith("eclipse") ? "eclipse-maximum" : shots[1];
  const closing = shots[shots.length - 1];
  const short = speech < 9;
  const primary = OPENINGS[family];
  const candidates = Array.from({ length: 9 }, (_, i) => {
    const choice = mixSeed(seed + i * 101);
    const first = single ? "planet" : short && family.endsWith("eclipse") ? "eclipse-axis" : primary[choice % primary.length];
    // The complete arc is the bridge between distant aspect endpoints.
    const setup = family === "aspect" ? undefined : family.endsWith("eclipse") ? "eclipse-axis"
      : primary.find(shot => shot !== first && shot !== peakShot);
    const before: UpcomingShot[] = speech < 4.5 ? [] : [first];
    if (speech >= 19 && setup && setup !== first && choice % 3 !== 0) before.push(setup);
    const after: UpcomingShot[] = speech >= 13 && closing !== peakShot ? [closing] : [];
    const sequence = [...before, peakShot, ...after];
    const compositions = sequence.map((shot, index) => {
      const views: readonly UpcomingComposition[] = single && shot === "planet" ? ["planet-orbit", "portrait"] : VIEWS[shot];
      return views[mixSeed(choice + index * 97 + 1) % views.length];
    });
    const repetition = history.slice(-5).reverse().reduce((cost, previous, index) =>
      cost + (previous[0] === compositions[0] ? 15 / (index + 1) : 0)
      + (previous.join("/") === compositions.join("/") ? 20 / (index + 1) : 0), 0);
    return { choice, before, after, sequence, compositions, score: (mixSeed(choice) % 1000) / 250 - repetition };
  });
  const selected = candidates.sort((a, b) => b.score - a.score)[0];
  const { choice, before, after, sequence, compositions } = selected;
  const minimum = speech < 4.5 ? speech : 2;
  const peakHold = speech >= 13 ? 4.5 : minimum;
  const anchor = clamp(paragraphs.at(-1) || 0.51, .36, short ? .51 : .63);
  const proportion = clamp(anchor + [-0.09, 0, 0.075][choice % 3], .32, short ? .58 : .71);
  const peakAt = before.length === 0 ? 0 : clamp(proportion * speech, before.length * minimum, speech - peakHold - after.length * minimum);
  const closingAt = after.length
    ? clamp(speech * [.73, .81, .87][Math.floor(choice / 3) % 3], peakAt + peakHold, speech - minimum) : speech;
  const starts = before.length === 2
    ? [0, clamp((paragraphs[1] || peakAt / speech * .49) * speech + (choice % 3 - 1) * .65, minimum, peakAt - minimum)]
    : before.length === 1 ? [0] : [];
  starts.push(peakAt);
  if (after.length) starts.push(closingAt);
  return sequence.map((shot, index) => ({
    shot, composition: compositions[index], seed: mixSeed(choice + index * 31), at: starts[index],
    until: starts[index + 1] ?? speech, peak: index === before.length,
  }));
}

export function upcomingCue(timeline: Cue[], elapsed: number) {
  let index = 0;
  while (index + 1 < timeline.length && timeline[index + 1].at <= elapsed) index++;
  const cue = timeline[index];
  return { ...cue, index, progress: clamp((elapsed - cue.at) / Math.max(0.1, cue.until - cue.at)) };
}

export function upcomingMotionProgress(timeline: Cue[], elapsed: number) {
  const cue = timeline.find(item => item.peak) ?? timeline[0];
  const center = cue.at + (cue.until - cue.at) * .45;
  const end = timeline[timeline.length - 1].until;
  return elapsed < center ? .5 * smooth(elapsed / Math.max(.001, center))
    : .5 + .5 * smooth((elapsed - center) / Math.max(.001, end - center));
}

/** Keep the established shot sequence while streamed speech gets its measured duration. */
export class UpcomingTimelineClock {
  private audioStart = 0;
  private sceneStart = 0;
  private startRate = 1;
  private readonly duration: number;
  private speech: number;
  constructor(duration: number) { this.duration = this.speech = duration; }

  read(elapsed: number) {
    const span = this.speech - this.audioStart;
    if (span <= 0) return this.duration;
    const remaining = this.duration - this.sceneStart;
    const t = clamp((elapsed - this.audioStart) / span);
    const slope = Math.min(this.startRate * span, remaining * 3);
    return this.sceneStart + remaining * t + (slope - remaining) * t * (1 - t) ** 2;
  }

  retime(elapsed: number, speech: number) {
    if (speech === this.speech) return;
    const sceneTime = this.read(elapsed);
    this.startRate = Math.max(0, (this.read(elapsed + .001) - sceneTime) / .001);
    this.audioStart = elapsed;
    this.sceneStart = sceneTime;
    // A late plan can arrive during the closing silence. Keep the current
    // cadence when there is no spoken time left to redistribute.
    this.speech = speech > elapsed ? speech : elapsed + (this.duration - sceneTime) / Math.max(1, this.startRate);
  }
}

/** Align the recorded instant to the center of the transition, even off the UTC grid. */
export function upcomingMotionSample(samples: readonly [SkySample, SkySample, SkySample], progress: number) {
  const [before, exact, after] = samples;
  if (progress <= 0) return before;
  if (progress === 0.5) return exact;
  if (progress >= 1) return after;
  const [a, b, fraction] = progress < 0.5 ? [before, exact, progress * 2] as const : [exact, after, progress * 2 - 1] as const;
  const at = Math.round(a.utcMs + (b.utcMs - a.utcMs) * fraction);
  return at === a.utcMs ? a : at === b.utcMs ? b : interpolateSky(a, b, at);
}

export function upcomingCombustOrb(card: EventCard, speed: number | undefined) {
  return speed === undefined ? undefined : speed < 0
    ? card.scene?.combustRetrogradeOrbDeg : card.scene?.combustDirectOrbDeg;
}

export function upcomingStage(chart: FilmChartPayload, card: EventCard, topicId: string, phase: UpcomingMilestone, sample?: SkySample) {
  const scene = card.scene;
  const primary = scene?.bodyIds[0] && sceneBody(chart, scene.bodyIds[0]);
  if (!scene || !primary) return null;
  const family = upcomingFamily(card);
  const aspect = scene.aspect;
  const sun = sceneBody(chart, "Sun"), moon = sceneBody(chart, "Moon");
  const source = aspect ? sceneBody(chart, aspect.actorBodyId) : undefined;
  const receiver = aspect ? sceneBody(chart, aspect.targetBodyId) : undefined;
  const arc = aspect && upcomingAspectPoints(chart, aspect);
  const orb = aspect && source && receiver
    ? Math.abs(signedSeparation(source.longitude + aspect.targetAngleDeg, receiver.longitude)) : undefined;
  const house = card.house && chart.houses?.some(({ number }) => number === card.house)
    ? houseMid(chart, card.house, 31, 0.5) ?? undefined : undefined;
  const subtype = scene.eclipseSubtype;
  const eclipseSubtype = subtype === "Total" || subtype === "Partial" ||
    (family === "solar-eclipse" && (subtype === "Annular" || subtype === "Hybrid")) ? subtype : undefined;
  const seed = Array.from(card.id + "/" + topicId + "/" + phase).reduce((value, char) => (Math.imul(value, 31) + char.charCodeAt(0)) >>> 0, 0);
  const bodies = chart.bodies.flatMap(({ id }) => {
    const body = sceneBody(chart, id);
    return body ? [body] : [];
  });
  const combustSpan = Math.max(scene.combustDirectOrbDeg ?? 0, scene.combustRetrogradeOrbDeg ?? 0);
  return { family, phase, primary, sun, moon, source, receiver, arc, aspect, orb, house, seed, variant: seed % 3, sample, bodies, combustSpan,
    edge: upcomingIngressEdge(scene.fromSign, scene.toSign), eclipseSubtype };
}

export type UpcomingStage = NonNullable<ReturnType<typeof upcomingStage>>;
export type UpcomingDirection = {
  cam: FilmCam;
  shot: UpcomingShot;
  composition: UpcomingComposition;
  focus: string[];
  focusLongitude: number;
  showHouse: boolean;
  showAxis: boolean;
  eclipseMaximum: boolean;
  orbitPath: boolean;
  linkProgress: number;
};

const signPoint = (index: number) => lonToVec(index * 30 + 15, HOUSE_GLYPH_RADIUS, 0.1);
const glyph = (index: number): CameraSubject => ({ point: signPoint(index), radius: SIGN_ART_SCALE * 0.52 });
const marker = (point: Vector3, radius = 0.5): CameraSubject => ({ point, radius });

/** A local event composition uses the same silhouette fitting as the natal Film. */
const eventFrame = (subjects: CameraSubject[], composition: UpcomingComposition, k: number, portrait: boolean, seed: number, sector?: number, pairBack?: Vector3) => {
  const center = subjects.reduce((sum, { point }) => sum.add(point), new Vector3()).divideScalar(subjects.length);
  let direction = sector === undefined ? center.clone().setY(0).normalize() : lonToVec(sector, 1);
  if (direction.lengthSq() < 0.01) direction = new Vector3(0, 1, 0).cross(subjects[0].point.clone().sub(subjects.at(-1)!.point)).normalize();
  if (direction.lengthSq() < 0.01) direction.set(0, 0, 1);
  const side = seed % 2 ? 1 : -1;
  if (composition === "two-shot" && subjects.length > 1) return pairedComposition(subjects[0], subjects[1], k, portrait, seed, subjects.slice(2), pairBack);
  if (composition === "house-exterior") return framed(center, backAt(direction, side * (25 - 9 * k), 36), 52, 57, subjects, portrait);
  if (composition === "ring-glide") return ringGlideComposition(center, direction, subjects, k, portrait, seed);
  if (composition === "sign-insert") {
    const detail = signDetailComposition(direction, k, portrait, seed);
    const back = detail.pos.clone().sub(detail.look);
    const look = direction.clone().multiplyScalar(HOUSE_GLYPH_RADIUS).setY(0.05);
    return framed(look, back.clone().normalize(), detail.fov, back.length(), subjects, portrait);
  }
  if (composition === "overhead") return framed(center, backAt(direction, side * (16 - 10 * k), 74 - 4 * k), 48, 28, subjects, portrait);
  if (composition === "crane") return framed(center, backAt(direction, side * (34 - 18 * k), 37 + 31 * k), 46, 27, subjects, portrait);
  return framed(center, backAt(direction, side * (30 - 16 * k), 45 + 6 * k), 46, 25, subjects, portrait);
};

export function upcomingStillShot(stage: UpcomingStage): UpcomingShot {
  if (singlePlanetEvent(stage.family)) return "planet";
  switch (stage.family) {
    case "aspect": return "aspect-arc";
    case "solar-eclipse":
    case "lunar-eclipse": return "eclipse-axis";
    case "new-moon": return "lunar-pair";
    default: return DIRECTIONS[stage.family][1];
  }
}

export function cameraForUpcoming(
  stage: UpcomingStage, shot: UpcomingShot, progress: number, portrait: boolean, live?: FilmChartPayload, still = false,
  requestedComposition?: UpcomingComposition, seed = stage.seed,
): UpcomingDirection {
  const { primary, house, edge } = stage;
  const k = still ? 0 : smooth(progress);
  let composition = requestedComposition ?? VIEWS[shot][0];
  const body = live ? sceneBody(live, primary.id) ?? primary : primary;
  const sun = live ? sceneBody(live, "Sun") ?? stage.sun : stage.sun;
  const moon = live ? sceneBody(live, "Moon") ?? stage.moon : stage.moon;
  const source = live && stage.source ? sceneBody(live, stage.source.id) ?? stage.source : stage.source;
  const receiver = live && stage.receiver ? sceneBody(live, stage.receiver.id) ?? stage.receiver : stage.receiver;
  const arc = live && stage.aspect ? upcomingAspectPoints(live, stage.aspect) ?? stage.arc : stage.arc;
  const bodies = live ? live.bodies.flatMap(({ id }) => {
    const current = sceneBody(live, id);
    return current ? [current] : [];
  }) : stage.bodies;
  // Anchor context to the recorded milestone (or the known outgoing sign).
  // The actual body continues moving; its camera frame need not snap at 0°.
  const bodySign = stage.family === "ingress" && edge ? edge.from : Math.floor(stage.primary.longitude / 30);
  const side = seed % 2 ? 1 : -1;
  const variant = Math.floor(seed / 2) % 3;
  const focused = (subject: Body, phase = false) => {
    if (composition === "foreground") {
      const neighbors = bodies.filter(item => item.id !== subject.id);
      const reveal = foregroundCamera(subject, [subject, ...neighbors], side, portrait);
      if (reveal) return reveal(k);
      composition = "planet-orbit";
    }
    const reference = stage.bodies.find(item => item.id === subject.id) ?? subject;
    const crowded = stage.bodies.some(other => other.id !== subject.id && other.point.distanceTo(reference.point) < subject.radius + other.radius + 6);
    const kind = composition === "planet-orbit" ? "planet-orbit" : "portrait";
    composition = kind;
    return planetComposition(kind, subject, subject.bodyRadius, k, portrait, seed, phase ? false : crowded,
      !phase && stage.family === "station-retrograde", phase);
  };
  const pairBack = stage.sun && stage.family.startsWith("combust") ? pairFacing(stage.primary, stage.sun) : undefined;
  const fit = (subjects: CameraSubject[], sector?: number) => eventFrame(subjects, composition, k, portrait, seed, sector, pairBack);
  let focus = [primary.id], focusLongitude = bodySign * 30 + 15;
  let showHouse = false, showAxis = false, eclipseMaximum = false, orbitPath = false, linkProgress = 0;
  let cam: FilmCam;
  switch (shot) {
    case "zodiac":
    case "house": {
      showHouse = shot === "house";
      cam = fit([body, glyph(bodySign), ...(showHouse && house ? [marker(house, 2)] : [])], focusLongitude);
      break;
    }
    case "ingress-lead":
    case "ingress-crossing":
    case "ingress-arrival": {
      if (!edge) { cam = focused(body); break; }
      const crossing = marker(lonToVec(edge.longitude, R, 1), 1.8);
      if (shot === "ingress-crossing") {
        focusLongitude = edge.longitude;
        cam = fit([body, glyph(edge.from), crossing, glyph(edge.to)], edge.longitude);
      } else {
        const index = shot === "ingress-lead" ? edge.from : edge.to;
        focusLongitude = index * 30 + 15;
        showHouse = shot === "ingress-arrival";
        cam = fit([body, glyph(index), crossing, ...(showHouse && house ? [marker(house, 2)] : [])], focusLongitude);
      }
      break;
    }
    case "station-context":
    case "station-turn":
    case "retrograde-departure":
    case "direct-departure": {
      orbitPath = true;
      if (shot === "station-turn" || shot === "station-context") {
        cam = fit([body, marker(lonToVec(primary.longitude - 8, R + 8, LIFT)), marker(lonToVec(primary.longitude + 8, R + 8, LIFT))], primary.longitude);
      } else {
        showHouse = true;
        cam = composition === "planet-orbit" ? focused(body)
          : fit([body, glyph(bodySign), ...(house ? [marker(house, 2)] : [])], focusLongitude);
      }
      break;
    }
    case "combust-approach":
    case "combust-backlight":
    case "combust-threshold":
    case "combust-pair":
    case "combust-release": {
      if (!sun) { cam = focused(body); break; }
      focus = [body.id, sun.id];
      if (shot === "combust-release") {
        showHouse = true;
        cam = composition === "house-exterior" ? fit([body, glyph(bodySign), ...(house ? [marker(house, 2)] : [])], focusLongitude) : focused(body);
      } else {
        showAxis = true;
        const lead = shot === "combust-backlight" ? sun : body;
        const other = lead === sun ? body : sun;
        const neighbors = [lead, other, ...bodies.filter(item => item.id !== lead.id && item.id !== other.id)];
        const reveal = composition === "foreground" ? foregroundCamera(lead, neighbors, side, portrait, other) : undefined;
        if (reveal) cam = reveal(k);
        else {
          if (composition === "foreground") composition = "two-shot";
          const span = stage.combustSpan;
          const band = span > 0 ? [-span, span].map(offset => marker(lonToVec(sun.longitude + offset, R + 6, LIFT))) : [];
          cam = fit([body, sun, ...band], sun.longitude);
        }
      }
      break;
    }
    case "lunar-pair":
    case "lunar-axis":
    case "moon-dark":
    case "moon-lit":
    case "eclipse-axis":
    case "eclipse-return":
    case "eclipse-maximum": {
      if (!sun || !moon) { cam = focused(body); break; }
      focus = ["Moon", "Sun"];
      focusLongitude = moon.longitude;
      if (shot === "eclipse-maximum" && stage.eclipseSubtype) {
        eclipseMaximum = true;
        composition = "eclipse-maximum";
        cam = { pos: new Vector3((variant - 1) * .32 * (1 - k), .25, 15.7 - 1.1 * k),
          look: new Vector3(portrait ? 0 : 2, .25, 0), fov: 34 };
      } else if (shot === "moon-dark" || shot === "moon-lit") {
        focus = ["Moon"];
        cam = focused(moon, true);
      } else {
        showAxis = true;
        showHouse = shot === "eclipse-return";
        if (composition === "eclipse-maximum") composition = "event-axis";
        cam = composition === "wheel-orbit" ? wheelComposition("wheel-orbit", k, portrait, seed)
          : fit([moon, sun, ...(shot === "lunar-pair" ? [] : [marker(fromOrigin, 2)])]);
      }
      break;
    }
    case "aspect-receiver":
    case "aspect-source":
    case "aspect-arc":
    case "aspect-arrival": {
      if (!source || !receiver || !arc?.length) { cam = focused(body); break; }
      const detail = shot === "aspect-receiver" ? receiver : shot === "aspect-source" ? source : undefined;
      focus = detail ? [detail.id] : [source.id, receiver.id];
      focusLongitude = (detail ?? receiver).longitude;
      if (detail) {
        showHouse = shot === "aspect-receiver";
        cam = composition === "ring-glide" ? fit([detail, ...(house ? [marker(house, 2)] : [])], detail.longitude) : focused(detail);
      } else {
        showHouse = shot === "aspect-arrival";
        const path = showHouse && house ? [...arc, house] : arc;
        if (composition === "aspect-track") cam = aspectTrackComposition(arc, k, seed);
        else if (composition === "aspect-receiver") cam = aspectReceiverComposition(arc, k, portrait, seed);
        else if (composition === "overhead") cam = fit(path.map(point => marker(point)), receiver.longitude);
        else cam = cameraAspectForFilm(path, stage.phase === "exit" ? 1 - k : k, portrait, variant);
        linkProgress = still || shot === "aspect-arrival" ? 1 : clamp(progress / .82);
      }
      break;
    }
    case "planet":
      orbitPath = stage.family.startsWith("station-");
      cam = focused(body);
      break;
  }
  return { cam, shot, composition, focus, focusLongitude, showHouse, showAxis, eclipseMaximum, orbitPath, linkProgress };
}

/** Establish one feasible composition before the clip starts, including throughout
 * the recorded motion of a combustion or other moving event. */
export function fitUpcomingTimeline(timeline: Cue[], stage: UpcomingStage, portrait: boolean, motionCharts: FilmChartPayload[] = []) {
  const resolved = timeline.map(cue => {
    if (cue.composition !== "foreground") return cue;
    const combustion = cue.shot === "combust-approach" || cue.shot === "combust-backlight";
    const supported = (combustion || motionCharts.length === 0)
      && [undefined, ...motionCharts].every(live =>
        cameraForUpcoming(stage, cue.shot, .5, portrait, live, false, cue.composition, cue.seed).composition === "foreground");
    return supported ? cue : { ...cue, composition: (combustion ? "two-shot" : "planet-orbit") as UpcomingComposition };
  });
  return resolved.map(cue => ({ ...cue, reference: {
    start: cameraForUpcoming(stage, cue.shot, 0, portrait, undefined, false, cue.composition, cue.seed).cam,
    end: cameraForUpcoming(stage, cue.shot, 1, portrait, undefined, false, cue.composition, cue.seed).cam,
  } }));
}

export const upcomingFlight = (from: FilmCam, to: FilmCam, progress: number, destination = to) =>
  needsExteriorReadingFlight(from, destination) || from.look.distanceTo(destination.look) > 22
    ? cameraReadingFlight(from, to, progress, undefined, cameraReadingFlightSeconds(from, destination), destination)
    : orbitBetweenPoses(from, to, progress, destination);

/** Sample the same clock for the camera and the astronomical beat. The only
 * deliberate cut is the separate eclipse-maximum schematic. */
export function upcomingCameraAt(
  stage: UpcomingStage, timeline: Cue[], elapsed: number, portrait: boolean, live?: FilmChartPayload, start?: FilmCam,
): UpcomingDirection {
  const cue = upcomingCue(timeline, elapsed);
  const direction = cameraForUpcoming(stage, cue.shot, cue.progress, portrait, live, false, cue.composition, cue.seed);
  const prior = timeline[cue.index - 1];
  const sinceCut = elapsed - cue.at;
  const budget = Math.max(0.55, (cue.until - cue.at) * (cue.peak ? 0.38 : prior ? 0.68 : 0.9));
  if (sinceCut < budget && !direction.eclipseMaximum) {
    const previous = prior ? cameraForUpcoming(stage, prior.shot, 1, portrait, live, false, prior.composition, prior.seed)
      : cameraForUpcoming(stage, upcomingStillShot(stage), 0, portrait, live, true);
    const from = prior ? previous.cam : start ?? previous.cam;
    if (!previous.eclipseMaximum) {
      // The timing and route belong to the recorded scene. Recomputing them
      // from moving subjects can change the flight length at a zodiac cusp.
      const referenceFrom = prior ? prior.reference?.end ?? cameraForUpcoming(stage, prior.shot, 1, portrait, undefined, false, prior.composition, prior.seed).cam
        : start ?? cameraForUpcoming(stage, upcomingStillShot(stage), 0, portrait, undefined, true).cam;
      const destination = cue.reference?.start ?? cameraForUpcoming(stage, cue.shot, 0, portrait, undefined, false, cue.composition, cue.seed).cam;
      const blendSeconds = Math.min(budget, cameraReadingFlightSeconds(referenceFrom, destination, 1.45));
      // Entrance uses the real outgoing scene and a chart-wide route when needed.
      // Once the event is established, its shots orbit their actual geometry.
      if (sinceCut < blendSeconds) direction.cam = prior
        ? orbitBetweenPoses(from, direction.cam, sinceCut / blendSeconds, destination)
        : upcomingFlight(from, direction.cam, sinceCut / blendSeconds, destination);
    }
  }
  return direction;
}
