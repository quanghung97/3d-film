import { CatmullRomCurve3, PerspectiveCamera, Vector3 } from "three";
import type { FilmChartPayload, FilmSceneTarget } from "./chart";
import { ascendantLongitude, bodyPos, houseMid, HOUSE_GLYPH_RADIUS, HOUSE_MARKER_RADIUS, lonToVec, R, signIndex } from "../../src/lib/astro";
import { setCamera, type FilmCam } from "./cam";
import type { FilmViewport } from "./layout";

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

const aspectCurve = (aspect: ChartAspect, chart: FilmChartPayload) => {
  const body = chart.bodies.find((candidate) => candidate.planet === aspect.sourcePlanet);
  const from = body ? bodyPos(body, chart) : null;
  const to = houseMid(chart, aspect.targetHouseNumber, 44, 0.1);
  if (!from || !to) return null;
  const distance = from.distanceTo(to);
  const lift = Math.min(18, 4 + distance * 0.22);
  const middle = from.clone().lerp(to, 0.5).add(new Vector3(0, lift, 0));
  return new CatmullRomCurve3([
    from,
    from.clone().lerp(middle, 0.5).add(new Vector3(0, lift * 0.25, 0)),
    middle,
    to.clone().lerp(middle, 0.5).add(new Vector3(0, lift * 0.25, 0)),
    to,
  ]);
};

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
  if (target.kind === "aspect") {
    const aspect = chart.aspects?.find((candidate) => candidate.id === target.id);
    return aspect ? aspectCurve(aspect, chart)?.getPointAt(0.5) ?? null : null;
  }
  const period = chart.lifePeriods?.find((candidate) => `${candidate.planet}:${candidate.start}` === target.id || candidate.planet === target.id);
  const body = chart.bodies.find((candidate) => candidate.id === target.bodyId) ?? chart.bodies.find((candidate) => candidate.planet === period?.planet);
  return body ? bodyPos(body, chart) : null;
};

/** Hit test in design pixels; object IDs match the chart DTO passed to Film UI. */
export const hitTargetAt = (x: number, y: number, chart: FilmChartPayload, cam: FilmCam, viewport: FilmViewport, bodiesOnly = false): { kind: "ascendant" | "body" | "house" | "aspect"; id: string } | null => {
  applyCam(cam, viewport);
  const ascendant = ascendantLongitude(chart);
  if (!bodiesOnly && ascendant !== null) {
    const point = lonToVec(ascendant, R, 1.6);
    const screen = toScreen(point, viewport);
    const reach = Math.max(28, screenRadius(point, 3.4, viewport.height));
    if (screen.ok && Math.hypot(screen.x - x, screen.y - y) <= reach) return { kind: "ascendant", id: "ascendant" };
  }

  const houseHit: { id: string | null; distance: number } = { id: null, distance: Infinity };
  const offerHouse = (id: string, distance: number, reach: number) => {
    if (distance <= reach && distance < houseHit.distance) {
      houseHit.id = id;
      houseHit.distance = distance;
    }
  };

  for (const house of (bodiesOnly ? [] : chart.houses ?? [])) {
    const index = signIndex(house.sign);
    if (index === null) continue;
    const longitude = index * 30 + 15;
    const glyphPoint = lonToVec(longitude, HOUSE_GLYPH_RADIUS, 0.05);
    const glyph = toScreen(glyphPoint, viewport);
    if (glyph.ok) offerHouse(String(house.number), Math.hypot(glyph.x - x, glyph.y - y), Math.max(30, screenRadius(glyphPoint, 8, viewport.height)));

    const romanPoint = houseMid(chart, house.number, HOUSE_MARKER_RADIUS, 0.04);
    if (!romanPoint) continue;
    const roman = toScreen(romanPoint, viewport);
    if (roman.ok) offerHouse(String(house.number), Math.hypot(roman.x - x, roman.y - y), Math.max(26, screenRadius(romanPoint, 5, viewport.height)));
  }
  if (houseHit.id) return { kind: "house", id: houseHit.id };

  const best: { current: { kind: "body" | "house" | "aspect"; id: string; distance: number } | null } = { current: null };
  const offer = (kind: "body" | "house" | "aspect", id: string, distance: number, reach: number) => {
    if (distance <= reach && (!best.current || distance < best.current.distance)) best.current = { kind, id, distance };
  };

  for (const body of chart.bodies) {
    const point = bodyPos(body, chart);
    if (!point) continue;
    const screen = toScreen(point, viewport);
    if (screen.ok) offer("body", body.id, Math.hypot(screen.x - x, screen.y - y), Math.max(26, screenRadius(point, 1.5, viewport.height) * 1.3));
  }

  for (const aspect of chart.aspects ?? []) {
    const curve = aspectCurve(aspect, chart);
    if (!curve) continue;
    const points = curve.getSpacedPoints(48);
    offer("aspect", aspect.id, pointDistance(x, y, points, viewport), 18);
  }

  return best.current ? { kind: best.current.kind, id: best.current.id } : null;
};

export { bodyPos };
