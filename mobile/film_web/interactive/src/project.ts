import { Frustum, Matrix4, PerspectiveCamera, Raycaster, Sphere, Vector2, Vector3 } from "three";
import type { FilmChartPayload, FilmSceneTarget } from "./chart";
import { ascendantLongitude, BODY_RADII, bodyPos, houseMid, HOUSE_GLYPH_RADIUS, HOUSE_MARKER_RADIUS, lonToVec, R, SATURN_RING_SCALE, signIndex, skyBodyPositions } from "../../src/lib/astro.ts";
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

type ScreenDisc = { x: number; y: number; radius: number };
type SkyBodyPosition = { point: Vector3; radius: number; disc?: ScreenDisc };
type Interval = [start: number, end: number];
const SKY_GAP_PX = 2;
let skyLayoutCache: {
  chart: FilmChartPayload;
  cam: FilmCam;
  viewport: FilmViewport;
  positions: Map<string, SkyBodyPosition>;
} | undefined;

const nearestClear = (preferred: number, blocked: Interval[], min = -Infinity, max = Infinity) => {
  const clear = (point: number) => point >= min && point <= max &&
    blocked.every(([start, end]) => point <= start || point >= end);
  const clamped = Math.max(min, Math.min(max, preferred));
  if (clear(clamped)) return clamped;
  let best: number | undefined, cost = Infinity;
  for (const edge of blocked.flat()) {
    const distance = Math.abs(preferred - edge);
    if (distance < cost && clear(edge)) {
      best = edge;
      cost = distance;
    }
  }
  return best;
};

/** Project the fixed orbit centers for labels and hit testing. */
export const skyBodyLayout = (chart: FilmChartPayload, cam: FilmCam, viewport: FilmViewport) => {
  applyCam(cam, viewport);
  const cached = skyLayoutCache;
  if (cached?.chart === chart && cached.cam === cam && cached.viewport === viewport) return cached.positions;
  const { width, height } = viewport;
  const frustum = new Frustum().setFromProjectionMatrix(new Matrix4().multiplyMatrices(camera.projectionMatrix, camera.matrixWorldInverse));
  const bounds = new Sphere();
  const positions = new Map<string, SkyBodyPosition>();
  const worldPositions = skyBodyPositions(chart);
  const focalPixels = camera.projectionMatrix.elements[5] * height / 2;
  for (const body of chart.bodies) {
    const point = worldPositions.get(body.id);
    if (!point) continue;
    const planet = planetKey(body.planet);
    const radius = BODY_RADII[planet] ?? 0.72;
    const extent = planet === "Saturn" ? radius * SATURN_RING_SCALE : radius;
    const position: SkyBodyPosition = { point, radius };
    const view = point.clone().applyMatrix4(camera.matrixWorldInverse);
    const depth = -view.z;
    if (depth > extent + camera.near && frustum.intersectsSphere(bounds.set(point, extent))) {
      const { x, y } = toScreen(point, viewport);
      // Enclose the perspective silhouette, including its shift off the optical axis.
      const size = extent / depth;
      const slope = Math.hypot(view.x, view.y) / depth;
      const radiusPx = focalPixels * size * (Math.sqrt(1 + slope ** 2 - size ** 2) + slope * size) / (1 - size ** 2);
      position.disc = { x, y, radius: radiusPx };
    }
    positions.set(body.id, position);
  }
  skyLayoutCache = { chart, cam, viewport, positions };
  return positions;
};

