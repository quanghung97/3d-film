import { Vector3 } from "three";
import type { FilmChartPayload } from "./chart.ts";
import { BODY_RADII, LIFT, R, bodyPos, houseMid, lonToVec, signIndex } from "../../src/lib/astro.ts";
import { aroundPoint, mixCam, type FilmCam } from "./cam.ts";
import { cameraAspectForFilm, cameraRestForTarget } from "./camera_track.ts";
import { aspectLongitudes, upcomingFamily, type EventCard, type EventAspect, type UpcomingFamily } from "./upcoming-events.ts";
import { interpolateSky, type SkySample } from "./sky-timeline.ts";

const clamp = (x: number, low = 0, high = 1) => Math.max(low, Math.min(high, x));
const smooth = (x: number) => { const t = clamp(x); return t * t * (3 - 2 * t); };
const mod360 = (x: number) => ((x % 360) + 360) % 360;
export const signedSeparation = (from: number, to: number) => mod360(to - from + 180) - 180;
const fromOrigin = new Vector3();

type Body = { id: string; longitude: number; point: Vector3; radius: number };
const sceneBody = (chart: FilmChartPayload, id: string): Body | undefined => {
  const body = chart.bodies.find((candidate) => candidate.id === id);
  if (body?.longitudeDeg === undefined) return undefined;
  const point = bodyPos(body, chart);
  return point ? { id, longitude: body.longitudeDeg, point, radius: BODY_RADII[body.planet] ?? 0.72 } : undefined;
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
type Cue = { shot: UpcomingShot; at: number; until: number };

export function upcomingTimeline(family: UpcomingFamily, speech: number, paragraphs: number[]): Cue[] {
  const shots: readonly UpcomingShot[] = DIRECTIONS[family];
  const short = speech < 9;
  const peak = clamp(paragraphs.at(-1) || 0.51, 0.36, short ? 0.58 : 0.71) * speech;
  const beats: { shot: UpcomingShot; at: number }[] = [{ shot: shots[0], at: 0 }];
  if (family === "aspect") {
    if (!short) beats.push({ shot: "aspect-source", at: Math.min(peak - 1.55, clamp(paragraphs[1] || 0.28, 0.16, 0.44) * speech) });
    beats.push({ shot: "aspect-arc", at: peak });
  } else if (family === "solar-eclipse" || family === "lunar-eclipse") {
    if (!short) beats.push({ shot: "eclipse-axis", at: Math.min(peak - 1.35, speech * 0.26) });
    else beats[0] = { shot: "eclipse-axis", at: 0 };
    beats.push({ shot: "eclipse-maximum", at: peak });
  } else {
    beats.push({ shot: shots[1], at: peak });
  }
  if (speech >= 13) {
    const close = Math.max(peak + 2.5, speech * 0.81);
    if (close <= speech - 1.6) beats.push({ shot: shots[shots.length - 1], at: close });
  }
  return beats.map((beat, index) => ({ ...beat, until: beats[index + 1]?.at ?? speech }));
}

export function upcomingCue(timeline: Cue[], elapsed: number) {
  let index = 0;
  while (index + 1 < timeline.length && timeline[index + 1].at <= elapsed) index++;
  const cue = timeline[index];
  return { ...cue, index, progress: clamp((elapsed - cue.at) / Math.max(0.1, cue.until - cue.at)) };
}

export function upcomingMotionProgress(timeline: Cue[], elapsed: number) {
  const cue = timeline[1];
  const center = cue.at + (cue.until - cue.at) * 0.45;
  return elapsed < center ? 0.5 * smooth(elapsed / center)
    : 0.5 + 0.5 * smooth((elapsed - center) / (cue.until - center));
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
  const variant = Array.from(card.id + "/" + topicId).reduce((seed, char) => (Math.imul(seed, 31) + char.charCodeAt(0)) >>> 0, 0) % 3;
  return { family, phase, primary, sun, moon, source, receiver, arc, orb, house, variant, sample, edge: upcomingIngressEdge(scene.fromSign, scene.toSign), eclipseSubtype };
}

export type UpcomingStage = NonNullable<ReturnType<typeof upcomingStage>>;
export type UpcomingDirection = {
  cam: FilmCam;
  shot: UpcomingShot;
  focus: string[];
  focusLongitude: number;
  showHouse: boolean;
  showAxis: boolean;
  eclipseMaximum: boolean;
  orbitPath: boolean;
  linkProgress: number;
};

const signPoint = (index: number) => lonToVec(index * 30 + 15, R - 8, 0.1);
const focusCamera = (body: Body, yaw: number, pitch: number, distance: number, fov: number) =>
  aroundPoint(body.point, yaw, pitch, Math.max(distance, body.radius * 4.5), fov);
const pairFrame = (shots: Vector3[], k: number, portrait: boolean, variant: number) =>
  cameraAspectForFilm(shots, k, portrait, variant);
const fitBodies = (a: Body, b: Body, k: number, portrait: boolean, variant: number, center?: Vector3) => {
  const points = [a.point, b.point];
  if (center) points.push(center);
  return pairFrame(points, k, portrait, variant);
};

export function upcomingStillShot(stage: UpcomingStage): UpcomingShot {
  switch (stage.family) {
    case "aspect": return "aspect-arc";
    case "solar-eclipse":
    case "lunar-eclipse": return "eclipse-axis";
    case "new-moon": return "lunar-pair";
    default: return DIRECTIONS[stage.family][1];
  }
}

export function cameraForUpcoming(stage: UpcomingStage, shot: UpcomingShot, progress: number, portrait: boolean, live?: FilmChartPayload, still = false): UpcomingDirection {
  const { primary, sun, moon, source, receiver, arc, house, variant, edge } = stage;
  const k = still ? 0 : smooth(progress);
  const yaw = [-26, 17, 40][variant];
  const body = live ? sceneBody(live, primary.id) ?? primary : primary;
  const liveSun = live ? sceneBody(live, "Sun") ?? sun : sun;
  const bodySign = Math.floor(body.longitude / 30);
  let focus = [primary.id], focusLongitude = bodySign * 30 + 15;
  let showHouse = false, showAxis = false, eclipseMaximum = false, orbitPath = false, linkProgress = 0;
  let cam = focusCamera(body, yaw + 19 * k, 15 + 7 * k, 16 - 5 * k, 35);
  switch (shot) {
    case "zodiac":
    case "house": {
      showHouse = shot === "house";
      cam = pairFrame([body.point, signPoint(bodySign), ...(showHouse && house ? [house] : [])], k, portrait, variant);
      break;
    }
    case "ingress-lead":
    case "ingress-crossing":
    case "ingress-arrival": {
      if (!edge) break;
      const crossing = lonToVec(edge.longitude, R, 1);
      if (shot === "ingress-crossing") {
        cam = pairFrame([body.point, signPoint(edge.from), crossing, signPoint(edge.to)], k, portrait, variant);
        focusLongitude = edge.longitude;
      } else {
        const index = shot === "ingress-lead" ? edge.from : edge.to;
        focusLongitude = index * 30 + 15;
        showHouse = shot === "ingress-arrival";
        cam = pairFrame([body.point, signPoint(index), crossing, ...(showHouse && house ? [house] : [])], k, portrait, variant);
      }
      break;
    }
    case "station-context":
    case "station-turn":
    case "retrograde-departure":
    case "direct-departure": {
      orbitPath = true;
      if (shot === "station-turn") cam = pairFrame([primary.point, lonToVec(primary.longitude - 8, R + 8, LIFT), lonToVec(primary.longitude + 8, R + 8, LIFT)], 0.23, portrait, 1);
      else if (shot === "station-context") cam = focusCamera(primary, yaw, 64 - 9 * k, 25, 42);
      else {
        const direction = shot === "retrograde-departure" ? -1 : 1;
        cam = focusCamera(body, yaw + direction * 34 * k, 25 + 14 * k, 21 + 10 * k, 40);
        showHouse = true;
      }
      break;
    }
    case "combust-approach":
    case "combust-backlight":
    case "combust-threshold":
    case "combust-pair":
    case "combust-release": {
      if (!liveSun) break;
      focus = [body.id, liveSun.id];
      if (shot === "combust-release") {
        cam = focusCamera(body, yaw + 24 * k, 13 + 12 * k, 20 - 5 * k, 37);
        showHouse = true;
      } else {
        showAxis = true;
        const low = shot === "combust-approach" || shot === "combust-backlight";
        const wide = fitBodies(body, liveSun, k, portrait, low ? 0 : variant);
        const lead = shot === "combust-backlight" ? liveSun : body;
        cam = low ? mixCam(focusCamera(lead, yaw + 18 * k, 11, 25, 44), wide, 0.62 + 0.27 * k) : wide;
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
      if (!sun || !moon) break;
      focus = ["Moon", "Sun"];
      const inset = shot === "eclipse-maximum" && !!stage.eclipseSubtype;
      if (inset) {
        eclipseMaximum = true;
        cam = {
          pos: new Vector3((variant - 1) * 0.32 * (1 - k), 0.25, 15.7 - 1.1 * k),
          look: new Vector3(portrait ? 0 : 2, 0.25, 0),
          fov: 34,
        };
      } else if (shot === "moon-dark" || shot === "moon-lit") {
        focus = ["Moon"];
        cam = focusCamera(moon, yaw * 0.36 + 13 * k, 10 - 5 * k, 8.5 - 1.6 * k, 32);
      } else {
        showAxis = true;
        showHouse = shot === "eclipse-return";
        cam = fitBodies(moon, sun, k, portrait, shot === "eclipse-return" ? variant : 1, shot === "lunar-pair" ? undefined : fromOrigin);
      }
      break;
    }
    case "aspect-receiver":
    case "aspect-source":
    case "aspect-arc":
    case "aspect-arrival": {
      if (!source || !receiver || !arc) break;
      const detail = shot === "aspect-receiver" ? receiver : shot === "aspect-source" ? source : undefined;
      focus = detail ? [detail.id] : [source.id, receiver.id];
      focusLongitude = (detail ?? receiver).longitude;
      if (detail) {
        cam = focusCamera(detail, yaw + 31 * k, 10 + 10 * k, 10.2 - 3.2 * k, 33);
        showHouse = shot === "aspect-receiver";
      } else {
        const angleVariant = stage.phase === "exit" ? 1 : variant;
        const path = shot === "aspect-arrival" && house ? [...arc, house] : arc;
        cam = pairFrame(path, stage.phase === "exit" ? 1 - k : k, portrait, angleVariant);
        linkProgress = still || shot === "aspect-arrival" ? 1 : clamp(progress / 0.82);
        showHouse = shot === "aspect-arrival";
      }
      break;
    }
    case "planet":
      cam = cameraRestForTarget(body.point, body.radius, variant === 0 ? "orbitL" : variant === 1 ? "crane" : "orbitR", k, portrait);
      break;
  }
  return { cam, shot, focus, focusLongitude, showHouse, showAxis, eclipseMaximum, orbitPath, linkProgress };
}
