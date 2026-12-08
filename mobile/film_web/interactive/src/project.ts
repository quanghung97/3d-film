import { PerspectiveCamera, Vector3 } from "three";
import type { FilmChartPayload, FilmSceneTarget } from "./chart";
import { ascendantLongitude, BODY_RADII, bodyPos, houseMid, HOUSE_GLYPH_RADIUS, HOUSE_MARKER_RADIUS, lonToVec, R, signIndex } from "../../src/lib/astro.ts";
import { curveFor } from "../../src/fullfilm/aspect-curve.ts";
import { planetKey } from "../../src/fullfilm/config.ts";
import { PATTERNS } from "../../src/storyboard/placement.ts";
import { setCamera, type FilmCam } from "./cam.ts";
import type { FilmViewport } from "./layout";
import { NAKSHATRA_RELIC_SCALE, nakshatraRelicCenter } from "./nakshatra-relic-geometry.ts";

const camera = new PerspectiveCamera(48, 1, 0.05, 20000);
export const applyCam = (cam: FilmCam, viewport: FilmViewport) => {
  camera.aspect = viewport.width / viewport.height;
  setCamera(camera, cam, viewport.cameraFrame);
  camera.updateMatrixWorld();
  return camera;
};

export const toScreen = (point: Vector3, { width, height }: FilmViewport) => {
  const projected = point.clone().project(camera);
  return {
    x: ((projected.x + 1) / 2) * width,
    y: ((1 - projected.y) / 2) * height,
    ok: projected.z > -1 && projected.z < 1,
  };
};

const screenRadius = (point: Vector3, radius: number, height: number) => {
  const distance = point.distanceTo(camera.position);
  return (radius * (height / 2)) / (distance * Math.tan((camera.fov * Math.PI) / 360));
};

const visibleHousePoint = (chart: FilmChartPayload, number: number, radius: number, y: number) => {
  const house = chart.houses?.find((candidate) => candidate.number === number);
  const index = signIndex(house?.sign);
  return index === null ? null : lonToVec(index * 30 + 15, radius, y);
};

type ChartAspect = NonNullable<FilmChartPayload["aspects"]>[number];

export const aspectCurve = (aspect: ChartAspect, chart: FilmChartPayload) =>
  curveFor({ id: aspect.id, from: aspect.sourcePlanet, to: aspect.targetHouseNumber, kind: "aspect" }, chart);

const nakshatraHits = PATTERNS.map(({ index }) => ({ id: String(index + 1), point: nakshatraRelicCenter(index) }));

const pointDistance = (x: number, y: number, points: Vector3[], viewport: FilmViewport) => {
  let best = Infinity;
  let previous: { x: number; y: number; ok: boolean } | null = null;
  for (const point of points) {
    const current = toScreen(point, viewport);
    if (previous?.ok && current.ok) {
      const dx = current.x - previous.x, dy = current.y - previous.y;
      const length = dx * dx + dy * dy || 1;
      const t = Math.max(0, Math.min(1, ((x - previous.x) * dx + (y - previous.y) * dy) / length));
      best = Math.min(best, Math.hypot(x - previous.x - dx * t, y - previous.y - dy * t));
    }
    previous = current;
  }
  return best;
};

/** Projects a selected reading target into the shared scene for its camera move. */
export const focusPointForTarget = (target: FilmSceneTarget | null, chart: FilmChartPayload) => {
  if (!target || target.kind === "overview") return null;
  if (target.kind === "body") {
    const body = chart.bodies.find((candidate) => candidate.id === (target.bodyId ?? target.id));
    return body ? bodyPos(body, chart) : null;
  }
  if (target.kind === "ascendant") {
    const longitude = ascendantLongitude(chart);
    return longitude === null ? null : lonToVec(longitude, R, 1.6);
  }
  if (target.kind === "house") return target.houseNumber ? visibleHousePoint(chart, target.houseNumber, HOUSE_MARKER_RADIUS, 0.04) : null;
  if (target.kind === "nakshatra") return nakshatraRelicCenter(Number(target.id) - 1);
  if (target.kind === "aspect") {
    const aspect = chart.aspects?.find((candidate) => candidate.id === target.id);
    return aspect ? aspectCurve(aspect, chart)?.getPointAt(0.5) ?? null : null;
  }
  const period = chart.lifePeriods?.find((candidate) => `${candidate.planet}:${candidate.start}` === target.id || candidate.planet === target.id);
  const body = chart.bodies.find((candidate) => candidate.id === target.bodyId) ?? chart.bodies.find((candidate) => candidate.planet === period?.planet);
  return body ? bodyPos(body, chart) : null;
};

export type ChartHit = {
  kind: Exclude<FilmSceneTarget["kind"], "overview" | "period">;
  id: string;
};

/** Prefer a nearby visible object before testing the thin aspect paths behind it. */
export const hitTargetAt = (
  x: number, y: number, chart: FilmChartPayload, cam: FilmCam, viewport: FilmViewport,
  bodiesOnly = false, showAspects = true,
): ChartHit | null => {
  applyCam(cam, viewport);
  const { height, scale } = viewport;
  let nearest: ChartHit | null = null;
  let distance = Infinity;
  const offer = (kind: ChartHit["kind"], id: string, candidate: number, reach: number) => {
    const planetPriority = nearest?.kind === "body" && kind !== "body" ? 7 / scale : 0;
    if (candidate <= reach && candidate + planetPriority < distance) {
      nearest = { kind, id };
      distance = candidate;
    }
  };
  const pointHit = (kind: ChartHit["kind"], id: string, point: Vector3, reach: number) => {
    const screen = toScreen(point, viewport);
    if (screen.ok) offer(kind, id, Math.hypot(screen.x - x, screen.y - y), reach);
  };
  for (const body of chart.bodies) {
    const point = bodyPos(body, chart);
    if (!point) continue;
    const radius = BODY_RADII[planetKey(body.planet)] ?? 0.72;
    const reach = bodiesOnly ? Math.max(26, screenRadius(point, 1.5, height) * 1.3)
      : Math.max(17 / scale, screenRadius(point, radius, height) + 6 / scale);
    pointHit("body", body.id, point, reach);
  }
  if (bodiesOnly) return nearest;

  for (const { id, point } of nakshatraHits) {
    pointHit("nakshatra", id, point, Math.max(9 / scale, screenRadius(point, NAKSHATRA_RELIC_SCALE, height)));
  }
  const ascendant = ascendantLongitude(chart);
  if (ascendant !== null) {
    const point = lonToVec(ascendant, R, 1.6);
    pointHit("ascendant", "ascendant", point, Math.max(28, screenRadius(point, 3.4, height)));
  }
  for (const house of chart.houses ?? []) {
    const index = signIndex(house.sign);
    if (index === null) continue;
    const glyph = lonToVec(index * 30 + 15, HOUSE_GLYPH_RADIUS, 0.05);
    pointHit("house", String(house.number), glyph, Math.max(30, screenRadius(glyph, 8, height)));
    const romanPoint = houseMid(chart, house.number, HOUSE_MARKER_RADIUS, 0.04);
    if (romanPoint) pointHit("house", String(house.number), romanPoint, Math.max(26, screenRadius(romanPoint, 5, height)));
  }
  if (nearest || !showAspects) return nearest;
  for (const aspect of chart.aspects ?? []) {
    const curve = aspectCurve(aspect, chart);
    if (!curve) continue;
    const points = curve.getSpacedPoints(48);
    offer("aspect", aspect.id, pointDistance(x, y, points, viewport), 7 / scale);
  }
  return nearest;
};

export { bodyPos };