/** Fit the text beside its body while clearing the nearby silhouettes and labels. */
export const skyLabelLayout = (positions: Map<string, SkyBodyPosition>, widths: Map<string, number>, lineHeight: number, viewport: FilmViewport) => {
  const labels = new Map<string, { x: number; y: number; width: number }>();
  const bodies = [...positions.values()].flatMap(({ disc }) => disc ? [disc] : []);
  const { width, height, scale } = viewport;
  const gap = SKY_GAP_PX / scale;
  const edge = height - lineHeight - gap;
  for (const [id, { disc }] of positions) {
    const labelWidth = widths.get(id);
    if (!disc || labelWidth === undefined || disc.x < 0 || disc.x > width || disc.y < 0 || disc.y > height) continue;
    const idealY = Math.max(gap, Math.min(edge, disc.y - lineHeight / 2));
    const sides = [disc.x + disc.radius + gap, disc.x - disc.radius - gap - labelWidth];
    let best, cost = Infinity;
    for (const side of sides) {
      const x = Math.max(gap, Math.min(width - labelWidth - gap, side));
      const blocked: Interval[] = [];
      for (const body of bodies) {
        const dx = Math.max(x - body.x, body.x - x - labelWidth, 0);
        const reach = body.radius + gap;
        if (dx >= reach) continue;
        const dy = Math.sqrt(reach * reach - dx * dx);
        blocked.push([body.y - dy - lineHeight, body.y + dy]);
      }
      for (const label of labels.values()) {
        if (x < label.x + label.width + gap && x + labelWidth + gap > label.x) {
          blocked.push([label.y - lineHeight - gap, label.y + lineHeight + gap]);
        }
      }
      const y = nearestClear(idealY, blocked, gap, edge) ?? nearestClear(idealY, blocked) ?? idealY;
      const distance = Math.abs(idealY - y) + Math.abs(x - side) + (y < gap || y > edge ? height : 0);
      if (distance < cost) {
        best = { x, y, width: labelWidth };
        cost = distance;
      }
    }
    if (best) labels.set(id, best);
  }
  return labels;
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
  if (target.kind === "sign") return lonToVec((Number(target.id) - 1) * 30 + 15, HOUSE_GLYPH_RADIUS, 0.05);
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
  const { width, height, scale } = viewport;
  let nearest: ChartHit | null = null;
  let distance = Infinity;
  const offer = (kind: ChartHit["kind"], id: string, candidate: number, reach: number) => {
    const planetPriority = nearest?.kind === "body" && kind !== "body" ? 7 / scale : 0;
    if (candidate <= reach && candidate + planetPriority < distance) {
      nearest = { kind, id };
      distance = candidate;
    }
  };
  if (bodiesOnly) {
    const positions = skyBodyLayout(chart, cam, viewport);
    const picker = new Raycaster();
    picker.setFromCamera(new Vector2(2 * x / width - 1, 1 - 2 * y / height), camera);
    const bounds = new Sphere();
    const intersection = new Vector3();
    let closest = Infinity;
    let foreground: ChartHit | null = null;
    for (const [id, { point, radius, disc }] of positions) {
      if (!disc) continue;
      if (picker.ray.intersectSphere(bounds.set(point, radius), intersection)) {
        const depth = picker.ray.origin.distanceToSquared(intersection);
        if (depth < closest) {
          closest = depth;
          foreground = { kind: "body", id };
        }
      }
      const reach = Math.max(26 - disc.radius, 6 / scale);
      offer("body", id, Math.hypot(disc.x - x, disc.y - y) - disc.radius, reach);
    }
    return foreground ?? nearest;
  }

  applyCam(cam, viewport);
  const pointHit = (kind: ChartHit["kind"], id: string, point: Vector3, reach: number) => {
    const screen = toScreen(point, viewport);
    if (screen.ok) offer(kind, id, Math.hypot(screen.x - x, screen.y - y), reach);
  };
  for (const body of chart.bodies) {
    const point = bodyPos(body, chart);
    if (!point) continue;
    const radius = BODY_RADII[planetKey(body.planet)] ?? 0.72;
    pointHit("body", body.id, point, Math.max(17 / scale, screenRadius(point, radius, height) + 6 / scale));
  }

  for (const { id, point } of nakshatraHits) {
    pointHit("nakshatra", id, point, Math.max(9 / scale, screenRadius(point, NAKSHATRA_RELIC_SCALE, height)));
  }
  for (let index = 0; index < 12; index++) {
    const glyph = lonToVec(index * 30 + 15, HOUSE_GLYPH_RADIUS, 0.05);
    pointHit("sign", String(index + 1), glyph, Math.max(22 / scale, screenRadius(glyph, 5, height)));
  }
  const ascendant = ascendantLongitude(chart);
  if (ascendant !== null) {
    const point = lonToVec(ascendant, R, 1.6);
    pointHit("ascendant", "ascendant", point, Math.max(28, screenRadius(point, 3.4, height)));
  }
  for (const house of chart.houses ?? []) {
    const index = signIndex(house.sign);
    if (index === null) continue;
    const romanPoint = houseMid(chart, house.number, HOUSE_MARKER_RADIUS, 0.04);
    if (romanPoint) pointHit("house", String(house.number), romanPoint, Math.max(26, screenRadius(romanPoint, 5, height)));
  }
  const candidate = nearest as ChartHit | null;
  if (candidate && candidate.kind !== "sign" || !showAspects) return candidate;
  for (const aspect of chart.aspects ?? []) {
    const curve = aspectCurve(aspect, chart);
    if (!curve) continue;
    const points = curve.getSpacedPoints(48);
    offer("aspect", aspect.id, pointDistance(x, y, points, viewport), 7 / scale);
  }
  return nearest;
};

export { bodyPos };
